import asyncio

import pytest

from services import weather_service


@pytest.mark.parametrize(
    ("query", "expected_location"),
    [
        ("What is the weather in Ramanathapuram?", "Ramanathapuram"),
        ("Weather in Thanjavur?", "Thanjavur"),
        ("Will it rain in Chennai today?", "Chennai"),
        ("What is the temperature in Madurai?", "Madurai"),
        ("Ramanathapuram weather", "Ramanathapuram"),
        ("ராமநாதபுரத்தில் வானிலை எப்படி இருக்கு?", "Ramanathapuram"),
        ("தஞ்சாவூரில் மழை பெய்யுமா?", "Thanjavur"),
        ("சென்னையில் இன்றைய வெப்பநிலை என்ன?", "Chennai"),
    ],
)
def test_extracts_requested_english_and_tamil_locations(query, expected_location):
    assert weather_service.is_weather_query(query)
    assert weather_service._extract_location(query) == expected_location


def test_weather_question_without_location_does_not_use_default(monkeypatch):
    async def unexpected_weather(city):
        raise AssertionError(f"Unexpected default city lookup: {city}")

    monkeypatch.setattr(weather_service, "get_live_weather", unexpected_weather)
    with pytest.raises(weather_service.WeatherLocationRequiredError):
        asyncio.run(weather_service.get_weather_for_query("What is the weather today?"))


def test_requested_city_is_passed_to_live_weather(monkeypatch):
    requested_cities = []
    expected_weather = {
        "live": True,
        "location": "Ramanathapuram",
        "temp_c": 31.0,
        "condition_en": "Clear Sky",
        "condition_ta": "தெளிவான வானம்",
        "feels_like_c": 33.0,
        "humidity_percent": 60,
        "wind_kmh": 8.0,
        "rain_chance": 10,
        "forecast": [],
    }

    async def live_weather(city):
        requested_cities.append(city)
        return expected_weather

    monkeypatch.setattr(weather_service, "get_live_weather", live_weather)
    result = asyncio.run(
        weather_service.get_weather_for_query(
            "What is the weather in Ramanathapuram?"
        )
    )

    assert requested_cities == ["Ramanathapuram"]
    assert result["location"] == "Ramanathapuram"


def test_weather_context_names_the_requested_location(monkeypatch):
    async def live_weather(city):
        assert city == "Ramanathapuram"
        return {
            "live": True,
            "location": "Ramanathapuram",
            "temp_c": 31.0,
            "condition_en": "Clear Sky",
            "feels_like_c": 33.0,
            "humidity_percent": 60,
            "wind_kmh": 8.0,
            "forecast": [{"rain_chance": 10}],
        }

    monkeypatch.setattr(weather_service, "get_live_weather", live_weather)
    context = asyncio.run(
        weather_service.get_weather_context(
            "What is the weather in Ramanathapuram?"
        )
    )

    assert "Ramanathapuram" in context
    assert "the default location" not in context
    assert "do not claim support is limited to one city" in context


def test_ambiguous_place_name_requires_clarification():
    matches = [
        {
            "name": "Springfield",
            "latitude": 39.8,
            "longitude": -89.6,
            "feature_code": "PPL",
            "country_code": "US",
            "country": "United States",
            "admin1": "Illinois",
            "population": 114394,
        },
        {
            "name": "Springfield",
            "latitude": 37.2,
            "longitude": -93.3,
            "feature_code": "PPL",
            "country_code": "US",
            "country": "United States",
            "admin1": "Missouri",
            "population": 169176,
        },
    ]

    with pytest.raises(weather_service.WeatherLocationAmbiguousError) as error:
        weather_service._select_location(matches, "Springfield")

    assert "Illinois" in error.value.message_en
    assert "Missouri" in error.value.message_en


def test_unknown_place_does_not_fall_back_to_thanjavur():
    with pytest.raises(weather_service.WeatherLocationNotFoundError):
        weather_service._select_location([], "Unknown Place")


def test_weather_formatter_does_not_invent_unavailable_rain_probability():
    answer = weather_service.format_weather_answer(
        {
            "location": "Chennai",
            "temp_c": 30.0,
            "condition_en": "Clear Sky",
            "condition_ta": "தெளிவான வானம்",
            "feels_like_c": None,
            "humidity_percent": None,
            "wind_kmh": None,
            "forecast": [
                {
                    "condition_en": "Clear Sky",
                    "condition_ta": "தெளிவான வானம்",
                    "temp_max_c": None,
                    "temp_min_c": None,
                    "rain_chance": None,
                }
            ],
        },
        "en",
    )

    assert "Chennai" in answer
    assert "30.0°C" in answer
    assert "Rain probability" not in answer
    assert "0%" not in answer


def test_geocoder_uses_automatic_timezone_and_preserves_live_values(monkeypatch):
    calls = []

    class Response:
        def __init__(self, data):
            self.data = data

        def raise_for_status(self):
            return None

        def json(self):
            return self.data

    class Client:
        def __init__(self, timeout):
            pass

        async def __aenter__(self):
            return self

        async def __aexit__(self, exc_type, exc_value, traceback):
            return False

        async def get(self, url, params=None, headers=None):
            calls.append((url, params, headers))
            if "geocoding" in url:
                return Response(
                    {
                        "results": [
                            {
                                "name": "Chennai",
                                "latitude": 13.08784,
                                "longitude": 80.27847,
                                "timezone": "Asia/Kolkata",
                            }
                        ]
                    }
                )
            return Response(
                {
                    "timezone": "Asia/Kolkata",
                    "current": {
                        "temperature_2m": 32.2,
                        "relative_humidity_2m": 61,
                        "apparent_temperature": 35.0,
                        "precipitation": 0.0,
                        "weather_code": 2,
                        "wind_speed_10m": 10.5,
                    },
                    "daily": {
                        "time": ["2026-07-14"],
                        "weather_code": [2],
                        "temperature_2m_max": [34.0],
                        "temperature_2m_min": [27.0],
                        "precipitation_probability_max": [None],
                    },
                }
            )

    monkeypatch.setattr(weather_service.httpx, "AsyncClient", Client)
    result = asyncio.run(weather_service.get_live_weather(city="Chennai"))

    forecast_call = calls[1]
    assert forecast_call[1]["timezone"] == "auto"
    assert result["location"] == "Chennai"
    assert result["temp_c"] == 32.2
    assert result["feels_like_c"] == 35.0
    assert result["rain_chance"] is None
    assert result["forecast"][0]["rain_chance"] is None
