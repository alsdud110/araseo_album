import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:araseo_album/core/database/albums.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:araseo_album/services/analysis_queue/analysis_engine.dart';
import 'package:araseo_album/services/analysis_queue/analysis_stage.dart';
import 'package:araseo_album/services/analysis_queue/library_sync.dart';
import 'package:araseo_album/services/image_ai/image_stages.dart';
import 'package:araseo_album/services/image_ai/tag_set.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_library.dart';

/// 축 세 개짜리 태그 묶음: 0=dog, 1=animal(강아지면 뺌), 2=food(기준 없음)
TagSet small({int version = 1, double dog = .5}) => TagSet.parse(jsonEncode({
      'version': version,
      'model': 'test',
      'tags': [
        for (final (i, key, limit, unless) in [(0, 'dog', dog, <String>[]), (1, 'animal', .5, ['dog']), (2, 'food', null, <String>[])])
          {'key': key, 'label': key, 'threshold': limit, 'unless': unless, 'scale': 1 / 127, 'vector': base64Encode(Int8List.fromList([for (var a = 0; a < 3; a++) a == i ? 127 : 0]).buffer.asUint8List())},
      ],
    }));

Uint8List vec(int a, int b, int c) => Int8List.fromList([a, b, c]).buffer.asUint8List();

void main() {
  late AlbumDatabase db;
  late FakeLibrary lib;

  Future<StopReason> run(TagSet tags) async {
    final stages = <AnalysisStage<Object?>>[MetadataStage(lib), EmbedStage(lib), TagStage(db, tags)];
    await LibrarySync(db, lib, stages: {for (final s in stages) s.id: s.version}).run(await lib.access());
    return AnalysisEngine(db, stages).run();
  }

  Future<List<String>> tagsOf(int id) async => [for (final t in await db.tagsOf(id)) t.tag]..sort();

  setUp(() {
    db = AlbumDatabase(NativeDatabase.memory());
    lib = FakeLibrary();
  });
  tearDown(() => db.close());

  test('여러 태그가 붙고, 기준 없는 태그는 붙지 않고, 겹치는 태그는 뺀다', () {
    final s = small();
    expect(s.match(vec(127, 0, 0)).keys, ['dog']);
    expect(s.match(vec(90, 90, 0)).keys, ['dog']);
    expect(s.match(vec(0, 100, 100)).keys, ['animal']);
    expect(s.match(vec(0, 0, 127)), isEmpty);
    expect(s.match(vec(0, 0, 0)), isEmpty);
    expect(s.match(vec(127, 0, 0))['dog'], closeTo(1, 1e-6));
  });

  test('태그별로 모으고, 아무것도 아닌 사진과 읽지 못한 사진을 구분한다', () async {
    for (final (i, v) in [vec(127, 0, 0), vec(120, 5, 0), vec(0, 127, 0), vec(0, 0, 127), null].indexed) {
      lib.put(i + 1, taken: DateTime.utc(2026, 1, i + 1).millisecondsSinceEpoch);
      lib.vectors[i + 1] = v;
    }
    expect(await run(small()), StopReason.finished);
    final g = await db.tagGroups();
    expect([for (final x in g) '${x.key} ${x.count}'], ['dog 2', 'animal 1']);
    expect(g.first.cover, 2);
    expect(await db.countOf(const AlbumFilter(tag: 'dog', from: 20260102)), 1);
    expect((await db.sections(const AlbumFilter(noTag: true))).single.ids, [4]);
    final p = await db.progress([1, 3]);
    expect([p.total, p.done, p.failed, p.pending], [5, 4, 1, 0]);
  });

  test('화면 캡처는 폴더와 이름으로 알아보고 다른 태그를 붙이지 않는다', () async {
    lib.put(1, name: 'Screenshot_20261003.jpg');
    lib.vectors[1] = vec(127, 0, 0);
    await run(small());
    final t = (await db.tagsOf(1)).single;
    expect([t.tag, t.source], ['screenshot', TagSource.rule]);
  });

  test('기준이 바뀌면 사진을 다시 열지 않고 다시 고르며, 사용자가 고친 것은 남는다', () async {
    for (var i = 1; i <= 3; i++) {
      lib.put(i);
      lib.vectors[i] = vec(100, 60, 0);
    }
    await run(small());
    expect(await tagsOf(1), ['dog']);
    await db.setTag(1, 'dog', false);
    await db.setTag(2, 'food', true);
    final opened = lib.embedCalls;
    await run(small(version: 2, dog: .95));
    expect(lib.embedCalls, opened);
    expect([await tagsOf(1), await tagsOf(2), await tagsOf(3)], [['animal'], ['animal', 'food'], ['animal']]);
    await run(small(version: 3));
    expect([await tagsOf(1), await tagsOf(2), await tagsOf(3)], [<String>[], ['dog', 'food'], ['dog']]);
  });

  test('사진이 바뀌면 벡터와 태그를 새로 만들고, 처음부터 다시 봐도 고친 것은 남는다', () async {
    lib.put(1);
    lib.vectors[1] = vec(127, 0, 0);
    await run(small());
    await db.setTag(1, 'food', true);
    lib.put(1, size: 200, modified: 2);
    lib.vectors[1] = vec(0, 127, 0);
    await run(small());
    expect(await tagsOf(1), ['animal', 'food']);
    await db.resetAnalysis();
    await run(small());
    expect(await tagsOf(1), ['animal', 'food']);
  });

  test('모델을 켤 수 없으면 사진을 실패로 적지 않고 나머지를 마친 뒤, 켜지면 이어서 한다', () async {
    for (var i = 1; i <= 40; i++) {
      lib.put(i);
      lib.vectors[i] = vec(127, 0, 0);
    }
    lib.model = false;
    for (var i = 0; i < 5; i++) {
      expect(await run(small()), StopReason.limited);
    }
    expect([(await db.counts(1)).done, (await db.counts(3)).pending], [40, 40]);
    lib.model = true;
    expect(await run(small()), StopReason.finished);
    expect((await db.tagGroups()).single.count, 40);
  });

  test('기록을 지우면 벡터와 태그도 지운다', () async {
    lib.put(1);
    lib.vectors[1] = vec(127, 0, 0);
    await run(small());
    await db.wipe();
    expect([(await db.select(db.embeddings).get()).length, (await db.select(db.photoTags).get()).length], [0, 0]);
  });

  test('앱에 넣은 태그 파일: 지시서의 태그가 모두 있고 벡터 길이가 모델과 같다', () {
    final s = TagSet.parse(File('assets/tags.json').readAsStringSync());
    expect(s.byKey.keys, containsAll(['person', 'selfie', 'food', 'cafe', 'car', 'landscape', 'sea', 'mountain', 'sky', 'building', 'dog', 'cat', 'animal', 'sports', 'shopping', 'document', 'receipt', 'screenshot']));
    expect({for (final t in s.tags) t.vector.length}, {768});
    expect(s.tags.where((t) => t.unless.any((u) => !s.byKey.containsKey(u))), isEmpty);
  });

  test('5만 장의 벡터와 태그 조회', () async {
    await db.batch((b) {
      b.insertAll(db.assets, [for (var i = 1; i <= 50000; i++) AssetsCompanion.insert(volume: 'm', platformId: Value('$i'), name: 'n$i', path: 'p', mime: 'i', size: 1, width: 1, height: 1, modifiedAt: 1, takenAt: Value(1700000000000 + i * 1000), day: Value(20260101 + i % 28))]);
      b.insertAll(db.embeddings, [for (var i = 1; i <= 50000; i++) EmbeddingsCompanion.insert(assetId: Value(i), vector: Uint8List(768))]);
      b.insertAll(db.photoTags, [for (var i = 1; i <= 50000; i++) for (final t in ['a${i % 9}', 'b${i % 7}']) PhotoTagsCompanion.insert(assetId: i, tag: t, score: .1, source: TagSource.model)]);
      b.insertAll(db.stages, [for (var i = 1; i <= 50000; i++) for (final s in [1, 3, 4]) StagesCompanion.insert(assetId: i, stage: s, state: const Value(StageState.done))]);
    });
    Future<int> ms(Future<Object?> Function() f) async {
      final w = Stopwatch()..start();
      await f();
      return w.elapsedMilliseconds;
    }

    final set = TagSet.parse(File('assets/tags.json').readAsStringSync()), v = Int8List.fromList([for (var i = 0; i < 768; i++) i % 255 - 127]).buffer.asUint8List();
    final match = Stopwatch()..start();
    for (var i = 0; i < 1000; i++) {
      set.match(v);
    }
    // ignore: avoid_print
    print('PC, 5만 장: 태그 묶음 ${await ms(db.tagGroups)}ms, 태그 한 개 ${await ms(() => db.sections(const AlbumFilter(tag: 'a1')))}ms, 내용 모름 ${await ms(() => db.countOf(const AlbumFilter(noTag: true)))}ms, 진행 ${await ms(() => db.progress([1, 3]))}ms, 태그 고르기 1000장 ${match.elapsedMilliseconds}ms');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
