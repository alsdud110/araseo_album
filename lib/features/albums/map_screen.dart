import 'dart:math' as math;

import 'package:album_design/album_design.dart';
import 'package:album_geo/album_geo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../services/analysis_queue/organizer.dart';
import 'labels.dart';
import 'place_screen.dart';

typedef MapData = ({List<Region> shapes, List<SpotCell> cells});

final mapProvider = FutureProvider.autoDispose.family<MapData, String>((ref, country) async {
  final db = ref.watch(databaseProvider), resolver = ref.watch(placeResolverProvider);
  return (shapes: await resolver.shapes(country), cells: await db.spotCells(AlbumFilter(country: country.isEmpty ? null : country)));
});

/// 앱에 넣어 둔 경계로 그리는 지도. 사진이 있는 구역을 칠하고 찍은 자리에 점을 찍는다. 길이나 건물은 없다.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key, required this.country, required this.title});

  /// 빈 값이면 세계 지도
  final String country, title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(mapProvider(country));
    return Screen(title: title, slivers: [
      SliverFillRemaining(
        child: switch (data) {
          AsyncValue(hasError: true) => const Failed(),
          AsyncValue(value: final v?) => _Map(v, country),
          _ => const Center(child: Spinner()),
        },
      ),
    ]);
  }
}

class _Map extends ConsumerStatefulWidget {
  const _Map(this.data, this.country);
  final MapData data;
  final String country;
  @override
  ConsumerState<_Map> createState() => _MapState();
}

class _MapState extends ConsumerState<_Map> {
  final _view = TransformationController();
  late final List<Region> _visited = _find();

  /// 점이 들어 있는 구역. 바닷가 사진처럼 경계 밖이면 가장 가까운 구역이 칠해지지 않을 수 있지만 점은 보인다.
  List<Region> _find() {
    final out = <Region>{};
    for (final c in widget.data.cells) {
      final x = (c.longitude * 1e5).round(), y = (c.latitude * 1e5).round();
      if (out.any((r) => r.contains(x, y))) continue;
      final hit = widget.data.shapes.where((r) => r.contains(x, y)).firstOrNull;
      if (hit != null) out.add(hit);
    }
    return out.toList();
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  /// 점을 누르면 그 자리가 있는 곳으로 간다. 작은 섬은 세계 지도의 경계에 없고, 구 단위는 손가락보다 작기 때문이다.
  Future<void> _tap(Offset at, MapFrame frame) async {
    final scene = _view.toScene(at), reach = 20 / _view.value.getMaxScaleOnAxis();
    SpotCell? dot;
    var best = reach;
    for (final c in widget.data.cells) {
      final d = (frame.point(c.longitude * 1e5, c.latitude * 1e5) - scene).distance;
      if (d <= best) {
        best = d;
        dot = c;
      }
    }
    if (dot != null) {
      try {
        final p = (await ref.read(placeResolverProvider).locate([(dot.latitude, dot.longitude)])).single;
        if (p == null || !mounted) return;
        return _go(p.countryCode, p.country, p.region, p.district);
      } catch (_) {
        if (mounted) showSnack(context, '이곳을 열지 못했어요. 다시 눌러 주세요');
        return;
      }
    }
    final (x, y) = frame.toGeo(scene);
    final r = _visited.where((r) => r.contains(x, y)).firstOrNull;
    if (r == null) return;
    widget.country.isEmpty ? _go(r.code, r.name, '', '') : widget.country == 'KR' ? _go('KR', '', r.parent, r.name) : _go(widget.country, '', r.name, '');
  }

  void _go(String code, String country, String region, String district) => push<void>(
        context,
        widget.country.isEmpty
            ? MapScreen(country: code, title: country)
            : code == 'KR'
                ? PlaceScreen(country: code, title: district, region: region, district: district)
                : PlaceScreen(country: code, title: regionLabel(region), region: region),
      );

  @override
  Widget build(BuildContext context) {
    if (widget.data.cells.isEmpty) return const StateView(lines: ['지도에 찍을', '사진이 없어요'], note: '위치가 담긴 사진이 있으면 여기에 보여요.');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('칠해진 곳이나 점을 누르면 사진이 나와요.', style: Type.small.copyWith(color: context.c.inkSoft))),
      const SizedBox(height: Gap.sm),
      Expanded(
        child: LayoutBuilder(builder: (context, box) {
          final frame = MapFrame.fit(_visited, widget.data.cells, Size(box.maxWidth, math.max(240, box.maxHeight)));
          return Semantics(
            label: '사진을 찍은 곳 지도. ${_visited.map((r) => r.name).take(20).join(', ')}',
            child: ClipRect(
              child: GestureDetector(
                onTapUp: (d) => _tap(d.localPosition, frame),
                child: InteractiveViewer(
                  transformationController: _view,
                  maxScale: 12,
                  child: CustomPaint(size: frame.size, painter: _MapPainter(widget.data, _visited.toSet(), frame, context.c, _view)),
                ),
              ),
            ),
          );
        }),
      ),
    ]);
  }
}

/// 경위도(10만 배 정수)와 화면 좌표 사이의 변환. 가운데 위도에 맞춰 가로를 줄인다.
class MapFrame {
  const MapFrame(this.size, this._cx, this._cy, this._kx, this.scale);
  final Size size;
  final double _cx, _cy, _kx, scale;

  static MapFrame fit(List<Region> regions, List<SpotCell> cells, Size size) {
    var x0 = double.infinity, x1 = -double.infinity, y0 = double.infinity, y1 = -double.infinity;
    void add(num x, num y) {
      x0 = math.min(x0, x.toDouble());
      x1 = math.max(x1, x.toDouble());
      y0 = math.min(y0, y.toDouble());
      y1 = math.max(y1, y.toDouble());
    }

    for (final r in regions) {
      add(r.minX, r.minY);
      add(r.maxX, r.maxY);
    }
    for (final c in cells) {
      add(c.longitude * 1e5, c.latitude * 1e5);
    }
    final kx = math.max(.2, math.cos((y0 + y1) / 2e5 * math.pi / 180));
    // 한 곳만 있을 때 지나치게 확대되지 않도록 최소 약 50km를 보여 준다.
    final w = math.max((x1 - x0) * kx, 50000) * 1.15, h = math.max(y1 - y0, 50000) * 1.15;
    return MapFrame(size, (x0 + x1) / 2, (y0 + y1) / 2, kx, math.min(size.width / w, size.height / h));
  }

  Offset point(num x, num y) => Offset(size.width / 2 + (x - _cx) * _kx * scale, size.height / 2 - (y - _cy) * scale);
  (int, int) toGeo(Offset p) => (((p.dx - size.width / 2) / scale / _kx + _cx).round(), ((size.height / 2 - p.dy) / scale + _cy).round());
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.data, this.visited, this.frame, this.colors, this.view) : super(repaint: view);
  final MapData data;
  final Set<Region> visited;
  final MapFrame frame;
  final AlbumColors colors;
  final TransformationController view;
  late final Path _all = _outline(data.shapes.where((r) => !visited.contains(r))), _filled = _outline(visited);

  /// 반 픽셀보다 가까운 점은 건너뛴다. 확대해도 경계가 거칠어 보이지 않을 만큼만 남긴다.
  Path _outline(Iterable<Region> regions) {
    final path = Path()..fillType = PathFillType.evenOdd, area = (Offset.zero & frame.size).inflate(frame.size.longestSide);
    for (final r in regions) {
      if (!area.overlaps(Rect.fromPoints(frame.point(r.minX, r.minY), frame.point(r.maxX, r.maxY)))) continue;
      for (final ring in r.rings) {
        var last = frame.point(ring[0], ring[1]);
        path.moveTo(last.dx, last.dy);
        for (var i = 2; i < ring.length; i += 2) {
          final p = frame.point(ring[i], ring[i + 1]);
          if ((p - last).distanceSquared < .06) continue;
          path.lineTo(p.dx, p.dy);
          last = p;
        }
        path.close();
      }
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = view.value.getMaxScaleOnAxis(), line = Paint()..style = PaintingStyle.stroke..strokeWidth = 1 / zoom..color = colors.inkSoft.withValues(alpha: .5);
    canvas
      ..drawPath(_all, line)
      ..drawPath(_filled, Paint()..color = colors.line)
      ..drawPath(_filled, line..color = colors.ink);
    final most = data.cells.first.count, dot = Paint()..color = colors.wax.withValues(alpha: .8);
    for (final c in data.cells) {
      canvas.drawCircle(frame.point(c.longitude * 1e5, c.latitude * 1e5), (2.5 + 4 * math.sqrt(c.count / most)) / zoom, dot);
    }
  }

  @override
  bool shouldRepaint(_MapPainter o) => o.data != data || o.colors != colors || o.frame.size != frame.size;
}
