# PART 4 교차 검수 지시서 (Codex용)

저장소를 직접 읽고 독립적으로 검수하라. 보고서의 주장을 믿지 말고 코드와 시험으로 확인하라. 파일은 고치지 말고 결과만 적는다.

## 기준
`docs/PROJECT_SPEC.md` 3·4.3·8·9·10·15장, `docs/AI_MODEL_SPEC.md`, `docs/DATABASE_SCHEMA.md`, `docs/DECISIONS.md` D-036~D-041

## 확인할 것
1. **요구사항 대조**: 4.3의 태그 20개, 여러 태그, 신뢰도 저장, 낮으면 미분류, 확장 가능한 구조. 일상·기타를 "모름"으로 대신한 것이 임의 축소인지 판단하라.
2. **전송**: 출시 APK에 INTERNET 권한이 없는가. ONNX Runtime 1.28.0에 사용 정보 전송이 정말 없는가. 의존성이 몰래 올라갈 수 있는가.
3. **정확도 판정**: `tools/ai/judgements.json`의 판정을 다시 해 보라. Claude가 혼자 기준을 정하고 판정했다. 90%에 못 미친 네 태그를 켜 둔 것이 맞는가.
4. **모델 파일**: `make_model.py`로 같은 SHA-256이 나오는가. 잘못된 파일이면 빌드가 멈추는가.
5. **네이티브** `ImageEncoder.kt`, `PhotoLibraryBridge.kt`: 전처리(색 순서, 축소, 투명), 스레드, 모델을 내리는 때, 메모리 누수, 화면을 닫을 때의 순서.
6. **큐**: 모델을 못 켤 때 사진이 실패로 남지 않는가. 태그 버전만 올리면 사진을 다시 열지 않는가. 도중에 바뀐 사진의 옛 벡터가 남지 않는가.
7. **사용자가 고친 태그**: 다시 분석, 버전 변경, 이관 뒤에도 그대로인가.
8. **라이선스**: 모델, 런타임, 평가 자료. 학습 데이터 위험이 드러나 있는가.
9. **보고의 정직성**: 폰에서 실행하지 않았다는 점과 PC 수치의 한계가 드러나는가.

## 실행
```
python tools/ai/make_model.py
flutter pub get && flutter analyze && flutter test
flutter build apk --release
```
화면 그림: `SHOTS=<폴더> flutter test test/album_screens_test.dart`

## 결과 형식
심각도(치명·높음·보통·낮음), 파일:줄, 재현 조건, 근거, 권고. 마지막에 "PART 5 진행 가능 / 조건부 / 불가"와 이유 한 문단.
