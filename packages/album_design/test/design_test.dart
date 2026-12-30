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

  testWidgets('애니메이션 줄이기를 켜면 바로 완성된 모습이 된다', (t) async {
    await t.pumpWidget(MaterialApp(theme: albumTheme(Brightness.light), home: const MediaQuery(data: MediaQueryData(disableAnimations: true), child: Scaffold(body: Column(children: [CountUp(1234, style: Type.number), Spinner(), WaxCircle(child: Text('가'))])))));
    await t.pump();
    expect(find.text('1,234'), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
