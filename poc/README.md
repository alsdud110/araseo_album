# PART 0.5 PoC

버리는 코드다. 제품 코드로 옮기지 않는다. 결과는 `docs/PERFORMANCE_REPORT.md`에 기록한다.

| 폴더 | 내용 |
|---|---|
| `core/` | P4 오프라인 위치 판정, P5 여행 탐지(순수 Dart) |
| `photo_probe/` | P2 색인·디코딩 측정, P3 증분·재개(Android 앱, 임시 ID `dev.poc.photo_probe`) |
| `tools/` | 경계 데이터 가공, 정답 세트 생성, 에뮬레이터 시험 |

## 실행

```
cd poc/core && dart test
cd poc/photo_probe && flutter build apk --release --target-platform android-arm64 --split-per-abi
node poc/tools/sync_test.mjs <x86_64 apk> seed|sync|kill   # 에뮬레이터 전용
```

`sync_test.mjs`는 사진 추가·삭제와 MediaStore 초기화를 하므로 에뮬레이터가 아니면 멈춘다. 에뮬레이터는 `-read-only`로 띄워 변경을 남기지 않는다.

## 데이터 출처

| 파일 | 원자료 | 라이선스 |
|---|---|---|
| `kr_sgg.bin` | [vuski/admdongkor](https://github.com/vuski/admdongkor) 2026-10-01판(SGIS 가공), 정점 20%로 단순화 | CC BY 4.0 |
| `country.bin`, `admin1.bin` | [Natural Earth](https://www.naturalearthdata.com/) 10m(국가는 한국 관점판), 정점 20%로 단순화 | 퍼블릭 도메인 |
| `cities.bin`, `test/data/` | [GeoNames](https://www.geonames.org/) | CC BY 4.0 |

## 글꼴

`photo_probe/assets/fonts/`의 LINE Seed KR과 Bricolage Grotesque(라틴 축소판)는 SIL OFL 1.1이다. 고지와 전문은 같은 폴더의 `LICENSE.txt`에 있다.

국가 표기(중국, 북한, 대만, 홍콩, 마카오)는 `tools/build_geo.mjs`에서 재정의했다.
