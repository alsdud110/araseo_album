import 'dart:io';

import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/photo_library/photo_library.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

void main() {
  late AlbumDatabase db;
  late FakeLibrary lib;
  late AnalysisEngine engine;
  Map<int, int> versions = {1: 1};

  Future<SyncReport> sync() async => LibrarySync(db, lib, stages: versions, pageSize: 7).run(await lib.access());
  Future<Asset> asset(String name) => (db.select(db.assets)..where((a) => a.name.equals(name))).getSingle();
  Future<Counts> counts() => db.watchCounts(1).first;
  Future<int> vis(Visibility v) async => (await (db.select(db.assets)..where((a) => a.visibility.equalsValue(v))).get()).length;

  setUp(() {
    versions = {1: 1};
    db = AlbumDatabase(NativeDatabase.memory());
    lib = FakeLibrary();
    engine = AnalysisEngine(db, [MetadataStage(lib)], overheated: lib.overheated);
    for (var i = 1; i <= 120; i++) {
      lib.put(i, taken: i * 1000);
    }
  });
  tearDown(() => db.close());

  group('동기화', () {
    test('처음에는 전부, 다음에는 바뀐 것만', () async {
      expect((await sync()).added, 120);
      await engine.run();
      expect((await counts()).done, 120);
      final r = await sync();
      expect([r.full, r.added, r.changed, r.gone], [false, 0, 0, 0]);
      lib.put(200, taken: 5);
      lib.put(3, taken: 3000, size: 999, modified: 2);
      lib.photos.remove(7);
      final r2 = await sync();
      expect([r2.added, r2.changed, r2.gone], [1, 1, 1]);
      expect((await counts()).pending, 2);
      expect(await vis(Visibility.deleted), 1);
    });

    test('내용이 같으면(즐겨찾기 등) 다시 분석하지 않는다', () async {
      await sync();
      await engine.run();
      lib.put(5, taken: 5000);
      expect((await sync()).changed, 0);
      expect((await counts()).pending, 0);
    });

    test('일부 접근으로 줄면 숨기고, 돌아오면 결과가 그대로다', () async {
      await sync();
      await engine.run();
      lib
        ..scope = AccessScope.partial
        ..picked = {1, 2};
      await sync();
      expect([await vis(Visibility.visible), await vis(Visibility.hidden), await vis(Visibility.deleted)], [2, 118, 0]);
      lib.scope = AccessScope.none;
      await sync();
      expect(await vis(Visibility.visible), 0);
      lib.scope = AccessScope.full;
      final calls = lib.metaCalls;
      await sync();
      await engine.run();
      expect([(await counts()).done, lib.metaCalls], [120, calls]);
    });

    test('일부 접근 중 지운 사진은 전체 접근이 돌아오면 삭제로 확정된다', () async {
      await sync();
      lib
        ..scope = AccessScope.partial
        ..picked = {1};
      await sync();
      lib.photos.remove(9);
      lib.scope = AccessScope.full;
      await sync();
      expect([await vis(Visibility.deleted), await vis(Visibility.visible)], [1, 119]);
    });

    test('OS가 ID를 모두 다시 매겨도 앱 번호와 결과가 유지된다', () async {
      await sync();
      await engine.run();
      final before = (await asset('p50.jpg')).id;
      lib.renumber(1); // 옛 ID와 겹치게 하나씩 민다
      final r = await sync();
      expect([r.relinked, r.added, r.gone], [120, 0, 0]);
      final a = await asset('p50.jpg');
      expect([a.id, a.platformId, (await counts()).pending], [before, '51', 0]);
    });

    test('ID를 다시 잇는 도중에 꺼져도 다음 번에 마저 잇는다', () async {
      await sync();
      await engine.run();
      lib.renumber(1000);
      final s = LibrarySync(db, lib, stages: versions, pageSize: 7);
      var n = 0;
      final flaky = _FailAfter(lib, () => ++n > 5);
      await expectLater(LibrarySync(db, flaky, stages: versions, pageSize: 7).run(await lib.access()), throwsStateError);
      final r = await s.run(await lib.access());
      expect(r.full, isTrue);
      expect([(await db.select(db.assets).get()).length, (await counts()).done], [120, 120]);
    });

    test('특징이 같은 후보가 둘이면 잇지 않고 새 사진으로 본다', () async {
      lib.photos.clear();
      lib.put(1, name: 'same.jpg');
      lib.put(2, name: 'same.jpg');
      await sync();
      lib.renumber(10);
      final r = await sync();
      expect([r.relinked, r.added, await vis(Visibility.visible)], [0, 2, 2]);
    });

    test('SD 카드를 뺐다 꽂아도 결과가 남는다', () async {
      await sync();
      await engine.run();
      lib.mounted = false;
      await sync();
      expect(await vis(Visibility.detached), 120);
      lib.mounted = true;
      await sync();
      expect((await counts()).done, 120);
    });
  });

  group('분석 큐', () {
    test('멈췄다 이어서 하면 누락도 중복도 없다', () async {
      await sync();
      final seen = <String>[];
      lib.onMeta = (ids) {
        seen.addAll(ids);
        if (seen.length < 100) engine.stop();
      };
      expect(await engine.run(), StopReason.paused);
      expect((await counts()).done, 50);
      expect(await engine.run(), StopReason.finished);
      expect([seen.length, seen.toSet().length], [120, 120]);
      expect(seen.first, '120', reason: '최근 사진부터');
    });

    test('동시에 불러도 하나만 돈다', () async {
      await sync();
      await Future.wait([engine.run(), engine.run(), engine.run()]);
      expect(lib.metaCalls, 3);
    });

    test('앱을 죽이는 사진 한 장만 실패로 남고 나머지는 끝난다', () async {
      await sync();
      lib.onMeta = (ids) {
        if (ids.contains('90')) throw StateError('앱이 죽은 상황');
      };
      var deaths = 0;
      while (true) {
        try {
          if (await engine.run() == StopReason.finished) break;
        } on StateError {
          deaths++;
          engine = AnalysisEngine(db, [MetadataStage(lib)]);
        }
        expect(deaths, lessThan(10));
      }
      final c = await counts();
      expect([c.done, c.failed, deaths], [119, 1, 3]);
      lib.onMeta = null;
      await db.retryFailed();
      await engine.run();
      expect((await counts()).done, 120);
    });

    test('읽지 못한 사진은 사유만 남는다', () async {
      lib.put(300, taken: 1, error: 'unreadable');
      await sync();
      await engine.run();
      final c = await counts();
      expect([c.done, c.failed], [120, 1]);
    });

    test('뜨거우면 쉰다', () async {
      await sync();
      lib.hot = true;
      expect(await engine.run(), StopReason.overheated);
      expect((await counts()).done, 0);
    });

    test('처리하는 동안 사진이 바뀌면 옛 결과를 버린다', () async {
      lib.photos.clear();
      lib.put(1, taken: 1, lat: 10, lon: 10);
      await sync();
      var once = true;
      final stage = _Slow(lib, () async {
        if (!once) return;
        once = false;
        lib.put(1, taken: 1, size: 777, modified: 9, lat: 20, lon: 20);
        await sync();
      });
      await AnalysisEngine(db, [stage]).run();
      final a = await asset('p1.jpg');
      expect([a.size, a.latitude, (await counts()).done], [777, 20.0, 1]);
    });

    test('버전이 오르면 다시 하고, 새 단계는 줄을 세운다', () async {
      await sync();
      await engine.run();
      versions = {1: 2, 2: 1};
      await sync();
      expect((await counts()).pending, 120);
      expect((await db.watchCounts(2).first).pending, 120);
    });
  });

  group('메타데이터', () {
    test('위치 권한이 없으면 (0,0)을 저장하지 않고, 권한을 받으면 한 번만 다시 읽는다', () async {
      lib.location = false;
      await sync();
      await engine.run();
      expect((await counts()).noPlace, 120);
      lib.location = true;
      await sync();
      expect((await counts()).pending, 120);
      await engine.run();
      expect((await counts()).noPlace, 0);
      await sync();
      expect((await counts()).pending, 0);
    });

    test('OS가 촬영일을 모르면 파일 값을 쓰고, 다음 동기화가 지우지 않는다', () async {
      lib.put(400, fileTaken: 1600000000000);
      lib.put(401, taken: 777, fileTaken: 1600000000000);
      await sync();
      await engine.run();
      lib.put(400, fileTaken: 1600000000000);
      await sync();
      final a = await asset('p400.jpg');
      expect([a.takenAt, a.takenFromFile], [1600000000000, true]);
      expect((await asset('p401.jpg')).takenAt, 777);
    });

    test('말이 안 되는 촬영일', () {
      for (final t in [null, 0, -5, DateTime.utc(1980).millisecondsSinceEpoch, DateTime.utc(2200).millisecondsSinceEpoch]) {
        expect(MetadataStage.isRealTime(t), isFalse);
      }
    });

    test('말이 안 되는 좌표', () {
      for (final (a, b) in [(0.0, 0.0), (91.0, 0.0), (0.0, 181.0), (double.nan, 1.0), (null, 1.0)]) {
        expect(MetadataStage.isRealPlace(a, b), isFalse);
      }
      expect(MetadataStage.isRealPlace(0, 100), isTrue);
    });
  });

  test('기록을 지우면 DB 파일에 사진 이름이 남지 않는다', () async {
    final dir = Directory.systemTemp.createTempSync('album');
    final d = AlbumDatabase.open(dir.path);
    lib.photos.clear();
    for (var i = 0; i < 300; i++) {
      lib.put(i, name: 'SECRETNAME$i.jpg');
    }
    await LibrarySync(d, lib, stages: versions).run(await lib.access());
    await d.putSetting('x', 'SECRETNAME');
    await d.wipe();
    expect((await d.watchCounts(1).first).total, 0);
    await d.close();
    for (final f in dir.listSync().whereType<File>()) {
      expect(String.fromCharCodes(f.readAsBytesSync()).contains('SECRETNAME'), isFalse, reason: f.path);
    }
    dir.deleteSync(recursive: true);
  });

  test('10만 장 부하(PC, 실기기 성능 아님)', () async {
    final dir = Directory.systemTemp.createTempSync('album');
    final d = AlbumDatabase.open(dir.path);
    lib = FakeLibrary();
    for (var i = 0; i < 100000; i++) {
      lib.put(i, taken: i * 60000);
    }
    final w = Stopwatch()..start();
    Future<int> step(Future<Object?> f) async {
      w.reset();
      await f;
      return w.elapsedMilliseconds;
    }

    final access = await lib.access();
    final first = await step(LibrarySync(d, lib, stages: versions).run(access));
    final again = await step(LibrarySync(d, lib, stages: versions).run(access));
    final e = AnalysisEngine(d, [MetadataStage(lib)]);
    lib.onMeta = (_) {
      if (lib.metaCalls == 100) e.stop();
    };
    final part = await step(e.run());
    final c = await step(d.watchCounts(1).first), recent = await step(d.watchRecent(60).first);
    // ignore: avoid_print
    print('색인 $first ms, 변경 없음 $again ms, 분석 저장 5천 장 $part ms, 집계 $c ms, 최근 $recent ms, DB ${File('${dir.path}/album.db').lengthSync() ~/ 1024} KB');
    expect((await d.watchCounts(1).first).done, 5000);
    await d.close();
    dir.deleteSync(recursive: true);
  }, timeout: const Timeout(Duration(minutes: 3)));
}

class _FailAfter extends FakeLibrary {
  _FailAfter(this.inner, this.fail);
  final FakeLibrary inner;
  final bool Function() fail;
  @override
  Future<List<PhotoVolume>> volumes() => inner.volumes();
  @override
  Future<Page<PhotoEntry>> entries(String volume, {String? cursor, int? since, int limit = 1000}) => fail() ? throw StateError('꺼짐') : inner.entries(volume, cursor: cursor, since: since, limit: limit);
}

class _Slow extends MetadataStage {
  _Slow(super.library, this.before);
  final Future<void> Function() before;
  @override
  Future<List<PhotoMeta>> process(String volume, List<Asset> photos) async {
    final r = await super.process(volume, photos);
    await before();
    return r;
  }
}
