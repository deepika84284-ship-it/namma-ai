import os
import shutil
import sqlite3
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

BASE_DIR = Path(__file__).resolve().parent
_default_db = BASE_DIR / "namma_ai.db"
_env_db = os.getenv("DATABASE_PATH", "").strip()
if os.getenv("VERCEL") or not os.access(BASE_DIR, os.W_OK):
    # On Vercel, the deployment directory is read-only; route relative paths to /tmp.
    _target_name = Path(_env_db).name if _env_db else "namma_ai.db"
    _tmp_db = Path(_env_db) if (_env_db.startswith("/tmp/")) else Path("/tmp") / _target_name
    if not _tmp_db.exists() and _default_db.exists():
        try:
            shutil.copyfile(_default_db, _tmp_db)
            os.chmod(_tmp_db, 0o666)
        except OSError:
            pass
    DB_PATH = _tmp_db
else:
    DB_PATH = Path(_env_db) if _env_db else _default_db


def get_conn() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    return conn


def init_db() -> None:
    conn = get_conn()
    cur = conn.cursor()

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email_or_phone TEXT UNIQUE NOT NULL,
            password_hash TEXT,
            village TEXT NOT NULL DEFAULT 'Thanjavur',
            language TEXT NOT NULL DEFAULT 'ta',
            auth_provider TEXT NOT NULL DEFAULT 'local',
            firebase_uid TEXT,
            created_at TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS chat_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            query_text TEXT NOT NULL,
            response_text TEXT NOT NULL,
            category TEXT NOT NULL DEFAULT 'general',
            is_voice INTEGER NOT NULL DEFAULT 0,
            source TEXT NOT NULL DEFAULT 'ai',
            created_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS schemes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            title_ta TEXT NOT NULL,
            category TEXT NOT NULL,
            benefit TEXT NOT NULL,
            eligibility TEXT NOT NULL,
            documents TEXT NOT NULL,
            apply_steps TEXT NOT NULL,
            saved_offline INTEGER NOT NULL DEFAULT 0
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS crops (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            crop_name TEXT NOT NULL,
            crop_ta TEXT NOT NULL,
            stage TEXT NOT NULL,
            advisory TEXT NOT NULL,
            alert_level TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS health_guides (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            title_ta TEXT NOT NULL,
            guidance TEXT NOT NULL,
            helpline TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS documents_ocr (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            doc_type TEXT NOT NULL DEFAULT 'document',
            file_name TEXT NOT NULL,
            extracted_text TEXT NOT NULL,
            summary TEXT NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS saved_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            item_type TEXT NOT NULL,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            meta_data TEXT NOT NULL DEFAULT '{}',
            created_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS notifications (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            title TEXT NOT NULL,
            title_ta TEXT NOT NULL,
            body TEXT NOT NULL,
            body_ta TEXT NOT NULL,
            type TEXT NOT NULL DEFAULT 'info',
            is_read INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS analytics (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER,
            query_category TEXT NOT NULL,
            query_length INTEGER NOT NULL,
            response_time_ms INTEGER NOT NULL,
            is_voice INTEGER NOT NULL DEFAULT 0,
            is_offline INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS email_otps (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT NOT NULL,
            otp_hash TEXT NOT NULL,
            expires_at REAL NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0,
            created_at REAL NOT NULL
        )
        """
    )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS districts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            name_ta TEXT NOT NULL,
            lat REAL NOT NULL,
            lon REAL NOT NULL
        )
        """
    )

    from utils.districts import TAMIL_NADU_DISTRICTS

    for d in TAMIL_NADU_DISTRICTS:
        cur.execute(
            """
            INSERT OR IGNORE INTO districts (name, name_ta, lat, lon)
            VALUES (?, ?, ?, ?)
            """,
            (d["name"], d["name_ta"], d["lat"], d["lon"]),
        )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS nearby_centers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT NOT NULL,
            name TEXT NOT NULL,
            name_ta TEXT NOT NULL,
            distance TEXT NOT NULL,
            address TEXT NOT NULL,
            contact TEXT NOT NULL,
            timing TEXT NOT NULL,
            district TEXT NOT NULL DEFAULT 'Thanjavur',
            locality TEXT NOT NULL DEFAULT '',
            latitude REAL,
            longitude REAL
        )
        """
    )
    nearby_cols = {
        r[1] for r in cur.execute("PRAGMA table_info(nearby_centers)").fetchall()
    }
    if "district" not in nearby_cols:
        cur.execute("ALTER TABLE nearby_centers ADD COLUMN district TEXT NOT NULL DEFAULT 'Thanjavur'")
    if "locality" not in nearby_cols:
        cur.execute("ALTER TABLE nearby_centers ADD COLUMN locality TEXT NOT NULL DEFAULT ''")
    if "latitude" not in nearby_cols:
        cur.execute("ALTER TABLE nearby_centers ADD COLUMN latitude REAL")
    if "longitude" not in nearby_cols:
        cur.execute("ALTER TABLE nearby_centers ADD COLUMN longitude REAL")

    cur.execute("CREATE INDEX IF NOT EXISTS idx_chat_history_user_id ON chat_history(user_id, id DESC)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_saved_items_user_type ON saved_items(user_id, item_type)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications(user_id, is_read)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_nearby_district_cat ON nearby_centers(district, category)")

    # Seed verified schemes (insert any missing schemes cleanly)
    existing_scheme_titles = {
        r[0] for r in cur.execute("SELECT title FROM schemes").fetchall()
    }
    schemes = [
        (
            "PM-KISAN Samman Nidhi",
            "பிரதம மந்திரி கிசான் சம்மான் நிதி",
            "Agriculture",
            "₹6,000 / year (₹2,000 in 3 installments)",
            "Small & marginal landholding farmer families",
            "Aadhaar Card, Land Patta / Chitta, Bank Passbook",
            "1. Visit nearest e-Sevai / CSC centre or pmkisan.gov.in. 2. Submit Aadhaar & Patta. 3. Complete e-KYC.",
            1,
        ),
        (
            "Kalaignar Magalir Urimai Thogai",
            "கலைஞர் மகளிர் உரிமைத் தொகை",
            "Welfare",
            "₹1,000 / month direct bank transfer",
            "Eligible women heads of households in Tamil Nadu",
            "Family Ration Card, Aadhaar Card, Bank Account",
            "1. Apply at special Grama Sabha / e-Sevai camp. 2. Link Aadhaar with bank account.",
            1,
        ),
        (
            "PMFBY Crop Insurance",
            "பயிர் காப்பீட்டுத் திட்டம்",
            "Insurance",
            "Crop loss coverage for natural calamities & pests",
            "All notified crop farmers in Tamil Nadu",
            "Adangal / Sowing Certificate, Land Patta, Bank Passbook",
            "1. Enroll before seasonal cutoff at PACCS / CSC or pmfby.gov.in. 2. Pay nominal farmer premium.",
            0,
        ),
        (
            "Solar Irrigation Pump Subsidy",
            "சூரிய சக்தி பம்பு மானியத் திட்டம்",
            "Subsidy",
            "Up to 70% subsidy on solar agricultural pumps",
            "Registered agricultural landowners",
            "Aadhaar, Land Patta, Water Source Certificate",
            "1. Register on AED Tamil Nadu portal (aed.tn.gov.in) or Agricultural Engineering office.",
            0,
        ),
        (
            "Ayushman Bharat / CMCHIS",
            "முதலமைச்சரின் விரிவான மருத்துவக் காப்பீட்டுத் திட்டம்",
            "Health",
            "Up to ₹5,00,000 / year cashless hospital treatment",
            "Eligible families under CMCHIS / SECC norms in Tamil Nadu",
            "Smart Ration Card, Income Certificate, Aadhaar Card",
            "1. Verify eligibility at District Collectorate / e-Sevai or cmchistn.com. 2. Obtain e-card.",
            1,
        ),
        (
            "Pudhumai Penn / Tamil Pudhalvan",
            "புதுமைப் பெண் / தமிழ் புதல்வன் திட்டம்",
            "Education",
            "₹1,000 / month assistance for higher education students",
            "Students who studied Classes 6–12 in TN Govt / Govt-aided schools",
            "School Bonafide, College Admission ID, Aadhaar, Bank Account",
            "1. Apply through college nodal officer on TN higher education portal.",
            0,
        ),
        (
            "Kalaignar Kanavu Illam / PMAY-G",
            "கலைஞர் கனவு இல்லம் / வீட்டு வசதித் திட்டம்",
            "Housing",
            "Financial assistance for building concrete rural house",
            "Houseless rural families & hut-dwellers in Tamil Nadu",
            "Ration Card, Aadhaar, Land Patta / House Site Document",
            "1. Submit application via Grama Sabha / Block Development Office (BDO).",
            0,
        ),
        (
            "TN Old Age Pension (OAP)",
            "முதியோர் உதவித்தொகை திட்டம்",
            "Pension",
            "₹1,200 / month social security pension",
            "Destitute senior citizens aged 60+ in Tamil Nadu",
            "Age Proof, Aadhaar, Ration Card, Income Certificate",
            "1. Apply via tnesevai.tn.gov.in or Taluk Revenue Office.",
            0,
        ),
    ]
    missing_schemes = [s for s in schemes if s[0] not in existing_scheme_titles]
    if missing_schemes:
        cur.executemany(
            """
            INSERT INTO schemes (title, title_ta, category, benefit, eligibility, documents, apply_steps, saved_offline)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            missing_schemes,
        )

    if cur.execute("SELECT COUNT(*) FROM crops").fetchone()[0] == 0:
        crops = [
            (
                "Paddy (Kuruvai)",
                "நெல் (குறுவை)",
                "Vegetative Stage",
                "Maintain 2–3 cm standing water. Watch for leaf folder moths after evening rain.",
                "Moderate",
            ),
            (
                "Banana (Poovan)",
                "வாழை (பூவன்)",
                "Bunch Emergence",
                "Apply potash fertilizer and prop stems against gusty winds.",
                "Low",
            ),
            (
                "Groundnut",
                "நிலக்கடலை",
                "Flowering",
                "Ensure light irrigation and check soil calcium for pod filling.",
                "Low",
            ),
        ]
        cur.executemany(
            "INSERT INTO crops (crop_name, crop_ta, stage, advisory, alert_level) VALUES (?, ?, ?, ?, ?)",
            crops,
        )

    if cur.execute("SELECT COUNT(*) FROM health_guides").fetchone()[0] == 0:
        guides = [
            (
                "Emergency Ambulance & Trauma",
                "அவசர ஆம்புலன்ஸ் உதவி",
                "For accidents, chest pain, snakebite, or high fever emergencies, dial 108 immediately.",
                "108",
            ),
            (
                "24x7 Medical Advice & PHC",
                "24x7 மருத்துவ ஆலோசனை",
                "Speak with government doctors for general fever, maternal care, and PHC locations.",
                "104",
            ),
            (
                "Clean Drinking Water & ORS",
                "சுத்தமான குடிநீர் & ORS",
                "Boil drinking water during monsoon and use ORS packets for dehydration.",
                "PHC",
            ),
        ]
        cur.executemany(
            "INSERT INTO health_guides (title, title_ta, guidance, helpline) VALUES (?, ?, ?, ?)",
            guides,
        )

    if cur.execute("SELECT COUNT(*) FROM notifications").fetchone()[0] == 0:
        notifs = [
            (
                "Monsoon Crop Advisory",
                "மழைக்கால பயிர் ஆலோசனை",
                "Ensure proper drainage in paddy fields to prevent waterlogging and root rot.",
                "நெல் பயிரில் நீர் தேங்குவதைத் தவிர்க்க வடிகால் வசதி அமைக்கவும்.",
                "crop",
                0,
                "2026-11-28T08:00:00Z",
            ),
            (
                "PM-KISAN Installment Update",
                "PM-KISAN தவணை அறிவிப்பு",
                "Complete your e-KYC before next week at the nearest e-Sevai centre.",
                "அடுத்த தவணைத் தொகை பெறுவதற்கு அருகிலுள்ள இ-சேவை மையத்தில் e-KYC சரிபார்க்கவும்.",
                "scheme",
                0,
                "2026-11-27T10:30:00Z",
            ),
            (
                "Free Rural Health Camp",
                "இலவச மருத்துவ முகாம்",
                "Free eye and general screening camp tomorrow at Thanjavur Block PHC.",
                "நாளை வட்டார ஆரம்ப சுகாதார நிலையத்தில் இலவச கண் மற்றும் பொது மருத்துவ முகாம்.",
                "health",
                1,
                "2026-11-26T14:15:00Z",
            ),
        ]
        cur.executemany(
            """
            INSERT INTO notifications (title, title_ta, body, body_ta, type, is_read, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            notifs,
        )

    if cur.execute("SELECT COUNT(*) FROM nearby_centers").fetchone()[0] == 0:
        centers = [
            (
                "agriculture",
                "Block Agriculture Extension Center",
                "வட்டார வேளாண் விரிவாக்க மையம் (AEC)",
                "0.8 km",
                "Near Taluk Office, Medical College Road, Thanjavur",
                "04362-234567",
                "9:30 AM - 5:30 PM (Mon-Fri)",
            ),
            (
                "agriculture",
                "Krishi Vigyan Kendra (KVK)",
                "வேளாண் அறிவியல் நிலையம் (KVK)",
                "4.2 km",
                "Needamangalam Road, Thanjavur District",
                "04367-260050",
                "9:00 AM - 5:00 PM",
            ),
            (
                "health",
                "Primary Health Centre (PHC)",
                "வட்டார ஆரம்ப சுகாதார நிலையம் (PHC)",
                "1.5 km",
                "Main Road, Vallam, Thanjavur",
                "104 / 04362-221100",
                "24 Hours (Delivery & Emergency)",
            ),
            (
                "services",
                "Government e-Sevai / CSC Center",
                "அரசு இ-சேவை மையம் (e-Sevai)",
                "0.5 km",
                "Panchayat Union Office Campus",
                "1800-425-1333",
                "10:00 AM - 6:00 PM (Mon-Sat)",
            ),
            (
                "services",
                "Uzhavar Santhai (Farmers Market)",
                "உழவர் சந்தை",
                "2.1 km",
                "Old Bus Stand Road, Thanjavur",
                "04362-230190",
                "5:30 AM - 12:30 PM Daily",
            ),
        ]
        cur.executemany(
            """
            INSERT INTO nearby_centers (category, name, name_ta, distance, address, contact, timing)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            centers,
        )

    if cur.execute("SELECT COUNT(*) FROM saved_items").fetchone()[0] == 0:
        saved = [
            (
                None,
                "agriculture",
                "நெல் இலை சுருட்டுப் புழு கட்டுப்பாடு",
                "நெல் இலை சுருட்டுப் புழுவைக் கட்டுப்படுத்த ஏக்கருக்கு 400 மி.லி வேப்ப எண்ணெய் (Neem Oil 3%) தெளிக்கவும்.",
                '{"crop": "Paddy", "tag": "Pest Control"}',
                "2026-11-27T12:00:00Z",
            ),
            (
                None,
                "scheme",
                "PM-KISAN தகுதி & ஆவணங்கள்",
                "சிறு, குறு விவசாயிகள் குடும்பங்கள். தேவையான ஆவணங்கள்: ஆதார் அட்டை, நில பட்டா / சிட்டா, வங்கி கணக்கு புத்தகம்.",
                '{"benefit": "₹6,000 / year", "scheme_id": 1}',
                "2026-11-27T15:30:00Z",
            ),
            (
                None,
                "health",
                "ORS கரைசல் தயாரிக்கும் முறை",
                "1 லிட்டர் காய்ச்சி ஆறவைத்த தண்ணீரில் 1 பாக்கெட் ORS கலந்து 24 மணி நேரத்திற்குள் குடிக்கவும்.",
                '{"helpline": "104", "type": "First Aid"}',
                "2026-11-28T09:00:00Z",
            ),
        ]
        cur.executemany(
            """
            INSERT INTO saved_items (user_id, item_type, title, content, meta_data, created_at)
            VALUES (?, ?, ?, ?, ?, ?)
            """,
            saved,
        )

    if cur.execute("SELECT COUNT(*) FROM analytics").fetchone()[0] == 0:
        sample_analytics = [
            (None, "agriculture", 45, 820, 1, 0, "2026-11-27T10:00:00Z"),
            (None, "agriculture", 60, 950, 0, 0, "2026-11-27T11:15:00Z"),
            (None, "schemes", 38, 710, 1, 0, "2026-11-27T12:30:00Z"),
            (None, "health", 52, 640, 0, 0, "2026-11-27T14:00:00Z"),
            (None, "agriculture", 70, 890, 0, 1, "2026-11-27T15:45:00Z"),
            (None, "daily_services", 30, 520, 1, 0, "2026-11-28T08:20:00Z"),
            (None, "schemes", 42, 780, 0, 0, "2026-11-28T09:10:00Z"),
        ]
        cur.executemany(
            """
            INSERT INTO analytics (user_id, query_category, query_length, response_time_ms, is_voice, is_offline, created_at)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            sample_analytics,
        )

    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS app_releases (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            platform TEXT NOT NULL DEFAULT 'android',
            version_name TEXT NOT NULL,
            version_code INTEGER NOT NULL,
            min_supported_version_code INTEGER NOT NULL DEFAULT 1,
            apk_url TEXT NOT NULL,
            release_notes TEXT NOT NULL DEFAULT '',
            release_notes_ta TEXT NOT NULL DEFAULT '',
            force_update INTEGER NOT NULL DEFAULT 0,
            file_size_mb TEXT NOT NULL DEFAULT '',
            published_at TEXT NOT NULL
        )
        """
    )

    if cur.execute("SELECT COUNT(*) FROM app_releases").fetchone()[0] == 0:
        cur.execute(
            """
            INSERT INTO app_releases (
                platform,
                version_name,
                version_code,
                min_supported_version_code,
                apk_url,
                release_notes,
                release_notes_ta,
                force_update,
                file_size_mb,
                published_at
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                "android",
                "1.0.0",
                1,
                1,
                "",
                "Initial release of Namma AI.",
                "நம்ம AI முதல் பதிப்பு.",
                0,
                "",
                "2026-11-28T00:00:00Z",
            ),
        )

    conn.commit()
    conn.close()
