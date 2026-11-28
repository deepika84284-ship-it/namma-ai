from fastapi import APIRouter, HTTPException

from database import get_conn

router = APIRouter(prefix="/api/notifications", tags=["notifications"])


@router.get("")
def get_notifications():
    conn = get_conn()
    rows = conn.execute("SELECT * FROM notifications ORDER BY id DESC").fetchall()
    unread_count = conn.execute("SELECT COUNT(*) FROM notifications WHERE is_read = 0").fetchone()[0]
    conn.close()
    return {
        "notifications": [dict(r) for r in rows],
        "unread_count": unread_count,
    }


@router.patch("/{notification_id}/read")
def mark_notification_read(notification_id: int):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("UPDATE notifications SET is_read = 1 WHERE id = ?", (notification_id,))
    updated = cur.rowcount > 0
    conn.commit()
    conn.close()
    if not updated:
        raise HTTPException(status_code=404, detail="Notification not found.")
    return {"status": "success", "id": notification_id, "is_read": 1}


@router.post("/read-all")
def mark_all_notifications_read():
    conn = get_conn()
    conn.execute("UPDATE notifications SET is_read = 1")
    conn.commit()
    conn.close()
    return {"status": "success", "all_read": True}
