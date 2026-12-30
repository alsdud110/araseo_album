import 'dart:math';
import 'dart:typed_data';

import 'package:araseo_album/core/database/albums.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/similar/grouping.dart';
import 'package:araseo_album/services/similar/image_hash.dart';
import 'package:araseo_album/services/similar/print_stage.dart';
import 'package:araseo_album/services/similar/similar_finder.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

int distance(Uint8List a, Uint8List b) {
  var d = 0;
  for (var i = 0; i < 256; i++) {
    if ((a[i >> 3] ^ b[i >> 3]) >> (i & 7) & 1 == 1) d++;
  }
  return d;
}

void main() {
  final rnd = Random(3);
  Uint8List bits([Random? r]) => Uint8List.fromList([for (var i = 0; i < 32; i++) (r ?? rnd).nextInt(256)]);
  Uint8List flip(Uint8List h, int n, [int seed = 1]) {
    final out = Uint8List.fromList(h), all = [for (var i = 0; i < 256; i++) i]..shuffle(Random(seed));
    for (final i in all.take(n)) {
      out[i >> 3] ^= 1 << (i & 7);
    }
    return out;
  }

  PrintInfo p(int id, Uint8List h, {int? t, int w = 400, int height = 300, int size = 1, double q = 9, double sharp = 1, String? digest, double? lat, bool shot = false}) => PrintInfo(id: id, hash: h, quality: q, sharpness: sharp, digest: digest, takenAt: t, width: w, height: height, size: size, latitude: lat, longitude: lat == null ? null : 127, screenshot: shot);
  List<(SimilarKind, List<int>, int)> run(List<PrintInfo> x) => [for (final g in Grouping(x).run()) (g.kind, g.ids, g.best)];
  void same(List<PrintInfo> x, List<(SimilarKind, List<int>, int)> want) => expect('${run(x)}', '$want');

  group('지문', () {
    test('같은 그림에 잡티가 있어도 가깝고, 다른 그림은 멀다', () {
      final a = ImageHash.of(pattern(1));
      expect(distance(a.bits, ImageHash.of(pattern(1, noise: 3)).bits), lessThanOrEqualTo(31));
      for (var i = 2; i < 40; i++) {
        expect(distance(a.bits, ImageHash.of(pattern(i)).bits), greaterThan(Grouping.soonBits));
      }
      expect(a.quality, greaterThan(Grouping.minQuality));
    });
    test('밋밋한 그림은 품질이 낮고, 크기가 틀리면 거절한다', () {
      expect(ImageHash.of(Uint8List(4096)).quality, 0);
      expect(() => ImageHash.of(Uint8List(10)), throwsArgumentError);
    });
  });

  group('묶기', () {
    final a = bits(), b = bits();
    test('똑같은 파일, 작게 줄인 사본, 잇따라 찍은 사진을 까닭과 함께 묶는다', () {
      same([p(1, a, digest: 'x'), p(2, a, digest: 'x'), p(3, b)], [(SimilarKind.same, [1, 2], 1)]);
      same([p(1, a, w: 200, height: 150, t: 5), p(2, flip(a, 20), t: 9 << 40)], [(SimilarKind.copy, [1, 2], 2)]);
      same([p(1, a, t: 0), p(2, flip(a, 60), t: 3000, sharp: 5), p(3, b, t: 4000)], [(SimilarKind.burst, [1, 2], 2)]);
    });
    test('시간이 멀거나, 위치가 멀거나, 시각을 모르면 비슷하기만 한 사진은 묶지 않는다', () {
      final c = flip(a, 60);
      same([p(1, a, t: 0), p(2, c, t: 11 * 60000)], []);
      same([p(1, a, t: 0), p(2, c, t: 120000)], []);
      same([p(1, a, t: 0, lat: 37), p(2, c, t: 1000, lat: 38)], []);
      same([p(1, a), p(2, c)], []);
    });
    test('스크린샷과 밋밋한 사진은 파일이 똑같을 때만 묶는다', () {
      same([p(1, a, shot: true, t: 1), p(2, a, shot: true, t: 2)], []);
      same([p(1, a, q: 1), p(2, a, q: 1)], []);
      same([p(1, a, shot: true, digest: 'x'), p(2, a, shot: true, digest: 'x')], [(SimilarKind.same, [1, 2], 1)]);
    });
    test('비율이 다르면 사본이 아니고, 돌려 저장한 것은 사본이다', () {
      same([p(1, a), p(2, a, w: 300, height: 300)], []);
      same([p(1, a), p(2, a, w: 300, height: 400)], [(SimilarKind.copy, [1, 2], 1)]);
    });
    test('조금씩 달라지는 사진이 꼬리를 물고 하나로 이어지지 않는다', () {
      final order = [for (var i = 0; i < 256; i++) i]..shuffle(Random(5));
      Uint8List step(int n) {
        final out = Uint8List.fromList(a);
        for (final i in order.take(n)) {
          out[i >> 3] ^= 1 << (i & 7);
        }
        return out;
      }

      final photos = [for (var i = 0; i < 9; i++) p(i + 1, step(i * 28))];
      for (final g in run(photos)) {
        for (final x in g.$2) {
          for (final y in g.$2) {
            expect(distance(photos[x - 1].hash, photos[y - 1].hash), lessThanOrEqualTo(31));
          }
        }
      }
    });
    test('31비트까지 다른 사본을 색인으로 빠짐없이 찾는다', () {
      final r = Random(8), photos = <PrintInfo>[];
      for (var i = 0; i < 1000; i++) {
        final h = bits(r);
        photos..add(p(i * 2, h))..add(p(i * 2 + 1, flip(h, r.nextInt(32), i)));
      }
      final g = run(photos);
      expect([g.length, g.every((x) => x.$2.length == 2 && x.$2[0] ~/ 2 == x.$2[1] ~/ 2)], [1000, true]);
    });
    test('10만 장에서 비교 횟수가 전체 쌍보다 훨씬 적다', () {
      (int, int) cost(int n) {
        final r = Random(n), w = Stopwatch()..start();
        final g = Grouping([for (var i = 0; i < n; i++) p(i, bits(r), t: i * 20000)]);
        expect(g.run(), isEmpty);
        return (g.comparisons, w.elapsedMilliseconds);
      }

      final small = cost(25000), big = cost(100000);
      // ignore: avoid_print
      print('비교 횟수(PC, 합성 지문): 2.5만 장 ${small.$1}, 10만 장 ${big.$1}, ${big.$2}ms');
      expect(big.$1, lessThan(100000 * 99999 ~/ 2 ~/ 50));
    });
    test('같은 사진이 5천 장이어도 비교가 터지지 않는다', () {
      final g = Grouping([for (var i = 0; i < 5000; i++) p(i, a, digest: 'x')]);
      expect([g.run().single.ids.length, g.comparisons], [5000, 0]);
    });
  });

  group('저장', () {
    late AlbumDatabase db;
    late FakeLibrary lib;
    setUp(() {
      db = AlbumDatabase(NativeDatabase.memory());
      lib = FakeLibrary();
      for (var i = 1; i <= 6; i++) {
        lib.put(i, taken: i * 86400000, size: 100 + i, width: 400, height: 300);
      }
    });
    tearDown(() => db.close());
    Future<bool> analyze() async {
      final stages = <AnalysisStage<Object?>>[MetadataStage(lib), PrintStage(lib)];
      await LibrarySync(db, lib, stages: {for (final s in stages) s.id: s.version}).run(await lib.access());
      await AnalysisEngine(db, stages, overheated: lib.overheated).run();
      return SimilarFinder(db, lib).run();
    }

    Future<List<List<int>>> groups() async => [for (final g in await db.similarSets()) g.ids];

    test('크기가 같은 사진만 파일을 읽고, 달라진 것이 없으면 다시 묶지 않는다', () async {
      lib.put(2, taken: 86400000, size: 101, width: 400, height: 300);
      lib.bytes[1] = lib.bytes[2] = 'same';
      lib.lumas[2] = pattern(1);
      expect(await analyze(), isTrue);
      expect(lib.digested.toSet(), {'1', '2'});
      final g = (await db.similarSets()).single;
      expect([g.kind, g.ids], [SimilarKind.same, [1, 2]]);
      expect(await analyze(), isFalse);
      expect(lib.digested.length, 2);
    });
    test('파일 크기를 모르면(iOS) 지문이 똑같은 사진만 읽어 확인한다', () async {
      for (var i = 1; i <= 6; i++) {
        lib.put(i, taken: i * 86400000, size: 0, width: 400, height: 300);
      }
      lib.bytes[1] = lib.bytes[2] = 'same';
      lib.lumas[2] = pattern(1);
      await analyze();
      expect(lib.digested.toSet(), {'1', '2'});
      expect((await db.similarSets()).single.kind, SimilarKind.same);
    });
    test('파일을 확인할 사진을 고를 때 사진마다 전체를 훑지 않는다', () async {
      final plan = [for (final r in await db.customSelect('EXPLAIN QUERY PLAN ${SimilarFinder.digestTodo}').get()) r.read<String>('detail')];
      expect(plan, contains(startsWith('SEARCH q USING COVERING INDEX prints_hash')));
      expect(plan.where((d) => d.startsWith('SCAN') || d.contains('(visibility=?)')), isEmpty, reason: '$plan');
    });
    test('묶음을 풀면 다시 분석해도 묶이지 않고, 새 사진은 새로 묶인다', () async {
      lib.lumas[2] = pattern(1);
      await analyze();
      expect(await groups(), [[1, 2]]);
      await db.keepApart([1, 2]);
      expect(await groups(), isEmpty);
      await db.resetAnalysis();
      await analyze();
      expect(await groups(), isEmpty);
      lib.lumas[7] = pattern(3);
      lib.put(7, taken: 1, size: 9, width: 200, height: 150);
      expect(await analyze(), isTrue);
      expect((await groups()).single.toSet(), {3, 7});
    });
    test('사진이 지워져 한 장만 남으면 묶음이 사라지고, 읽지 못한 사진은 실패로 센다', () async {
      lib.lumas[2] = pattern(1);
      lib.lumas[5] = null;
      await analyze();
      final c = await db.progress([1, 5]);
      expect([c.total, c.done, c.failed], [6, 5, 1]);
      expect(await groups(), hasLength(1));
      lib.photos.remove(2);
      lib.generation++;
      await analyze();
      expect(await groups(), isEmpty);
    });
    test('기록을 지우면 지문과 묶음도 지워진다', () async {
      lib.lumas[2] = pattern(1);
      await analyze();
      await db.wipe();
      expect([(await db.select(db.prints).get()).length, (await db.select(db.similars).get()).length], [0, 0]);
    });
  });
}
