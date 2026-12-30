import 'dart:math';

import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

// Mock: 실제 사진도 실제 분석 결과도 아니다. 화면 시안에만 쓴다.
enum Scene { sea, hill, night, meal, street, field, sunset, room }

class FakePhoto extends StatelessWidget {
  const FakePhoto(this.scene, this.seed, {super.key});
  final Scene scene;
  final int seed;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _P(scene, seed), child: const SizedBox.expand());
}

class _P extends CustomPainter {
  _P(this.k, this.seed);
  final Scene k;
  final int seed;

  @override
  void paint(Canvas c, Size s) {
    c.clipRect(Offset.zero & s);
    final r = Random(seed * 31 + k.index), w = s.width, h = s.height;
    void rect(double t, double b, int col) => c.drawRect(Rect.fromLTRB(0, h * t, w, h * b), Paint()..color = Color(col));
    void dot(double x, double y, double rad, int col) => c.drawCircle(Offset(w * x, h * y), min(w, h) * rad, Paint()..color = Color(col));
    void hill(double base, double amp, int col) {
      final p = Path()..moveTo(0, h);
      final f = r.nextDouble() * 6;
      for (var x = 0.0; x <= 1.001; x += .05) {
        p.lineTo(w * x, h * (base - amp * sin(x * 3 + f).abs()));
      }
      c.drawPath(p..lineTo(w, h)..close(), Paint()..color = Color(col));
    }

    final hz = .4 + r.nextDouble() * .2;
    switch (k) {
      case Scene.sea: rect(0, hz, 0xFFBFD9E3); rect(hz, 1, 0xFF2F7E93); rect(hz + .12, hz + .15, 0xFF5BA3B2); rect(.86, 1, 0xFFE0CFA8); dot(.2 + r.nextDouble() * .6, hz + .06, .04, 0xFFF7F4EA);
      case Scene.hill: rect(0, 1, 0xFFCFDDE0); hill(.7, .35, 0xFF7E9A86); hill(.85, .25, 0xFF45684F); hill(1, .15, 0xFF2B4735);
      case Scene.night: rect(0, 1, 0xFF18202F); for (var i = 0; i < 26; i++) { dot(r.nextDouble(), .45 + r.nextDouble() * .5, .012 + r.nextDouble() * .02, i.isEven ? 0xFFF2C66D : 0xFFE58A4E); }
      case Scene.meal: rect(0, 1, 0xFF8A6243); dot(.5, .52, .4, 0xFFF1EDE3); dot(.46, .5, .24, 0xFFC4552D); dot(.58, .56, .1, 0xFF6F9A45); dot(.44, .44, .06, 0xFFF3D27A);
      case Scene.street: rect(0, 1, 0xFFDAD8D0); for (var i = 0; i < 5; i++) { c.drawRect(Rect.fromLTRB(w * i / 5, h * (.15 + r.nextDouble() * .3), w * (i + 1) / 5, h * .8), Paint()..color = Color([0xFFB56B4C, 0xFF8C9693, 0xFFD3B98A, 0xFF5F6E78, 0xFFC9C2B2][(i + seed) % 5])); } rect(.8, 1, 0xFF55585A);
      case Scene.field: rect(0, .45, 0xFFA9CBE0); rect(.45, 1, 0xFFE3BE3F); for (var i = 0; i < 24; i++) { dot(r.nextDouble(), .5 + r.nextDouble() * .5, .02, 0xFFF6DE7E); }
      case Scene.sunset: rect(0, .3, 0xFF5E5A80); rect(.3, .5, 0xFFC9705F); rect(.5, .64, 0xFFF0A662); dot(.3 + r.nextDouble() * .4, .6, .09, 0xFFFFE3A3); rect(.64, 1, 0xFF2C3346);
      case Scene.room: rect(0, .72, 0xFFE7DFD1); rect(.72, 1, 0xFFA88963); c.drawRect(Rect.fromLTRB(w * .12, h * .14, w * .48, h * .52), Paint()..color = const Color(0xFFBCD5DC)); c.drawRect(Rect.fromLTRB(w * .5, h * .56, w * .95, h * .84), Paint()..color = const Color(0xFF4F6F6A));
    }
  }

  @override
  bool shouldRepaint(_P o) => false;
}

PhotoCell ph(Scene s, int seed, {PhotoState state = PhotoState.normal, bool selected = false, String label = '사진'}) => PhotoCell(image: FakePhoto(s, seed), label: label, state: state, selected: selected, onTap: () {});

const day1 = [Scene.sea, Scene.field, Scene.meal, Scene.sunset], day2 = [Scene.hill, Scene.hill, Scene.street, Scene.night], day3 = [Scene.sea, Scene.meal, Scene.field, Scene.sea];
List<Widget> cells(List<Scene> s, int seed) => [for (final (i, x) in s.indexed) ph(x, seed + i)];
