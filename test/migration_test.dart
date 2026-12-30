import 'package:araseo_album/core/database/database.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  test('지금 코드의 스키마가 저장해 둔 v1 스냅샷과 같다', () async {
    final v = SchemaVerifier(GeneratedHelper()), db = AlbumDatabase(await v.startAt(1));
    await v.migrateAndValidate(db, 1);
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
