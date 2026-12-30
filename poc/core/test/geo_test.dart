import 'dart:io';
import 'package:poc_core/geo.dart';
import 'package:test/test.dart';

void main() {
  late GeoLocator g;
  setUpAll(() {
    List<Region> r(String f) => readRegions(File('assets/$f').readAsBytesSync());
    g = GeoLocator(kr: r('kr_sgg.bin'), countries: r('country.bin'), admin1: r('admin1.bin'), cities: Cities(File('assets/cities.bin').readAsBytesSync()));
  });
  List<List<String>> csv(String f) => File('test/data/$f').readAsLinesSync().map((l) => l.split(',')).toList();

  test('내륙 시군구 99% 이상', () {
    final ok = <String, int>{}, n = <String, int>{};
    for (final r in csv('land.csv')) {
      n.update(r[0], (v) => v + 1, ifAbsent: () => 1);
      if (g.locate(double.parse(r[1]), double.parse(r[2])).code == r[3]) ok.update(r[0], (v) => v + 1, ifAbsent: () => 1);
    }
    for (final k in n.keys) { print('내륙 $k ${ok[k]}/${n[k]} = ${(100 * ok[k]! / n[k]!).toStringAsFixed(2)}%'); }
    expect(ok.values.reduce((a, b) => a + b) / n.values.reduce((a, b) => a + b), greaterThanOrEqualTo(.99));
  });

  test('해안: 경계 안의 점 95% 이상', () {
    final rows = csv('coast.csv').where((r) => r[0] == 'in').toList();
    final ok = rows.where((r) => g.locate(double.parse(r[1]), double.parse(r[2])).code == r[3]).length;
    print('해안(안) $ok/${rows.length} = ${(100 * ok / rows.length).toStringAsFixed(2)}%');
    expect(ok / rows.length, greaterThanOrEqualTo(.95));
  });

  test('해안: 경계 밖의 점(참고, GeoNames 소속 기준)', () {
    var ok = 0, none = 0; final bad = <String>[];
    final rows = csv('coast.csv').where((r) => r[0] == 'out').toList();
    for (final r in rows) {
      final p = g.locate(double.parse(r[1]), double.parse(r[2]));
      if (p.basis == PlaceBasis.unknown) { none++; continue; }
      final t = r[4].split(' ').last;
      p.district == t || p.district.startsWith(t) || t.startsWith(p.district) ? ok++ : bad.add('${r[5]} $t/$p');
    }
    print('해안(밖) 일치 $ok, 미상 $none, 불일치 ${bad.length} / ${rows.length}\n  ${bad.take(8).join('\n  ')}');
  });

  test('독도·대만·접경·해외 표기', () {
    final cases = <(String, double, double, String)>[
      ('독도', 37.2426, 131.8645, '대한민국 경상북도 울릉군'), ('울릉도', 37.484, 130.905, '대한민국 경상북도 울릉군'),
      ('마라도', 33.118, 126.267, '대한민국 제주특별자치도 서귀포시'), ('백령도', 37.95, 124.67, '대한민국 인천광역시 옹진군'),
      ('광안대교', 35.1455, 129.128, '대한민국 부산광역시'), ('해운대 물가', 35.158, 129.16, '대한민국 부산광역시 해운대구'),
      ('인천공항', 37.4602, 126.4407, '대한민국 인천광역시'), ('성산일출봉', 33.458, 126.942, '대한민국 제주특별자치도 서귀포시'),
      ('타이베이101', 25.0340, 121.5645, '대만'), ('홍콩', 22.2819, 114.1589, '홍콩'), ('쓰시마', 34.2, 129.29, '일본'),
      ('단둥', 40.124, 124.383, '중국'), ('오사카성', 34.6873, 135.5259, '일본 오사카부'), ('푸꾸옥', 10.2899, 103.984, '베트남'),
      ('다낭 미케', 16.061, 108.247, '베트남 다낭'), ('세부 막탄', 10.31, 123.98, '필리핀'), ('괌 투몬', 13.514, 144.806, '괌'),
      ('와이키키', 21.2766, -157.8278, '미국 하와이'), ('파리', 48.8584, 2.2945, '프랑스'), ('모나코', 43.7384, 7.4246, '모나코'), ('싱가포르', 1.2834, 103.8607, '싱가포르'),
      ('개성', 37.97, 126.55, '북한'), ('블라디보스토크', 43.115, 131.885, '러시아'),
    ];
    final bad = <String>[];
    for (final (n, la, lo, want) in cases) {
      final p = g.locate(la, lo); print('$n -> $p');
      if (!'$p'.startsWith(want)) bad.add('$n: $p (기대: $want)');
    }
    expect(bad, isEmpty);
    expect(g.locate(34.6873, 135.5259).nearCity, contains('오사카'));
    expect(g.locate(48.8584, 2.2945).nearCity, anyOf(contains('파리'), contains('Paris')));
  });

  // Natural Earth의 바티칸 폴리곤이 약 100m 조각뿐이라 대부분 이탈리아로 나온다. 데이터를 바꾸기 전에는 통과할 수 없다.
  test('알려진 한계: 바티칸', () => expect(g.locate(41.9022, 12.4539).country, '바티칸'), skip: '원자료 한계(미해결)');

  test('잘못된 좌표와 먼바다는 미상', () {
    for (final (a, b) in [(0.0, 0.0), (91.0, 10.0), (double.nan, 1.0), (36.5, 131.5)]) {
      expect(g.locate(a, b).basis, PlaceBasis.unknown);
    }
  });

  test('5만 건 조회 시간(PC 참고값)', () {
    final rows = csv('land.csv'), sw = Stopwatch()..start();
    for (var i = 0; i < 50000; i++) { final r = rows[i % rows.length]; g.locate(double.parse(r[1]), double.parse(r[2])); }
    print('국내 5만 건 ${sw.elapsedMilliseconds}ms');
    sw..reset()..start();
    for (var i = 0; i < 2000; i++) { g.locate(34.4 + i % 50 * .01, 135.3 + i % 40 * .01); }
    print('해외 2천 건 ${sw.elapsedMilliseconds}ms');
  });
}
