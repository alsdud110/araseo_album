import 'package:album_design/album_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('사진은 뒤에서부터 한 장씩 쌓이고, 끝에는 세 장이 다 놓인다', () {
    expect([for (var i = 0; i < 3; i++) StackPainter.cardAt(.1, i)], [greaterThan(0), 0, 0]);
    expect([for (var i = 0; i < 3; i++) StackPainter.cardAt(.6, i)], [1, greaterThan(.9), greaterThan(0)]);
    expect([for (var i = 0; i < 3; i++) StackPainter.cardAt(.9, i)], [1, closeTo(1, .001), closeTo(1, .001)]);
  });

  for (final reduce in [false, true]) {
    testWidgets(reduce ? '애니메이션 줄이기면 바로 끝난다' : '다 쌓이면 한 번만 알린다', (t) async {
      var done = 0;
      await t.pumpWidget(MediaQuery(data: MediaQueryData(disableAnimations: reduce), child: Directionality(textDirection: TextDirection.ltr, child: Center(child: StackSplash(onDone: () => done++)))));
      await t.pump();
      expect(done, reduce ? 1 : 0);
      await t.pump(Motion.stack);
      await t.pump(const Duration(seconds: 1));
      expect(done, 1);
    });
  }
}
