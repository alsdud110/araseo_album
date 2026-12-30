import 'dart:math' as math;

import 'package:album_geo/album_geo.dart' show distance;

import '../../core/database/database.dart';

/// 판정에 쓰는 사진 정보. [utc]는 밀리초, [day]는 찍은 곳의 날짜를 하루에 1씩 느는 수로 바꾼 값.
class Shot {
  const Shot(this.id, this.utc, this.day, {this.lat, this.lon, this.country = '', this.camera = true});
  final int id, utc, day;
  final double? lat, lon;
  final String country;

  /// 직접 찍은 사진으로 보이는가. 받은 사진과 스크린샷은 집과 여행 계산에서 뺀다.
  final bool camera;
  bool get hasGps => lat != null && lon != null;
}

/// 자주 찍는 동네와 그 기간. 이사를 다녔거나 두 곳에서 살면 여럿이다.
class HomeSpan {
  const HomeSpan(this.lat, this.lon, this.from, this.to);
  final double lat, lon;
  final int from, to;
}

/// 찾은 묶음 하나. [guessed]는 위치가 없어 앞뒤 사진으로 짐작해 넣은 사진, [km]는 자주 찍는 동네와의 거리.
class Found {
  Found(this.kind, this.sure, {this.guessed = const [], this.km});
  final TripKind kind;
  final List<int> sure, guessed;
  final int? km;
}

/// 자주 찍는 동네를 짐작하고, 거기서 먼 곳의 이어진 사진을 여행으로 묶는다. 수치는 실제 사진첩으로 조정하기 전의 처음 값이다.
class TripDetector {
  TripDetector(List<Shot> all) : shots = [...all]..sort((a, b) => a.utc != b.utc ? a.utc.compareTo(b.utc) : a.id - b.id);
  final List<Shot> shots;

  /// 판정 방법이나 기준을 바꾸면 올린다.
  static const version = 1;

  static const awayKm = 50, jumpKm = 100, routineKm = 25, routineTimes = 4, halfYear = 182;
  static const _hour = 3600 * 1000, _day = 24 * _hour;
  static const domesticGap = 3 * _day, abroadGap = 7 * _day, jumpGap = 36 * _hour, attach = 6 * _hour, longDays = 30;
  static const minOvernight = 10, minDay = 15;
  static const eventGap = 2 * _hour, minEvent = 30;

  List<HomeSpan> homes = const [];

  List<Found> run() {
    final gps = _dropOutliers([for (final s in shots) if (s.camera && s.hasGps) s]);
    homes = _findHomes(gps);
    final trips = homes.isEmpty ? <List<Shot>>[] : _dropRoutine(_groups(gps));
    final rest = [for (final s in shots) if (s.camera && !s.hasGps) s], used = <int>{}, out = <Found>[];
    for (final g in trips) {
      final guessed = _between(g, rest);
      used
        ..addAll([for (final s in g) s.id])
        ..addAll(guessed);
      out.add(Found(TripKind.trip, [for (final s in g) s.id], guessed: guessed, km: _median([for (final s in g) _homeKm(s).round()])));
    }
    return out..addAll(_events([for (final s in shots) if (s.camera && !used.contains(s.id)) s]));
  }

  List<List<Shot>> _groups(List<Shot> gps) {
    final groups = <List<Shot>>[];
    List<Shot>? cur;
    for (final s in gps) {
      if (_homeKm(s) <= awayKm) {
        cur = null; // 집 근처 사진이 나오면 끝난 것이다
        continue;
      }
      if (cur == null || _split(cur, s)) groups.add(cur = []);
      cur.add(s);
    }
    return [for (final g in groups) if (g.length >= (g.first.day == g.last.day ? minDay : minOvernight)) g];
  }

  bool _split(List<Shot> cur, Shot s) {
    final last = cur.last, gap = s.utc - last.utc, abroad = last.country != 'KR' && s.country != 'KR';
    if (gap > (abroad ? abroadGap : domesticGap)) return true;
    if (gap > jumpGap && distance(last.lat!, last.lon!, s.lat!, s.lon!) > jumpKm * 1000) return true;
    return s.day - cur.first.day >= longDays && s.country != last.country;
  }

  /// 그날 살던 동네(여럿이면 가장 가까운 곳)와의 거리. 기록이 빈 기간은 시간으로 가장 가까운 동네로 본다.
  double _homeKm(Shot s) {
    int away(HomeSpan h) => s.day < h.from ? h.from - s.day : math.max(0, s.day - h.to);
    final nearest = homes.map(away).reduce(math.min);
    return homes.where((h) => away(h) == nearest).map((h) => distance(h.lat, h.lon, s.lat!, s.lon!) / 1000).reduce(math.min);
  }

  /// 반년에 네 번 넘게 가는 곳은 여행이 아니라 자주 가는 곳이다.
  List<List<Shot>> _dropRoutine(List<List<Shot>> trips) {
    final at = [for (final g in trips) g[g.length ~/ 2]];
    bool routine(int i) => [for (final x in at) if ((x.day - at[i].day).abs() <= halfYear && distance(x.lat!, x.lon!, at[i].lat!, at[i].lon!) <= routineKm * 1000) x].length >= routineTimes;
    return [for (final (i, g) in trips.indexed) if (!routine(i)) g];
  }

  /// 앞뒤와 모두 시속 1,000km를 넘게 떨어진 한 점은 GPS 오류로 본다.
  static List<Shot> _dropOutliers(List<Shot> s) {
    bool fast(Shot a, Shot b) {
      final km = distance(a.lat!, a.lon!, b.lat!, b.lon!) / 1000;
      return km > 50 && km / math.max((b.utc - a.utc) / _hour, 1 / 3600) > 1000;
    }

    return [for (var i = 0; i < s.length; i++) if (i == 0 || i == s.length - 1 || !fast(s[i - 1], s[i]) || !fast(s[i], s[i + 1])) s[i]];
  }

  /// 사진 수가 아니라 찍은 날수로 센다. 90일 이상 걸치고 그동안 찍은 날의 20% 이상이면 자주 찍는 동네다.
  static List<HomeSpan> _findHomes(List<Shot> gps) {
    final cells = <(double, double, Set<int>)>[], grid = <(int, int), List<int>>{};
    for (final s in gps) {
      final y = (s.lat! * 50).floor(), x = (s.lon! * 50).floor(); // 약 2km 격자
      int? hit;
      for (var i = -1; i <= 1 && hit == null; i++) {
        for (var j = -1; j <= 1 && hit == null; j++) {
          for (final c in grid[(y + i, x + j)] ?? const <int>[]) {
            if (distance(cells[c].$1, cells[c].$2, s.lat!, s.lon!) < 1500) {
              hit = c;
              break;
            }
          }
        }
      }
      if (hit == null) {
        hit = cells.length;
        cells.add((s.lat!, s.lon!, {}));
        (grid[(y, x)] ??= []).add(hit);
      }
      cells[hit].$3.add(s.day);
    }
    final all = {for (final s in gps) s.day}.toList()..sort(), out = <HomeSpan>[];
    for (final (lat, lon, set) in cells) {
      if (set.length < 6) continue;
      final days = set.toList()..sort();
      var from = 0;
      for (var i = 1; i <= days.length; i++) {
        // 반년 넘게 비면 다른 시기로 나눈다.
        if (i < days.length && days[i] - days[i - 1] <= halfYear) continue;
        final a = days[from], b = days[i - 1], n = i - from;
        if (n >= 6 && b - a >= 90 && n >= (_lower(all, b + 1) - _lower(all, a)) * .2) out.add(HomeSpan(lat, lon, a, b));
        from = i;
      }
    }
    return out;
  }

  /// [sorted]에서 [v] 이상이 처음 나오는 자리
  static int _lower(List<int> sorted, int v) {
    var lo = 0, hi = sorted.length;
    while (lo < hi) {
      final m = (lo + hi) >> 1;
      sorted[m] < v ? lo = m + 1 : hi = m;
    }
    return lo;
  }

  /// 앞뒤 6시간 안에 이 여행의 사진이 모두 있는, 위치 없는 사진
  static List<int> _between(List<Shot> g, List<Shot> rest) {
    final at = [for (final s in g) s.utc], out = <int>[];
    for (var i = _lower([for (final s in rest) s.utc], at.first); i < rest.length && rest[i].utc <= at.last; i++) {
      final t = rest[i].utc, k = _lower(at, t);
      final after = at[k], before = after == t ? t : at[k - 1];
      if (t - before <= attach && after - t <= attach) out.add(rest[i].id);
    }
    return out;
  }

  /// 여행이 아닌데 짧은 동안 평소보다 훨씬 많이 찍은 때. 생일인지 결혼식인지는 사진만으로 알 수 없어 이름을 짓지 않는다.
  List<Found> _events(List<Shot> s) {
    final perDay = <int, int>{};
    for (final x in s) {
      perDay[x.day] = (perDay[x.day] ?? 0) + 1;
    }
    final need = math.max(minEvent, 3 * (_median(perDay.values.toList()) ?? 0)), out = <Found>[];
    var from = 0;
    for (var i = 1; i <= s.length; i++) {
      if (i < s.length && s[i].utc - s[i - 1].utc <= eventGap && s[i].day == s[from].day) continue;
      if (i - from >= need) out.add(Found(TripKind.event, [for (var k = from; k < i; k++) s[k].id]));
      from = i;
    }
    return out;
  }

  static int? _median(List<int> v) => v.isEmpty ? null : (v..sort())[v.length ~/ 2];
}
