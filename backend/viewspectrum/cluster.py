"""2단계 뉴스 클러스터링.

1단계 — 기사 -> 사건(event):
    시간순으로 기사를 훑으며, 최근 EVENT_WINDOW_HOURS 안에 갱신된 사건
    클러스터의 중심 벡터(centroid)와 코사인 유사도를 비교해 임계값 이상이면
    합류, 아니면 새 사건을 만든다 (greedy single-pass centroid clustering).
    같은 발표/사고를 여러 언론사가 하루 이틀 사이에 보도하는 패턴에 맞춘
    좁은 시간창 + 높은 유사도 기준.

2단계 — 사건 -> 이슈(issue):
    이슈를 구성하는 각 사건의 키워드 목록을 현재 실행의 TF-IDF 공간으로
    변환한 뒤, 새 사건의 중심 벡터와 코사인 유사도를 재서 그중 최댓값
    (max-linkage)이 임계값 이상 + 공유 키워드 2개 이상이면 같은
    스토리라인으로 연결한다. 이슈 전체 키워드를 하나로 합쳐 비교하면
    이슈가 커질수록 벡터가 희석돼 연결이 끊기므로, 사건 단위 최댓값을
    쓴다. 몇 주에 걸친 이슈는 국면마다 문면이 달라지므로(결의안 ->
    입장 표명 -> 공석 300일) 사건끼리보다 낮은 임계값을 쓰되, 무관한
    이슈와의 유사도(실측상 거의 0)와는 충분한 간격이 있다.
"""

from dataclasses import dataclass, field
from datetime import datetime, timedelta

import numpy as np
from scipy.sparse import csr_matrix, vstack
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.preprocessing import normalize


def vectorize(token_lists: list[list[str]]) -> tuple[csr_matrix, TfidfVectorizer]:
    """사전 토큰화된 문서들을 L2 정규화된 TF-IDF 행렬로 변환."""
    vec = TfidfVectorizer(analyzer=lambda x: x, sublinear_tf=True)
    matrix = vec.fit_transform(token_lists)
    return matrix, vec


@dataclass
class EventCluster:
    members: list[int] = field(default_factory=list)
    centroid: csr_matrix | None = None
    last_time: datetime | None = None


def cluster_events(
    times: list[datetime],
    matrix: csr_matrix,
    sim_threshold: float,
    window_hours: int,
) -> list[EventCluster]:
    """시간순 greedy centroid 클러스터링."""
    order = sorted(range(len(times)), key=lambda i: times[i])
    window = timedelta(hours=window_hours)
    clusters: list[EventCluster] = []

    for i in order:
        row = matrix[i]
        best, best_sim = None, 0.0
        for c in clusters:
            if times[i] - c.last_time > window:
                continue
            sim = float(row.multiply(c.centroid).sum())
            if sim > best_sim:
                best, best_sim = c, sim

        if best is not None and best_sim >= sim_threshold:
            best.members.append(i)
            summed = vstack([matrix[j] for j in best.members]).sum(axis=0)
            best.centroid = normalize(csr_matrix(summed))
            best.last_time = max(best.last_time, times[i])
        else:
            clusters.append(
                EventCluster(members=[i], centroid=row.copy(), last_time=times[i])
            )

    return clusters


def top_keywords(
    matrix: csr_matrix,
    members: list[int],
    feature_names: np.ndarray,
    k: int = 15,
) -> list[str]:
    """클러스터 평균 TF-IDF 가중치 기준 상위 k개 키워드 (바이그램 제외 단일어 우선)."""
    mean_vec = np.asarray(
        vstack([matrix[j] for j in members]).mean(axis=0)
    ).ravel()
    ranked = np.argsort(mean_vec)[::-1]
    keywords: list[str] = []
    for idx in ranked:
        if mean_vec[idx] <= 0:
            break
        term = feature_names[idx]
        if "_" in term:  # 바이그램은 자카드 매칭에서 노이즈가 커서 제외
            continue
        keywords.append(term)
        if len(keywords) >= k:
            break
    return keywords


def match_issue(
    event_centroid: csr_matrix,
    event_keywords: list[str],
    event_time: datetime,
    issues: list[dict],
    vectorizer: TfidfVectorizer,
    sim_threshold: float,
    window_days: int,
) -> int | None:
    """사건을 기존 이슈에 연결 (max-linkage).

    issues 항목: {id, updated_at(datetime), event_keywords(list[list[str]])}
    이슈에 속한 각 사건의 키워드 벡터와 새 사건 중심 벡터의 코사인
    유사도 최댓값이 임계값 이상이고 공유 키워드가 2개 이상인 이슈 중
    가장 유사한 것을 고른다. 없으면 None (새 이슈 생성 신호).
    """
    ev_set = set(event_keywords)
    window = timedelta(days=window_days)
    best_id, best_score = None, 0.0

    for issue in issues:
        if event_time - issue["updated_at"] > window:
            continue
        kw_lists = [
            kws for kws in issue["event_keywords"] if len(ev_set & set(kws)) >= 2
        ]
        if not kw_lists:
            continue
        sims = (vectorizer.transform(kw_lists) @ event_centroid.T).toarray()
        score = float(sims.max())
        if score > best_score:
            best_id, best_score = issue["id"], score

    return best_id if best_score >= sim_threshold else None
