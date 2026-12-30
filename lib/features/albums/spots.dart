import 'package:album_geo/album_geo.dart' show distance;

import '../../core/database/albums.dart';
import '../../core/database/database.dart';

/// 한자리에서 찍은 사진 묶음. 상호나 건물 이름은 알 수 없으므로 짐작하지 않고, 사용자가 붙인 이름만 보여 준다.
class Spot {
  Spot(this.cells, List<SpotName> names) {
    final near = [for (final n in names) if (distance(latitude, longitude, n.latitude, n.longitude) <= nameReach) n]
      ..sort((a, b) => distance(latitude, longitude, a.latitude, a.longitude).compareTo(distance(latitude, longitude, b.latitude, b.longitude)));
    name = near.firstOrNull?.name;
    nameIds = [for (final n in near) n.id];
  }
  static const nameReach = 200.0;

  /// 첫 칸이 사진이 가장 많은 칸이다.
  final List<SpotCell> cells;
  late final String? name;
  late final List<int> nameIds;

  double get latitude => cells.first.latitude;
  double get longitude => cells.first.longitude;
  int get cover => cells.first.cover;
  int get count => cells.fold(0, (n, c) => n + c.count);
  int? get firstDay => _day((a, b) => a < b ? a : b, (c) => c.firstDay);
  int? get lastDay => _day((a, b) => a > b ? a : b, (c) => c.lastDay);
  int? _day(int Function(int, int) pick, int? Function(SpotCell) of) {
    final d = [for (final c in cells) ?of(c)];
    return d.isEmpty ? null : d.reduce(pick);
  }

  String get key => [for (final c in cells) '${c.y}:${c.x}'].join(',');
}

/// 사진이 많은 칸부터 바로 옆 여덟 칸만 합친다(최대 약 600m).
/// 붙어 있는 칸을 끝없이 이으면 시내 전체가 한 덩어리가 되기 때문이다. 칸마다 한 번씩만 본다.
List<Spot> groupSpots(List<SpotCell> cells, List<SpotName> names) {
  final sorted = [...cells]..sort((a, b) => b.count != a.count ? b.count - a.count : a.y != b.y ? a.y - b.y : a.x - b.x);
  final left = {for (final c in sorted) (c.y, c.x): c}, out = <Spot>[];
  for (final c in sorted) {
    if (left.remove((c.y, c.x)) == null) continue;
    out.add(Spot([
      c,
      for (var dy = -1; dy <= 1; dy++)
        for (var dx = -1; dx <= 1; dx++) ?left.remove((c.y + dy, c.x + dx)),
    ], names));
  }
  return out..sort((a, b) => b.count - a.count);
}
