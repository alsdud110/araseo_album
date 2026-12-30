# 온디바이스 이미지 분류·임베딩 모델과 런타임

조사일 2026-12-30. **[검증]** 출처를 직접 열어 확인 / **[추정]** 근거에서 끌어낸 판단 / **[미확인]** 확인 못 함.
"자체 측정"은 공식 배포 파일을 내려받아 크기와 ELF 정렬만 잰 것이다. **우리 앱의 추론 속도와 정확도는 측정하지 않았다.** 법률 자문이 아니며, 변호사 확인이 필요한 항목은 ⚖로 표시했다. 파일 크기의 MB는 2^20바이트 기준이다.

## 결론 요약

### Takeaway
1. **1순위 PoC: SigLIP 2 B/32-256 이미지 인코더(int8 약 92MB) + 미리 계산한 텍스트 벡터.** 가중치가 Apache-2.0이고 작은 모델 중 zero-shot 정확도가 높다. 경량 대안은 **OpenVision-S/16**(22M 파라미터, Apache-2.0)이다. [추정]
2. **MobileCLIP / MobileCLIP2는 NO-GO.** 코드는 MIT지만 가중치는 연구 전용이며 상업 제품 사용을 명시적으로 배제한다. [검증]
3. **런타임 1순위는 `flutter_litert`**(google.dev 게시), 대체는 `flutter_onnxruntime`. `tflite_flutter`는 중단됐다. [검증: 상태 / 추정: 순위]
4. **스크린샷과 셀카는 메타데이터를 먼저 쓴다.** iOS는 공식 API가 있고, Android는 경로·EXIF 휴리스틱이다.
5. **양 플랫폼 단일 모델을 권한다.** Apple Vision은 iOS 비교 기준선으로 PoC에 넣는다. [추정]

### Cited Findings
- 근거는 아래 각 절에 있다.

### Inferences
- 가장 큰 미지수는 (a) SigLIP 2의 LiteRT 변환 성공 여부, (b) 중저가 Android의 실제 속도와 발열, (c) 한국 사진(카페, 영수증, 한식)에서의 정확도다. 셋 다 PART 0.5에서 실측해야 한다. [추정]

### Gaps
- 실기기 측정값이 없어 이 문서만으로 모델을 확정할 수 없다.

## 모델 비교: 크기, 성능, 라이선스 3단 분리

### Takeaway
코드, 가중치, 학습 데이터의 조건이 서로 다르다. 가중치까지 상업 이용이 열린 CLIP 계열은 SigLIP/SigLIP 2, OpenVision, LAION/OpenCLIP, TinyCLIP이다. 학습 데이터는 거의 모두 웹 수집이라 권리 위험이 남는다.

### Cited Findings

**라이선스**

| 모델 | 코드 | 가중치 | 학습 데이터 | 판정 [추정] |
|---|---|---|---|---|
| MobileCLIP / 2 | MIT [검증](https://raw.githubusercontent.com/apple/ml-mobileclip/main/LICENSE) | **연구 전용**: "does not include any commercial exploitation, product development or use in any commercial product or service" [검증](https://raw.githubusercontent.com/apple/ml-mobileclip/main/LICENSE_MODELS). MobileCLIP2도 같은 문서 [검증](https://huggingface.co/apple/MobileCLIP2-S0/raw/main/LICENSE) | 공개 데이터 CC BY-NC-ND 4.0 [검증](https://raw.githubusercontent.com/apple/ml-mobileclip/main/LICENSE_DATA) | **NO-GO** |
| SigLIP 2 | Apache-2.0(big_vision 저장소) [검증](https://raw.githubusercontent.com/google-research/big_vision/main/LICENSE) | Apache-2.0 [검증](https://huggingface.co/google/siglip2-base-patch16-224/raw/main/README.md) | WebLI(이미지 100억, 109개 언어) [검증](https://arxiv.org/html/2502.14786). 공개 여부와 조건 [미확인] | **GO** ⚖ |
| SigLIP v1 | 위와 같음 | Apache-2.0 [검증](https://huggingface.co/google/siglip-base-patch16-224) | WebLI ([OpenCLIP 표기](https://raw.githubusercontent.com/mlfoundations/open_clip/main/docs/openclip_results.csv)) [검증] | GO, 단 v2가 우위 |
| OpenVision | Apache-2.0 [검증](https://raw.githubusercontent.com/UCSC-VLAA/OpenVision/main/README.md) | Apache-2.0 [검증](https://huggingface.co/UCSC-VLAA/openvision-vit-small-patch16-224) | Recap-DataComp-1B: 데이터셋 CC BY 4.0 [검증](https://huggingface.co/datasets/UCSC-VLAA/Recap-DataComp-1B/raw/main/README.md). 캡션은 Llama-3 기반 LLaVA가 생성 [검증](https://arxiv.org/html/2505.04601) | **GO** ⚖ (Llama 조건의 전파 여부) |
| OpenAI CLIP | MIT [검증](https://raw.githubusercontent.com/openai/CLIP/main/LICENSE) | 가중치에 대한 별도 조항은 못 찾음 [미확인]. 모델 카드: "**Any** deployed use case … whether commercial or not — is currently out of scope" [검증](https://raw.githubusercontent.com/openai/CLIP/main/model-card.md) | 웹 크롤링 + YFCC100M 등. 상업·배포 모델의 기반으로 쓰이는 것을 의도하지 않는다고 명시 [검증](https://raw.githubusercontent.com/openai/CLIP/main/model-card.md) | 회피 ⚖ |
| LAION B/32 (OpenCLIP) | 허용적 라이선스 [검증](https://raw.githubusercontent.com/mlfoundations/open_clip/main/LICENSE) | MIT [검증](https://huggingface.co/laion/CLIP-ViT-B-32-laion2B-s34B-b79K) | LAION-2B 웹 수집. 이미지별 권리 [미확인] | 예비 ⚖ |
| TinyCLIP | MIT [검증](https://raw.githubusercontent.com/microsoft/Cream/main/LICENSE) | MIT [검증](https://huggingface.co/wkcn/TinyCLIP-ViT-40M-32-Text-19M-LAION400M) | YFCC-15M 또는 LAION-400M [검증](https://raw.githubusercontent.com/microsoft/Cream/main/TinyCLIP/README.md) | 예비 ⚖ |
| DINOv2 | Apache-2.0 [검증](https://raw.githubusercontent.com/facebookresearch/dinov2/main/LICENSE) | Apache-2.0 [검증](https://huggingface.co/facebook/dinov2-small) | LVD-142M [검증](https://raw.githubusercontent.com/facebookresearch/dinov2/main/MODEL_CARD.md) | 유사 사진용 후보. 텍스트 태깅 불가 |
| DINOv3 | 자체 DINOv3 License(코드·가중치 공통) [검증](https://raw.githubusercontent.com/facebookresearch/dinov3/main/LICENSE.md) | 사용·배포 허용, 비상업 제한 문구는 없음. 재배포 시 계약서 동봉, 군사 용도 등 제한, Meta에 대한 면책 의무, **Meta가 조건을 즉시 변경 가능**(5·8조) [검증, 위와 같은 문서] | [미확인] | 조건부 ⚖ |
| MobileNet V3 / EfficientNet-Lite0 (timm) | [미확인] | Apache-2.0 [검증](https://huggingface.co/timm/mobilenetv3_large_100.ra_in1k), [검증](https://huggingface.co/timm/efficientnet_lite0.ra_in1k) | ImageNet-1k [검증, 같은 카드]. 이용 약관은 접속 실패로 [미확인] | 조건부 ⚖ |
| Places365 CNN | MIT [검증](https://raw.githubusercontent.com/CSAILVision/places365/master/LICENSE) | CC BY(출처 표기) [검증](https://raw.githubusercontent.com/CSAILVision/places365/master/README.md) | "copyright of all the images belongs to the image owners" [검증, 같은 문서] | 조건부 ⚖ |
| ML Kit | Flutter 플러그인 MIT [검증](https://pub.dev/packages/google_mlkit_image_labeling) | SDK 약관. 역공학 금지 [검증](https://developers.google.com/ml-kit/terms) | 비공개 [미확인] | 조건부(아래) |
| Apple Vision | OS 내장 | Apple 개발자 계약 적용 [추정] | 비공개 [미확인] | iOS 전용 GO |

**크기와 정확도** (IN-1k = ImageNet zero-shot top-1. 지도학습 모델은 일반 top-1이라 직접 비교할 수 없다)

| 모델 | 임베딩 | 이미지 인코더 크기 | IN-1k | 출처 |
|---|---|---|---|---|
| SigLIP 2 B/32-256 | 768 [검증](https://raw.githubusercontent.com/mlfoundations/open_clip/main/src/open_clip/model_configs/ViT-B-32-SigLIP2-256.json) | fp16 180.6 / int8 91.5 / q4f16 55.3MB [검증](https://huggingface.co/onnx-community/siglip2-base-patch32-256-ONNX) | 74.0% | [검증](https://arxiv.org/html/2502.14786) |
| SigLIP 2 B/16-224 | 768 | fp16 177.4 / int8 90.2 / q4f16 52.1MB [검증](https://huggingface.co/onnx-community/siglip2-base-patch16-224-ONNX) | 78.2% | [검증](https://arxiv.org/html/2502.14786) |
| OpenVision-S/16-224 | 384 [검증](https://huggingface.co/UCSC-VLAA/openvision-vit-small-patch16-224/raw/main/open_clip_config.json) | 22M 파라미터 [검증]. int8 약 22MB [추정] | 65.9% | [검증](https://raw.githubusercontent.com/UCSC-VLAA/OpenVision/main/README.md) |
| OpenVision-Ti/16-224 | [미확인] | 5M 파라미터. int8 약 5MB [추정] | 49.6% | [검증, 위와 같음] |
| LAION B/32 | 512 | [미확인]. 같은 구조인 OpenAI B/32는 int8 84.5MB [검증](https://huggingface.co/Xenova/clip-vit-base-patch32) | 66.6% | [검증](https://raw.githubusercontent.com/mlfoundations/open_clip/main/docs/openclip_results.csv) |
| OpenAI B/32 | 512 | int8 84.5MB | 63.3% | [검증, 위와 같음] |
| TinyCLIP 40M/32 | [미확인] | 40M 파라미터. int8 약 40MB [추정] | 59.8% | [검증](https://raw.githubusercontent.com/microsoft/Cream/main/TinyCLIP/README.md) |
| MobileCLIP2-S0 (참고) | [미확인] | 11.4M 파라미터 | 71.5% | [검증](https://huggingface.co/apple/MobileCLIP2-S0/raw/main/README.md) |
| DINOv2-S/14 | 384 | 21M 파라미터 | 해당 없음 | [검증](https://raw.githubusercontent.com/facebookresearch/dinov2/main/MODEL_CARD.md) |
| MobileNetV3-L | 1280 [검증](https://huggingface.co/timm/mobilenetv3_large_100.ra_in1k/raw/main/config.json) | 5.4M 파라미터 | 75.2% float / 73.9% 8bit | [검증](https://raw.githubusercontent.com/tensorflow/models/master/research/slim/nets/mobilenet/README.md) |
| EfficientNet-Lite0 | 1280 [검증](https://huggingface.co/timm/efficientnet_lite0.ra_in1k/raw/main/config.json) | 4.7M 파라미터 | 75.1% / INT8 74.4% | [검증](https://raw.githubusercontent.com/tensorflow/tpu/master/models/official/efficientnet/lite/README.md) |

**공개 지연시간 (타사 측정, 우리 앱 수치가 아님)**
- [검증] MobileNet V3, Pixel 6 CPU/GPU: Small 3.94/7.83ms, Large 9.75/9.08ms — [MediaPipe](https://developers.google.com/edge/mediapipe/solutions/vision/image_embedder)
- [검증] EfficientNet-Lite0, Pixel 4: FP32 CPU 12ms, INT8 CPU 6.5ms — [TensorFlow TPU 저장소](https://raw.githubusercontent.com/tensorflow/tpu/master/models/official/efficientnet/lite/README.md)
- [검증] MobileCLIP-S0 이미지 인코더 1.5ms([모델 카드](https://huggingface.co/apple/MobileCLIP-S0/raw/main/README.md)). 논문의 iPhone 측정 기기는 iPhone 12 Pro Max이며 Core ML로 변환했다([논문](https://arxiv.org/html/2311.17049)).
- [검증] OpenAI CLIP **ViT-B/16** 이미지 인코더, NPU: Snapdragon 8 Elite 6.98ms, 8 Gen 1 17.0ms, 7 Gen 4(w8a16) 25.6ms. 같은 모델이 **CPU로 떨어지면 SA8650P에서 283.8ms**다 — [Qualcomm](https://huggingface.co/qualcomm/OpenAI-Clip)

**ML Kit Image Labeling**
- [검증] 라벨 400개 이상, API 23+. 앱 증가량은 번들 약 5.7MB, 비번들(Play 서비스) 약 200KB — [Android 가이드](https://developers.google.com/ml-kit/vision/image-labeling/android). 비번들은 완전 오프라인 요구와 맞지 않는다. [추정]
- [검증] 이미지와 결과는 전송하지 않지만 **성능·사용 지표를 Google로 보내며**, 사용자 고지 의무가 있다 — [약관](https://developers.google.com/ml-kit/terms)
- [검증] 수집 항목은 기기 정보, 설치 단위 식별자, 지연시간, 입출력 크기, 오류 코드 등이다. 끄는 방법은 문서에서 찾지 못했다 — [데이터 공개](https://developers.google.com/ml-kit/android-data-disclosure)
- [검증] 라벨맵에 Selfie, Food, Receipt, Screenshot, Car, Mountain, Beach, Sky, Building, Dog, Cat, Person, Sports, Menu가 있다 — [라벨맵](https://developers.google.com/ml-kit/vision/image-labeling/label-map). 카페, 바다(Sea), 쇼핑에 정확히 대응하는 라벨은 검색에서 나오지 않았다.

**Apple Vision**
- [검증] `VNClassifyImageRequest`는 iOS 13+ ([문서](https://developer.apple.com/documentation/vision/vnclassifyimagerequest)), Swift판 `ClassifyImageRequest`는 iOS 18+ ([문서](https://developer.apple.com/documentation/vision/classifyimagerequest))
- [검증] "1,000개가 넘는" 카테고리의 **다중 라벨** 네트워크이고, 클래스별 신뢰도는 독립적이라 서로 비교하면 안 된다. feature print는 이 네트워크의 상위 층에서 나온다 — [WWDC19 222](https://developer.apple.com/videos/play/wwdc2019/222/). 흔히 인용되는 "1,303개"는 [미확인]. 기기에서 `supportedIdentifiers`로 세면 된다.
- [검증] 정밀도·재현율 기준 필터(`hasMinimumRecall(_:forPrecision:)` 등)를 제공한다 — [샘플](https://developer.apple.com/documentation/vision/classifying-images-for-categorization-and-search)
- [검증] 분류와 feature print 모두 **iOS 17에서 Revision 2**가 추가됐다 — [분류](https://developer.apple.com/documentation/vision/vnclassifyimagerequestrevision2), [feature print](https://developer.apple.com/documentation/vision/vngenerateimagefeatureprintrequestrevision2)
- [검증: 검색 요약으로만 확인] revision이 다르면 거리 계산이 오류(Code 12)로 실패한다는 개발자 보고 — [포럼](https://developer.apple.com/forums/thread/732876). 벡터 길이(2048에서 768로 변경)는 [미확인].

### Inferences
- **ML Kit는 주 엔진으로 권하지 않는다.** 원칙 6(사진·얼굴 데이터 비전송)의 문구를 어기지는 않는다. 그러나 지표 전송 때문에 "외부 전송 없음"이라고 홍보하기 어렵고, 스토어 데이터 공개도 복잡해진다. [추정] ⚖
- B/32-256은 패치 토큰이 64개로 B/16-224의 196개보다 적다(토큰 수 [검증](https://arxiv.org/html/2502.14786)). 연산량이 약 1/3이므로 수만 장 처리에는 B/32가 유리할 것이다. [추정]
- DINOv2는 유사 사진 품질이 더 좋을 수 있지만 모델이 하나 더 필요하다. 먼저 태깅용 임베딩을 유사 사진에 재사용해 보고 부족할 때만 추가한다. [추정]
- MobileNet류는 ImageNet 1,000종 기준이라 20개 태그에 맞추려면 재학습과 라벨 데이터가 필요하다. 1인 개발에는 zero-shot이 더 싸다. [추정]

### Gaps
- LAION·YFCC 원본 약관, ImageNet 약관은 열지 못했다.
- MediaPipe 문서에는 모델 라이선스와 모델별 임베딩 차원이 없다.
- 후보 모델 간 동일 기기 비교 벤치마크를 찾지 못했다.

## Zero-shot 태깅의 실현 가능성과 한국어 검색

### Takeaway
가능하다. **이미지 인코더만 번들하고 태그 문구는 개발 PC에서 벡터로 만들어 JSON/바이너리로 넣는다.** 태그 추가가 재학습 없이 데이터 갱신으로 끝난다. 반면 자유 입력 한국어 검색은 텍스트 인코더 크기 때문에 v1 범위 밖이 맞다.

### Cited Findings
- [검증] SigLIP 2 텍스트 인코더는 **int8로도 270.3MB**, fp16은 538.7MB다 — [ONNX 파일 목록](https://huggingface.co/onnx-community/siglip2-base-patch32-256-ONNX). 어휘가 256,000개다 — [config](https://huggingface.co/google/siglip2-base-patch16-224/raw/main/config.json)
- [검증] SigLIP 2의 다국어 검색(Crossmodal-3600, 36개 언어 평균 텍스트→이미지 recall@1)은 B/32-256 38.3%, B/16-256 40.7%로 SigLIP v1 B/16-256의 22.5%보다 높다 — [논문](https://arxiv.org/html/2502.14786)
- [검증] **영어 중심 CLIP은 한국어가 사실상 동작하지 않는다.** 한국어 recall@1은 OpenAI B/32 0.08%, LAION-2B B/32 0.14%, SigLIP v1 B/16 0.11%. 다국어판 SigLIP-i18n B/16-256은 47.1%(영어 49.1%)다 — [OpenCLIP 다국어 결과](https://raw.githubusercontent.com/mlfoundations/open_clip/main/docs/openclip_multilingual_retrieval_results.csv)
- [검증] OpenAI 모델 카드도 영어 사용으로 제한할 것을 권하고, 고정 분류 체계로 도메인 시험을 거치지 않은 사용을 경고한다 — [모델 카드](https://raw.githubusercontent.com/openai/CLIP/main/model-card.md)

### Inferences
설계안 [추정]:
1. 태그마다 영어 문구 5~20개를 평균해 벡터를 만든다. 사용자 UI만 한국어로 표시한다.
2. 태그별 임계값을 검증셋에서 따로 정한다. 하나의 전역 임계값은 쓰지 않는다. 시그모이드 점수도 보정된 확률이 아니므로 "신뢰도 87%"처럼 보여주지 않는다.
3. "일상", "기타"는 시각 개념이 아니다. 모델로 분류하지 말고 **임계값을 넘은 태그가 없을 때의 상태**로 둔다. "쇼핑"도 정의가 모호해 상품, 매장, 쇼핑백 등으로 쪼개야 한다.
4. 영수증과 문서는 서로 헷갈리기 쉽다. OCR 글자 밀도를 보조 신호로 검토한다.
5. DB에 `model_id`, `model_version`, `prompt_set_version`을 저장한다. 문구만 바뀌면 저장된 임베딩으로 재계산하고, 모델이 바뀌면 사진 전체를 재분석해야 한다.
6. 한국어 검색의 1단계는 "한국어 단어 → 미리 계산한 벡터" 사전(예: 수천 단어)이다. 768차원 int8로 5,000단어면 약 3.8MB다. 자유 문장은 다운로드형 텍스트 인코더로 나중에 검토한다.

임베딩 저장량(계산값, 5만 장): 768차원 int8 38.4MB, fp16 76.8MB. 384차원 int8 19.2MB.

### Gaps
- SigLIP 2의 한국어 단독 수치는 논문 본문에서 확인하지 못했다(36개 언어 평균만 확인).
- 20개 태그에 대한 zero-shot 정밀도·재현율, int8 양자화에 따른 정확도 하락폭은 [미확인]. PoC 필수 항목이다.

## AI보다 메타데이터가 나은 카테고리

### Takeaway
스크린샷과 셀카는 iOS에서 OS가 이미 답을 갖고 있다. Android에는 같은 수준의 공식 플래그를 확인하지 못해 규칙과 AI를 함께 쓴다.

### Cited Findings
- [검증] iOS `PHAssetMediaSubtype.photoScreenshot`은 기기 스크린샷 기능으로 찍은 이미지다(iOS 9+) — [Apple](https://developer.apple.com/documentation/photos/phassetmediasubtype/photoscreenshot)
- [검증] iOS `smartAlbumSelfPortraits`는 **전면 카메라로 찍은** 모든 사진과 영상을 묶는다(iOS 9+) — [Apple](https://developer.apple.com/documentation/photos/phassetcollectionsubtype/smartalbumselfportraits)
- [검증] Android MediaStore에는 `BUCKET_DISPLAY_NAME`과 `RELATIVE_PATH`가 있다 — [Android](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)

### Inferences

| 태그 | 1차 근거 | 보조 [모두 추정] |
|---|---|---|
| 스크린샷 | iOS subtype / Android 경로에 "Screenshots" | 해상도=화면 크기, 카메라 EXIF 없음 |
| 셀카 | iOS 스마트 앨범 / Android EXIF 렌즈 정보(제조사별 편차) | 얼굴 수·면적. 거울 셀카는 놓친다 |
| 인물 | 얼굴 탐지 결과(별도 담당) | zero-shot "person" |
| 카페 | AI(실내+음료) | 장소명 추정은 하지 않는다 |
| 바다·산 | AI | GPS는 보조만 |
| 문서·영수증 | AI | OCR 글자 밀도, 스캔 앱 앨범명 |
| 메신저 저장 이미지 | 앨범명(KakaoTalk, Download) | 신규 태그로 추천 |

- 앨범명은 기기 언어와 제조사에 따라 다르므로 완전 일치가 아닌 사전 기반으로 처리한다. [추정]

### Gaps
- 삼성, 샤오미 등에서 전면 카메라 EXIF가 일관되게 남는지 [미확인]. 실기기 표본이 필요하다.

## 런타임 비교

### Takeaway
기본은 `flutter_litert`의 **CPU(XNNPACK) 경로**로 시작하고 GPU/NPU는 모델별 검증 후 켠다. 변환이 막히면 `flutter_onnxruntime`으로 바꾼다.

### Cited Findings

| 패키지 | 최신 / 게시일 | 게시자·라이선스 | 상태 |
|---|---|---|---|
| [flutter_litert](https://pub.dev/packages/flutter_litert) | 4.5.0 / 2026-12-16 | google.dev / Apache-2.0 | 활발. `tflite_flutter` 공식 후속 [검증](https://raw.githubusercontent.com/google-ai-edge/flutter_litert/main/README.md) |
| [tflite_flutter](https://pub.dev/packages/tflite_flutter) | 0.12.1 / 2025-10-28 | tensorflow.org / Apache-2.0 | **중단(discontinued)**, 대체는 flutter_litert |
| [flutter_onnxruntime](https://pub.dev/packages/flutter_onnxruntime) | 1.10.0 / 2026-11-29 | masic.ai / MIT | 활발. ORT 1.28.0 |
| [onnxruntime](https://pub.dev/packages/onnxruntime) | 1.4.1 / 2024-03-27 | 미인증 / MIT | 2년 넘게 정체 |
| [onnxruntime_v2](https://pub.dev/packages/onnxruntime_v2) | 1.23.2+2 / 2026-01-21 | 미인증 / MIT | 사용량 적음 |
| [executorch_flutter](https://pub.dev/packages/executorch_flutter) | 0.9.1 / 2026-11-15 | zcreations.info / MIT | 1.0 이전, 커뮤니티 |
| [google_mlkit_image_labeling](https://pub.dev/packages/google_mlkit_image_labeling) | 1.0.3 / 2026-11-13 | flutter-ml.dev / MIT | 활발 |

위 표의 버전, 날짜, 게시자는 모두 pub.dev API(`https://pub.dev/api/packages/NAME`)로 확인했다. [검증]

**Android arm64 네이티브 크기와 16KB 정렬 (자체 측정: 공식 AAR 다운로드 후 ELF LOAD·RELRO 검사)**

| 라이브러리 | 원본 / 압축 | LOAD 정렬 | 출처 |
|---|---|---|---|
| LiteRT 2.4.1 (flutter_litert가 사용) | 5.7 / 2.4MB | 16384 통과 | [Google Maven](https://dl.google.com/android/maven2/com/google/ai/edge/litert/litert/2.4.1/litert-2.4.1.aar) |
| LiteRT GPU 가속기 2.4.1 | 3.3 / 1.5MB | 통과 | [Google Maven](https://dl.google.com/android/maven2/com/google/ai/edge/litert/litert-gpu/2.4.1/litert-gpu-2.4.1.aar) |
| ONNX Runtime 1.28.0 | 27.3 / 10.1MB | 통과 | [Maven Central](https://repo1.maven.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.28.0/) |
| ExecuTorch 1.7.0 | 9.3 / 3.4MB | 통과 | [Maven Central](https://repo1.maven.org/maven2/org/pytorch/executorch-android/) |
| ML Kit vision-internal-vkp 18.2.3 | 10.5 / 4.2MB | 통과 | [Google Maven](https://dl.google.com/android/maven2/com/google/mlkit/vision-internal-vkp/18.2.3/vision-internal-vkp-18.2.3.aar) |

- [검증] Android 15 이상을 타깃하는 앱은 16KB를 지원해야 하며, **2027-02-01부터 미지원 업데이트는 출시할 수 없다** — [Android](https://developer.android.com/guide/practices/page-sizes)
- [검증] NNAPI는 Android 15에서 deprecated. Google은 Play 서비스의 TFLite와 GPU delegate로 이전을 안내한다 — [Android](https://developer.android.com/ndk/guides/neuralnetworks/migration-guide)
- [검증] LiteRT NPU는 API 31+, arm64 전용이다. Qualcomm과 MediaTek은 AOT·온디바이스 컴파일, Google Tensor는 AOT만(베타) 지원한다 — [LiteRT NPU](https://developers.google.com/edge/litert/next/npu)
- [검증] `flutter_litert`의 제약 — [README](https://raw.githubusercontent.com/google-ai-edge/flutter_litert/main/README.md)
  - 최소 사양 iOS 15, Android minSdk 24
  - `CompiledModel`이 "currently miscomputes some models"라고 스스로 밝힌다
  - Android NPU는 Qualcomm만 연결됐고, 런타임이 SoC 세대당 약 117MB라 번들하지 않는다
  - iPhone 15 Pro에서 `{npu, cpu}`는 공개 모델 29개 중 24개가 실행되고 12개만 CPU 결과와 일치했다
- [검증] `flutter_onnxruntime`은 iOS 16+가 필요하고 16KB는 1.5.1부터 지원한다 — [README](https://raw.githubusercontent.com/masicai/flutter_onnxruntime/main/README.md). 2026년 11월 Microsoft 다운로드 중단으로 CocoaPods 새 빌드가 실패하며 SPM은 1.9.1에서 고쳤다고 한다(플러그인 측 설명) — [문제 해결](https://raw.githubusercontent.com/masicai/flutter_onnxruntime/main/doc/troubleshooting.md)
- [검증] 본체 라이선스: LiteRT [Apache-2.0](https://raw.githubusercontent.com/google-ai-edge/LiteRT/main/LICENSE), ONNX Runtime [MIT](https://raw.githubusercontent.com/microsoft/onnxruntime/main/LICENSE), ExecuTorch [BSD](https://raw.githubusercontent.com/pytorch/executorch/main/LICENSE), coremltools [BSD 형식](https://raw.githubusercontent.com/apple/coremltools/main/LICENSE.txt)

### Inferences
- **LiteRT**: Google이 직접 관리하고 가장 작다. 약점은 SigLIP 2의 `.tflite` 변환을 우리가 해야 한다는 점이다. [추정]
- **ONNX Runtime**: 변환된 SigLIP 2 파일이 이미 있어 PoC가 가장 빠르다. 약점은 용량, iOS 16 요구, 개인 관리 플러그인이다. PoC는 ONNX로 정확도를 먼저 보고 LiteRT로 옮기는 순서를 권한다. [추정]
- **Core ML 직접 사용**: OS 내장이라 런타임 용량이 들지 않고(모델 용량은 듦) ANE를 쓸 수 있지만 플랫폼 채널과 모델 이중 관리가 필요하다. iOS 속도가 부족할 때만 쓴다. [추정]
- **ExecuTorch**: 본체는 활발하지만 Flutter 바인딩이 1.0 이전이라 보류한다. [추정]
- NPU를 전제로 처리 시간을 약속하면 안 된다. 기준은 중저가 기기의 CPU다. [추정]

### Gaps
- 각 런타임의 iOS 바이너리 증가량 [미확인]. 빌드 후 App Thinning 보고서로 재야 한다.
- 전체 플러그인 조합의 16KB 적합성은 최종 AAB에서 다시 검사해야 한다.

## 앱 용량 한도와 예산

### Takeaway
스토어 한도는 문제가 아니다. 실질 기준은 **셀룰러 확인창이 뜨는 200MB**이며, 권장안은 이 안에 들어온다.

### Cited Findings
- [검증] iOS 앱 최대 비압축 크기 4GB — [Apple](https://developer.apple.com/help/app-store-connect/reference/app-uploads/maximum-build-file-sizes)
- [검증, 2019년 2차 자료] iOS 13부터 셀룰러 200MB는 차단이 아니라 기본 설정에서의 확인창이다 — [9to5Mac](https://9to5mac.com/2019/06/03/ios-13-removes-200-mb-file-size-limit-for-app-downloads-over-cellular/). Apple 공식 문서로는 [미확인]
- [검증] Google Play(압축 기준): 기본 모듈 500MB, 개별 asset pack 1.5GB, 설치 시점 합계 4GB — [Play](https://support.google.com/googleplay/android-developer/answer/9859372?hl=en)
- [검증] Play for On-device AI: AI pack당 1.5GB, install-time / fast-follow / on-demand, 기기별 모델 선택 가능. 뒤의 두 방식은 200MB 초과 시 Wi-Fi가 아니면 동의가 필요하고, 문서의 라이브러리는 `0.1.1-alpha01`이다 — [Android](https://developer.android.com/google/play/on-device-ai)
- [검증] install-time pack은 설치 시 pack 크기의 최소 2배 여유 공간이 필요하다 — [PAD](https://developer.android.com/guide/playcore/asset-delivery)
- [검증] Apple 호스팅 Background Assets: 합계 200GB, ML 모델 배포 가능, 앱 빌드와 별개로 갱신 — [Apple](https://developer.apple.com/documentation/backgroundassets/downloading-apple-hosted-asset-packs)

### Inferences

용량 예산(계획치, 다운로드 기준) [추정]:

| 항목 | A: SigLIP 2 B/32 int8 | B: OpenVision-S int8 |
|---|---|---|
| 이미지 모델 | 약 92MB | 약 22MB |
| LiteRT(Android arm64, GPU 포함) | 약 4MB | 약 4MB |
| 태그 벡터 | 1MB 미만 | 1MB 미만 |
| 소계 | **약 97MB** | **약 27MB** |

- 여기에 Flutter 본체, 얼굴 모델, 오프라인 지명 DB가 더해진다. **전체 목표 150MB 이하, 상한 200MB**를 제안한다.
- 원칙 7(번들)과 8(오프라인)을 지키려면 iOS는 앱 번들, Android는 기본 모듈 또는 install-time pack이 맞다. on-demand는 나중의 한국어 텍스트 인코더용으로 남긴다.
- 양자화 가중치는 압축이 거의 되지 않는다고 보고 원본 크기로 계산했다.

### Gaps
- Flutter 빈 앱의 실제 다운로드 크기는 측정하지 않았다.
- Apple 호스팅 에셋의 최소 iOS 버전은 확인한 문서에 없었다.

## 단일 모델 대 플랫폼별 모델

### Takeaway
단일 모델을 권한다. 1인 개발에서 품질 기준, 임계값, DB 스키마를 두 벌로 유지하는 비용이 iOS 용량 절감보다 크다. [추정]

### Cited Findings
- [검증] Apple 라벨은 1,000개 이상, ML Kit는 400개 이상으로 분류 체계가 다르다 — [WWDC19](https://developer.apple.com/videos/play/wwdc2019/222/), [ML Kit](https://developers.google.com/ml-kit/vision/image-labeling/android)
- [검증] Apple 분류기와 feature print는 OS에 따라 revision이 달라진다 — [Apple](https://developer.apple.com/documentation/vision/vnclassifyimagerequestrevision2)

### Inferences

| 기준 [추정] | 단일 모델 | iOS Vision + Android 별도 |
|---|---|---|
| iOS 용량 | 약 92MB 추가 | 0MB |
| 태그 일관성 | 양쪽 동일 | 라벨 매핑표 2벌 |
| 태그 확장 | 벡터만 추가 | 제공 라벨 안에서만 |
| 재분석 시점 | 우리가 결정 | OS 업데이트가 영향 |
| 유사 사진 임계값 | 하나 | 둘 |
| 텍스트 검색 확장 | 가능 | feature print로는 불가 |
| 라이선스 위험 | 웹 학습 데이터 ⚖ | iOS 쪽은 낮음 |
| iOS 속도·발열 | 직접 최적화 | Apple이 최적화 |

- **전환 조건**: iOS PoC에서 Vision이 정확도와 속도 모두 뚜렷이 앞서면 iOS만 Vision으로 바꾼다. 이를 위해 `ImageTagger` 인터페이스와 `model_id` 저장을 처음부터 둔다.

### Gaps
- 두 방식을 같은 사진으로 비교한 공개 자료를 찾지 못했다.

## 상업적으로 쓸 수 있는 평가 데이터셋

### Takeaway
**Open Images V7의 CC BY 이미지 + 직접 촬영·동의받은 한국 사진**을 기본으로 한다. 평가용이라도 이미지별 권리 확인은 남는다.

### Cited Findings
- [검증] Open Images: 주석은 Google의 CC BY 4.0, 이미지는 CC BY 2.0으로 **표시된** 것이다. Google은 이를 보증하지 않으며 이미지별로 직접 확인하라고 한다 — [Open Images V7](https://storage.googleapis.com/openimages/web/factsfigures_v7.html)
- [검증] COCO: 주석은 CC BY 4.0. 이미지 저작권은 컨소시엄이 갖지 않으며 Flickr 약관을 따라야 한다 — [COCO 약관](https://cocodataset.org/dataset/termsofuse.htm)
- [검증] DataComp-1B: 색인은 CC BY 4.0, 개별 이미지는 각자의 저작권 — [데이터 카드](https://huggingface.co/datasets/mlfoundations/datacomp_1b/raw/main/README.md)

### Inferences
- COCO는 이미지별 라이선스 필드로 걸러 허용적인 것만 쓴다. ImageNet과 Places365 이미지는 평가에서도 뺀다. [추정] ⚖
- 권장 구성: 태그당 100장 이상, 총 2,000장 이상. 그중 최소 500장은 한국 환경(한식, 카페, 한글 영수증, 카카오톡 캡처)으로 직접 확보한다. 인물이 나오면 서면 동의를 받는다. [추정]
- 임계값 조정용과 최종 평가용을 나눈다. 태그별 정밀도·재현율과 "미분류" 비율을 보고한다. [추정]
- 데이터셋 이미지는 앱이나 공개 저장소에 넣지 않는다. [추정]

### Gaps
- 상업 이용이 명확한 한국어 영수증·문서 공개 데이터셋은 조사하지 못했다.

## PART 0.5 PoC 제안과 법률 확인 항목

### Takeaway
정확도, 변환, 속도 순으로 검증하고 단계마다 탈락 기준을 둔다.

### Cited Findings
- 새로운 사실 없음. 위 절의 결과를 바탕으로 한 제안이다.

### Inferences
모두 [추정], 합격선은 제안값:
1. **정확도(PC)**: SigLIP 2 B/32-256, B/16-224, OpenVision-S/16을 fp32와 int8로 비교. 핵심 태그 정밀도 90% 이상을 만족하는 임계값에서 재현율을 본다. int8 하락이 2%p를 넘으면 fp16이나 다른 양자화를 시험한다.
2. **기준선**: 같은 사진으로 iOS Vision과 비교. ML Kit는 비교용으로만 쓰고 출시 빌드에는 넣지 않는다.
3. **변환**: LiteRT 변환 후 출력 코사인 유사도 0.99 이상. 실패하면 ONNX Runtime.
4. **속도·발열**: 저가 Android, 중가 Android, 구형 iPhone에서 1만 장 연속 처리. 디코딩 시간을 추론과 나눠 잰다. 장당 시간, 최대 메모리, 배터리, 스로틀링을 기록한다.
5. **유사 사진 재사용**: 태깅 임베딩으로 유사 사진 정확도를 재고 부족할 때만 DINOv2-S를 추가한다.
6. **메타데이터**: 제조사별 스크린샷 경로와 전면 카메라 EXIF 표본 수집.

**변호사 확인 항목** ⚖
- 웹 수집 데이터로 학습한 공개 가중치(SigLIP 2, OpenVision, LAION)를 유료 앱에 번들할 때의 책임
- Llama-3 기반 캡션으로 학습한 OpenVision에 Llama 라이선스 의무가 전파되는지
- 앱 내 오픈소스 고지 문구(Apache-2.0, MIT, BSD)와 양자화 등 변경 사실 표시
- 평가용 CC BY 이미지의 내부 사용 범위와 초상권
- ML Kit를 쓸 경우의 개인정보 고지와 스토어 데이터 공개 문구

### Gaps
- 합격선은 업계 표준이 아니라 이 프로젝트를 위한 제안값이다.
