@Tags(['render'])
library;

// 화면 시안을 docs/design/screens에 그린다: flutter test test/render_test.dart --update-goldens
import 'package:album_design/album_design.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'prototype/screens.dart';
import 'support.dart';

const out = '../../../docs/design';

void main() {
  setUpAll(loadFonts);
  for (final (suffix, mode) in [('light', Brightness.light), ('dark', Brightness.dark)]) {
    testWidgets('화면 $suffix', (t) async {
      for (final e in screens.entries) {
        await show(t, e.value, mode: mode, dpr: 2);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('$out/screens/${e.key}_$suffix.png'));
      }
      await show(t, const TripDetail(), mode: mode, dpr: 2);
      showSheet<void>(t.element(find.byType(TripDetail)), (_) => const ReasonSheet());
      await t.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('$out/screens/04_trip_reason_$suffix.png'));
    });
  }
}
