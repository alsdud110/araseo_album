import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// 판정 근거. 사용자에게 추정임을 알리기 위해 결과와 함께 저장한다.
enum PlaceBasis { inside, nearestEdge, unknown }

class Place {
  const Place(this.countryCode, this.country,
      {this.region = '', this.district = '', this.code = '', this.nearCity = '', this.basis = PlaceBasis.inside});
  static const unknown = Place('', '', basis: PlaceBasis.unknown);

  /// 국내: region=시도, district=시군구. 해외: region=주·성, nearCity=25km 안의 가장 가까운 도시.
  final String countryCode, country, region, district, code, nearCity;
  final PlaceBasis basis;
  @override
  String toString() => [country, region, district, if (nearCity.isNotEmpty) '$nearCity 근처', basis.name].where((s) => s.isNotEmpty).join(' ');
}

class Region {
  Region(this.code, this.name, this.parent, this.rings) {
    for (final r in rings) {
      for (var i = 0; i < r.length; i += 2) {
        minX = math.min(minX, r[i]); maxX = math.max(maxX, r[i]);
        minY = math.min(minY, r[i + 1]); maxY = math.max(maxY, r[i + 1]);
      }
    }
  }
  final String code, name, parent;
  final List<Int32List> rings;
  int minX = 1 << 30, minY = 1 << 30, maxX = -(1 << 30), maxY = -(1 << 30);

  /// 짝수-홀수 규칙. 구멍과 여러 섬을 한 번에 처리한다.
  bool contains(int x, int y) {
    if (x < minX || x > maxX || y < minY || y > maxY) return false;
    var inside = false;
    for (final r in rings) {
      for (var i = 0, j = r.length - 2; i < r.length; j = i, i += 2) {
        final ya = r[i + 1], yb = r[j + 1];
        if ((ya > y) != (yb > y) && x < (r[j] - r[i]) * (y - ya) / (yb - ya) + r[i]) inside = !inside;
      }
    }
    return inside;
  }

  /// 경계까지의 거리(m). [limit]보다 멀면 infinity.
  double edgeDistance(int x, int y, double limit) {
    const mPerUnit = 1.11195;
    final kx = math.cos(y / 1e5 * math.pi / 180) * mPerUnit;
    final padY = limit / mPerUnit, padX = limit / math.max(kx, 0.01);
    if (x < minX - padX || x > maxX + padX || y < minY - padY || y > maxY + padY) return double.infinity;
    var best = double.infinity;
    for (final r in rings) {
      for (var i = 0, j = r.length - 2; i < r.length; j = i, i += 2) {
        final ax = (r[j] - x) * kx, ay = (r[j + 1] - y) * mPerUnit;
        final bx = (r[i] - x) * kx, by = (r[i + 1] - y) * mPerUnit;
        final dx = bx - ax, dy = by - ay, len = dx * dx + dy * dy;
        final t = len == 0 ? 0.0 : (-(ax * dx + ay * dy) / len).clamp(0.0, 1.0);
        final px = ax + t * dx, py = ay + t * dy, d = px * px + py * py;
        if (d < best) best = d;
      }
    }
    best = math.sqrt(best);
    return best <= limit ? best : double.infinity;
  }
}

class _Reader {
  _Reader(this.bytes) : d = ByteData.sublistView(bytes);
  final Uint8List bytes;
  final ByteData d;
  int p = 0;
  int u16() => d.getUint16((p += 2) - 2, Endian.little);
  int u32() => d.getUint32((p += 4) - 4, Endian.little);
  int i32() => d.getInt32((p += 4) - 4, Endian.little);
  String str() { final n = u16(); p += n; return utf8.decode(Uint8List.sublistView(bytes, p - n, p)); }
  void magic(String m) {
    if (ascii.decode(bytes.sublist(0, 4)) != m) throw FormatException('잘못된 파일: $m 아님');
    p = 4;
    if (u32() != 1) throw const FormatException('지원하지 않는 버전');
  }
}

List<Region> readRegions(Uint8List b) {
  final r = _Reader(b)..magic('AGEO');
  return List.generate(r.u32(), (_) {
    final code = r.str(), name = r.str(), parent = r.str();
    return Region(code, name, parent, List.generate(r.u16(), (_) {
      final n = r.u32() * 2, a = Int32List(n);
      for (var i = 0; i < n; i++) { a[i] = r.i32(); }
      return a;
    }));
  });
}

class Cities {
  Cities(Uint8List b) {
    final r = _Reader(b)..magic('ACTY');
    final n = r.u32();
    lon = Int32List(n); lat = Int32List(n); pop = Int32List(n); name = List.filled(n, ''); cc = List.filled(n, '');
    for (var i = 0; i < n; i++) {
      lon[i] = r.i32(); lat[i] = r.i32(); pop[i] = r.i32();
      cc[i] = r.str(); name[i] = r.str();
    }
  }
  late final Int32List lon, lat, pop;
  late final List<String> name, cc;

  /// 위도순 배열에서 [km] 띠만 훑는다. 다른 나라 도시는 쓰지 않는다.
  /// 가장 가까운 마을 대신 인구÷(1+(거리/5km)²)이 가장 큰 곳을 골라 알아볼 수 있는 도시 이름을 준다.
  String nearest(double la, double lo, String country, {double km = 25}) {
    final y = (la * 1e5).round(), band = (km / 111.195 * 1e5).round();
    var a = 0, b = lat.length;
    while (a < b) { final m = (a + b) >> 1; lat[m] < y - band ? a = m + 1 : b = m; }
    var best = -1.0; var out = '';
    for (var i = a; i < lat.length && lat[i] <= y + band; i++) {
      if (cc[i] != country) continue;
      final d = distanceM(la, lo, lat[i] / 1e5, lon[i] / 1e5);
      if (d > km * 1000) continue;
      final score = (pop[i] + 1) / (1 + math.pow(d / 5000, 2));
      if (score > best) { best = score; out = name[i]; }
    }
    return out;
  }
}

double distanceM(double la1, double lo1, double la2, double lo2) {
  const k = math.pi / 180;
  final a = math.pow(math.sin((la2 - la1) * k / 2), 2) +
      math.cos(la1 * k) * math.cos(la2 * k) * math.pow(math.sin((lo2 - lo1) * k / 2), 2);
  return 12742000 * math.asin(math.sqrt(math.min(1, a)));
}

class GeoLocator {
  GeoLocator({required this.kr, required this.countries, required this.admin1, required this.cities});
  final List<Region> kr, countries, admin1;
  final Cities? cities;

  /// 해안 보정 상한. 초기값이며 실제 사진으로 조정한다.
  static const coastLimit = 3000.0;

  static (Region, double)? _nearest(Iterable<Region> rs, int x, int y, double limit) {
    Region? hit; var best = limit;
    for (final r in rs) {
      final d = r.edgeDistance(x, y, best);
      if (d <= best) { best = d; hit = r; }
    }
    return hit == null ? null : (hit, best);
  }

  Place locate(double lat, double lon) {
    // (0,0)과 범위 밖 좌표는 잘못된 메타데이터로 본다.
    if (!lat.isFinite || !lon.isFinite || lat.abs() > 90 || lon.abs() > 180 || (lat == 0 && lon == 0)) return Place.unknown;
    final x = (lon * 1e5).round(), y = (lat * 1e5).round();
    for (final r in kr) { if (r.contains(x, y)) return _kr(r, PlaceBasis.inside); }
    for (final c in countries) {
      if (!c.contains(x, y)) continue;
      if (c.code != 'KR') return _abroad(c, x, y, lat, lon, PlaceBasis.inside);
      break;
    }
    final k = _nearest(kr, x, y, coastLimit);
    final c = _nearest(countries.where((c) => c.code != 'KR'), x, y, k?.$2 ?? coastLimit);
    if (c != null) return _abroad(c.$1, x, y, lat, lon, PlaceBasis.nearestEdge);
    if (k != null) return _kr(k.$1, PlaceBasis.nearestEdge);
    return Place.unknown;
  }

  Place _kr(Region r, PlaceBasis b) => Place('KR', '대한민국', region: r.parent, district: r.name, code: r.code, basis: b);

  Place _abroad(Region c, int x, int y, double lat, double lon, PlaceBasis b) {
    final own = admin1.where((r) => r.parent == c.code);
    Region? a;
    for (final r in own) { if (r.contains(x, y)) { a = r; break; } }
    a ??= _nearest(own, x, y, coastLimit)?.$1;
    return Place(c.code, c.name, region: a?.name ?? '', code: a?.code ?? '', nearCity: cities?.nearest(lat, lon, c.code) ?? '', basis: b);
  }
}
