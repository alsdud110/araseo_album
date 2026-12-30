import 'dart:math';
import 'package:poc_core/trips.dart';
import 'package:test/test.dart';

/// 합성 시나리오. 규칙이 의도대로 동작하는지만 보며, 실제 사진첩 품질의 근거가 아니다.
const seoul = (37.55, 126.99), busan = (35.16, 129.16), jeju = (33.45, 126.56), gangneung = (37.75, 128.90), danang = (16.06, 108.22), suwon = (37.26, 127.03), daejeon = (36.35, 127.38);
final t0 = DateTime.utc(2026, 1, 1, 3);
var _id = 0;
final _r = Random(7);
List<Shot> day(int d, (double, double) at, int n, {bool gps = true, bool camera = true, int offset = 540, int startH = 0}) => [
      for (var i = 0; i < n; i++)
        Shot('${_id++}', t0.add(Duration(days: d, hours: startH, minutes: i * 20)),
            lat: gps ? at.$1 + (_r.nextDouble() - .5) * .008 : null, lon: gps ? at.$2 + (_r.nextDouble() - .5) * .008 : null, offsetMin: offset, isCamera: camera)
    ];
List<Shot> home((double, double) at, int from, int to, {Set<int> skip = const {}}) => [for (var d = from; d < to; d += 3) if (!skip.contains(d)) ...day(d, at, 2)];
Iterable<int> span(int a, int b) => [for (var i = a; i <= b; i++) i];

TripResult run(List<Shot> s) => TripDetector(countryOf: (la, lo) => la > 33 && la < 39 && lo > 124 && lo < 132 ? 'KR' : 'XX').detect(s);

void main() {
  test('해외 여행 하나', () {
    final r = run([...home(seoul, 0, 200, skip: span(100, 105).toSet()), for (final d in span(100, 104)) ...day(d, danang, 6, offset: 420)]);
    expect(r.trips.length, 1); expect(r.trips.single.shots.length, 30);
  });
  test('집 사진 없이 이어진 두 여행은 나눈다', () {
    final r = run([...home(seoul, 0, 200, skip: span(100, 110).toSet()), for (final d in [100, 101]) ...day(d, busan, 8), for (final d in [104, 105]) ...day(d, jeju, 8)]);
    expect(r.trips.length, 2);
  });
  test('이사: 옛집과 새집은 여행이 아니다', () {
    final r = run([...home(seoul, 0, 180), ...home(busan, 181, 400)]);
    expect(r.homes.length, 2); expect(r.trips, isEmpty);
  });
  test('두 거점 생활은 여행이 아니다', () {
    final s = <Shot>[for (var d = 0; d < 200; d++) ...day(d, d % 7 < 5 ? daejeon : seoul, 3)];
    expect(run(s).trips, isEmpty);
  });
  test('같은 생활권 이동은 여행이 아니다', () => expect(run([...home(seoul, 0, 200), ...day(50, suwon, 20)]).trips, isEmpty));
  test('당일 나들이는 15장 이상만', () {
    expect(run([...home(seoul, 0, 200), ...day(50, gangneung, 16, startH: 1)]).trips.length, 1);
    expect(run([...home(seoul, 0, 200), ...day(50, gangneung, 14, startH: 1)]).trips, isEmpty);
  });
  test('GPS 없는 카메라 사진은 추정으로 넣고, 받은 사진과 스크린샷은 넣지 않는다', () {
    final no = day(100, jeju, 3, gps: false, startH: 1), recv = day(100, jeju, 3, gps: false, camera: false, startH: 1);
    final r = run([...home(seoul, 0, 200, skip: span(99, 103).toSet()), for (final d in [100, 101]) ...day(d, jeju, 12), ...no, ...recv]);
    final t = r.trips.single;
    expect(t.estimated, no.map((s) => s.id).toSet()); expect(t.shots.length, 27);
  });
  test('GPS가 전혀 없으면 위치 부족으로 알린다', () => expect(run([for (var d = 0; d < 100; d++) ...day(d, seoul, 3, gps: false)]).status, TripStatus.notEnoughLocation));
  test('단발 GPS 오류는 여행을 끊지 않는다', () {
    final trip = [for (final d in [100, 101, 102]) ...day(d, jeju, 10)];
    final bad = Shot('bad', trip[5].utc.add(const Duration(minutes: 5)), lat: seoul.$1, lon: seoul.$2);
    expect(run([...home(seoul, 0, 200, skip: span(99, 104).toSet()), ...trip, bad]).trips.length, 1);
  });
  test('집을 추정할 수 없는 짧은 사진첩은 여행을 단정하지 않는다', () => expect(run([for (final d in [0, 1, 2]) ...day(d, jeju, 10)]).status, TripStatus.notEnoughLocation));
  test('입력 순서와 무관하고 10만 장을 처리한다(PC 참고값)', () {
    final s = [for (var y = 0; y < 5; y++) for (var d = 0; d < 365; d++) ...day(y * 365 + d, d % 60 < 4 ? jeju : seoul, 55)];
    final sw = Stopwatch()..start(); final a = run(s); print('${s.length}장 ${sw.elapsedMilliseconds}ms, 여행 ${a.trips.length}');
    expect(run([...s]..shuffle(Random(1))).trips.map((t) => t.shots.length), a.trips.map((t) => t.shots.length));
  });
}
