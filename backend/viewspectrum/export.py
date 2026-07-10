"""DB → Flutter 앱 Issue 모델(app/assets/mock/issues.json 형식) 변환."""

import json
from datetime import timezone, timedelta

from . import config
from .db import get_conn, loads_list, parse_dt

KST = timezone(timedelta(hours=9))


def _kst_iso(value: str) -> str:
    return parse_dt(value).astimezone(KST).isoformat()


def build_issue_json(conn, issue_row) -> dict:
    events = [
        dict(r)
        for r in conn.execute(
            "SELECT * FROM events WHERE issue_id = ? ORDER BY date", (issue_row["id"],)
        )
    ]
    articles = [
        dict(r)
        for r in conn.execute(
            """SELECT a.* FROM articles a
               JOIN events e ON a.event_id = e.id
               WHERE e.issue_id = ? ORDER BY a.published_at""",
            (issue_row["id"],),
        )
    ]

    # 다각도 요약: pipeline.extract()가 LLM으로 미리 생성해 저장해 둔 언론사별
    # 관점 요약. 아직 추출 전(dirty=1 상태에서 마이그레이션된 이슈 등)이라 비어
    # 있으면 언론사별 최신 헤드라인으로 대체한다.
    outlet_quotes = loads_list(issue_row["outlet_quotes"])
    if not outlet_quotes:
        seen_outlets = set()
        for a in reversed(articles):
            if a["outlet"] in seen_outlets:
                continue
            seen_outlets.add(a["outlet"])
            outlet_quotes.append({"outlet": a["outlet"], "quote": a["title"]})
            if len(outlet_quotes) >= 4:
                break

    # 원문 기사 링크: 최신순, url 중복 제거 (앱에서 원문으로 바로 이동)
    article_links, seen_urls = [], set()
    for a in reversed(articles):
        if a["url"] in seen_urls:
            continue
        seen_urls.add(a["url"])
        article_links.append(
            {
                "outlet": a["outlet"],
                "headline": a["title"],
                "url": a["url"],
                "imageUrl": a["image_url"] or None,
            }
        )
        if len(article_links) >= 20:
            break

    timeline_events = []
    for ev in events:
        ev_articles = [a for a in articles if a["event_id"] == ev["id"]]
        timeline_events.append(
            {
                "date": _kst_iso(ev["date"]),
                "title": ev["title"] or (ev_articles[-1]["title"] if ev_articles else ""),
                "desc": ev["desc"],
            }
        )

    objective = issue_row["objective_fact"]
    if not objective and events:
        objective = " ".join(loads_list(events[-1]["facts"])[:2]) or events[-1]["desc"]

    # 대표 이미지: 가장 최근 기사부터 역순으로 이미지가 있는 첫 기사
    image_url = next(
        (a["image_url"] for a in reversed(articles) if a["image_url"]), None
    )

    return {
        "id": str(issue_row["id"]),
        "imageUrl": image_url,
        "category": issue_row["category"],
        "title": issue_row["title"] or (events[-1]["title"] if events else ""),
        "updatedAt": _kst_iso(issue_row["updated_at"]),
        "sources": len({a["outlet"] for a in articles}),
        "views": 0,
        "stages": len(events),
        "objectiveFact": objective,
        "outletQuotes": outlet_quotes,
        "articles": article_links,
        "timelineEvents": timeline_events,
        "timelineSummary": issue_row["timeline_summary"] or None,
    }


def export_issues(db_path=None, out_name: str = "issues.json") -> str:
    conn = get_conn(db_path)
    try:
        issues = [
            build_issue_json(conn, row)
            for row in conn.execute("SELECT * FROM issues ORDER BY updated_at DESC")
        ]
    finally:
        conn.close()

    config.OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = config.OUT_DIR / out_name
    out_path.write_text(
        json.dumps(issues, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    return str(out_path)
