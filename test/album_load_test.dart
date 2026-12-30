import 'dart:io';
import 'dart:math';

import 'package:araseo_album/core/database/albums.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/features/albums/spots.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

void main() => test('5만 장 앨범 조회(PC, 실기기 성능 아님)', () async {
      final dir = Directory.systemTemp.createTempSync('album'), db = AlbumDatabase.open(dir.path), lib = FakeLibrary(), rnd = Random(1);
      const n = 50000;
      final t0 = DateTime.utc(2018).millisecondsSinceEpoch;
      for (var i = 0; i < n; i++) {
        lib.put(i, taken: t0 + i * 5400000);
      }
      await LibrarySync(db, lib, stages: {1: 1, 2: 1}).run(await lib.access());
      // 실제 판정 속도도 함께 잰다. 80%는 서울·경기, 20%는 전국과 해외
      final points = [for (var i = 0; i < n; i++) i % 5 > 0 ? (37.3 + rnd.nextDouble() * .4, 126.8 + rnd.nextDouble() * .4) : i % 10 == 0 ? (34.5 + rnd.nextDouble() * 3, 126.5 + rnd.nextDouble() * 2.5) : (33 + rnd.nextDouble() * 5, 131 + rnd.nextDouble() * 8)];
      final w = Stopwatch()..start(), places = await DirectResolver().locate(points), geo = w.elapsedMilliseconds;
      await db.transaction(() async {
        final ids = <Object?, int>{};
        for (final p in places.nonNulls) {
          if (!ids.containsKey(p)) ids[p] = await db.into(db.places).insert(PlacesCompanion.insert(countryCode: p.countryCode, country: p.country, region: p.region, district: p.district));
        }
        for (var i = 0; i < n; i++) {
          await db.customStatement('UPDATE assets SET latitude=?, longitude=?, place_id=? WHERE id=?', [points[i].$1, points[i].$2, ids[places[i]], i + 1]);
        }
      });
      final out = <String>['장소 판정 $geo ms'];
      Future<T> time<T>(String name, Future<T> Function() f) async {
        w.reset();
        final r = await f();
        out.add('$name ${w.elapsedMilliseconds} ms');
        return r;
      }

      const korea = AlbumFilter(country: 'KR');
      final all = await time('모든 사진', () => db.sections(const AlbumFilter()));
      expect(all.fold(0, (n, s) => n + s.ids.length), n);
      await time('해', () => db.dates(DateUnit.year));
      await time('한 달의 날', () => db.dates(DateUnit.day, filter: const AlbumFilter(from: 20240100, to: 20240131)));
      await time('나라', () => db.placeGroups(PlaceLevel.country));
      await time('국내 사진', () => db.sections(korea));
      final cells = await time('국내 격자', () => db.spotCells(korea));
      await time('자주 간 곳 묶기(${cells.length}칸)', () async => groupSpots(cells, const []));
      await time('모르는 사진 수', () => db.countOf(const AlbumFilter(noPlace: true)));
      // ignore: avoid_print
      print(out.join(', '));
      await db.close();
      dir.deleteSync(recursive: true);
    }, timeout: const Timeout(Duration(minutes: 3)));
