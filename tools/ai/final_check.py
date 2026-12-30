"""정해 둔 임계값으로 test 사진에 태그를 붙이고, 태그마다 50장씩 무작위로 뽑아 판정용 그림을 만든다. 재현율은 Open Images의 '맞음' 정답으로 잰다.
사용법: python final_check.py <작업 폴더> <assets/tags.json> <test.npz> <출력 폴더>   앱과 같은 int8 벡터와 규칙(unless)으로 계산한다."""
import base64, json, random, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

root, out = Path(sys.argv[1]), Path(sys.argv[4]); truth = json.loads((root / 'eval.json').read_text(encoding='utf8'))
tags = json.loads(Path(sys.argv[2]).read_text(encoding='utf8'))['tags']; z = np.load(sys.argv[3]); ids = [str(i) for i in z['ids']]
q = np.round(z['v'] / np.abs(z['v']).max(1, keepdims=True) * 127); q /= np.linalg.norm(q, axis=1, keepdims=True)
hit = {t['key']: q @ (np.frombuffer(base64.b64decode(t['vector']), np.int8) * t['scale']) >= (t['threshold'] if t['threshold'] is not None else 9) for t in tags}
for t in tags:
    for u in t.get('unless', []): hit[t['key']] = hit[t['key']] & ~hit[u]
rand = np.array([truth[i]['random'] for i in ids]); C, R, W = 10, 5, 112
for a in range(0, len(tags), 2):
    sheet = Image.new('RGB', (C * W, 2 * (R * W + 16)), 'white'); d = ImageDraw.Draw(sheet)
    for b, t in enumerate(tags[a:a + 2]):
        k, y0 = t['key'], b * (R * W + 16); h = np.flatnonzero(hit[k]); pick = random.Random(k + 'final').sample(list(h), min(C * R, len(h))); d.text((4, y0 + 2), f'{k} {len(pick)}/{len(h)}', fill='red')
        for n, i in enumerate(pick):
            im = Image.open(root / f'images/{ids[i]}.jpg'); im.thumbnail((W - 3, W - 3)); sheet.paste(im, (n % C * W, y0 + 16 + n // C * W))
        pos = np.array([truth[i]['tags'].get(k) == 1 for i in ids])
        print(f"{k:11} 붙은 사진 {len(h):5}  재현 {hit[k][pos].mean():.2f} ({pos.sum()})  무작위 사진 중 {hit[k][rand].mean() * 100:.1f}%")
    sheet.save(out / f'final_{a // 2}.jpg', quality=88)
any_ = np.any([v for v in hit.values()], 0); print(f'무작위 사진 중 태그가 하나도 없는 비율 {1 - any_[rand].mean():.2f}, 사진당 평균 태그 {np.sum([v[rand] for v in hit.values()], 0).mean():.2f}')
