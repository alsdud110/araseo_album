import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// 사진 한 칸의 상태.
/// - [estimated]: 위치 정보가 없어 앞뒤 사진으로 짐작해 넣은 사진
/// - [waiting]: 기기에 작은 사진이 없어 아직 못 본 사진(클라우드 전용)
enum PhotoState { normal, estimated, waiting }

/// 사진 한 칸. 색만으로 상태를 나타내지 않도록 점선과 글자를 함께 쓴다.
class PhotoCell extends StatelessWidget {
  const PhotoCell({super.key, required this.image, required this.label, this.state = PhotoState.normal, this.selected = false, this.onTap, this.onHold});
  final Widget image;

  /// 화면 낭독기용 설명. 예: "10월 3일 오후 2시 사진"
  final String label;
  final PhotoState state;
  final bool selected;
  final VoidCallback? onTap, onHold;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tag = switch (state) { PhotoState.normal => null, PhotoState.estimated => '짐작', PhotoState.waiting => '대기' };
    return Semantics(
      label: [label, if (state == PhotoState.estimated) '위치를 짐작해 넣은 사진', if (state == PhotoState.waiting) '아직 못 본 사진'].join(', '),
      image: true,
      button: onTap != null,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onHold,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onHold,
        child: CustomPaint(
          foregroundPainter: selected ? _Edge(c.wax, 4, dashed: false) : null,
          child: Stack(fit: StackFit.expand, children: [
            state == PhotoState.waiting ? ColoredBox(color: c.line) : image,
            if (state == PhotoState.estimated) const CustomPaint(painter: _Edge(Color(0xFFFFFFFF), 2, dashed: true)),
            if (tag != null) Positioned(left: 0, bottom: 0, child: ColoredBox(color: AlbumColors.light.film, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), child: Text(tag, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4), style: Type.small.copyWith(fontSize: 11, color: AlbumColors.light.onFilm))))),
            if (selected) Positioned(right: 0, top: 0, child: ColoredBox(color: c.wax, child: Padding(padding: const EdgeInsets.all(2), child: Icon(Icons.check, size: 18, color: c.paper)))),
          ]),
        ),
      ),
    );
  }
}

class _Edge extends CustomPainter {
  const _Edge(this.color, this.width, {required this.dashed});
  final Color color;
  final double width;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = width;
    final path = Path()..addRect((Offset.zero & s).deflate(width / 2 + (dashed ? 4 : 0)));
    if (!dashed) return canvas.drawPath(path, paint);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Edge o) => o.color != color || o.width != width || o.dashed != dashed;
}

/// 밀착인화지 한 줄. 위아래 검은 여백에 날짜와 번호가 찍힌다.
class FilmStrip extends StatelessWidget {
  const FilmStrip({super.key, required this.cells, required this.marks, this.height = 104});
  final List<Widget> cells;

  /// 칸마다 찍히는 숫자 표시. 예: "10.3". 한글을 넣지 않는다.
  final List<String> marks;
  final double height;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.c.film,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            SizedBox(height: height, child: Row(children: [for (final x in cells) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 1.5), child: x))])),
            const SizedBox(height: 4),
            ExcludeSemantics(child: Row(children: [for (final m in marks) Expanded(child: Padding(padding: const EdgeInsets.only(left: 6), child: Text(m, maxLines: 1, overflow: TextOverflow.clip, textScaler: TextScaler.noScaling, style: Type.frame.copyWith(color: context.c.onFilm))))])),
          ]),
        ),
      );
}

/// 틈이 좁은 사진 격자.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid({super.key, required this.cells, this.columns = 4});
  final List<Widget> cells;
  final int columns;

  @override
  Widget build(BuildContext context) => GridView.count(crossAxisCount: columns, mainAxisSpacing: 2, crossAxisSpacing: 2, shrinkWrap: true, padding: EdgeInsets.zero, physics: const NeverScrollableScrollPhysics(), children: cells);
}
