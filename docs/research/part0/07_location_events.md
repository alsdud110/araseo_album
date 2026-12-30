# 07. 오프라인 위치 분류(A)와 여행·이벤트 탐지(B)

조사일 2026-12-30. **[검증]** = 출처를 직접 열었거나 파일을 받아 측정함. **[추정]** = 추론이거나 검색 요약만 본 내용. **[미확인]** = 근거 없음. 라이선스 해석은 법률 자문이 아니다. "측정"은 이 조사에서 PC(Node/mapshaper)로 잰 값이며 실기기 값이 아니다.

## 판정 요약

| 수준 | 판정 | 방법 |
|---|---|---|
| 국가 | GO | Natural Earth 폴리곤 + 분쟁지역 별도 규칙 |
| 해외 주/성 | GO(정확도 표본 검증 전제) | Natural Earth admin-1, 한글명 있음 |
| 해외 도시 | CONDITIONAL GO | GeoNames 최근접 + 거리 상한. "근처"로 표기 |
| 국내 시도·시군구 | GO | SGIS 계열 폴리곤의 점-다각형 판정(PIP) |
| 국내 행정동 | CONDITIONAL GO | 용량은 문제없음. 경계 오차와 행정동·법정동 혼동이 문제 |
| 상호명(식당·카페) | NO-GO | 사용자가 직접 이름 지정 |
| 여행 | GO(규칙 기반) | 거주지 구간 추정 + 외출 구간 분할 |
| 당일 나들이·일반 이벤트 | CONDITIONAL GO | 보수적 기준 + 수정 UI |
| 생일·결혼식·가족모임 자동 확정 | NO-GO | "이벤트"로만 표시 |

## A1. 어떤 데이터로 어느 수준까지 이름을 붙일 수 있나

### Takeaway
한국은 SGIS 계열 경계로 시군구까지 정확하게, 행정동은 조건부로 가능하다. 해외는 국가·주·도시까지다. GeoNames만으로 한국을 처리하면 안 된다.

### Cited Findings

| 데이터 | 라이선스 | 크기(측정) | 한글명·갱신 | 판단 |
|---|---|---|---|---|
| GeoNames | CC BY 4.0 [검증] [readme](https://download.geonames.org/export/dump/readme.txt) | zip 기준 cities500 14.0MB, cities1000 11.1MB, cities15000 3.4MB, KR 5.4MB, alternateNamesV2 205MB [검증] [덤프](https://download.geonames.org/export/dump/) | 모든 파일이 전날 갱신분이었음 | 해외 도시용 채택 |
| Natural Earth | 상업 이용 가능, 허가·출처표시 불필요 [검증] [약관](https://www.naturalearthdata.com/about/terms-of-use/) | 국가 10m 4.9MB, 50m 0.8MB, 110m 0.2MB, admin-1 14.9MB [검증] [예](https://naciscdn.org/naturalearth/10m/cultural/ne_10m_admin_1_states_provinces.zip) | admin-1 4,596행 중 한글명 없음 7행. 파일 날짜 2022-05 | 국가·해외 주 채택 |
| SGIS 행정구역 통계 및 경계 | "이용허락범위 제한 없음", 반기 갱신, 2025년 기준 경계 [검증] [공공데이터포털](https://www.data.go.kr/data/15129688/fileData.do) | 미측정 | 한국어 원자료 | 국내 원천 1순위 |
| vuski/admdongkor(SGIS 가공) | 데이터 CC BY 4.0, 원천은 공공누리 1유형이라고 명시 [검증] [LICENSE-DATA](https://raw.githubusercontent.com/vuski/admdongkor/master/LICENSE-DATA) | GeoJSON 34.7MB, 행정동 3,559개, 시군구 256개(일반구 포함) [검증] [파일](https://raw.githubusercontent.com/vuski/admdongkor/master/ver20261001/HangJeongDong_ver20261001.geojson) | 2026-10-01판. "일부 지역이 실제 경계와 잘 맞지 않는다"고 스스로 밝힘 [검증] [README](https://github.com/vuski/admdongkor) | PoC 채택 |
| geoBoundaries KOR | ADM1 퍼블릭 도메인, ADM2 CC BY 3.0(2020년), ADM3 공공누리 1유형(2018년) [검증] [ADM2](https://www.geoboundaries.org/api/current/gbOpen/KOR/ADM2/), [ADM3](https://www.geoboundaries.org/api/current/gbOpen/KOR/ADM3/) | 미측정 | 기준연도가 낡음 | 제외 |
| GADM | "Redistribution or commercial use is not allowed without prior permission" [검증] [라이선스](https://gadm.org/license.html) | KOR gpkg 30.1MB | - | **금지** |
| Overture divisions | ODbL [검증] [표](https://docs.overturemaps.org/attribution/) | 미측정 | 최신 릴리스 2026-12-16 | 제외(아래) |
| Overture places | 출처별: CDLA Permissive 2.0, Apache 2.0(Foursquare), CC0 [검증] [표](https://docs.overturemaps.org/attribution/) | 한국 건수·크기 미측정 | - | 상호명 항목 참고 |
| Who's On First | 출처표시 권장, 라이선스 링크 필수, 원천별 조건 상이 [검증] [라이선스](https://whosonfirst.org/docs/licenses/) | 미측정 | - | 필요 없음 |

- 공공누리 1유형은 영리 이용과 2차 저작을 허용한다. 출처표시는 의무이고, 기관이 후원하는 듯한 표시는 금지된다. 위반하면 이용허락이 자동 종료된다. [검증] [공공누리](https://www.kogl.or.kr/info/licenseType1.do)
- ODbL: 파생 데이터베이스는 ODbL로만 공개해야 한다. Produced Work(이미지 등)를 공개해도 기반 DB 공개 의무가 따른다. [검증] [OSMF 지침](https://osmfoundation.org/wiki/Licence/Community_Guidelines/Produced_Work_-_Guideline)

**GeoNames의 한국 데이터** (측정, [KR.zip](https://download.geonames.org/export/dump/KR.zip) + [한글 대체명](https://download.geonames.org/export/dump/alternatenames/KR.zip)) [검증]
- ADM1 17/17, ADM2 228/229, ADM3 3,395/3,412, ADM4 3,222/3,239에 한글명이 있다. 이름은 충분하지만 경계가 없는 **점** 데이터다.
- cities500의 한국 항목은 312개뿐이고 이 중 222개만 한글명이 있다. 시군구 256개 중 145개만 대표 점을 가진다.
- ADM1에 광주와 전남이 따로 있다. 반면 admdongkor 2026-10-01판에는 "전남광주통합특별시"와 인천 제물포구·영종구·서해구·검단구가 있다. **2026년 개편이 데이터마다 다르게 반영돼 있다.**

**용량(측정)** [검증] [원본](https://raw.githubusercontent.com/vuski/admdongkor/master/ver20261001/HangJeongDong_ver20261001.geojson)

| 산출물 | TopoJSON | gzip |
|---|---|---|
| 시군구, 정점 20% / 10% / 5% | 453 / 275 / 185KB | 144 / 90 / 61KB |
| 행정동, 정점 20% / 10% | 1,877 / 1,532KB | 439 / 335KB |
| 세계 국가 10m, 정점 20% | 927KB | 281KB |
| 세계 admin-1, 정점 20% | 2,457KB | 692KB |

### Inferences
- [추정] 위 네 가지(정점 20%)의 gzip 합은 약 1.6MB다. cities500에서 필요한 열만 남긴 TSV는 gzip 3.9MB(한글명 제외)였다. 지명 자료 전체는 10MB 안에 들 것으로 본다.
- [추정] 국내 원천은 SGIS 원본을 받아 직접 가공하는 편이 권리관계가 가장 단순하다. admdongkor는 행정 개편 이력 보정에 쓴다.
- [추정] ODbL 데이터를 앱에 넣으면 고지와 파생 DB 공개 의무를 검토해야 한다. 대체재가 있으므로 피하는 것이 낫다.
- [추정] 사용자가 아는 "역삼동"은 법정동이고 이 데이터는 "역삼1동" 같은 행정동이다. 동 이름은 보조 표기로만 쓴다.
- 행정구역 코드와 데이터 기준일을 DB에 저장해, 개편 때 사진을 다시 분석하지 않고 좌표만 재매핑한다.

### Gaps
- SGIS 원본 파일의 크기와 품질, 국토지리정보원·도로명주소 "구역의 도형"의 약관은 [미확인].
- 해외 admin-1 경계의 최신성은 [미확인]. 푸꾸옥, 오사카, 다낭 등 표본 검증이 필요하다.

## A2. 최근접 도시와 점-다각형, 어느 쪽인가

### Takeaway
한국에서 최근접 도시 방식은 실패한다. 시군구 오류율이 40~93%였다. 폴리곤 판정이 필수이고, 해안은 가장 가까운 폴리곤으로 보정해야 한다.

### Cited Findings
측정: GeoNames 한국 지점을 무작위 추출하고, 단순화하지 않은 시군구 폴리곤을 정답으로 삼았다. [검증] [경계](https://raw.githubusercontent.com/vuski/admdongkor/master/ver20261001/HangJeongDong_ver20261001.geojson), [지점](https://download.geonames.org/export/dump/KR.zip), [도시](https://download.geonames.org/export/dump/cities500.zip)

| 표본(폴리곤 내부 점) | 최근접 cities500: 시군구 오답 / 시도 오답 | 최근접 읍면동 점: 시군구 오답 | 10% 단순화 폴리곤 오답 |
|---|---|---|---|
| 마을 4,975 | 40.1% / 10.6% | 8.8% | 0.12% |
| 건물·역·호텔 4,985 | 50.0% / 10.3% | 6.9% | 0.52% |
| 해변·곶·섬·항구 1,207 | 49.3% / 7.1% | 11.6% | 0% (미검출 42%) |
| 서울 균등 5,000 | **93.2% / 51.0%** | 11.9% | 1.42% |

- 해변류 2,000점 중 793점(40%)은 **원본 폴리곤에서도 바깥**이었다. 해운대 물가 표본점도 어느 구에도 속하지 않았다. GeoNames 좌표 오차도 섞여 있다. [검증, 위 자료]
- 행정동(10% 단순화)의 오답은 건물류 3.4%, 서울 5.5%였다. [검증, 위 자료]
- **독도 소실:** 시군구를 정점 5%·10%로 단순화하면 독도 폴리곤이 사라졌고, 20%에서는 남았다. `keep-shapes`를 켜도 그랬다. [검증, 위 자료]
- 속도: 경계상자 필터 + PIP로 20,000건에 186ms(PC, 인덱스 없음). [검증, 위 자료]

**기존 구현**
- Immich: GeoNames cities500에서 25km 안의 최근접 지점을 찾고, 없으면 Natural Earth 국가 폴리곤으로 대체한다. [검증] [코드](https://github.com/immich-app/immich/blob/main/server/src/repositories/map.repository.ts), [상수](https://github.com/immich-app/immich/blob/main/server/src/constants.ts)
- Ente: GeoNames cities5000, 유럽연합 GHS-UCDB 도시권 폴리곤(CC BY 4.0), Natural Earth 국가·분쟁지역을 바이너리로 만들어 쓴다. [검증] [데이터셋 README](https://github.com/ente-io/ente/blob/main/rust/tools/location-dataset/README.md)
- Ente는 AGPL-3.0이다. [검증] [LICENSE](https://github.com/ente-io/ente/blob/main/LICENSE)

**패키지**
- `geocoder_offline`(MIT, 최근접점), `geonames_offline`(내장 GeoNames, 최근접점)이 있다. [추정: 검색 요약만 확인] [pub.dev](https://pub.dev/packages/geonames_offline)

### Inferences
- 자체 구현을 권한다. 시군구 256개는 경계상자 배열만으로 충분하고 R-tree, H3, S2는 필요 없다. 해외 도시는 위경도 격자나 k-d tree를 쓴다. SQLite R-tree는 사진 지도 탐색용으로만 고려한다.
- 판정 순서: 국가(분쟁지역 우선) → 한국이면 시군구 PIP → 실패 시 가장 가까운 폴리곤, 상한 약 3km(초기값) → 그래도 없으면 "바다/위치 미상". 해외는 admin-1 PIP 후 도시 25km 이내, 초과하면 주 이름만.
- 경계에서 200m 이내(초기값)면 "경계 부근" 표시를 저장하고, 앨범 묶음은 다수결로 정한다.
- AGPL 코드는 복사하지 않는다. 아래 규칙은 아이디어 참고용이며 독자 구현해야 한다.

### Gaps
- 휴대폰 GPS 오차를 포함한 실사용 정확도는 [미확인]. 표본은 실제 사진 분포가 아니다.

## A3. 상호명과 플랫폼 지오코더

### Takeaway
상호명 자동 표시는 NO-GO다. 플랫폼 지오코더는 네트워크 의존이라 "사진 정보를 밖으로 보내지 않는다"는 원칙과 충돌한다.

### Cited Findings
- `CLGeocoder`는 "network-based service"이며 좌표를 지오코딩 서버에 제출한다. 앱별 속도 제한이 있고, 일반적으로 분당 1회를 넘기지 말라고 안내한다. iOS 26에서 폐기 예정이 되었다. 여러 지역의 국가명·ISO 코드는 기기에도 저장돼 있다고 한다. [검증] [CLGeocoder](https://developer.apple.com/documentation/corelocation/clgeocoder), [reverseGeocodeLocation](https://developer.apple.com/documentation/corelocation/clgeocoder/reversegeocodelocation(_:completionhandler:))
- 대체 API는 iOS 26 이상의 `MKReverseGeocodingRequest`다. [검증] [문서](https://developer.apple.com/documentation/mapkit/mkreversegeocodingrequest)
- Android `Geocoder`는 "may hit the network"이고, 구현이 없는 기기도 있으며, 정확성을 보장하지 않는다. [검증] [문서](https://developer.android.com/reference/android/location/Geocoder)

### Inferences
- 상호명이 NO-GO인 이유 [추정]: 한 건물에 여러 업소가 있고 GPS는 층을 구분하지 못한다. 폐업·이전이 잦고, 촬영 위치와 피사체 위치가 다를 수 있다. 틀린 상호는 "임의로 추정하지 않는다"는 요구사항에 어긋난다.
- 대안: 반복 방문 좌표를 묶어 "자주 간 곳"으로 보여주고 사용자가 이름을 붙인다.
- 수만 장을 플랫폼 지오코더로 처리하는 것은 속도 제한만으로도 불가능하다. 선택 기능으로도 MVP에서 제외한다.

### Gaps
- `MKReverseGeocodingRequest`의 속도 제한 수치와 Android 지오코더의 한도는 [미확인].

## A4. 지도 화면

### Takeaway
MVP는 번들 벡터 윤곽(세계 국가 + 한국 시군구)에 사진 점을 그린다. 상세 지도가 필요하면 저배율 PMTiles 번들을 PoC로 검토한다.

### Cited Findings
- OSM 공식 타일은 오프라인 사용이 금지되고, 상업 서비스는 언제든 접근이 철회될 수 있다. 출처표시와 고유 User-Agent가 필수다. [검증] [정책](https://operations.osmfoundation.org/policies/tiles/)
- MapLibre Flutter는 `.pmtiles`를 앱 자산으로 번들해 로컬 경로로 쓸 수 있다. 실용 상한은 50MB 미만으로 안내한다. [검증] [문서](https://maplibre.org/flutter-maplibre-gl/advanced/pmtiles/)
- Protomaps 전체 파일은 140.6GB다. 압축 해제 상태로 세계 z0~5가 20.5MB(z0~4는 8.2MB), 한국 영역 z6~9가 13.1MB였다(측정). [검증] [빌드](https://build.protomaps.com/20261228.pmtiles)
- Protomaps 데이터 산출물은 ODbL Produced Work로 안내된다. [추정: 검색 요약] [저장소](https://github.com/protomaps/basemaps)
- 정부가 2026-02-27 구글의 1:5000 지도 반출을 보안 조건부로 허가했다. [추정: 검색 요약] [뉴시스](https://www.newsis.com/view/NISX20260227_0003529830)

### Inferences
- [추정] 온라인 타일은 사진 자체를 보내지 않지만, 요청한 타일 번호와 IP로 사용자가 보는 지역이 타일 서버에 드러난다. 사진 위치로 자동 확대하면 위치를 사실상 노출한다.
- 자체 윤곽 지도는 추가 데이터가 거의 없고 오프라인·출처표시 문제가 단순하다. 단점은 도로와 지명이 없다는 점이다.
- 시군구 수준 공개 경계를 번들하는 것은 고정밀 지도 반출 쟁점과 성격이 다르다고 보지만, 법률 확인은 필요하다.

### Gaps
- 압축 상태의 PMTiles 번들 크기, 저사양 기기 렌더링 성능, 국내 지도 표시 규제의 적용 범위는 [미확인].

## A5. 분쟁 지역 표기 위험

### Takeaway
데이터 기본값을 그대로 쓰면 안 된다. 독도와 대만은 출시 전 필수 테스트 항목이다.

### Cited Findings
- 독도 이름: GeoNames는 "Liancourt Rocks"가 기본이고 한글 대체명이 "독도"다. [검증] [KR.zip](https://download.geonames.org/export/dump/KR.zip)
- Natural Earth 분쟁지역 파일에는 "Dokdo, Admin. by South Korea; Claimed by Japan"으로 들어 있다. [검증] [파일](https://naciscdn.org/naturalearth/10m/cultural/ne_10m_admin_0_disputed_areas.zip)
- Natural Earth 한국 관점판은 독도를 한국으로 처리한다. 대만은 한글명이 "중화민국", ISO_A2가 "CN-TW"다. [검증] [한국 관점판](https://naciscdn.org/naturalearth/10m/cultural/ne_10m_admin_0_countries_kor.zip)
- Ente는 국가별 세계관(KR, TW 포함)과 분쟁지역 목록을 별도로 관리한다. [검증] [catalog.rs](https://github.com/ente-io/ente/blob/main/rust/tools/location-dataset/src/catalog.rs)
- 구글·애플·인스타그램의 독도 표기가 국내에서 반복 보도됐다. [추정: 검색 요약] [아시아경제](https://www.asiae.co.kr/en/article/2025072409340441128)

### Inferences
- 재정의 표를 둔다. 독도는 "경상북도 울릉군 (독도)", 대만은 "대만", 홍콩은 "홍콩". 한국 출시판은 한국 관점 경계를 쓰고, 국기 아이콘은 피한다.
- 해외 출시 때는 스토어 지역별 표기를 다시 검토한다.

### Gaps
- 이 문제로 앱이 심사에서 거절된 공식 사례는 찾지 못했다.

## B1. 공개된 여행·이벤트 탐지 방법

### Takeaway
정답 알고리즘은 없지만 Ente의 공개 코드가 가장 구체적인 실제 사례다. 하루 안의 이벤트는 PhotoTOC의 적응형 시간 간격이 단순하고 검증된 출발점이다.

### Cited Findings
- **PhotoTOC**(Platt 외, 2002): 로그 시간 간격이 주변 평균보다 K 이상 크면 이벤트 경계로 본다. K=log(17), 창 d=10(앞뒤 10장). 값은 경험적으로 정했고, 고정 임계값보다 나았다고 한다. 평가 참가자의 사진은 345~1,298장이었다. [검증] [기술보고서](https://www.microsoft.com/en-us/research/wp-content/uploads/2002/02/tr-2002-17.pdf)
- **Cooper 외**(2003/2005): 여러 시간 척도의 유사도로 경계를 찾는다. [추정: 서지·요약만] [논문](https://api.crossref.org/works/10.1145%2F1083314.1083317). 관련 특허 US7640218이 있다. [추정: 검색 요약, 현재 효력 미확인] [특허](https://patents.google.com/patent/US7640218)
- **거주지 추정의 한계:** Flickr 자료는 여행 모습을 더 많이 담아, 거주지 추정 결과가 방법 선택에 훨씬 민감했다. [검증] [arXiv 1510.03715](https://arxiv.org/abs/1510.03715)
- **Ente v3**(2026-12-29 커밋 3ab1044): [검증] [여행](https://github.com/ente-io/ente/blob/main/rust/crates/photos/src/memories/trips/v3/mod.rs), [거주지](https://github.com/ente-io/ente/blob/main/rust/crates/photos/src/memories/trips/v3/homes.rs)

| 항목 | Ente 값 |
|---|---|
| 거주지 군집 반경 / 병합 | 0.6km / 1.5km |
| 거주지 조건 | 앞뒤 182일 창에서 6일 이상, 90일 이상 걸침, 촬영일의 20% 이상 |
| 비중이 20% 미만이면 | "정기 방문지"(반경 2km) |
| 집에서 벗어남 | 50km 이상이면서 같은 도시권이 아닐 것 |
| 여행 끊기 | 사진 공백 국내 3일, 해외 7일 |
| 최소 사진 | 숙박 10장, 당일 15장 |
| 자주 가는 곳 제외 | 25km 안 목적지를 앞뒤 182일에 4회 이상 |
| 장기 여행 | 30일을 넘으면 국가별로 분할 |

- Apple Photos는 위치 데이터를 기준으로 여행을 묶는다고만 설명한다. [검증] [안내](https://support.apple.com/guide/photos/phtacde28864/mac)
- 사용자 글에는 예전 집이 여행으로 잡히거나 경유지만 따로 나온다는 불만이 있다. [추정: 검색 요약] [커뮤니티](https://discussions.apple.com/thread/255713589)
- Immich의 추억 유형은 "N년 전 오늘"과 생일이며 여행은 없다. [검증] [enum.ts](https://github.com/immich-app/immich/blob/main/server/src/enum.ts)

### Gaps
- Google Photos의 여행 판정 기준, 여행 탐지 논문의 km·일 임계값, ST-DBSCAN의 권장 매개변수는 [미확인].

## B2. 권장 규칙 기반 알고리즘

### Takeaway
"집이 하나"라고 가정하지 말고, 기간이 있는 거주지 여러 개를 추정한 뒤 그 바깥의 연속 구간을 여행으로 본다. 아래 수치는 모두 PoC에서 조정할 초기값이다.

### Cited Findings
- `PHAsset.creationDate`는 `Date`이며, `Date`는 시간대와 무관한 절대 시점이다. [검증] [문서](https://developer.apple.com/documentation/photos/phasset/creationdate)
- EXIF 시간대 태그(OffsetTime 계열)는 Exif 2.31(2016)에서 추가됐다. 없다고 해서 UTC로 볼 수 없다. [추정: 검색 요약] [Wikipedia](https://en.wikipedia.org/wiki/Exif)
- Android는 범위 저장소에서 사진 위치를 기본으로 숨긴다. `ACCESS_MEDIA_LOCATION` 런타임 권한과 `setRequireOriginal()`이 필요하다. [검증] [문서](https://developer.android.com/training/data-storage/shared/media)
- 카카오톡 기본 화질 전송은 EXIF가 줄거나 사라질 수 있다. [추정: 블로그 검색 요약, 공식 안내 없음] [글](https://yellowit.co.kr/it-review/%EC%B9%B4%EC%B9%B4%EC%98%A4%ED%86%A1-%EC%82%AC%EC%A7%84-%EC%9B%90%EB%B3%B8%EB%B3%B4%EB%82%B4%EA%B8%B0-vs-%EC%95%95%EC%B6%95-%EC%A0%80%EC%9A%A9%EB%9F%89-%EC%B0%A8%EC%9D%B4-%ED%8C%8C/)

### Inferences (제안 설계, 전부 [추정])

**0단계. 시간 정규화.** `절대시각`, `현지시각`, `오프셋`, `오프셋 출처`(EXIF / 좌표 / 앞뒤 사진 / 기기)를 따로 저장한다. 정렬과 공백 계산은 절대시각, 날짜·계절 앨범은 현지시각으로 한다. 좌표에서 시간대를 구할 때는 국가 단위 표로 시작하고, 시간대가 여럿인 나라는 보강한다.

**1단계. 증거 등급.** 스크린샷, 다운로드·메신저 폴더 이미지, 촬영정보 없는 이미지는 거주지·여행 계산에서 뺀다. 좌표 (0,0)과 시속 1,000km를 넘는 단발 이동점도 뺀다.

**2단계. 거주지 구간.** 0.6km 군집을 만들고 **사진 수가 아니라 촬영 일수**로 센다. 앞뒤 6개월 창에서 6일 이상, 90일 이상 걸치고, 촬영일의 20% 이상이면 거주지다.
- 이사: 거주지마다 시작·종료일을 둔다.
- 두 거점(주말부부, 기숙사·본가): 조건을 만족하는 군집을 모두 거주지로 인정한다.
- 직장·본가처럼 비중이 낮으면 정기 방문지로 둔다.
- 사진이 적어 판정할 수 없으면 "우리 집 근처가 맞나요?"를 한 번 묻는다. 건너뛰면 가장 잦은 군집을 임시로 쓴다.

**3단계. 여행 후보.** 활성 거주지에서 50km 이상 떨어진 연속 구간. 한국은 국토가 좁고 수도권이 넓으므로 30·50·70km를 비교한다. 같은 생활권 시군구는 제외하고, 제주·울릉 등 섬과 해외는 거리 조건을 완화한다. 시작은 첫 원거리 사진, 종료는 마지막 원거리 사진으로 하되 "사진 기준"임을 밝힌다.

**4단계. 분할과 병합 방지.** 다음이면 끊는다: 집 근처 사진이 나타남, 공백이 국내 3일·해외 7일 초과. 집 사진이 없어도 목적지가 100km 이상 다르고 공백이 36시간을 넘으면 끊는다. 30일 초과는 국가별로 나눈다. 같은 목적지를 6개월에 4회 이상 가면 여행 대신 "자주 간 곳"으로 둔다.

**5단계. 당일 나들이.** 하루 15장 이상이거나, 8장 이상이면서 3시간 이상 걸칠 때만 만든다.

**6단계. GPS 없는 사진.** 앞뒤 6시간 안의 GPS 사진이 같은 여행에 속하고 카메라 촬영본일 때만 "시간으로 추정"으로 넣는다. 받은 사진과 스크린샷은 자동으로 넣지 않고 제안만 한다. 추정 좌표를 사진 위치로 저장하지 않는다.

**7단계. 이름.** 사진이 아니라 체류일이 가장 많은 행정구역을 쓴다. "2026년 10월 푸꾸옥 여행", "2026년 5월 강릉·속초 여행". 확신이 낮으면 "2026년 5월 여행".

**8단계. 수정 보존.** 병합·분할·이름·제외는 재분석보다 우선한다. 증분 분석은 새 사진 앞뒤 구간만 다시 계산하고, 거주지 구간이 바뀌면 전체를 다시 계산한다.

**하루 안의 이벤트**는 PhotoTOC 간격(K=log 17, d=10)에 최소 2시간 공백과 1km 이동 조건을 더해 시험한다.

### Gaps
- **스마트폰 사진의 GPS 누락률은 신뢰할 통계를 찾지 못했다 [미확인].** PoC에서 기기별로 직접 센다. 참고로 YFCC100M은 1억 건 중 사진 48,366,323장이 좌표를 가졌지만 [검증] [Flickr](https://code.flickr.net/2014/10/15/the-ins-and-outs-of-the-yahoo-flickr-100-million-creative-commons-dataset/), 2014년 이전 공개 업로드 자료라 대표성이 없다.
- 카카오톡 원본·일반 전송의 EXIF 보존은 iOS와 Android 실기기에서 확인해야 한다.

## B3. 생일·결혼식·명절은 어디까지 말할 수 있나

### Takeaway
사진만으로 행사를 단정하지 않는다. 날짜로 확정되는 명절만 사실로 표시한다.

### Cited Findings
- Dart 패키지 `klc`(MIT)는 한국 음력을 1391~2050년 범위에서 변환하고 윤달을 지원한다. 마지막 게시는 4년 전이다. [검증] [pub.dev](https://pub.dev/packages/klc)

### Inferences
- 가능: "2026년 설 연휴", "추석 연휴". 설·추석·부처님오신날을 계산해 번들 표와 대조한다.
- 표현 제한: "설 연휴에 찍은 사진"은 사실이지만 "설 가족 모임"은 추측이다.
- 대체공휴일·임시공휴일·선거일은 계산할 수 없다. 앱 업데이트로 표를 갱신하고, 표가 없는 연도는 표시하지 않는다.
- 생일: 사용자가 인물에 생일을 입력하면 "○○ 생일 무렵"으로 제안한다. 케이크·드레스 인식은 "이름 후보" 제안까지만 쓴다.

### Gaps
- `klc` 결과가 한국천문연구원 자료와 일치하는지는 [미확인]. 1900~2050년 설·추석 전수 대조가 필요하다.

## B4. 평가 방법

### Takeaway
공개 데이터는 보조 수단이다. 동의를 받은 실제 사진첩의 **메타데이터만** 추출해 정답을 붙이는 것이 핵심 평가다.

### Cited Findings
- YFCC100M 사진의 라이선스: BY 1,721만, BY-SA 941만, BY-ND 491만, BY-NC 1,267만, BY-NC-SA 2,878만, BY-NC-ND 2,623만. 비상업 조건이 다수다. [검증] [Flickr](https://code.flickr.net/2014/10/15/the-ins-and-outs-of-the-yahoo-flickr-100-million-creative-commons-dataset/)

### Inferences
- YFCC100M은 상업 이용 가능 항목(BY, BY-SA)만 걸러 시각·좌표로 부하와 분할을 시험한다. 여행 정답 라벨은 없다고 본다 [추정].
- 합성 시나리오 필수: 이사, 두 거점, 장거리 통근, 연속 여행 두 건, 경유, 날짜변경선, GPS 전무, 시계 오류, 받은 사진 혼입, 독도·해변·선상.
- 지표와 잠정 기준:

| 대상 | 지표 | 잠정 기준 |
|---|---|---|
| 시군구 | 정답률(내륙 / 해안) | 99% / 95% |
| 여행 | 정밀도 / 재현율(시간 IoU 0.5 이상) | 90% / 80% |
| 여행 경계 | 시작·종료일 오차 1일 이내 비율 | 90% |
| 병합 오류 | 서로 다른 여행이 합쳐진 비율 | 2% 이하 |
| 이벤트 경계 | 경계 F1(허용 30분) | 기준선 측정 후 결정 |

- 잘못 만든 앨범이 빠뜨린 앨범보다 신뢰를 더 해치므로 정밀도를 우선한다.

## 요구사항 수정 제안과 PoC

1. 요구사항 4.2의 "방문 장소별"을 "좌표 묶음 + 사용자 지정 이름"으로 바꾼다. 오프라인 상호명은 제외한다.
2. "지도 기반 탐색"은 MVP에서 번들 윤곽 지도로 한정한다.
3. 위치 권한이 거부되거나 일부 사진만 허용돼도 날짜 앨범은 동작하고, 여행 기능은 "위치 정보 부족"을 안내한다.
4. 앱에 출처 화면을 둔다: SGIS, GeoNames, 사용 시 admdongkor·OSM.
5. PoC-1: 시군구 폴리곤 바이너리를 저사양 Android에서 5만 건 조회. 시간, 메모리, 해안 보정 정답률.
6. PoC-2: 실제 사진첩 10개 이상에서 GPS·오프셋 누락률 집계(좌표는 기기 밖으로 반출하지 않음).
7. PoC-3: 같은 사진첩에서 30·50·70km 비교와 사용자 정답 대조.
8. PoC-4: 카카오톡 전송 방식별 EXIF 보존 표 작성.
