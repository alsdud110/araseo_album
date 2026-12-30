# 경쟁 환경 조사: 자동 사진 정리 (알아서앨범)

조사일 2026-12-30. 표기: **[검증]** 출처를 직접 열어 확인 / **[추정]** 추론 / **[미확인]** 확인 실패. 개발사 스토어 설명은 "그렇게 주장한다"까지만 검증한 것이며, 앱을 설치해 품질을 시험하지는 않았다. iOS 평점 수·업데이트일은 kr 스토어 기준 [iTunes Lookup API](https://itunes.apple.com/lookup?id=6835790904&country=kr) 조회값(2026-12-30)이다.

## 1. 기본 앱(Apple·Google·Samsung)은 이미 무엇을 자동으로 하는가

### Takeaway
기획의 여섯 축(날짜·장소·내용·여행·인물·유사)은 기본 앱 셋이 대부분 무료로 제공한다. 한국은 갤럭시 81%이므로 실질적 1순위 경쟁자는 Apple이 아니라 **삼성 갤러리**다.

### Cited Findings

| 기능 | Apple 사진 (현행 iOS 27) | Google 포토 | 삼성 갤러리 (One UI 8.5~9) |
|---|---|---|---|
| 여행/이벤트 | 위치 기반 '여행' 모음, 연도별 탐색 [검증 A1]. 인물·장소·활동·이벤트 '추억' [검증 A2] | 추억 자동 생성, 일부는 기기 로컬 콘텐츠로도 생성 [검증 G1] | S26 '모음(Collections)'이 "여행부터 가족"까지 테마별 자동 정리 [검증 S1]. 여행이 고정 카테고리인지는 [미확인] |
| 장소 | 지도 보기, GPS 있는 사진만 [검증 A3] | 장소 컬렉션. 명소 등으로 **위치 추정**도 함 [검증 G2] | 자동 장소 분류 [미확인] |
| 인물·동물 | 사람·개·고양이 자동 그룹, 이름·병합·수정 [검증 A4] | 얼굴 그룹(인물·반려동물). Google 로그인 절차, 지역별 제한 [검증 G3] | 인물·동물 이름 지정, 인물 자동 업데이트 앨범 [검증 S1, S2] |
| 내용 검색 | 날짜·장소·업체·카테고리·이벤트·사진 속 글자 [검증 A5] | 인물·사물·장소 검색 [검증 G4] | 태그·앨범명 검색 [검증 S2]. 8.5부터 입력 즉시 결과, 영상 구간 검색 [검증 S3] |
| 자연어 검색 | Apple Intelligence 필요(iPhone 15 Pro 이상), **한국어 지원 언어에 포함** [검증 A5] | 'AI 포토 검색': 일부 지역만, 만 18세 이상·얼굴 그룹·위치 추정 필요 [검증 G5] | Gemini 연동 보도는 있으나 원문 403 [미확인] |
| 중복 | '중복된 항목' 병합 [검증 A6] | 별도 중복 기능 [미확인] | '중복 사진 삭제' [검증 S2] |
| 유사 묶기 | 안내서에서 중복 외 유사 묶기는 찾지 못함 [추정: 없음] | '비슷한 사진 모으기', **백업된 사진만** [검증 G6] | '비슷한 이미지 묶기' [검증 S2] |
| 문서·스크린샷 | 신분증·영수증·손글씨·QR 등 [검증 A7] | 신분증·영수증 등 자동 분류, **백업된 사진만** [검증 G7] | S26 스크린샷 분석기: 탑승권·채팅·웹·QR 등 [검증 S4] |

- iOS 27은 '내가 촬영함', '신분증' 모음, 키워드, 별점을 추가했다. 정리 기능은 iPhone 11 이상에서 동작한다 [검증] — [MacRumors](https://www.macrumors.com/guide/ios-27-photos-app/)
- 인물 이름은 iCloud 사진을 켜면 기기 간 동기화된다. 즉 iCloud는 동기화 조건으로 안내된다 [검증] — [Apple 108795](https://support.apple.com/ko-kr/108795)
- Google AI 포토 검색의 2026-03 기준 18개 언어 목록에 **한국어가 없다** [검증] — [Jetstream](https://jetstream.blog/2026/03/14/google-photos-ask-photos-18-languages-expansion/). 2차 출처이며 9개월 전 자료라 현재 한국 제공 여부는 [미확인].
- **놓치기 쉬운 경쟁자: Google 'Gallery' 앱**(photosgo). 매일 밤 인물·셀카·자연·동물·문서 등으로 자동 분류하고 오프라인에서 동작한다. 10억+ 다운로드, 평점 3.7, 리뷰 67.2만, 2026-12-11 업데이트. 얼굴 그룹은 일부 국가 제외 [검증] — [Google Play](https://play.google.com/store/apps/details?id=com.google.android.apps.photosgo&hl=ko&gl=KR)
- 한국 사용자 점유율은 삼성 81%, 애플 19%(갤럽, 2026-05~06 조사) [검증] — [이데일리](https://en.edaily.co.kr/news/eda202607135782/). 웹 트래픽 기반 StatCounter는 48% 대 36%로 크게 다르다고 검색 결과에 나왔으나 원문은 열지 않았다 [미확인].

출처: A1 [여행](https://support.apple.com/ko-kr/guide/iphone/iph7cce5d7a2/ios) · A2 [추억](https://support.apple.com/ko-kr/guide/iphone/iphd4f70e68f/ios) · A3 [위치](https://support.apple.com/ko-kr/guide/iphone/iph390138909/ios) · A4 [인물](https://support.apple.com/ko-kr/guide/iphone/iph9c7ee918c/ios) · A5 [검색](https://support.apple.com/ko-kr/guide/iphone/iph392d77d5f/ios) · A6 [중복](https://support.apple.com/ko-kr/guide/iphone/iph1978d9c23/ios) · A7 [기타](https://support.apple.com/ko-kr/guide/iphone/iph995007f21/ios) · G1 [추억](https://support.google.com/photos/answer/9454489?hl=ko&co=GENIE.Platform%3DAndroid) · G2 [위치](https://support.google.com/photos/answer/6153599?hl=ko&co=GENIE.Platform%3DAndroid) · G3 [얼굴](https://support.google.com/photos/answer/6128838?hl=ko&co=GENIE.Platform%3DAndroid) · G4 [검색](https://support.google.com/photos/answer/15235862?hl=ko) · G5 [Gemini 요건](https://support.google.com/photos/answer/15344015?hl=ko) · G6 [유사](https://support.google.com/photos/answer/14169846?hl=ko) · G7 [문서](https://support.google.com/photos/answer/14187361?hl=ko&co=GENIE.Platform%3DAndroid) · S1 [S26 모음](https://www.samsung.com/us/support/answer/ANS10010559/) · S2 [갤러리 사용법](https://www.samsung.com/us/support/answer/ANS10002535/) · S3 [SamMobile](https://www.sammobile.com/news/one-ui-8-5-gallery-instant-search-results-more/) · S4 [Android Central](https://www.androidcentral.com/phones/samsung-galaxy/samsung-may-have-just-outdone-pixel-screenshots-on-the-galaxy-s26)

### Inferences
- Apple과 삼성 대비 "자동 분류가 된다"는 메시지는 차별점이 아니다 [추정].
- Google 대비로는 "백업·계정 없이 유사 묶기와 문서 분류"가 사실에 근거한 차이다. 단 Google Gallery 앱과 삼성 갤러리가 이 틈을 상당 부분 메운다 [추정].

### Gaps
- Apple·삼성의 분석이 전부 온디바이스인지, 삼성 계정이 필요한지 명시한 공식 문서는 열지 못했다 [미확인].
- 삼성 자료는 미국 페이지 기준이다. 국내판·구형 기종의 '모음' 지원 범위와 한국어 자연어 검색은 [미확인]. **실기기 확인 필요.**
- Google 포토에서 백업 없이 일반 검색·얼굴 그룹이 어디까지 되는지 [미확인].

## 2. 가장 가까운 서드파티 앱

### Takeaway
"온디바이스 + 무계정 + 자동 앨범" 조합은 이미 여러 앱이 내세운다. 가장 가까운 것은 iOS **Pino·Styart**, Android **Face Gallery·Coral**, 메시지가 가장 겹치는 것은 한국 앱 **그룹핑**이다. 대부분 평점이 거의 없어, 선점은 됐지만 시장 검증은 안 된 상태다.

### Cited Findings

**A. 직접 경쟁(자동 정리형).** 기능·온디바이스 여부는 개발사 주장. 모든 행 [검증].

| 앱 | 플랫폼 | 자동 기능 | 처리·개인정보 | 가격 | 평점 수 / 다운로드 | 업데이트 |
|---|---|---|---|---|---|---|
| [Pino](https://apps.apple.com/kr/app/id6766918735) | iOS | **여행 자동 묶기(국가·기간)**, 국가 지도, 도시, 자연어 검색, 유사, 스크린샷 OCR, iCloud 최적화 대응 | 오프라인·무계정, "수집 없음" 라벨 | 무료, IAP 표시 없음 | kr 2 / us 5 | 2026-05-29 |
| [Styart](https://apps.apple.com/kr/app/id6737594227) | iOS | 인물·장소·날짜 자동 정리와 조합 필터, 자연어 검색, 유사 찾기 | 분석은 기기 내 | 월 3,300 / 연 9,900 / 평생 1,100원 표시 | kr 0 / us 2 | 2026-12-20 |
| [그룹핑](https://apps.apple.com/kr/app/id6835790904) | iOS | "쌓여가는 사진, **알아서** 그룹핑": 시간·장소 자동 묶음, 스크린샷 분리, 합치기·나누기 | 온디바이스 언급 없음, 연결된 데이터 수집 라벨 | 월 3,300 / 연 22,000 / 평생 55,000원, 광고 | 6 | 2026-12-29 |
| [ClassiPic](https://apps.apple.com/kr/app/id6769269007) | iOS | 여행·가족·음식·영수증·명함 등 분류, 유사 정리 | 설명은 "100% 온디바이스"인데 라벨에는 추적 데이터가 있음 | 무료 | 0 | 2026-08-18 |
| [Room On](https://apps.apple.com/kr/app/id6843861832) | iOS | 자동 태그·묶음·앨범, 사진·영상 검색, 태그를 Apple 사진에 기록 | "수집 없음" 라벨 | **구독 없음**: 7일권 7,700 / 평생 33,000원 | 0 | 2026-12-29 |
| [FaceIdent](https://apps.apple.com/kr/app/id6788569032) | iOS | 인물·관계·사물·장면 분류 | 오프라인·무계정 주장, 단 연결된 데이터 라벨 | 주 3,100 / 연 13,300 / 평생 19,700~39,500원 | kr 0 / us 14 | 2026-10-26 |
| [POTO](https://apps.apple.com/kr/app/id6792970788) | iOS | 날짜·장소별 추억 자동 분류, 영상 | 정리는 기기 내, 저장·공유 시 업로드 | 무료 | 6 | 2026-12-13 |
| [Queryable](https://apps.apple.com/kr/app/id1661598353) | iOS | 오프라인 자연어 검색, OCR, 유사 그룹. 한국어는 기기 내 번역 후 검색 | "수집 없음", 오픈소스 | **유료 7,700원** | kr 2 / us 103 | 2026-12-20 |
| [Face Gallery](https://play.google.com/store/apps/details?id=com.facesort.facesort.sortphotosoffline&hl=ko&gl=KR) | Android | 인물·장소(지도)·사물 스마트 앨범, OCR, 영상, 중단 후 재개, **파일 이동 없음** | 무계정, 비행기 모드 동작 | 무료+Pro(IAP 표시 3,849원) | 5천+ | 2026-12-28 |
| [Coral](https://play.google.com/store/apps/details?id=com.gajangi.gallery&hl=ko&gl=KR) | Android | 인물, 자연어 검색(영어가 가장 정확), OCR, 중복 | 인터넷 권한 없음, 무계정 | **일회성 2,900원** | 10+ | 2026-12-14 |
| [Snap and Sort](https://play.google.com/store/apps/details?id=com.mycompany.snapandsort&hl=ko&gl=KR) | Android | 날짜·국내 지역·해외 장소별 보기 | "수집 없음" | 무료+광고, IAP | 100+ | 2026-12-18 |

- [포토리](https://apps.apple.com/kr/app/id6835330681)는 여행을 자동 감지하지만 공유앨범에 업로드하는 구조다. 평점 0 [검증].

**B. 청소·수동 정리형(수요가 큰 곳).** 가격·평점 수·업데이트는 [검증]. 단 Cleanup·CleanMyPhone·Swipewipe의 성격은 앱 이름과 스토어 분류로 판단한 [추정]이다(설명 전문 미열람).

| 앱 | 성격 | 가격(kr IAP) | iOS 평점 수 kr / us | 업데이트 |
|---|---|---|---|---|
| [Slidebox](https://apps.apple.com/kr/app/id984305203) | 스와이프 수동 정리 | 주 3,300~ / 연 29,000~ / 평생 49,000~77,000원 | **24,516** / 16,971. Android 50만+ | 2026-12-27 (Android 2025-11-24) |
| [HashPhotos](https://apps.apple.com/kr/app/id685784609) | 스마트 앨범·키워드·지도·이벤트·유사 | 월 2,200 / 연 8,800 / **평생 25,000원** | **11,244** / 2,514 | 2026-12-21 |
| [Cleanup](https://apps.apple.com/kr/app/id1510944943) | 중복·유사 삭제 | 주 4,400~17,000 / 평생 66,000원 | 4,835 / **803,500** | 2026-12-22 |
| [CleanMyPhone](https://apps.apple.com/kr/app/id1277110040) (IAP명에 구 Gemini Photos) | 중복·유사 | 월 11,000 / 연 55,000원 | 356 / 22,927 | 2026-12-16 |
| [Swipewipe](https://apps.apple.com/kr/app/id1583884012) | 스와이프 삭제 | 주 9,900 / 연 110,000원 | 201 / 111,218 | 2026-12-15 |
| [Utiful](https://apps.apple.com/kr/app/id1034958660) | 폴더로 이동(수동) | 월 5,500 / 연 39,000원 | 0 / 미조회. Android 10만+ | 2026-12-18 |

**C. 백업형 대안**
- [Ente](https://apps.apple.com/kr/app/id1542026904): 종단간 암호화 클라우드에 온디바이스 AI. 50GB 월 4,400원, kr 평점 8 / us 311, 2026-12-14 업데이트 [검증].
- [Immich](https://play.google.com/store/apps/details?id=app.alextran.immich&hl=ko&gl=KR): 자체 서버 필수. Android 100만+, 2026-12-22 업데이트 [검증].
- Peakto·Memoria: kr App Store 검색에서 해당 앱이 나오지 않았다 [미확인].

**D. 신규 진입 속도**
- 이번 kr 검색어 약 20개에서만, 2026년 5월 이후 출시된 사진 정리·분류·여행 앨범 계열 iOS 앱이 최소 20개 나왔고 **20개 모두 평점 10건 미만**이다 [검증, 직접 집계] — [검색 API 예시](https://itunes.apple.com/search?term=%EC%82%AC%EC%A7%84%20%EC%A0%95%EB%A6%AC&country=kr&entity=software). 전수 조사는 아니다.

### Inferences
- 진입 장벽이 낮고 유사 앱이 계속 나온다. 병목은 기능이 아니라 **발견과 신뢰**다 [추정].
- Styart(us 출시 2년, 평점 2)와 Pino(무료, 평점 5)는 "좋은 기능 목록"만으로 수요가 생기지 않는다는 경고 신호다. 마케팅 부재 때문일 수도 있어 원인은 단정할 수 없다 [추정].

### Gaps
- 실제 정확도, 수만 장 처리 성능, 배터리는 시험하지 않았다. Pino·Styart·Face Gallery·그룹핑은 PoC 전에 직접 설치해 볼 가치가 있다.
- Play 스토어는 앱별 매출과 상세 IAP 목록을 공개하지 않는다.

## 3. 기본 앱에 없거나 약한 것 (플랫폼별)

### Takeaway
문서로 입증되는 빈틈은 좁다. **Google의 백업 의존, Apple의 GPS 의존과 유사 묶기 부재, 고급 AI의 신형 기기 제한** 정도다. 나머지는 가설이며 실기기 비교가 필요하다.

### Cited Findings (증거가 있는 약점)
- **iOS**: 지도 보기에는 GPS가 있는 사진만 나온다 [검증] — [Apple](https://support.apple.com/ko-kr/guide/iphone/iph390138909/ios). 여행 모음도 위치 데이터 기반이다 [검증] — [Apple](https://support.apple.com/ko-kr/guide/iphone/iph7cce5d7a2/ios)
- **iOS**: 자연어 설명 검색은 iPhone 15 Pro 이상에서만 된다 [검증] — [Apple](https://support.apple.com/ko-kr/guide/iphone/iph392d77d5f/ios)
- **Google 포토**: 유사 묶기와 문서 앨범은 백업된 사진만 대상이다 [검증] — [유사](https://support.google.com/photos/answer/14169846?hl=ko), [문서](https://support.google.com/photos/answer/14187361?hl=ko&co=GENIE.Platform%3DAndroid). 무료 용량은 계정당 15GB [검증] — [Google](https://support.google.com/photos/answer/6220791?hl=ko)
- **Google 포토**: 위치 정보가 없는 사진은 지도·위치 검색·여행 추억에서 빠질 수 있다 [검증] — [Google](https://support.google.com/photos/answer/9921876?hl=ko)
- **삼성**: 모음과 스크린샷 분석기는 S26의 신기능으로 소개된다 [검증] — [Samsung](https://www.samsung.com/us/support/answer/ANS10010350/). 스토리 자동 생성 끄기 옵션은 제거됐다고 담당자가 답했다(2023-02) [검증] — [Samsung 커뮤니티](https://community.samsung.com/kr/conversations/%EA%B0%A4%EB%9F%AD%EC%8B%9C-s/%EA%B0%A4%EB%9F%AC%EB%A6%AC-%EC%8A%A4%ED%86%A0%EB%A6%AC-%EC%9E%90%EB%8F%99%EC%83%9D%EC%84%B1-%EA%B8%B0%EB%8A%A5%EC%9D%84-%ED%95%B4%EC%A0%9C%ED%95%A0-%EC%88%9C-%EC%97%86%EC%9D%84%EA%B9%8C%EC%9A%94/r1_20994946)

### Inferences (의견: 남은 차별화 후보, 강한 순)
1. **GPS 없는 사진까지 넣은 여행·이벤트 앨범** [추정]. 시간 연속성으로 카톡 수신·GPS 꺼짐 사진을 편입하고 합치기·나누기를 제공한다. 기본 앱의 문서화된 약점을 겨냥하지만 그룹핑이 편집 기능을 이미 제공한다.
2. **한국 행정구역 계층 앨범**(시도 → 시군구 → 관광권) [추정]. Snap and Sort가 "국내 지역"을 이미 제공한다. 기본 앱의 국내 지명 품질은 [미확인].
3. **구형·보급형 갤럭시와 Apple Intelligence 미지원 아이폰** [추정]. 단 성능이 낮은 기기일수록 우리 분석도 느리다.
4. **iOS·Android 동일 경험** [추정]. 표 A의 앱은 확인된 범위에서 단일 플랫폼이 많지만, 폰을 하나만 쓰는 사용자에게는 구매 이유가 약하다.
5. **왜 묶였는지 보여주고 고칠 수 있는 자동화** [추정]. UX 차별화이며 복제하기 쉽다.

차별점이 **아닌** 것: 온디바이스, 무계정, 일회성 결제, 인물 묶기, 유사 묶기, AI 카테고리 분류. 모두 표 1·2에 선례가 있다.

### Gaps
- 위 1~3은 기본 앱의 실제 결과물과 비교해야 성립한다. 권장 시험: 같은 한국 사진 세트(GPS 누락 포함)를 iPhone, S26, 구형 갤럭시, Pino에 넣고 여행 경계와 누락률을 비교.

## 4. 수요와 지불 의사

### Takeaway
돈은 "정리된 앨범"이 아니라 **"저장공간 확보(삭제)"**에, 그리고 **iOS**에 몰려 있다. 삭제하지 않는 앱을 갤럭시 81% 시장에서 파는 것은 두 흐름을 모두 거스른다.

### Cited Findings
- 저장공간 청소 앱에 소비자가 한 달에 약 4천만 달러를 썼다(2025-06 기사, **Appfigures 추정치**). 매출의 95% 이상이 App Store에서 나왔고, 안드로이드는 관련 기능이 기본 내장이라 매출이 적다고 설명한다 [검증] — [Appfigures](https://appfigures.com/resources/insights/20250606/1-storage-cleaner-apps-is-a-multi-million-dollar-industry-no-ones-talking-about)
- 같은 기사: 약 1,500개 앱 중 월 1천 달러 이상 161개, 10만 달러 초과 42개, 100만 달러 초과 7개. "그룹"의 2024년 순매출 1억 9,700만 달러. 문맥상 상위 10개 앱의 합계로 읽히나 표현이 모호하다. 매출 대부분은 미국 [검증: 추정치임을 확인] — [Appfigures](https://appfigures.com/resources/insights/20250606/1-storage-cleaner-apps-is-a-multi-million-dollar-industry-no-ones-talking-about)
- 한국 iOS에서 Slidebox(24,516건)와 HashPhotos(11,244건)는 자국 평점 수가 미국보다 많다 [검증] — [kr](https://itunes.apple.com/lookup?id=984305203,685784609&country=kr), [us](https://itunes.apple.com/lookup?id=984305203,685784609&country=us)
- 한국의 가족·아기 앨범도 크다: [쑥쑥찰칵](https://apps.apple.com/kr/app/id1509183009) 18,367건, [FamilyAlbum](https://apps.apple.com/kr/app/id935672069) 18,326건, [Bebememo](https://apps.apple.com/kr/app/id1494276528) 16,664건 [검증].
- 일회성 가격 선례: Coral 2,900원, Queryable 7,700원, HashPhotos 평생 25,000원, Room On 평생 33,000원, Slidebox 평생 49,000원 이상 [검증, 표 A·B 링크].

### Inferences
- 한국에서 사진 정리 수요는 실재하나, 검증된 것은 수동 정리·청소·가족 공유이고 **자동 가상 앨범의 유료 수요는 증거가 없다** [추정].
- 일회성 결제라면 iOS 7,700~25,000원 구간이 선례와 맞는다. Android는 유료 전환 기대치를 낮게 잡아야 한다 [추정].
- 유사 그룹 화면에서 **사용자가 직접 고르고 OS 확인을 거치는 삭제**를 허용하면 지불 수요가 있는 영역에 닿는다. "앱이 스스로 삭제하지 않는다"는 원칙과 충돌하지 않는다 [추정].

### Gaps
- 한국만의 매출·유료 전환율 자료와 직접 경쟁 앱의 매출은 찾지 못했다 [미확인]. 평점 수는 사용자·매출의 대용치일 뿐이다.

## 5. 종합 판단: 차별화 여지가 남았는가

### Takeaway
**기능 목록으로는 남은 것이 거의 없다.** 품질(한국 여행·이벤트 경계, GPS 누락 처리)과 신뢰에서만 가능성이 있고, 이는 아직 입증되지 않았다. 판정 의견: **CONDITIONAL GO** [추정].

### Cited Findings
- 근거는 1~4절의 표와 링크.

### Inferences
- **진행 조건**: (a) 여행·이벤트 앨범이 삼성 갤러리와 Apple 사진보다 눈에 띄게 낫다는 블라인드 비교 결과, (b) 출시 전 결제 의향 검증(가격이 표시된 사전 등록 등). 둘 다 실패하면 중단하거나 방향을 바꾼다.
- **MVP 집중 제안**: 여섯 축을 모두 만들기보다 "여행·이벤트 자동 앨범 + 고치기"에 집중한다. 인물·AI 카테고리는 기본 앱이 가장 강해 투자 대비 효과가 낮다.
- **플랫폼 딜레마**: 사용자는 갤럭시에, 매출은 iOS에 있다. 어느 쪽을 1순위로 할지는 사용자가 결정해야 한다.
- **가장 큰 위협**: 삼성 '모음'이 구형 기기로 확대되는 경우. 확대 일정은 [미확인].

### Gaps
- 삼성 국내 기기 실측, 경쟁 앱 설치 비교, 한국 유료 수요 조사가 남아 있다.
