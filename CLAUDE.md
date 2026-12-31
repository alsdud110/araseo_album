# 알아서앨범 (Araseo Album)

서버 없이 기기 안에서 사진을 자동 정리하는 Flutter 앱(iOS/Android). 문서와 보고는 한국어로 쓴다.

## 현재 단계
- PART 0 승인, PART 0.5 중간 결과 승인(2026-12-30). PART 1 승인(2026-12-30). PART 2 승인(2026-12-30, 에뮬레이터 시험은 미실행으로 이월). PART 3 승인(2026-12-30, 기기 시험은 미실행으로 이월). PART 4 승인(2026-12-30, 폰에서 모델 실행은 미검증으로 이월). 그 뒤 **AI 태그를 앱에서 뺐다**(D-043, 코드는 커밋 `702ba92`). PART 5(중복·유사 사진 묶기) 승인(2026-12-30, Kotlin 컴파일과 기기 시험은 미실행으로 이월). PART 6(여행 앨범)과 iOS 사진첩 읽기 승인(2026-12-30, Swift 컴파일과 아이폰 시험은 미실행으로 이월). **PART 7(인물)은 아직 시작하지 않았다.**
- PART 0.5의 시장·실기기·실제 사진첩·AI 검증은 **미검증으로 이월**됐다. 통과로 적지 않는다.
- PoC 코드는 `poc/`의 버리는 코드다. 제품 코드는 저장소 루트의 `lib/`, `android/`, `ios/`에 있다.
- 사용자가 요청하지 않으면 앱을 빌드하지 않는다(`flutter build`, Gradle).
- 이름이 미확정이므로 `com.araseoalbum.app`으로 빌드를 업로드하지 않는다.

## 잔여작업 (2026-12-30 기준)
첫 버전 기능(날짜·장소 앨범, 여행 앨범, 닮은 사진 묶기, 스크린샷 모으기)은 코드가 다 있다. 위에서부터 차례로 한다. 끝난 것은 지운다.

1. 아이폰 시험 남은 것: 홈의 사진 수가 사진 앱과 같은지, 여행과 닮은 사진이 맞게 묶이는지(사용자 눈으로), release 분석 시간. Swift 컴파일·분석 완료·여행 화면 속도는 2026-12-30 확인
2. 시험에서 나온 문제 고치기: 여행 기준값. 여행을 지문보다 먼저 보이게 고쳤다(D-051). 첫 여행이 나올 때까지의 시간을 폰에서 재야 한다. 그래도 답답하면 iOS 26 백그라운드 이어 하기를 검토
3. 안드로이드 확인(맥의 에뮬레이터): PART 5 Kotlin 첫 컴파일, 기본 동작. 실제 폰의 속도와 발열은 따로 남는다
4. 사용자 결정: 앱 이름(상표 확인 포함)과 앱 ID, 수익 방식(무료·광고·유료)
5. 스토어 준비(이름이 정해진 뒤): 소개 문구, 스크린샷, 개인정보 처리방침, 사진 권한 설명

첫 버전 뒤로 미룬 것: 인물 앨범(PART 7, 얼굴 모델 라이선스와 법률 확인 먼저), 검색과 사진 품질(PART 8), 내용별 앨범(D-043)

## 명령
Flutter 3.50.4 / Dart 3.14.4.

```
flutter analyze
flutter test                                          # 앱 시험. packages/album_design, packages/album_geo는 각 폴더에서 따로
flutter test test/tags_test.dart --plain-name "이름"   # 하나만
SHOTS=<폴더> flutter test test/album_screens_test.dart # 화면을 그림으로 남긴다
```

- 이 폴더에서 `flutter test`를 두 개 동시에 돌리지 않는다. `sqlite3.dll`이 잠겨 실패한다.
- 테이블을 바꾸면 `schemaVersion`과 이관 코드를 고치고 차례로 실행한 뒤 `test/migration_test.dart`에 시험을 더한다.
  1. `dart run build_runner build`
  2. `dart run drift_dev schema dump lib/core/database/database.dart drift_schemas/`
  3. `dart run drift_dev schema generate --data-classes --companions drift_schemas/ test/generated/`
- `tools/device_test.mjs`는 `-read-only`로 띄운 에뮬레이터에서만 쓴다. 다른 프로젝트가 쓰는 에뮬레이터는 건드리지 않는다.

## 코드 구조
- `lib/features/` 화면, `lib/services/` 동기화·분석·장소, `lib/core/database/` drift DB, `android/.../kotlin/` 사진첩 읽기.
- DB는 Dart만 쓴다. Kotlin은 읽은 결과만 돌려준다.
- 분석은 `AnalysisStage`를 구현해 `organizer.dart`의 목록에 넣는다. 단계 번호는 바꾸지 않고, 방법이 바뀌면 `version`을 올린다.
- 앨범은 저장된 목록이 아니라 조건(`AlbumFilter`)이다.
- 사용자가 고친 값(자리 이름)은 다시 분석해도 지우지 않는다.
- 닮은 사진은 `lib/services/similar/`에서 묶는다. 기준값을 바꾸면 `Grouping.version`을 올린다. 사용자가 푼 묶음(`kept_apart`)은 다시 묶지 않는다.
- 화면 색·간격·글꼴은 `packages/album_design`의 토큰만 쓴다.
- 여행은 `lib/services/trips/`에서 찾는다. 기준값을 바꾸면 `TripDetector.version`을 올린다. 사용자가 고친 여행(`fixed`)은 바꾸지 않는다.
- iOS 사진 읽기는 `ios/Runner/Photo*.swift`이고 Android와 같은 창구를 쓴다. 한쪽을 고치면 다른 쪽도 맞춘다.

## 문서
- `docs/PROJECT_SPEC.md`: 사용자의 원래 요구사항. 수정하지 않는다.
- `docs/PART_0_RESEARCH.md`: 조사 결과와 기능별 판정
- `docs/PART_0_5_POC.md`: PoC 시나리오와 합격선
- `docs/PERFORMANCE_REPORT.md`: PoC 실측 결과와 미검증 항목
- `docs/DESIGN_SYSTEM.md`, `docs/UX_SPEC.md`: 디자인과 화면 설계. 토큰의 기준은 `packages/album_design`
- `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`: 제품 코드의 구조와 DB 설계
- `packages/album_geo/README.md`: 위치 자료의 출처와 조건
- `docs/AI_MODEL_SPEC.md`: 뺀 이미지 모델의 기록. 다시 넣을 때만 본다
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
