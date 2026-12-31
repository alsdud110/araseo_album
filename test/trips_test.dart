import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/core/database/trips.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/geolocation/place_stage.dart';
import 'package:araseo_album/services/trips/trip_detector.dart';
import 'package:araseo_album/services/trips/trip_finder.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

typedef At = (double, double, String);
const At seoul = (37.55, 126.97, 'KR'), busan = (35.16, 129.16, 'KR'), jeju = (33.45, 126.56, 'KR'), suwon = (37.26, 127.03, 'KR'), gangneung = (37.75, 128.88, 'KR'), hanoi = (21.03, 105.85, 'VN'), bangkok = (13.75, 100.5, 'TH');

void main() {
  var next = 0;
  setUp(() => next = 0);
  // 하루에 n장, 오전 10시부터 [every]분 간격
  List<Shot> day(int d, At? at, int n, {bool camera = true, int hour = 10, int every = 15}) => [
        for (var i = 0; i < n; i++) Shot(++next, d * 86400000 + (hour * 60 + i * every) * 60000, d, lat: at?.$1, lon: at?.$2, country: at?.$3 ?? '', camera: camera),
      ];
  List<Shot> home(At at, int from, int to, {int step = 4}) => [for (var d = from; d <= to; d += step) ...day(d, at, 2)];
  List<Found> run(List<Shot> s) => TripDetector(s).run();
  List<Found> trips(List<Shot> s) => [for (final f in run(s)) if (f.kind == TripKind.trip) f];

  group('찾기', () {
    test('집에서 먼 사흘을 여행으로 묶고 거리를 적는다', () {
      final t = trips([...home(seoul, 0, 200), for (final d in [101, 102, 103]) ...day(d, jeju, 10)]).single;
      expect([t.sure.length, t.km], [30, 457]);
    });
    test('집 사진 없이 이어진 두 여행은 나눈다', () => expect(trips([...home(seoul, 0, 100), ...home(seoul, 120, 220), ...day(104, busan, 12), ...day(105, busan, 12), ...day(107, hanoi, 12), ...day(108, hanoi, 12)]), hasLength(2)));
    test('한 여행에서 가까운 두 나라를 이어 가면 하나다', () => expect(trips([...home(seoul, 0, 100), ...home(seoul, 120, 220), ...day(104, hanoi, 12), ...day(105, bangkok, 12)]), hasLength(1)));
    test('이사한 옛집과 새집, 주말마다 가는 두 번째 집은 여행이 아니다', () {
      expect(trips([...home(seoul, 0, 200), ...home(busan, 201, 400)]), isEmpty);
      expect(trips([for (var w = 0; w < 30; w++) ...[...day(w * 7, seoul, 3), ...day(w * 7 + 5, busan, 16)]]), isEmpty);
    });
    test('반년에 네 번 넘게 가는 곳은 여행이 아니다', () {
      List<Shot> visits(List<int> at) => [...home(seoul, 0, 200, step: 1), for (final d in at) ...day(d, gangneung, 20)];
      expect(trips(visits([20, 60, 100, 140])), isEmpty);
      expect(trips(visits([20, 60, 100])), hasLength(3));
    });
    test('가까운 도시와 사진이 적은 당일 나들이는 여행이 아니다', () {
      expect(trips([...home(seoul, 0, 200), ...day(50, suwon, 20)]), isEmpty);
      expect(trips([...home(seoul, 0, 200), ...day(50, gangneung, 14)]), isEmpty);
      expect(trips([...home(seoul, 0, 200), ...day(50, gangneung, 15)]), hasLength(1));
    });
    test('위치 없는 사진은 앞뒤 6시간 안에 여행 사진이 있을 때만 짐작해 넣는다', () {
      final s = [...home(seoul, 0, 200), ...day(101, jeju, 10), ...day(102, jeju, 10)];
      final near = day(101, null, 1, hour: 11).single, night = day(101, null, 1, hour: 22).single, received = day(101, null, 1, hour: 11, camera: false).single;
      expect(trips([...s, near, night, received]).single.guessed, [near.id]);
    });
    test('튀는 GPS 한 점은 여행을 끊지 않는다', () => expect(trips([...home(seoul, 0, 200), ...day(101, jeju, 6), ...day(101, (0.5, 0.5, ''), 1, hour: 11, every: 1), ...day(102, jeju, 6)]).single.sure, hasLength(12)));
    test('위치가 없거나 기록이 짧으면 여행을 단정하지 않는다', () {
      expect(trips([for (var d = 0; d < 100; d++) ...day(d, null, 3)]), isEmpty);
      expect(trips([for (final d in [0, 1, 2]) ...day(d, jeju, 10)]), isEmpty);
    });
    test('평소보다 훨씬 많이 찍은 때는 이름 없는 묶음이 된다', () {
      final e = run([...home(seoul, 0, 200), ...day(50, seoul, 40, every: 2), ...day(62, null, 29, every: 2)]);
      expect([for (final f in e) (f.kind, f.sure.length)], [(TripKind.event, 40)]);
    });
    test('10만 장', () {
      final s = [for (var d = 0; d < 4000; d++) ...day(d, d % 250 > 246 ? jeju : seoul, 24), for (var d = 0; d < 4000; d++) ...day(d, null, 1, hour: 11)], w = Stopwatch()..start();
      final n = trips(s).length;
      // ignore: avoid_print
      print('여행 찾기 ${s.length}장(PC): ${w.elapsedMilliseconds}ms, $n건');
      expect(n, 16);
      expect(w.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });

  test('이름은 머문 날이 많은 곳으로 짓는다', () {
    DayPlace p(int d, String c, String n, String r, String x) => (day: d, country: c, countryName: n, region: r, district: x);
    String t(List<DayPlace> d, {int to = 20261005}) => tripTitle(TripKind.trip, 20261003, to, d);
    expect(t([p(1, 'KR', '대한민국', '제주특별자치도', '제주시'), p(2, 'KR', '대한민국', '제주특별자치도', '서귀포시')]), '제주 여행');
    expect(t([p(1, 'KR', '대한민국', '강원특별자치도', '강릉시'), p(2, 'KR', '대한민국', '강원특별자치도', '속초시')]), '강릉·속초 여행');
    expect(t([p(1, 'KR', '대한민국', '부산광역시', '해운대구')], to: 20261003), '부산 나들이');
    expect(t([p(1, 'KR', '대한민국', '경상북도', '포항시남구')]), '포항 여행');
    const jn = '전남광주통합특별시';
    expect(t([p(1, 'KR', '대한민국', jn, '순천시'), p(2, 'KR', '대한민국', jn, '담양군')]), '순천·담양 여행');
    expect(t([p(1, 'KR', '대한민국', jn, '동구'), p(2, 'KR', '대한민국', jn, '광산구')]), '광주 여행');
    expect(t([p(1, 'KR', '대한민국', jn, '')]), '전남광주 여행');
    expect(t([p(1, 'VN', '베트남', '끼엔장', 'Phú Quốc')]), '베트남 여행');
    expect(t([p(1, 'JP', '일본', '오사카부', '오사카')]), '오사카 여행');
    expect(t([p(1, 'FR', '프랑스', '', ''), p(2, 'IT', '이탈리아', '', '')]), '프랑스·이탈리아 여행');
    expect(t(const []), '10월 여행');
  });

  group('저장과 고치기', () {
    late AlbumDatabase db;
    late FakeLibrary lib;
    int at(int month, int day, [int minute = 0]) => DateTime.utc(2026, month, day, 3, minute).millisecondsSinceEpoch;
    setUp(() {
      db = AlbumDatabase(NativeDatabase.memory());
      lib = FakeLibrary();
      var id = 0;
      for (var i = 0; i < 40; i++) {
        lib.put(++id, taken: at(1, 1 + i * 4), lat: 37.55, lon: 126.97);
      }
      for (final d in [10, 11, 12]) {
        for (var i = 0; i < 8; i++) {
          lib.put(++id, taken: at(6, d, i), lat: 33.45, lon: 126.56);
        }
      }
      for (var i = 0; i < 16; i++) {
        lib.put(++id, taken: at(7, 20, i), lat: 35.16, lon: 129.16);
      }
    });
    tearDown(() => db.close());
    Future<bool> analyze() async {
      final stages = <AnalysisStage<Object?>>[MetadataStage(lib), PlaceStage(DirectResolver())];
      await LibrarySync(db, lib, stages: {for (final s in stages) s.id: s.version}).run(await lib.access());
      await AnalysisEngine(db, stages, overheated: lib.overheated).run();
      return TripFinder(db).run();
    }

    Future<List<String>> list() async => [for (final t in await db.tripList()) '${t.title} ${t.from % 10000}-${t.to % 10000} ${t.count}'];
    Future<TripInfo> jejuTrip() async => (await db.tripList()).firstWhere((t) => t.from ~/ 100 == 202606);

    test('찾은 여행을 보여 주고, 달라진 것이 없으면 다시 찾지 않고, 새 사진은 같은 번호의 여행에 들어온다', () async {
      expect(await analyze(), isTrue);
      expect(await list(), ['부산 나들이 720-720 16', '제주 여행 610-612 24']);
      final id = (await jejuTrip()).id;
      expect(await analyze(), isFalse);
      lib.put(900, taken: at(6, 12, 30), lat: 33.45, lon: 126.56);
      expect(await analyze(), isTrue);
      final t = await jejuTrip();
      expect([t.id, t.count], [id, 25]);
      expect([for (final d in await db.tripDays(id)) '${d.day} ${d.place} ${d.ids.length}'], ['20260610 제주시 8', '20260611 제주시 8', '20260612 제주시 9']);
    });
    test('처음 읽는 동안 최근 여행부터 나오고, 다 읽은 뒤에는 다시 읽어도 사라지지 않는다', () async {
      // 여행 뒤로 200장, 그 앞으로 800장
      for (var i = 0; i < 200; i++) {
        lib.put(1000 + i, taken: at(8, 1 + i ~/ 2, i), lat: 37.55, lon: 126.97);
      }
      for (var i = 0; i < 800; i++) {
        lib.put(2000 + i, taken: DateTime.utc(2025, 12, 31 - i, 3).millisecondsSinceEpoch, lat: 37.55, lon: 126.97);
      }
      final stages = <AnalysisStage<Object?>>[MetadataStage(lib), PlaceStage(DirectResolver())];
      await LibrarySync(db, lib, stages: {for (final s in stages) s.id: s.version}).run(await lib.access());
      final engine = AnalysisEngine(db, stages), seen = <List<String>>[];
      final left = <int>[];
      await engine.run(onRound: () async {
        await TripFinder(db).run();
        seen.add(await list());
        left.add((await db.progress([1, 2])).pending);
      });
      const both = ['부산 나들이 720-720 16', '제주 여행 610-612 24'];
      expect([seen[0], seen[1]], [isEmpty, both]);
      expect(left[1], greaterThan(600), reason: '다 읽기 전에 나온다');
      await TripFinder(db).run();
      expect([await list(), (await db.setting('trips'))!.startsWith('p')], [both, false]);
      await db.resetAnalysis();
      expect(await TripFinder(db).run(), isFalse);
      expect(await list(), hasLength(2));
    });
    test('이름을 바꾸면 다시 찾아도 남고, 새 사진은 넣지 않고 물어본다', () async {
      await analyze();
      final id = (await jejuTrip()).id;
      await db.renameTrip(id, ' 첫 제주 ');
      lib.put(900, taken: at(6, 12, 30), lat: 33.45, lon: 126.56);
      await analyze();
      var t = await jejuTrip();
      expect([t.title, t.count, t.suggested, (await db.tripSuggestions(id)).length], ['첫 제주', 24, 1, 1]);
      final undo = await db.answerSuggestions(id, add: true);
      t = await jejuTrip();
      expect([t.count, t.suggested], [25, 0]);
      await undo();
      expect((await jejuTrip()).suggested, 1);
      await db.answerSuggestions(id, add: false);
      lib.put(901, taken: at(1, 2), lat: 37.55, lon: 126.97);
      await analyze();
      expect([(await jejuTrip()).suggested, (await jejuTrip()).count], [0, 24]);
      await db.renameTrip(id, '');
      expect((await jejuTrip()).title, '제주 여행');
    });
    test('나누기, 되돌리기, 합치기. 나눈 여행의 새 사진은 시간이 가까운 쪽에 묻는다', () async {
      await analyze();
      final id = (await jejuTrip()).id, before = await list();
      final undo = await db.splitTrip(id, [20260611, 20260612]);
      expect(await list(), ['부산 나들이 720-720 16', '제주 나들이 612-612 8', '제주 나들이 611-611 8', '제주 나들이 610-610 8']);
      await undo();
      expect(await list(), before);
      await db.splitTrip(id, [20260612]);
      lib.put(900, taken: at(6, 12, 30), lat: 33.45, lon: 126.56);
      await analyze();
      expect([for (final t in await db.tripList()) t.suggested], [0, 1, 0]);
      final other = (await db.tripList())[1].id;
      final back = await db.mergeTrips(id, other);
      expect(await list(), before);
      await back();
      expect(await list(), hasLength(3));
    });
    test('사진 빼기, 옮기기, 여행이 아니에요가 다시 분석해도 지켜진다', () async {
      await analyze();
      final jeju = await jejuTrip(), busan = (await db.tripList()).first, photos = (await db.tripDays(jeju.id)).first.ids;
      await db.removeFromTrip(jeju.id, photos[0]);
      await db.moveToTrip(jeju.id, busan.id, photos[1]);
      await db.resetAnalysis();
      await db.putSettingOrRemove('trips', null);
      await analyze();
      expect({for (final t in await db.tripList()) t.id: (t.count, t.suggested)}, {jeju.id: (22, 0), busan.id: (17, 0)});
      await db.dropTrip(jeju.id);
      lib.put(900, taken: at(6, 12, 30), lat: 33.45, lon: 126.56);
      await analyze();
      expect([for (final t in await db.tripList()) t.id], [busan.id]);
      await db.wipe();
      expect(await db.select(db.trips).get(), isEmpty);
    });
    test('위치 없는 사진은 카메라 폴더의 것만, 아이폰은 HEIC만 짐작해 넣는다', () async {
      lib.put(900, taken: at(6, 11, 3), lat: null, lon: null);
      lib.put(901, taken: at(6, 11, 3), lat: null, lon: null, path: 'Pictures/KakaoTalk/');
      lib.put(902, taken: at(6, 11, 3), lat: null, lon: null, path: '', mime: 'image/heic');
      lib.put(903, taken: at(6, 11, 3), lat: null, lon: null, path: '', mime: 'image/jpeg');
      await analyze();
      final t = await jejuTrip();
      expect([t.count, t.guessed], [26, 2]);
    });
  });
}
