import os
import sys
from pathlib import Path

_BACKEND_DIR = str(Path(__file__).resolve().parent)
if _BACKEND_DIR not in sys.path:
    sys.path.insert(0, _BACKEND_DIR)

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

load_dotenv()

from database import init_db
from routers import (
    agriculture,
    analytics,
    app_update,
    auth,
    chat,
    health,
    history,
    location,
    notifications,
    ocr,
    offline,
    profile,
    saved,
    schemes,
    voice,
    weather,
)
from services.ai_service import is_ai_configured, is_groq_configured
from services.weather_service import get_live_weather
from utils.security import is_firebase_configured

init_db()

app = FastAPI(title="Namma AI Backend", version="2.0.0")

allowed_origins_env = os.getenv("ALLOWED_ORIGINS", "*").strip()
allowed_origins = (
    ["*"]
    if allowed_origins_env == "*"
    else [o.strip() for o in allowed_origins_env.split(",") if o.strip()]
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=allowed_origins != ["*"],
    allow_methods=["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)

app.include_router(auth.router)
app.include_router(profile.router)
app.include_router(chat.router)
app.include_router(history.router)
app.include_router(agriculture.router)
app.include_router(schemes.router)
app.include_router(health.router)
app.include_router(voice.router)
app.include_router(ocr.router)
app.include_router(saved.router)
app.include_router(notifications.router)
app.include_router(analytics.router)
app.include_router(location.router)
app.include_router(offline.router)
app.include_router(app_update.router)
app.include_router(weather.router)


@app.get("/")
def root():
    return {
        "app": "Namma AI Backend",
        "version": "2.0.1",
        "status": "running",
        "health": "/health",
        "docs": "/docs",
    }


@app.get("/health")
def server_health():
    return {
        "status": "ok",
        "service": "namma-ai-backend",
        "ai_configured": is_ai_configured(),
        "groq_configured": is_groq_configured(),
        "firebase_configured": is_firebase_configured(),
    }


@app.get("/api/services/daily")
async def get_daily_services(city: str = "Thanjavur"):
    live_weather = await get_live_weather(city=city)
    return {
        "weather": {
            "location": live_weather["location"],
            "temperature": live_weather["temperature"],
            "temp_c": live_weather["temp_c"],
            "condition": live_weather["condition"],
            "humidity": live_weather["humidity"],
            "wind_kmh": live_weather["wind_kmh"],
            "rain_chance": live_weather["rain_chance"],
            "emoji": live_weather["emoji"],
            "forecast": live_weather["farming_tip_ta"],
            "live": live_weather["live"],
        },
        "power_cuts": {
            "status": "வழக்கமான விநியோகம் (Normal Supply)",
            "scheduled": "இன்று மின்தடை இல்லை (No scheduled power cuts today)",
        },
        "services": [
            {"id": "bus", "title": "Bus Timing", "title_ta": "பேருந்து நேரம்", "info": "Thanjavur - Kumbakonam every 15 mins"},
            {"id": "phc", "title": "PHC Clinic", "title_ta": "ஆரம்ப சுகாதார நிலையம்", "info": "Open 8:00 AM - 4:00 PM (24x7 Delivery)"},
            {"id": "esevai", "title": "e-Sevai", "title_ta": "இ-சேவை மையம்", "info": "Aadhaar, Patta, Income & Community certificates"},
            {"id": "eb", "title": "TANGEDCO", "title_ta": "மின்சார வாரியம்", "info": "Helpline: 94987-94987"},
        ],
    }
