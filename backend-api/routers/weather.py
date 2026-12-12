from typing import Optional
from fastapi import APIRouter, HTTPException

from services.weather_service import WeatherQueryError, get_live_weather

router = APIRouter(prefix="/api/weather", tags=["weather"])


@router.get("")
async def weather_forecast(
    city: str = "Thanjavur",
    lat: Optional[float] = None,
    lon: Optional[float] = None,
    language: str = "en",
):
    try:
        return await get_live_weather(city=city, lat=lat, lon=lon)
    except WeatherQueryError as exc:
        raise HTTPException(
            status_code=exc.status_code,
            detail=exc.localized_message(language),
        ) from exc
