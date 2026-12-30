# 온디바이스 얼굴 그룹화와 개인정보·스토어 심사 위험

조사일 2026-12-30. 표기: **[검증]** 출처를 열어 확인 / **[추정]** 근거에서 끌어낸 판단 / **[미확인]** 확인 못 함. **[법률]** 은 변호사 확인이 필요한 항목. 법률 자문이 아니다.

**종합 판정: CONDITIONAL GO (MVP 제외 권고).** 기술은 가능하다. 조사한 무료 공개 얼굴 임베딩 가중치 중 상업 이용 근거가 끝까지 깨끗한 것은 없었다. 상용 라이선스 확보와 국내 법률 검토가 출시 조건이다. MVP는 신원 구분 없는 "사람이 있는 사진 / 얼굴 수"로 시작하는 것이 안전하다. **[추정]**

## A1. 얼굴 탐지: 무엇을 쓸 수 있나

### Takeaway
탐지는 상업 이용이 가능한 후보가 있다(YuNet, Apple Vision, MediaPipe, ML Kit). 공개 문서상 ML Kit과 Apple Vision은 동일 인물을 알려 주지 않으므로 별도 임베딩 모델이 필요하다.

### Cited Findings

| 후보 | 라이선스 | 용량 | 한계 |
|---|---|---|---|
| ML Kit | Google ML Kit 약관 | 번들 약 6.9MB, 비번들 약 800KB | 얼굴 100×100px 이상 권장, 윤곽선은 가장 두드러진 얼굴 1개. [검증] [문서](https://developers.google.com/ml-kit/vision/face-detection/android) |
| Apple Vision | OS 내장 | 모델 번들 불필요 [추정] | iOS 전용 |
| MediaPipe BlazeFace | 저장소 Apache-2.0 [검증] [LICENSE](https://raw.githubusercontent.com/google-ai-edge/mediapipe/master/LICENSE). 모델 파일 자체의 조건은 [미확인] | [미확인] | 근거리용 128×128, 전거리용 192×192 입력 [검증] [문서](https://developers.google.com/edge/mediapipe/solutions/vision/face_detector) |
| YuNet | 디렉터리 전체 MIT [검증] [README](https://github.com/opencv/opencv_zoo/tree/main/models/face_detection_yunet) | ONNX 232,589바이트 [검증] [파일](https://media.githubusercontent.com/media/opencv/opencv_zoo/main/models/face_detection_yunet/face_detection_yunet_2023mar.onnx) | 약 10×10~300×300px 얼굴 대상, 큰 얼굴은 축소 입력 필요 [추정] |
| SCRFD (InsightFace) | 코드 MIT, **모델은 비상업 연구 전용** [검증] [Model Zoo](https://github.com/deepinsight/insightface/blob/master/model_zoo/README.md) | 팩에 포함 | 별도 계약 없이 사용 불가 |

- [검증] ML Kit: "the API *detects faces*, it does not *recognize people*." — [ML Kit](https://developers.google.com/ml-kit/vision/face-detection)
- [검증] ML Kit의 추적 ID는 연속 호출 간 추적용이다. — [ML Kit](https://developers.google.com/ml-kit/vision/face-detection)
- [검증] Apple Vision의 공개 요청은 "finds faces within an image"로 정의된다. — [Apple](https://developer.apple.com/documentation/vision/vndetectfacerectanglesrequest)
- [검증] Apple의 Feature Print는 이미지 전체의 의미 유사도 벡터다. Face Capture Quality는 같은 피사체 사진끼리의 품질 순위용이며 임계값 비교에 쓰지 말라고 안내한다. — [WWDC19 222](https://developer.apple.com/videos/play/wwdc2019/222/)

### Inferences
- [추정] **YuNet을 양 플랫폼 공통 1순위**로 둔다. 작고, 라이선스가 명확하며, Google 텔레메트리를 피할 수 있다(B4). Face Capture Quality는 iOS 대표 사진 선정에 쓸 만하다.
- [추정] 사진 앱의 인물 앨범 결과를 읽는 공개 API도 전제하면 안 된다. 이번에 확인하지 못했다.

### Gaps
- [미확인] Apple이 "Vision은 신원 식별을 하지 않는다"고 명시한 문장. 공개 요청 설명에서 해당 기능을 찾지 못했을 뿐이다.
- [미확인] YuNet 학습 데이터의 상업 조건. README의 평가셋은 WIDER Face다.

## A2. 얼굴 임베딩 모델: 상업 이용이 깨끗한 것이 있나

### Takeaway
없다. "저장소 라이선스"와 "학습 데이터 조건"이 충돌하거나, 가중치 자체가 비상업용이다. 가장 가까운 후보는 SFace(학습 데이터 출처 미답변)와 EdgeFace(공식 배포처끼리 라이선스 표기 충돌)다.

### Cited Findings

| 모델 | 크기 | 정확도 | 코드 | 가중치 | 학습 데이터 | 판정 |
|---|---|---|---|---|---|---|
| InsightFace buffalo_l | 팩 326MB | LFW 99.83, IJB-C 97.25 | MIT | 비상업 연구 전용 | WebFace600K | 계약 필요 |
| buffalo_sc (MobileFaceNet) | 팩 16MB | LFW 99.70, IJB-C 95.02 | MIT | 비상업 연구 전용 | WebFace600K | 계약 필요 |
| SFace (OpenCV Zoo) | 38.7MB, int8 9.9MB | 0.9940, int8 0.9932 | Apache-2.0 | Apache-2.0 표기 | **해당 파일의 데이터 불명** | 회색 |
| FaceNet (davidsandberg) | [미확인] | LFW 0.9965 | MIT | 별도 고지 [미확인] | VGGFace2 / CASIA | 부적합 [추정] |
| AdaFace R18 | [미확인] | LFW 0.9953 (WebFace4M) | 비상업 | **상업은 MSU 라이선스 필요** | CASIA·VGGFace2·WebFace | 계약 필요 |
| EdgeFace-XS | 1.77M 파라미터 | LFW 99.73, IJB-C 94.85 | BSD-3 (GitHub) | **표기 충돌:** 같은 GitHub 저장소에 가중치 포함(BSD-3), Idiap HF 배포본은 CC BY-NC-SA 4.0 | WebFace260M 하위셋 | 회색 (Idiap 서면 확인 필요) |
| GhostFaceNetV1-1.3-1 | [미확인] | LFW 99.77, IJB-C 94.06 | MIT | 저장소 MIT | MS1MV2 | 부적합 [추정] |
| MobileFaceNet_TF | [미확인] | — | Apache-2.0 | — | MS1M 정제본 | 부적합 [추정] |
| dlib ResNet v1 | [미확인] | LFW 0.9938 | — | 제작자가 퍼블릭 도메인 선언 | FaceScrub + VGG + **웹 스크랩** | 회색 |

표의 [검증] 출처:
- InsightFace: [Model Zoo](https://github.com/deepinsight/insightface/blob/master/model_zoo/README.md), [라이선스](https://github.com/deepinsight/insightface#license)
- SFace: [README](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface). 크기는 배포 파일 응답 헤더로 확인했다.
- [FaceNet](https://github.com/davidsandberg/facenet), [AdaFace](https://github.com/mk-minchul/AdaFace)
- EdgeFace: [코드](https://github.com/otroshi/edgeface), [HF 모델 카드](https://huggingface.co/Idiap/EdgeFace-XS-GAMMA)
- [GhostFaceNets](https://github.com/HamadYA/GhostFaceNets), [MobileFaceNet_TF](https://github.com/sirius-ai/MobileFaceNet_TF), [dlib-models](https://github.com/davisking/dlib-models)

**SFace 쟁점**
- [검증] 원저장소는 학습 DB로 CASIA-WebFace, VGGFace2, MS1MV2를 든다. 배포 ONNX가 어느 것으로 학습됐는지는 적지 않는다. — [SFace_torch](https://github.com/zhongyy/SFace/blob/main/SFace_torch/README.md)
- [검증] OpenCV 조직 구성원(MEMBER)이 "The Apache 2 license should be clear enough for your usage, right?"라고 답했다. 이후 학습 데이터를 묻는 후속 질문이 이어졌고, 열람한 페이지에서 답변을 찾지 못했다. — [이슈 318](https://github.com/opencv/opencv_zoo/issues/318)
- [검증] 같은 질문이 최근까지 반복된다. 2026-12-23에는 "사용자 PC에서 본인 사진을 인물별로 묶는 유료 앱"에 쓸 수 있는지 묻는 글이 올라왔고, 조회 시점에 관리자 답변이 없었다. — [이슈 331](https://github.com/opencv/opencv_zoo/issues/331), [이슈 313](https://github.com/opencv/opencv_zoo/issues/313)

**데이터셋 조건**
- [검증] MS-Celeb-1M은 비판을 받은 뒤 2019년 Microsoft가 내렸고, MS1M-ArcFace 등 파생본으로 계속 유통된다. — [Princeton CITP](https://blog.citp.princeton.edu/2020/10/21/facial-recognition-datasets-are-being-widely-used-despite-being-taken-down-due-to-ethical-concerns-heres-how)
- [검증] WebFace260M은 라이선스 계약 아래 연구용으로 공개됐다. — [공식 사이트](https://www.face-benchmark.org/download.html). 상세 조항은 [미확인].
- [검증] InsightFace는 자사 학습 데이터와 그 데이터로 학습한 모델 모두 비상업 연구용이라고 밝힌다. Glint360K로 학습한 antelopev2도 여기에 든다. — [라이선스](https://github.com/deepinsight/insightface#license)
- [미확인] VGGFace2와 CASIA-WebFace의 원 약관. 검색 결과 요약은 VGGFace2를 비상업 연구용으로 전하지만 원문을 열지 못했다.

**합성 데이터**
- [검증] DigiFace-1M은 비상업 연구 전용이다. 데이터와 그 **결과물(Results)** 을 상업 제품에 쓰는 것도 금지한다. — [LICENSE](https://github.com/microsoft/DigiFace1M/blob/main/LICENSE)
- [검증] DCFace 저장소에는 라이선스 파일이 없고, 학습 절차에 CASIA-WebFace가 필요하다. — [DCFace](https://github.com/mk-minchul/dcface)
- [검증] 약 50만 장 조건의 평균 정확도는 실제 데이터 CASIA 0.9470, DCFace 0.8956, DigiFace-1M 0.8345다. Vec2Face와 Arc2Face 등은 생성기가 실제 얼굴 데이터에 의존한다. — [arXiv 2510.17372](https://arxiv.org/html/2510.17372v1)

**Ente와 Immich**
- [검증] Ente: YOLO5Face + MobileFaceNet + 자체 선형 증분 군집화. "public data and pre-trained models"에 의존한다고 밝히며 데이터셋은 공개하지 않는다. — [Ente ML](https://ente.com/ml/). 저장소는 AGPL-3.0 — [LICENSE](https://github.com/ente-io/ente/blob/main/LICENSE). yolov5-face는 GPL-3.0 — [LICENSE](https://github.com/deepcam-cn/yolov5-face/blob/master/LICENSE)
- [검증] Immich: InsightFace buffalo 계열([FAQ](https://github.com/immich-app/immich/blob/main/docs/docs/FAQ.mdx)), 앱은 AGPLv3([README](https://github.com/immich-app/immich)). 모델은 HF에 "insightface" 별도 라이선스로 표시돼 있다([HF](https://huggingface.co/immich-app/buffalo_l)).

**InsightFace 상용 계약**
- [검증] 공개 팩과 비공개 모바일·엣지 모델 모두 상용 라이선스를 판다. 용도·규모·배포 대상을 적어 문의하고 견적을 받는다. 가격은 비공개다. — [라이선스 안내](https://www.insightface.ai/solutions/face-recognition-licensing)
- [검증] 정적 가중치로 제공하며 라이선스 서버와 텔레메트리가 없다. AI-BOM, 데이터 검토, IP 면책 개요는 NDA 체결 또는 기업 메일 확인 후 제공한다. — [같은 페이지](https://www.insightface.ai/solutions/face-recognition-licensing)
- [검증] README는 buffalo 계열 문의처로 recognition-oss-pack@insightface.ai를 안내한다. — [README](https://github.com/deepinsight/insightface#license)

### Inferences
- [추정] "저장소가 MIT/Apache"라는 사실만으로는 상업 이용이 확정되지 않는다. 데이터셋 조건이 가중치에 승계되는지는 다툼이 있는 문제다. **[법률]**
- [추정] Ente와 Immich의 사용은 상업적 적법성의 근거가 되지 않는다. 코드를 가져오면 AGPL/GPL 의무도 생긴다.
- [추정] SFace는 PoC에는 적합하지만, 서면 출처 확인 없이 "상업 이용 가능한 모델만 사용" 원칙을 충족했다고 적으면 안 된다.

### Gaps
- [미확인] InsightFace의 실제 견적, 개인 개발자 계약 가능 여부.
- 표는 주요 후보만 다뤘다. 전수 조사가 아니다.

## A3. 군집화 품질과 실패 사례

### Takeaway
LFW 99%대는 가족 사진 품질을 보장하지 않는다. 경량 공개 모델의 동아시아인 성능 격차, 어린이의 성장, 형제자매가 핵심 위험이다. 수정 UI가 필수다.

### Cited Findings
- [검증] **동아시아인 격차:** InsightFace 자체 평가표에서 buffalo_s는 동아시아인 51.03, 백인 80.45다. buffalo_l도 74.96 대 94.70이다. — [Model Zoo](https://github.com/deepinsight/insightface/blob/master/model_zoo/README.md)
- [검증] NIST: 여러 알고리즘에서 오인식(다른 사람을 같은 사람으로 판정)이 동아시아인에게 높았고, 중국에서 개발된 일부 알고리즘은 반대였다. 어린이와 고령자의 오인식도 높았다. — [NISTIR 8280](https://nvlpubs.nist.gov/nistpubs/ir/2019/NIST.IR.8280.pdf)
- [검증] 같은 보고서는 일란성 쌍둥이가 실용 임계값에서 항상 오인식을 일으키며, 형제자매도 유사도가 높을 것으로 본다. — [NISTIR 8280](https://nvlpubs.nist.gov/nistpubs/ir/2019/NIST.IR.8280.pdf)
- [검증] **성장:** 3~14세 231명, 통제된 실내 촬영에서 TAR(FAR 0.1%)은 6개월 간격 대 36개월 간격이 MagFace 98.2%→94.9%, FaceNet 95.8%→76.0%였다. 아동~성인 야외 데이터(LAG)에서 ArcFace-Focal은 FAR 0.01% 기준 29.7%에 그쳤다. — [YFA](https://ar5iv.labs.arxiv.org/html/2204.01760)
- [검증] **가림·옆얼굴:** Apple은 얼굴 외에 상반신 임베딩을 같은 시간·장소 묶음 안에서만 함께 쓴다. 보수적 1차 묶기 후 계층 군집화로 합치며, 주로 야간 충전 중 실행한다. — [Apple ML](https://machinelearning.apple.com/research/recognizing-people-photos)
- [검증] **증분:** Immich는 DBSCAN을 변형했다. 기본 3개 이상 유사 얼굴이 있어야 새 인물을 만들고, 기존 묶음을 보존하므로 전체 재실행 결과와 다를 수 있다. — [Immich](https://github.com/immich-app/immich/blob/main/docs/docs/features/facial-recognition.md)
- [검증] **수정:** Ente는 병합, 분리, 개별 사진 제거를 지원하고 흐림·위치 지표를 군집화에 반영한다. — [Ente ML](https://ente.com/ml/)

### Inferences
- [추정] 설계 원칙: 정밀도 우선, 애매하면 "같은 사람인가요?"로 질문. 사용자의 병합·제외는 "반드시 연결 / 연결 금지" 제약으로 저장하고 재군집화 때 우선 적용한다. 인물당 대표 벡터를 시기별로 여러 개 둔다.
- [추정] 임베딩에 모델 버전을 저장한다. 모델 교체 시 벡터는 호환되지 않으므로 전체 재계산이 필요하다.
- [추정] 512차원 float32는 얼굴당 2KB, 10만 얼굴이면 약 200MB다. int8이면 약 50MB, SFace(128차원)는 float32로도 약 50MB다.

### Gaps
- [미확인] 한국인 가족 사진에서의 실제 군집 정확도와 마스크 착용 성능. PART 0.5에서 동의받은 사진으로 pairwise precision/recall을 재야 한다. 어린이·형제자매는 별도 집계한다.

## A4. 깨끗한 가중치가 없을 때의 대안

### Takeaway
1안은 식별 없는 얼굴 기능, 2안은 상용 라이선스다. 자체 학습은 1인 개발에 맞지 않는다.

### Cited Findings
- [검증] Regula Face SDK는 iOS·Android용 오프라인 모바일 라이선스를 제공하며 만료일이 있는 라이선스 파일을 쓴다. — [Regula](https://docs.regulaforensics.com/develop/face-sdk/overview/licensing/)
- [검증] InsightFace는 모바일 변형과 CoreML·NCNN 변환을 허용하는 상용 계약을 제공한다. — [안내](https://www.insightface.ai/solutions/face-recognition-licensing)

### Inferences

| 대안 | 비용 | 법적 위험 | 권고 |
|---|---|---|---|
| ① 사람 있음/없음, 얼굴 수, 셀카·단체 | 낮음 | 낮음 (식별용 특징정보 미생성) | **MVP** |
| ② 상용 모델 계약 | 견적 필요 | 중간 (출처 보증·면책 확인) | **정식 인물 앨범 경로** |
| ③ SFace + 서면 확인 | 낮음 | 회색 | PoC 한정 |
| ④ 동의받은 데이터로 자체 학습 | 매우 높음 | 데이터 확보가 난제 | 비권장 |
| ⑤ 공개 합성 데이터 | 중간 | DigiFace는 불가, 나머지는 건별 확인 | 비권장 |

모두 [추정].

### Gaps
- [미확인] Regula의 앨범 군집화 용도 허용 여부와 가격.

## B1. 한국: 개인정보보호법과 위치정보법

### Takeaway
얼굴 임베딩은 민감정보로 설계해야 한다. "기기 안에서만 처리하니 동의가 필요 없다"고 볼 수 없다. 개발자가 데이터를 전혀 받지 않을 때 개인정보처리자인지는 공식 답을 찾지 못했다. **[법률] 최우선 질의 항목**이다.

### Cited Findings
- [검증] 생체인식 특징정보는 시행령 제18조 제3호의 민감정보이며 별도 동의가 필요하다는 것이 개인정보위 가이드라인의 내용이다(보도). — [보안뉴스](http://www.boannews.com/news/articleView.html?idxno=102064), [법률신문](https://www.lawtimes.co.kr/news/articleView.html?idxno=172836)
- [검증] 일반 얼굴 사진은 민감정보가 아니지만, 인증·식별 목적으로 기술적으로 처리하면 민감정보가 된다. — [개인정보위 질의응답 모음집을 소개한 로펌 뉴스레터](https://www.shinkim.com/kor/media/newsletter/3064)
- [검증] **핵심:** 가이드라인 해설 기사는 "정보가 기기 내에서만 처리되나 개인이 식별되는 경우 등은 모두 생체인식정보로서 이용자의 수집·이용 동의를 받아야 한다"고 쓴다. SNS 친구태그 추천도 생체인식정보 활용 사례로 든다. — [보안뉴스](https://www.boannews.com/news/articleView.html?idxno=100650)
- [검증] 법 제2조 제5호의 개인정보처리자는 "업무를 목적으로 개인정보파일을 운용하기 위하여 스스로 또는 다른 사람을 통하여 개인정보를 처리하는" 자다. 제23조는 민감정보에 별도 동의와 안전조치를 요구한다. — [조문(민간 사이트, 2026-09-11 시행본)](https://www.nepla.ai/law/개인정보%20보호법)
- [검증] 가이드라인에는 제조사 편이 있으며, 기획·설계 단계부터 저장·전송 암호화 등을 요구한다(보도). — [보안뉴스](http://www.boannews.com/news/articleView.html?idxno=102064)
- [검증] **2026년 4월** 개정 처리방침 작성지침: 외부 전송 없이 단말기 안에서만 처리하면 그 사실과 **삭제 기준**을 안내하도록 **권장**한다. 서버에 저장되는 정보가 있으면 처리방침 작성이 의무다. — [Byline](https://byline.network/2026/04/24-580/), [카카오 프라이버시](https://brunch.co.kr/@kakaoprivacy/92)
- [검증] 위치정보법의 위치정보는 이동성 있는 물건 또는 개인이 특정 시간에 존재한 장소에 관한 정보로, 전기통신설비 등을 이용해 수집된 것을 말한다. 위치정보를 이용한 서비스를 사업으로 하면 위치기반서비스사업이고, 신고 대상이다. 개인위치정보의 수집·이용에는 동의가 필요하다. — [조문(민간 사이트, 2025-10-01 시행본)](https://www.nepla.ai/law/위치정보의%20보호%20및%20이용%20등에%20관한%20법률)
- [검증] 소상공인과 1인 창조기업은 신고 없이 시작할 수 있으나, 1개월을 넘겨 계속하면 개시 1개월 안에 신고해야 한다(제9조의2). — [같은 조문](https://www.nepla.ai/law/위치정보의%20보호%20및%20이용%20등에%20관한%20법률)

### Inferences
- [추정] 개발자가 개인정보파일을 운용하거나 접근하지 않으므로 처리자가 아니라는 논리는 성립할 여지가 크다. 다만 위 기사 문구는 기기 내 처리에도 동의를 요구하고, 누가 받아야 하는지는 밝히지 않는다. **보수적으로 별도 화면에서 명시적 동의를 받는다. [법률]**
- [추정] 사진 속 가족·친구는 앱 사용자가 아니어서 동의를 받을 수 없다. 이 문제는 이용자의 사적 이용과 개발자 비처리자 논리에 기댈 수밖에 없다. **[법률]**
- [추정] 이미 저장된 EXIF를 기기 안에서만 읽으면 개발자의 위치정보 "수집"으로 보기 어렵다. 그러나 "위치정보를 이용한 서비스"라는 정의가 넓다. 방송미디어통신위원회 질의 또는 예방적 신고를 검토한다. **[법률]** 현재 위치 권한은 요청하지 않는 편이 낫다.

### Gaps
- [미확인] 개인정보위 가이드라인과 2026년 지침의 **원문**. 위 내용은 보도와 해설 기준이다.
- [미확인] 가이드라인의 2021년 이후 개정 여부, 국내 사진 앱 인물 분류에 대한 처분 사례, EXIF에 대한 위치정보법 유권해석.
- law.go.kr 본문은 자동 조회가 되지 않아 조문을 민간 사이트로 확인했다. 원문 대조가 필요하다.

## B2. GDPR과 미국 BIPA

### Takeaway
개발자가 데이터에 접근할 수 없는 구조가 가장 강한 방어다. 미국 판례는 온디바이스에 유리한 쪽으로 움직였지만 Apple 사진 앱 소송이 2027년 4월 재판을 앞두고 있다. 일리노이주는 초기 출시에서 빼거나 얼굴 기능을 끄는 편이 낫다.

### Cited Findings
- [검증] GDPR 전문 18항: 순수한 개인·가사 활동에는 적용되지 않지만, 그 처리 **수단을 제공하는** 컨트롤러·프로세서에는 적용된다. — [Recital 18](https://gdpr-info.eu/recitals/no-18/)
- [검증] EDPB 성명 1/2026(스마트 안경): 가사 예외는 좁게 해석한다. 제조사와 서비스 제공자는 처리 목적과 수단을 정하면 컨트롤러가 될 수 있다. — [EDPB](https://www.edpb.europa.eu/documents/statement/statement-of-the-edpb-on-smart-glasses_en)
- [검증] **G.T. v. Samsung (연방 제7항소법원, 2026):** 갤러리 앱이 기기에만 저장하는 얼굴 템플릿에 대해 BIPA 15(a)·(b) 청구 기각을 유지했다. 보유·수집에는 데이터에 대한 통제가 필요하며, 생성 도구를 공급한 것만으로는 부족하다고 봤다. 일리노이 주 법원은 구속하지 않고, 서버로 전송하거나 회사가 접근할 수 있으면 결론이 달라질 수 있다(로펌 해설). — [Mayer Brown](https://www.mayerbrown.com/en/insights/publications/2026/08/seventh-circuit-holds-that-bipa-does-not-reach-biometric-data-that-remains-on-a-users-device)
- [검증] **Doe v. Apple (S.D. Ill.):** 법원은 기기 저장만으로 결론이 나지 않는다며 통제 여부를 배심원 판단 사항으로 봤다. 생성·저장·보존을 Apple이 결정한다는 증언과 iCloud 동기화가 근거였다. — [Ashurst Perkins Coie](https://www.ashurstperkinscoie.com/en/insights/apples-faceprints-and-bipa--a-new-ruling-on-biometric-data-and-control/)
- [검증] 이 사건의 배심 재판은 2027-04-12로 잡혔고, 기기 내 처리만 해당하는 "Local Device Class"도 남아 있다. 책임이 인정된 것은 아니다(보도). — [Recording Law](https://www.recordinglaw.com/news/apple-bipa-faceprint-trial-date-set/)
- [검증] **Rivera v. Google:** Google 포토 얼굴 그룹화 관련 합의금은 1억 달러다. 합의에는 얼굴 템플릿 생성 고지, 기능 재활성화 선택, 보존 정책, **기능을 끄거나 사진을 지우면 템플릿 삭제**가 포함됐다. — [합의서](https://www.classaction.org/media/rivera-et-al-v-google-llc-settlement-agreement.pdf)
- [검증] **Zellmer v. Meta (제9항소법원, 2024):** BIPA는 비이용자도 보호한다. 다만 개인을 식별할 수 없는 얼굴 서명은 대상이 아니다. — [판결문](https://cdn.ca9.uscourts.gov/datastore/opinions/2024/06/17/22-16925.pdf)

### Inferences
- [추정] 삼성 판결의 유리한 사실관계를 유지하려면 임베딩의 클라우드 백업·동기화, 원격 구성, 분석 SDK를 모두 넣지 않아야 한다. 본인 계정 간 동기화를 나중에 추가하면 법적 지위가 바뀐다.
- [추정] Google 합의 조건을 동의·삭제 UX의 기준으로 삼을 만하다.

### Gaps
- [미확인] G.T. v. Samsung 판결 원문(접속 차단), 텍사스·워싱턴 등 다른 주의 생체정보법, EU AI Act 해당 여부. **[법률]**

## B3. Apple과 Google Play 요구사항

### Takeaway
온디바이스 처리는 양쪽 모두 "수집"이 아니다. 그래도 개인정보처리방침은 필수이고 Google 양식도 제출해야 한다. SDK가 보내는 데이터는 개발자가 신고해야 한다.

### Cited Findings

**Apple**
- [검증] 5.1.1(i): 모든 앱은 App Store Connect와 앱 안에 개인정보처리방침 링크를 둔다. 보존·삭제 정책과 동의 철회 방법을 설명해야 한다. — [심사 지침](https://developer.apple.com/app-store/review/guidelines/)
- [검증] 5.1.2(vi): Camera·Photo API 등 얼굴 매핑 도구로 얻은 데이터는 마케팅, 광고, 이용 기반 데이터 마이닝에 쓸 수 없다. — [같은 지침](https://developer.apple.com/app-store/review/guidelines/)
- [검증] 5.1.1(ix): "require sensitive user information"인 서비스는 개인 개발자가 아닌 **법인**이 제출해야 한다고 규정한다. — [같은 지침](https://developer.apple.com/app-store/review/guidelines/)
- [검증] 2.5.13은 계정 인증용 얼굴 인식 규정이다. 이 앱의 용도와 다르다. — [같은 지침](https://developer.apple.com/app-store/review/guidelines/)
- [검증] 라벨의 "collect"는 데이터를 기기 밖으로 보내 실시간 처리에 필요한 시간보다 오래 접근할 수 있게 하는 것이다. "Data that is processed only on device is not 'collected'." SDK 관행은 앱이 신고한다. — [App Privacy Details](https://developer.apple.com/app-store/app-privacy-details/)
- [검증] Required Reason API를 쓰면 매니페스트에 이유를 적어야 하며, 2024-05-01부터 누락 앱은 App Store Connect에서 접수되지 않는다. — [Apple](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api). 파일 타임스탬프가 대상 범주에 있다. — [범주](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype)

**Google Play**
- [검증] "Collect"는 데이터를 기기 밖으로 전송하는 것이다. 기기에서만 처리하고 보내지 않으면 신고 대상이 아니다. 수집이 없어도 양식과 처리방침 링크는 제출한다. — [데이터 보안](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)
- [검증] 민감한 데이터의 접근·이용이 사용자의 합리적 기대를 벗어날 수 있으면, 권한 요청 전에 앱 안에서 눈에 띄게 고지하고 적극적 동의를 받아야 한다. — [사용자 데이터 정책](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en)

### Inferences
- [추정] 5.1.1(ix)는 1인 개발자에게 잠재적 반려 사유다. 사진 정리 앱에 일반적으로 적용된다는 근거는 찾지 못했다. 얼굴 기능을 선택 사항으로 두면 "require"에 해당하지 않는다는 논리가 강해진다.
- [추정] 얼굴 그룹화와 백그라운드 분석은 사전 고지 화면을 넣는 편이 안전하다.
- [추정] 이 앱은 콘텐츠를 생성하지 않으므로 Play의 AI 생성 콘텐츠 정책과는 무관해 보인다. 정책 원문은 열지 않았다.
- [추정] 사용할 이유 코드(파일 타임스탬프, 디스크 공간, UserDefaults 등)는 최종 플러그인 목록이 정해진 뒤 전수 점검한다.

### Gaps
- [미확인] 유사 앱이 얼굴 기능으로 반려된 실제 사례.

## B4. "사진이 기기를 떠나지 않습니다"와 SDK 전송

### Takeaway
ML Kit을 쓰면 "아무것도 기기를 떠나지 않는다"는 문구는 거짓이 된다. 이미지는 보내지 않지만 사용 지표를 Google로 보낸다.

### Cited Findings
- [검증] ML Kit은 입력 데이터를 기기에서만 처리하고 입력과 결과를 Google에 보내지 않는다. 그러나 API 성능·이용 지표는 보낸다. **이 처리를 사용자에게 알릴 책임은 개발자에게 있다.** — [ML Kit 약관](https://developers.google.com/ml-kit/terms)
- [검증] Android 자동 수집 항목: 기기 정보, 패키지명·앱 버전, 설치별 식별자, 성능 지표, API 구성, 이벤트 유형, 오류 코드. HTTPS로 전송한다. 끄는 방법은 해당 페이지에서 찾지 못했다. — [Android 공개](https://developers.google.com/ml-kit/android-data-disclosure)
- [검증] iOS에서도 기기 정보, 번들 ID, 설치별 식별자, 성능 지표 등을 수집한다. — [iOS 공개](https://developers.google.com/ml-kit/ios-data-disclosure)

### Inferences
- [추정] ML Kit을 넣으면 Play 양식과 Apple 라벨에 진단·식별자 관련 신고가 필요하고 "데이터 수집 안 함" 표시를 쓰기 어렵다. 이 규칙은 얼굴뿐 아니라 이미지 라벨링 등 **다른 ML Kit 기능에도 똑같이 적용**된다.
- [추정] 권고: 핵심 분석은 YuNet, 자체 LiteRT/ONNX, Apple Vision으로 구성하고 Firebase·크래시·광고 SDK를 넣지 않는다. Android는 릴리스 병합 매니페스트에서 `INTERNET` 권한이 없는지 CI로 검사하면 주장을 기술적으로 입증할 수 있다. PART 10의 광고 수익화와는 충돌한다.
- [추정] 문구는 "사진과 얼굴 정보는 앱이 외부로 전송하지 않습니다"처럼 범위를 좁힌다. 스토어 결제 통신이나 사용자의 클라우드 사진 동기화까지 부정하지 않는다.

### Gaps
- [미확인] MediaPipe Tasks, ONNX Runtime, LiteRT 모바일 패키지의 텔레메트리 유무. PoC에서 패킷 캡처로 확인해야 한다.

## B5. 백업, 파일 보호, DB 암호화

### Takeaway
기본 설정 그대로면 임베딩 DB가 Google Drive 백업에 올라갈 수 있다. 백업 제외는 필수다.

### Cited Findings
- [검증] Android 자동 백업은 기본값이 켜짐이다. 데이터베이스를 포함한 앱 파일을 사용자의 Google Drive에 앱당 25MB까지 올린다. — [Auto Backup](https://developer.android.com/identity/data/autobackup)
- [검증] Android 12 이상을 대상으로 하면 일부 제조사 기기에서 `allowBackup="false"`가 기기 간 전송을 막지 못한다. `dataExtractionRules`에 `<device-transfer>` 섹션이 없으면 그 방식은 전부 허용된다. `getNoBackupFilesDir()`은 항상 제외된다. — [같은 문서](https://developer.android.com/identity/data/autobackup)
- [검증] Android 16 QPR2부터 iOS로의 교차 플랫폼 전송 규칙도 있다. — [같은 문서](https://developer.android.com/identity/data/autobackup)
- [검증] iOS `isExcludedFromBackup`은 캐시·지원 파일용이다. 일부 작업이 값을 false로 되돌릴 수 있다. — [Apple](https://developer.apple.com/documentation/foundation/urlresourcevalues/isexcludedfrombackup)
- [검증] iOS `completeUntilFirstUserAuthentication`은 부팅 후 첫 잠금 해제 전까지 파일 접근을 막는다. — [Apple](https://developer.apple.com/documentation/foundation/fileprotectiontype/completeuntilfirstuserauthentication)
- [검증] SQLCipher Community Edition은 BSD형 라이선스다. 상업 배포가 가능하고 저작권 고지를 넣어야 한다. — [LICENSE](https://github.com/sqlcipher/sqlcipher/blob/master/LICENSE.md)

### Inferences
- [추정] **얼굴 데이터를 별도 DB로 분리**한다. Android는 `noBackupFilesDir`에 두고 세 전송 방식 모두 제외 규칙을 명시한다. iOS는 Application Support에 두고 앱 시작 때마다 백업 제외 값을 다시 설정한다. 사용자가 지은 이름·병합 기록만 별도 내보내기를 제공할 수 있다.
- [추정] 얼굴 DB만 SQLCipher로 암호화하고 키는 Keychain(이 기기 전용)/Android Keystore에 둔다. 가이드라인의 암호화 요구에 맞고 기능을 끌 때 키 폐기로 확실히 지울 수 있다. 일반 메타데이터 DB는 OS 암호화로 충분하다고 본다.
- [추정] iOS 백그라운드 분석을 하려면 `complete`보다 `completeUntilFirstUserAuthentication`이 현실적이다.

### Gaps
- [미확인] SQLCipher 사용 시 앱스토어 암호화 수출 신고 처리, 벡터 검색 성능 저하 폭.

## 출시 의무 체크리스트와 남은 결정

### Takeaway
얼굴 기능의 출시 게이트는 모델 계약, 국내 법률 의견, 한국인 가족 사진 품질 검증 세 가지다.

### Cited Findings
- 근거는 위 각 절에 있다. 이 절은 종합이며 새로운 사실을 추가하지 않는다.

### Inferences
모두 [추정].

**얼굴 기능과 무관하게 필수**
1. 개인정보처리방침 URL과 앱 내 링크. 온디바이스 처리 사실과 삭제 기준 명시.
2. Play 데이터 보안 양식, Apple 개인정보 라벨, 개인정보 매니페스트. SDK별 전송 점검.
3. 백업 제외 규칙, 네트워크 전송 검증, 오픈소스 고지.
4. 위치정보법 신고 필요 여부 확인. **[법률]**

**얼굴 그룹화를 켤 때 추가**
1. 기본값 꺼짐. 별도 화면에서 처리 항목(얼굴 특징정보), 목적, 저장 위치, 보존 기간, 거부권을 고지하고 명시적 동의를 받는다.
2. 동의 전에는 임베딩을 생성하지 않는다. 거부해도 다른 기능은 모두 쓸 수 있어야 한다.
3. 기능을 끄거나 사진을 지우면 관련 임베딩·군집을 즉시 삭제한다. 전체 삭제 버튼을 둔다.
4. 14세 미만 이용자와 사진 속 아동에 대한 처리 방침. **[법률]**
5. 일리노이 등 미국 일부 주에서는 기능 비활성화 검토. **[법률]**

**PART 0.5 PoC**
- YuNet + SFace(연구용)로 탐지·군집 정확도, 처리 속도, 저장 용량을 측정한다. PoC 가중치가 릴리스에 들어가지 않도록 빌드에서 차단한다.
- 동시에 InsightFace 등에 견적을, Idiap에 EdgeFace 상업 조건을 묻고 출처·면책 자료를 요청한다.
- **중단 기준:** 계약 가능한 모델이 없거나, 법률 의견이 부정적이거나, 어린이·형제자매 오병합이 목표치를 넘으면 "사람 있는 사진"까지만 출시한다.

**변호사 질문 우선순위**
1. 데이터를 받지 않는 앱 개발자가 개인정보처리자인가? 기기 내 특징정보 동의의 주체는 누구인가?
2. 이용자가 아닌 사진 속 인물의 동의 문제를 어떻게 다룰 것인가?
3. EXIF 기반 온디바이스 분류가 위치기반서비스사업인가?
4. 비상업 데이터로 학습된 Apache/MIT 표기 가중치를 상업적으로 쓸 때의 책임은 무엇인가?
5. 일리노이·EU 출시 조건은 무엇인가?

### Gaps
- 위 질문에 대한 확정 답은 공개 자료만으로 얻지 못했다.
