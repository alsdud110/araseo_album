import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photo_probe/main.dart';
import 'package:photo_probe/ui/text_anim.dart';

// 가짜 응답(Mock). 화면 동작만 확인한다.
Map<String, Object> st(String scope, int visible, int pending) => {'scope': scope, 'visible': visible, 'pending': pending, 'done': visible - pending};
const result = {'n': 1000, 'workers': 2, 'ms': 20000, 'decodeP50': 12.0, 'decodeP95': 40.0, 'exifP50': 3.0, 'exifP95': 9.0, 'location': true, 'peakPssMB': 210, 'thermal': 1};

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;
  final calls = <MethodCall>[];
  late Map<String, Object> stats;
  Future<Object?> Function(MethodCall)? extra;

  Future<void> open(WidgetTester t, {double scale = 1, Size size = const Size(360, 720)}) async {
    calls.clear();
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      calls.add(c);
      if (c.method == 'stats') return stats;
      return extra == null ? <String, Object>{} : await extra!(c);
    });
    await t.pumpWidget(const ProbeApp());
    await t.pumpAndSettle();
  }

  Finder txt(String s) => find.byWidgetPredicate((w) => w is Text && (w.data ?? '').replaceAll('\u2060', '') == s);
  int count(String m) => calls.where((c) => c.method == m).length;
  Future<void> tapText(WidgetTester t, String s) async {
    await t.ensureVisible(txt(s));
    await t.pump();
    await t.tap(txt(s));
  }

  setUp(() => extra = null);

  test('천 단위 쉼표', () => expect([0, 999, 1000, 1234567].map(comma), ['0', '999', '1,000', '1,234,567']));

  testWidgets('권한이 없으면 색인과 측정이 눌리지 않는다', (t) async {
    stats = st('none', 0, 0);
    await open(t);
    await tapText(t, '목록 만들기');
    await tapText(t, '1,000장 재기');
    expect(count('sync') + count('analyze'), 0);
    await tapText(t, '사진 접근 허용');
    expect(count('request'), 1);
  });

  testWidgets('잴 사진이 없으면 0장 측정을 하지 않는다', (t) async {
    stats = st('full', 500, 0);
    await open(t);
    await tapText(t, '1,000장 재기');
    await t.pump(const Duration(milliseconds: 300));
    expect(count('analyze'), 0);
    expect(txt('새로 잴 사진이 없어요').evaluate().length + find.text('새로 잴 사진이 없어요').evaluate().length, greaterThan(0));
    await t.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('측정 중에는 움직이는 요소가 없고, 멈추기는 한 번만 보낸다', (t) async {
    stats = st('full', 5000, 5000);
    final done = Completer<Object?>();
    extra = (c) async => c.method == 'analyze' ? await done.future : <String, Object>{};
    await open(t);
    await tapText(t, '1,000장 재기');
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(t.binding.hasScheduledFrame, isFalse);
    expect(calls.firstWhere((c) => c.method == 'analyze').arguments, {'n': 1000});
    await tapText(t, '멈추기');
    await t.pump();
    await tapText(t, '멈추기');
    expect(count('stop'), 1);
    done.complete(result);
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(txt('20.0 ms'), findsOneWidget);
  });

  testWidgets('전체 측정은 확인을 받은 뒤에만 시작한다', (t) async {
    stats = st('full', 5000, 5000);
    extra = (c) async => result;
    await open(t);
    await tapText(t, '남은 사진 모두 재기');
    await t.pumpAndSettle();
    expect(count('analyze'), 0);
    await t.tap(txt('나중에'));
    await t.pumpAndSettle();
    expect(count('analyze'), 0);
    await tapText(t, '남은 사진 모두 재기');
    await t.pumpAndSettle();
    await t.tap(txt('모두 재기'));
    await t.pumpAndSettle(const Duration(seconds: 1));
    expect(count('analyze'), 1);
  });

  testWidgets('오류 문구에 내부 정보가 없다', (t) async {
    stats = st('full', 10, 10);
    extra = (c) async => throw PlatformException(code: 'probe', message: '/storage/secret.jpg');
    await open(t);
    await tapText(t, '1,000장 재기');
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('secret'), findsNothing);
    expect(find.textContaining('측정이 멈췄어요'), findsOneWidget);
    await t.pumpAndSettle(const Duration(seconds: 1));
  });

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final w in [320.0, 390.0]) {
      testWidgets('글자 $scale배, 폭 $w에서 넘치지 않는다', (t) async {
        stats = st('partial', 100000, 100000);
        extra = (c) async => result;
        await open(t, scale: scale, size: Size(w, 700));
        await tapText(t, '1,000장 재기');
        await t.pumpAndSettle(const Duration(seconds: 1));
        for (final b in ['남은 사진 모두 재기', '원본 값 보기']) {
          await tapText(t, b);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          Navigator.of(t.element(find.byType(Probe))).pop();
          await t.pumpAndSettle();
        }
      });
    }
  }
}
