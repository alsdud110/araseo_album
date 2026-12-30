import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';

/// 색연필 동그라미. 끝이 처음을 살짝 지나치는 손그림 선. docs/design/icon.svg와 같은 좌표다.
Path waxPath(Rect r) {
  double x(double v) => r.left + r.width * v;
  double y(double v) => r.top + r.height * v;
  final p = Path()..moveTo(x(.07), y(.56));
  void c(double a, double b, double d, double e, double f, double g) => p.cubicTo(x(a), y(b), x(d), y(e), x(f), y(g));
  c(.02, .20, .30, .03, .58, .04);
  c(.90, .05, 1.00, .30, .96, .57);
  c(.92, .88, .62, .98, .38, .96);
  c(.10, .93, .00, .66, .09, .39);
  c(.14, .24, .24, .13, .36, .08);
  return p;
}

class WaxPainter extends CustomPainter {
  const WaxPainter(this.color, {this.progress = 1, this.stroke = 3});
  final Color color;
  final double progress, stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    for (final m in waxPath(Offset.zero & size).computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(WaxPainter o) => o.color != color || o.progress != progress || o.stroke != stroke;
}

/// 새 묶음이 생겼을 때 한 번 그려지는 동그라미. 한 화면에 하나만 쓴다.
class WaxCircle extends StatelessWidget {
  const WaxCircle({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.of(context, Motion.wax),
        curve: Curves.easeInOut,
        builder: (_, t, child) => CustomPaint(foregroundPainter: WaxPainter(context.c.wax, progress: t), child: child),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.xl, vertical: Gap.md), child: child),
      );
}

enum IconLayer { full, foreground, monochrome }

/// 앱 아이콘. 이름이 바뀌어도 쓸 수 있도록 글자를 넣지 않는다.
class AppIconPainter extends CustomPainter {
  const AppIconPainter([this.layer = IconLayer.full]);
  final IconLayer layer;

  @override
  void paint(Canvas canvas, Size s) {
    const c = AlbumColors.light;
    final u = s.width / 108;
    if (layer == IconLayer.full) canvas.drawRect(Offset.zero & s, Paint()..color = c.film);
    canvas.save();
    if (layer == IconLayer.full) { // iOS·스토어용은 여백이 덜 필요하다
      canvas.translate(s.width / 2, s.height / 2);
      canvas.scale(1.28);
      canvas.translate(-s.width / 2, -s.height / 2);
    }
    // 108 격자. Android 적응형 아이콘의 안전 영역(가운데 지름 66) 안에 둔다.
    const side = 11.5, gap = 4.0, x0 = 30.75, y0 = 34.75;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        final inside = col > 0 && row < 2;
        final color = layer == IconLayer.monochrome ? const Color(0xFFFFFFFF).withValues(alpha: inside ? 1 : .45) : inside ? const Color(0xFFF6F7F4) : const Color(0xFF6B726C);
        canvas.drawRect(Rect.fromLTWH((x0 + col * (side + gap)) * u, (y0 + row * (side + gap)) * u, side * u, side * u), Paint()..color = color);
      }
    }
    canvas.save();
    canvas.translate(37.75 * u, 26.25 * u);
    WaxPainter(layer == IconLayer.monochrome ? const Color(0xFFFFFFFF) : const Color(0xFFFF6A3D), stroke: 3.6 * u).paint(canvas, Size(44 * u, 44 * u));
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(AppIconPainter o) => o.layer != layer;
}
