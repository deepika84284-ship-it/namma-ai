import math
from typing import Any, Optional

TAMIL_NADU_DISTRICTS: list[dict[str, Any]] = [
    {"name": "Ariyalur", "name_ta": "அரியலூர்", "lat": 11.1401, "lon": 79.0786, "aliases": ["அரியலூர்"]},
    {"name": "Chengalpattu", "name_ta": "செங்கல்பட்டு", "lat": 12.6921, "lon": 79.9760, "aliases": ["செங்கல்பட்டு"]},
    {"name": "Chennai", "name_ta": "சென்னை", "lat": 13.0827, "lon": 80.2707, "aliases": ["சென்னை", "madras"]},
    {"name": "Coimbatore", "name_ta": "கோயம்புத்தூர்", "lat": 11.0168, "lon": 76.9558, "aliases": ["கோயம்புத்தூர்", "கோவை", "kovai"]},
    {"name": "Cuddalore", "name_ta": "கடலூர்", "lat": 11.7480, "lon": 79.7714, "aliases": ["கடலூர்"]},
    {"name": "Dharmapuri", "name_ta": "தருமபுரி", "lat": 12.1211, "lon": 78.1582, "aliases": ["தருமபுரி", "தர்மபுரி"]},
    {"name": "Dindigul", "name_ta": "திண்டுக்கல்", "lat": 10.3624, "lon": 77.9695, "aliases": ["திண்டுக்கல்"]},
    {"name": "Erode", "name_ta": "ஈரோடு", "lat": 11.3410, "lon": 77.7172, "aliases": ["ஈரோடு"]},
    {"name": "Kallakurichi", "name_ta": "கள்ளக்குறிச்சி", "lat": 11.7384, "lon": 78.9639, "aliases": ["கள்ளக்குறிச்சி"]},
    {"name": "Kancheepuram", "name_ta": "காஞ்சிபுரம்", "lat": 12.8185, "lon": 79.6947, "aliases": ["காஞ்சிபுரம்", "kanchipuram"]},
    {"name": "Kanniyakumari", "name_ta": "கன்னியாகுமரி", "lat": 8.0883, "lon": 77.5385, "aliases": ["கன்னியாகுமரி", "kanyakumari", "nagercoil"]},
    {"name": "Karur", "name_ta": "கரூர்", "lat": 10.9601, "lon": 78.0766, "aliases": ["கரூர்"]},
    {"name": "Krishnagiri", "name_ta": "கிருஷ்ணகிரி", "lat": 12.5186, "lon": 78.2137, "aliases": ["கிருஷ்ணகிரி"]},
    {"name": "Madurai", "name_ta": "மதுரை", "lat": 9.9252, "lon": 78.1198, "aliases": ["மதுரை"]},
    {"name": "Mayiladuthurai", "name_ta": "மயிலாடுதுறை", "lat": 11.1018, "lon": 79.6520, "aliases": ["மயிலாடுதுறை"]},
    {"name": "Nagapattinam", "name_ta": "நாகப்பட்டினம்", "lat": 10.7672, "lon": 79.8449, "aliases": ["நாகப்பட்டினம்", "நாகை"]},
    {"name": "Namakkal", "name_ta": "நாமக்கல்", "lat": 11.2189, "lon": 78.1674, "aliases": ["நாமக்கல்"]},
    {"name": "Nilgiris", "name_ta": "நீலகிரி", "lat": 11.4102, "lon": 76.6950, "aliases": ["நீலகிரி", "ooty", "udhagamandalam", "ஊட்டி"]},
    {"name": "Perambalur", "name_ta": "பெரம்பலூர்", "lat": 11.2342, "lon": 78.8807, "aliases": ["பெரம்பலூர்"]},
    {"name": "Pudukkottai", "name_ta": "புதுக்கோட்டை", "lat": 10.3797, "lon": 78.8208, "aliases": ["புதுக்கோட்டை"]},
    {"name": "Ramanathapuram", "name_ta": "இராமநாதபுரம்", "lat": 9.3639, "lon": 78.8395, "aliases": ["இராமநாதபுரம்", "ராமநாதபுரம்", "ramnad"]},
    {"name": "Ranipet", "name_ta": "இராணிப்பேட்டை", "lat": 12.9229, "lon": 79.3333, "aliases": ["இராணிப்பேட்டை", "ராணிப்பேட்டை"]},
    {"name": "Salem", "name_ta": "சேலம்", "lat": 11.6643, "lon": 78.1460, "aliases": ["சேலம்"]},
    {"name": "Sivaganga", "name_ta": "சிவகங்கை", "lat": 9.8433, "lon": 78.4809, "aliases": ["சிவகங்கை", "sivagangai"]},
    {"name": "Tenkasi", "name_ta": "தென்காசி", "lat": 8.9594, "lon": 77.3161, "aliases": ["தென்காசி"]},
    {"name": "Thanjavur", "name_ta": "தஞ்சாவூர்", "lat": 10.7870, "lon": 79.1378, "aliases": ["தஞ்சாவூர்", "தஞ்சை", "tanjore"]},
    {"name": "Theni", "name_ta": "தேனி", "lat": 10.0104, "lon": 77.4768, "aliases": ["தேனி"]},
    {"name": "Thoothukudi", "name_ta": "தூத்துக்குடி", "lat": 8.7642, "lon": 78.1348, "aliases": ["தூத்துக்குடி", "tuticorin"]},
    {"name": "Tiruchirappalli", "name_ta": "திருச்சிராப்பள்ளி", "lat": 10.7905, "lon": 78.7047, "aliases": ["திருச்சிராப்பள்ளி", "திருச்சி", "trichy", "tiruchy"]},
    {"name": "Tirunelveli", "name_ta": "திருநெல்வேலி", "lat": 8.7139, "lon": 77.7567, "aliases": ["திருநெல்வேலி", "நெல்லை", "nellai"]},
    {"name": "Tirupathur", "name_ta": "திருப்பத்தூர்", "lat": 12.4950, "lon": 78.5678, "aliases": ["திருப்பத்தூர்", "tirupattur"]},
    {"name": "Tiruppur", "name_ta": "திருப்பூர்", "lat": 11.1085, "lon": 77.3411, "aliases": ["திருப்பூர்", "tirupur"]},
    {"name": "Tiruvallur", "name_ta": "திருவள்ளூர்", "lat": 13.1439, "lon": 79.9086, "aliases": ["திருவள்ளூர்", "thiruvallur"]},
    {"name": "Tiruvannamalai", "name_ta": "திருவண்ணாமலை", "lat": 12.2253, "lon": 79.0747, "aliases": ["திருவண்ணாமலை", "thiruvannamalai"]},
    {"name": "Tiruvarur", "name_ta": "திருவாரூர்", "lat": 10.7661, "lon": 79.6344, "aliases": ["திருவாரூர்", "thiruvarur"]},
    {"name": "Vellore", "name_ta": "வேலூர்", "lat": 12.9165, "lon": 79.1325, "aliases": ["வேலூர்"]},
    {"name": "Viluppuram", "name_ta": "விழுப்புரம்", "lat": 11.9401, "lon": 79.4861, "aliases": ["விழுப்புரம்", "villupuram"]},
    {"name": "Virudhunagar", "name_ta": "விருதுநகர்", "lat": 9.5680, "lon": 77.9624, "aliases": ["விருதுநகர்"]},
]

_ALIAS_MAP: dict[str, dict[str, Any]] = {}
for _d in TAMIL_NADU_DISTRICTS:
    _ALIAS_MAP[_d["name"].casefold()] = _d
    _ALIAS_MAP[_d["name_ta"]] = _d
    for _alias in _d["aliases"]:
        _ALIAS_MAP[_alias.casefold()] = _d


def resolve_district(query: Optional[str]) -> Optional[dict[str, Any]]:
    if not query:
        return None
    cleaned = query.split(",")[0].strip().casefold()
    if not cleaned:
        return None
    if cleaned in _ALIAS_MAP:
        return _ALIAS_MAP[cleaned]
    for key, district in _ALIAS_MAP.items():
        if key in cleaned or cleaned in key:
            return district
    return None


def search_districts(query: Optional[str] = None) -> list[dict[str, Any]]:
    if not query or not query.strip():
        return [
            {
                "name": d["name"],
                "name_ta": d["name_ta"],
                "lat": d["lat"],
                "lon": d["lon"],
            }
            for d in TAMIL_NADU_DISTRICTS
        ]
    q = query.strip().casefold()
    matches = []
    for d in TAMIL_NADU_DISTRICTS:
        haystack = [d["name"].casefold(), d["name_ta"], *(a.casefold() for a in d["aliases"])]
        if any(q in item for item in haystack):
            matches.append(
                {
                    "name": d["name"],
                    "name_ta": d["name_ta"],
                    "lat": d["lat"],
                    "lon": d["lon"],
                }
            )
    return matches


def haversine_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6371.0
    d_lat = math.radians(lat2 - lat1)
    d_lon = math.radians(lon2 - lon1)
    a = (
        math.sin(d_lat / 2) ** 2
        + math.cos(math.radians(lat1))
        * math.cos(math.radians(lat2))
        * math.sin(d_lon / 2) ** 2
    )
    return round(2 * r * math.asin(math.sqrt(a)), 2)


def nearest_district(lat: float, lon: float) -> dict[str, Any]:
    return min(
        TAMIL_NADU_DISTRICTS,
        key=lambda d: haversine_km(lat, lon, float(d["lat"]), float(d["lon"])),
    )


def tamil_district_aliases() -> dict[str, str]:
    aliases: dict[str, str] = {}
    for d in TAMIL_NADU_DISTRICTS:
        aliases[d["name_ta"]] = d["name"]
        for alias in d["aliases"]:
            if any("\u0b80" <= ch <= "\u0bff" for ch in alias):
                aliases[alias] = d["name"]
    return aliases
