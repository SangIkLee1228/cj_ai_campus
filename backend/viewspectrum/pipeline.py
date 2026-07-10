"""파이프라인 오케스트레이션.

    수집(collect) → 사건 클러스터링(recluster) → 이슈 연결 → 팩트 추출(extract) → 내보내기(export)

사용법:
    python -m viewspectrum.pipeline run        # 전체 실행
    python -m viewspectrum.pipeline collect    # 수집만
    python -m viewspectrum.pipeline recluster  # 클러스터링만
    python -m viewspectrum.pipeline extract    # LLM 팩트 추출만
    python -m viewspectrum.pipeline export     # Flutter용 issues.json 생성
    python -m viewspectrum.pipeline demo       # 샘플 기사로 오프라인 데모

클러스터링은 최근 CLUSTER_WINDOW_DAYS 일치 기사를 매번 다시 묶되,
기존 event_id 와 기사 겹침이 가장 큰 클러스터가 그 id 를 승계하므로
실행할 때마다 사건 id 가 요동치지 않는다.
"""

import argparse
import json
import logging
from collections import Counter
from datetime import datetime, timedelta, timezone
from pathlib import Path

from . import config
from .cluster import cluster_events, match_issue, top_keywords, vectorize
from .db import get_conn, loads_list, parse_dt
from .facts import extract_event_facts, summarize_issue, summarize_outlet_angles
from .preprocess import doc_tokens

log = logging.getLogger(__name__)


def recluster(db_path=None) -> None:
    """최근 윈도우의 기사를 사건으로 묶고, 사건을 이슈에 연결한다."""
    conn = get_conn(db_path)
    try:
        cutoff = (
            datetime.now(timezone.utc) - timedelta(days=config.CLUSTER_WINDOW_DAYS)
        ).isoformat()
        rows = conn.execute(
            "SELECT * FROM articles WHERE published_at >= ? ORDER BY published_at",
            (cutoff,),
        ).fetchall()
        if not rows:
            log.info("클러스터링 대상 기사 없음 (최근 %d일)", config.CLUSTER_WINDOW_DAYS)
            return

        articles = [dict(r) for r in rows]
        tokens = [doc_tokens(a["title"], a["body"]) for a in articles]
        times = [parse_dt(a["published_at"]) for a in articles]
        matrix, vectorizer = vectorize(tokens)
        feature_names = vectorizer.get_feature_names_out()

        clusters = cluster_events(
            times, matrix, config.EVENT_SIM_THRESHOLD, config.EVENT_WINDOW_HOURS
        )
        log.info("기사 %d건 → 사건 %d개", len(articles), len(clusters))

        # 기존 이슈 목록 (사건 -> 이슈 매칭용, 사건 단위 키워드를 함께 적재)
        events_by_issue: dict[int, list[list[str]]] = {}
        for r in conn.execute(
            "SELECT issue_id, keywords FROM events WHERE issue_id IS NOT NULL"
        ):
            events_by_issue.setdefault(r["issue_id"], []).append(
                loads_list(r["keywords"])
            )
        issues = [
            {
                "id": r["id"],
                "event_keywords": events_by_issue.get(r["id"], []),
                "updated_at": parse_dt(r["updated_at"]),
            }
            for r in conn.execute("SELECT id, updated_at FROM issues")
        ]

        for cluster in clusters:
            members = cluster.members
            keywords = top_keywords(matrix, members, feature_names)
            member_articles = [articles[i] for i in members]
            event_date = max(parse_dt(a["published_at"]) for a in member_articles)

            # 기존 event_id 승계: 멤버 기사들이 이전에 속했던 사건 중 최다 득표
            prev_ids = Counter(
                a["event_id"] for a in member_articles if a["event_id"] is not None
            )
            event_id = prev_ids.most_common(1)[0][0] if prev_ids else None

            if event_id is not None:
                row = conn.execute(
                    "SELECT issue_id FROM events WHERE id = ?", (event_id,)
                ).fetchone()
                issue_id = row["issue_id"] if row else None
                # 기사 구성이 바뀌었을 수 있으므로 dirty 로 표시해 팩트 재추출
                changed = any(a["event_id"] != event_id for a in member_articles)
                conn.execute(
                    "UPDATE events SET date = ?, keywords = ?, dirty = MAX(dirty, ?) WHERE id = ?",
                    (event_date.isoformat(), json.dumps(keywords, ensure_ascii=False),
                     1 if changed else 0, event_id),
                )
            else:
                issue_id = None
                cur = conn.execute(
                    "INSERT INTO events(date, keywords, dirty) VALUES (?, ?, 1)",
                    (event_date.isoformat(), json.dumps(keywords, ensure_ascii=False)),
                )
                event_id = cur.lastrowid

            # 사건 -> 이슈 연결
            if issue_id is None:
                issue_id = match_issue(
                    cluster.centroid, keywords, event_date, issues, vectorizer,
                    config.ISSUE_SIM_THRESHOLD, config.ISSUE_WINDOW_DAYS,
                )
            if issue_id is None:
                cur = conn.execute(
                    "INSERT INTO issues(updated_at, keywords, dirty) VALUES (?, ?, 1)",
                    (event_date.isoformat(), json.dumps(keywords, ensure_ascii=False)),
                )
                issue_id = cur.lastrowid
                issues.append(
                    {
                        "id": issue_id,
                        "event_keywords": [keywords],
                        "updated_at": event_date,
                    }
                )
            else:
                # 이슈 대표 키워드(검색·표시용)를 사건 키워드와 합쳐 성장시킴 (최대 40개)
                row = conn.execute(
                    "SELECT keywords, updated_at FROM issues WHERE id = ?", (issue_id,)
                ).fetchone()
                merged = list(dict.fromkeys(loads_list(row["keywords"]) + keywords))[:40]
                new_updated = max(parse_dt(row["updated_at"]), event_date)
                conn.execute(
                    "UPDATE issues SET keywords = ?, updated_at = ?, dirty = 1 WHERE id = ?",
                    (json.dumps(merged, ensure_ascii=False), new_updated.isoformat(), issue_id),
                )
                for it in issues:
                    if it["id"] == issue_id:
                        it["event_keywords"].append(keywords)
                        it["updated_at"] = new_updated

            conn.execute(
                "UPDATE events SET issue_id = ? WHERE id = ?", (issue_id, event_id)
            )
            conn.executemany(
                "UPDATE articles SET event_id = ? WHERE id = ?",
                [(event_id, a["id"]) for a in member_articles],
            )
        conn.commit()
    finally:
        conn.close()


def extract(db_path=None) -> None:
    """dirty 표시된 사건/이슈에 대해 LLM 팩트 추출·요약을 수행."""
    conn = get_conn(db_path)
    try:
        for event in conn.execute("SELECT * FROM events WHERE dirty = 1").fetchall():
            member_articles = [
                dict(r)
                for r in conn.execute(
                    "SELECT * FROM articles WHERE event_id = ? ORDER BY published_at",
                    (event["id"],),
                )
            ]
            if not member_articles:
                continue
            result = extract_event_facts(member_articles)
            conn.execute(
                "UPDATE events SET title = ?, desc = ?, facts = ?, dirty = 0 WHERE id = ?",
                (result["title"], result["desc"],
                 json.dumps(result["facts"], ensure_ascii=False), event["id"]),
            )
            conn.commit()
            log.info("사건 #%d 팩트 추출: %s", event["id"], result["title"])

        for issue in conn.execute("SELECT * FROM issues WHERE dirty = 1").fetchall():
            events = [
                {
                    "date": r["date"],
                    "title": r["title"],
                    "desc": r["desc"],
                    "facts": loads_list(r["facts"]),
                }
                for r in conn.execute(
                    "SELECT * FROM events WHERE issue_id = ? ORDER BY date",
                    (issue["id"],),
                )
            ]
            if not events:
                continue
            result = summarize_issue(issue["title"], events)

            issue_articles = [
                dict(r)
                for r in conn.execute(
                    """SELECT a.* FROM articles a
                       JOIN events e ON a.event_id = e.id
                       WHERE e.issue_id = ? ORDER BY a.published_at""",
                    (issue["id"],),
                )
            ]
            outlet_quotes = summarize_outlet_angles(issue_articles)

            # 카테고리는 소속 기사들의 피드 섹션 다수결이 LLM 추측보다 정확하다
            majority = Counter(a["category"] for a in issue_articles).most_common(1)
            category = majority[0][0] if majority else result["category"]
            conn.execute(
                """UPDATE issues SET title = ?, category = ?, objective_fact = ?,
                   timeline_summary = ?, outlet_quotes = ?, dirty = 0 WHERE id = ?""",
                (result["title"], category, result["objective_fact"],
                 result["timeline_summary"],
                 json.dumps(outlet_quotes, ensure_ascii=False), issue["id"]),
            )
            conn.commit()
            log.info("이슈 #%d 요약: %s", issue["id"], result["title"])
    finally:
        conn.close()


def run_all(db_path=None) -> None:
    from .collect import collect

    new = collect(db_path)
    log.info("신규 기사 %d건 수집", new)
    recluster(db_path)
    extract(db_path)
    from .export import export_issues

    out = export_issues(db_path)
    log.info("내보내기 완료: %s", out)


def demo() -> None:
    """네트워크/LLM 없이 샘플 기사로 전체 파이프라인을 검증."""
    from .export import export_issues

    demo_db = config.DATA_DIR / "demo.db"
    if demo_db.exists():
        demo_db.unlink()

    sample_path = Path(__file__).resolve().parent.parent / "tests" / "sample_articles.json"
    samples = json.loads(sample_path.read_text(encoding="utf-8"))

    conn = get_conn(demo_db)
    conn.executemany(
        """INSERT INTO articles(url, outlet, category, title, body, published_at)
           VALUES (:url, :outlet, :category, :title, :body, :published_at)""",
        samples,
    )
    conn.commit()
    conn.close()

    # 샘플 기사 날짜에 맞춰 윈도우를 넉넉히 잡는다
    config.CLUSTER_WINDOW_DAYS = 36500

    recluster(demo_db)
    extract(demo_db)
    out = export_issues(demo_db, out_name="demo_issues.json")

    conn = get_conn(demo_db)
    print("\n=== 데모 결과 ===")
    for issue in conn.execute("SELECT * FROM issues ORDER BY id"):
        print(f"\n[이슈 #{issue['id']}] {issue['title']}")
        print(f"  공통 팩트: {issue['objective_fact'][:100]}")
        for ev in conn.execute(
            "SELECT * FROM events WHERE issue_id = ? ORDER BY date", (issue["id"],)
        ):
            outlets = [
                r["outlet"]
                for r in conn.execute(
                    "SELECT outlet FROM articles WHERE event_id = ?", (ev["id"],)
                )
            ]
            print(f"  └ {ev['date'][:10]} {ev['title']}  (기사 {len(outlets)}건: {', '.join(outlets)})")
    conn.close()
    print(f"\nFlutter용 JSON: {out}")


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    parser = argparse.ArgumentParser(description="뷰스펙트럼 뉴스 파이프라인")
    parser.add_argument(
        "command",
        choices=["run", "collect", "recluster", "extract", "export", "demo"],
        help="실행할 단계",
    )
    args = parser.parse_args()

    if args.command == "run":
        run_all()
    elif args.command == "collect":
        from .collect import collect

        print(f"신규 기사 {collect()}건 수집")
    elif args.command == "recluster":
        recluster()
    elif args.command == "extract":
        extract()
    elif args.command == "export":
        from .export import export_issues

        print(export_issues())
    elif args.command == "demo":
        demo()


if __name__ == "__main__":
    main()
