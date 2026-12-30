"""평가용 사진을 고르고 축소본을 받는다. 사진은 저장소나 앱에 넣지 않는다.

Open Images V7: 주석 CC BY 4.0(Google), 사진은 CC BY 2.0으로 표시된 것만 고른다.
사용법: python fetch_eval.py <작업 폴더>   (oi/ 안에 공식 CSV가 있어야 한다. README 참고)
"""
import collections, concurrent.futures as cf, csv, io, json, random, sys, urllib.request
from pathlib import Path
from PIL import Image

root = Path(sys.argv[1])
# 태그 → (정답으로 볼 라벨, 아님으로 볼 라벨). 라벨 이름은 Open Images 것이다.
LABELS = {
    'person': (['Person'], ['Person']), 'selfie': (['Selfie'], ['Selfie']), 'food': (['Food'], ['Food']),
    'cafe': (['Coffeehouse'], ['Coffeehouse', 'Restaurant']), 'car': (['Car'], ['Car']),
    'landscape': (['Landscape', 'Nature'], []), 'sea': (['Sea', 'Ocean'], ['Sea', 'Ocean']), 'mountain': (['Mountain', 'Mountain range'], ['Mountain', 'Mountain range']),
    'sky': (['Sky'], ['Sky']), 'building': (['Building'], ['Building']), 'dog': (['Dog'], ['Dog']), 'cat': (['Cat'], ['Cat']),
    'animal': (['Animal', 'Bird'], ['Animal']), 'sports': (['Sports'], ['Sports']),
    'shopping': (['Shopping', 'Shopping mall', 'Supermarket', 'Retail'], ['Shopping', 'Shopping mall', 'Supermarket', 'Retail']),
    'document': (['Document'], ['Document']), 'receipt': (['Receipt'], ['Receipt']), 'screenshot': (['Screenshot'], ['Screenshot']),
}
PER = {'val': 120, 'test': 200}
RANDOM = {'val': 500, 'test': 1500}  # 아무렇게나 뽑은 사진. 드문 태그의 오탐을 본다


def main():
    rng, names, todo, out = random.Random(20261230), {}, [], {}
    with open(root / 'oi/classes.csv', encoding='utf8') as f:
        for mid, name in csv.reader(f): names[mid] = name
    for split in PER:
        with open(root / f'oi/{split}-img.csv', encoding='utf8') as f:
            ok = {r['ImageID'] for r in csv.DictReader(f) if '/by/2.0' in r['License'] and r['Rotation'] in ('0.0', '')}
        truth = collections.defaultdict(dict)
        with open(root / f'oi/{split}.csv', encoding='utf8') as f:
            for r in csv.DictReader(f):
                if r['ImageID'] in ok: truth[r['ImageID']][names.get(r['LabelName'], '')] = float(r['Confidence']) > .5
        ids, chosen = sorted(truth), {}
        for tag, (pos, neg) in LABELS.items():
            p = [i for i in ids if any(truth[i].get(n) is True for n in pos)]
            n = [i for i in ids if any(truth[i].get(n) is False for n in neg) and not any(truth[i].get(n) is True for n in pos)]
            for i in rng.sample(p, min(PER[split], len(p))): chosen.setdefault(i, {})[tag] = 1
            for i in rng.sample(n, min(PER[split], len(n))): chosen.setdefault(i, {})[tag] = 0
        background = set(rng.sample(ids, RANDOM[split]))
        for i in background: chosen.setdefault(i, {})
        for i, tags in chosen.items():
            out[i] = {'split': split, 'tags': tags, 'random': i in background, 'labels': sorted(n for n, v in truth[i].items() if v)}
            todo.append((split, i))
    (root / 'images').mkdir(exist_ok=True)

    def get(job):
        split, i = job
        path = root / f'images/{i}.jpg'
        if path.exists(): return True
        try:
            raw = urllib.request.urlopen(f'https://open-images-dataset.s3.amazonaws.com/{dict(val="validation").get(split, split)}/{i}.jpg', timeout=30).read()
            im = Image.open(io.BytesIO(raw)); im.draft('RGB', (512, 512)); im = im.convert('RGB'); im.thumbnail((512, 512)); im.save(path, quality=90)
            return True
        except Exception:
            return False
    with cf.ThreadPoolExecutor(32) as pool: got = list(pool.map(get, todo))
    for (_, i), ok in zip(todo, got):
        if not ok: del out[i]
    (root / 'eval.json').write_text(json.dumps(out), encoding='utf8')
    print('사진', len(todo), '받음', sum(got))


main()
