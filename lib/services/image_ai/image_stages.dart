import 'package:drift/drift.dart';

import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../analysis_queue/analysis_stage.dart';
import '../photo_library/photo_library.dart';
import 'tag_set.dart';

/// 3단계: 작은 사진을 이미지 모델에 넣어 벡터를 얻는다. 가장 오래 걸리는 단계라 앞 단계가 먼저 끝나게 조금씩 한다.
class EmbedStage implements AnalysisStage<PhotoVector> {
  const EmbedStage(this.library);
  static const stageId = 3;
  final PhotoLibrary library;

  @override
  int get id => stageId;

  /// 모델 파일이나 사진을 줄이는 방법을 바꾸면 올린다. 모든 사진을 다시 연다.
  @override
  int get version => 1;
  @override
  int get batchSize => 16;
  @override
  int? get after => MetadataStage.stageId;
  @override
  int get burst => 2;

  @override
  Future<List<PhotoVector>> process(String volume, List<Asset> photos) => library.embed(volume, [for (final p in photos) p.platformId!]);

  @override
  String? errorOf(PhotoVector r) => r.vector == null ? r.error ?? 'empty' : null;

  @override
  void save(Batch batch, AlbumDatabase db, Asset photo, PhotoVector r) => batch.insert(db.embeddings, EmbeddingsCompanion.insert(assetId: Value(photo.id), vector: r.vector!), mode: InsertMode.insertOrReplace);
}

/// 4단계: 저장해 둔 벡터와 파일 정보로 태그를 고른다. 사진 파일은 열지 않는다.
class TagStage implements AnalysisStage<List<(String, double, TagSource)>> {
  const TagStage(this.db, this.tags);
  static const stageId = 4;
  final AlbumDatabase db;
  final TagSet tags;

  @override
  int get id => stageId;
  @override
  int get version => tags.version;
  @override
  int get batchSize => 200;
  @override
  int? get after => EmbedStage.stageId;
  @override
  int get burst => 4;

  @override
  Future<List<List<(String, double, TagSource)>>> process(String volume, List<Asset> photos) async {
    final vectors = await db.vectorsOf([for (final p in photos) p.id]);
    return [
      for (final p in photos)
        if (isScreenshot(p))
          // 폰이 직접 만든 화면 캡처다. 캡처 속 그림이 음식이나 강아지여도 그 태그는 붙이지 않는다.
          [('screenshot', 1.0, TagSource.rule)]
        else
          [
            if (vectors[p.id] case final v?)
              for (final MapEntry(key: k, value: s) in tags.match(v).entries) (k, s, TagSource.model),
          ],
    ];
  }

  /// 캡처 폴더와 파일 이름은 OS가 붙인 확실한 근거라 모델보다 먼저 본다.
  static bool isScreenshot(Asset p) {
    final path = p.path.toLowerCase(), name = p.name.toLowerCase();
    return RegExp(r'(^|/)(screenshots?|스크린샷)(/|$)').hasMatch(path) || name.startsWith('screenshot') || name.startsWith('스크린샷');
  }

  @override
  String? errorOf(List<(String, double, TagSource)> r) => null;

  @override
  void save(Batch batch, AlbumDatabase db, Asset photo, List<(String, double, TagSource)> r) {
    batch.deleteWhere(db.photoTags, (t) => t.assetId.equals(photo.id) & t.source.isInValues(const [TagSource.model, TagSource.rule]));
    for (final (tag, score, source) in r) {
      // 사용자가 고친 줄이 남아 있으면 그대로 둔다.
      batch.insert(db.photoTags, PhotoTagsCompanion.insert(assetId: photo.id, tag: tag, score: score, source: source), mode: InsertMode.insertOrIgnore);
    }
  }
}
