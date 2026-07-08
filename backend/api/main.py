"""Flutter 앱이 붙을 REST API.

실행:  uvicorn api.main:app --reload --port 8000
"""

import httpx
from fastapi import BackgroundTasks, FastAPI, HTTPException, Query
from fastapi.responses import Response

from viewspectrum.collect import USER_AGENT
from viewspectrum.db import get_conn
from viewspectrum.export import build_issue_json

app = FastAPI(title="ViewSpectrum API", version="0.1.0")

# Flutter 웹 개발 빌드(localhost)에서 직접 호출할 수 있도록 허용
from fastapi.middleware.cors import CORSMiddleware  # noqa: E402

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)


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


@app.get("/img")
def image_proxy(u: str = Query(..., description="원본 이미지 URL")) -> Response:
    """언론사 CDN 이미지 프록시.

    Flutter 웹(CanvasKit)은 CORS 헤더 없는 크로스오리진 이미지를 디코딩하지
    못하므로, 웹 빌드에서는 이 엔드포인트를 경유한다. 모바일 빌드는 원본
    URL을 직접 사용하면 된다. DB에 저장된 이미지 URL만 통과시켜 오픈
    프록시로 악용되는 것을 막는다.
    """
    conn = get_conn()
    try:
        known = conn.execute(
            "SELECT 1 FROM articles WHERE image_url = ? LIMIT 1", (u,)
        ).fetchone()
    finally:
        conn.close()
    if known is None:
        raise HTTPException(status_code=403, detail="unknown image url")

    try:
        resp = httpx.get(
            u, headers={"User-Agent": USER_AGENT}, follow_redirects=True, timeout=15.0
        )
    except httpx.HTTPError as e:
        raise HTTPException(status_code=502, detail=str(e)) from e
    if resp.status_code >= 400:
        raise HTTPException(status_code=resp.status_code, detail="upstream error")

    return Response(
        content=resp.content,
        media_type=resp.headers.get("content-type", "image/jpeg"),
        headers={
            "Access-Control-Allow-Origin": "*",
            "Cache-Control": "public, max-age=86400",
        },
    )
