# 알아서앨범

서버 없이 기기 안에서 사진을 정리하는 앱. 개발 중이며 이름은 확정되지 않았다. 지금은 날짜·장소·내용별 앨범, 달력, 윤곽 지도까지 있다.

## 실행

Flutter 3.50.4 / Dart 3.14.4, Android 11(API 30) 이상. iOS는 사진 접근이 구현되지 않아 안내 화면만 나온다.

```
flutter pub get
python tools/ai/make_model.py    # 처음 한 번. 이미지 모델(104MB)을 만든다. 준비는 tools/ai/README.md
flutter run
```

`lib/core/database/`의 테이블을 바꾸면 `dart run build_runner build`를 실행한다.

## 시험

```
flutter test                                    # PC (packages/*에서도 각각 실행)
flutter test integration_test -d <에뮬레이터>    # 실행 중에 사진 권한을 줘야 한다(파일 안 설명)
node tools/device_test.mjs <시리얼> first       # -read-only 에뮬레이터 전용: first, sync, renumber, kill
```

## 문서

[아키텍처](docs/ARCHITECTURE.md) · [DB](docs/DATABASE_SCHEMA.md) · [이미지 모델](docs/AI_MODEL_SPEC.md) · [위치 자료](packages/album_geo/README.md) · [결정 기록](docs/DECISIONS.md) · [디자인](docs/DESIGN_SYSTEM.md) · [화면](docs/UX_SPEC.md) · [측정 결과](docs/PERFORMANCE_REPORT.md)

`poc/`는 버리는 코드다. 제품 코드에서 가져다 쓰지 않는다.
