# 사진 라이브러리 접근 및 플랫폼 제약 (조사일 2026-12-30)

태그: **[검증]** 원문을 열어 확인 / **[추정]** 근거로부터의 추론 / **[미확인]** 원문 확인 실패 또는 자료 없음. 실기기 측정은 하지 않았다.

**기준 버전**
- iOS 27.3.1이 최신 정식판(2026-12-21), 27.4는 베타 — [검증] [Apple Releases](https://developer.apple.com/news/releases/)
- Android 17(API 37) 계열이 현행, Android 18은 Beta 2 — [검증] [Android 18](https://developer.android.com/about/versions/18), [Android 17 변경](https://developer.android.com/about/versions/17/behavior-changes-all)
- 제출 요건: Google Play 신규 앱·업데이트는 target API 36 이상 — [검증] [Play target API](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en). App Store는 Xcode 26 / iOS 26 SDK 이상 — [검증] [Apple 요건](https://developer.apple.com/support/upcoming-requirements/)

## 1. Flutter 패키지

### Takeaway
기본 조합(photo_manager + drift + riverpod + go_router)은 모두 유지보수 중이고 상업적 이용이 가능한 라이선스다. 다만 photo_manager만으로는 증분 동기화와 "iCloud 다운로드 없는 분석"을 할 수 없으므로 **얇은 자체 네이티브 플러그인(Swift/Kotlin)이 필요하다.**

### Cited Findings

버전·날짜·라이선스·SDK 제약은 pub.dev API에서 직접 조회했다 [검증].

| 패키지 | 버전 / 게시일 | 라이선스 | 최소 SDK | 판단 |
|---|---|---|---|---|
| [photo_manager](https://pub.dev/api/packages/photo_manager) | 3.13.0 / 2026-12-29 | Apache-2.0 | Flutter 2.2, Dart 2.13 | 채택 |
| [photo_manager_image_provider](https://pub.dev/api/packages/photo_manager_image_provider) | 2.2.0 / **2024-10-08** | Apache-2.0 | Flutter 3.14 | UI 그리드용. 2년 넘게 미갱신 |
| [permission_handler](https://pub.dev/api/packages/permission_handler) | 13.1.1 / 2026-12-07 | MIT | **Flutter 3.44, Dart 3.12** | 사진 권한에는 불필요 |
| [drift](https://pub.dev/api/packages/drift) | 2.36.0 / 2026-12-09 | MIT | Dart 3.10 | 채택 |
| [drift_flutter](https://pub.dev/api/packages/drift_flutter) | 0.3.1 / 2026-07-11 | MIT | Dart 3.10 | 채택 |
| [sqlite3](https://pub.dev/api/packages/sqlite3) | 3.9.4 / 2026-12-23 | MIT | Dart 3.10 | drift가 의존 |
| [sqlite3_flutter_libs](https://pub.dev/api/packages/sqlite3_flutter_libs) | **0.6.0+eol** / 2026-02-15 | MIT | Dart 3.10 | **추가 금지(폐기)** |
| [flutter_riverpod](https://pub.dev/api/packages/flutter_riverpod) | 3.5.0 / 2026-11-06 | MIT | Dart 3.12 | 채택 |
| [go_router](https://pub.dev/api/packages/go_router) | 18.2.1 / 2026-12-14 | BSD-3 | **Flutter 3.44, Dart 3.12** | 채택 |
| [workmanager](https://pub.dev/api/packages/workmanager) | 0.10.11 / 2026-12-23 | MIT | **Flutter 3.44** | MVP 이후 선택 |

**sqlite3 패키징**
- sqlite3 3.x는 Dart hooks로 SQLite를 직접 번들하므로 별도 의존성·빌드 설정이 없다 — [검증] [README](https://raw.githubusercontent.com/simolus3/sqlite3.dart/main/sqlite3/README.md)
- `sqlite3_flutter_libs`는 0.6.0부터 아무 일도 하지 않으며 3.x 채택 후 제거하라고 안내한다 — [검증] [pub.dev](https://pub.dev/packages/sqlite3_flutter_libs)
- 기본 바이너리에 FTS5·RTREE가 포함된다. SQLCipher / SQLite3MultipleCiphers도 선택할 수 있으나 라이선스가 다르다 — [검증] [hook 문서](https://raw.githubusercontent.com/simolus3/sqlite3.dart/main/sqlite3/doc/hook.md)

**photo_manager: 확인된 한계**
- 썸네일 요청(`fetchThumb`)에서 `setNetworkAccessAllowed:YES`가 **하드코딩**되어 있다. iCloud 전용 사진을 분석하면 다운로드가 발생할 수 있다 — [검증] [PMManager.m](https://github.com/fluttercandies/flutter_photo_manager/blob/main/darwin/photo_manager/Sources/photo_manager/core/PMManager.m)
- 소스 전체 검색에서 `fetchPersistentChanges`, `includeAllBurstAssets`, `burstIdentifier`(iOS), `MediaStore.getGeneration/getVersion`(Android) 호출이 없다 — [검증] [저장소](https://github.com/fluttercandies/flutter_photo_manager)
- 단, Android 필터용 컬럼 상수로 `generation_added/modified`는 제공한다 — [검증] [custom_columns.dart](https://github.com/fluttercandies/flutter_photo_manager/blob/main/lib/src/filter/custom/custom_columns.dart)
- Android EXIF는 `setRequireOriginal()`을 사용해 읽는다 — [검증] [AndroidQDBUtils.kt](https://github.com/fluttercandies/flutter_photo_manager/blob/main/android/src/main/kotlin/com/fluttercandies/photo_manager/core/utils/AndroidQDBUtils.kt)
- 3.12.0에서 App Store 거절 원인이던 private selector(`PHAsset.filename`) 참조를 제거했다. 3.13.0은 썸네일 동시 요청 시 iOS 크래시(#1461)를 고치고, Android 목록 조회를 빠르게 하는 `checkIfExists=false`를 추가했다. **3.13.0 이상을 써야 한다** — [검증] [CHANGELOG](https://raw.githubusercontent.com/fluttercandies/flutter_photo_manager/main/CHANGELOG.md)

**관련 이슈** (사용자 보고이며 독립 재현된 것은 아님)
- [#1253](https://github.com/fluttercandies/flutter_photo_manager/issues/1253) 열림: 5만 장 초과 iOS 라이브러리에서 로딩에 최대 수 분이 걸리거나 실패 — [검증]
- [#1378](https://github.com/fluttercandies/flutter_photo_manager/issues/1378) 열림: 약 10만 장 기기에서 약 1시간 썸네일 생성 후 앱 저장공간이 15~20GB 증가 — [검증]
- [#1448](https://github.com/fluttercandies/flutter_photo_manager/issues/1448) 열림: 썸네일마다 JPEG 재인코딩 → 채널 복사 → Flutter 재디코딩이 일어나고, 보낸 요청은 취소 불가 — [검증]
- [#1306](https://github.com/fluttercandies/flutter_photo_manager/issues/1306), [#1446](https://github.com/fluttercandies/flutter_photo_manager/issues/1446) 열림: iCloud 건너뛰기용 `isLocallyAvailable`이 느림, 약한 네트워크에서 로컬 사진도 지연 — [검증]
- [#1267](https://github.com/fluttercandies/flutter_photo_manager/issues/1267) 열림: Android 제한 접근 선택 후 권한창이 다시 표시됨 — [검증]
- [#1297](https://github.com/fluttercandies/flutter_photo_manager/issues/1297) 닫힘: READ_MEDIA_IMAGES로 Play 거절 — [검증]. 플러그인은 READ_MEDIA_*를 자동 선언하지 않으므로 선언 책임은 앱에 있다 — [검증] [#1401](https://github.com/fluttercandies/flutter_photo_manager/issues/1401)

**permission_handler**
- 13.0부터 compileSdk 37이 필요하고 — [검증] [changelog](https://pub.dev/packages/permission_handler/changelog), Android `status`는 더 이상 `permanentlyDenied`를 반환하지 않는다(`request()` 결과로만 판별) — [검증] [android changelog](https://pub.dev/packages/permission_handler_android/changelog)

**workmanager**
- iOS `BGContinuedProcessingTask`를 지원하지만(0.9.3+), **Dart에서 진행률을 전달하지 못해 정체된 작업으로 보여 만료될 수 있다**고 문서가 밝힌다. iOS 14 이상 필요 — [검증] [quickstart](https://raw.githubusercontent.com/fluttercommunity/flutter_workmanager/main/docs/quickstart.mdx)
- Android 16에서 작업이 멈추거나 실패하는 버그 수정이 2026년 하반기에 이어졌다(0.10.8~0.10.10) — [검증] [changelog](https://pub.dev/packages/workmanager/changelog)

### Inferences
- [추정] 사진 권한은 photo_manager의 자체 권한 API로 충분하다. permission_handler를 빼면 의존성과 상태 불일치가 줄어든다.
- [추정] 분석 파이프라인은 네이티브에서 "디코딩 → 축소 → 추론"까지 끝내고 결과만 Dart로 넘겨야 한다. photo_manager 썸네일 API를 10만 번 부르는 설계는 피한다.
- [추정] Flutter 3.44 이상을 프로젝트 최소 버전으로 고정하는 것이 현실적이다.

### Gaps
- [미확인] 10만 장에서 photo_manager 3.13.0의 실제 목록 조회 시간. 위 수치는 구버전 사용자 보고다.
- [미확인] sqlite3 hooks 방식의 앱 용량 증가분.

## 2. iOS PhotoKit

### Takeaway
전체 접근 권한이 있으면 메타데이터 색인, 증분 변경 추적, 앨범 생성이 공식 API로 가능하다. Limited 상태에서는 **사용자 앨범 생성·조회가 불가능**하며, Apple의 인물·여행 결과를 읽는 공개 API는 찾지 못했다.

### Cited Findings

**권한**
- 상태는 notDetermined / restricted / denied / authorized / limited — [검증] [PHAuthorizationStatus](https://developer.apple.com/documentation/photos/phauthorizationstatus)
- 다음은 모두 [검증] [Apple 개인정보 가이드](https://developer.apple.com/documentation/photokit/delivering-an-enhanced-privacy-experience-in-your-photos-app):
  - Limited 앱은 선택된 자산만 접근하고 **사용자 앨범을 만들거나 가져올 수 없다**.
  - 앱 생명주기당 한 번 선택 갱신창이 자동 표시된다. Info.plist로 억제하고 `presentLimitedLibraryPicker`로 직접 띄우는 방식을 권장한다. 키는 `PHPhotoLibraryPreventAutomaticLimitedAccessAlert` — [검증] [photo_manager README](https://github.com/fluttercandies/flutter_photo_manager#readme)
  - 인자 없는 구형 `authorizationStatus()` / `requestAuthorization(_:)`는 Limited를 authorized로 반환하므로 쓰면 안 된다.
- App Review 5.1.1(iii)은 핵심 기능에 필요한 접근만 요청하고 가능하면 picker를 쓰라고 한다. (iv)는 동의하지 않은 사용자에게 가능한 한 대안을 제공하라고 한다 — [검증] [Guidelines](https://developer.apple.com/app-store/review/guidelines/)

**증분 동기화 (iOS 16+)**
- 토큰을 저장했다가 `fetchPersistentChanges(since:)`로 앱이 꺼져 있던 동안의 추가·수정·삭제 localIdentifier를 얻는다. 토큰은 **기기 로컬**이고, Limited에서는 선택된 자산의 변경만 나온다 — [검증] [WWDC22 10132](https://developer.apple.com/videos/play/wwdc2022/10132/)
- 전체 재대조가 필요한 오류는 두 가지다: [`persistentChangeTokenExpired`](https://developer.apple.com/documentation/photos/phphotoserror-swift.struct/persistentchangetokenexpired)(이력 만료), [`persistentChangeDetailsUnavailable`](https://developer.apple.com/documentation/photos/phphotoserror-swift.struct/persistentchangedetailsunavailable)(상세 없음, 현재 상태로 판단) — [검증]

**식별자**
- `localIdentifier`는 객체를 지속적으로 식별하는 문자열 — [검증] [문서](https://developer.apple.com/documentation/photos/phobject/localidentifier). 단 해당 기기에서만 유효하다. `PHCloudIdentifier`(iOS 15+)는 iCloud 동기화 기기 간 공통이지만 매핑 비용이 커서 드물게 조회하라고 한다 — [검증] [PHCloudIdentifier](https://developer.apple.com/documentation/photos/phcloudidentifier)

**iCloud 전용 사진**
- `PHAsset`은 메타데이터만 담으며 원본은 기기에 없을 수 있다 — [검증] [PHAsset](https://developer.apple.com/documentation/photos/phasset)
- `isNetworkAccessAllowed` 기본값은 false다. 이때 이미지가 로컬에 없으면 `PHImageResultIsInCloudKey`로 알려준다 — [검증] [문서](https://developer.apple.com/documentation/photos/phimagerequestoptions/isnetworkaccessallowed). 이 키가 true면 이미지는 제공되지 않은 것이다 — [검증] [문서](https://developer.apple.com/documentation/photos/phimageresultisincloudkey)
- 저품질 대체 이미지는 `PHImageResultIsDegradedKey`로 구분한다 — [검증] [문서](https://developer.apple.com/documentation/photos/phimageresultisdegradedkey)

**자산 종류**
- 스크린샷·Live Photo·파노라마·HDR·심도 등은 `mediaSubtypes`로 구분 — [검증] [PHAssetMediaSubtype](https://developer.apple.com/documentation/photos/phassetmediasubtype). RAW·버스트·셀피·스크린샷은 스마트 앨범 subtype도 있다 — [검증] [PHAssetCollectionSubtype](https://developer.apple.com/documentation/photos/phassetcollectionsubtype)
- 따라서 **iOS의 스크린샷·셀카 분류에는 AI가 필요 없다** — [추정]. 셀피 앨범의 정의는 "전면 카메라로 촬영" — [검증] [문서](https://developer.apple.com/documentation/photos/phassetcollectionsubtype/smartalbumselfportraits)
- 버스트는 기본적으로 대표 사진과 사용자 선택본만 반환된다. 전부 받으려면 `includeAllBurstAssets=true` — [검증] [문서](https://developer.apple.com/documentation/photos/phfetchoptions/includeallburstassets)
- HEIC 원본은 Flutter에서 플랫폼별로 완전히 지원되지 않는다고 플러그인이 안내한다 — [검증] [README](https://github.com/fluttercandies/flutter_photo_manager#readme)
- `addedDate`(iOS 26+)는 라이브러리 추가 시각으로 `creationDate`와 구분된다 — [검증] [문서](https://developer.apple.com/documentation/photos/phasset/addeddate)
- 폐기 예정: iOS 27에서 `PHAssetResource.originalFilename` 대신 nullable `filename` 사용 — [검증] [iOS 27 노트](https://developer.apple.com/documentation/ios-ipados-release-notes/ios-ipados-27-release-notes)

**앨범 생성**
- `PHAssetCollectionChangeRequest`로 앨범 생성·추가·제거 가능 — [검증] [문서](https://developer.apple.com/documentation/photos/phassetcollectionchangerequest)

**Apple의 인물·여행 결과**
- 앨범 유형은 album / smartAlbum / moment뿐이고 — [검증] [문서](https://developer.apple.com/documentation/photos/phassetcollectiontype), 시간·장소 묶음인 `moment`는 **iOS 13에서 폐기** — [검증] [문서](https://developer.apple.com/documentation/photos/phassetcollectiontype/moment)
- `albumSyncedFaces`는 Mac에서 동기화된 Faces 그룹이며 iOS 인물 앨범이 아니다 — [검증] [문서](https://developer.apple.com/documentation/photos/phassetcollectionsubtype/albumsyncedfaces)
- iOS 27의 사진 키워드도 PhotoKit 조회 API가 없다 — [검증] [WWDC26 8018](https://developer.apple.com/videos/play/wwdc2026/8018/)

### Inferences
- [추정] 공개 API 목록에 People·Trips·Memories 유형이 없으므로 **제3자 앱은 읽을 수 없다고 보고 설계한다.** Apple이 "불가"라고 명시한 문장은 찾지 못했다.
- [추정] `modificationDate`는 메타데이터 변경에도 갱신되므로([검증] [문서](https://developer.apple.com/documentation/photos/phasset/modificationdate)) 즐겨찾기만 눌러도 재분석될 수 있다. `hasAdjustments`와 픽셀 크기를 함께 비교한다.
- [추정] 최소 iOS는 16이 적절하다(persistent change 지원 기준).

### Gaps
- [미확인] **네트워크 없이 iCloud 전용 사진의 로컬 썸네일을 얼마나, 어떤 해상도로 얻을 수 있는지** 공식 문서에 없다. 분석 가능 비율을 좌우하므로 PoC 1순위다.
- [미확인] 토큰 이력 보존 기간, 기기 교체·백업 복원 뒤 localIdentifier 유지 여부.

## 3. iOS 백그라운드

### Takeaway
"설치 후 알아서 백그라운드로 10만 장 분석"은 보장할 수 없다. 최초 분석은 사용자가 시작하는 전면 작업으로 두고, iOS 26+ `BGContinuedProcessingTask`는 화면을 벗어났을 때의 연장 수단으로만 쓴다.

### Cited Findings
- `BGProcessingTask`(iOS 13+): 기기가 **유휴일 때만** 실행되고 사용자가 기기를 쓰기 시작하면 종료된다. 수 분간 실행될 수 있다 — [검증] [문서](https://developer.apple.com/documentation/backgroundtasks/bgprocessingtask)
- `BGAppRefreshTask`: 최대 30초 — [검증] [백그라운드 전략](https://developer.apple.com/documentation/backgroundtasks/choosing-background-strategies-for-your-app)
- `BGContinuedProcessingTask`(iOS 26+):
  - 전면에서, 버튼 탭 같은 **사용자 행동의 결과로만** 제출 — [검증] [Request 문서](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtaskrequest)
  - 진행률이 Live Activity로 표시되고 사용자가 취소할 수 있다. 자원이 부족하면 진행이 적은 작업부터 종료된다 — [검증] [문서](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtask)
  - Core ML·Vision·Core Image가 사용 예로 명시된다. 앱 전환기에서 앱을 닫으면 **통지 없이 취소된다** — [검증] [장시간 작업 가이드](https://developer.apple.com/documentation/backgroundtasks/performing-long-running-tasks-on-ios-and-ipados)
  - 진행률을 보고하지 않으면 만료된다 — [검증] [WWDC25 227](https://developer.apple.com/videos/play/wwdc2025/227/)
- **GPU**: entitlement와 지원 기기가 필요하다 — [검증] [gpu 문서](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtaskrequest/resources/gpu). Apple DTS 엔지니어는 2025-11 **iPhone에서는 사용할 수 없다**고 답했다 — [검증] [포럼 807957](https://developer.apple.com/forums/thread/807957). "M3 이상 iPad"라는 지원 범위는 검색 요약으로만 봤다 — [미확인] [포럼 797538](https://developer.apple.com/forums/thread/797538)
- **Neural Engine**: 요청 가능한 자원 옵션은 gpu와 default뿐이다 — [검증] [Resources](https://developer.apple.com/documentation/backgroundtasks/bgcontinuedprocessingtaskrequest/resources). 백그라운드에서 CPU/ANE 작업이 크게 느려졌다는 개발자 보고가 있고, DTS는 GPU 접근 상실을 원인으로 추측했으나 확정하지 않았다 — [검증] [포럼 807957](https://developer.apple.com/forums/thread/807957)
- **PhotoKit 백그라운드 확장**: iOS 27의 `PHBackgroundResourceUploadJobExtension`(26.1의 `PHBackgroundResourceUploadExtension`은 **27에서 폐기**)은 클라우드 **업로드 전용**이며 전체 접근 권한과 서버 URL 키가 필요하다 — [검증] [문서](https://developer.apple.com/documentation/photokit/uploading-asset-resources-in-the-background)
- **강제 종료**: 시스템이 백그라운드 실행 금지 플래그를 세우고, 사용자가 직접 다시 실행해야 풀린다. 우회 방법은 문서화되어 있지 않다. 드물게 이 플래그가 지켜지지 않는 경우가 있으나 조건은 비공개다 — [검증] [Apple DTS](https://developer.apple.com/forums/thread/685525). BGProcessingTask는 강제 종료 후에도 1회 실행될 수 있다는 예외 설명은 원문을 열지 못했다 — [미확인] [포럼 793189](https://developer.apple.com/forums/thread/793189)

### Inferences
- [추정] 업로드 확장은 서버 없는 이 앱의 용도에 맞지 않으며, 분석용으로 전용하면 심사 위험이 있다. 사용하지 않는다.
- [추정] 백그라운드용으로 `cpuAndNeuralEngine` 구성의 모델 경로를 따로 검증해야 한다. GPU 의존 모델은 iPhone 백그라운드에서 실패하거나 느려질 수 있다.
- [추정] workmanager는 진행률 전달이 안 되므로 이 작업은 Swift로 직접 구현한다.

### Gaps
- [미확인] BGContinuedProcessingTask의 최대 실행 시간(공식 수치 없음), ANE 백그라운드 사용의 공식 보장 여부.

## 4. Android MediaStore와 권한

### Takeaway
MediaStore의 version + generation으로 공식적인 증분 동기화가 가능하다. GPS는 `ACCESS_MEDIA_LOCATION`과 원본 요청이 모두 있어야 읽힌다. 부분 접근은 임시 권한으로 취급해야 한다.

### Cited Findings

**권한**
- Android 14+의 "사진 선택" 접근은 `READ_MEDIA_VISUAL_USER_SELECTED`로 처리한다. 선언하지 않으면 호환 모드가 되어, 백그라운드 전환이나 종료 뒤 권한이 결국 회수된다. 선택된 사진의 접근도 언젠가 만료된다. 권한 상태를 영구 저장하지 말고 `onResume`에서 갱신하라고 한다. `ACCESS_MEDIA_LOCATION`과 READ_MEDIA_*는 한 번에 요청하도록 권장한다 — 모두 [검증] [부분 접근](https://developer.android.com/about/versions/14/changes/partial-photo-video-access)

**EXIF GPS**
- 위치는 기본적으로 숨겨진다. `ACCESS_MEDIA_LOCATION`을 선언·런타임 요청한 뒤 `MediaStore.setRequireOriginal(uri)`로 원본을 열어야 하며, 권한이 없으면 예외가 발생한다 — [검증] [공유 미디어](https://developer.android.com/training/data-storage/shared/media)

**증분 동기화**
- `getGeneration()`(API 30+)과 `GENERATION_ADDED/MODIFIED`는 단조 증가하며 날짜 컬럼보다 신뢰할 수 있다. 비교 전에 `getVersion()`을 확인하고, 바뀌었으면 **전체 동기화**한다 — [검증] [MediaStore](https://developer.android.com/reference/android/provider/MediaStore), [공유 미디어](https://developer.android.com/training/data-storage/shared/media)
- `getVersion(context, volume)`은 볼륨별이며, 볼륨이 마운트되지 않았으면 null일 수 있다 — [검증] [MediaStore](https://developer.android.com/reference/android/provider/MediaStore)

**SD 카드·앨범·날짜**
- `VOLUME_EXTERNAL`은 전체 볼륨의 읽기 전용 통합 보기이고, 수정은 기본 볼륨을 대상으로 한다 — [검증] [공유 미디어](https://developer.android.com/training/data-storage/shared/media)
- `BUCKET_ID`는 자동 계산되는 읽기 전용 1차 묶음이고 `RELATIVE_PATH`는 저장 경로다 — [검증] [MediaColumns](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)
- `DATE_TAKEN`은 EXIF `DATETIME_ORIGINAL` 기반 값이다. 신뢰하려면 `OFFSET_TIME_ORIGINAL`도 있어야 한다 — [검증] [MediaColumns](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)

**클라우드 사진**
- Cloud media provider의 사진은 **photo picker**에 병합되어 표시되고, 사용자가 고른 항목만 앱에 전달된다. 민감 메타데이터는 기본적으로 제거된다 — [검증] [Cloud media provider](https://developer.android.com/guide/topics/providers/cloud-media-provider)

**Android 17**
- 기기 RAM 기준 앱 메모리 상한이 도입됐다. 초과 종료는 `ApplicationExitInfo`에서 확인한다 — [검증] [Android 17](https://developer.android.com/about/versions/17/behavior-changes-all)

### Inferences
- [추정] Google Photos에만 있고 기기에서 지워진 사진은 MediaStore 색인으로 볼 수 없다. 앱 설명과 온보딩에 "기기에 있는 사진만 분석"을 명시한다.
- [추정] Android에는 iOS 같은 참조형 앨범이 없다. 시스템 갤러리 앨범을 만들려면 파일 이동·복사가 필요하므로 **자동 앨범은 앱 DB 안의 가상 앨범으로만 둔다**(원본 비수정·비중복 원칙과 일치).
- [추정] 삭제는 generation 조회에 나타나지 않으므로 ID 전체 목록 대조가 필요하다. 권한 범위가 바뀐 경우도 같다. **안 보이게 된 사진과 삭제된 사진을 구분하고, 즉시 결과를 지우지 않는다.**
- [추정] 키는 `(volume, _ID)`로 두고 크기·수정시각·해상도를 보조 지문으로 저장해, version 변경 후 분석 결과를 재연결한다.
- [추정] 촬영일 우선순위: EXIF 원본 → DATE_TAKEN → 파일명 패턴 → "촬영일 미상". 출처와 시간대 신뢰도를 함께 저장한다.
- [추정] 최소 SDK는 API 30이 단순하다. API 29 이하를 지원하면 별도 전체 스캔 경로가 필요하다.

### Gaps
- [미확인] 재스캔·MediaStore 재구축·SD 카드 재장착 뒤 `_ID` 유지 여부. 공식 보장을 찾지 못했다.
- [미확인] 메신저로 받은 사진의 DATE_TAKEN 누락 비율, Samsung 등 제조사별 차이.

## 5. Google Play 사진·동영상 권한 정책

### Takeaway
갤러리형 앱은 정책이 **직접 예로 드는 허용 대상**이므로 전체 접근 신청이 타당하다. 다만 자동 승인이 아니며, Play Console 신고와 심사를 통과해야 한다.

### Cited Findings
- 정책 원문: "may only request the READ_MEDIA_IMAGES and READ_MEDIA_VIDEO permissions if system pickers (like the Android Photo Picker) are not sufficient for your app to provide core functionality." 계속 요청하는 앱은 **신고서로 접근 필요성과 picker가 부족한 이유를 입증해야 한다** — [검증] [정책](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en)
- 허용 대상 원문: "Apps whose core function includes managing and maintaining all of users' photos/videos (such as "gallery apps") would need broad access" — [검증] [도움말](https://support.google.com/googleplay/android-developer/answer/16935362?hl=en)
- 자체 picker가 있다는 이유만으로는 자격이 생기지 않는다. 전체 접근을 거부한 사용자에게도 picker나 축소 기능 등 **합리적인 대안**을 제공해야 한다. 2025-05-28 이후 미준수 앱은 삭제 대상이다 — [검증] [도움말](https://support.google.com/googleplay/android-developer/answer/16935362?hl=en)
- `MANAGE_EXTERNAL_STORAGE`도 별도 신고가 필요하다 — [검증] [정책](https://support.google.com/googleplay/android-developer/answer/16558241?hl=en)

### Inferences
- [추정] 자격은 "갤러리 앱"에 가깝지만 도움말은 organizer를 별도 범주로 적지 않는다. 거절 위험은 **중간 이하**로 본다. 근거는 문구 해석이며 승인율 자료는 없다.
- [추정] 위험을 낮추는 방법:
  - 스토어 설명 첫 문단과 스크린샷에서 "전체 사진 탐색·관리"를 핵심 기능으로 보이게 한다. "AI 분류 도구"로만 소개하지 않는다.
  - 신고서에 picker로 불가능한 기능(전체 유사 사진 묶기, 여행 구간 탐지, 신규 사진 자동 반영)을 적는다.
  - 동영상을 분석하지 않는 MVP라면 `READ_MEDIA_VIDEO`를 선언하지 않는다.
  - `MANAGE_EXTERNAL_STORAGE`는 사용하지 않는다.
  - 부분 접근 상태에서도 동작하는 화면을 만든다.
- [추정] 개발 막바지에 거절되면 제품이 성립하지 않는다. **최소 갤러리 기능만 갖춘 빌드로 일찍 신고·심사를 받아보는 것**이 좋다.

### Gaps
- [미확인] 신고 양식의 전체 문항, 심사 기간, 정리 앱의 실제 승인·거절 통계.
- [미확인] 과거 정책의 "persistent or frequent" 문구는 검색 요약에만 있고, 이번에 연 현행 페이지에서는 확인하지 못했다.

## 6. Android 백그라운드

### Takeaway
사용자가 직접 시작한 분석을 foreground service로 이어가는 것은 가능하다. 유형은 `dataSync`가 가장 가깝다. WorkManager는 소량 증분용이다.

### Cited Findings

**Foreground service**
- target 35+에서 `dataSync`와 `mediaProcessing`은 **유형별로 24시간당 합계 6시간**이다. 사용자가 앱을 전면으로 가져오면 초기화된다. 시간 초과 시 `onTimeout()` 후 수 초 안에 `stopSelf()`해야 하고, 소진 후 재시작하면 예외가 난다 — [검증] [timeout](https://developer.android.com/develop/background-work/services/fgs/timeout)
- `dataSync` 설명에는 **"Local file processing"**이 포함되고, `mediaProcessing`은 "미디어 형식 변환 같은 시간이 걸리는 작업"이다 — [검증] [서비스 유형](https://developer.android.com/develop/background-work/services/fgs/service-types)
- Play Console에서 유형별 사용 사례를 신고하고 **시연 영상 링크**를 제출해야 한다. dataSync의 "Local processing: Other"는 사용자가 시작한 작업만 해당하며, 영상에 자동 백그라운드 작업이 아닌 직접 조작이 나와야 한다. mediaProcessing의 예시는 트랜스코딩이다 — [검증] [FGS 신고](https://support.google.com/googleplay/android-developer/answer/13392821?hl=en)
- `BOOT_COMPLETED`에서 dataSync 서비스를 시작할 수 없다(target 35+) — [검증] [서비스 유형](https://developer.android.com/develop/background-work/services/fgs/service-types)

**WorkManager / JobScheduler**
- Android 16부터 active 버킷, 전면에서 시작한 작업, **foreground service와 동시에 도는 작업**에도 실행 할당량이 적용된다 — [검증] [Android 16](https://developer.android.com/about/versions/16/behavior-changes-all)
- 일반 작업 할당량(근사치, 변경 가능) — [검증] [전원 관리 한도](https://developer.android.com/topic/performance/power/power-details)

| 버킷 | 한도 |
|---|---|
| Active | 60분당 20분 |
| Working set | 4시간당 10분 |
| Frequent | 12시간당 10분 |
| Rare | 24시간당 10분 |
| Restricted | 하루 1회, 최대 10분 |

**강제 종료·제조사**
- Android 15+에서 "강제 종료"된 앱은 사용자가 직·간접으로 다시 쓸 때까지 중지 상태를 유지한다 — [검증] [Android 15](https://developer.android.com/about/versions/15/behavior-changes-all)
- dontkillmyapp은 Samsung·Xiaomi·OnePlus·Huawei를 최악 등급으로 평가한다. 같은 페이지에 Samsung이 One UI 6.0부터 Android 14 대상 앱의 foreground service를 보장한다고 밝힌 내용도 있다 — [검증] [dontkillmyapp](https://dontkillmyapp.com/samsung) (커뮤니티 자료)

### Inferences
- [추정] 이 앱은 여행 후에나 여는 "트리거형"이라 Rare 버킷에 놓이기 쉽다. 하루 10분 이하만 기대할 수 있어 WorkManager로 최초 전체 분석을 하는 것은 비현실적이다.
- [추정] AI 분석은 형식 변환이 아니므로 `mediaProcessing`보다 `dataSync` + "Local processing: Other"가 신고 문구에 더 맞는다. 두 유형을 번갈아 써서 12시간을 확보하는 방식은 심사 위험이 있어 쓰지 않는다.
- [추정] foreground service는 WorkManager의 long-running worker보다 Service로 직접 구현하는 편이 Android 16 할당량의 영향을 덜 받는다. PoC 확인이 필요하다.

### Gaps
- [미확인] 최신 One UI / HyperOS에서 장시간 분석이 실제로 유지되는지.

## 7. 권장 전략

### Takeaway
**전면 우선 분석 + 재실행 시 증분 동기화**를 기본 계약으로 삼고, 백그라운드는 "되면 좋은 가속"으로만 둔다. 앱의 정확성이 백그라운드 실행에 의존하면 안 된다.

### Cited Findings
2~6장의 근거를 종합한 설계이며 새로운 외부 사실은 없다.

### Inferences (모두 [추정])

**분석 단계**

| 단계 | 내용 | 실행 |
|---|---|---|
| A. 메타데이터 색인 | ID, 날짜, 크기, 하위유형, iOS 위치 → 날짜 앨범 즉시 제공 | 전면 |
| B. Android EXIF GPS | 파일을 하나씩 열어야 함 | 전면 + FGS |
| C. 썸네일 기반 AI·해시 | 최근 사진부터, 작은 묶음마다 DB 커밋 | 전면 + FGS / BGContinuedProcessingTask |
| D. iCloud 전용 | "보류" 상태로 두고 사용자가 허용할 때만(Wi-Fi) 다운로드 | 사용자 선택 |

**재실행 시 동기화**
- iOS: 토큰으로 변경분 조회 → 만료·상세 없음 오류면 전체 ID 대조.
- Android: 볼륨별 `getVersion` 비교 → 같으면 `GENERATION_MODIFIED > 저장값` 조회 + ID 목록 대조 → 다르면 전체 재대조.
- 동기화 시작 시점의 토큰/generation을 잡아 두고, 해당 변경분이 DB에 커밋된 **뒤에** 저장한다.
- 권한 상태는 매번 확인하고, 상태가 바뀌면 전체 ID를 대조한다.

**백그라운드가 더할 수 있는 것**
- iOS 26+: 사용자가 "분석 시작"을 누른 작업의 연장. iOS 16~25: 충전·유휴 중 `BGProcessingTask`로 기회적 처리.
- Android: 사용자가 시작한 dataSync FGS(6시간 한도), WorkManager로 소량 신규 사진 처리.

**자체 네이티브 플러그인 범위**
- iOS: persistent change, 네트워크 차단 이미지 요청(`isNetworkAccessAllowed=false`), 버스트 조회, BGContinuedProcessingTask 진행률.
- Android: version / generation, 볼륨별 조회, EXIF 일괄 읽기, FGS와 `onTimeout`.

**초기 요구사항 중 수정이 필요한 것**
- "권한 허용 후 자동 분석" → 전면에서는 자동 시작 가능. 백그라운드 연장은 iOS·Android 모두 **사용자의 명시적 시작 조작**이 필요하므로 "분석 시작" 버튼을 둔다.
- "접근 가능한 사진 전체 분석" → iCloud 전용·클라우드 전용 사진은 제외되거나 보류된다고 고지한다.
- "자동 앨범 생성" → 앱 내부 가상 앨범을 기본으로 한다. iOS 사진 앱으로 내보내기는 전체 접근 시의 선택 기능으로 둔다.

### Gaps: PART 0.5에서 측정할 항목
1. iPhone "저장 공간 최적화" 상태에서 네트워크 차단 시 썸네일 확보율과 해상도(224 / 384 / 512px).
2. 5만·10만 장 메타데이터 색인 시간과 최대 메모리: photo_manager 대 자체 네이티브.
3. iPhone 백그라운드에서 BGContinuedProcessingTask의 처리량, ANE 사용 여부, 종료 시점.
4. Samsung·Xiaomi에서 화면을 끈 채 dataSync FGS 유지 시간.
5. `_ID` 안정성: 재부팅, SD 카드 재장착, 파일 이동, MediaProvider 데이터 초기화.
6. 토큰 만료·권한 축소·강제 종료 후 결과 보존과 재개.
7. Android EXIF GPS 1만 장 일괄 읽기 속도.
8. Play 신고·심사 조기 제출 결과.
