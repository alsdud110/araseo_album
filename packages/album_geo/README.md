# album_geo

좌표 → 나라·지역·도시. 상호나 건물 이름은 다루지 않는다.

| 파일 | 원자료 | 조건 |
|---|---|---|
| `kr_sgg.bin` 시군구 경계 | [admdongkor](https://github.com/vuski/admdongkor) (통계청 SGIS 가공, 정점 20%로 단순화) | CC BY 4.0, 출처 표시 |
| `country.bin`, `admin1.bin` | [Natural Earth](https://www.naturalearthdata.com/) 10m | 퍼블릭 도메인 |
| `cities.bin` | [GeoNames](https://www.geonames.org/) cities500 | CC BY 4.0, 출처 표시 |

앱의 설정 → 지도 자료 출처에 표시한다. 경계 파일을 만든 과정은 `poc/tools/build_geo.mjs`, 도시 파일은 `tool/build_cities.mjs`에 있다. 도시 파일은 원자료에서 한국과 구역(PPLX)을 빼고 한글 이름을 골라 바꿨다.
