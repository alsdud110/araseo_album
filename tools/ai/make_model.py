"""앱에 넣을 이미지 인코더를 만든다. 사용법(저장소 루트에서): python tools/ai/make_model.py

1. SigLIP 2 B/32-256 이미지 인코더(fp32 ONNX)를 정해 둔 판에서 받는다. 원본 가중치: google/siglip2-base-patch32-256, Apache-2.0
2. int8로 줄인다.
3. 결과가 기록한 값과 같을 때만 android/app/src/main/assets/image_encoder.onnx에 넣는다.

공개된 vision_model_int8.onnx는 원본과 코사인이 평균 0.73이라 쓰지 않는다. fc2 층의 입력에 아주 큰 값이 섞여 있어
활성값을 한 배율로 줄이면 나머지 값이 뭉개진다. 그래서 fc2는 가중치만 8비트로 줄이고, 나머지는 빠른 동적 int8로 줄인다."""
import hashlib, shutil, sys, urllib.request
from pathlib import Path
import onnx
from onnxruntime.quantization import QuantType, quantize_dynamic
from onnxruntime.quantization.matmul_nbits_quantizer import MatMulNBitsQuantizer

URL = 'https://huggingface.co/onnx-community/siglip2-base-patch32-256-ONNX/resolve/7efccb86b5b6601bfe9e14326e1c11b40b68d44c/onnx/vision_model.onnx'
SOURCE = '0ddb7507cfcb54c2cd503029949add9dc6586de67164bb69c2c09588cdcc9719'
RESULT = 'aa7bee105213cead1867ee4341ba89925541b72c9271cca3d49fcfd65e01ff75'
OUT, WORK = Path('android/app/src/main/assets/image_encoder.onnx'), Path('build/ai')


def sha(p):
    with open(p, 'rb') as f: return hashlib.file_digest(f, 'sha256').hexdigest()


def quantize(src, mid, out):
    mm = [n.name for n in onnx.load(src).graph.node if n.op_type == 'MatMul']; fc2 = [n for n in mm if '/fc2/' in n]
    assert len(fc2) == 13, fc2
    q = MatMulNBitsQuantizer(str(src), bits=8, block_size=128, is_symmetric=True, accuracy_level=4, nodes_to_exclude=[n for n in mm if n not in fc2])
    q.process(); onnx.save(q.model.model, mid); del q
    quantize_dynamic(mid, out, op_types_to_quantize=['MatMul'], per_channel=True, weight_type=QuantType.QInt8, extra_options={'MatMulConstBOnly': True})
    ops = [n.op_type for n in onnx.load(out).graph.node]
    assert (ops.count('MatMulNBits'), ops.count('MatMulInteger')) == (13, 64), '층이 뜻대로 나뉘지 않았다'


if OUT.exists() and sha(OUT) == RESULT: sys.exit('이미 있습니다')
WORK.mkdir(parents=True, exist_ok=True); src, mid, new = WORK / 'vision_fp32.onnx', WORK / 'mid.onnx', WORK / 'int8.onnx'
if not src.exists() or sha(src) != SOURCE: urllib.request.urlretrieve(URL, src)
if sha(src) != SOURCE: sys.exit('받은 모델이 기록과 다릅니다')
quantize(src, mid, new); mid.unlink()
if sha(new) != RESULT: sys.exit(f'결과가 기록과 다릅니다: {sha(new)}. requirements.txt의 버전을 확인하세요')
OUT.parent.mkdir(parents=True, exist_ok=True); shutil.move(new, OUT); print('저장했습니다', OUT, OUT.stat().st_size)
