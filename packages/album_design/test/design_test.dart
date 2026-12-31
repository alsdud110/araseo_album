import 'dart:math';

import 'package:album_design/album_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'prototype/screens.dart';
import 'support.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + .05) / (min(x, y) + .05);
}

void main() {
  setUpAll(loadFonts);

  for (final (name, c) in [('라이트', AlbumColors.light), ('다크', AlbumColors.dark)]) {
    test('$name 대비: 글자 4.5 이상, 표시 3 이상', () {
      for (final (what, a, b, least) in [
        ('본문', c.ink, c.paper, 7.0), ('시트 본문', c.ink, c.raised, 7.0), ('보조', c.inkSoft, c.paper, 4.5), ('시트 보조', c.inkSoft, c.raised, 4.5),
        ('색연필 글자', c.wax, c.paper, 4.5), ('필름 글자', c.onFilm, c.film, 7.0), ('색연필 위 체크', c.paper, c.wax, 3.0), ('못 누르는 버튼', c.inkSoft, c.line, 3.0),
      ]) {
        final v = contrast(a, b);
        printOnFailure('$what ${v.toStringAsFixed(2)}');
        expect(v, greaterThanOrEqualTo(least), reason: '$name $what');
      }
    });
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final w in [320.0, 390.0]) {
      testWidgets('모든 화면: 글자 $scale배, 폭 $w에서 넘치지 않는다', (t) async {
        for (final e in screens.entries) {
          await show(t, e.value, size: Size(w, 700), scale: scale);
          expect(t.takeException(), isNull, reason: e.key);
        }
      });
    }
  }

  testWidgets('누르는 곳은 48 이상이고 이름이 있다', (t) async {
    final h = t.ensureSemantics();
    for (final e in screens.entries) {
      await show(t, e.value, size: const Size(390, 2600));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline), reason: e.key);
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline), reason: e.key);
    }
    h.dispose();
  });

  testWidgets('짐작한 사진과 대기 사진은 낭독기로도 구분된다', (t) async {
    final h = t.ensureSemantics();
    await show(t, const TripDetail());
    expect(find.bySemanticsLabel(RegExp('위치를 짐작해 넣은 사진')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('아직 못 본 사진')), findsWidgets);
    h.dispose();
  });

  testWidgets('스낵바: 되돌리기가 동작하고 스스로 사라진다', (t) async {
    var undone = 0;
    await show(t, Builder(builder: (c) => Scaffold(body: Center(child: AlbumButton('나누기', onTap: () => showSnack(c, '여행을 나눴어요', undo: () => undone++))))));
    await t.tap(find.text('나누기'));
    await t.pumpAndSettle();
    await t.tap(find.text('되돌리기'));
    await t.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('되돌리기'), findsNothing);
    await t.tap(find.text('나누기'));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.text('나누기')); // 연달아 눌러도 하나만 보인다
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('되돌리기'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 6));
    expect(find.text('되돌리기'), findsNothing);
  });

  testWidgets('색연필 동그라미가 글자를 지나지 않는다', (t) async {
    for (final s in ['제주 여행', '강릉·속초 여행', '아랍에미리트 여행', '프랑스·이탈리아 여행']) {
      await t.pumpWidget(MaterialApp(theme: albumTheme(Brightness.light), home: Scaffold(body: Align(alignment: Alignment.topLeft, child: SizedBox(width: 353, child: Align(alignment: Alignment.topLeft, child: WaxCircle(child: Text(s, style: Type.hero))))))));
      await t.pumpAndSettle();
      final box = t.getRect(find.byType(WaxCircle)), text = t.getRect(find.text(s));
      expect(box.right, lessThanOrEqualTo(353), reason: s);
      if (s != '프랑스·이탈리아 여행') expect(text.height, lessThan(50), reason: '$s 한 줄');
      // 글자는 줄 높이보다 작다. 선 두께의 절반까지 뺀 자리에 선이 들어오면 안 된다.
      final ink = Rect.fromLTRB(text.left, text.top + 6, text.right, text.bottom - 6).inflate(1.5);
      for (final m in waxPath(box, label: true).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 1) {
          expect(ink.contains(m.getTangentForOffset(d)!.position), isFalse, reason: '$s $d/${m.length}');
        }
      }
    }
  });

  testWidgets('끝까지 밀어도 화면이 늘어나거나 튕기지 않는다', (t) async {
    for (final os in [TargetPlatform.android, TargetPlatform.iOS]) {
      await t.pumpWidget(MaterialApp(theme: albumTheme(Brightness.light).copyWith(platform: os), scrollBehavior: const StillScroll(), home: Scaffold(body: ListView(children: [for (var i = 0; i < 40; i++) SizedBox(height: 50, child: Text('$i'))]))));
      await t.pumpAndSettle();
      final before = t.getRect(find.text('0')), g = await t.startGesture(t.getCenter(find.byType(ListView)));
      await g.moveBy(const Offset(0, 300));
      await t.pump();
      expect(t.getRect(find.text('0')), before, reason: '$os');
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
      await g.up();
      await t.pumpAndSettle();
    }
  });

  testWidgets('애니메이션 줄이기를 켜면 바로 완성된 모습이 된다', (t) async {
    await t.pumpWidget(MaterialApp(theme: albumTheme(Brightness.light), home: const MediaQuery(data: MediaQueryData(disableAnimations: true), child: Scaffold(body: Column(children: [CountUp(1234, style: Type.number), Spinner(), WaxCircle(child: Text('가'))])))));
    await t.pump();
    expect(find.text('1,234'), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
