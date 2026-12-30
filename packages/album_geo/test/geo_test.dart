import 'dart:io';
import 'dart:typed_data';

import 'package:album_geo/album_geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GeoLocator g;
  setUpAll(() {
    Uint8List f(String n) => File('assets/$n.bin').readAsBytesSync();
    g = GeoLocator(korea: f('kr_sgg'), countries: f('country'), admin1: f('admin1'), cities: f('cities'));
  });
  // 정답 파일은 경계 코드로 적혀 있다.
  late final byCode = {for (final r in g.korea) r.code: Place('KR', '', region: r.parent, district: r.name)};
  double rate(String file, bool Function(List<String>) use) {
    var ok = 0, n = 0;
    for (final r in File('test/data/$file').readAsLinesSync().map((l) => l.split(',')).where(use)) {
      n++;
      if (g.locate(double.parse(r[1]), double.parse(r[2])) == byCode[r[3]]) ok++;
    }
    // ignore: avoid_print
    print('$file $ok/$n');
    return ok / n;
  }

  test('내륙 99% 이상', () => expect(rate('land.csv', (_) => true), greaterThanOrEqualTo(.99)));
  test('해안 95% 이상', () => expect(rate('coast.csv', (r) => r[0] == 'in'), greaterThanOrEqualTo(.95)));

  test('표기', () {
    const cases = {
      '대한민국 경상북도 울릉군': (37.2426, 131.8645), // 독도
      '대한민국 제주특별자치도 서귀포시': (33.118, 126.267), // 마라도
      '대한민국 인천광역시 옹진군': (37.95, 124.67), // 백령도
      '대한민국 부산광역시 해운대구': (35.158, 129.16),
      '대만': (25.0340, 121.5645),
      '홍콩': (22.2819, 114.1589),
      '싱가포르': (1.2834, 103.8607),
      '북한': (37.97, 126.55),
      '중국': (40.124, 124.383), // 단둥
      '일본 오사카부 오사카 근처': (34.6873, 135.5259),
      '일본 나가사키현': (34.2, 129.29), // 쓰시마
      '베트남 다낭': (16.061, 108.247),
      '미국 하와이': (21.2766, -157.8278),
      '모나코': (43.7384, 7.4246),
    };
    for (final MapEntry(key: want, value: (a, b)) in cases.entries) {
      expect('${g.locate(a, b)}', startsWith(want));
    }
    expect('${g.locate(10.2899, 103.984)}', contains('푸꾸옥 근처'));
    expect('${g.locate(1.2834, 103.8607)}', '싱가포르');
  });

  test('바다 한가운데와 잘못된 좌표는 모름', () {
    for (final (a, b) in [(0.0, 0.0), (91.0, 0.0), (double.nan, 1.0), (30.0, -150.0), (36.0, 131.5)]) {
      expect(g.locate(a, b), isNull);
    }
  });

  test('바티칸', () => expect(g.locate(41.9022, 12.4539)?.country, '바티칸 시국'), skip: '원자료의 경계가 약 100m 조각뿐이라 이탈리아로 나온다');
}
