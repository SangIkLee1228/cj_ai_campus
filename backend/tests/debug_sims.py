"""샘플 기사 간 유사도 분포를 확인해 임계값을 보정하기 위한 스크립트."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
sys.stdout.reconfigure(encoding="utf-8")

from viewspectrum.cluster import top_keywords, vectorize
from viewspectrum.preprocess import doc_tokens

samples = json.loads(
    (Path(__file__).parent / "sample_articles.json").read_text(encoding="utf-8")
)
# 정답 사건 라벨 (url 접미사 기준: a1, a2, a3, b1, b2, c1)
labels = [s["url"].rsplit("/", 1)[1] for s in samples]

tokens = [doc_tokens(s["title"], s["body"]) for s in samples]
matrix, vectorizer = vectorize(tokens)
features = vectorizer.get_feature_names_out()
sims = (matrix @ matrix.T).toarray()

print("=== 같은 사건 (묶여야 함) ===")
same = []
for i in range(len(samples)):
    for j in range(i + 1, len(samples)):
        if labels[i] == labels[j]:
            same.append(sims[i][j])
            print(f"  {labels[i]}: {samples[i]['outlet']} vs {samples[j]['outlet']}: {sims[i][j]:.3f}")

print("\n=== 다른 사건, 같은 이슈 (묶이면 안 됨, 이슈로만 연결) ===")
cross = []
for i in range(len(samples)):
    for j in range(i + 1, len(samples)):
        if labels[i] != labels[j] and labels[i][0] == labels[j][0]:
            cross.append(sims[i][j])
print(f"  min={min(cross):.3f} max={max(cross):.3f}")

print("\n=== 무관한 기사 ===")
other = [
    sims[i][j]
    for i in range(len(samples))
    for j in range(i + 1, len(samples))
    if labels[i][0] != labels[j][0]
]
print(f"  min={min(other):.3f} max={max(other):.3f}")

print(f"\n같은 사건 유사도: min={min(same):.3f} / 권장 임계값은 이보다 낮고 {max(cross):.3f}보다 높아야 함")

print("\n=== 사건별 키워드 ===")
event_kws, event_centroids = {}, {}
from scipy.sparse import csr_matrix, vstack
from sklearn.preprocessing import normalize

for lab in sorted(set(labels)):
    members = [i for i, l in enumerate(labels) if l == lab]
    event_kws[lab] = top_keywords(matrix, members, features)
    event_centroids[lab] = normalize(
        csr_matrix(vstack([matrix[i] for i in members]).sum(axis=0))
    )
    print(f"  {lab}: {event_kws[lab]}")

print("\n=== 이슈 매칭 점수: cosine(이슈 키워드 벡터, 사건 centroid) ===")
for issue_lab in sorted(set(labels)):
    issue_vec = vectorizer.transform([event_kws[issue_lab]])
    for ev_lab in sorted(set(labels)):
        if ev_lab == issue_lab:
            continue
        score = float((issue_vec @ event_centroids[ev_lab].T).toarray()[0][0])
        shared = len(set(event_kws[issue_lab]) & set(event_kws[ev_lab]))
        marker = "★같은이슈" if issue_lab[0] == ev_lab[0] else ""
        print(f"  이슈[{issue_lab}] <- 사건[{ev_lab}]: {score:.3f} (공유키워드 {shared}) {marker}")
