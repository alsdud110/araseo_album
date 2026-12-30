# DB 스키마 v3

정의: `lib/core/database/database.dart`. 스냅샷: `drift_schemas/`. SQLite(WAL), 파일은 `no_backup/album.db`.

## 테이블

| 테이블 | 한 줄의 뜻 | 핵심 |
|---|---|---|
| `assets` | 사진 한 장 | `id`는 앱이 붙인 번호로 바뀌지 않는다. (`volume`, `platform_id`)는 유일. 원본 데이터는 없다 |
| `places` | 행정구역 | (`country_code`, `region`, `district`)가 유일. 해외의 `district`는 가까운 도시 |
| `spot_names` | 사용자가 붙인 자리 이름 | 좌표로 기억한다. 재분석이 지우지 않고, 기록 지우기는 지운다 |
| `stages` | 사진 × 분석 단계 | 기본 키 (`asset_id`, `stage`)가 중복 저장을 막는다. 상태, 버전, 시도 횟수, 실패 사유 |
| `prints` | 사진의 지문 | 256비트 지문, 품질, 또렷함. `digest`(SHA-256)는 크기가 같은 사진이 있을 때만 |
| `similars` | 닮은 사진 묶음의 구성원 | 까닭(0 똑같은 파일, 1 사본, 2 잇따라 찍음)과 추천 사진. 언제든 다시 만들 수 있다 |
| `kept_apart` | 사용자가 묶음을 푼 사진 | 재분석이 지우지 않고, 기록 지우기는 지운다 |
| `trips` | 여행과 많이 찍은 날 | 붙인 이름, 동네와의 거리, `fixed`(사용자가 고침), `hidden`(여행이 아니라고 함). 고치지 않은 것은 언제든 다시 만들 수 있다 |
| `trip_photos` | 여행에 든 사진 | 한 장은 한 여행에만. 0 확실, 1 짐작, 2 물어볼 사진, 3 뺀 사진 |
| `sync_points` | 저장소별 기준점 | `scope`가 비어 있으면 전체 조회가 필요하다 |
| `settings` | 키와 값 | `started`, `paused`, `similar`, `trips`(마지막으로 묶었을 때의 표시) |

`assets.day`는 찍은 곳의 날짜(20261003)로 날짜 앨범의 기준이다. `assets.modified_at`은 파일 시각이며 촬영일로 쓰지 않는다.

`visibility`: 0 보임, 1 권한 밖, 2 삭제됨, 3 저장소 분리됨. `state`: 0 대기, 1 완료, 2 실패. 번호로 저장하므로 순서를 바꾸지 않는다.

## 지시서 9장 엔티티 대조

| 후보 | 처리 |
|---|---|
| PhotoAsset, PhotoMetadata | `assets` 하나로 합침. 항상 함께 읽고 1:1이다 |
| PhotoAnalysis, AnalysisJob, AnalysisCheckpoint, AnalysisModelVersion | `stages` 하나로 합침. 상태가 두 곳에 있으면 어긋날 수 있다 |
| AppSettings | `settings` |
| PhotoHash | `prints` |
| SimilarPhotoGroup(+Member) | `similars` 하나로 합침 |
| PhotoEmbedding, PhotoLabel | AI 태그와 함께 뺐다(D-043) |
| LocationCluster | `places`와 `spot_names`. 찍은 자리는 저장하지 않고 볼 때 묶는다 |
| EventAlbum(+Member) | `trips`, `trip_photos` |
| VirtualAlbum(+Member) | 날짜·장소 앨범은 조건으로 대신함(D-030) |
| Person, FaceEmbedding, PersonPhoto | PART 7. 모델·법률 조건을 통과해야 한다 |

쓰지 않는 테이블을 미리 만들지 않았다. 모두 `assets.id`를 가리키게 더하면 된다.

## 이관

1. `schemaVersion`을 올리고 `onUpgrade`에 단계를 쓴다.
2. `dart run drift_dev schema dump lib/core/database/database.dart drift_schemas/`
3. `dart run drift_dev schema generate drift_schemas/ test/generated/`
4. `test/migration_test.dart`에 이전 버전 → 새 버전 시험을 더한다.

v1 → v2: `places`, `spot_names`를 만들고 `assets`에 `day`, `place_id`를 더한 뒤 `day`를 기존 촬영 시각으로 채운다. 자료가 든 v1로 시험했다. 장소는 다음 동기화 때 2단계가 채운다.

v2 → v3: `prints`, `similars`, `kept_apart`와 인덱스를 만든다. 자료가 든 v2로 시험했다.

v3 → v4: `trips`, `trip_photos`와 지문 인덱스를 만든다. 자료가 든 v3로 시험했다.

## 용량

PC에서 합성 10만 장(위치 5,000장)을 넣었을 때 약 21MB다. 임베딩은 모델이 정해진 뒤 계산한다.
