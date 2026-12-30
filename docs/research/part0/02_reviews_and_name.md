# 02. 사용자 리뷰·불만 및 이름·식별자 충돌 조사

- 조사일 2026-12-30. 태그: [검증]=출처를 직접 열어 확인, [추정]=추론, [미확인]=확인 못 함.
- **결론 요약**
  1. 가장 큰 이름 위험은 앱스토어가 아니라 상표다. 발음이 같은 **「아라서」가 제9·35·42류에 2026-09-10 출원되어 심사 중**이다.
  2. 스토어·패키지명·저장소·도메인에서는 동일 이름을 찾지 못했다.
  3. 한국 리뷰의 최대 불만은 "무료체험인 줄 알았는데 바로 결제"다.
  4. "자동 분류 + 온디바이스"는 더 이상 빈 시장이 아니다. 한국어 소형 앱이 2026년에 여럿 나왔다.

## A1. 사용자는 실제로 무엇을 불평하는가

### Takeaway
정리 앱은 결제·구독, 기본 앱(Google·Apple)은 사진 소실·삭제 실패·UI 개편 불만이 두드러진다. 오분류 불만은 적지만 삭제와 결합하면 피해가 크다.

### Cited Findings

**표본과 한계**
- [검증] App Store 고객 리뷰 RSS는 아직 작동한다. 예: [Slidebox kr](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json). 단, 빈 응답이 간헐적이었다(Google 포토 kr은 첫 시도 0건, 재시도 150건).
- [검증] 수집분은 총 2,079건이다(kr 1,168 / us 911, 최신순, 앱당 kr 최대 150·us 최대 100). 출처는 위와 같은 RSS이며 앱 ID만 다르다.

| 앱 (ID) | kr 건수(★1–2) | us 건수(★1–2) |
|---|---|---|
| Google 포토 (962194608) | 150 (60) | 100 (14) |
| Apple 사진 (1584215428) | 150 (78) | 50 (27) |
| Slidebox (984305203) | 150 (58) | 100 (32) |
| Swipewipe (1583884012) | 72 (49) | 100 (52) |
| Cleanup (1510944943) | 150 (67) | 100 (19) |
| CleanMyPhone (1277110040) | 111 (51) | 100 (28) |
| HashPhotos (685784609) | 150 (20) | 100 (27) |
| 사진청소기 (926090192) | 150 (61) | 100 (33) |
| AI Cleaner (6448330325) | 82 (54) | 50 (21) |
| Ente (1542026904) / Queryable (1661598353) | 0 / 0 | 79 (13) / 32 (4) |
| 그룹핑 (6835790904) | 3 (0) | 0 |

- **대표성 없음**: 앱은 임의로 골랐고, 최신순이며, 리뷰를 쓴 사람만 포함된다. 기간도 앱마다 다르다(Cleanup us 100건은 3일치, CleanMyPhone kr은 2018년부터).
- [추정] 아래는 ★1–2 리뷰의 키워드 일치 수다. 중복 집계되고 문맥을 구분하지 않으므로 순위 감각용으로만 쓴다.

| 주제 | kr (498건) | us (270건) |
|---|---|---|
| 결제·구독·환불 | 243 | 80 |
| 삭제·소실(삭제 실패, 앱 삭제 포함) | 89 | 76 |
| 앨범·중복·얼굴 등 분류 관련 단어 | 55 | 27 |
| 튕김·오류 | 49 | 26 |
| 속도 | 17 | 12 |
| iCloud·동기화 | 13 | 10 |
| 광고 | 13 | 37 |
| 개인정보 | 5 | 8 |
| 배터리·발열 | 3 | 0 |

**결제·구독** (Swipewipe kr은 ★1–2 49건 중 47건이 결제 관련 단어를 포함 [추정: 키워드 집계])
- [검증] "7일 무료체험이라면서 9900원 결제됨" — Swipewipe, kr, 2026-02-27, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=1583884012/sortBy=mostRecent/json)
- [검증] "다운받았다가 사용도 안하는데 세달동안 14만원 결제됨" — Cleanup, kr, 2025-09-25, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=1510944943/sortBy=mostRecent/json)
- [검증] "3일 무료 체험이래서 눌렀더니 55000결제됐는데 이거뭐예요" — 사진청소기, kr, 2025-09-12, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=926090192/sortBy=mostRecent/json)
- [검증] "2023년 제 돈 주고 구매한 프리미엄이 갑자기 없어지더니, 복구가 안 되는데" — Slidebox, kr, 2026-08-24, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json)
- [검증] "Ongoing subscriptions should only be for services that have ongoing costs" — HashPhotos, us, 2026-09-26, ★2 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=685784609/sortBy=mostRecent/json)

**잘못된 삭제·소실**
- [검증] "사진 정리하려다 예전 사진 2년치가 다 삭제되어 버렸습니다" — Cleanup, kr, 2026-09-04, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=1510944943/sortBy=mostRecent/json)
- [검증] "this app deleted multiple years of photos that i will never get back just bc they had “similar” backgrounds" — CleanMyPhone, us, 2026-08-24, ★1 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1277110040/sortBy=mostRecent/json)
- [검증] "갤러리 사진까지 다 지워지고 심지어 갤러리에도 없고 구글포토에도 없는 사진들도 있음" — Google 포토, kr, 2026-05-09, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=962194608/sortBy=mostRecent/json)

**삭제 실패·작업 유실** (정리했는데 원본 앱에 반영되지 않음)
- [검증] "진짜 열심히 사진 삭제하고 정리한다음 사진첩 가보니까 그대로 남아있음" — Cleanup, kr, 2025-02-17, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=3/id=1510944943/sortBy=mostRecent/json)
- [검증] "제가 그동한 앨범 정리한 기록이 초기화됐어요" — Slidebox, kr, 2026-09-14, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json)
- [검증] "The app crashes constantly and loses your work" — CleanMyPhone, us, 2026-12-01, ★2 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1277110040/sortBy=mostRecent/json)

**잘못된 묶음·인물**
- [검증] "양식이 유사한 것이지 내용은 전혀 다른 영수증들이라서 절대 삭제하면 안되는 사진들입니다" — Cleanup, kr, 2025-09-06, ★3 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=1510944943/sortBy=mostRecent/json)
- [검증] "한 번 그 사람이라고 인식된 사람이 자꾸 포함되는데 사진 여러장을 힌 번에 얼굴 수정 되게 해주세요" — Google 포토, kr, 2026-09-17, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/id=962194608/page=1/sortBy=mostRecent/json)
- [검증] "중복사진이 있어도 자꾸 중복사진이 없다고 뜨고" — HashPhotos, kr, 2026-11-05, ★4 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=685784609/sortBy=mostRecent/json)
- [검증] 삼성 갤러리: "엊데이트 후에 갤러리에서 인물자동분류가 안돼요. 기다려보라해서 기다렸는데 3주가 지나도 안되고" (2025-05-19). 담당자는 분석이 "충전 중+ screen off 상태 유지"에서 백그라운드로 돈다고 답했다 — [삼성 커뮤니티](https://community.samsung.com/kr/conversations/%EA%B0%A4%EB%9F%AD%EC%8B%9C-s/one-ui7-%EC%97%85%EB%8D%B0%EC%9D%B4%ED%8A%B8-%ED%9B%84-%EA%B0%A4%EB%9F%AC%EB%A6%AC/r1_33241842)

**속도·튕김·발열**
- [검증] "5만원 돈값은 못함. 갤러리 정리가 시급해서 결제해봤는데 이렇게 버벅거릴 일인가" — Slidebox, kr, 2026-07-24, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json)
- [검증] "쓸라하면 꺼지고..엄청난 발열 동반 환불 요청 했으나 거절당했네요" — Cleanup, kr, 2026-07-30, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=1510944943/sortBy=mostRecent/json)
- [검증] "The application keeps crashing during indexing" — Queryable, us, 2026-01-05, ★1 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1661598353/sortBy=mostRecent/json)

**개인정보·전체 접근 요구**
- [검증] "일부 사진 접근 하고싶어도 안됨 무조건 전체접근 승인해야 사진이 보임" — Google 포토, kr, 2026-07-08, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/id=962194608/page=1/sortBy=mostRecent/json)
- [검증] "Photos may be uploaded to company servers...WHY?" — Slidebox, us, 2026-07-02, ★1 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json)

**iCloud**
- [검증] "툭하면 시스템 최적화에 배터리 없어서 !!! 맨날 수동으로 동기화를 해야 되냐고요" — Apple 사진, kr, 2025-03-28, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=1584215428/sortBy=mostRecent/json)

**UI 개편·날짜 구분 상실**
- [검증] "월별 구별도 안되니까 정리를 어디서부터 해야할지 모르겠고" — Google 포토, kr, 2026-02-21, ★1 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=962194608/sortBy=mostRecent/json)
- [검증] "사진이나 동영상들이 분류가 안 된 채 너무 많아져서 감히 손을 대기가(정리하기가) 복잡하고 어려워요" — Apple 사진, kr, 2026-01-03, ★3 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=1584215428/sortBy=mostRecent/json)
- [검증] "cluttered with system-generated stuff I never asked for" — Apple 사진, us, 2026-12-16, ★1 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1584215428/sortBy=mostRecent/json)

### Inferences
- [추정] 무료체험 결제 불만은 한국에서 신뢰를 깨는 핵심 요인이다. 주간 구독과 체험 자동전환을 피하고 일회성 구매를 우선 검토할 근거가 된다. 평생구매도 "구매 복원 실패"와 업데이트 불만을 낳으므로 복원 기능은 필수다.
- [추정] "정리"를 삭제와 분리하고 원본을 건드리지 않는 설계는 위 소실 불만과 직접 맞물린다. 유사 그룹은 영수증·문서를 별도로 다뤄야 한다.
- [추정] 자동 앨범도 과하면 반감을 산다. 섹션을 끄고 숨기는 기능과 뚜렷한 날짜 구분이 필요하다.
- [추정] 전체 접근 요구 자체가 불만이므로 "선택한 사진만" 권한에서도 앱이 동작해야 한다.

### Gaps
- [미확인] Google Play 리뷰 본문은 페이지에서 추출하지 못했다. Android 불만은 과소 반영되었다.
- [미확인] Reddit·국내 블로그 후기는 검색에 잡히지 않아 인용하지 않았다. Gemini Photos는 kr 검색에 나오지 않아 제외했다.
- [미확인] 리뷰의 사실 여부(실제 앱 결함인지 사용자 착오인지)는 확인할 수 없다.

## A2. 칭찬과 채워지지 않은 요구

### Takeaway
칭찬은 단순함, 일회성 구매, 오프라인·프라이버시에 모인다. "아무도 못 하는 기능"보다 "기존 기능의 신뢰성·교정 편의"에 빈틈이 있다.

### Cited Findings
**칭찬**
- [검증] "구독 아니고 일회성 구매인 점도 이 앱을 선택한 큰 이유입니다" — Slidebox, kr, 2025-11-12, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=984305203/sortBy=mostRecent/json)
- [검증] "몇분만에 중복사진 다 말아줍니다" — HashPhotos, kr, 2025-09-17, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=685784609/sortBy=mostRecent/json)
- [검증] "I also appreciate the offline design. Thank you for caring about our privacy." — Queryable, us, 2023-02-12, ★4 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1661598353/sortBy=mostRecent/json)
- [검증] "Machine learning runs locally on your device" — Ente, us, 2026-12-01, ★5 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1542026904/sortBy=mostRecent/json)
- [검증] "분류를너무잘해줘서 정리하기 편합니다" — 그룹핑, kr, 2026-11-24, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/id=6835790904/page=1/sortBy=mostRecent/json)

**요구**
- [검증] "중복 사진 삭제는 별도 앱을 이용해야 하는 게 번거롭네요" — Slidebox, kr, 2025-11-12, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=2/id=984305203/sortBy=mostRecent/json)
- [검증] "정리된것, 안된것 구분하는 의미가 없어졌네요" — Slidebox, kr, 2026-12-22, ★5 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=1/id=984305203/sortBy=mostRecent/json)
- [검증] "I would love a way to manually be able to tag my dog in a picture" — Ente, us, 2026-07-01, ★4 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1542026904/sortBy=mostRecent/json)
- [검증] "when Ente believes a photo to be of person X and it is incorrect, to tell it so from the photo view" — Ente, us, 2025-06-06, ★5 [RSS](https://itunes.apple.com/us/rss/customerreviews/page=2/id=1542026904/sortBy=mostRecent/json)
- [검증] "어느 앨범에 추가 해놓은 상태인지도 떴으면 좋겠어요" — Google 포토, kr, 2025-09-18, ★4 [RSS](https://itunes.apple.com/kr/rss/customerreviews/page=3/id=962194608/sortBy=mostRecent/json)

**이미 이 자리를 노리는 한국어 앱** (모두 kr 스토어 설명 기준, 성능은 미검증)
- [검증] **그룹핑**(2026-11-23 출시): "쌓여가는 사진, 알아서 그룹핑", 시간·장소 자동 묶음, 스크린샷 분리 — [App Store](https://apps.apple.com/kr/app/id6835790904)
- [검증] **ClassiPic - AI 사진 자동 분류**(2026-05-18): "100% 온디바이스", 인터넷 없이 동작, 유사 사진 묶기, iPhone 전용, 평점 0건 — [App Store](https://apps.apple.com/kr/app/id6769269007)
- [검증] **모리 Mori**(2026-09-23): "AI가 알아서!" 보관함 분류. 단 축소본을 보내 OpenAI API로 분석한다 — [App Store](https://apps.apple.com/kr/app/id6807414470)
- [검증] **HeyPick**(2026-12-01): "태그는 알아서 붙는 사진첩" — [App Store](https://apps.apple.com/kr/app/id6840805213)
- [검증] **포토리**(2026-11-16): 날짜·위치로 여행별 자동 정리와 공유 — [App Store](https://apps.apple.com/kr/app/id6835330681)

### Inferences
- [추정] 상대적 빈틈: ① 얼굴·그룹 오류의 일괄 교정, ② 정리 진행 상태의 영구 보존, ③ 한 앱에서 분류와 중복 그룹을 함께 처리, ④ 서버 없음 + iOS·Android 동시 지원, ⑤ 정직한 결제.
- [추정] "온디바이스 자동 분류" 문구만으로는 ClassiPic과 구별되지 않는다. 정확도·교정·대용량 안정성으로 입증해야 한다.
- [추정] 경쟁 소형 앱의 평점이 0~6건이라 수요가 검증됐다고 볼 수도 없다.

### Gaps
- [미확인] 위 경쟁 앱의 실제 정확도·속도·다운로드 수.

## B1. 스토어의 동일·유사 이름

### Takeaway
"알아서앨범"·"Araseo"와 같은 이름의 앱은 찾지 못했다. 그러나 "알아서 + 명사"는 흔한 작명 방식이다.

### Cited Findings
- [검증] iTunes Search API kr·us에서 알아서앨범/알아서 앨범/Araseo/Araseo Album을 검색했으나 같은 이름은 없었다. Araseo·Araseo Album은 kr 0건, us는 무관한 앱만 나왔다 — [kr 질의](https://itunes.apple.com/search?term=%EC%95%8C%EC%95%84%EC%84%9C%EC%95%A8%EB%B2%94&country=kr&entity=software), [us 질의](https://itunes.apple.com/search?term=Araseo&country=us&entity=software)
- [검증] App Store kr의 "알아서" 계열: 한국투자 알아서, 알아서Farm, 알아서핏, 알아서 쏘겠지, 알뜰비서 - 알아서 적는 가계부, 착착 - 알아서 정리되는 메모 — [질의](https://itunes.apple.com/search?term=%EC%95%8C%EC%95%84%EC%84%9C&country=kr&entity=software)
- [검증] Google Play(ko/KR) "알아서" 결과: 알아서 가계부(서로 다른 앱 2개), 알아서Farm, 알아서정산, 알아서핏, 한국투자 알아서 — [검색](https://play.google.com/store/search?q=%EC%95%8C%EC%95%84%EC%84%9C&c=apps&hl=ko&gl=KR)
- [검증] Google Play "알아서앨범" 첫 화면 결과 10개에 같은 이름은 없었다(FamilyAlbum, POCAALBUM, 일반 갤러리 앱 등) — [검색](https://play.google.com/store/search?q=%EC%95%8C%EC%95%84%EC%84%9C%EC%95%A8%EB%B2%94&c=apps&hl=ko&gl=KR)

### Inferences
- [추정] 스토어 제목 뒷부분 "AI 자동 사진 정리"는 "ClassiPic - AI 사진 자동 분류", "그룹핑 - 사진 정리, 앨범 관리, 자동 분류, 사진첩"과 거의 겹친다. 식별은 앞의 "알아서앨범"이 맡아야 한다.

### Gaps
- 검색 결과는 순위가 매겨진 일부다. 다른 국가 전용 앱, 미출시·예약 이름은 보이지 않는다. 최종 확인은 App Store Connect에서 이름을 등록할 때 된다 [추정].

## B2. 식별자 (패키지·번들·GitHub·도메인)

### Takeaway
확인한 식별자는 모두 비어 있는 것으로 보인다. 다만 음성 결과는 "사용 가능"의 증명이 아니다.

### Cited Findings

| 대상 | 결과 | 음성 결과가 증명하지 못하는 것 [추정] |
|---|---|---|
| Google Play `com.araseoalbum.app` | [검증] HTTP 404 (대조군 Google 포토는 200) — [URL](https://play.google.com/store/apps/details?id=com.araseoalbum.app) | 초안·내부 테스트·삭제된 앱이 이름을 이미 점유했을 가능성 |
| iTunes lookup bundleId | [검증] kr·us 모두 resultCount 0 (대조군 Google 포토는 1) — [URL](https://itunes.apple.com/lookup?bundleId=com.araseoalbum.app&country=kr) | 다른 개발자 계정이 번들 ID만 등록했거나 미출시인 경우 |
| GitHub 저장소 | [검증] 공개 저장소 araseo_album·araseo-album·araseoalbum 0건 — [API](https://api.github.com/search/repositories?q=araseo_album+in:name) | 비공개 저장소. 저장소명은 계정별로만 고유하므로 충돌해도 실무 장애는 없음 |
| araseoalbum.com | [검증] Verisign RDAP 404 (대조군 google.com 200) — [RDAP](https://rdap.verisign.com/com/v1/domain/araseoalbum.com) | 프리미엄·예약 도메인 여부, 조회 이후의 선점 |
| araseoalbum.app | [검증] RDAP 404 — [RDAP](https://pubapi.registry.google/rdap/domain/araseoalbum.app) | 위와 같음 |

- [검증] Play 패키지명은 "unique and permanent"이며 삭제·재사용할 수 없다 — [Play Console 도움말](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en)
- [검증] Apple 번들 ID는 빌드를 업로드한 뒤 바꿀 수 없다 — [App Store Connect](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information)
- [검증] **araseo.com은 2010년에 등록되어 2028-04까지 유효**하다 — [RDAP](https://rdap.verisign.com/com/v1/domain/araseo.com). GitHub에는 "araseo"가 이름에 든 공개 저장소가 12개 있다 — [API](https://api.github.com/search/repositories?q=araseo+in:name)

### Inferences
- [추정] 패키지명은 바꿀 수 없으므로 상표 판단이 끝난 뒤 첫 빌드를 올리는 순서가 안전하다.

### Gaps
- [미확인] araseo.com의 실제 사용 내용(HTTPS 접속 실패).

## B3. 한국 상표 (KIPRIS)

### Takeaway
KIPRIS 조회에 성공했다. "알아서앨범"은 0건이지만, **발음이 같은 「아라서」의 소프트웨어 출원**이 선행 위험이고, "알아서" 단독은 식별력이 약하다.

### Cited Findings
KIPRIS 공개 검색 화면이 쓰는 검색 요청으로 조회했다. 개별 결과의 고정 URL이 없어 [KIPRIS](https://www.kipris.or.kr)에서 출원번호로 재확인해야 한다.
- [검증] "알아서앨범", "아라서앨범", "araseoalbum" 모두 결과 없음 — [KIPRIS](https://www.kipris.or.kr/khome/search/searchResult.do?tab=trademark). 무의미한 문자열과 같은 "결과 없음" 코드였고, 대조군 "삼성전자"는 정상 조회됐다.
- [검증] **「아라서」 3건, 2026-09-10 출원, 상태 "출원"(심사 전·중)** — [KIPRIS](https://www.kipris.or.kr)
  - 제9류 4020260190974: "내려받기 가능한 소프트웨어", 데이터베이스·개인정보 관리용 소프트웨어 등, 유사군 G390802
  - 제35류 4020260190975
  - 제42류 4020260190976: 소프트웨어 개발·서비스형 플랫폼업 등, 유사군 G390802·S123301
- [검증] 「아라서큐 (ARASO-Q)」 제9류 등록(4020220084646), 문서인식 AI 소프트웨어 — [KIPRIS](https://www.kipris.or.kr)
- [검증] 「알아서」 단독 출원 8건은 **모두 거절**됐다(1997년 6건, 2015년 2건, 식품·주류·생활용품 등). 「인공지능알아서」(제11류, 2022)와 「알아서주는집」(제43류, 2020)도 거절됐다 — [KIPRIS](https://www.kipris.or.kr)
- [검증] 「네시구분 알아서 해주세요」는 제9류로 등록됐고(4020200030562) 지정상품에 "내려받기 가능한 전자앨범"이 있다 — [KIPRIS](https://www.kipris.or.kr)
- [검증] "○○앨범"의 제9류 결과는 갈린다. 등록: 페어 앨범, 뮤빗앨범, 가족앨범, 국민앨범(U+). 거절: 메타 앨범, 이앨범, 생애앨범 — [KIPRIS](https://www.kipris.or.kr)
- [검증] 상표법 제33조 제1항 제3호는 품질·효능·용도 등을 보통으로 표시한 표장"만으로 된" 상표, 제7호는 누구의 상품인지 식별할 수 없는 상표를 배제한다. 제2항은 사용으로 식별력을 얻은 예외를 둔다 — [제33조](https://casenote.kr/%EB%B2%95%EB%A0%B9/%EC%83%81%ED%91%9C%EB%B2%95/%EC%A0%9C33%EC%A1%B0)
- [검증] 한 실무 안내는 앱을 제9류(다운로드 소프트웨어)와 제42류(비다운로드 제공·플랫폼)에 함께 출원하도록 권한다 — [헬프미](https://www.help-me.kr/blog/article/mobile-app-trademark-registration-guide/)

### Inferences
- [추정] "알아서"는 표준 발음이 [아라서]라서 「아라서」와 호칭이 같다. "앨범"은 사진 앱에서 식별력이 약해 "알아서" 부분만 떼어 비교될 수 있다. 「아라서」가 등록되면 제9류 출원 거절이나 사용 분쟁의 근거가 될 수 있다. 반대로 관념 차이나 전체 관찰로 비유사 판단을 받을 여지도 있어 **결과는 단정할 수 없다**.
- [추정] "알아서앨범"은 "알아서 해주는 앨범"으로 읽혀 제3호·제7호 거절 위험이 있다. 거절되면 독점권이 약하고 남의 유사 명칭도 막기 어렵다. 로고 결합 출원은 등록 가능성을 높일 수 있으나 글자 자체의 보호는 약하다.
- [추정] 서버 없는 앱이라 제9류가 핵심이고 제42류는 방어용이다.

### Gaps
- [미확인] 위 거절 건의 구체적 사유(식별력 부족인지 선행상표인지). 유사 판단은 법률 판단이며 이 조사는 검색일 뿐이다.
- 출원 직후 건은 공개까지 시차가 있을 수 있다 [추정].
- **사용자가 직접 할 일** (kipris.or.kr > 상표 > 상세검색, 행정상태 "전체"):
  1. 출원번호 4020260190974 / 190975 / 190976의 심사 진행 상태
  2. 상표명칭: 알아서앨범, 알아서, 아라서, 어라서, ARASEO, ARASO, ALASEO, 알아서 사진
  3. 류 9·42(보조로 35·40), 유사군 G390802·S123301, 전자앨범은 G5206·G520101 계열
  4. 거절 건의 의견제출통지서 열람(1997·2015·2020·2022년 건)
  5. 변리사에게 "「아라서」와의 유사 여부"와 "제33조 식별력" 두 가지를 질의

## B4. 스토어 제목 정책 검토

### Takeaway
제안한 제목은 두 스토어의 글자 수를 통과하며 "AI" 금지 규정도 찾지 못했다. 다만 Apple은 일반 용어 이름을 피하라고 권한다.

### Cited Findings
- [검증] App Store 이름은 2~30자, 부제는 30자 이하다 — [App Store Connect](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information)
- [검증] Google Play 제목은 "30 characters or less" — [메타데이터 정책](https://support.google.com/googleplay/android-developer/answer/9898842?hl=en). 한도는 전각·반각 문자에 똑같이 적용된다 — [Play Console](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en)
- "알아서앨범 - AI 자동 사진 정리"는 공백 포함 **19자**(직접 계산), "알아서앨범"은 5자다. 둘 다 통과한다.
- [검증] Apple 2.3.7: 상표·인기 앱 이름·가격·무관한 문구를 메타데이터에 채워 넣지 말 것. 부제에는 "unverifiable product claims" 금지. 2.3.1은 실제로 제공하지 않는 기능의 홍보를 금지한다 — [심사 지침](https://developer.apple.com/app-store/review/guidelines/)
- [검증] Apple 권고: "Avoid names that use generic terms or are too similar to existing app names." 가치 설명은 이름보다 부제에 쓰라고 한다 — [제품 페이지 안내](https://developer.apple.com/app-store/product-page/)
- [검증] Play는 제목의 이모지, 순위·성과 표현, 반복되거나 무관한 키워드를 제한한다. 해당 페이지에 "AI" 언급은 없다 — [메타데이터 정책](https://support.google.com/googleplay/android-developer/answer/9898842?hl=en)

### Inferences
- [추정] 온디바이스 모델로 실제 분류하면 "AI"는 사실에 맞는 표현이다. 날짜·위치 규칙만 있는 초기 버전에 "AI"를 쓰면 2.3.1의 과장 문제가 생길 수 있다.
- [추정] iOS는 이름 "알아서앨범" + 부제 "AI 자동 사진 정리"(11자)로 나누고, Android는 전체 제목을 쓰는 편이 권고에 더 맞는다.

### Gaps
- 심사 지침은 5.2 앞부분까지만 확인했다. 그 뒤의 AI 명칭 관련 조항 유무는 [미확인]이다.
- **판정 제안: 이름은 CONDITIONAL GO.** 「아라서」 출원에 대한 변리사 의견을 받기 전에는 번들 ID 업로드, 도메인 구매, 브랜드 디자인을 확정하지 않는 것이 좋다 [추정].
