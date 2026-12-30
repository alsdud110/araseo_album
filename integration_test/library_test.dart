import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/photo_library/channel_photo_library.dart';
import 'package:araseo_album/services/photo_library/photo_library.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// 실제 MediaStore를 읽는다. 사진이 있어야 하고, 실행하는 동안 아래 명령으로 권한을 준다.
/// adb shell pm grant com.araseoalbum.app android.permission.READ_MEDIA_IMAGES (ACCESS_MEDIA_LOCATION도)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const lib = ChannelPhotoLibrary();

  testWidgets('네이티브 창구가 약속대로 답한다', (t) async {
    await t.runAsync(() async {
      for (var i = 0; i < 120; i++) {
        final a = await lib.access();
        if (a.scope == AccessScope.full && a.location) break;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
      expect((await lib.access()).scope, AccessScope.full, reason: '권한이 없다');
      final v = (await lib.volumes()).first;
      expect(v.version, isNotEmpty);

      final all = <String>[];
      String? cursor;
      do {
        final p = await lib.ids(v.name, cursor: cursor, limit: 37);
        all.addAll(p.items);
        cursor = p.next;
      } while (cursor != null);
      expect(all, isNotEmpty);
      expect(all.toSet().length, all.length, reason: '쪽 사이 중복');
      final first = await lib.entries(v.name, limit: 5);
      expect([for (final e in first.items) e.id], all.take(5).toList());
      expect((await lib.entries(v.name, since: v.generation)).items, isEmpty);

      final meta = await lib.readMeta(v.name, [all.first, '999999999', all.last]);
      expect([meta.length, meta[0].error, meta[1].error != null, meta[2].error], [3, null, true, null]);
      expect(meta.first.locationRead, isTrue);
      expect((await lib.thumbnail(v.name, all.first, 256)).take(2), [0xFF, 0xD8]);
      await expectLater(lib.thumbnail(v.name, '999999999', 256), throwsA(isA<PlatformException>()));
      final vectors = await lib.embed(v.name, [all.first, '999999999', all.first]);
      expect([vectors[0].vector?.length, vectors[1].error != null, vectors[2].vector], [768, true, vectors[0].vector], reason: '같은 사진은 같은 벡터여야 한다');
      expect(await lib.dataDirectory(), endsWith('no_backup'));
      expect(await lib.overheated(), isFalse);

      final db = AlbumDatabase(NativeDatabase.memory());
      await LibrarySync(db, lib, stages: {1: 1}).run(await lib.access());
      expect(await AnalysisEngine(db, [const MetadataStage(lib)]).run(), StopReason.finished);
      final c = await db.counts(1);
      expect([c.total, c.done, c.failed], [all.length, all.length, 0]);
      await db.close();
    });
  });
}
