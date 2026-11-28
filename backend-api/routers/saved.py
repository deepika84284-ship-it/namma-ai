from datetime import datetime, timezone
from typing import Optional
from fastapi import APIRouter, Depends, HTTPException

from database import get_conn
from schemas import SavedItemRequest
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/saved", tags=["saved"])


@router.get("")
def get_saved_items(
    item_type: Optional[str] = None,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    conn = get_conn()
    if item_type:
        rows = conn.execute(
            "SELECT * FROM saved_items WHERE item_type = ? ORDER BY id DESC",
            (item_type,),
        ).fetchall()
    else:
        rows = conn.execute("SELECT * FROM saved_items ORDER BY id DESC").fetchall()
    conn.close()
    return {"saved_items": [dict(r) for r in rows]}


@router.post("")
def save_item(
    payload: SavedItemRequest,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    now = datetime.now(timezone.utc).isoformat()
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        INSERT INTO saved_items (user_id, item_type, title, content, meta_data, created_at)
        VALUES (?, ?, ?, ?, ?, ?)
        """,
        (user_id, payload.item_type, payload.title, payload.content, payload.meta_data or "{}", now),
    )
    new_id = cur.lastrowid
    conn.commit()
    row = dict(conn.execute("SELECT * FROM saved_items WHERE id = ?", (new_id,)).fetchone())
    conn.close()
    return row


@router.delete("/{item_id}")
def delete_saved_item(item_id: int):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("DELETE FROM saved_items WHERE id = ?", (item_id,))
    deleted = cur.rowcount > 0
    conn.commit()
    conn.close()
    if not deleted:
        raise HTTPException(status_code=404, detail="Saved item not found.")
    return {"status": "deleted", "id": item_id}
