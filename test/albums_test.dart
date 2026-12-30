import 'package:araseo_album/core/database/albums.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/features/albums/labels.dart';
import 'package:araseo_album/features/albums/spots.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/geolocation/geo_worker.dart';
import 'package:araseo_album/services/geolocation/place_stage.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

int utc(int y, int m, int d, [int h = 12]) => DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

void main() {
  late AlbumDatabase db;
  late FakeLibrary lib;
  late DirectResolver geo;
  late AnalysisEngine engine;
  Map<int, int> versions = {1: 1, 2: 1};

  Future<void> run() async {
    await LibrarySync(db, lib, stages: versions).run(await lib.access());
    expect(await engine.run(), StopReason.finished);
  }

  Future<List<Object>> keys(Future<List<AlbumGroup>> f) async => [for (final g in await f) '${g.key} ${g.count}'];

  setUp(() {
    versions = {1: 1, 2: 1};
    db = AlbumDatabase(NativeDatabase.memory());
    lib = FakeLibrary();
    geo = DirectResolver();
    engine = AnalysisEngine(db, [MetadataStage(lib), PlaceStage(geo)]);
  });
  tearDown(() => db.close());

  test('스크린샷은 폴더와 파일 이름으로만 모은다', () async {
    lib.put(1, path: 'DCIM/Screenshots/');
    lib.put(2, path: 'Pictures/Screenshots/KakaoTalk/');
    lib.put(3, name: 'Screenshot_20261003.jpg');
    lib.put(4, name: '스크린샷 1.png');
    lib.put(5);
    lib.put(6, path: 'DCIM/MyScreenshotsOld/');
    await run();
    expect((await db.sections(const AlbumFilter(screenshots: true))).expand((s) => s.ids).toSet(), {1, 2, 3, 4});
  });

  group('날짜', () {
    test('찍은 곳의 시차로 날짜를 정한다', () async {
      // 가짜 사진첩은 +09:00을 준다. UTC 10월 3일 20시는 한국의 4일이다.
      lib.put(1, taken: utc(2026, 10, 3, 20));
      await run();
      expect(await keys(db.dates(DateUnit.day)), ['20261004 1']);
    });

    test('해·달·날 묶음과 기간의 양 끝', () async {
      for (final (i, (m, d)) in [(9, 30), (10, 1), (10, 31), (11, 1)].indexed) {
        lib.put(i + 1, taken: utc(2026, m, d, 3));
      }
      lib.put(9, taken: utc(2025, 1, 5, 3));
      await run();
      expect(await keys(db.dates(DateUnit.year)), ['2026 4', '2025 1']);
      expect(await keys(db.dates(DateUnit.month, filter: const AlbumFilter(from: 20260000, to: 20261231))), ['202611 1', '202610 2', '202609 1']);
      expect(await db.countOf(const AlbumFilter(from: 20261001, to: 20261031)), 2);
    });

    test('날짜를 모르는 사진은 따로 두고 파일 시각으로 채우지 않는다', () async {
      lib.put(1, modified: 1790000000);
      lib.put(2, taken: utc(2026, 10, 3, 3));
      await run();
      expect(await db.countOf(const AlbumFilter(noDate: true)), 1);
      expect([for (final s in await db.sections(const AlbumFilter())) s.day], [20261003, null]);
    });

    test('하루 안에서는 최근 사진이 앞이고, 숨긴 사진은 빠진다', () async {
      for (final h in [1, 5, 3]) {
        lib.put(h, taken: utc(2026, 10, 3, h));
      }
      await run();
      final ids = (await db.sections(const AlbumFilter())).single.ids;
      expect([for (final id in ids) (await db.byIds([id])).single.platformId], ['5', '3', '1']);
      lib.photos.remove(5);
      await run();
      expect((await db.sections(const AlbumFilter())).single.ids.length, 2);
    });

    test('계절: 겨울은 이듬해 2월까지, 윤년도 포함', () async {
      lib.put(1, taken: utc(2027, 12, 31, 3));
      lib.put(2, taken: utc(2028, 2, 29, 3));
      lib.put(3, taken: utc(2028, 3, 1, 3));
      await run();
      final (_, _, from, to) = seasons(2027).last;
      expect(await db.countOf(AlbumFilter(from: from, to: to)), 2);
    });

    test('표기', () {
      expect(rangeLabel(20261229, 20270102), '2026년 12월 29일 – 2027년 1월 2일');
      expect(visitLabel(20260503, 20261011), '2026년 5월 – 10월');
      expect(visitLabel(20261003, 20261003), '2026년 10월 3일 토요일');
      expect(visitLabel(null, null), '날짜를 몰라요');
    });
  });

  group('장소', () {
    test('나라, 지역, 도시로 나뉘고 한 사진이 날짜와 장소 앨범에 함께 들어간다', () async {
      lib.put(1, taken: utc(2026, 10, 3), lat: 33.458, lon: 126.942);
      lib.put(2, taken: utc(2026, 10, 3), lat: 37.5663, lon: 126.9779);
      lib.put(3, taken: utc(2026, 5, 3), lat: 10.2899, lon: 103.984);
      lib.put(4, taken: utc(2026, 5, 3), lat: null, lon: null);
      await run();
      expect([for (final g in await db.placeGroups(PlaceLevel.country)) '${g.name} ${g.count}'], ['대한민국 2', '베트남 1']);
      expect(await keys(db.placeGroups(PlaceLevel.region, country: 'KR')), ['서울특별시 1', '제주특별자치도 1']);
      expect(await keys(db.placeGroups(PlaceLevel.district, country: 'KR', region: '제주특별자치도')), ['서귀포시 1']);
      expect(await db.countOf(const AlbumFilter(country: 'KR', from: 20261003, to: 20261003)), 2);
      expect(await db.countOf(const AlbumFilter(noPlace: true)), 1);
    });

    test('파일을 다 읽기 전에도 앞부분의 장소가 나온다', () async {
      for (var i = 1; i <= 1200; i++) {
        lib.put(i, taken: utc(2026, 1, 1) + i);
      }
      await LibrarySync(db, lib, stages: versions).run(await lib.access());
      lib.onMeta = (_) {
        if (lib.metaCalls == 11) engine.stop();
      };
      await engine.run();
      expect(await db.countOf(const AlbumFilter(country: 'KR')), 500);
    });

    test('위치 권한을 나중에 받으면 장소도 다시 정한다', () async {
      lib.location = false;
      lib.put(1, taken: utc(2026, 1, 1));
      await run();
      expect(await db.countOf(const AlbumFilter(noPlace: true)), 1);
      lib.location = true;
      await run();
      expect(await db.countOf(const AlbumFilter(country: 'KR')), 1);
    });

    test('사진이 바뀌면 옛 장소가 남지 않는다', () async {
      lib.put(1, taken: utc(2026, 1, 1));
      await run();
      lib.put(1, taken: utc(2026, 1, 1), size: 5, modified: 5, lat: null, lon: null);
      await run();
      expect(await db.countOf(const AlbumFilter(noPlace: true)), 1);
    });

    test('판정 방법만 바뀌면 사진 파일을 다시 열지 않는다', () async {
      lib.put(1, taken: utc(2026, 1, 1));
      await run();
      final files = lib.metaCalls;
      versions = {1: 1, 2: 2};
      await LibrarySync(db, lib, stages: versions).run(await lib.access());
      await engine.run();
      expect([lib.metaCalls, geo.calls], [files, 2]);
    });

    test('기록 지우기는 장소와 붙인 이름까지 지운다', () async {
      lib.put(1, taken: utc(2026, 1, 1));
      await run();
      await db.nameSpot(37.5, 127, '우리 집', const []);
      await db.resetAnalysis();
      expect((await db.select(db.spotNames).get()).length, 1, reason: '다시 보기는 이름을 지우지 않는다');
      await db.wipe();
      expect([(await db.select(db.places).get()).length, (await db.select(db.spotNames).get()).length], [0, 0]);
    });
  });

  group('자주 간 곳', () {
    test('가까운 사진은 모으고 먼 사진은 나눈다', () async {
      for (var i = 0; i < 6; i++) {
        lib.put(i + 1, taken: utc(2026, 1, 1 + i), lat: 37.5 + i * .0003, lon: 127);
      }
      lib.put(10, taken: utc(2026, 2, 1), lat: 37.52, lon: 127);
      await run();
      final spots = groupSpots(await db.spotCells(const AlbumFilter(country: 'KR')), const []);
      expect([for (final s in spots) s.count], [6, 1]);
      expect(await db.countOf(AlbumFilter(cells: spots.first.key)), 6);
    });

    test('빈틈없이 이어진 길도 한 덩어리로 커지지 않고, 사진을 잃지 않는다', () {
      final cells = [for (var i = 0; i < 1000; i++) SpotCell(y: 5000, x: i, count: 1 + i % 3, latitude: 37, longitude: 127 + i * .002, cover: i)];
      final spots = groupSpots(cells, const []);
      expect(spots.every((s) => s.cells.length <= 9), isTrue);
      expect(spots.fold(0, (n, s) => n + s.cells.length), 1000);
    });

    test('이름은 사진이 늘어도 남고, 비우면 지워진다', () async {
      lib.put(1, taken: utc(2026, 1, 1), lat: 37.5001, lon: 127.0001);
      await run();
      Future<Spot> spot() async => groupSpots(await db.spotCells(const AlbumFilter()), await db.select(db.spotNames).get()).first;
      final s = await spot();
      await db.nameSpot(s.latitude, s.longitude, ' 할머니 댁 ', s.nameIds);
      for (var i = 2; i < 9; i++) {
        lib.put(i, taken: utc(2026, 1, i), lat: 37.5005, lon: 127.0005);
      }
      await run();
      expect([(await spot()).name, (await spot()).count], ['할머니 댁', 8]);
      final again = await spot();
      await db.nameSpot(again.latitude, again.longitude, '', again.nameIds);
      expect((await spot()).name, isNull);
    });
  });

  test('바뀔 때마다 읽되 1초에 한 번을 넘지 않는다', () async {
    var loads = 0;
    final sub = db.live(() async => ++loads, rest: const Duration(milliseconds: 200)).listen((_) {});
    for (var i = 0; i < 20; i++) {
      await db.into(db.spotNames).insert(SpotNamesCompanion.insert(latitude: 1, longitude: 1, name: '$i'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await sub.cancel();
    expect(loads, inInclusiveRange(2, 5));
  });

  testWidgets('앱에 들어 있는 자료를 별도 isolate에서 읽어 답한다', (t) async {
    await t.runAsync(() async {
      final w = GeoWorker();
      final r = await w.locate([(37.5663, 126.9779), null, (0, 0)]);
      expect(['${r[0]}', r[1], r[2]], ['대한민국 서울특별시 중구', null, null]);
      expect((await w.shapes('KR')).length, greaterThan(200));
      expect((await w.shapes('')).length, greaterThan(200));
      w.close();
    });
  });
}
