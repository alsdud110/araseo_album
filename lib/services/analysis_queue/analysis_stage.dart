import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../photo_library/photo_library.dart';

/// 분석 한 단계. 위치 판정, 태그, 해시는 이 모양으로 더한다. 모델을 바꾸면 [version]만 올린다.
abstract interface class AnalysisStage<R> {
  /// DB에 저장되는 번호. 한 번 정하면 바꾸지 않는다.
  int get id;
  int get version;
  int get batchSize;

  /// 이 단계가 끝난 사진만 처리한다. 앞 단계를 다시 하면 이 단계도 다시 한다.
  int? get after;

  /// 다음 단계로 차례를 넘기기 전에 이어서 처리할 묶음 수. 앞 단계가 다 끝나기 전에도 결과가 보이게 한다.
  int get burst;

  /// 같은 저장소의 사진 묶음을 처리해 같은 순서로 돌려준다. DB에 쓰지 않는다.
  Future<List<R>> process(String volume, List<Asset> photos);

  /// 결과 저장을 [batch]에 더한다. 완료 표시와 한 트랜잭션으로 저장된다.
  void save(Batch batch, AlbumDatabase db, Asset photo, R result);

  /// 실패한 결과면 사유(파일 이름이나 경로는 넣지 않는다), 아니면 null.
  String? errorOf(R result);
}

/// 1단계: 사진 파일에서 위치와 촬영 시각을 읽는다.
class MetadataStage implements AnalysisStage<PhotoMeta> {
  const MetadataStage(this.library);
  static const stageId = 1;
  final PhotoLibrary library;

  @override
  int get id => stageId;
  @override
  int get version => 1;
  @override
  int get batchSize => 50;
  @override
  int? get after => null;
  @override
  int get burst => 10;

  @override
  Future<List<PhotoMeta>> process(String volume, List<Asset> photos) => library.readMeta(volume, [for (final p in photos) p.platformId!]);

  @override
  String? errorOf(PhotoMeta r) => r.error;

  @override
  void save(Batch batch, AlbumDatabase db, Asset p, PhotoMeta m) {
    final hasPlace = m.locationRead && isRealPlace(m.latitude, m.longitude), useFile = p.takenAt == null || p.takenFromFile, taken = isRealTime(m.takenAt) ? m.takenAt : null;
    batch.update(db.assets, AssetsCompanion(
      latitude: Value(hasPlace ? m.latitude : null),
      longitude: Value(hasPlace ? m.longitude : null),
      locationRead: Value(m.locationRead),
      mime: m.mime == null ? const Value.absent() : Value(m.mime!),
      offsetMinutes: Value(m.offsetMinutes),
      takenAt: useFile ? Value(taken) : const Value.absent(),
      day: Value(dayOf(useFile ? taken : p.takenAt, m.offsetMinutes)),
      takenFromFile: useFile ? Value(taken != null) : const Value.absent(),
    ), where: (a) => a.id.equals(p.id));
  }

  /// (0,0)은 좌표가 아니다. 권한이 없을 때 OS가 채우거나 카메라가 잘못 적은 값이다.
  static bool isRealPlace(double? lat, double? lon) => lat != null && lon != null && lat.isFinite && lon.isFinite && lat.abs() <= 90 && lon.abs() <= 180 && !(lat == 0 && lon == 0);

  /// 카메라 시계가 초기화된 사진(1980년 등)과 미래 날짜는 모르는 것으로 둔다.
  static bool isRealTime(int? ms) => ms != null && ms > DateTime.utc(1990).millisecondsSinceEpoch && ms < DateTime.now().millisecondsSinceEpoch + const Duration(days: 2).inMilliseconds;
}
