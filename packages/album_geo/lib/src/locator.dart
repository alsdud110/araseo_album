import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'region.dart';

/// 국내: region=시도, district=시군구. 해외: region=주·성, district=25km 안의 대표 도시("근처"로 표시한다).
class Place {
  const Place(this.countryCode, this.country, {this.region = '', this.district = ''});
  final String countryCode, country, region, district;
  bool get isKorea => countryCode == 'KR';

  @override
  bool operator ==(Object other) => other is Place && other.countryCode == countryCode && other.region == region && other.district == district;
  @override
  int get hashCode => Object.hash(countryCode, region, district);
  @override
  String toString() => [country, region, if (district.isNotEmpty) isKorea ? district : '$district 근처'].where((s) => s.isNotEmpty).join(' ');
}

class Cities {
  Cities(this._b) : _d = ByteData.sublistView(_b), _n = ByteData.sublistView(_b).getUint32(4, Endian.little) {
    if (ascii.decode(_b.sublist(0, 4)) != 'ACT2') throw const FormatException('도시 파일이 아니다');
  }
  final Uint8List _b;
  final ByteData _d;
  final int _n;

  int _i32(int column, int i) => _d.getInt32(8 + (column * _n + i) * 4, Endian.little);
  int _lat(int i) => _i32(1, i);
  int get _cc => 8 + _n * 12;

  /// 이름은 고른 도시 하나만 읽는다. 20만 개를 문자열로 올리지 않는다.
  String _name(int i) {
    final off = _cc + _n * 2, base = off + (_n + 1) * 4;
    return utf8.decode(Uint8List.sublistView(_b, base + _d.getUint32(off + i * 4, Endian.little), base + _d.getUint32(off + i * 4 + 4, Endian.little)));
  }

  /// 가장 가까운 마을 대신 인구÷(1+(거리/5km)²)이 가장 큰 곳을 골라 알아볼 수 있는 이름을 준다.
  String near(double lat, double lon, String country, {double km = 25}) {
    if (country.length != 2) return '';
    final y = (lat * 1e5).round(), band = (km / 111.195 * 1e5).round(), c0 = country.codeUnitAt(0), c1 = country.codeUnitAt(1);
    var a = 0, b = _n;
    while (a < b) {
      final m = (a + b) >> 1;
      _lat(m) < y - band ? a = m + 1 : b = m;
    }
    var best = -1.0, hit = -1;
    for (var i = a; i < _n && _lat(i) <= y + band; i++) {
      if (_b[_cc + i * 2] != c0 || _b[_cc + i * 2 + 1] != c1) continue;
      final d = distance(lat, lon, _lat(i) / 1e5, _i32(0, i) / 1e5);
      if (d > km * 1000) continue;
      final score = (_i32(2, i) + 1) / (1 + math.pow(d / 5000, 2));
      if (score > best) {
        best = score;
        hit = i;
      }
    }
    return hit < 0 ? '' : _name(hit);
  }
}

/// 두 점 사이의 거리(m).
double distance(double la1, double lo1, double la2, double lo2) {
  const k = math.pi / 180;
  final a = math.pow(math.sin((la2 - la1) * k / 2), 2) + math.cos(la1 * k) * math.cos(la2 * k) * math.pow(math.sin((lo2 - lo1) * k / 2), 2);
  return 12742000 * math.asin(math.sqrt(math.min(1, a)));
}

class GeoLocator {
  GeoLocator({required Uint8List korea, required Uint8List countries, required Uint8List admin1, required Uint8List cities})
      : korea = Region.read(korea), countries = Region.read(countries), admin1 = Region.read(admin1), _cities = Cities(cities);
  final List<Region> korea, countries, admin1;
  final Cities _cities;

  /// 바닷가와 다리 위 사진을 가까운 육지에 붙이는 상한. 실제 사진으로 조정할 초기값이다.
  static const coastLimit = 3000.0;

  /// 주·성을 나누면 오히려 어색한 도시 국가
  static const _cityStates = {'SG', 'MC', 'VA', 'HK', 'MO'};

  /// 지도 한 장에 그릴 경계. 빈 값이면 세계의 나라들, 국내는 시군구, 해외는 주·성.
  List<Region> shapes(String country) => country.isEmpty ? countries : country == 'KR' ? korea : [for (final r in admin1) if (r.parent == country) r];

  /// 모르면 null. 억지로 붙이지 않는다.
  Place? locate(double lat, double lon) {
    if (!lat.isFinite || !lon.isFinite || lat.abs() > 90 || lon.abs() > 180 || (lat == 0 && lon == 0)) return null;
    final x = (lon * 1e5).round(), y = (lat * 1e5).round();
    for (final r in korea) {
      if (r.contains(x, y)) return _domestic(r);
    }
    for (final c in countries) {
      if (!c.contains(x, y)) continue;
      if (c.code != 'KR') return _abroad(c, x, y, lat, lon);
      break;
    }
    final k = _nearest(korea, x, y, coastLimit), c = _nearest(countries.where((c) => c.code != 'KR'), x, y, k?.$2 ?? coastLimit);
    return c != null ? _abroad(c.$1, x, y, lat, lon) : k != null ? _domestic(k.$1) : null;
  }

  static (Region, double)? _nearest(Iterable<Region> rs, int x, int y, double limit) {
    Region? hit;
    var best = limit;
    for (final r in rs) {
      final d = r.edgeDistance(x, y, best);
      if (d <= best) {
        best = d;
        hit = r;
      }
    }
    return hit == null ? null : (hit, best);
  }

  Place _domestic(Region r) => Place('KR', '대한민국', region: r.parent, district: r.name);

  Place _abroad(Region c, int x, int y, double lat, double lon) {
    if (_cityStates.contains(c.code)) return Place(c.code, c.name);
    final own = admin1.where((r) => r.parent == c.code);
    final a = own.where((r) => r.contains(x, y)).firstOrNull ?? _nearest(own, x, y, coastLimit)?.$1;
    return Place(c.code, c.name, region: a?.name ?? '', district: _cities.near(lat, lon, c.code));
  }
}
