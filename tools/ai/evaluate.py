"""Open Images의 "맞음/아님" 정답으로 태그마다 점수를 잰다. "아님" 정답이 우리 뜻과 달라 임계값을 정하는 데는 쓰지 않는다(README 참고).
사용법: python evaluate.py <작업 폴더> <text.npz> <val.npz> <test.npz> [결과.json]"""
import json, sys
from pathlib import Path
import numpy as np

root = Path(sys.argv[1]); truth = json.loads((root / 'eval.json').read_text(encoding='utf8')); text = np.load(sys.argv[2])
TARGET = .92  # val에서 요구하는 정밀도. test 합격선 0.90보다 조금 높게 둔다
tags = list(text.files); unit = lambda x: x / np.linalg.norm(x, axis=-1, keepdims=True)
T = unit(np.stack([unit(text[t].reshape(-1, text[t].shape[-1])).mean(0) for t in tags]))


def load(p):
    d = np.load(p); ids = [str(i) for i in d['ids']]; return ids, unit(d['v'])


def sides(ids, tag):
    y = np.array([truth[i]['tags'].get(tag, -1) for i in ids]); rand = np.array([truth[i]['random'] for i in ids])
    return y == 1, y == 0, rand


def ap(p, n):
    s = np.r_[p, n]; y = np.r_[np.ones(len(p)), np.zeros(len(n))][np.argsort(-s)]
    return float((np.cumsum(y) / np.arange(1, len(y) + 1))[y == 1].mean())


def wilson(k, n, z=1.96):
    if n == 0: return 0.
    p = k / n; return (p + z * z / 2 / n - z * np.sqrt(p * (1 - p) / n + z * z / 4 / n / n)) / (1 + z * z / n)


(vi, V), (ti, X) = load(sys.argv[3]), load(sys.argv[4]); res = {}
print(f"{'태그':11}{'AP원점수':>8}{'AP차이':>7} |{'임계값':>7}{'val재현':>7} | test {'정밀':>5}{'(하한)':>7}{'재현':>6}{'맞음':>5}{'아님':>5} | 무작위에서 붙는 비율")
for k, tag in enumerate(tags):
    if tag == 'landscape': pass
    vs, xs = V @ T.T, X @ T.T
    # 사진마다 모든 태그의 평균 점수를 빼면 "아무 문구와도 잘 맞는 사진"의 치우침이 준다
    vd, xd = vs[:, k] - vs.mean(1), xs[:, k] - xs.mean(1)
    p, n, r = sides(vi, tag); P, N, R = sides(ti, tag)
    if not n.any(): res[tag] = None; print(f'{tag:11} 아님 정답이 없어 임계값을 정할 수 없음'); continue
    a, b = ap(vs[p, k], vs[n, k]), ap(vd[p], vd[n])
    v, x = vd, xd
    best = None
    for th in np.unique(v[p | n]):
        tp, fp = (v[p] >= th).sum(), (v[n] >= th).sum()
        if tp / max(tp + fp, 1) >= TARGET: best = float(th); break
    if best is None: res[tag] = None; print(f'{tag:11}{a:8.3f}{b:7.3f} | 정밀도 {TARGET}에 이르는 임계값 없음'); continue
    tp, fp = int((x[P] >= best).sum()), int((x[N] >= best).sum())
    res[tag] = dict(threshold=best, precision=tp / max(tp + fp, 1), low=wilson(tp, tp + fp), recall=tp / P.sum(), pos=int(P.sum()), neg=int(N.sum()), random=float((x[R] >= best).mean()))
    e = res[tag]; print(f"{tag:11}{a:8.3f}{b:7.3f} |{best:7.3f}{(v[p] >= best).mean():7.2f} | {e['precision']:10.3f}{e['low']:7.2f}{e['recall']:6.2f}{e['pos']:6}{e['neg']:6} | {e['random'] * 100:5.1f}%")
if len(sys.argv) > 5: Path(sys.argv[5]).write_text(json.dumps(res, indent=1), encoding='utf8')
