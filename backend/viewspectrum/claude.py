"""Anthropic Claude API 클라이언트.

Luxia 대신 공식 anthropic SDK로 사실 추출/요약을 수행한다.
ANTHROPIC_API_KEY가 없으면 호출 시 ClaudeError를 던지고, facts.py는
이를 잡아 휴리스틱 폴백으로 동작한다 (오프라인에서도 파이프라인 전체를
돌려볼 수 있다).
"""

import json
import re

import anthropic

from . import config


class ClaudeError(RuntimeError):
    pass


_client: anthropic.Anthropic | None = None


def is_configured() -> bool:
    return bool(config.ANTHROPIC_API_KEY)


def _get_client() -> anthropic.Anthropic:
    global _client
    if _client is None:
        _client = anthropic.Anthropic(api_key=config.ANTHROPIC_API_KEY)
    return _client


def chat(system: str, user: str, timeout: float = 60.0) -> str:
    if not is_configured():
        raise ClaudeError("ANTHROPIC_API_KEY가 설정되지 않았습니다 (.env 확인)")

    client = _get_client()
    try:
        response = client.with_options(timeout=timeout).messages.create(
            model=config.ANTHROPIC_MODEL,
            max_tokens=2048,
            system=system,
            messages=[{"role": "user", "content": user}],
        )
    except anthropic.APIError as e:
        raise ClaudeError(f"Claude API 오류: {e}") from e

    for block in response.content:
        if block.type == "text":
            return block.text
    raise ClaudeError("응답에서 텍스트를 찾지 못했습니다")


def parse_json_block(text: str) -> dict:
    """LLM 응답에서 첫 번째 JSON 오브젝트를 추출해 파싱한다."""
    text = re.sub(r"```(?:json)?", "", text).strip("` \n")
    start = text.find("{")
    if start == -1:
        raise ClaudeError(f"JSON 블록이 없습니다: {text[:200]}")
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return json.loads(text[start : i + 1])
    raise ClaudeError(f"JSON 블록이 닫히지 않았습니다: {text[:200]}")
