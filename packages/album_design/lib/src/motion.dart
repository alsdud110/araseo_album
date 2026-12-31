import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'line_break.dart';
import 'tokens.dart';

/// 모든 움직임의 시간. 기기에서 "애니메이션 줄이기"를 켜면 0이 된다.
abstract final class Motion {
  static const snackIn = Duration(milliseconds: 220), snackOut = Duration(milliseconds: 160), snackHold = Duration(milliseconds: 1600);
  static const popup = Duration(milliseconds: 240), sheet = Duration(milliseconds: 300);
  static const wax = Duration(milliseconds: 620), count = Duration(milliseconds: 700), spin = Duration(milliseconds: 900);
  static const stack = Duration(milliseconds: 2000);

  static Duration of(BuildContext c, Duration d) => MediaQuery.disableAnimationsOf(c) ? Duration.zero : d;
}

/// 끝까지 밀어도 화면이 늘어나거나 튕기지 않는다. MaterialApp의 scrollBehavior에 한 번만 넣는다.
class StillScroll extends MaterialScrollBehavior {
  const StillScroll();
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();
}

OverlayEntry? _snack;

/// 내가 한 행동의 결과. 되돌릴 수 있는 일이면 [undo]를 주고, 그때는 5초 동안 보인다.
void showSnack(BuildContext context, String message, {VoidCallback? undo}) {
  _snack?.remove();
  late final OverlayEntry e;
  void close() {
    if (_snack != e) return;
    _snack = null;
    e.remove();
  }

  e = OverlayEntry(builder: (_) => _Snack(message, undo, close));
  _snack = e;
  Overlay.of(context, rootOverlay: true).insert(e);
}

class _Snack extends StatefulWidget {
  const _Snack(this.message, this.undo, this.close);
  final String message;
  final VoidCallback? undo;
  final VoidCallback close;
  @override
  State<_Snack> createState() => _SnackState();
}

class _SnackState extends State<_Snack> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: Motion.snackIn, reverseDuration: Motion.snackOut);
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _a.forward();
    _t = Timer(widget.undo == null ? Motion.snackHold : const Duration(seconds: 5), _out);
  }

  Future<void> _out() async {
    if (!mounted) return;
    await _a.reverse();
    widget.close();
  }

  @override
  void dispose() {
    _t?.cancel();
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Positioned(
      left: Gap.page,
      right: Gap.page,
      bottom: MediaQuery.paddingOf(context).bottom + 88,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 2.4), end: Offset.zero).animate(CurvedAnimation(parent: _a, curve: Curves.easeOut, reverseCurve: Curves.easeIn)),
        child: Material(
          color: c.ink,
          borderRadius: BorderRadius.circular(Corner.control),
          child: Padding(
            padding: const EdgeInsets.only(left: Gap.lg),
            child: Row(children: [
              Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Semantics(liveRegion: true, child: FlowText(widget.message, style: Type.body.copyWith(color: c.paper))))),
              if (widget.undo != null)
                TextButton(onPressed: () { widget.undo!(); _out(); }, style: TextButton.styleFrom(minimumSize: const Size(Gap.touch, Gap.touch), foregroundColor: c.paper), child: Text('되돌리기', style: Type.action.copyWith(color: c.paper, decoration: TextDecoration.underline, decorationColor: c.paper))),
            ]),
          ),
        ),
      ),
    );
  }
}

Future<T?> showPopup<T>(BuildContext context, WidgetBuilder builder) => showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '닫기',
      barrierColor: context.c.scrim,
      transitionDuration: Motion.of(context, Motion.popup),
      pageBuilder: (x, _, _) => SafeArea(child: Center(child: Padding(padding: const EdgeInsets.all(Gap.xl), child: Material(color: x.c.raised, borderRadius: BorderRadius.circular(Corner.sheet), clipBehavior: Clip.antiAlias, child: SingleChildScrollView(padding: const EdgeInsets.all(Gap.xl), child: builder(x)))))),
      transitionBuilder: (_, a, _, child) {
        final v = CurvedAnimation(parent: a, curve: Curves.easeOut, reverseCurve: Curves.easeIn);
        return FadeTransition(opacity: v, child: ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(v), child: child));
      },
    );

Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) => showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '닫기',
      barrierColor: context.c.scrim,
      transitionDuration: Motion.of(context, Motion.sheet),
      pageBuilder: (x, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: x.c.raised,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(Corner.sheet)),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(x).height * .86, minWidth: double.infinity),
            child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, Gap.xl + MediaQuery.paddingOf(x).bottom), child: builder(x)),
          ),
        ),
      ),
      transitionBuilder: (_, a, _, child) => SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)), child: child),
    );

/// 숫자가 올라가며 멈춘다. 분석 중처럼 계속 바뀌는 값에는 쓰지 않는다.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, required this.style});
  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Semantics(
        label: comma(value),
        excludeSemantics: true,
        child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: value.toDouble()), duration: Motion.of(context, Motion.count), curve: Curves.easeOutCubic, builder: (_, v, _) => Text(comma(v.round()), style: style)),
      );
}

/// 일정한 속도로 도는 로딩.
class Spinner extends StatefulWidget {
  const Spinner({super.key, this.size = 20});
  final double size;
  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: Motion.spin);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _a.stop() : _a.repeat();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(label: '불러오는 중', child: RotationTransition(turns: _a, child: SizedBox.square(dimension: widget.size, child: CustomPaint(painter: _Arc(context.c.ink)))));
}

class _Arc extends CustomPainter {
  const _Arc(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) => canvas.drawArc((Offset.zero & s).deflate(1.5), 0, 4.2, false, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round);
  @override
  bool shouldRepaint(_Arc o) => o.color != color;
}
