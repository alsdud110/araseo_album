import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';

/// 앱 아이콘(`docs/design/icon.svg`)의 사진 세 장 더미. 좌표는 아이콘과 같은 100칸이다.
/// 그림의 색이라 화면 토큰이 아니라 여기에 둔다.
class _Card {
  const _Card(this.fill, this.turn, this.top, {this.photo = false});
  final Color fill;
  final double turn, top;
  final bool photo;
}

const _cards = [
  _Card(Color(0xFFD9D2C4), -14, 23),
  _Card(Color(0xFFEDE8DE), 9, 23),
  _Card(Color(0xFFFFFFFF), -2, 21, photo: true),
];

class StackPainter extends CustomPainter {
  const StackPainter(this.t, {this.edge});

  /// 0이면 빈 화면, 1이면 세 장이 다 쌓인 모습. 한 장씩 뒤에서부터 떨어진다.
  final double t;

  /// 밝은 바탕에서 흰 사진이 묻히지 않게 두르는 테두리
  final Color? edge;

  /// 앞 장이 거의 놓인 뒤에 다음 장이 떨어지고, 끝의 10분의 1은 다 쌓인 모습으로 멈춘다.
  static double cardAt(double t, int i) => ((t - i * .28) / .34).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    for (final (i, c) in _cards.indexed) {
      final p = cardAt(t, i);
      if (p == 0) continue;
      final fall = Curves.easeOutBack.transform(p), fade = Curves.easeOut.transform(math.min(1, p * 2));
      canvas
        ..save()
        ..translate(50, 52 - (1 - fall) * 22)
        ..rotate((c.turn + (1 - fall) * (i.isEven ? -8 : 8)) * math.pi / 180)
        ..scale(1.08 - .08 * fall)
        ..translate(-50, -52);
      final card = RRect.fromRectAndRadius(Rect.fromLTWH(28, c.top, 44, 54), const Radius.circular(3));
      canvas.drawRRect(card, Paint()..color = c.fill.withValues(alpha: fade));
      if (edge case final e?) canvas.drawRRect(card, Paint()..color = e.withValues(alpha: fade)..style = PaintingStyle.stroke..strokeWidth = 1.2);
      if (c.photo) {
        canvas.drawRect(const Rect.fromLTWH(32, 25, 36, 34), Paint()..color = const Color(0xFF8FB8D8).withValues(alpha: fade));
        canvas.drawCircle(const Offset(60, 33), 4, Paint()..color = const Color(0xFFF2C14E).withValues(alpha: fade));
        final hill = Path()..moveTo(32, 59)..lineTo(44, 45)..lineTo(52, 53)..lineTo(58, 48)..lineTo(68, 59)..close();
        canvas.drawPath(hill, Paint()..color = const Color(0xFF6E9C7A).withValues(alpha: fade));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(StackPainter o) => o.t != t || o.edge != edge;
}

/// 앱을 열 때 사진이 한 장씩 쌓인다. 다 쌓이면 [onDone]을 한 번 부른다. "애니메이션 줄이기"면 쌓인 모습으로 바로 끝난다.
class StackSplash extends StatefulWidget {
  const StackSplash({super.key, required this.onDone, this.size = 120});
  final VoidCallback onDone;
  final double size;
  @override
  State<StackSplash> createState() => _StackSplashState();
}

class _StackSplashState extends State<StackSplash> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: Motion.stack);
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _a.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
    } else {
      _a.forward().whenComplete(() {
        if (mounted) widget.onDone();
      });
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: '알아서앨범',
        image: true,
        child: SizedBox.square(dimension: widget.size, child: AnimatedBuilder(animation: _a, builder: (_, _) => CustomPaint(painter: StackPainter(_a.value, edge: Theme.of(context).extension<AlbumColors>()?.line)))),
      );
}
