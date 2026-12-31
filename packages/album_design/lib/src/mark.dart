import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';

/// 색연필 동그라미. 끝이 처음을 살짝 지나치는 손그림 선.
/// [label]이면 글자를 감싸는 모양이다. 겹치는 왼쪽 끝이 첫 글자를 지나지 않게 바깥으로 돈다.
Path waxPath(Rect r, {bool label = false}) {
  double x(double v) => r.left + r.width * v;
  double y(double v) => r.top + r.height * v;
  final p = Path()..moveTo(x(label ? .045 : .07), y(.56));
  void c(double a, double b, double d, double e, double f, double g) => p.cubicTo(x(a), y(b), x(d), y(e), x(f), y(g));
  label ? c(.00, .20, .28, .02, .58, .03) : c(.02, .20, .30, .03, .58, .04);
  c(.90, .05, 1.00, .30, .96, .57);
  c(.92, .88, .62, .98, .38, .96);
  if (label) {
    c(.10, .93, -.01, .66, .02, .40);
    c(.04, .20, .18, .06, .36, -.03);
  } else {
    c(.10, .93, .00, .66, .09, .39);
    c(.14, .24, .24, .13, .36, .08);
  }
  return p;
}

class WaxPainter extends CustomPainter {
  const WaxPainter(this.color, {this.progress = 1, this.stroke = 3, this.label = false});
  final Color color;
  final double progress, stroke;
  final bool label;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round;
    for (final m in waxPath(Offset.zero & size, label: label).computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(WaxPainter o) => o.color != color || o.progress != progress || o.stroke != stroke || o.label != label;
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
        builder: (_, t, child) => CustomPaint(foregroundPainter: WaxPainter(context.c.wax, progress: t, label: true), child: child),
        child: _WaxRoom(child: child),
      );
}

/// 글이 길수록 좌우 여백을 넓힌다. 여백이 그대로면 타원의 좁은 끝이 첫 글자와 끝 글자를 지난다.
class _WaxRoom extends SingleChildRenderObjectWidget {
  const _WaxRoom({super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWaxRoom();
}

class _RenderWaxRoom extends RenderShiftedBox {
  _RenderWaxRoom() : super(null);
  static const _side = .12, _top = .46;

  BoxConstraints _inner(BoxConstraints c) => BoxConstraints(maxWidth: math.max(0, math.min(c.maxWidth - Gap.xl * 2, c.maxWidth / (1 + _side * 2))));
  Size _outer(Size s) => Size(s.width + math.max(Gap.xl, s.width * _side) * 2, s.height + math.max(Gap.md, s.height * _top) * 2);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(_outer(child!.getDryLayout(_inner(constraints))));

  @override
  void performLayout() {
    child!.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(_outer(child!.size));
    (child!.parentData! as BoxParentData).offset = Offset((size.width - child!.size.width) / 2, (size.height - child!.size.height) / 2);
  }
}
