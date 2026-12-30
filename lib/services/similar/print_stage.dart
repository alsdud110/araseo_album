import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../analysis_queue/analysis_stage.dart';
import '../photo_library/photo_library.dart';
import 'image_hash.dart';

/// 5단계: 작은 사진에서 지문과 또렷함을 얻는다. 3, 4번은 뺀 AI 태그가 쓰던 번호라 다시 쓰지 않는다.
class PrintStage implements AnalysisStage<PhotoPrint> {
  const PrintStage(this.library);
  static const stageId = 5;
  final PhotoLibrary library;

  @override
  int get id => stageId;
  @override
  int get version => 1;
  @override
  int get batchSize => 32;
  @override
  int? get after => null;
  @override
  int get burst => 4;

  @override
  Future<List<PhotoPrint>> process(String volume, List<Asset> photos) => library.prints(volume, [for (final p in photos) p.platformId!]);

  @override
  String? errorOf(PhotoPrint r) => r.luma == null ? r.error ?? 'empty' : null;

  @override
  void save(Batch batch, AlbumDatabase db, Asset photo, PhotoPrint r) {
    final h = ImageHash.of(r.luma!);
    batch.insert(db.prints, PrintsCompanion.insert(assetId: Value(photo.id), hash: h.bits, quality: h.quality, sharpness: r.sharpness), mode: InsertMode.insertOrReplace);
  }
}
