# 뉴스플로우 — Flutter 클라이언트

뉴스플로우 앱의 Flutter 클라이언트입니다. `backend/`의 REST API(`GET /issues` 등)를
호출해 이슈 타임라인, 다각도 요약, 객관적 팩트를 보여줍니다.

프로젝트 전체 개요는 [루트 README](../README.md)를 참고하세요.

## 화면 구성

| 탭 | 설명 |
|---|---|
| 영상 | 영상 뉴스 피드 |
| 기사 | 오늘의 이슈 랭킹, 카테고리별 기사 목록 |
| 타임라인 | 데일리 이슈 캐러셀, 내가 조회한 뉴스 타임라인 |
| 스크랩 | 저장한 이슈 |
| 마이페이지 | 열람 통계, 카테고리 순서·알림 설정 |

## 실행

```powershell
flutter pub get
flutter run -d chrome --web-port=5000
```

기본값으로 `http://localhost:8000`의 백엔드 API를 바라봅니다(`lib/core/providers.dart`).
다른 주소를 쓰려면 다음과 같이 덮어씁니다.

```powershell
flutter run -d chrome --web-port=5000 --dart-define=VS_API_URL=<url>
```

백엔드 없이 UI만 확인하려면 `assets/mock/`의 목업 데이터로도 동작합니다.

## 상태 관리 · 라우팅

- **Riverpod** (`flutter_riverpod`) — provider 기반 상태 관리 (`lib/core/providers.dart`)
- **go_router** — `StatefulShellRoute.indexedStack`으로 하단 탭 구성 (`lib/core/router/app_router.dart`)

## 테스트

```powershell
flutter analyze
flutter test
```
