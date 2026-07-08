"""RSS 피드 수집 + 본문 추출."""

import logging
import time
from datetime import datetime, timezone

import feedparser
import httpx
import trafilatura

from .db import get_conn
from .sources import FEEDS

log = logging.getLogger(__name__)

# 일부 언론사(한국경제 등)는 기본 라이브러리 UA를 403으로 차단한다
USER_AGENT = (
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/126.0 Safari/537.36"
)


def _entry_time(entry) -> datetime:
    for key in ("published_parsed", "updated_parsed"):
        parsed = entry.get(key)
        if parsed:
            return datetime(*parsed[:6], tzinfo=timezone.utc)
    return datetime.now(timezone.utc)


def _fetch_body(url: str) -> str:
    try:
        resp = httpx.get(
            url,
            headers={"User-Agent": USER_AGENT},
            follow_redirects=True,
            timeout=15.0,
        )
        if resp.status_code < 400:
            text = trafilatura.extract(resp.text, include_comments=False)
            return text or ""
        log.debug("본문 요청 실패 %s: HTTP %d", url, resp.status_code)
    except Exception as e:
        log.debug("본문 추출 실패 %s: %s", url, e)
    return ""


def collect(db_path=None, max_per_feed: int = 20, fetch_body: bool = True) -> int:
    """모든 피드에서 새 기사를 수집해 DB에 저장. 반환값은 신규 기사 수."""
    conn = get_conn(db_path)
    new_count = 0
    try:
        for feed in FEEDS:
            try:
                parsed = feedparser.parse(feed["url"], agent=USER_AGENT)
            except Exception as e:
                log.warning("피드 파싱 실패 %s: %s", feed["url"], e)
                continue
            if not parsed.entries:
                log.info("피드 비어있음/접근 불가: %s (%s)", feed["outlet"], feed["url"])
                continue

            for entry in parsed.entries[:max_per_feed]:
                url = entry.get("link", "").strip()
                title = entry.get("title", "").strip()
                if not url or not title:
                    continue
                exists = conn.execute(
                    "SELECT 1 FROM articles WHERE url = ?", (url,)
                ).fetchone()
                if exists:
                    continue

                body = entry.get("summary", "") or ""
                if fetch_body:
                    full = _fetch_body(url)
                    if len(full) > len(body):
                        body = full
                    time.sleep(0.2)  # 언론사 서버 배려

                conn.execute(
                    """INSERT INTO articles(url, outlet, lean, category, title, body, published_at)
                       VALUES (?, ?, ?, ?, ?, ?, ?)""",
                    (
                        url,
                        feed["outlet"],
                        feed["lean"],
                        feed["category"],
                        title,
                        body,
                        _entry_time(entry).isoformat(),
                    ),
                )
                new_count += 1
            conn.commit()
            log.info("%s(%s): 누적 신규 %d건", feed["outlet"], feed["category"], new_count)
    finally:
        conn.close()
    return new_count
