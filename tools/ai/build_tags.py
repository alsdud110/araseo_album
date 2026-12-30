"""앱이 읽는 assets/tags.json을 만든다. 사용법: python build_tags.py <text.npz> <thresholds.json> <출력>
임계값이 없는 태그는 threshold를 null로 둔다. 앱은 그 태그를 스스로 붙이지 않고 사용자가 붙일 수만 있게 한다."""
import base64, json, sys
from pathlib import Path
import numpy as np

spec = json.loads((Path(__file__).parent / 'prompts.json').read_text(encoding='utf8')); text = np.load(sys.argv[1]); res = json.loads(Path(sys.argv[2]).read_text(encoding='utf8'))
unit = lambda x: x / np.linalg.norm(x, axis=-1, keepdims=True); keys = list(spec['tags'])
T = unit(np.stack([unit(text[k].reshape(-1, text[k].shape[-1])).mean(0) for k in keys])); D = T - T.mean(0)
out = []
for k, d in zip(keys, D):
    t, scale = spec['tags'][k], float(np.abs(d).max() / 127); r = res.get(k)
    out.append({'key': k, 'label': t['label'], 'threshold': r, **({'unless': t['unless']} if 'unless' in t else {}), 'scale': scale, 'vector': base64.b64encode(np.round(d / scale).astype(np.int8).tobytes()).decode()})
Path(sys.argv[3]).write_text(json.dumps({'version': spec['version'], 'model': 'siglip2-base-patch32-256', 'tags': out}, ensure_ascii=False, indent=1), encoding='utf8')
print([(t['key'], t['threshold']) for t in out])
