from typing import Optional
from fastapi import APIRouter

from database import get_conn

router = APIRouter(prefix="/api/location", tags=["location"])


@router.get("/nearby")
def get_nearby_services(
    category: Optional[str] = None,
    lat: Optional[float] = None,
    lon: Optional[float] = None,
):
    conn = get_conn()
    if category and category != "all":
        rows = conn.execute(
            "SELECT * FROM nearby_centers WHERE category = ? ORDER BY id ASC",
            (category,),
        ).fetchall()
    else:
        rows = conn.execute("SELECT * FROM nearby_centers ORDER BY id ASC").fetchall()
    conn.close()

    return {
        "user_location": {
            "latitude": lat or 10.7870,
            "longitude": lon or 79.1378,
            "district": "Thanjavur, Tamil Nadu",
        },
        "nearby_centers": [dict(r) for r in rows],
    }
