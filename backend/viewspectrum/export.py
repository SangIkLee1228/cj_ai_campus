"""DB → Flutter 앱 Issue 모델(app/assets/mock/issues.json 형식) 변환."""

import json
from collections import Counter
from datetime import timezone, timedelta

from . import config
from .db import get_conn, loads_list, parse_dt

KST = timezone(timedelta(hours=9))
LEANS = ("progressive", "moderate", "conservative")


def _distribution(lean_counts: Counter) -> dict:
    total = sum(lean_counts.get(l, 0) for l in LEANS)
    if total == 0:
        return {"progressive": 33, "moderate": 34, "conservative": 33}
    pct = {l: round(lean_counts.get(l, 0) * 100 / total) for l in LEANS}
    # 반올림 오차 보정: 합이 100이 되도록 최대 항목에 반영
    diff = 100 - sum(pct.values())
    biggest = max(pct, key=pct.get)
    pct[biggest] += diff
    return pct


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

    lean_counts = Counter(a["lean"] for a in articles)

    # 성향별 대표 헤드라인 (최신 기사 우선)
    bias_quotes, articles_by_side = [], {}
    for lean in LEANS:
        side_articles = [a for a in articles if a["lean"] == lean]
        if not side_articles:
            continue
        articles_by_side[lean] = [
            {"outlet": a["outlet"], "headline": a["title"]}
            for a in side_articles[-3:][::-1]
        ]
        latest = side_articles[-1]
        bias_quotes.append(
            {"lean": lean, "outlet": latest["outlet"], "quote": latest["title"]}
        )

    timeline_events = []
    for ev in events:
        ev_articles = [a for a in articles if a["event_id"] == ev["id"]]
        timeline_events.append(
            {
                "date": _kst_iso(ev["date"]),
                "title": ev["title"] or (ev_articles[-1]["title"] if ev_articles else ""),
                "desc": ev["desc"],
                "bias": _distribution(Counter(a["lean"] for a in ev_articles)),
            }
        )

    objective = issue_row["objective_fact"]
    if not objective and events:
        objective = " ".join(loads_list(events[-1]["facts"])[:2]) or events[-1]["desc"]

    return {
        "id": str(issue_row["id"]),
        "category": issue_row["category"],
        "title": issue_row["title"] or (events[-1]["title"] if events else ""),
        "updatedAt": _kst_iso(issue_row["updated_at"]),
        "sources": len({a["outlet"] for a in articles}),
        "views": 0,
        "stages": len(events),
        "politicalDistribution": _distribution(lean_counts),
        "objectiveFact": objective,
        "biasQuotes": bias_quotes,
        "articlesBySide": articles_by_side,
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
