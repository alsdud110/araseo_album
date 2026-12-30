# 중복·유사 사진 그룹화, 품질 분석, 대량 라이브러리 성능

> 조사일 2026-12-30. [검증]=출처를 직접 열어 확인, [추정]=추론·자체 계산(입력값 표시), [미확인]=확인 실패 또는 검색 결과로만 본 내용. **이 앱의 실기기 측정값은 하나도 없다.** 개발 PC에서 잰 값은 "PC 실측"으로 따로 적었다.

## Q0. 권고 파이프라인은 무엇인가

### Takeaway
메타데이터 → 256비트 지각 해시(PDQ) → 임베딩 순으로 후보를 좁히고, 전역 비교는 해시에만, 임베딩 비교는 시간 창 안에서만 한다. ANN 라이브러리는 MVP에 필요 없다. 임계값은 PoC에서 자체 라벨로 보정해야 한다.

### 설계 (전부 [추정]: 아래 Q1~Q8 근거로 만든 제안)

| 단계 | 입력 | 처리 | 결과 그룹 | 비용 |
|---|---|---|---|---|
| S0 색인 | OS 메타데이터만 | id, 촬영시각, 크기, 바이트 수, 버스트 id, 편집 여부, 변경 세대 저장 | 버스트(iOS) | 디코드 없음 |
| S1 썸네일 1회 디코드 | 로컬 축소본 1장 | 같은 비트맵으로 PDQ+품질값, 노출, 선명도, 임베딩(분류와 공유) 계산 | - | 전체 비용의 대부분 |
| S2 동일 파일 | 바이트 수와 가로세로가 같은 사진만 | 로컬 원본일 때만 SHA-256 | "완전 동일" 확정 | 후보만 I/O |
| S3 거의 같은 사본 | PDQ | 멀티 인덱스 해싱, 해밍 ≤31에서 시작 | "해상도·압축 차이" | 전역, 비(非) O(N²) |
| S4 연속·비슷한 구도 | 임베딩 cosine + PDQ + 시각 | 시간순 이웃 최대 30장, 예: 60초 이내 엄격 / 10분 이내 더 엄격 | "비슷한 사진" | 최대 30N |
| S5 같은 사물·장면 | 임베딩 | 자동 접기 제외. "비슷한 사진 찾기" 조회로만 제공 | 검색 결과 | 조회당 N |
| S6 그룹 확정 | S2~S4 간선 | 대표와의 거리 상한을 둔 완전 연결 방식 | 접힌 그룹 | 그룹 내부만 |
| S7 대표 선택 | 품질값 | 그룹 안 상대 순위만 사용 | 베스트샷 | 미미 |

재개: 사진별 `(asset_id, 변경 세대, 단계, 알고리즘 버전)` 상태를 저장하고 50~200장마다 한 트랜잭션으로 커밋한다. 단계가 멱등이면 강제 종료 시 마지막 배치만 다시 한다.

**초기 요구사항 수정 제안**
- "동일한 사물 또는 장면" 자동 그룹은 MVP에서 빼고 검색 기능으로 바꾼다. 오탐 위험이 가장 크다(Q1).
- 전체 사진 SHA-256은 하지 않는다(Q2).
- HNSW 등 근사 탐색은 실측에서 부족할 때만 넣는다(Q3).

## Q1. 유형별로 어떤 기술이 통하고 어디서 실패하는가

### Takeaway
리사이즈·재압축은 PDQ로 충분하다. 큰 크롭과 강한 편집은 전역 해시로 안 된다. 연속·유사 구도는 임베딩에 시간 제약을 더해야 하고, 공개된 범용 임계값은 없다.

### 유형별 판단

| 유형 | 1차 기술 | 실패 지점 | 판정 |
|---|---|---|---|
| 바이트 동일 | 바이트 수 일치 후 SHA-256 | 메타데이터만 바뀌어도 불일치. iCloud 전용 원본 | GO |
| 해상도만 다름 | PDQ | 저디테일 사진 | GO |
| 압축률만 다름 | PDQ | 극저품질 JPEG | GO |
| 연속 촬영 | 버스트 id, 없으면 시각+임베딩 | 일반 연사·Android는 공통 id 미확인 | GO(iOS) / CONDITIONAL |
| 비슷한 구도 | 시간 창+임베딩 | 표정·포즈 차이를 같은 사진으로 접음 | CONDITIONAL |
| 같은 사물·장면 | 임베딩 | "같은 종류"와 "같은 대상" 혼동 | NO-GO(자동 접기) |
| 편집본과 원본 | iOS는 같은 자산, 그 외 PDQ+임베딩 | 큰 크롭, 회전, 합성, 테두리 | CONDITIONAL |

### Cited Findings
**PDQ**
- [검증] 일치 기준은 거리 31 이하, 품질값 49 이하는 폐기 권고. C++, Java, Python 등 구현 제공 — [PDQ README](https://raw.githubusercontent.com/facebook/ThreatExchange/main/pdq/README.md)
- [검증] JPEG↔PNG 변환, 품질 저하, 가벼운 워터마크에 강하다. 한쪽이 다른 쪽의 크롭인 쌍은 잘 못 찾고, 큰 크롭의 거리는 무작위 쌍 수준이라 "범위 밖"으로 명시 — [PDQ 논문](https://raw.githubusercontent.com/facebook/ThreatExchange/main/hashing/hashing.pdf)
- [검증] Copydays 원본 157장, 임계값 32: 원본+JPEG 75·50은 157개 묶음이 모두 완전. 품질 30까지는 156개, 20까지 155개, 15까지 152개가 완전 — [같은 논문](https://raw.githubusercontent.com/facebook/ThreatExchange/main/hashing/hashing.pdf)
- [검증] 서로 다른 사진으로 정한 상한은 90, 같은 사진으로 정한 잠정 하한은 20~60. 임계값 70에서는 자세가 조금 다른 같은 인물도 묶였다 — [같은 논문](https://raw.githubusercontent.com/facebook/ThreatExchange/main/hashing/hashing.pdf)
- [검증] 라이선스는 BSD — [LICENSE](https://raw.githubusercontent.com/facebook/ThreatExchange/main/LICENSE)

**임베딩**
- [검증] 근접 중복 탐지 최고 성능은 MFND에서 민감도 96%, 오탐률 1.43×10⁻⁶. 오탐은 데이터 크기에 따라 늘어 매우 높은 특이도가 필요하다고 지적 — [Morra & Lamberti 2019](https://arxiv.org/pdf/1907.02821)
- [검증] 실제 개인 사진첩인 California-ND의 AUROC는 최고 0.938, 기술자 평균 0.863(첫 번째 hard negative 방식) — [같은 논문](https://arxiv.org/pdf/1907.02821)
- [검증] Immich는 임베딩 거리로 중복을 찾으며 기본 `maxDistance`는 0.01 — [설정 문서](https://raw.githubusercontent.com/immich-app/immich/main/docs/docs/install/config-file.md). 이 값은 모델에 종속되어 그대로 옮길 수 없다 [추정].

**Vision feature print**
- [검증] 분류망 상위층 벡터이며 값이 작을수록 "의미상" 비슷하다. 임계값은 제시하지 않는다. 겉모습이 다른 고양이 두 장이 다른 동물의 비슷한 사진보다 가깝게 나온 예시가 있다 — [WWDC19 222](https://developer.apple.com/videos/play/wwdc2019/222/)
- [미확인] iOS 17 이후 768차원 정규화 벡터라는 설명과 리비전이 다르면 비교 오류가 난다는 보고. 외부 글과 포럼을 검색 결과로만 봤다.

**플랫폼이 주는 단서**
- [검증] iOS 버스트는 같은 `burstIdentifier`를 공유한다 — [Apple](https://developer.apple.com/documentation/photos/phasset/burstidentifier)
- [검증] iOS 자산 하나가 원본과 편집본 리소스를 함께 가질 수 있다 — [Apple](https://developer.apple.com/documentation/photos/phassetresourcemanager). `hasAdjustments`는 iOS 15+ — [Apple](https://developer.apple.com/documentation/photos/phasset/hasadjustments)
- [검증] Android `ORIGINAL_DOCUMENT_ID`는 파생 파일을 원본에 연결하는 XMP 값이다 — [MediaColumns](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)

### Inferences
- [추정] 전수 비교의 오탐: 10만 장은 약 5.0×10⁹쌍. 위 최고 오탐률 1.43×10⁻⁶을 대입하면 **약 7,150쌍**이 잘못 연결된다. 시간 이웃 30장으로 줄이면 3×10⁶쌍, 약 4쌍이다. 단, 시간이 가까운 쌍은 더 닮아 실제 오탐률은 높아진다. 후보 축소는 속도뿐 아니라 정밀도 대책이다.
- [추정] iOS 사진 앱에서 편집한 사진은 자산이 하나라 "편집본-원본" 그룹이 필요 없다. 문제는 다른 앱이 별도 저장한 사본이다.
- [추정] pHash·dHash 64비트는 구현이 쉽지만 비트가 적어 전역 비교의 우연 충돌 여유가 작다. PDQ를 기본으로 두고 dHash는 대조군으로만 쓴다.
- [추정] iOS는 Vision, Android는 다른 모델을 쓰면 결과와 임계값이 갈린다. 양쪽에 같은 번들 모델을 쓰고 Vision은 비교 기준으로만 둔다.

### Gaps
- [미확인] pHash·dHash·PDQ·최신 임베딩을 같은 휴대폰 사진첩에서 비교한 공개 수치.
- [미확인] 제조사별 Android 연사 식별 방법.

## Q2. 원본 해시는 어떻게 줄이는가

### Takeaway
바이트 수가 같은 사진끼리만 해시한다. iOS에서는 공개 API로 바이트 수를 얻는 길이 iOS 27부터라 그 이전 버전용 경로가 필요하다.

### Cited Findings
- [검증] Android `SIZE`는 `File.length()` 색인값이고 `WIDTH`·`HEIGHT`도 조회만으로 얻는다 — [MediaColumns](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)
- [검증] iOS `PHAssetResource.dataSize`(바이트, 옵셔널)는 **iOS 27.0+** — [Apple](https://developer.apple.com/documentation/photos/phassetresource/datasize-5lxva)
- [검증] PHAsset은 메타데이터만 담으며 원본은 기기에 없을 수 있다 — [PHAsset](https://developer.apple.com/documentation/photos/phasset)
- [검증] `isNetworkAccessAllowed` 기본값은 false이고, 원본이 없으면 `PHImageResultIsInCloudKey`로 알려 준다 — [Apple](https://developer.apple.com/documentation/photos/phimagerequestoptions/isnetworkaccessallowed)

### Inferences
- [추정] 평균 3MB로 가정하면 10만 장 전체 해시는 300GB 읽기다. 1GB/s로 가정해도 5분간 순수 I/O이고, iCloud 원본이면 300GB 다운로드가 된다.
- [추정] iOS 26 이하: 가로세로+촬영시각+PDQ 거리 0~2인 쌍만 로컬 원본을 읽는다. 비공개 KVC(`fileSize`)는 심사 위험이 있어 쓰지 않는다.
- [추정] 클라우드 전용 원본은 "동일 추정"으로만 표시하고 "완전 동일"로 확정하지 않는다.
- [추정] 앞 64KB 부분 해시는 바이트 수가 같은 큰 후보 묶음에서만 이득이 있다. 최종 확정은 전체 해시로 한다.

### Gaps
- [미확인] 실제 사진첩에서 바이트 수가 우연히 겹치는 비율.

## Q3. 후보 축소: ANN이 필요한가, 무차별 SIMD로 충분한가

### Takeaway
**조회 한 건**은 10만 벡터 무차별 비교로 충분하다. **전체 그룹화**를 무차별로 하면 O(N²)이므로 금지 원칙에 걸린다. 그룹화는 시간 창과 해시 색인으로 해결한다.

### Cited Findings
- [검증] sqlite-vec 메모리 내 무차별 검색(M1 mini 8GB): 100만×128차원 17ms, 50만×960차원 41ms. 디스크 10만 건은 1,024차원 이하에서 75ms 미만 — [작성자 벤치마크, 2024](https://alexgarcia.xyz/blog/2024/sqlite-vec-stable-release/index.html)
- [검증] 멀티 인덱스 해싱은 10억 개 64비트 코드에서 선형 검색 12.23초(Intel) 대비 수백 배 빠른 **정확** 검색이다. 당시 선형 검색은 초당 약 6천만 코드 — [Norouzi 외](https://arxiv.org/pdf/1307.2982)

### 계산 ([추정])
- **임베딩 조회 1건**: 10만×512 = 5,120만 차원. 위 벤치마크의 처리율은 128M/17ms ≈ 7.5G차원/s, 480M/41ms ≈ 11.7G차원/s. 따라서 M1 mini 기준 **약 4~7ms**. 저가 Android가 10배 느려도 70ms 안팎이다.
- **전체 쌍**: 10만 번 × 5ms ÷ 2 ≈ 4분(M1 연속 최대 부하). 디스크 75ms 기준이면 약 2시간. 가능하더라도 발열과 오탐 때문에 하지 않는다.
- **PDQ 색인**: 256비트를 16비트씩 16조각으로 나누면 거리 ≤31인 쌍은 적어도 한 조각이 거리 1 이하다. 조각당 17버킷×16 = 272회 조회, 균등 분포 가정 시 후보 272×(100,000/65,536) ≈ **415개/장**. 전체 4.2×10⁷쌍으로 전수의 약 1/120이다. 실제 해시는 치우치므로 큰 버킷에 상한을 둔다.
- **시간 창**: 30N = 3×10⁶쌍 × 512차원 ≈ 1.5G 연산. 1초 미만 수준이다.

### 라이브러리 현황

| 후보 | 상태 | 라이선스 | Flutter | 판단 |
|---|---|---|---|---|
| 자체 C/NEON 루프(FFI) | [추정] | 자체 | 양쪽 가능 | **권고** |
| sqlite-vec | [검증] pre-v1. 최신 v0.1.10-alpha.4(2026-05-18), DiskANN은 알파, 삭제가 비쌈 — [릴리스](https://github.com/asg017/sqlite-vec/releases) | [검증] MIT/Apache-2.0 — [저장소](https://github.com/asg017/sqlite-vec) | [검증] `sqlite_vec` 0.1.7-alpha.3 — [pub](https://pub.dev/packages/sqlite_vec) | 예비 |
| SQLite Vec1 | [검증] 0.8, IVFADC, NEON. 현재 f32만 — [sqlite.org](https://sqlite.org/vec1/doc/trunk/doc/vec1.md) | [미확인] | 직접 빌드 [추정] | 관찰 |
| sqlite_vector | [검증] 1.2.0(2026-11-01), iOS·Android — [pub](https://pub.dev/packages/sqlite_vector) | [검증] Apache-2.0 — [LICENSE](https://raw.githubusercontent.com/sqliteai/sqlite-vector/main/LICENSE.md) | 공식 패키지 | 예비 비교 |
| ObjectBox | [검증] HNSW, 증분 반영. 비 f32 양자화는 계획 단계 — [문서](https://docs.objectbox.io/on-device-vector-search) | [검증] 바인딩은 Apache-2.0, 코어는 별도 바이너리 라이선스이며 "temporary only"로 표기 — [FAQ](https://objectbox.io/faq/) | [검증] 5.3.2 — [pub](https://pub.dev/packages/objectbox) | 비권고: DB 이중화, 약관 변동 |
| USearch | [검증] iOS·Android 표기, f32 저장 없음, 정확한 최근접을 보장하지 않음 — [README](https://raw.githubusercontent.com/unum-cloud/usearch/main/README.md) | [검증] Apache-2.0 — [저장소](https://github.com/unum-cloud/usearch) | 언급된 바인딩에 Dart 없음, `usearch` pub 패키지 없음 | 규모 확장 시 |
| FAISS | [미확인] 모바일 배포 상태 | [미확인] | [미확인] | 과함 [추정] |

### Inferences
- [추정] BK-tree는 반경이 커지면 많은 노드를 방문하고 포인터 추적이 캐시에 불리하다. 멀티 인덱스가 SQLite 테이블로도 구현되어 더 낫다.
- [추정] geohash는 GPS가 없는 사진을 놓치므로 필수 조건이 아니라 보조 신호(멀면 병합 금지)로 쓴다.

## Q4. 클러스터링과 증분 갱신

### Takeaway
단순 연결 요소는 A-B-C가 이어져 서로 다른 사진까지 묶인다. 엄격한 간선에 완전 연결 상한을 더하고, 바뀐 이웃만 다시 계산한다.

### Cited Findings
- [검증] 단일 연결은 "rich get richer" 성향이 가장 심하고 잡음에 약하다. DBSCAN은 밀도가 균일하다고 가정하며, HDBSCAN은 이를 완화하지만 메모리 확장성이 나쁘다 — [scikit-learn](https://scikit-learn.org/stable/modules/clustering.html)
- [검증] Immich는 새 사진이 여러 중복 그룹에 걸리면 그룹 id를 하나로 합친다 — [duplicate.service.ts](https://raw.githubusercontent.com/immich-app/immich/main/server/src/services/duplicate.service.ts). 따라서 사슬 병합이 가능하다 [추정].
- [검증] Apple은 인물 묶기에서 먼저 엄격한 임계값으로 작은 묶음을 만들고 나중에 합친다. 증분 방식의 65회차 처리는 3.5초, 일반 평균 연결은 205.8초 — [Apple ML Research](https://machinelearning.apple.com/research/recognizing-people-photos)

### Inferences
- [추정] 권고 규칙: ① 간선을 거리순 정렬 ② 두 그룹의 **모든 쌍**이 느슨한 상한 안일 때만 병합 ③ 그룹의 시간 폭 상한 적용 ④ 유형별 간선(동일/사본/유사)을 섞지 않음. 그룹이 보통 수십 장이라 내부 전수 비교는 작지만, 크기 상한(예: 200)을 둔다.
- [추정] 추가: 새 사진의 시간 이웃과 해시 후보만 조회해 영향받은 그룹만 재계산한다. 삭제: 구성원을 빼고 남은 간선으로 그 그룹만 다시 만든다. 간선을 저장해 두면 전체 재실행이 없다.
- [추정] 사용자가 분리·병합한 결과는 "같이 묶지 않음 / 반드시 묶음" 제약으로 저장해 재분석이 덮어쓰지 않게 한다.
- [추정] HDBSCAN은 전역 재계산 성격이라 증분·재개에 맞지 않는다.

## Q5. 저장 공간과 SQLite BLOB

### Takeaway
512차원 int8이면 10만 장에 약 55MB다. f32는 원자료 205MB인데 기본 4KB 페이지에서 **약 411MB**로 불어난다. int8 또는 fp16에 8KB 페이지를 권한다.

### 벡터 BLOB 파일 크기 (10만 행, 512차원)

| 형식 | 원자료 [추정: 차원×바이트×N] | 4KB 페이지 | 8KB 페이지 | 16KB 페이지 |
|---|---|---|---|---|
| f32 (2,048B) | 204.8MB | 410.6 | 273.4 | 234.2 |
| fp16 (1,024B) | 102.4MB | 136.9 | 117.2 | 109.3 |
| int8 (512B) | 51.2MB | 58.7 | 54.7 | 52.9 |
| PDQ (32B) | 3.2MB | 4.2 | 4.2 | 4.2 |

페이지별 값은 **PC 실측**(Windows, Node 22 내장 SQLite, 무작위 바이트, 정수 2열+BLOB)이다. 원인은 4KB 페이지에 2,048B 행이 하나만 들어가기 때문이다 [추정].

### 전체 DB 예상 ([추정])
가정: 사진당 얼굴 1개(512차원), 라벨 5개와 색인 약 200B, 메타데이터와 색인 약 450B, 8KB 페이지.

| 사진 수 | int8 | f32 |
|---|---|---|
| 1만 | 약 18MB | 약 62MB |
| 5만 | 약 90MB | 약 310MB |
| 10만 | 약 180MB | 약 620MB |

썸네일 캐시는 뺐다. 자체 캐시를 만들면 30KB/장 가정으로 10만 장에 3GB이므로 OS 썸네일을 쓴다.

### Cited Findings
- [검증] 약 100KB 이하 BLOB은 DB에서 읽는 편이 파일보다 대체로 빠르다. 큰 BLOB에는 8~16KB 페이지가 최적. 단 2011년 데스크톱 측정이라 문서가 재측정을 권한다 — [SQLite](https://www.sqlite.org/intern-v-extern-blob.html)
- [검증] 텍스트 임베딩에서 int8은 검색 성능을 약 97%, 재점수화 시 약 99% 유지 — [Hugging Face](https://huggingface.co/blog/embedding-quantization). 이미지 임베딩에 그대로 적용된다는 근거는 없다 [미확인].

### Inferences
- [추정] 벡터는 메타데이터와 다른 테이블에 둔다. 목록 조회가 벡터 페이지를 읽지 않게 된다.
- [추정] 전역 조회 때는 int8 51MB를 네이티브 메모리에 한 번 올린다. f32 205MB는 저사양 기기에서 위험하다.

## Q6. 품질 분석과 베스트샷

### Takeaway
라플라시안 분산의 절대 임계값으로 "흐린 사진"을 판정하면 안 된다. **같은 그룹 안 상대 순위**로만 쓴다.

### Cited Findings
- [검증] 배경 비중이 클수록 피사체가 선명해도 라플라시안·FFT 점수가 낮아진다. 기본 구현은 자연스러운 배경 흐림에 신뢰할 수 없고, 얼굴·피사체 영역만 평가하면 나아진다. 라플라시안이 FFT보다 14배 빠르다. 소규모 실험이다 — [CEUR Vol-3664](https://ceur-ws.org/Vol-3664/paper18.pdf)
- [검증] `CalculateImageAestheticsScoresRequest`는 iOS 18+ — [Apple](https://developer.apple.com/documentation/vision/calculateimageaestheticsscoresrequest). 점수는 -1~1이며 흐림·노출 등을 반영하고, `isUtility`는 스크린샷·영수증처럼 잘 찍혔지만 기념할 내용이 아닌 사진을 뜻한다 — [WWDC24 10163](https://developer.apple.com/videos/play/wwdc2024/10163/)
- [검증] Apple은 얼굴 캡처 품질을 임계값과 비교하지 말고 같은 인물끼리의 순위에만 쓰라고 한다 — [WWDC19 222](https://developer.apple.com/videos/play/wwdc2019/222/)
- [검증] iOS는 버스트에서 자동 추천·사용자 선택 표시를 제공한다 — [Apple](https://developer.apple.com/documentation/photos/phasset/burstselectiontypes)
- [검증] Immich의 자동 선택 기준은 파일 크기와 EXIF 개수다 — [문서](https://raw.githubusercontent.com/immich-app/immich/main/docs/docs/features/duplicates-utility.md)

### Inferences
- [추정] 야간 사진은 노이즈가 분산을 높여 선명해 보이고, 하늘·벽은 낮아 흐려 보인다. 노출도 히스토그램 양끝 비율만으로는 의도한 실루엣·야경과 실패를 구분하지 못한다.
- [추정] 대표 선택 순서: 즐겨찾기·사용자 지정 → 편집본 → 버스트 추천 → 얼굴 영역 선명도(눈 감김은 가능할 때) → 노출 잘림 적음 → 해상도 → 최신.
- [추정] iOS 미적 점수는 iOS 18+ 가산점으로만 쓴다. 공통 기준에 넣으면 플랫폼별 결과가 달라진다.
- [추정] UI 문구는 "흐림"보다 "선명도가 낮을 수 있음"이 맞다.

### Gaps
- [미확인] Android의 공식 미적 점수 API. 이번 조사에서 찾지 못했다.

## Q7. 휴대폰에서의 처리 시간, 발열, Flutter 구조

### Takeaway
공개된 최신 사례는 사진당 약 40ms(최근 iPhone, 여러 모델 합계)지만, 최적화 전은 약 10배였다. 10만 장은 1시간대에서 하루 가까이까지 벌어질 수 있다. 화소는 네이티브 안에서만 다루고 Dart로 넘기지 않는다.

### Cited Findings
- [검증] Ente: 최근 iPhone에서 모든 모델 합계 약 40ms/장, 이전의 10배 속도. HEIC 디코드도 2배 빨라짐. 기종·측정 방법은 비공개 — [Ente](https://ente.com/blog/ml-on-gpu/)
- [검증] Ente 모바일은 배터리 20% 미만, 배터리·기기 과열, 상태를 읽을 수 없을 때 색인을 멈춘다. 총 소요 시간은 제시하지 않고 큰 라이브러리는 데스크톱을 권한다 — [Ente FAQ](https://ente.com/help/photos/faq/search-and-discovery)
- [검증] Apple의 인물 묶기는 보통 밤에 충전 중 실행되며, 얼굴 임베딩은 4ms 미만 — [Apple ML Research](https://machinelearning.apple.com/research/recognizing-people-photos)
- [검증] 지속 부하 처리량 감소: iPhone 16 Pro 41.5%. S24 Ultra는 논문 안에서 15%와 22%로 엇갈린다. **LLM 부하**라 참고만 가능 — [arXiv 2603.23640](https://arxiv.org/html/2603.23640)
- [검증] Android `getThermalHeadroom`은 API 30+, 10초에 한 번보다 자주 부르면 NaN. 0.85부터 부하 감소 권고, 1.0은 SEVERE — [Android](https://developer.android.com/games/optimize/adpf/thermal)
- [검증] iOS `thermalState`는 nominal/fair/serious/critical 네 단계 — [Apple](https://developer.apple.com/documentation/foundation/processinfo/thermalstate-swift.enum)
- [검증] Dart isolate 메시지는 대체로 복사된다. `Isolate.exit`는 참조로 넘긴다. 백그라운드 isolate도 플러그인을 부를 수 있지만 플랫폼이 먼저 보내는 메시지는 못 받는다 — [Flutter](https://docs.flutter.dev/perf/isolates)
- [검증] 표준 코덱은 인코딩·디코딩 시간이 플랫폼 간 복사 시간보다 훨씬 크다 — [Flutter 블로그](https://flutter.dev/blog/improving-platform-channel-performance-in-flutter)
- [검증] Android `GENERATION_MODIFIED`는 `DATE_MODIFIED`보다 변경 감지에 견고하다. `MediaStore.getVersion`이 바뀌면 전체 재동기화 — [MediaColumns](https://developer.android.com/reference/android/provider/MediaStore.MediaColumns)

### 시간 추산 ([추정], Ente 수치 × 장수)

| 사진 수 | 40ms/장 | 400ms/장 | 400ms + 처리량 41.5% 감소 |
|---|---|---|---|
| 1만 | 약 7분 | 약 1.1시간 | 약 1.9시간 |
| 5만 | 약 33분 | 약 5.6시간 | 약 9.5시간 |
| 10만 | 약 67분 | 약 11시간 | 약 19시간 |

모델 구성이 달라 이 앱의 예상 성능이 아니라 **범위 감각용**이다.

### Inferences
- [추정] 224×224×3 화소는 약 150KB, 10만 장이면 15GB다. 이를 플랫폼 채널로 넘기지 말고 디코드 → 해시 → 추론 → DB 기록을 Swift/Kotlin+C++ 작업자에서 끝낸다. Dart에는 진행률과 id만 보낸다.
- [추정] DB 쓰기 주체는 하나로 정한다. 네이티브가 분석 테이블을 쓰고 Dart는 읽는 구성이 단순하다.
- [추정] 처리 순서는 최근 사진부터. 날짜·위치 앨범은 S0만으로 먼저 보여 준다.
- [추정] 발열 정책: iOS fair 또는 Android 0.85 → 동시 작업 1개와 휴지 삽입, serious 또는 0.95 → 일시 정지. 배터리 20% 미만도 정지. NaN 기기는 배터리 온도와 처리 시간 증가로 판단한다.

### Gaps
- [미확인] `loadThumbnail`과 `PHImageManager`의 장당 ms 공개 측정치. 검색에서 찾지 못했다. 전체 시간의 핵심 변수라 **PoC 최우선 측정 항목**이다.
- [미확인] 이미지 모델 연속 추론의 저가 Android 발열 곡선.

## Q8. 공개 평가 데이터셋과 라이선스

### Takeaway
상업적 이용이 명확히 허용된 데이터셋은 찾지 못했다. 직접 촬영하고 라벨링한 세트가 기준이어야 한다.

| 데이터셋 | 내용 | 라이선스 | 용도 |
|---|---|---|---|
| Copydays | [검증] JPEG·크롭·강한 변형, 원본 208MB — [INRIA](https://lear.inrialpes.fr/~jegou/data.php.html) | [검증] 저작권은 INRIA, 이용 허락 문구 없음 | 허락 확인 전 사용 보류 |
| Holidays | [검증] 1,491장, 500그룹 — [INRIA](https://lear.inrialpes.fr/~jegou/data.php.html) | [검증] 위와 같음 | 위와 같음 |
| California-ND | [검증] 개인 사진 701장, 10명 주석 — [Qualinet](https://qualinet.github.io/databases/image/california_nd_an_annotated_dataset_for_near_duplicate_detection_in_personal_photo_collections) | [검증] **CC BY-NC-ND 3.0**, 암호 요청 필요 | 상업 앱에 부적합 |
| MFND | [검증] MirFlickr 기반 근접 중복 묶음 — [St Andrews](https://similarity.cs.st-andrews.ac.uk/mfnd/) | [검증] 페이지에 라이선스 표기 없음 | 보류 |
| UKBench | [미확인] 4장씩 묶인 640×480 사진 | [미확인] 원 페이지 확인 실패 | 보류 |

### Inferences
- [추정] 리사이즈·재압축·크롭·필터 세트는 직접 찍은 사진 200장에서 스크립트로 만들면 정답이 자동으로 생긴다. 연사·유사 구도는 동의받은 사진첩에서 2인 이상이 쌍을 라벨링한다.

## Q9. PoC에서 확인할 것 ([추정]: 제안 기준)

1. **디코드 처리량**: iOS·Android 각 2기종(저가 포함), 썸네일 1,000장의 장당 ms 중앙값과 p95. 로컬과 클라우드 전용을 분리.
2. **지속 처리**: 30분 연속 실행, 1분 단위 처리량, 발열 상태, 배터리 감소.
3. **사본 탐지**: JPEG 품질 50 이상·축소 50% 이상에서 재현율 99% 이상, 서로 다른 사진 1만 장에서 오탐 그룹 0을 목표. PDQ와 dHash 비교.
4. **유사 구도**: 라벨 쌍 1,000개 이상, 그룹 정밀도 95% 이상을 먼저 맞춘 뒤 재현율 보고.
5. **int8 손실**: f32 대비 이웃 일치율과 그룹 변화.
6. **규모**: 합성 10만 행으로 S3·S4·S6 시간, 최대 메모리, DB 크기.
7. **재개**: 임의 시점 강제 종료 20회 후 누락·중복 0.

**판정**: 동일·리사이즈·재압축 GO / iOS 버스트 GO / 유사 구도 CONDITIONAL GO / 편집본-원본 CONDITIONAL GO / 같은 사물 자동 접기 NO-GO / 흐림 절대 판정 NO-GO / 베스트샷 추천 CONDITIONAL GO.
