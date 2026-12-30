import 'dart:typed_data';

import '../../core/database/database.dart';

/// 묶기에 필요한 사진 정보. [hash]는 32바이트.
class PrintInfo {
  const PrintInfo({required this.id, required this.hash, required this.quality, this.sharpness = 0, this.digest, this.takenAt, this.width = 0, this.height = 0, this.size = 0, this.latitude, this.longitude, this.screenshot = false});
  final int id, width, height, size;
  final Uint8List hash;
  final double quality, sharpness;
  final String? digest;
  final int? takenAt;
  final double? latitude, longitude;
  final bool screenshot;
}

class SimilarGroup {
  const SimilarGroup(this.kind, this.ids, this.best);
  final SimilarKind kind;
  final List<int> ids;
  final int best;
}

typedef _Edge = (int distance, int a, int b);

/// 닮은 사진을 묶는다. 모든 쌍을 비교하지 않는다.
/// - 사본: 256비트를 16조각으로 나누면 31비트 이하로 다른 두 지문은 적어도 한 조각이 1비트 이하로 다르다. 그런 조각을 가진 사진만 비교한다.
/// - 잇따라 찍은 사진: 시간순으로 뒤따르는 [neighbors]장까지만 비교한다.
class Grouping {
  Grouping(this.photos);
  final List<PrintInfo> photos;

  /// 판정 방법이나 기준을 바꾸면 올린다. 다음 실행 때 다시 묶는다.
  static const version = 1;

  static const copyBits = 31, soonBits = 70, laterBits = 50, neighbors = 30, minQuality = 2.0;
  static const soonMs = 60 * 1000, laterMs = 10 * 60 * 1000;
  int comparisons = 0;

  static final _ones = () {
    final t = Uint8List(65536);
    for (var i = 1; i < 65536; i++) {
      t[i] = t[i >> 1] + (i & 1);
    }
    return t;
  }();

  late final Uint16List _h = () {
    final all = Uint16List(photos.length * 16);
    for (final (i, p) in photos.indexed) {
      for (var c = 0; c < 16; c++) {
        all[i * 16 + c] = p.hash[c * 2] | p.hash[c * 2 + 1] << 8;
      }
    }
    return all;
  }();

  int _distance(int a, int b) {
    comparisons++;
    var d = 0;
    for (var c = 0; c < 16; c++) {
      d += _ones[_h[a * 16 + c] ^ _h[b * 16 + c]];
    }
    return d;
  }

  bool _same(int a, int b) => photos[a].digest != null && photos[a].digest == photos[b].digest;

  /// 스크린샷은 다른 화면끼리도 닮아서 파일이 똑같을 때만 묶는다. 밋밋한 사진도 마찬가지다.
  bool _usable(int i) => !photos[i].screenshot && photos[i].quality >= minQuality;

  /// 사본이면 가로세로 비율이 같다. 회전해 저장한 것도 있으므로 긴 변과 짧은 변으로 본다.
  bool _shape(int a, int b) {
    double ratio(PrintInfo p) => p.width <= 0 || p.height <= 0 ? 0 : (p.width > p.height ? p.width / p.height : p.height / p.width);
    final x = ratio(photos[a]), y = ratio(photos[b]);
    return x == 0 || y == 0 || (x - y).abs() <= .05 * x;
  }

  int? _apart(int a, int b) {
    final x = photos[a].takenAt, y = photos[b].takenAt;
    return x == null || y == null ? null : (x - y).abs();
  }

  /// 둘 다 위치가 있는데 약 500m 넘게 떨어졌으면 잇따라 찍은 사진으로 보지 않는다.
  bool _near(int a, int b) {
    final p = photos[a], q = photos[b];
    return p.latitude == null || p.longitude == null || q.latitude == null || q.longitude == null || ((p.latitude! - q.latitude!).abs() < .005 && (p.longitude! - q.longitude!).abs() < .005);
  }

  /// 한 묶음에 함께 있어도 되는가. 모든 구성원끼리 지켜야 A-B-C가 꼬리를 물고 이어지지 않는다.
  bool _together(int a, int b) {
    if (_same(a, b)) return true;
    if (!_usable(a) || !_usable(b)) return false;
    final d = _distance(a, b);
    if (d <= copyBits && _shape(a, b)) return true;
    final t = _apart(a, b);
    return t != null && t <= laterMs && d <= soonBits && _near(a, b);
  }

  List<SimilarGroup> run() {
    final edges = <_Edge>[];
    _exact(edges);
    _copies(edges);
    _bursts(edges);
    edges.sort((x, y) => x.$1 != y.$1 ? x.$1 - y.$1 : (x.$2 != y.$2 ? x.$2 - y.$2 : x.$3 - y.$3));

    final group = List<List<int>?>.filled(photos.length, null);
    for (final (_, a, b) in edges) {
      final x = group[a] ?? [a], y = group[b] ?? [b];
      if (identical(x, y) || !x.every((i) => y.every((j) => _together(i, j)))) continue;
      final (big, small) = x.length >= y.length ? (x, y) : (y, x);
      big.addAll(small);
      for (final i in big.length == 2 ? big : small) {
        group[i] = big;
      }
    }
    return [for (final g in Set<List<int>>.identity()..addAll(group.nonNulls)) _finish(g)];
  }

  void _exact(List<_Edge> edges) {
    final first = <String, int>{};
    for (final (i, p) in photos.indexed) {
      if (p.digest == null) continue;
      final f = first.putIfAbsent(p.digest!, () => i);
      if (f != i) edges.add((-1, f, i));
    }
  }

  void _copies(List<_Edge> edges) {
    // 지문이 똑같은 사진은 하나로 대표한다. 같은 그림이 수천 장이어도 비교가 늘지 않는다.
    final first = <String, int>{}, ids = <int>[];
    for (var i = 0; i < photos.length; i++) {
      if (!_usable(i)) continue;
      final f = first.putIfAbsent(String.fromCharCodes(_h, i * 16, i * 16 + 16), () => i);
      if (f == i) {
        ids.add(i);
      } else if (_shape(f, i)) {
        edges.add((0, f, i));
      }
    }
    final start = Int32List(65537), sorted = Int32List(ids.length);
    for (var c = 0; c < 16; c++) {
      start.fillRange(0, start.length, 0);
      for (final i in ids) {
        start[_h[i * 16 + c] + 1]++;
      }
      for (var k = 0; k < 65536; k++) {
        start[k + 1] += start[k];
      }
      final at = Int32List.fromList(start);
      for (final i in ids) {
        sorted[at[_h[i * 16 + c]]++] = i;
      }
      for (final i in ids) {
        final key = _h[i * 16 + c];
        for (var bit = -1; bit < 16; bit++) {
          final k = bit < 0 ? key : key ^ (1 << bit);
          for (var s = start[k]; s < start[k + 1]; s++) {
            final j = sorted[s];
            if (j <= i || _seenBefore(i, j, c)) continue;
            final d = _distance(i, j);
            if (d <= copyBits && _shape(i, j)) edges.add((d, i, j));
          }
        }
      }
    }
  }

  /// 앞 조각에서 이미 비교한 쌍인가
  bool _seenBefore(int a, int b, int chunk) {
    for (var c = 0; c < chunk; c++) {
      if (_ones[_h[a * 16 + c] ^ _h[b * 16 + c]] <= 1) return true;
    }
    return false;
  }

  void _bursts(List<_Edge> edges) {
    final order = [for (var i = 0; i < photos.length; i++) if (photos[i].takenAt != null && _usable(i)) i]..sort((a, b) => photos[a].takenAt! - photos[b].takenAt!);
    for (var x = 0; x < order.length; x++) {
      for (var y = x + 1; y < order.length && y <= x + neighbors; y++) {
        final a = order[x], b = order[y], t = _apart(a, b)!;
        if (t > laterMs) break;
        final d = _distance(a, b);
        if (d <= (t <= soonMs ? soonBits : laterBits) && _near(a, b)) edges.add((d, a, b));
      }
    }
  }

  SimilarGroup _finish(List<int> g) {
    g.sort((a, b) => photos[a].id - photos[b].id);
    final kind = g.every((i) => _same(g.first, i)) ? SimilarKind.same : _isBurst(g) ? SimilarKind.burst : SimilarKind.copy;
    bool better(PrintInfo p, PrintInfo q) {
      final area = p.width * p.height - q.width * q.height;
      return switch (kind) {
        SimilarKind.same => false,
        SimilarKind.copy => area != 0 ? area > 0 : p.size > q.size,
        SimilarKind.burst => p.sharpness > q.sharpness,
      };
    }

    final best = g.reduce((x, y) => better(photos[y], photos[x]) ? y : x);
    return SimilarGroup(kind, [for (final i in g) photos[i].id], photos[best].id);
  }

  /// 크기가 같은 두 장이 10분 안에 따로 찍혔으면 잇따라 찍은 것이다. 메신저가 다시 저장한 사본은 크기가 다르다.
  bool _isBurst(List<int> g) {
    final t = [for (final i in g) if (photos[i].takenAt != null) i]..sort((a, b) => photos[a].takenAt! - photos[b].takenAt!);
    for (var k = 1; k < t.length; k++) {
      final p = photos[t[k - 1]], q = photos[t[k]], gap = q.takenAt! - p.takenAt!;
      if (gap > 0 && gap <= laterMs && p.width == q.width && p.height == q.height) return true;
    }
    return false;
  }
}
