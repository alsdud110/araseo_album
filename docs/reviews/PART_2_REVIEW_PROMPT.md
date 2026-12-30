# PART 2 교차 검수 지시서 (Codex용)

저장소를 직접 읽고 독립적으로 검수하라. 보고서의 주장을 믿지 말고 코드와 시험으로 확인하라. 파일은 고치지 말고 결과만 적는다.

## 기준
`docs/PROJECT_SPEC.md` 3·8·9·10·11·14·15·17장, `docs/ARCHITECTURE.md`, `docs/DATABASE_SCHEMA.md`, `docs/DECISIONS.md` D-024~D-028

## 확인할 것
1. **동기화** `library_sync.dart`: 기준점을 언제 읽고 언제 쓰는가. 조회 중 추가·삭제·수정이 끼어들거나 어느 줄에서 꺼져도 누락과 중복이 없는가. ID 재연결 도중에 꺼진 경우도 본다.
2. **분석 큐** `analysis_engine.dart`: 완료 표시와 결과가 같은 트랜잭션인가. 시도 횟수 규칙이 정상 사진을 실패로 만들 수 있는가(사용자가 앱을 자주 끄는 경우).
3. **조정자** `organizer.dart`: 멈춤, 새로 고침, 기록 지우기가 겹칠 때 교착이나 되살아난 데이터가 없는가.
4. **Kotlin** `PhotoReader.kt`, `PhotoLibraryBridge.kt`: API 30~36의 권한 분기, `setRequireOriginal`, 스레드 종료, 채널 응답 누락이나 중복.
5. **개인정보**: release 매니페스트의 INTERNET, 백업 제외, 로그 내용, 기록 지우기 뒤 남는 값.
6. **DB**: 인덱스가 실제 조회에 쓰이는가. 합친 표(D-026)가 지시서의 요구를 빠뜨렸는가.
7. **보고의 정직성**: iOS 미구현, 실기기 미검증, PC 수치가 실기기 성능처럼 쓰인 곳이 없는가.

## 실행
```
flutter pub get && flutter analyze && flutter test
```
에뮬레이터 시험은 `README.md`를 따른다.

## 결과 형식
심각도(치명·높음·보통·낮음), 파일:줄, 재현 조건, 근거, 권고. 마지막에 "PART 3 진행 가능 / 조건부 / 불가"와 이유 한 문단.
