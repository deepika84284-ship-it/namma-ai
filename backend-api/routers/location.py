from typing import Optional
from fastapi import APIRouter

from database import get_conn
from utils.districts import (
    TAMIL_NADU_DISTRICTS,
    haversine_km,
    nearest_district,
    resolve_district,
    search_districts,
)

router = APIRouter(prefix="/api/location", tags=["location"])


@router.get("/districts")
def list_districts(q: Optional[str] = None):
    items = search_districts(q)
    return {
        "state": "Tamil Nadu",
        "total": len(TAMIL_NADU_DISTRICTS),
        "districts": items,
    }


@router.get("/nearby")
def get_nearby_services(
    category: Optional[str] = None,
    district: Optional[str] = None,
    locality: Optional[str] = None,
    q: Optional[str] = None,
    lat: Optional[float] = None,
    lon: Optional[float] = None,
):
    resolved_district = resolve_district(district)
    if resolved_district is None and lat is not None and lon is not None:
        resolved_district = nearest_district(lat, lon)

    selected_name = resolved_district["name"] if resolved_district else (district or "").strip()
    selected_ta = resolved_district["name_ta"] if resolved_district else selected_name
    ref_lat = lat if lat is not None else (resolved_district["lat"] if resolved_district else None)
    ref_lon = lon if lon is not None else (resolved_district["lon"] if resolved_district else None)

    conn = get_conn()
    sql = "SELECT * FROM nearby_centers WHERE 1=1"
    params: list[object] = []
    if category and category != "all":
        sql += " AND category = ?"
        params.append(category)
    if selected_name:
        sql += " AND LOWER(COALESCE(district, '')) = LOWER(?)"
        params.append(selected_name)
    locality_filter = (locality or q or "").strip()
    if locality_filter:
        like = f"%{locality_filter}%"
        sql += " AND (LOWER(COALESCE(locality, '')) LIKE LOWER(?) OR LOWER(address) LIKE LOWER(?) OR LOWER(name) LIKE LOWER(?) OR name_ta LIKE ?)"
        params.extend([like, like, like, like])
    sql += " ORDER BY id ASC"
    rows = [dict(r) for r in conn.execute(sql, tuple(params)).fetchall()]
    conn.close()

    for row in rows:
        r_lat = row.get("latitude")
        r_lon = row.get("longitude")
        if ref_lat is not None and ref_lon is not None and r_lat is not None and r_lon is not None:
            km = haversine_km(ref_lat, ref_lon, float(r_lat), float(r_lon))
            row["distance_km"] = km
            row["distance"] = f"{km} km"
        else:
            try:
                row["distance_km"] = float(str(row.get("distance", "9999")).split()[0])
            except (ValueError, IndexError):
                row["distance_km"] = 9999.0

    rows.sort(key=lambda item: item.get("distance_km", 9999.0))

    display_district = (
        f"{selected_name}, Tamil Nadu" if selected_name else "All Tamil Nadu Districts"
    )
    empty_msg = None
    empty_msg_ta = None
    if not rows:
        target_label = selected_name or "the selected area"
        target_label_ta = selected_ta or "தேர்ந்தெடுக்கப்பட்ட பகுதி"
        empty_msg = f"No registered service centers are available in {target_label} yet."
        empty_msg_ta = f"{target_label_ta} மாவட்டத்தில் பதிவு செய்யப்பட்ட சேவை மையங்கள் இன்னும் இல்லை."

    return {
        "user_location": {
            "latitude": ref_lat,
            "longitude": ref_lon,
            "district": display_district,
            "district_name": selected_name or None,
            "district_name_ta": selected_ta or None,
            "gps_detected": lat is not None and lon is not None,
        },
        "nearby_centers": rows,
        "message": empty_msg,
        "message_ta": empty_msg_ta,
    }
