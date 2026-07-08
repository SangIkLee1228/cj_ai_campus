"""RSS 피드 수집 + 본문 추출."""

import html
import logging
import re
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


# 기사 페이지 og:image 메타태그 (속성 순서 양쪽 모두 대응)
_OG_IMAGE_RES = [
    re.compile(
        r'<meta[^>]+(?:property|name)=["\']og:image["\'][^>]*content=["\']([^"\']+)',
        re.I,
    ),
    re.compile(
        r'<meta[^>]+content=["\']([^"\']+)["\'][^>]*(?:property|name)=["\']og:image["\']',
        re.I,
    ),
]


def _og_image(page_html: str) -> str:
    for pattern in _OG_IMAGE_RES:
        m = pattern.search(page_html)
        if m and m.group(1).startswith("http"):
            # 속성값 안의 &amp; 등 HTML 엔티티를 실제 문자로 복원
            return html.unescape(m.group(1))
    return ""


def _entry_image(entry) -> str:
    """RSS 엔트리의 media:content / media:thumbnail / enclosure에서 이미지 URL."""
    for key in ("media_content", "media_thumbnail"):
        for media in entry.get(key) or []:
            url = media.get("url", "")
            if url.startswith("http"):
                return url
    for link in entry.get("links") or []:
        if link.get("type", "").startswith("image/") and link.get("href", "").startswith("http"):
            return link["href"]
    return ""


def _fetch_page(url: str) -> tuple[str, str]:
    """기사 페이지에서 (본문, og:image URL)을 추출한다."""
    try:
        resp = httpx.get(
            url,
            headers={"User-Agent": USER_AGENT},
            follow_redirects=True,
            timeout=15.0,
        )
        if resp.status_code < 400:
            text = trafilatura.extract(resp.text, include_comments=False)
            return text or "", _og_image(resp.text)
        log.debug("본문 요청 실패 %s: HTTP %d", url, resp.status_code)
    except Exception as e:
        log.debug("본문 추출 실패 %s: %s", url, e)
    return "", ""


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
                image = _entry_image(entry)
                if fetch_body:
                    full, og_image = _fetch_page(url)
                    if len(full) > len(body):
                        body = full
                    if not image:
                        image = og_image
                    time.sleep(0.2)  # 언론사 서버 배려

                conn.execute(
                    """INSERT INTO articles(url, outlet, category, title, body, image_url, published_at)
                       VALUES (?, ?, ?, ?, ?, ?, ?)""",
                    (
                        url,
                        feed["outlet"],
                        feed["category"],
                        title,
                        body,
                        image,
                        _entry_time(entry).isoformat(),
                    ),
                )
                new_count += 1
            conn.commit()
            log.info("%s(%s): 누적 신규 %d건", feed["outlet"], feed["category"], new_count)
    finally:
        conn.close()
    return new_count


def backfill_images(db_path=None, limit: int | None = None) -> int:
    """image_url이 비어 있는 기존 기사들의 og:image를 채운다. 반환값은 채운 건수."""
    conn = get_conn(db_path)
    filled = 0
    try:
        rows = conn.execute(
            "SELECT id, url FROM articles WHERE image_url = '' ORDER BY published_at DESC"
            + (f" LIMIT {int(limit)}" if limit else "")
        ).fetchall()
        log.info("이미지 백필 대상 %d건", len(rows))
        for row in rows:
            _, image = _fetch_page(row["url"])
            if image:
                conn.execute(
                    "UPDATE articles SET image_url = ? WHERE id = ?", (image, row["id"])
                )
                filled += 1
                if filled % 25 == 0:
                    conn.commit()
                    log.info("이미지 백필 진행: %d건", filled)
            time.sleep(0.15)
        conn.commit()
    finally:
        conn.close()
    return filled
