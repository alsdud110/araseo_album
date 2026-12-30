import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../photo_library/photo_library.dart';
import 'grouping.dart';
import 'print_stage.dart';

/// 저장된 지문으로 묶음을 새로 만든다. 지난번과 달라진 것이 없으면 아무것도 하지 않는다.
class SimilarFinder {
  const SimilarFinder(this.db, this.library);
  final AlbumDatabase db;
  final PhotoLibrary library;

  static const _ready = 'FROM prints p JOIN assets a ON a.id=p.asset_id JOIN stages s ON s.asset_id=a.id AND s.stage=${PrintStage.stageId} AND s.state=1 WHERE a.visibility=0 AND a.platform_id IS NOT NULL';

  /// 새로 묶었으면 true. [stop]이 true를 돌려주면 하던 데까지만 저장하고 그만둔다.
  Future<bool> run({bool Function()? stop}) async {
    if (!await _digests(stop) || (stop?.call() ?? false)) return false;
    final mark = await _mark();
    if (mark == null || mark == await db.setting('similar')) return false;
    final rows = await db.customSelect('''SELECT a.id, p.hash, p.quality, p.sharpness, NULLIF(p.digest,'') digest, a.taken_at, a.width, a.height, a.size, a.latitude, a.longitude, ${AlbumFilter.isScreenshot} shot
      $_ready AND a.id NOT IN (SELECT asset_id FROM kept_apart) ORDER BY a.id''').get();
    final groups = await _compute([
      for (final r in rows)
        PrintInfo(id: r.read('id'), hash: r.read('hash'), quality: r.read('quality'), sharpness: r.read('sharpness'), digest: r.read('digest'), takenAt: r.read('taken_at'), width: r.read('width'), height: r.read('height'), size: r.read('size'), latitude: r.read('latitude'), longitude: r.read('longitude'), screenshot: r.read('shot')),
    ]);
    if (stop?.call() ?? false) return false;
    await db.transaction(() async {
      await db.delete(db.similars).go();
      await db.batch((b) => b.insertAll(db.similars, [for (final g in groups) for (final id in g.ids) SimilarsCompanion.insert(assetId: Value(id), groupId: g.ids.first, kind: g.kind, best: id == g.best)]));
      await db.putSetting('similar', mark);
    });
    return true;
  }

  static Future<List<SimilarGroup>> _compute(List<PrintInfo> photos) => photos.length < 500 ? Future.value(Grouping(photos).run()) : Isolate.run(() => Grouping(photos).run());

  /// 파일을 읽어 확인할 다음 사진들. 지문이 같은 사진은 prints_hash 색인으로 찾는다(CROSS JOIN이 순서를 고정한다). 아니면 사진마다 전체를 훑어 O(N²)가 된다.
  @visibleForTesting
  static const digestTodo = '''SELECT a.id, a.volume, a.platform_id pid $_ready AND p.digest IS NULL
        AND CASE WHEN a.size>0 THEN EXISTS (SELECT 1 FROM assets b WHERE b.size=a.size AND b.width=a.width AND b.height=a.height AND b.id<>a.id AND b.visibility=0)
          ELSE EXISTS (SELECT 1 FROM prints q CROSS JOIN assets b ON b.id=q.asset_id WHERE q.hash=p.hash AND b.width=a.width AND b.height=a.height AND b.id<>a.id AND b.visibility=0) END ORDER BY a.volume, a.id LIMIT 20''';

  /// 크기와 가로세로가 같은 사진만 파일 전체를 읽어 확인한다. 크기를 모르면(iOS) 지문이 똑같은 사진만 읽는다. 읽지 못하면 빈 값을 적어 되풀이하지 않는다.
  Future<bool> _digests(bool Function()? stop) async {
    while (true) {
      final rows = await db.customSelect(digestTodo).get();
      if (rows.isEmpty) return true;
      if ((stop?.call() ?? false) || await library.overheated()) return false;
      final volume = rows.first.read<String>('volume'), batch = [for (final r in rows) if (r.read<String>('volume') == volume) r];
      final found = await library.digests(volume, [for (final r in batch) r.read('pid')]);
      if (found.length != batch.length) throw StateError('파일 확인 결과 수가 다릅니다');
      await db.batch((b) {
        for (final (i, r) in batch.indexed) {
          final id = r.read<int>('id');
          b.update(db.prints, PrintsCompanion(digest: Value(found[i] ?? '')), where: (p) => p.assetId.equals(id));
        }
      });
    }
  }

  /// 묶기에 쓰는 값이 바뀌면 달라지는 표시. 아직 본 사진이 없으면 null이고, 있던 묶음을 그대로 둔다.
  Future<String?> _mark() async {
    final r = await db.customSelect('''SELECT COUNT(*) n, COALESCE(SUM(a.id),0) i, COALESCE(SUM((a.id*31+a.modified_at)%1000003*(a.size%10007+1)),0) m, COUNT(NULLIF(p.digest,'')) d,
      COALESCE(SUM(COALESCE(a.taken_at,0)%1000003),0) t, COUNT(a.latitude) g, (SELECT COUNT(*) FROM kept_apart) k $_ready''').getSingle();
    if (r.read<int>('n') == 0) return null;
    return [Grouping.version, for (final c in 'nimdtgk'.split('')) r.read<int>(c)].join('.');
  }
}
