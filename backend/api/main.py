"""Flutter 앱이 붙을 REST API.

실행:  uvicorn api.main:app --reload --port 8000
"""

from fastapi import BackgroundTasks, FastAPI, HTTPException

from viewspectrum.db import get_conn
from viewspectrum.export import build_issue_json

app = FastAPI(title="ViewSpectrum API", version="0.1.0")


@app.get("/issues")
def list_issues() -> list[dict]:
    conn = get_conn()
    try:
        return [
            build_issue_json(conn, row)
            for row in conn.execute("SELECT * FROM issues ORDER BY updated_at DESC")
        ]
    finally:
        conn.close()


@app.get("/issues/{issue_id}")
def get_issue(issue_id: int) -> dict:
    conn = get_conn()
    try:
        row = conn.execute("SELECT * FROM issues WHERE id = ?", (issue_id,)).fetchone()
        if row is None:
            raise HTTPException(status_code=404, detail="issue not found")
        return build_issue_json(conn, row)
    finally:
        conn.close()


@app.post("/pipeline/run")
def trigger_pipeline(background: BackgroundTasks) -> dict:
    from viewspectrum.pipeline import run_all

    background.add_task(run_all)
    return {"status": "started"}
