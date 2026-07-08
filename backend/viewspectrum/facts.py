"""사건/이슈 단위 공통 팩트 추출.

핵심 원칙: LLM에게 "요약"이 아니라 "교차 검증"을 시킨다.
같은 사건을 다룬 여러 언론사 기사를 한 프롬프트에 넣고,
'2개 이상 언론사가 공통으로 보도한 검증 가능한 사실'만 추출하게 한다.
의견·논평·전망·익명 인용은 명시적으로 배제한다.

LUXIA_API_KEY가 없으면 휴리스틱 폴백(대표 기사 제목/리드 문장)으로
동작해 오프라인에서도 파이프라인 전체를 돌려볼 수 있다.
"""

import logging

from . import luxia
from .preprocess import clean_text, split_sentences

log = logging.getLogger(__name__)

EVENT_SYSTEM = """너는 뉴스 팩트체크 편집자다. 같은 사건을 다룬 여러 언론사 기사를 비교해,
모든 언론사가 공통으로 보도한 '객관적 사실'만 추려낸다.

규칙:
- 사실(fact)은 반드시 2개 이상의 언론사 기사에서 공통으로 확인되는 내용만 포함한다.
- 기자의 해석, 논평, 전망, 익명 관계자 인용, 특정 진영의 주장은 사실에 넣지 않는다.
  (주체가 명확한 공식 발표·발언은 "누가 ~라고 밝혔다" 형태로 사실에 포함할 수 있다.)
- 숫자, 날짜, 기관/인물 이름은 기사에 있는 그대로 쓴다. 기사에 없는 내용을 지어내지 않는다.
- 반드시 아래 JSON 형식으로만 답한다. 다른 텍스트를 붙이지 않는다.

{"title": "사건을 한 문장으로 (20자 내외)", "desc": "사건 핵심 한 줄 요약 (60자 내외)", "facts": ["공통 사실 1", "공통 사실 2", "..."]}"""

ISSUE_SYSTEM = """너는 뉴스 타임라인 편집자다. 하나의 이슈가 시간순으로 어떻게 전개됐는지
사건 목록을 보고 이슈 전체를 정리한다.

규칙:
- objective_fact: 이슈의 현재 상태를 사실만으로 2~3문장 정리. 해석/전망 금지.
- timeline_summary: 처음부터 현재까지의 전개 흐름을 2~3문장으로 요약. 각 진영의 '입장'은
  "~측은 ~라는 입장이다" 형태로 중립적으로 기술한다.
- category: 정치, 경제, 사회, 국제, 문화, IT 중 하나.
- 반드시 아래 JSON 형식으로만 답한다.

{"title": "이슈 제목 (25자 내외)", "category": "정치", "objective_fact": "...", "timeline_summary": "..."}"""


def _format_articles(articles: list[dict], max_articles: int = 8, lead_chars: int = 600) -> str:
    lines = []
    for a in articles[:max_articles]:
        body = clean_text(a["body"])[:lead_chars]
        lines.append(
            f"[{a['outlet']} | {a['published_at'][:10]}]\n제목: {a['title']}\n본문: {body}"
        )
    return "\n\n".join(lines)


def extract_event_facts(articles: list[dict]) -> dict:
    """사건 클러스터의 기사들에서 공통 팩트를 추출.

    반환: {"title": str, "desc": str, "facts": [str]}
    """
    if luxia.is_configured() and len(articles) >= 2:
        try:
            user = (
                f"다음은 같은 사건을 다룬 기사 {len(articles)}건이다.\n\n"
                f"{_format_articles(articles)}"
            )
            result = luxia.parse_json_block(luxia.chat(EVENT_SYSTEM, user))
            return {
                "title": str(result.get("title", "")).strip(),
                "desc": str(result.get("desc", "")).strip(),
                "facts": [str(f).strip() for f in result.get("facts", []) if str(f).strip()],
            }
        except (luxia.LuxiaError, ValueError, KeyError) as e:
            log.warning("Luxia 사건 팩트 추출 실패, 휴리스틱 폴백 사용: %s", e)
    return _heuristic_event(articles)


def summarize_issue(issue_title_hint: str, events: list[dict]) -> dict:
    """이슈 전체(사건 목록)를 종합.

    events 항목: {"date": str, "title": str, "desc": str, "facts": [str]}
    반환: {"title", "category", "objective_fact", "timeline_summary"}
    """
    if luxia.is_configured() and events:
        try:
            lines = []
            for ev in events:
                facts = " / ".join(ev.get("facts", [])[:4])
                lines.append(f"- {ev['date'][:10]}: {ev['title']} — {ev['desc']} (사실: {facts})")
            user = "다음은 하나의 이슈를 구성하는 사건들의 시간순 목록이다.\n\n" + "\n".join(lines)
            result = luxia.parse_json_block(luxia.chat(ISSUE_SYSTEM, user))
            return {
                "title": str(result.get("title", issue_title_hint)).strip(),
                "category": str(result.get("category", "정치")).strip(),
                "objective_fact": str(result.get("objective_fact", "")).strip(),
                "timeline_summary": str(result.get("timeline_summary", "")).strip(),
            }
        except (luxia.LuxiaError, ValueError, KeyError) as e:
            log.warning("Luxia 이슈 요약 실패, 휴리스틱 폴백 사용: %s", e)
    return _heuristic_issue(issue_title_hint, events)


# --- LLM 없이 동작하는 폴백 (품질은 낮지만 파이프라인 검증용) ---

def _heuristic_event(articles: list[dict]) -> dict:
    rep = max(articles, key=lambda a: len(a["body"]))
    sentences = split_sentences(clean_text(rep["body"]))
    desc = sentences[0] if sentences else rep["title"]
    facts = sentences[:2] if len(articles) >= 2 else []
    return {"title": rep["title"][:40], "desc": desc[:120], "facts": facts}


def _heuristic_issue(issue_title_hint: str, events: list[dict]) -> dict:
    latest = events[-1] if events else {}
    objective = " ".join(latest.get("facts", [])[:2]) or latest.get("desc", "")
    summary = " → ".join(ev["title"] for ev in events[-4:])
    return {
        "title": issue_title_hint or latest.get("title", ""),
        "category": "정치",
        "objective_fact": objective,
        "timeline_summary": summary,
    }
