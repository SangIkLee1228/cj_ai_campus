<p align="center">
  <img src="NF_logo.png" alt="뉴스플로우 로고" width="360">
</p>

<h1 align="center">뉴스플로우 (NewsFlow)</h1>

<p align="center">
  하나의 이슈를, 여러 언론사의 시각으로 — 시간 순으로 따라가는 뉴스 앱
</p>

---

## 소개

**뉴스플로우**는 필터 버블과 언론사별 프레이밍 격차 문제를 해결하기 위해 만든 뉴스 앱입니다.
같은 사건을 다룬 여러 언론사 기사를 자동으로 묶고, AI가 언론사마다 공통으로 확인되는
**객관적 사실**과 언론사별로 갈리는 **관점 차이**를 구분해 보여줍니다. 흩어져 있는 기사를
따로 챙겨보는 대신, 하나의 이슈가 시간순으로 어떻게 전개됐는지 **타임라인**으로 한눈에
따라잡을 수 있습니다.

## 핵심 기능

| 기능 | 설명 |
|---|---|
| 🗞️ **뉴스 타임라인** | 하나의 이슈를 다룬 기사들을 시간순 사건 카드로 정리, 흐름을 놓치지 않게 함 |
| 🎯 **객관적 팩트** | 2개 이상 언론사가 공통으로 보도한 검증 가능한 사실만 AI로 추출 (해석·전망·논평 배제) |
| 🔀 **다각도 요약** | 같은 사건을 각 언론사가 어떤 관점에서 다뤘는지 나란히 비교 |
| 📊 **마이페이지 통계** | 내가 얼마나 균형 있게 뉴스를 소비했는지 열람 이력을 시각화 |
| 🔖 **스크랩 · 알림** | 관심 이슈 저장, 주요 이슈 업데이트 알림 |

## 기술 스택

```
app/       Flutter · Riverpod · go_router
backend/   FastAPI · SQLite · scikit-learn(TF-IDF) · kiwipiepy(형태소 분석)
LLM        Claude API (Anthropic) — 객관적 팩트 / 다각도 요약 생성
```

## 아키텍처

```
RSS 수집 ──▶ 전처리(명사 추출) ──▶ ① 기사→사건 클러스터링 ──▶ ② 사건→이슈 연결
                                                                    │
     Flutter 앱 ◀── REST API ◀── issues.json ◀── ③ 팩트 추출(Claude API) ◀─┘
```

1. **기사 → 사건 클러스터링**: TF-IDF + 코사인 유사도로 같은 사건을 다룬 기사를 묶음
2. **사건 → 이슈 연결**: 사건 단위 키워드 최댓값 유사도로 며칠~몇 주짜리 이슈 스토리라인 구성
3. **팩트 추출**: 사건에 묶인 기사들을 Claude API에 넣어 공통 팩트·언론사별 관점을 추출
   (API 키가 없으면 휴리스틱 폴백으로 오프라인 동작)

자세한 클러스터링 로직·튜닝 포인트는 [`backend/README.md`](backend/README.md) 참고.

## 프로젝트 구조

```
personal_project/
├─ app/                        Flutter 클라이언트
│  ├─ lib/features/            타임라인 · 기사 · 스크랩 · 마이페이지 화면
│  └─ lib/core/                라우팅 · 테마 · provider
├─ backend/                    FastAPI + 뉴스 파이프라인
│  ├─ viewspectrum/            수집 · 클러스터링 · 팩트 추출 파이프라인
│  └─ api/                     Flutter가 붙는 REST API
├─ 뉴스앱_개발계획서_v2.md      기획 배경 · 페르소나 · 와이어프레임
└─ 뉴스앱_기획서_v2.pdf
```

## 시작하기

### 1. 백엔드

```powershell
cd backend
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

copy .env.example .env      # ANTHROPIC_API_KEY 등 채우기
python -m viewspectrum.pipeline run       # 수집 → 클러스터링 → 팩트 추출 → 내보내기
uvicorn api.main:app --reload --port 8000 # Flutter가 붙을 API 서버
```

API 키 없이 파이프라인 동작만 확인하려면 `python -m viewspectrum.pipeline demo`로
오프라인 샘플 데이터를 사용할 수 있습니다.

### 2. 앱

```powershell
cd app
flutter pub get
flutter run -d chrome --web-port=5000
```

기본값으로 `http://localhost:8000`의 백엔드 API를 바라봅니다. 다른 주소를 쓰려면
`--dart-define=VS_API_URL=<url>`로 덮어쓸 수 있습니다.

## 문서

- [백엔드 파이프라인 상세 문서](backend/README.md) — 클러스터링 알고리즘, 튜닝 포인트, 실전 검증 결과
- [기획 배경 · 페르소나 · 와이어프레임](뉴스앱_개발계획서_v2.md)
