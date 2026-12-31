import 'dart:async';
import 'dart:io';

import 'package:album_design/album_design.dart';
import 'package:araseo_album/app/app.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/organizer.dart';
import 'package:araseo_album/services/photo_library/photo_library.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_library.dart';

void main() {
  late AlbumDatabase db;
  late FakeLibrary lib;

  setUpAll(() async {
    Future<ByteData> f(String p) async => ByteData.sublistView(await File('packages/album_design/assets/fonts/$p').readAsBytes());
    await (FontLoader('packages/album_design/LINESeedKR')..addFont(f('LINESeedKR-Rg.ttf'))..addFont(f('LINESeedKR-Bd.ttf'))).load();
  });
  setUp(() {
    db = AlbumDatabase(NativeDatabase.memory());
    lib = FakeLibrary();
    for (var i = 1; i <= 30; i++) {
      lib.put(i, taken: DateTime(2026, 10, 3).millisecondsSinceEpoch + i);
    }
  });

  // 화면은 기록이 바뀐 뒤 1초까지 늦게 따라온다.
  Future<void> settle(WidgetTester t) async {
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 1100));
    await t.pumpAndSettle();
  }

  Finder text(String s) => find.text(s.keepAll);
  Future<void> open(WidgetTester t, {double scale = 1, Size size = const Size(390, 844)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), photoLibraryProvider.overrideWithValue(lib), placeResolverProvider.overrideWithValue(DirectResolver())], child: const AlbumApp()));
    await settle(t);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(minutes: 2));
    await db.close();
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('첫 화면 → 허용 → 색인과 분석 → 다음 실행은 바로 홈', (t) async {
    await open(t);
    expect(find.textContaining('찍기만'.keepAll), findsOneWidget);
    expect(await t.runAsync(() => db.select(db.assets).get()), isEmpty, reason: '허용 전에는 사진첩을 읽지 않는다');
    await t.tap(find.byType(AlbumButton));
    await settle(t);
    expect(text('사진 30장을 모두 봤어요'), findsOneWidget);
    expect(find.byType(PhotoCell), findsWidgets);
    await t.pumpWidget(const SizedBox());
    await open(t);
    expect(text('사진 30장을 모두 봤어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('거절하면 설정으로 안내한다', (t) async {
    lib.scope = AccessScope.none;
    await open(t);
    await t.tap(find.byType(AlbumButton));
    await settle(t);
    expect(find.text('설정 열기'), findsOneWidget);
    await close(t);
  });

  testWidgets('일부만 고르면 그 수를 보여 준다', (t) async {
    lib
      ..scope = AccessScope.partial
      ..picked = {1, 2, 3};
    await open(t);
    await t.tap(find.byType(AlbumButton));
    await settle(t);
    expect(text('고른 사진 3장만 보고 있어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('멈춤은 다시 켜도 유지되고 이어 보면 끝난다', (t) async {
    await db.putSetting('started', '1');
    await db.putSetting('paused', '1');
    await open(t);
    expect([lib.metaCalls, find.text('이어 보기').evaluate().length], [0, 1]);
    await t.tap(find.text('이어 보기'));
    await settle(t);
    expect(text('사진 30장을 모두 봤어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('지문보다 날짜와 장소를 먼저 끝내고, 남은 진행은 정리 탭에 보인다', (t) async {
    await db.putSetting('started', '1');
    for (var i = 100; i < 400; i++) {
      lib.put(i, taken: DateTime(2026, 9, 1).millisecondsSinceEpoch + i);
    }
    final gate = Completer<void>();
    lib.beforePrints = () => gate.future;
    await open(t);
    expect(await db.progress(Organizer.basics.toList()).then((n) => n.pending), 0);
    expect(text('사진 330장의 날짜와 장소를 다 봤어요. 닮은 사진은 정리 탭에서 이어서 찾아요.'), findsOneWidget);
    expect(find.byType(AnalysisBar), findsNothing);
    await t.tap(find.text('정리'));
    await settle(t);
    expect(text('330장 중 0장 봤어요'), findsOneWidget);
    gate.complete();
    await settle(t);
    expect(find.byType(AnalysisBar), findsNothing);
    await close(t);
  });

  testWidgets('읽는 중에는 어디까지 봤는지 알린다', (t) async {
    await db.putSetting('started', '1');
    for (var i = 100; i < 460; i++) {
      lib.put(i, taken: DateTime(2024, 3, 5).millisecondsSinceEpoch + i);
    }
    final gate = Completer<void>();
    lib.beforeMeta = () => lib.metaCalls > 4 ? gate.future : Future.value();
    await open(t);
    expect(text('2024년 3월 사진까지 봤어요.'), findsOneWidget);
    expect(text('장소를 모르는 사진'), findsNothing);
    expect(text('앱을 닫아도 괜찮아요. 다시 열면 이어서 봐요.'), findsOneWidget);
    gate.complete();
    await settle(t);
    expect(text('사진 390장을 모두 봤어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('크게 본 사진을 공유하고, 못 하면 까닭을 알린다', (t) async {
    await db.putSetting('started', '1');
    await open(t);
    await t.tap(find.byType(PhotoCell).first);
    await t.pump();
    await t.pump(const Duration(seconds: 2));
    await t.tap(find.byTooltip('공유하기'));
    await t.pump();
    expect(lib.shared, ['30']);
    lib.shareError = const ShareFailed(cloud: true);
    await t.tap(find.byTooltip('공유하기'));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('iCloud에서'.keepAll), findsOneWidget);
    expect(find.byTooltip('공유하기'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await close(t);
  });

  testWidgets('뜨거우면 쉬었다가 식으면 이어서 한다', (t) async {
    await db.putSetting('started', '1');
    lib.hot = true;
    await open(t);
    expect(text('폰이 뜨거워서 잠깐 쉬고 있어요'), findsOneWidget);
    lib.hot = false;
    await t.pump(const Duration(minutes: 1));
    await settle(t);
    expect(text('사진 30장을 모두 봤어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('조회가 실패하면 알리고 다시 읽는다', (t) async {
    await db.putSetting('started', '1');
    lib.failPageAt = 1;
    await open(t);
    expect(find.text('다시 읽기'), findsOneWidget);
    await t.tap(find.text('다시 읽기'));
    await settle(t);
    expect(text('사진 30장을 모두 봤어요'), findsOneWidget);
    await close(t);
  });

  testWidgets('기록 지우기는 확인을 받고 첫 화면으로 돌아간다', (t) async {
    await db.putSetting('started', '1');
    await open(t);
    await t.tap(find.byTooltip('설정'));
    await settle(t);
    await t.tap(text('분석 기록 지우기'));
    await settle(t);
    await t.tap(find.text('그만두기'));
    await settle(t);
    expect((await db.select(db.assets).get()).length, 30);
    await t.tap(text('분석 기록 지우기'));
    await settle(t);
    await t.tap(find.text('지우기'));
    await settle(t);
    expect(find.textContaining('찍기만'.keepAll), findsOneWidget);
    expect(await db.select(db.assets).get(), isEmpty);
    expect(lib.photos.length, 30);
    await close(t);
  });

  testWidgets('분석 중에 기록을 지워도 옛 작업이 다시 쓰지 않는다', (t) async {
    await db.putSetting('started', '1');
    await open(t);
    final organizer = ProviderScope.containerOf(t.element(find.byType(AlbumApp))).read(organizerProvider.notifier);
    for (var i = 100; i < 400; i++) {
      lib.put(i, taken: i);
    }
    final a = organizer.refresh();
    final b = organizer.wipe();
    await settle(t);
    await a;
    await b;
    expect([(await db.select(db.assets).get()).length, (await db.select(db.stages).get()).length, (await db.select(db.syncPoints).get()).length], [0, 0, 0]);
    await close(t);
  });

  for (final (scale, size) in [(1.0, const Size(320, 640)), (2.0, const Size(360, 740)), (1.3, const Size(840, 400))]) {
    testWidgets('글자 $scale배, ${size.width.toInt()}폭에서 넘치지 않는다', (t) async {
      await open(t, scale: scale, size: size);
      await t.tap(find.byType(AlbumButton));
      await settle(t);
      await t.tap(find.byTooltip('설정'));
      await settle(t);
      await t.scrollUntilVisible(text('분석 기록 지우기'), 100);
      await settle(t);
      await t.tap(text('분석 기록 지우기'));
      await settle(t);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }
}
