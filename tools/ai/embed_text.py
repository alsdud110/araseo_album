"""태그 문구를 벡터로 바꾼다. 텍스트 모델은 앱에 넣지 않는다.
사용법: python embed_text.py <작업 폴더> <text_model.onnx> <출력.npz>"""
import json, sys
from pathlib import Path
import numpy as np, onnxruntime as ort
from tokenizers import Tokenizer

root, model, out = Path(sys.argv[1]), sys.argv[2], sys.argv[3]
spec = json.loads((Path(__file__).parent / 'prompts.json').read_text(encoding='utf8'))
tok = Tokenizer.from_file(str(root / 'model/tokenizer.json')); tok.enable_padding(length=64, pad_id=0, pad_token='<pad>'); tok.enable_truncation(64)
ort.disable_telemetry_events()  # 1.32 공식 빌드에는 사용 지표 전송이 들어 있다. 1.28.0을 쓴다
o = ort.SessionOptions(); o.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_BASIC; o.intra_op_num_threads = 6
s = ort.InferenceSession(model, o, providers=['CPUExecutionProvider'])
res = {}
for tag, t in spec['tags'].items():
    prompts = t['prompts']
    texts = [f.format(p).lower() for p in prompts for f in spec['templates']]
    v = s.run(['pooler_output'], {'input_ids': np.array([tok.encode(t).ids for t in texts], np.int64)})[0].astype(np.float32)
    v /= np.linalg.norm(v, axis=1, keepdims=True)
    res[tag] = v.reshape(len(prompts), len(spec['templates']), -1)
np.savez(out, **res); print({k: v.shape for k, v in res.items()})
