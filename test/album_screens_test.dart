import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:album_design/album_design.dart';
import 'package:araseo_album/app/app.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/features/albums/map_screen.dart';
import 'package:araseo_album/services/analysis_queue/organizer.dart';
import 'package:araseo_album/features/trips/trip_widgets.dart';
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_library.dart';

/// SHOTS=<폴더>를 주면 화면을 그림으로 남긴다. 사진은 모두 시험용 그림이다.
final shots = Platform.environment['SHOTS'];

void main() {
  late AlbumDatabase db;
  late FakeLibrary lib;
  late Uint8List picture;

  setUpAll(() async {
    Future<ByteData> f(String p) async => ByteData.sublistView(await File(p).readAsBytes());
    const fonts = 'packages/album_design/assets/fonts';
    await (FontLoader('packages/album_design/LINESeedKR')..addFont(f('$fonts/LINESeedKR-Rg.ttf'))..addFont(f('$fonts/LINESeedKR-Bd.ttf'))).load();
    await (FontLoader('MaterialIcons')..addFont(f('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'))).load();
    final r = ui.PictureRecorder(), c = Canvas(r);
    c.drawRect(const Rect.fromLTWH(0, 0, 160, 120), Paint()..color = const Color(0xFF8FA9B8));
    c.drawRect(const Rect.fromLTWH(0, 70, 160, 50), Paint()..color = const Color(0xFF4E6B5A));
    c.drawCircle(const Offset(120, 30), 12, Paint()..color = const Color(0xFFF1E3B0));
    picture = (await (await r.endRecording().toImage(160, 120)).toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  });

  setUp(() async {
    db = AlbumDatabase(NativeDatabase.memory());
    lib = FakeLibrary()..image = picture;
    final rnd = Random(1);
    var id = 0;
    void trip(int n, int y, int m, int d, int days, double lat, double lon) {
      for (var i = 0; i < n; i++) {
        lib.put(++id, taken: DateTime.utc(y, m, d + i % days, 1 + i % 9, i % 60).millisecondsSinceEpoch, lat: lat + rnd.nextDouble() * .03, lon: lon + rnd.nextDouble() * .03);
      }
    }

    trip(60, 2026, 10, 3, 3, 33.45, 126.56);
    trip(40, 2026, 5, 2, 5, 10.21, 103.96);
    trip(80, 2026, 1, 1, 200, 37.55, 126.97);
    trip(20, 2025, 8, 1, 3, 35.15, 129.12);
    for (var i = 0; i < 5; i++) {
      lib.put(++id, lat: null, lon: null);
    }
    // 평소 지내는 동네. 닷새마다 한 장
    for (var i = 0; i < 30; i++) {
      lib.put(++id, taken: DateTime.utc(2025, 9, 10 + i * 5, 3).millisecondsSinceEpoch, lat: 37.55, lon: 126.97);
    }
    // 제주 여행 중에 위치 없이 찍힌 사진
    lib.put(10, taken: DateTime.utc(2026, 10, 3, 1, 9).millisecondsSinceEpoch, lat: null, lon: null);
    lib.put(++id, taken: DateTime.utc(2024, 3, 4).millisecondsSinceEpoch, lat: null, lon: null, name: 'Screenshot_1.png');
    // 다섯 장은 잇따라 찍은 사진, 두 장은 메신저로 다시 받은 사본
    for (var i = 0; i < 5; i++) {
      lib.lumas[++id] = pattern(9001, shift: i * .3);
      lib.sharp[id] = i == 4 ? 9 : 1;
      lib.put(id, taken: DateTime.utc(2024, 6, 2, 3, 0, i * 2).millisecondsSinceEpoch, lat: null, lon: null, width: 400, height: 300);
    }
    for (var i = 0; i < 2; i++) {
      lib.lumas[++id] = pattern(9002, noise: i);
      lib.put(id, taken: DateTime.utc(2024, 5, 12 + i * 9).millisecondsSinceEpoch, lat: null, lon: null, width: 400 >> i, height: 300 >> i, size: 900 >> i);
    }
    await db.putSetting('started', '1');
  });

  Finder text(String s) => find.text(s.keepAll);
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 400));
    }
  }

  Future<void> open(WidgetTester t, {double scale = 1, Size size = const Size(390, 844), Brightness mode = Brightness.light}) async {
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    t.view.padding = const FakeViewPadding(top: 88, bottom: 48);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    t.platformDispatcher.platformBrightnessTestValue = mode;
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

  var prefix = '';
  Future<void> shot(WidgetTester t, String name) async {
    expect(t.takeException(), isNull, reason: name);
    if (shots == null) return;
    await t.runAsync(() async {
      final layer = t.binding.renderViews.first.debugLayer! as OffsetLayer;
      final image = await layer.toImage(Offset.zero & t.view.physicalSize);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$prefix$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.drag(find.byType(Scrollable).last, const Offset(0, 5000));
      await settle(t);
    }
    if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
    await t.ensureVisible(f.first);
    await t.pump();
    await t.tap(f.first);
    await settle(t);
  }

  Future<void> back(WidgetTester t) => tap(t, find.byTooltip('뒤로').last);

  Future<void> tour(WidgetTester t) async {
    await shot(t, '01_home');
    await tap(t, find.text('앨범'));
    await shot(t, '02_albums');
    await tap(t, text('2026년'));
    await shot(t, '03_year');
    await tap(t, text('10월'));
    expect(text('60장'), findsOneWidget);
    await shot(t, '04_month');
    await tap(t, find.byType(PhotoCell));
    await shot(t, '05_viewer');
    expect(find.textContaining('제주특별자치도'.keepAll), findsOneWidget);
    await back(t);
    await back(t);
    await back(t);
    await tap(t, find.text('달력'));
    await shot(t, '06_calendar');
    await tap(t, find.text('기간 고르기'));
    await tap(t, find.bySemanticsLabel(RegExp('^2026년 10월 3일')));
    await shot(t, '07_range');
    await tap(t, find.bySemanticsLabel(RegExp('^2026년 10월 4일')));
    expect(text('40장, 2026년 10월 3일 – 10월 4일'), findsOneWidget);
    await back(t);
    await back(t);
    await tap(t, text('대한민국'));
    await shot(t, '08_country');
    await tap(t, text('제주특별자치도'));
    await tap(t, text('제주시'));
    await shot(t, '09_spots');
    await tap(t, text('이름 없는 곳'));
    await tap(t, find.byTooltip('이름 붙이기'));
    await t.enterText(find.byType(TextField), '할머니 댁');
    await shot(t, '10_name');
    await tap(t, find.text('저장'));
    await t.pump(const Duration(seconds: 3));
    expect(text('할머니 댁'), findsWidgets);
    await back(t);
    expect(text('할머니 댁'), findsOneWidget);
    await back(t);
    await back(t);
    await tap(t, find.byTooltip('지도'));
    await shot(t, '11_map_korea');
    await back(t);
    await back(t);
    await tap(t, find.text('지도'));
    await shot(t, '12_map_world');
    await back(t);
    await tap(t, text('날짜를 모르는 사진'));
    await shot(t, '13_nodate');
    expect(text('5장'), findsOneWidget);
    await tap(t, find.byType(PhotoCell));
    expect(find.textContaining('파일이'.keepAll), findsOneWidget);
    await shot(t, '14_nodate_viewer');
    await back(t);
    await back(t);
    await tap(t, text('스크린샷'));
    expect(text('1장'), findsOneWidget);
    await shot(t, '15_screenshots');
    await back(t);
    await tap(t, find.text('정리'));
    expect([text('2024년 6월 2일, 5장').evaluate().length, text('잇따라 찍은 사진이에요. 5번이 가장 또렷해요.').evaluate().length], [1, 1]);
    await shot(t, '16_tidy');
    await tap(t, find.text('펼치기'));
    await shot(t, '17_group');
    await tap(t, find.byType(PhotoCell));
    expect(find.text('1 / 5'), findsOneWidget);
    await back(t);
    await tap(t, find.text('묶음 풀기'));
    await t.pump(const Duration(seconds: 3));
    expect(text('2024년 6월 2일, 5장'), findsNothing);
    expect(text('크기나 화질만 다른 사본 같아요. 1번을 추천해요.').evaluate().length, 1);
    await tap(t, find.text('홈'));
    await tap(t, text('닮은 사진 묶음'));
    await shot(t, '18_from_home');
    await tap(t, find.text('홈'));
    await tap(t, text('제주 여행'));
    expect(text('2026년 10월 3일 – 10월 5일, 60장'), findsOneWidget);
    await shot(t, '19_trip');
    await tap(t, find.text('이렇게 묶은 이유'));
    expect(text('짐작한 사진 1장'), findsOneWidget);
    await shot(t, '20_why');
    await tap(t, find.text('짐작한 사진 보기'));
    expect(find.byType(PhotoCell), findsOneWidget);
    await back(t);
    await t.ensureVisible(find.byType(PhotoCell).first);
    await t.longPress(find.byType(PhotoCell).first);
    await settle(t);
    await shot(t, '21_photo');
    await tap(t, text('이 여행에서 빼기'));
    await tap(t, find.byTooltip('여행 고치기'));
    expect(text('뒤 여행과 합치기'), findsNothing);
    await tap(t, text('여기서 나누기'));
    await shot(t, '22_edit');
    await tap(t, find.text('두 여행으로 저장'));
    await shot(t, '23_split');
    expect(text('2026년 10월 3일 – 10월 5일, 59장'), findsNothing);
    await tap(t, find.byTooltip('여행 고치기'));
    await tap(t, text('뒤 여행과 합치기'));
    await shot(t, '24_merge');
    await tap(t, find.text('합치기'));
    await t.drag(find.byType(CustomScrollView).last, const Offset(0, 5000));
    await settle(t);
    expect(text('2026년 10월 3일 – 10월 5일, 59장'), findsOneWidget);
    await tap(t, find.byTooltip('더 보기'));
    await tap(t, text('이름 바꾸기'));
    await t.enterText(find.byType(TextField), '할머니랑 제주');
    await tap(t, find.text('저장'));
    expect(text('할머니랑 제주'), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
    await tap(t, find.byTooltip('더 보기'));
    await tap(t, text('여행이 아니에요'));
    expect(text('할머니랑 제주'), findsNothing);
    await tap(t, find.text('되돌리기'));
    expect(text('할머니랑 제주'), findsOneWidget);
    await tap(t, find.text('앨범'));
    await tap(t, find.text('모두 보기'));
    await shot(t, '25_trips');
    expect([text('할머니랑 제주').evaluate().length, find.byType(TripRow).evaluate().length, text('부산 여행').evaluate().length], [1, 3, 1]);
  }

  for (final (name, scale, size, mode) in [('light', 1.0, const Size(390, 844), Brightness.light), ('dark', 1.0, const Size(390, 844), Brightness.dark), ('big', 2.0, const Size(360, 740), Brightness.light), ('small', 1.3, const Size(320, 640), Brightness.light), ('wide', 1.0, const Size(900, 420), Brightness.light)]) {
    testWidgets('앨범 화면을 모두 돌아본다: $name', (t) async {
      prefix = '${name}_';
      final semantics = t.ensureSemantics();
      await open(t, scale: scale, size: size, mode: mode);
      await tour(t);
      semantics.dispose();
      await close(t);
    });
  }

  testWidgets('지도에서 칠해진 곳을 누르면 그곳으로 간다', (t) async {
    lib.photos.removeWhere((_, p) => p.lat == null || p.lat! < 33 || p.lat! > 34);
    await open(t);
    await tap(t, find.text('앨범'));
    await tap(t, find.text('지도'));
    // 제주시의 경계에는 추자도가 들어 있어 가운데는 바다다. 아래쪽 섬의 점을 누른다.
    final box = t.getRect(find.byType(InteractiveViewer)), frame = MapFrame.fit([for (final r in DirectResolver.geo.korea) if (r.name == '제주시') r], const [], box.size);
    await t.tapAt(box.topLeft + frame.point(12658000, 3346000));
    await settle(t);
    expect(find.byTooltip('지도'), findsNothing);
    expect(text('제주시'), findsOneWidget);
    expect(text('사진 찍은 자리'), findsOneWidget);
    await close(t);
  });

  testWidgets('세계 지도에서 경계에 없는 섬도 점을 누르면 열린다', (t) async {
    await open(t);
    await tap(t, find.text('앨범'));
    await tap(t, find.text('지도'));
    final at = find.byType(InteractiveViewer), data = ProviderScope.containerOf(t.element(at)).read(mapProvider('')).value!;
    final visited = [for (final r in data.shapes) if (r.code == 'KR' || r.code == 'VN') r], box = t.getRect(at);
    await t.tapAt(box.topLeft + MapFrame.fit(visited, data.cells, box.size).point(10397500, 1022000));
    await settle(t);
    expect(text('베트남'), findsOneWidget);
    await close(t);
  });

  testWidgets('크게 본 사진을 아래로 쓸어내리면 닫히고, 조금만 내리면 그대로다', (t) async {
    await open(t);
    await tap(t, find.text('앨범'));
    await tap(t, text('날짜를 모르는 사진'));
    await tap(t, find.byType(PhotoCell));
    final viewer = find.byType(PageView);
    await t.timedDrag(viewer, const Offset(0, 40), const Duration(milliseconds: 400));
    await settle(t);
    expect(viewer, findsOneWidget);
    await t.drag(viewer, const Offset(0, 300));
    await settle(t);
    expect(viewer, findsNothing);
    expect(text('5장'), findsOneWidget);
    await close(t);
  });

  testWidgets('크게 본 사진은 iCloud 원본을 받는 동안 있는 그림 위 가운데에 도는 표시를 둔다', (t) async {
    // 앞 시험에서 받아 둔 큰 그림을 쓰지 않게 한다.
    PaintingBinding.instance.imageCache.clear();
    final cloud = Completer<void>();
    lib.cloudWait = cloud.future;
    await open(t);
    await tap(t, find.text('앨범'));
    await tap(t, text('날짜를 모르는 사진'));
    await tap(t, find.byType(PhotoCell));
    final page = find.descendant(of: find.byType(PageView), matching: find.byType(Spinner));
    expect([page.evaluate().length, find.descendant(of: find.byType(PageView), matching: find.byType(RawImage)).evaluate().length], [1, 1]);
    expect(t.getCenter(page), t.getCenter(find.byType(PageView)));
    cloud.complete();
    await settle(t);
    expect(page, findsNothing);
    await close(t);
  });

  testWidgets('위치 권한이 없으면 알려 주고 날짜 앨범은 그대로 쓴다', (t) async {
    lib.location = false;
    await open(t);
    await tap(t, find.text('앨범'));
    expect([text('2026년').evaluate().length, find.text('위치 보기 허용하기').evaluate().length], [1, 1]);
    await close(t);
  });
}
