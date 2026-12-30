# 알아서앨범 (Araseo Album)

서버 없이 기기 안에서 사진을 자동 정리하는 Flutter 앱(iOS/Android). 문서와 보고는 한국어로 쓴다.

## 현재 단계
- PART 0 승인, PART 0.5 중간 결과 승인(2026-12-30). PART 1 승인(2026-12-30). PART 2 승인(2026-12-30, 에뮬레이터 시험은 미실행으로 이월). PART 3 승인(2026-12-30, 기기 시험은 미실행으로 이월). PART 4 승인(2026-12-30, 폰에서 모델 실행은 미검증으로 이월). **PART 5는 아직 시작하지 않았다.**
- PART 0.5의 시장·실기기·실제 사진첩·AI 검증은 **미검증으로 이월**됐다. 통과로 적지 않는다.
- PoC 코드는 `poc/`의 버리는 코드다. 제품 코드는 저장소 루트의 `lib/`, `android/`, `ios/`에 있다.
- PART 5는 사용자가 시작하라고 할 때 시작한다.
- 사용자가 요청하지 않으면 앱을 빌드하지 않는다(`flutter build`, Gradle).
- 이름이 미확정이므로 `com.araseoalbum.app`으로 빌드를 업로드하지 않는다.

## 문서
- `docs/PROJECT_SPEC.md`: 사용자의 원래 요구사항. 수정하지 않는다.
- `docs/PART_0_RESEARCH.md`: 조사 결과와 기능별 판정
- `docs/PART_0_5_POC.md`: PoC 시나리오와 합격선
- `docs/PERFORMANCE_REPORT.md`: PoC 실측 결과와 미검증 항목
- `docs/DESIGN_SYSTEM.md`, `docs/UX_SPEC.md`: 디자인과 화면 설계. 토큰의 기준은 `packages/album_design`
- `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`: PART 2~3 설계
- `packages/album_geo/README.md`: 위치 자료의 출처와 조건
- `docs/AI_MODEL_SPEC.md`, `tools/ai/README.md`: 이미지 모델, 태그 기준, 정확도와 한계
- `docs/TEST_REPORT.md`: 제품 코드의 시험 결과와 남은 시험
- `docs/DECISIONS.md`: 결정 기록. "제안"은 아직 확정이 아니다.
- `docs/research/part0/`: 근거 노트

## 지켜야 할 것
- 원칙 전체는 `docs/PROJECT_SPEC.md` 3장과 17장에 있다.
- 사용자 승인 없이 다음 PART로 넘어가지 않는다.
- 사진, 위치, 얼굴 데이터를 외부로 보내지 않는다. 원본을 복사·수정·삭제하지 않는다.
- 사진 전체를 서로 비교하는 O(N²) 처리를 하지 않는다.
- 측정값과 예상값, 실제 구현과 Mock을 구분해 보고한다. 실기기에서 확인하지 않은 것은 "미검증"으로 쓴다.
- 패키지나 모델을 추가하기 전에 코드·가중치·학습 데이터의 라이선스를 각각 확인한다.

## 쓰지 않기로 제안된 것 (이유는 DECISIONS.md)
ML Kit, MobileCLIP, InsightFace 무료 모델, GADM, `tflite_flutter`(중단), `sqlite3_flutter_libs`(폐기), ONNX Runtime 1.28.0보다 새 판(사용 정보 전송, D-037)
