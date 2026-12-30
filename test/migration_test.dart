import 'package:araseo_album/core/database/albums.dart';
import 'package:araseo_album/core/database/database.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  test('v1 기록을 v4로 옮겨도 사진과 상태가 남고 날짜가 채워진다', () async {
    final v = SchemaVerifier(GeneratedHelper()), schema = await v.schemaAt(1);
    final t = DateTime.utc(2026, 10, 3, 20).millisecondsSinceEpoch;
    void add(int id, int? taken, int? offset) => schema.rawDatabase.execute("INSERT INTO assets(id,volume,platform_id,name,path,mime,size,width,height,taken_at,offset_minutes,modified_at) VALUES(?,'m',?,'n','p','i',1,1,1,?,?,1)", [id, '$id', taken, offset]);
    add(1, t, 540);
    add(2, t, -600);
    add(3, t, null);
    add(4, null, null);
    schema.rawDatabase.execute('INSERT INTO stages(asset_id,stage,state,version) VALUES(1,1,1,1)');
    final db = AlbumDatabase(schema.newConnection());
    await v.migrateAndValidate(db, 4);
    final a = await db.select(db.assets).get();
    expect([for (final x in a) x.day], [20261004, 20261003, dayOf(t, null), null]);
    expect((await db.counts(1)).done, 1);
    await db.close();
  });

  test('v2 기록을 v4로 옮겨도 사진과 상태가 남는다', () async {
    final v = SchemaVerifier(GeneratedHelper()), schema = await v.schemaAt(2);
    schema.rawDatabase.execute("INSERT INTO assets(id,volume,platform_id,name,path,mime,size,width,height,modified_at) VALUES(1,'m','1','n','p','i',1,1,1,1)");
    schema.rawDatabase.execute('INSERT INTO stages(asset_id,stage,state,version) VALUES(1,1,1,1)');
    final db = AlbumDatabase(schema.newConnection());
    await v.migrateAndValidate(db, 4);
    expect([(await db.counts(1)).done, (await db.progress([1, 5])).done, await db.similarSets()], [1, 0, isEmpty]);
    await db.close();
  });

  test('v3 기록을 v4로 옮겨도 닮은 사진 묶음이 남는다', () async {
    final v = SchemaVerifier(GeneratedHelper()), schema = await v.schemaAt(3);
    for (final id in [1, 2]) {
      schema.rawDatabase.execute("INSERT INTO assets(id,volume,platform_id,name,path,mime,size,width,height,modified_at) VALUES($id,'m','$id','n','p','i',1,1,1,1)");
      schema.rawDatabase.execute('INSERT INTO similars(asset_id,group_id,kind,best) VALUES($id,1,0,0)');
    }
    final db = AlbumDatabase(schema.newConnection());
    await v.migrateAndValidate(db, 4);
    expect((await db.similarSets()).single.ids, [1, 2]);
    await db.close();
  });

  test('지금 코드의 스키마가 저장해 둔 스냅샷과 같다', () async {
    final v = SchemaVerifier(GeneratedHelper()), db = AlbumDatabase(await v.startAt(4));
    await v.migrateAndValidate(db, 4);
    await db.close();
    final fresh = AlbumDatabase(NativeDatabase.memory());
    await fresh.validateDatabaseSchema();
    await fresh.close();
  });

  test('더 새로운 앱이 만든 DB는 건드리지 않고 멈춘다', () async {
    final db = AlbumDatabase(NativeDatabase.memory(setup: (d) => d.execute('PRAGMA user_version = 99; CREATE TABLE keep(x);')));
    await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
    await db.close();
  });

  test('목록·큐 조회가 인덱스를 쓴다', () async {
    final db = AlbumDatabase(NativeDatabase.memory());
    Future<String> plan(String q) async => (await db.customSelect('EXPLAIN QUERY PLAN $q').get()).map((r) => r.read<String>('detail')).join(' | ');
    expect(await plan('SELECT * FROM assets WHERE visibility=0 ORDER BY taken_at DESC LIMIT 60'), allOf(contains('assets_timeline'), isNot(contains('TEMP B-TREE'))));
    expect(await plan("SELECT * FROM assets WHERE volume='a' AND platform_id='1'"), contains('INDEX'));
    expect(await plan("SELECT * FROM assets WHERE volume='a' AND platform_id IS NULL AND name='a' AND path='b' AND size=1 AND modified_at=1"), contains('INDEX'));
    await db.close();
  });
}
