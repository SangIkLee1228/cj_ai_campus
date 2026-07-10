"""사건/이슈 단위 공통 팩트 추출.

핵심 원칙: LLM에게 "요약"이 아니라 "교차 검증"을 시킨다.
같은 사건을 다룬 여러 언론사 기사를 한 프롬프트에 넣고,
'2개 이상 언론사가 공통으로 보도한 검증 가능한 사실'만 추출하게 한다.
의견·논평·전망·익명 인용은 명시적으로 배제한다.

ANTHROPIC_API_KEY가 없으면 휴리스틱 폴백(대표 기사 제목/리드 문장)으로
동작해 오프라인에서도 파이프라인 전체를 돌려볼 수 있다.
"""

import logging

from . import claude
from .preprocess import clean_text, split_sentences

log = logging.getLogger(__name__)

# '기사 흐름'(사건별 title/desc, 이슈의 timeline_summary)은 아직 LLM API를
# 적용하지 않기로 했다 (다각도 요약/객관적 팩트만 우선 적용). 준비되면 이
# 플래그를 True로 바꾸면 된다.
_EVENT_FACTS_USE_LLM = False

EVENT_SYSTEM = """너는 뉴스 팩트체크 편집자다. 같은 사건을 다룬 여러 언론사 기사를 비교해,
모든 언론사가 공통으로 보도한 '객관적 사실'만 추려낸다.

규칙:
- 사실(fact)은 반드시 2개 이상의 언론사 기사에서 공통으로 확인되는 내용만 포함한다.
- 기자의 해석, 논평, 전망, 익명 관계자 인용, 특정 진영의 주장은 사실에 넣지 않는다.
  (주체가 명확한 공식 발표·발언은 "누가 ~라고 밝혔다" 형태로 사실에 포함할 수 있다.)
- 숫자, 날짜, 기관/인물 이름은 기사에 있는 그대로 쓴다. 기사에 없는 내용을 지어내지 않는다.
- 반드시 아래 JSON 형식으로만 답한다. 다른 텍스트를 붙이지 않는다.

{"title": "사건을 한 문장으로 (20자 내외)", "desc": "사건 핵심 한 줄 요약 (60자 내외)", "facts": ["공통 사실 1", "공통 사실 2", "..."]}"""

ISSUE_SYSTEM = """너는 뉴스 팩트체크 편집자다. 하나의 이슈를 구성하는 사건 목록을 보고
이슈의 현재 상태를 사실 기반으로 정리한다.

규칙:
- objective_fact: 이슈의 현재 상태를 사실만으로 정리한다. 문장 수를 임의로 줄이지
  말고, 사건 목록에 있는 검증 가능한 사실을 빠짐없이 담는다. 해석·전망·추측은 금지.
- category: 정치, 경제, 사회, 국제, 문화, IT 중 하나.
- 반드시 아래 JSON 형식으로만 답한다. 다른 텍스트를 붙이지 않는다.

{"title": "이슈 제목 (25자 내외)", "category": "정치", "objective_fact": "..."}"""

OUTLET_ANGLE_SYSTEM = """너는 언론 비평 편집자다. 같은 사건을 다룬 여러 언론사의 기사를 비교해,
각 언론사가 이 사건의 어떤 측면을 강조했는지 한눈에 비교할 수 있도록 정리한다.

규칙:
- quote는 해당 언론사 기사가 무엇을 강조·해석했는지를 1문장(40자 내외)으로 새로 표현한다.
  원문 제목이나 문장을 그대로 베끼지 않는다.
- 언론사 이름, 진영(진보/보수) 라벨, 편향 판단을 quote 안에 넣지 않는다. 그 언론사가
  다룬 관점(예: 어떤 주체의 입장을 부각했는지, 어떤 영향/쟁점에 주목했는지)만 서술한다.
- 입력으로 주어진 기사에 없는 내용을 지어내지 않는다.
- 입력에 주어진 언론사 각각에 대해 하나씩만 응답한다.
- 반드시 아래 JSON 형식으로만 답한다. 다른 텍스트를 붙이지 않는다.

{"outlets": [{"outlet": "언론사명", "quote": "..."}]}"""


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

    '기사 흐름'(사건별 title/desc)은 아직 API를 쓰지 않기로 해
    (_EVENT_FACTS_USE_LLM) 지금은 항상 휴리스틱 폴백을 쓴다.
    """
    if _EVENT_FACTS_USE_LLM and claude.is_configured() and len(articles) >= 2:
        try:
            user = (
                f"다음은 같은 사건을 다룬 기사 {len(articles)}건이다.\n\n"
                f"{_format_articles(articles)}"
            )
            result = claude.parse_json_block(claude.chat(EVENT_SYSTEM, user))
            return {
                "title": str(result.get("title", "")).strip(),
                "desc": str(result.get("desc", "")).strip(),
                "facts": [str(f).strip() for f in result.get("facts", []) if str(f).strip()],
            }
        except (claude.ClaudeError, ValueError, KeyError) as e:
            log.warning("Claude 사건 팩트 추출 실패, 휴리스틱 폴백 사용: %s", e)
    return _heuristic_event(articles)


def summarize_issue(issue_title_hint: str, events: list[dict]) -> dict:
    """이슈 전체(사건 목록)를 종합.

    events 항목: {"date": str, "title": str, "desc": str, "facts": [str]}
    반환: {"title", "category", "objective_fact", "timeline_summary"}

    objective_fact/title/category는 설정된 경우 LLM으로 생성한다. 반면
    timeline_summary('기사 흐름'의 AI 요약)는 아직 API를 쓰지 않기로 해
    항상 휴리스틱으로만 만든다.
    """
    timeline_summary = _heuristic_timeline_summary(events)
    if claude.is_configured() and events:
        try:
            lines = []
            for ev in events:
                facts = " / ".join(ev.get("facts", [])[:4])
                lines.append(f"- {ev['date'][:10]}: {ev['title']} — {ev['desc']} (사실: {facts})")
            user = "다음은 하나의 이슈를 구성하는 사건들의 시간순 목록이다.\n\n" + "\n".join(lines)
            result = claude.parse_json_block(claude.chat(ISSUE_SYSTEM, user))
            return {
                "title": str(result.get("title", issue_title_hint)).strip(),
                "category": str(result.get("category", "정치")).strip(),
                "objective_fact": str(result.get("objective_fact", "")).strip(),
                "timeline_summary": timeline_summary,
            }
        except (claude.ClaudeError, ValueError, KeyError) as e:
            log.warning("Claude 이슈 요약 실패, 휴리스틱 폴백 사용: %s", e)
    heuristic = _heuristic_issue(issue_title_hint, events)
    heuristic["timeline_summary"] = timeline_summary
    return heuristic


def summarize_outlet_angles(articles: list[dict], max_outlets: int = 5) -> list[dict]:
    """언론사별로 이 이슈를 어떤 관점에서 다뤘는지 요약 ('다각도 요약').

    articles: 이슈에 속한 기사 전체(published_at 오름차순). 언론사당 최신 기사
    하나만 골라 LLM에 넘긴다.
    반환: [{"outlet": str, "quote": str}, ...] (최대 max_outlets개, 최신 언론사 우선)
    """
    if not articles:
        return []

    latest_by_outlet: dict[str, dict] = {}
    for a in articles:
        latest_by_outlet[a["outlet"]] = a
    picked = list(latest_by_outlet.values())[-max_outlets:]
    picked.reverse()  # 최신 언론사 우선

    if claude.is_configured() and len(picked) >= 2:
        try:
            user = (
                f"다음은 같은 사건을 다룬 언론사 {len(picked)}곳의 기사다.\n\n"
                f"{_format_articles(picked, max_articles=len(picked))}"
            )
            result = claude.parse_json_block(claude.chat(OUTLET_ANGLE_SYSTEM, user))
            quotes = [
                {
                    "outlet": str(o.get("outlet", "")).strip(),
                    "quote": str(o.get("quote", "")).strip(),
                }
                for o in result.get("outlets", [])
                if str(o.get("outlet", "")).strip() and str(o.get("quote", "")).strip()
            ]
            if quotes:
                return quotes[:max_outlets]
        except (claude.ClaudeError, ValueError, KeyError) as e:
            log.warning("Claude 언론사별 관점 요약 실패, 휴리스틱 폴백 사용: %s", e)
    return _heuristic_outlet_angles(picked)


# --- LLM 없이 동작하는 폴백 (품질은 낮지만 파이프라인 검증용) ---

def _heuristic_event(articles: list[dict]) -> dict:
    rep = max(articles, key=lambda a: len(a["body"]))
    sentences = split_sentences(clean_text(rep["body"]))
    desc = sentences[0] if sentences else rep["title"]
    facts = sentences[:2] if len(articles) >= 2 else []
    return {"title": rep["title"][:40], "desc": desc[:120], "facts": facts}


def _heuristic_timeline_summary(events: list[dict]) -> str:
    return " → ".join(ev["title"] for ev in events[-4:])


def _heuristic_issue(issue_title_hint: str, events: list[dict]) -> dict:
    latest = events[-1] if events else {}
    objective = " ".join(latest.get("facts", [])[:2]) or latest.get("desc", "")
    return {
        "title": issue_title_hint or latest.get("title", ""),
        "category": "정치",
        "objective_fact": objective,
        "timeline_summary": _heuristic_timeline_summary(events),
    }


def _heuristic_outlet_angles(picked: list[dict]) -> list[dict]:
    """LLM 없이 동작하는 폴백: 언론사별 헤드라인을 그대로 노출."""
    return [{"outlet": a["outlet"], "quote": a["title"]} for a in picked]
