from typing import Optional
from fastapi import APIRouter

from services.weather_service import get_live_weather

router = APIRouter(prefix="/api/weather", tags=["weather"])


@router.get("")
async def weather_forecast(
    city: str = "Thanjavur",
    lat: Optional[float] = None,
    lon: Optional[float] = None,
):
    return await get_live_weather(city=city, lat=lat, lon=lon)
