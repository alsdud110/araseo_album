"""눈으로 판정할 사진 모음을 만든다. 태그를 점수 구간으로 나눠 한 줄에 같은 구간의 사진을 무작위로 놓는다. 왼쪽 숫자가 구간의 시작 점수다.
사용법: python contact_sheet.py <작업 폴더> <text.npz> <사진.npz> <출력 폴더> [태그...]"""
import json, random, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

root, out = Path(sys.argv[1]), Path(sys.argv[4]); text, z = np.load(sys.argv[2]), np.load(sys.argv[3])
unit = lambda x: x / np.linalg.norm(x, axis=-1, keepdims=True); keys = list(text.files)
T = unit(np.stack([unit(text[k].reshape(-1, text[k].shape[-1])).mean(0) for k in keys])); S = unit(z['v']) @ (T - T.mean(0)).T
STEP, ROWS, COLS, SIDE = .01, 10, 12, 112
for tag in sys.argv[5:] or keys:
    s, rng = S[:, keys.index(tag)], random.Random(tag); top = np.floor(np.sort(s)[-6] / STEP) * STEP
    sheet = Image.new('RGB', (40 + COLS * SIDE, ROWS * SIDE), 'white'); draw = ImageDraw.Draw(sheet)
    for y in range(ROWS):
        lo = top - y * STEP; hit = [i for i in range(len(s)) if s[i] >= lo and (y == 0 or s[i] < lo + STEP)]
        draw.text((2, y * SIDE + 40), f'{lo:.2f}\n{len(hit)}', fill='black')
        for x, i in enumerate(rng.sample(hit, min(COLS, len(hit)))):
            im = Image.open(root / f"images/{z['ids'][i]}.jpg"); im.thumbnail((SIDE - 3, SIDE - 3)); sheet.paste(im, (40 + x * SIDE, y * SIDE))
    sheet.save(out / f'{tag}.jpg', quality=88)
