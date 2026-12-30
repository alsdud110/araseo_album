import 'package:album_geo/album_geo.dart';
import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../analysis_queue/analysis_stage.dart';
import 'geo_worker.dart';

/// 2단계: 좌표를 행정구역으로 바꾼다. 사진 파일은 다시 열지 않는다.
class PlaceStage implements AnalysisStage<Place?> {
  const PlaceStage(this.resolver);
  static const stageId = 2;
  final PlaceResolver resolver;

  @override
  int get id => stageId;

  /// 경계 자료나 판정 방법을 바꾸면 올린다.
  @override
  int get version => 1;
  @override
  int get batchSize => 500;
  @override
  int? get after => MetadataStage.stageId;
  @override
  int get burst => 4;

  @override
  Future<List<Place?>> process(String volume, List<Asset> photos) => resolver.locate([for (final p in photos) p.latitude == null || p.longitude == null ? null : (p.latitude!, p.longitude!)]);

  /// 좌표가 없거나 어디인지 모르는 것은 실패가 아니다.
  @override
  String? errorOf(Place? r) => null;

  @override
  void save(Batch batch, AlbumDatabase db, Asset photo, Place? r) {
    if (r == null) {
      if (photo.placeId != null) batch.update(db.assets, const AssetsCompanion(placeId: Value(null)), where: (a) => a.id.equals(photo.id));
      return;
    }
    batch.insert(db.places, PlacesCompanion.insert(countryCode: r.countryCode, country: r.country, region: r.region, district: r.district), mode: InsertMode.insertOrIgnore);
    batch.customStatement('UPDATE assets SET place_id=(SELECT id FROM places WHERE country_code=? AND region=? AND district=?) WHERE id=?', [r.countryCode, r.region, r.district, photo.id], [TableUpdate.onTable(db.assets, kind: UpdateKind.update)]);
  }
}
