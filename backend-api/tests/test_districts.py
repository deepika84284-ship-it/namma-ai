from fastapi.testclient import TestClient

from main import app
from services import weather_service
from utils.districts import TAMIL_NADU_DISTRICTS, nearest_district, resolve_district

client = TestClient(app)

EXPECTED_38 = [
    "Ariyalur", "Chengalpattu", "Chennai", "Coimbatore", "Cuddalore",
    "Dharmapuri", "Dindigul", "Erode", "Kallakurichi", "Kancheepuram",
    "Kanniyakumari", "Karur", "Krishnagiri", "Madurai", "Mayiladuthurai",
    "Nagapattinam", "Namakkal", "Nilgiris", "Perambalur", "Pudukkottai",
    "Ramanathapuram", "Ranipet", "Salem", "Sivaganga", "Tenkasi",
    "Thanjavur", "Theni", "Thoothukudi", "Tiruchirappalli", "Tirunelveli",
    "Tirupathur", "Tiruppur", "Tiruvallur", "Tiruvannamalai", "Tiruvarur",
    "Vellore", "Viluppuram", "Virudhunagar",
]


def test_all_38_districts_present_and_searchable():
    res = client.get("/api/location/districts")
    assert res.status_code == 200
    body = res.json()
    assert body["total"] == 38
    names = [d["name"] for d in body["districts"]]
    assert names == EXPECTED_38

    for d in TAMIL_NADU_DISTRICTS:
        assert resolve_district(d["name"])["name"] == d["name"]
        assert resolve_district(d["name_ta"])["name"] == d["name"]
        en_search = client.get("/api/location/districts", params={"q": d["name"]}).json()["districts"]
        assert any(item["name"] == d["name"] for item in en_search)
        ta_search = client.get("/api/location/districts", params={"q": d["name_ta"]}).json()["districts"]
        assert any(item["name"] == d["name"] for item in ta_search)


def test_nearby_services_no_thanjavur_fallback_and_gps_detection():
    # Madurai has no seeded centers -> must return [] and honest message, never Thanjavur
    res_madurai = client.get("/api/location/nearby", params={"district": "Madurai"})
    assert res_madurai.status_code == 200
    body_m = res_madurai.json()
    assert body_m["user_location"]["district_name"] == "Madurai"
    assert body_m["nearby_centers"] == []
    assert "Madurai" in body_m["message"]

    # GPS coordinates for Chennai -> must detect Chennai, not Thanjavur
    res_gps = client.get("/api/location/nearby", params={"lat": 13.0827, "lon": 80.2707})
    assert res_gps.status_code == 200
    body_g = res_gps.json()
    assert body_g["user_location"]["gps_detected"] is True
    assert body_g["user_location"]["district_name"] == "Chennai"

    # Thanjavur centers sorted by distance_km
    res_tnj = client.get("/api/location/nearby", params={"district": "Thanjavur"})
    assert res_tnj.status_code == 200
    centers = res_tnj.json()["nearby_centers"]
    assert len(centers) >= 1
    distances = [c["distance_km"] for c in centers]
    assert distances == sorted(distances)


def test_all_38_districts_extract_in_weather_queries():
    for d in TAMIL_NADU_DISTRICTS:
        q_en = f"What is the weather in {d['name']}?"
        assert weather_service._extract_location(q_en) == d["name"]
        q_ta = f"{d['name_ta']} வானிலை எப்படி இருக்கு?"
        assert weather_service._extract_location(q_ta) == d["name"]
        assert nearest_district(d["lat"], d["lon"])["name"] == d["name"]
