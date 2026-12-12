import asyncio
import re
import time
import unicodedata
from typing import Any, Optional
import httpx

DEFAULT_CITY = "Thanjavur"

_WEATHER_TERMS = (
    "weather",
    "temperature",
    "forecast",
    "rain",
    "rainfall",
    "raining",
    "rainy",
    "வானிலை",
    "வெப்பநிலை",
    "வெப்பம்",
    "மழை",
)
from utils.districts import tamil_district_aliases

_TAMIL_LOCATION_ALIASES = {
    **tamil_district_aliases(),
    "ராமநாதபுரம்": "Ramanathapuram",
    "தஞ்சாவூர்": "Thanjavur",
    "சென்னை": "Chennai",
    "மதுரை": "Madurai",
    "கீழக்கரை": "Kilakarai",
    "ராமேஸ்வரம்": "Rameswaram",
    "இராமேஸ்வரம்": "Rameswaram",
    "பரமக்குடி": "Paramakudi",
    "கோயம்புத்தூர்": "Coimbatore",
}
_TAMIL_QUERY_WORDS = {
    "இன்று",
    "இன்றைய",
    "நாளை",
    "இப்போது",
    "வானிலை",
    "வெப்பநிலை",
    "வெப்பம்",
    "மழை",
    "பெய்யுமா",
    "எப்படி",
    "இருக்கு",
    "என்ன",
    "தெரியுமா",
    "சொல்லுங்கள்",
    "சொல்லு",
    "எவ்வளவு",
}
_NOMINATIM_USER_AGENT = (
    "NammaAI/1.0 (https://github.com/deepika84284-ship-it/namma-ai)"
)
_NOMINATIM_LOCK = asyncio.Lock()
_NOMINATIM_LAST_REQUEST = 0.0
_NOMINATIM_CACHE: dict[tuple[str, str], tuple[float, list[dict[str, Any]]]] = {}
_WEATHER_CACHE: dict[tuple[str, Optional[float], Optional[float]], tuple[float, dict]] = {}
_ORIGINAL_ASYNC_CLIENT = httpx.AsyncClient


class WeatherQueryError(RuntimeError):
    def __init__(
        self,
        message_en: str,
        message_ta: str,
        status_code: int,
    ):
        super().__init__(message_en)
        self.message_en = message_en
        self.message_ta = message_ta
        self.status_code = status_code

    def localized_message(self, language: str) -> str:
        return self.message_ta if language == "ta" else self.message_en


class WeatherLocationRequiredError(WeatherQueryError):
    def __init__(self):
        super().__init__(
            "Which city or town should I check the weather for?",
            "எந்த ஊர் அல்லது நகரத்திற்கான வானிலையைத் தெரிந்துகொள்ள வேண்டும்?",
            400,
        )


class WeatherLocationNotFoundError(WeatherQueryError):
    def __init__(self, city: str):
        super().__init__(
            f'I could not find "{city}". Check the spelling or include its district, state, or country.',
            f'"{city}" என்ற இடத்தைக் கண்டறிய முடியவில்லை. எழுத்துப்பிழையைச் சரிபார்க்கவும் அல்லது மாவட்டம், மாநிலம், நாட்டைச் சேர்க்கவும்.',
            404,
        )


class WeatherLocationAmbiguousError(WeatherQueryError):
    def __init__(self, city: str, choices: list[str]):
        choices_text = "; ".join(choices)
        super().__init__(
            f'I found several places called "{city}": {choices_text}. Which one do you mean?',
            f'"{city}" என்ற பெயரில் பல இடங்கள் உள்ளன: {choices_text}. எதைத் தேடுகிறீர்கள்?',
            409,
        )


class WeatherServiceUnavailableError(WeatherQueryError):
    def __init__(self):
        super().__init__(
            "Live weather is temporarily unavailable. No substitute forecast was used; please try again.",
            "நேரடி வானிலைச் சேவை தற்காலிகமாகக் கிடைக்கவில்லை. மாற்று அல்லது கற்பனை முன்னறிவிப்பு பயன்படுத்தப்படவில்லை; மீண்டும் முயற்சிக்கவும்.",
            503,
        )


WMO_CONDITIONS = {
    0: ("Clear Sky", "தெளிவான வானம்", "☀️"),
    1: ("Mainly Clear", "பெரும்பாலும் தெளிவு", "🌤️"),
    2: ("Partly Cloudy", "பகுதி மேகமூட்டம்", "⛅"),
    3: ("Overcast", "மேகமூட்டம்", "☁️"),
    45: ("Foggy", "பனிமூட்டம்", "🌫️"),
    48: ("Dense Fog", "அடர் பனிமூட்டம்", "🌫️"),
    51: ("Light Drizzle", "லேசான தூறல்", "🌦️"),
    53: ("Moderate Drizzle", "மிதமான தூறல்", "🌦️"),
    55: ("Dense Drizzle", "அதிக தூறல்", "🌧️"),
    61: ("Light Rain", "லேசான மழை", "🌧️"),
    63: ("Moderate Rain", "மிதமான மழை", "🌧️"),
    65: ("Heavy Rain", "கனமழை", "⛈️"),
    80: ("Rain Showers", "மழைத் தூறல்", "🌦️"),
    81: ("Moderate Showers", "மிதமான மழை", "🌧️"),
    82: ("Heavy Showers", "பலத்த மழை", "⛈️"),
    95: ("Thunderstorm", "இடி மின்னல் மழை", "⛈️"),
    96: ("Thunderstorm & Hail", "இடி & ஆலங்கட்டி மழை", "⛈️"),
    99: ("Severe Thunderstorm", "கடும் இடி மழை", "⛈️"),
}


def _describe_wmo(code: int) -> tuple[str, str, str]:
    return WMO_CONDITIONS.get(code, ("Unavailable", "தகவல் இல்லை", "❔"))


def _farming_tip(
    temp_c: float,
    rain_prob: Optional[int],
    code: Optional[int],
) -> tuple[str, str]:
    if code is None and rain_prob is None:
        return (
            "Weather details are unavailable, so no weather-based farming advice can be given.",
            "வானிலை விவரங்கள் கிடைக்காததால், வானிலை சார்ந்த விவசாய ஆலோசனை வழங்க முடியாது.",
        )
    if (code is not None and code >= 61) or (
        rain_prob is not None and rain_prob >= 60
    ):
        return (
            "Rain expected — avoid pesticide spraying today and ensure field drainage.",
            "மழை வாய்ப்பு உள்ளது — இன்று பூச்சிக்கொல்லி தெளிப்பதை தவிர்த்து, வயல் வடிகாலை சரிபார்க்கவும்.",
        )
    if temp_c >= 35:
        return (
            "High heat — irrigate crops early morning or evening to reduce evaporation.",
            "அதிக வெப்பம் — ஆவியாதலை குறைக்க காலை அல்லது மாலையில் பயிர்களுக்கு நீர் பாய்ச்சவும்.",
        )
    return (
        "Favorable weather for routine weeding, fertilizer application, and field inspection.",
        "களையெடுத்தல், உரமிடுதல் மற்றும் வயல் கண்காணிப்பிற்கு ஏற்ற வானிலை.",
    )


def _normalize_place_name(name: str) -> str:
    decomposed = unicodedata.normalize("NFKD", name).casefold()
    return "".join(char for char in decomposed if not unicodedata.combining(char))


def _is_tamil(text: str) -> bool:
    return any("\u0b80" <= char <= "\u0bff" for char in text)


def _tamil_location_forms(token: str) -> list[str]:
    forms = [token]
    suffixes = (
        ("த்தில்", "ம்"),
        ("யில்", ""),
        ("ரில்", "ர்"),
        ("இல்", ""),
    )
    for suffix, replacement in suffixes:
        if token.endswith(suffix):
            forms.append(token[: -len(suffix)] + replacement)
    return forms


def _extract_tamil_location(query: str) -> Optional[str]:
    tokens = re.findall(r"[\u0b80-\u0bff]+", query)
    location_tokens = []
    for token in tokens:
        forms = _tamil_location_forms(token)
        for form in forms:
            if form in _TAMIL_LOCATION_ALIASES:
                return _TAMIL_LOCATION_ALIASES[form]
        if token not in _TAMIL_QUERY_WORDS and not any(
            form in _TAMIL_QUERY_WORDS for form in forms
        ):
            location_tokens.append(forms[-1])

    return " ".join(location_tokens).strip() or None


def _extract_english_location(query: str) -> Optional[str]:
    marker_matches = list(
        re.finditer(r"\b(?:in|at|for|near|around)\s+", query, re.IGNORECASE)
    )
    location = query[marker_matches[-1].end() :] if marker_matches else query
    location = re.sub(
        r"\b(?:today|tomorrow|tonight|now|currently|right now|this morning)\b.*$",
        "",
        location,
        flags=re.IGNORECASE,
    )
    location = re.sub(r"[?.!,;:]+", " ", location)
    words_to_remove = (
        "what",
        "is",
        "the",
        "weather",
        "temperature",
        "forecast",
        "rainfall",
        "raining",
        "rainy",
        "rain",
        "will",
        "it",
        "be",
        "how",
        "much",
        "please",
        "tell",
        "me",
        "show",
        "near",
        "around",
        "in",
        "at",
        "for",
        "today",
        "tomorrow",
        "tonight",
        "now",
    )
    words = [
        word
        for word in location.split()
        if word.casefold() not in words_to_remove
    ]
    return " ".join(words).strip() or None


def _extract_location(query: str) -> Optional[str]:
    tamil_location = _extract_tamil_location(query)
    if tamil_location:
        return tamil_location
    return _extract_english_location(query)


def _candidate_region(result: dict[str, Any]) -> str:
    address = result.get("address") or {}
    return str(
        result.get("admin2")
        or address.get("state_district")
        or result.get("admin1")
        or address.get("state")
        or result.get("country")
        or address.get("country")
        or ""
    )


def _candidate_label(result: dict[str, Any]) -> str:
    name = str(result.get("name") or "Unknown location")
    region = _candidate_region(result)
    country = str(result.get("country") or (result.get("address") or {}).get("country") or "")
    suffix = ", ".join(part for part in (region, country) if part and part.casefold() != name.casefold())
    return f"{name}, {suffix}" if suffix else name


def _select_location(results: list[dict[str, Any]], city: str) -> dict[str, Any]:
    valid_results = [
        result
        for result in results
        if result.get("latitude") is not None or result.get("lat") is not None
    ]
    if not valid_results:
        raise WeatherLocationNotFoundError(city)

    exact_matches = [
        result
        for result in valid_results
        if _normalize_place_name(str(result.get("name") or ""))
        == _normalize_place_name(city)
    ]
    candidates = exact_matches or valid_results
    settlements = [
        result
        for result in candidates
        if str(result.get("feature_code") or "").upper().startswith("PPL")
        or result.get("class") == "place"
    ]
    if settlements:
        candidates = settlements
    if len(candidates) == 1:
        return candidates[0]

    administrative_centers = [
        result
        for result in candidates
        if str(result.get("feature_code") or "").upper()
        in {"PPLC", "PPLA", "PPLA2", "PPLA3", "PPLA4"}
    ]
    if len(administrative_centers) == 1:
        return administrative_centers[0]

    populations = sorted(
        (
            (float(result["population"]), result)
            for result in candidates
            if result.get("population") is not None
        ),
        key=lambda item: item[0],
        reverse=True,
    )
    if populations:
        largest_population, largest_result = populations[0]
        second_population = populations[1][0] if len(populations) > 1 else 0
        same_region = len(
            {
                (
                    str(result.get("country_code") or "").casefold(),
                    str(result.get("admin1") or "").casefold(),
                )
                for result in candidates
            }
        ) == 1
        if largest_population >= 10000 and (
            largest_population >= second_population * 2 or same_region
        ):
            return largest_result

    raise WeatherLocationAmbiguousError(
        city,
        [_candidate_label(result) for result in candidates[:5]],
    )


async def _geocode_nominatim(
    client: httpx.AsyncClient,
    city: str,
    language: str,
) -> dict[str, Any]:
    global _NOMINATIM_LAST_REQUEST
    cache_key = (city.casefold(), language)
    cached = _NOMINATIM_CACHE.get(cache_key)
    now = time.monotonic()
    if cached and cached[0] > now:
        if cached[1]:
            return _select_location(cached[1], city)
        raise WeatherLocationNotFoundError(city)

    async with _NOMINATIM_LOCK:
        cached = _NOMINATIM_CACHE.get(cache_key)
        now = time.monotonic()
        if cached and cached[0] > now:
            if cached[1]:
                return _select_location(cached[1], city)
            raise WeatherLocationNotFoundError(city)

        delay = 1.0 - (now - _NOMINATIM_LAST_REQUEST)
        if delay > 0:
            await asyncio.sleep(delay)
        _NOMINATIM_LAST_REQUEST = time.monotonic()
        try:
            response = await client.get(
                "https://nominatim.openstreetmap.org/search",
                params={
                    "q": city,
                    "format": "jsonv2",
                    "limit": 5,
                    "addressdetails": 1,
                    "accept-language": language,
                },
                headers={"User-Agent": _NOMINATIM_USER_AGENT},
            )
            response.raise_for_status()
            payload = response.json()
        except (httpx.HTTPError, ValueError) as exc:
            raise WeatherServiceUnavailableError() from exc

        results = []
        for item in payload:
            address = item.get("address") or {}
            results.append(
                {
                    "name": item.get("name") or city,
                    "latitude": item.get("lat"),
                    "longitude": item.get("lon"),
                    "address": address,
                    "country": address.get("country"),
                    "country_code": address.get("country_code"),
                    "admin1": address.get("state"),
                    "admin2": address.get("state_district") or address.get("county"),
                    "class": item.get("class"),
                    "type": item.get("type"),
                    "importance": item.get("importance"),
                }
            )
        ttl_seconds = 86400 if results else 900
        _NOMINATIM_CACHE[cache_key] = (
            time.monotonic() + ttl_seconds,
            results,
        )
        if not results:
            raise WeatherLocationNotFoundError(city)
        return _select_location(results, city)


async def _geocode_city(
    client: httpx.AsyncClient,
    city: str,
) -> tuple[float, float, str, Optional[str], str]:
    requested_city = city.strip()
    if not requested_city:
        raise WeatherLocationRequiredError()

    language = "ta" if _is_tamil(requested_city) else "en"
    try:
        resp = await client.get(
            "https://geocoding-api.open-meteo.com/v1/search",
            params={
                "name": requested_city,
                "count": 10,
                "language": language,
                "format": "json",
            },
        )
        resp.raise_for_status()
        results = resp.json().get("results") or []
    except (httpx.HTTPError, ValueError) as exc:
        raise WeatherServiceUnavailableError() from exc

    if results:
        result = _select_location(results, requested_city)
        geocoder_source = "open-meteo"
    else:
        result = await _geocode_nominatim(client, requested_city, language)
        geocoder_source = "openstreetmap"

    raw_lat = result.get("latitude")
    raw_lon = result.get("longitude")
    if raw_lat is None:
        raw_lat = result.get("lat")
    if raw_lon is None:
        raw_lon = result.get("lon")
    if raw_lat is None or raw_lon is None:
        raise WeatherLocationNotFoundError(city)
    result_lat = float(raw_lat)
    result_lon = float(raw_lon)
    location_name = str(result.get("name") or requested_city)
    timezone = result.get("timezone")
    return (
        result_lat,
        result_lon,
        location_name,
        str(timezone) if timezone else None,
        geocoder_source,
    )


async def get_live_weather(
    city: str = DEFAULT_CITY,
    lat: Optional[float] = None,
    lon: Optional[float] = None,
) -> dict:
    resolved_city = (city or DEFAULT_CITY).strip()
    use_cache = httpx.AsyncClient is _ORIGINAL_ASYNC_CLIENT
    cache_key = (resolved_city.casefold(), round(lat, 3) if lat is not None else None, round(lon, 3) if lon is not None else None)
    if use_cache:
        cached = _WEATHER_CACHE.get(cache_key)
        if cached and cached[0] > time.monotonic():
            return dict(cached[1])
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            timezone = None
            geocoder_source = "coordinates"
            if lat is None or lon is None:
                (
                    lat,
                    lon,
                    resolved_city,
                    timezone,
                    geocoder_source,
                ) = await _geocode_city(client, resolved_city)

            resp = await client.get(
                "https://api.open-meteo.com/v1/forecast",
                params={
                    "latitude": lat,
                    "longitude": lon,
                    "current": (
                        "temperature_2m,relative_humidity_2m,apparent_temperature,"
                        "precipitation,weather_code,wind_speed_10m"
                    ),
                    "daily": (
                        "weather_code,temperature_2m_max,temperature_2m_min,"
                        "precipitation_probability_max"
                    ),
                    "timezone": "auto",
                    "forecast_days": 5,
                },
            )
            resp.raise_for_status()
            payload = resp.json()
            current = payload.get("current") or {}
            daily = payload.get("daily") or {}

            if current.get("temperature_2m") is None:
                raise WeatherServiceUnavailableError()

            temp_c = round(float(current["temperature_2m"]), 1)
            feels_c = (
                round(float(current["apparent_temperature"]), 1)
                if current.get("apparent_temperature") is not None
                else None
            )
            humidity = (
                int(current["relative_humidity_2m"])
                if current.get("relative_humidity_2m") is not None
                else None
            )
            wind_kmh = (
                round(float(current["wind_speed_10m"]), 1)
                if current.get("wind_speed_10m") is not None
                else None
            )
            precip_mm = (
                round(float(current["precipitation"]), 1)
                if current.get("precipitation") is not None
                else None
            )
            wmo_code = (
                int(current["weather_code"])
                if current.get("weather_code") is not None
                else None
            )
            cond_en, cond_ta, emoji = _describe_wmo(wmo_code) if wmo_code is not None else (
                "Unavailable",
                "தகவல் இல்லை",
                "❔",
            )

            dates = daily.get("time") or []
            d_codes = daily.get("weather_code") or []
            d_max = daily.get("temperature_2m_max") or []
            d_min = daily.get("temperature_2m_min") or []
            d_rain = daily.get("precipitation_probability_max") or []

            forecast = []
            for idx, day_str in enumerate(dates):
                raw_code = d_codes[idx] if idx < len(d_codes) else None
                fc_code = int(raw_code) if raw_code is not None else None
                fc_en, fc_ta, fc_emoji = (
                    _describe_wmo(fc_code)
                    if fc_code is not None
                    else ("Unavailable", "தகவல் இல்லை", "❔")
                )
                forecast.append(
                    {
                        "date": day_str,
                        "condition_en": fc_en,
                        "condition_ta": fc_ta,
                        "emoji": fc_emoji,
                        "temp_max_c": (
                            round(float(d_max[idx]), 1)
                            if idx < len(d_max) and d_max[idx] is not None
                            else None
                        ),
                        "temp_min_c": (
                            round(float(d_min[idx]), 1)
                            if idx < len(d_min) and d_min[idx] is not None
                            else None
                        ),
                        "rain_chance": (
                            int(d_rain[idx])
                            if idx < len(d_rain) and d_rain[idx] is not None
                            else None
                        ),
                    }
                )

            today_rain = forecast[0]["rain_chance"] if forecast else None
            tip_en, tip_ta = _farming_tip(temp_c, today_rain, wmo_code)

            result = {
                "source": "open-meteo",
                "live": True,
                "location": resolved_city,
                "geocoder_source": geocoder_source,
                "latitude": lat,
                "longitude": lon,
                "timezone": timezone or payload.get("timezone"),
                "temp_c": temp_c,
                "temperature": f"{round(temp_c)}°C",
                "feels_like_c": feels_c,
                "humidity_percent": humidity,
                "humidity": f"{humidity}%" if humidity is not None else None,
                "wind_kmh": wind_kmh,
                "precipitation_mm": precip_mm,
                "rain_chance": today_rain,
                "weather_code": wmo_code,
                "condition_en": cond_en,
                "condition_ta": cond_ta,
                "condition": f"{cond_ta} ({cond_en})",
                "emoji": emoji,
                "farming_tip_en": tip_en,
                "farming_tip_ta": tip_ta,
                "forecast": forecast,
            }
            if use_cache:
                _WEATHER_CACHE[cache_key] = (time.monotonic() + 300.0, result)
            return result
    except WeatherQueryError:
        raise
    except (httpx.HTTPError, ValueError, KeyError, TypeError) as exc:
        raise WeatherServiceUnavailableError() from exc


def is_weather_query(query: str) -> bool:
    normalized_query = query.casefold()
    return any(term in normalized_query for term in _WEATHER_TERMS)


async def get_weather_for_query(query: str) -> Optional[dict]:
    if not is_weather_query(query):
        return None

    location = _extract_location(query)
    if not location:
        raise WeatherLocationRequiredError()

    lookup_name = _TAMIL_LOCATION_ALIASES.get(location, location)
    weather = await get_live_weather(city=lookup_name)
    if not weather.get("live"):
        raise WeatherServiceUnavailableError()
    return weather


def format_weather_answer(weather: dict, language: str) -> str:
    is_tamil = language == "ta"
    condition = weather["condition_ta" if is_tamil else "condition_en"]
    parts = []
    if is_tamil:
        parts.append(
            f'{weather["location"]} நேரடி வானிலை: தற்போது {condition}, '
            f'{weather["temp_c"]}°C.'
        )
        if weather.get("feels_like_c") is not None:
            parts.append(f'உணரப்படும் வெப்பநிலை {weather["feels_like_c"]}°C.')
        if weather.get("humidity_percent") is not None:
            parts.append(f'ஈரப்பதம் {weather["humidity_percent"]}%.')
        if weather.get("wind_kmh") is not None:
            parts.append(f'காற்றின் வேகம் {weather["wind_kmh"]} கிமீ/மணி.')
    else:
        parts.append(
            f'{weather["location"]} live weather: currently {condition}, '
            f'{weather["temp_c"]}°C.'
        )
        if weather.get("feels_like_c") is not None:
            parts.append(f'Feels like {weather["feels_like_c"]}°C.')
        if weather.get("humidity_percent") is not None:
            parts.append(f'Humidity {weather["humidity_percent"]}%.')
        if weather.get("wind_kmh") is not None:
            parts.append(f'Wind {weather["wind_kmh"]} km/h.')

    forecast = weather.get("forecast") or []
    today = forecast[0] if forecast else None
    if today:
        today_condition = today["condition_ta" if is_tamil else "condition_en"]
        if is_tamil:
            today_parts = [f'இன்றைய முன்னறிவிப்பு: {today_condition}.']
            if today.get("temp_max_c") is not None:
                today_parts.append(f'அதிகபட்சம் {today["temp_max_c"]}°C.')
            if today.get("temp_min_c") is not None:
                today_parts.append(f'குறைந்தபட்சம் {today["temp_min_c"]}°C.')
            if today.get("rain_chance") is not None:
                today_parts.append(f'மழை வாய்ப்பு {today["rain_chance"]}%.')
        else:
            today_parts = [f"Today's forecast: {today_condition}."]
            if today.get("temp_max_c") is not None:
                today_parts.append(f'High {today["temp_max_c"]}°C.')
            if today.get("temp_min_c") is not None:
                today_parts.append(f'Low {today["temp_min_c"]}°C.')
            if today.get("rain_chance") is not None:
                today_parts.append(f'Rain probability {today["rain_chance"]}%.')
        parts.extend(today_parts)

    if len(forecast) > 1:
        upcoming = forecast[1]
        upcoming_condition = upcoming["condition_ta" if is_tamil else "condition_en"]
        if is_tamil:
            parts.append(
                f'அடுத்த முன்னறிவிப்பு ({upcoming["date"]}): {upcoming_condition}.'
            )
        else:
            parts.append(
                f'Next forecast ({upcoming["date"]}): {upcoming_condition}.'
            )
    return " ".join(parts)


async def get_weather_context(query: str) -> Optional[str]:
    weather = await get_weather_for_query(query)
    if weather is None:
        return None
    forecast = weather.get("forecast") or []
    today = forecast[0] if forecast else {}
    return (
        "Verified live weather data from Open-Meteo for "
        f"{weather['location']}: current condition {weather['condition_en']}, "
        f"temperature {weather['temp_c']} °C, feels like "
        f"{weather.get('feels_like_c')}, humidity "
        f"{weather.get('humidity_percent')}, wind {weather.get('wind_kmh')} km/h, "
        f"today's rain probability {today.get('rain_chance')}. "
        "Answer using only these live values, name the requested location, "
        "do not invent missing weather details, and do not claim support is limited to one city."
    )
