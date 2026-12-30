import 'dart:io';

import 'package:album_design/album_design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> loadFonts() async {
  Future<ByteData> f(String p) async => ByteData.sublistView(await File(p).readAsBytes());
  await (FontLoader('packages/album_design/LINESeedKR')..addFont(f('assets/fonts/LINESeedKR-Rg.ttf'))..addFont(f('assets/fonts/LINESeedKR-Bd.ttf'))).load();
  await (FontLoader('MaterialIcons')..addFont(f('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'))).load();
}

Future<void> show(WidgetTester t, Widget w, {Size size = const Size(390, 844), double scale = 1, Brightness mode = Brightness.light, double dpr = 1}) async {
  t.view.physicalSize = size * dpr;
  t.view.devicePixelRatio = dpr;
  t.view.padding = FakeViewPadding(top: 44 * dpr, bottom: 24 * dpr);
  t.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
  await t.pumpWidget(MaterialApp(key: UniqueKey(), debugShowCheckedModeBanner: false, theme: albumTheme(mode), home: w));
  await t.pumpAndSettle();
}
