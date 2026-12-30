# DB 스키마 v1

정의: `lib/core/database/database.dart`. 스냅샷: `drift_schemas/drift_schema_v1.json`. SQLite(WAL), 파일은 `no_backup/album.db`.

## 테이블

| 테이블 | 한 줄의 뜻 | 핵심 |
|---|---|---|
| `assets` | 사진 한 장 | `id`는 앱이 붙인 번호로 바뀌지 않는다. (`volume`, `platform_id`)는 유일. 원본 데이터는 없다 |
| `stages` | 사진 × 분석 단계 | 기본 키 (`asset_id`, `stage`)가 중복 저장을 막는다. 상태, 버전, 시도 횟수, 실패 사유 |
| `sync_points` | 저장소별 기준점 | `scope`가 비어 있으면 전체 조회가 필요하다 |
| `settings` | 키와 값 | `started`, `paused` |

`visibility`: 0 보임, 1 권한 밖, 2 삭제됨, 3 저장소 분리됨. `state`: 0 대기, 1 완료, 2 실패. 번호로 저장하므로 순서를 바꾸지 않는다.

## 지시서 9장 엔티티 대조

| 후보 | 처리 |
|---|---|
| PhotoAsset, PhotoMetadata | `assets` 하나로 합침. 항상 함께 읽고 1:1이다 |
| PhotoAnalysis, AnalysisJob, AnalysisCheckpoint, AnalysisModelVersion | `stages` 하나로 합침. 상태가 두 곳에 있으면 어긋날 수 있다 |
| AppSettings | `settings` |
| PhotoHash, PhotoEmbedding, PhotoLabel, SimilarPhotoGroup(+Member) | PART 7~8에서 더함 |
| LocationCluster, EventAlbum(+Member) | PART 5~6에서 더함 |
| VirtualAlbum(+Member) | PART 3 이후에 더함 |
| Person, FaceEmbedding, PersonPhoto | PART 9. 모델·법률 조건을 통과해야 한다 |

쓰지 않는 테이블을 미리 만들지 않았다. 모두 `assets.id`를 가리키게 더하면 된다. 여행 앨범에는 사용자가 고친 내용을 자동 결과와 따로 저장해야 한다(UX_SPEC 3장).

## 이관

1. `schemaVersion`을 올리고 `onUpgrade`에 단계를 쓴다.
2. `dart run drift_dev schema dump lib/core/database/database.dart drift_schemas/`
3. `dart run drift_dev schema generate drift_schemas/ test/generated/`
4. `test/migration_test.dart`에 이전 버전 → 새 버전 시험을 더한다.

아직 v1뿐이라 실제 이관은 시험되지 않았다. 지금은 스냅샷 일치와 더 새로운 DB 거부만 확인한다.

## 용량

PC에서 합성 10만 장(위치 5,000장)을 넣었을 때 약 16MB다. 임베딩은 모델이 정해진 뒤 계산한다.
