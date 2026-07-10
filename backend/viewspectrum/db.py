import json
import sqlite3
from datetime import datetime, timezone
from pathlib import Path

from . import config

SCHEMA = """
CREATE TABLE IF NOT EXISTS articles (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    url          TEXT UNIQUE NOT NULL,
    outlet       TEXT NOT NULL,
    category     TEXT NOT NULL DEFAULT '전체',
    title        TEXT NOT NULL,
    body         TEXT NOT NULL DEFAULT '',
    image_url    TEXT NOT NULL DEFAULT '',
    published_at TEXT NOT NULL,
    event_id     INTEGER
);
CREATE INDEX IF NOT EXISTS idx_articles_published ON articles(published_at);

CREATE TABLE IF NOT EXISTS events (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    issue_id INTEGER,
    date     TEXT NOT NULL,
    title    TEXT NOT NULL DEFAULT '',
    desc     TEXT NOT NULL DEFAULT '',
    keywords TEXT NOT NULL DEFAULT '[]',
    facts    TEXT NOT NULL DEFAULT '[]',
    dirty    INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS issues (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    title            TEXT NOT NULL DEFAULT '',
    category         TEXT NOT NULL DEFAULT '전체',
    updated_at       TEXT NOT NULL,
    objective_fact   TEXT NOT NULL DEFAULT '',
    timeline_summary TEXT NOT NULL DEFAULT '',
    outlet_quotes    TEXT NOT NULL DEFAULT '[]',
    keywords         TEXT NOT NULL DEFAULT '[]',
    dirty            INTEGER NOT NULL DEFAULT 1
);
"""


def get_conn(db_path: Path | None = None) -> sqlite3.Connection:
    path = Path(db_path or config.DB_PATH)
    path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(path)
    conn.row_factory = sqlite3.Row
    conn.executescript(SCHEMA)
    _migrate(conn)
    return conn


def _migrate(conn: sqlite3.Connection) -> None:
    """기존 DB에 새 컬럼을 추가한다 (CREATE IF NOT EXISTS는 컬럼을 못 늘린다)."""
    cols = {row[1] for row in conn.execute("PRAGMA table_info(articles)")}
    if "image_url" not in cols:
        conn.execute(
            "ALTER TABLE articles ADD COLUMN image_url TEXT NOT NULL DEFAULT ''"
        )
        conn.commit()

    issue_cols = {row[1] for row in conn.execute("PRAGMA table_info(issues)")}
    if "outlet_quotes" not in issue_cols:
        conn.execute(
            "ALTER TABLE issues ADD COLUMN outlet_quotes TEXT NOT NULL DEFAULT '[]'"
        )
        conn.commit()


def parse_dt(value: str) -> datetime:
    dt = datetime.fromisoformat(value)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt


def loads_list(value: str) -> list:
    try:
        parsed = json.loads(value)
        return parsed if isinstance(parsed, list) else []
    except (json.JSONDecodeError, TypeError):
        return []
