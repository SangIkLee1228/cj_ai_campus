import os
from pathlib import Path

from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

DATA_DIR = BASE_DIR / "data"
OUT_DIR = BASE_DIR / "out"
DB_PATH = Path(os.getenv("VS_DB_PATH", DATA_DIR / "viewspectrum.db"))

LUXIA_API_URL = os.getenv(
    "LUXIA_API_URL", "https://bridge.luxiacloud.com/luxia/v1/chat/completions"
)
LUXIA_API_KEY = os.getenv("LUXIA_API_KEY", "")
LUXIA_MODEL = os.getenv("LUXIA_MODEL", "luxia3")

# Claude API (Anthropic) — facts.py의 기본 LLM 제공자
ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY", "")
ANTHROPIC_MODEL = os.getenv("ANTHROPIC_MODEL", "claude-opus-4-8")

# 기사 -> 사건(event) 클러스터링
EVENT_SIM_THRESHOLD = float(os.getenv("VS_EVENT_SIM_THRESHOLD", "0.25"))
EVENT_WINDOW_HOURS = int(os.getenv("VS_EVENT_WINDOW_HOURS", "72"))

# 사건 -> 이슈(issue) 스토리라인 연결
ISSUE_SIM_THRESHOLD = float(os.getenv("VS_ISSUE_SIM_THRESHOLD", "0.04"))
ISSUE_WINDOW_DAYS = int(os.getenv("VS_ISSUE_WINDOW_DAYS", "60"))

# 파이프라인 1회 실행 시 재클러스터링 대상 기사 범위
CLUSTER_WINDOW_DAYS = int(os.getenv("VS_CLUSTER_WINDOW_DAYS", "5"))
