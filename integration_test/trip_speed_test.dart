// ignore_for_file: avoid_print
import 'dart:io';

import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/geolocation/geo_worker.dart';
import 'package:araseo_album/services/geolocation/place_stage.dart';
import 'package:araseo_album/services/photo_library/channel_photo_library.dart';
import 'package:araseo_album/services/similar/print_stage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// 실기기에서 분석하는 동안과 쉬는 동안 화면용 작은 사진을 만드는 시간을 잰다.
/// 앱의 기록은 건드리지 않고 임시 폴더에 새 DB를 만든다. 숫자만 출력하고 사진 이름·좌표는 남기지 않는다.
/// flutter test integration_test/trip_speed_test.dart -d <기기>  (끝나면 앱이 지워진다. 앱의 기록도 함께 사라진다)
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('분석 중 썸네일 시간', timeout: const Timeout(Duration(minutes: 60)), (t) async {
    await t.runAsync(() async {
      const lib = ChannelPhotoLibrary();
      final dir = await Directory.systemTemp.createTemp('speed'), db = AlbumDatabase.open(dir.path), geo = GeoWorker();
      final stages = <AnalysisStage<Object?>>[const MetadataStage(lib), PlaceStage(geo), const PrintStage(lib)];
      Future<int> ms(Future<void> Function() f) async {
        final w = Stopwatch()..start();
        await f();
        return w.elapsedMilliseconds;
      }

      // 시험 명령은 끝나면 앱을 지우므로 매번 새로 깔린다. 권한 창이 뜨면 폰에서 허용해야 한다.
      final access = await lib.requestAccess();
      print('[speed] 권한 ${access.scope}');
      print('[speed] 동기화 ${await ms(() => LibrarySync(db, lib, stages: {for (final s in stages) s.id: s.version}).run(access))}ms');
      final shots = await db.customSelect('SELECT volume v, platform_id p FROM assets WHERE platform_id IS NOT NULL ORDER BY id').get();
      var next = 0;
      // 화면 한 장에 보이는 만큼(24장)을 화면처럼 한꺼번에 청한다. 캐시를 피하려고 매번 다른 사진을 쓴다.
      Future<void> thumbs() => Future.wait([for (var k = 0; k < 24; k++) lib.thumbnail(shots[(next + k) % shots.length].read('v'), shots[(next + k) % shots.length].read('p'), 256)]).whenComplete(() => next += 24);
      for (var i = 0; i < 3; i++) {
        print('[speed] 쉬는 중: 썸네일 24장 ${await ms(thumbs)}ms');
      }

      // 방금 설치해 첫 분석이 도는 때처럼 썸네일 요청과 분석을 겹친다.
      var busy = true;
      final first = ms(() => AnalysisEngine(db, stages).run()).whenComplete(() => busy = false);
      while (busy) {
        print('[speed] 분석 중: 썸네일 24장 ${await ms(thumbs)}ms');
        await Future<void>.delayed(const Duration(seconds: 10));
      }
      print('[speed] 첫 분석 ${await first}ms');
      for (var i = 0; i < 3; i++) {
        print('[speed] 쉬는 중: 썸네일 24장 ${await ms(thumbs)}ms');
      }

      geo.close();
      await db.close();
      await dir.delete(recursive: true);
    });
  });
}
