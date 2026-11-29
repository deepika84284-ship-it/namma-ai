from typing import Optional
import httpx

DEFAULT_LAT = 10.7870
DEFAULT_LON = 79.1378
DEFAULT_CITY = "Thanjavur"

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
    return WMO_CONDITIONS.get(code, ("Partly Cloudy", "பகுதி மேகமூட்டம்", "🌤️"))


def _farming_tip(temp_c: float, rain_prob: int, code: int) -> tuple[str, str]:
    if code >= 61 or rain_prob >= 60:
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


async def _geocode_city(client: httpx.AsyncClient, city: str) -> tuple[float, float, str]:
    try:
        resp = await client.get(
            "https://geocoding-api.open-meteo.com/v1/search",
            params={"name": city, "count": 1, "language": "en", "format": "json"},
        )
        if resp.status_code == 200:
            results = resp.json().get("results") or []
            if results:
                first = results[0]
                return (
                    float(first["latitude"]),
                    float(first["longitude"]),
                    str(first.get("name") or city),
                )
    except Exception:
        pass
    return DEFAULT_LAT, DEFAULT_LON, city or DEFAULT_CITY


async def get_live_weather(
    city: str = DEFAULT_CITY,
    lat: Optional[float] = None,
    lon: Optional[float] = None,
) -> dict:
    resolved_city = (city or DEFAULT_CITY).strip()
    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            if lat is None or lon is None:
                lat, lon, resolved_city = await _geocode_city(client, resolved_city)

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
                    "timezone": "Asia/Kolkata",
                    "forecast_days": 5,
                },
            )
            resp.raise_for_status()
            payload = resp.json()

        current = payload.get("current") or {}
        daily = payload.get("daily") or {}

        temp_c = round(float(current.get("temperature_2m", 30.0)), 1)
        feels_c = round(float(current.get("apparent_temperature", temp_c)), 1)
        humidity = int(current.get("relative_humidity_2m", 70))
        wind_kmh = round(float(current.get("wind_speed_10m", 8.0)), 1)
        precip_mm = round(float(current.get("precipitation", 0.0)), 1)
        wmo_code = int(current.get("weather_code", 2))
        cond_en, cond_ta, emoji = _describe_wmo(wmo_code)

        dates = daily.get("time") or []
        d_codes = daily.get("weather_code") or []
        d_max = daily.get("temperature_2m_max") or []
        d_min = daily.get("temperature_2m_min") or []
        d_rain = daily.get("precipitation_probability_max") or []

        forecast = []
        for idx, day_str in enumerate(dates):
            fc_code = int(d_codes[idx]) if idx < len(d_codes) else wmo_code
            fc_en, fc_ta, fc_emoji = _describe_wmo(fc_code)
            forecast.append(
                {
                    "date": day_str,
                    "condition_en": fc_en,
                    "condition_ta": fc_ta,
                    "emoji": fc_emoji,
                    "temp_max_c": round(float(d_max[idx]), 1) if idx < len(d_max) else temp_c,
                    "temp_min_c": round(float(d_min[idx]), 1) if idx < len(d_min) else temp_c - 5,
                    "rain_chance": int(d_rain[idx]) if idx < len(d_rain) and d_rain[idx] is not None else 0,
                }
            )

        today_rain = forecast[0]["rain_chance"] if forecast else 0
        tip_en, tip_ta = _farming_tip(temp_c, today_rain, wmo_code)

        return {
            "source": "open-meteo",
            "live": True,
            "location": resolved_city,
            "latitude": lat,
            "longitude": lon,
            "temp_c": temp_c,
            "temperature": f"{round(temp_c)}°C",
            "feels_like_c": feels_c,
            "humidity_percent": humidity,
            "humidity": f"{humidity}%",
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
    except Exception:
        return {
            "source": "fallback",
            "live": False,
            "location": resolved_city,
            "latitude": lat or DEFAULT_LAT,
            "longitude": lon or DEFAULT_LON,
            "temp_c": 30.0,
            "temperature": "30°C",
            "feels_like_c": 32.0,
            "humidity_percent": 72,
            "humidity": "72%",
            "wind_kmh": 10.0,
            "precipitation_mm": 0.0,
            "rain_chance": 20,
            "weather_code": 2,
            "condition_en": "Partly Cloudy",
            "condition_ta": "பகுதி மேகமூட்டம்",
            "condition": "பகுதி மேகமூட்டம் (Partly Cloudy)",
            "emoji": "⛅",
            "farming_tip_en": "Favorable weather for routine field inspection and irrigation.",
            "farming_tip_ta": "வயல் கண்காணிப்பு மற்றும் நீர் பாய்ச்சலுக்கு ஏற்ற வானிலை.",
            "forecast": [],
        }
