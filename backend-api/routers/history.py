from typing import Optional
from fastapi import APIRouter, Depends, HTTPException

from database import get_conn
from utils.security import get_optional_user_id

router = APIRouter(prefix="/api/history", tags=["history"])


@router.get("")
def get_history(user_id: Optional[int] = Depends(get_optional_user_id)):
    conn = get_conn()
    if user_id is not None:
        rows = conn.execute(
            "SELECT * FROM chat_history WHERE user_id = ? OR user_id IS NULL ORDER BY id DESC LIMIT 50",
            (user_id,),
        ).fetchall()
    else:
        rows = conn.execute("SELECT * FROM chat_history ORDER BY id DESC LIMIT 50").fetchall()
    conn.close()
    return {"history": [dict(r) for r in rows]}


@router.delete("/{item_id}")
def delete_history_item(
    item_id: int,
    user_id: Optional[int] = Depends(get_optional_user_id),
):
    conn = get_conn()
    if user_id is not None:
        cur = conn.execute(
            "DELETE FROM chat_history WHERE id = ? AND (user_id = ? OR user_id IS NULL)",
            (item_id, user_id),
        )
    else:
        cur = conn.execute("DELETE FROM chat_history WHERE id = ?", (item_id,))
    conn.commit()
    conn.close()
    if cur.rowcount == 0:
        raise HTTPException(status_code=404, detail="Chat history item not found")
    return {"deleted": True, "id": item_id}


@router.delete("")
def clear_history(user_id: Optional[int] = Depends(get_optional_user_id)):
    conn = get_conn()
    if user_id is not None:
        conn.execute("DELETE FROM chat_history WHERE user_id = ?", (user_id,))
    else:
        conn.execute("DELETE FROM chat_history")
    conn.commit()
    conn.close()
    return {"cleared": True}
