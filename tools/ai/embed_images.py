"""평가 사진의 벡터를 만든다. 사용법: python embed_images.py <작업 폴더> <모델.onnx> <출력.npz> [스레드 수] [val|test]"""
import json, sys, time
from pathlib import Path
import numpy as np, onnxruntime as ort
from PIL import Image

root, model, out = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
ort.disable_telemetry_events()  # 1.32 공식 빌드에는 사용 지표 전송이 들어 있다. 1.28.0을 쓴다
o = ort.SessionOptions(); o.intra_op_num_threads = int(sys.argv[4]) if len(sys.argv) > 4 else 6
s = ort.InferenceSession(model, o, providers=['CPUExecutionProvider'])
split = sys.argv[5] if len(sys.argv) > 5 else ''
ids = sorted(k for k, v in json.loads((root / 'eval.json').read_text(encoding='utf8')).items() if not split or v['split'] == split); kind = s.get_inputs()[0]
print([(i.name, i.type, i.shape) for i in s.get_inputs()], [(x.name, x.shape) for x in s.get_outputs()])


def pixels(i):
    im = Image.open(root / f'images/{i}.jpg').convert('RGB').resize((256, 256), Image.BILINEAR)
    return (np.asarray(im, np.float32) / 127.5 - 1).transpose(2, 0, 1)


vec, spent = [], 0.
for a in range(0, len(ids), 16):
    x = np.stack([pixels(i) for i in ids[a:a + 16]])
    if 'float16' in kind.type: x = x.astype(np.float16)
    t = time.perf_counter(); y = s.run(['pooler_output'], {kind.name: x})[0].astype(np.float32); spent += time.perf_counter() - t
    vec.append(y / np.linalg.norm(y, axis=1, keepdims=True))
np.savez(out, ids=np.array(ids), v=np.concatenate(vec))
print(len(ids), f'PC 추론 {spent / len(ids) * 1000:.1f} ms/장')
