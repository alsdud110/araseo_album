import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

/// 구역 하나. 좌표는 경위도의 10만 배 정수다.
class Region {
  Region(this.code, this.name, this.parent, this.rings) {
    for (final r in rings) {
      for (var i = 0; i < r.length; i += 2) {
        minX = math.min(minX, r[i]);
        maxX = math.max(maxX, r[i]);
        minY = math.min(minY, r[i + 1]);
        maxY = math.max(maxY, r[i + 1]);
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
    const metersPerUnit = 1.11195;
    final kx = math.cos(y / 1e5 * math.pi / 180) * metersPerUnit;
    final padY = limit / metersPerUnit, padX = limit / math.max(kx, 0.01);
    if (x < minX - padX || x > maxX + padX || y < minY - padY || y > maxY + padY) return double.infinity;
    var best = double.infinity;
    for (final r in rings) {
      for (var i = 0, j = r.length - 2; i < r.length; j = i, i += 2) {
        final ax = (r[j] - x) * kx, ay = (r[j + 1] - y) * metersPerUnit;
        final dx = (r[i] - x) * kx - ax, dy = (r[i + 1] - y) * metersPerUnit - ay, len = dx * dx + dy * dy;
        final t = len == 0 ? 0.0 : (-(ax * dx + ay * dy) / len).clamp(0.0, 1.0);
        final px = ax + t * dx, py = ay + t * dy;
        best = math.min(best, px * px + py * py);
      }
    }
    best = math.sqrt(best);
    return best <= limit ? best : double.infinity;
  }

  static List<Region> read(Uint8List b) {
    final d = ByteData.sublistView(b);
    if (ascii.decode(b.sublist(0, 4)) != 'AGEO' || d.getUint32(4, Endian.little) != 1) throw const FormatException('경계 파일이 아니다');
    var p = 8;
    int u32() => d.getUint32((p += 4) - 4, Endian.little);
    int u16() => d.getUint16((p += 2) - 2, Endian.little);
    String str() {
      final n = u16();
      return utf8.decode(Uint8List.sublistView(b, p, p += n));
    }

    return List.generate(u32(), (_) {
      final code = str(), name = str(), parent = str();
      return Region(code, name, parent, List.generate(u16(), (_) {
        final a = Int32List(u32() * 2);
        for (var i = 0; i < a.length; i++) {
          a[i] = d.getInt32((p += 4) - 4, Endian.little);
        }
        return a;
      }));
    });
  }
}
