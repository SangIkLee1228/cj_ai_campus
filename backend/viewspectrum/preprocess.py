"""기사 텍스트 정제 및 명사 토큰 추출.

kiwipiepy(한국어 형태소 분석기)가 설치되어 있으면 명사만 뽑아 쓰고,
없으면 정규식 기반 토큰으로 폴백한다. 클러스터링 품질은 kiwi 쪽이
훨씬 좋으므로 requirements.txt 에 포함해 두었다.
"""

import html
import re

try:
    from kiwipiepy import Kiwi

    _kiwi = Kiwi()
except ImportError:  # pragma: no cover
    _kiwi = None

# 뉴스 본문에 흔한 보일러플레이트/무의미 토큰
STOPWORDS = {
    "기자", "뉴스", "무단", "전재", "재배포", "금지", "제공", "사진", "연합뉴스",
    "오늘", "이번", "지난", "관련", "대한", "위해", "통해", "따르", "경우",
    "이날", "가운데", "대해", "면서", "라며", "다고", "것으로", "했다", "밝혔다",
    "말했다", "전했다", "보도", "기사", "속보", "단독", "종합", "영상", "앵커",
}

_BOILERPLATE_RE = re.compile(
    r"(무단\s*전재.*?금지|저작권자\s*ⓒ?.*?$|\[?사진\s*=.*?\]?|"
    r"Key\s*Points\s*-?|"  # 매일경제 기사 상단 AI 요약 헤더
    r"[가-힣]{2,4}\s*기자\s*[\w.%-]*@[\w.-]+|[\w.%-]+@[\w.-]+\.[a-z]{2,})",
    re.MULTILINE,
)
_URL_RE = re.compile(r"https?://\S+")
_WS_RE = re.compile(r"\s+")
_TOKEN_RE = re.compile(r"[가-힣A-Za-z0-9]{2,}")
# RSS 요약 폴백 시 raw HTML이 그대로 들어올 수 있다 (본문 추출 실패 언론사)
_HTML_TAG_RE = re.compile(r"<[^>]+>")


def clean_text(text: str) -> str:
    text = html.unescape(text or "")
    text = _HTML_TAG_RE.sub(" ", text)
    text = _URL_RE.sub(" ", text)
    text = _BOILERPLATE_RE.sub(" ", text)
    return _WS_RE.sub(" ", text).strip()


def extract_nouns(text: str) -> list[str]:
    if _kiwi is not None:
        tokens = [
            t.form
            for t in _kiwi.tokenize(text)
            # NNG/NNP: 일반/고유명사, SL: 외국어(영문), SN: 숫자
            if t.tag in ("NNG", "NNP", "SL", "SN") and len(t.form) >= 2
        ]
    else:
        tokens = _TOKEN_RE.findall(text)
    return [t for t in tokens if t not in STOPWORDS]


def doc_tokens(title: str, body: str, lead_chars: int = 1200) -> list[str]:
    """클러스터링용 문서 표현: 제목(3배 가중) + 리드 문단 명사 + 인접 바이그램.

    뉴스 기사는 핵심 사실을 앞부분에 몰아 쓰므로 본문은 앞 lead_chars 만 사용.
    바이그램은 '특별_감찰관', '기준_금리' 같은 복합 개념을 잡아 준다.
    """
    title_nouns = extract_nouns(clean_text(title))
    body_nouns = extract_nouns(clean_text(body)[:lead_chars])
    nouns = title_nouns * 3 + body_nouns
    bigrams = [f"{a}_{b}" for a, b in zip(nouns, nouns[1:])]
    return nouns + bigrams


def split_sentences(text: str) -> list[str]:
    if _kiwi is not None:
        return [s.text.strip() for s in _kiwi.split_into_sents(text) if s.text.strip()]
    parts = re.split(r"(?<=[.!?다])\s+", text)
    return [p.strip() for p in parts if p.strip()]
