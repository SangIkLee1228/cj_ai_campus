"""Luxia Cloud LLM API 클라이언트.

Luxia 플랫폼(platform.luxiacloud.com)은 서비스별로 bridge.luxiacloud.com
엔드포인트와 `apikey` 헤더를 쓰는 패턴이다. 정확한 채팅 엔드포인트/모델명은
콘솔 문서 기준으로 .env(LUXIA_API_URL, LUXIA_MODEL)에 설정한다.
요청은 OpenAI 호환 형식(model/messages)으로 보내고, 응답은 흔한 필드명들을
순서대로 탐색해 파싱하므로 스펙이 조금 달라도 대부분 동작한다.
"""

import json
import re

import httpx

from . import config


class LuxiaError(RuntimeError):
    pass


def is_configured() -> bool:
    return bool(config.LUXIA_API_KEY and config.LUXIA_API_URL)


def chat(system: str, user: str, temperature: float = 0.2, timeout: float = 60.0) -> str:
    if not is_configured():
        raise LuxiaError("LUXIA_API_KEY가 설정되지 않았습니다 (.env 확인)")

    payload = {
        "model": config.LUXIA_MODEL,
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": user},
        ],
        "temperature": temperature,
    }
    headers = {
        "Content-Type": "application/json",
        "apikey": config.LUXIA_API_KEY,
        "Authorization": f"Bearer {config.LUXIA_API_KEY}",
    }
    resp = httpx.post(config.LUXIA_API_URL, json=payload, headers=headers, timeout=timeout)
    if resp.status_code >= 400:
        raise LuxiaError(f"Luxia API 오류 {resp.status_code}: {resp.text[:500]}")
    return _extract_text(resp.json())


def _extract_text(data) -> str:
    """OpenAI 스타일과 그 외 흔한 응답 형태에서 생성 텍스트를 찾는다."""
    if isinstance(data, str):
        return data
    if isinstance(data, dict):
        choices = data.get("choices")
        if isinstance(choices, list) and choices:
            first = choices[0]
            msg = first.get("message") or {}
            if msg.get("content"):
                return msg["content"]
            if first.get("text"):
                return first["text"]
        for key in ("content", "answer", "result", "text", "output", "response", "data"):
            value = data.get(key)
            if isinstance(value, str) and value.strip():
                return value
            if isinstance(value, (dict, list)):
                nested = _extract_text(value)
                if nested:
                    return nested
    if isinstance(data, list) and data:
        return _extract_text(data[0])
    raise LuxiaError(f"응답에서 텍스트를 찾지 못했습니다: {json.dumps(data, ensure_ascii=False)[:300]}")


def parse_json_block(text: str) -> dict:
    """LLM 응답에서 첫 번째 JSON 오브젝트를 추출해 파싱한다."""
    text = re.sub(r"```(?:json)?", "", text).strip("` \n")
    start = text.find("{")
    if start == -1:
        raise LuxiaError(f"JSON 블록이 없습니다: {text[:200]}")
    depth = 0
    for i in range(start, len(text)):
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return json.loads(text[start : i + 1])
    raise LuxiaError(f"JSON 블록이 닫히지 않았습니다: {text[:200]}")
