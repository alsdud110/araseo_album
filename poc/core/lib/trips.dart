import 'dart:math' as math;
import 'geo.dart';

/// 분석에 쓰는 최소 메타데이터. [utc]는 절대 시각, [offsetMin]은 촬영지 시간대(모르면 null).
class Shot {
  Shot(this.id, this.utc, {this.lat, this.lon, this.offsetMin, this.isCamera = true});
  final String id;
  final DateTime utc;
  final double? lat, lon;
  final int? offsetMin;

  /// 스크린샷·메신저 저장 이미지는 false. 거주지와 여행 계산에서 뺀다.
  final bool isCamera;
  bool get hasGps => lat != null && lon != null && !(lat == 0 && lon == 0);
  int get localDay => utc.add(Duration(minutes: offsetMin ?? 540)).millisecondsSinceEpoch ~/ 86400000;
}

class TripConfig {
  const TripConfig({this.awayKm = 50, this.domesticGapDays = 3, this.abroadGapDays = 7, this.jumpKm = 100,
      this.jumpGapHours = 36, this.minOvernight = 10, this.minDay = 15, this.attachHours = 6});
  final double awayKm, jumpKm;
  final int domesticGapDays, abroadGapDays, jumpGapHours, minOvernight, minDay, attachHours;
}

class HomeSpan {
  HomeSpan(this.lat, this.lon, this.fromDay, this.toDay);
  final double lat, lon;
  int fromDay, toDay;
  bool activeOn(int d) => d >= fromDay && d <= toDay;
}

class Trip {
  Trip(this.shots, this.estimated);
  final List<Shot> shots;

  /// GPS가 없어 시간으로만 넣은 사진. 화면에 "시간으로 추정"이라고 표시해야 한다.
  final Set<String> estimated;
  DateTime get start => shots.first.utc;
  DateTime get end => shots.last.utc;
}

enum TripStatus { ok, notEnoughLocation }

class TripResult {
  TripResult(this.status, this.homes, this.trips);
  final TripStatus status;
  final List<HomeSpan> homes;
  final List<Trip> trips;
}

class _Cell { double lat = 0, lon = 0; int n = 0; final days = <int>{}; }

class TripDetector {
  TripDetector({this.config = const TripConfig(), required this.countryOf});
  final TripConfig config;
  final String Function(double lat, double lon) countryOf;

  TripResult detect(List<Shot> all) {
    final shots = [...all]..sort((a, b) => a.utc.compareTo(b.utc));
    final gps = _dropOutliers(shots.where((s) => s.isCamera && s.hasGps).toList());
    final homes = findHomes(gps);
    if (homes.isEmpty) return TripResult(TripStatus.notEnoughLocation, homes, const []);

    final groups = <List<Shot>>[];
    List<Shot>? cur;
    for (final s in gps) {
      if (!_isAway(s, homes)) { cur = null; continue; } // 집 근처 사진이 나오면 끊는다
      if (cur == null || _shouldSplit(cur, s)) groups.add(cur = []);
      cur.add(s);
    }
    final ids = {for (final s in gps) s.id};
    final trips = <Trip>[];
    for (final g in groups) {
      final days = g.map((s) => s.localDay).toSet().length;
      if (g.length < (days > 1 ? config.minOvernight : config.minDay)) continue;
      trips.add(_attachNoGps(g, shots, ids));
    }
    return TripResult(TripStatus.ok, homes, trips);
  }

  bool _isAway(Shot s, List<HomeSpan> homes) {
    final active = homes.where((h) => h.activeOn(s.localDay)).toList();
    final use = active.isEmpty ? [_closestInTime(homes, s.localDay)] : active;
    return use.every((h) => distanceM(h.lat, h.lon, s.lat!, s.lon!) > config.awayKm * 1000);
  }

  HomeSpan _closestInTime(List<HomeSpan> hs, int d) => hs.reduce((a, b) => _dayGap(a, d) <= _dayGap(b, d) ? a : b);
  int _dayGap(HomeSpan h, int d) => d < h.fromDay ? h.fromDay - d : math.max(0, d - h.toDay);

  bool _shouldSplit(List<Shot> cur, Shot s) {
    final last = cur.last, gap = s.utc.difference(last.utc);
    final abroad = countryOf(last.lat!, last.lon!) != 'KR' && countryOf(s.lat!, s.lon!) != 'KR';
    if (gap > Duration(days: abroad ? config.abroadGapDays : config.domesticGapDays)) return true;
    return gap > Duration(hours: config.jumpGapHours) && distanceM(last.lat!, last.lon!, s.lat!, s.lon!) > config.jumpKm * 1000;
  }

  /// 앞뒤와 모두 시속 1,000km를 넘게 떨어진 한 점은 GPS 오류로 본다.
  List<Shot> _dropOutliers(List<Shot> s) {
    bool fast(Shot a, Shot b) {
      final km = distanceM(a.lat!, a.lon!, b.lat!, b.lon!) / 1000;
      return km > 50 && km / math.max(b.utc.difference(a.utc).inSeconds.abs() / 3600, 1 / 3600) > 1000;
    }
    return [for (var i = 0; i < s.length; i++)
      if (!(i > 0 && i < s.length - 1 && fast(s[i - 1], s[i]) && fast(s[i], s[i + 1]))) s[i]];
  }

  /// 사진 수가 아니라 촬영 일수로 센다. 90일 이상 걸치고 그 기간 촬영일의 20% 이상이면 거주지.
  List<HomeSpan> findHomes(List<Shot> gps) {
    if (gps.isEmpty) return [];
    final cells = <_Cell>[];
    final grid = <(int, int), List<_Cell>>{};
    (int, int) key(double la, double lo) => ((la * 50).floor(), (lo * 50).floor()); // 약 2km 격자
    for (final s in gps) {
      final k = key(s.lat!, s.lon!);
      _Cell? c;
      for (var i = -1; i <= 1 && c == null; i++) {
        for (var j = -1; j <= 1 && c == null; j++) {
          for (final x in grid[(k.$1 + i, k.$2 + j)] ?? const <_Cell>[]) {
            if (distanceM(x.lat, x.lon, s.lat!, s.lon!) < 1500) { c = x; break; }
          }
        }
      }
      if (c == null) {
        c = _Cell()..lat = s.lat!..lon = s.lon!;
        cells.add(c); (grid[k] ??= []).add(c);
      }
      c.n++; c.days.add(s.localDay);
    }
    final allDays = {for (final s in gps) s.localDay}.toList()..sort();
    final homes = <HomeSpan>[];
    for (final c in cells) {
      final days = c.days.toList()..sort();
      // 182일 넘게 비면 다른 거주 기간으로 나눈다.
      var from = 0;
      for (var i = 1; i <= days.length; i++) {
        if (i < days.length && days[i] - days[i - 1] <= 182) continue;
        final a = days[from], b = days[i - 1], n = i - from;
        final total = allDays.where((d) => d >= a && d <= b).length;
        if (n >= 6 && b - a >= 90 && n >= total * 0.2) homes.add(HomeSpan(c.lat, c.lon, a, b));
        from = i;
      }
    }
    return homes;
  }

  Trip _attachNoGps(List<Shot> g, List<Shot> all, Set<String> gpsIds) {
    final w = Duration(hours: config.attachHours);
    final est = <String>{}, out = [...g];
    for (final s in all) {
      if (gpsIds.contains(s.id) || !s.isCamera || s.hasGps) continue;
      final before = g.any((x) => !x.utc.isAfter(s.utc) && s.utc.difference(x.utc) <= w);
      final after = g.any((x) => !x.utc.isBefore(s.utc) && x.utc.difference(s.utc) <= w);
      if (before && after) { est.add(s.id); out.add(s); }
    }
    out.sort((a, b) => a.utc.compareTo(b.utc));
    return Trip(out, est);
  }
}
