# 이미지 모델 도구

앱에 들어가는 두 파일을 만들고 확인한다. 저장소 루트에서 실행한다. Python 3.12, `pip install -r tools/ai/requirements.txt`.

| 파일 | 하는 일 |
|---|---|
| `make_model.py` | 이미지 인코더를 받아 int8로 줄이고 SHA-256을 확인해 `android/app/src/main/assets/`에 넣는다. **앱을 빌드하기 전에 한 번 필요하다** |
| `prompts.json` | 태그 이름과 영어 설명문. 태그를 더하거나 바꾸는 곳 |
| `thresholds.json` | 태그마다 정한 기준 점수. `null`이면 모델이 붙이지 않는다 |
| `embed_text.py`, `build_tags.py` | 설명문을 벡터로 바꿔 `assets/tags.json`을 만든다 |
| `fetch_eval.py`, `embed_images.py` | 평가용 사진을 받고 벡터로 바꾼다 |
| `contact_sheet.py` | val 사진을 점수 구간별로 늘어놓은 그림. 기준 점수를 고를 때 본다 |
| `final_check.py`, `unseen_check.py` | test 사진으로 확인하는 그림과 재현율 |
| `judgements.json` | 2026-12-30 판정 기록 |
| `evaluate.py` | Open Images 정답만으로 잰 점수. 참고용 |

태그나 기준을 바꾸면 `prompts.json`의 `version`을 올린다. 사진을 다시 열지 않고 태그만 다시 붙인다.
모델을 바꾸면 `EmbedStage.version`과 `android/app/build.gradle.kts`의 SHA-256도 바꾼다.

## 평가용 자료

Open Images V7의 val·test. 주석은 CC BY 4.0(Google), 사진은 CC BY 2.0으로 표시된 것만 골랐다. 사진과 주석은 저장소와 앱에 넣지 않는다.
작업 폴더의 `oi/`에 아래 파일을 그 이름으로 둔다. 주소 앞부분은 `https://storage.googleapis.com/openimages/`.

| 이름 | 주소 |
|---|---|
| `val.csv`, `test.csv` | `v7/oidv7-val-annotations-human-imagelabels.csv`, `v7/oidv7-test-annotations-human-imagelabels.csv` |
| `classes.csv` | `v7/oidv7-class-descriptions.csv` |
| `val-img.csv`, `test-img.csv` | `2018_04/validation/validation-images-with-rotation.csv`, `2018_04/test/test-images-with-rotation.csv` |

`onnxruntime`은 1.28.0을 쓴다. 더 새로운 판은 사용 정보를 보낼 수 있다(D-037).
