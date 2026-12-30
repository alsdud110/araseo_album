import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

// 아래 enum은 번호로 저장된다. 순서를 바꾸거나 중간에 끼워 넣지 않는다.

/// [hidden]은 권한이 줄어 안 보이는 사진이다. 삭제와 구분한다.
enum Visibility { visible, hidden, deleted, detached }

enum StageState { pending, done, failed }

/// 사진 한 장. [id]는 앱이 붙인 번호라 OS가 ID를 바꿔도 그대로다. 앨범과 사용자의 수정은 이 번호를 가리킨다.
@TableIndex(name: 'assets_timeline', columns: {#visibility, #takenAt})
@TableIndex(name: 'assets_print', columns: {#volume, #name, #path, #size})
class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get volume => text()();

  /// OS가 붙인 ID. null이면 연결이 끊겨 다시 찾는 중이다.
  TextColumn get platformId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get path => text()();
  TextColumn get mime => text()();
  IntColumn get size => integer()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();

  /// UTC 밀리초. OS 값이 없으면 사진 파일에서 읽은 값, 둘 다 없으면 null.
  IntColumn get takenAt => integer().nullable()();
  BoolColumn get takenFromFile => boolean().withDefault(const Constant(false))();
  IntColumn get offsetMinutes => integer().nullable()();
  IntColumn get modifiedAt => integer()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  /// 위치 권한이 있는 상태에서 읽었는가. 아니면 권한을 받은 뒤 다시 읽는다.
  BoolColumn get locationRead => boolean().withDefault(const Constant(false))();
  IntColumn get visibility => intEnum<Visibility>().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [{volume, platformId}];
}

/// 사진 × 분석 단계의 상태. 작업 큐이자 체크포인트이자 모델 버전 기록이다.
@TableIndex(name: 'stages_todo', columns: {#stage, #state})
class Stages extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  IntColumn get stage => integer()();
  IntColumn get state => intEnum<StageState>().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(0))();

  /// 시작할 때 먼저 올린다. 처리 도중 앱이 죽게 만드는 사진을 알아내기 위해서다.
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get error => text().nullable()();

  @override
  Set<Column> get primaryKey => {assetId, stage};
  @override
  bool get withoutRowId => true;
}

/// 저장소별 동기화 기준점. [scope]가 null이면 전체 조회가 끝나지 않은 상태다.
class SyncPoints extends Table {
  TextColumn get volume => text()();
  TextColumn get version => text()();
  IntColumn get generation => integer()();
  TextColumn get scope => text().nullable()();

  @override
  Set<Column> get primaryKey => {volume};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class Counts {
  const Counts({this.total = 0, this.done = 0, this.failed = 0, this.noDate = 0, this.noPlace = 0});
  final int total, done, failed, noDate, noPlace;
  int get pending => total - done - failed;
}

@DriftDatabase(tables: [Assets, Stages, SyncPoints, Settings])
class AlbumDatabase extends _$AlbumDatabase {
  AlbumDatabase(super.e);

  /// DB 작업은 별도 isolate에서 돌아 화면을 막지 않는다.
  factory AlbumDatabase.open(String directory) => AlbumDatabase(NativeDatabase.createInBackground(File('$directory/album.db'), setup: (db) {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
        db.execute('PRAGMA secure_delete = ON');
      }));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from > to) throw StateError('더 새로운 앱이 만든 기록입니다 ($from > $to)');
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Stream<Counts> watchCounts(int stage) => customSelect(
        '''SELECT COUNT(*) t, COALESCE(SUM(s.state=1),0) d, COALESCE(SUM(s.state=2),0) f, COALESCE(SUM(a.taken_at IS NULL),0) nd, COALESCE(SUM(a.latitude IS NULL),0) np
           FROM assets a LEFT JOIN stages s ON s.asset_id=a.id AND s.stage=? WHERE a.visibility=0''',
        variables: [Variable(stage)],
        readsFrom: {assets, stages},
      ).watchSingle().map((r) => Counts(total: r.read('t'), done: r.read('d'), failed: r.read('f'), noDate: r.read('nd'), noPlace: r.read('np')));

  Stream<List<Asset>> watchRecent(int limit) => (select(assets)
        ..where((a) => a.visibility.equalsValue(Visibility.visible))
        ..orderBy([(a) => OrderingTerm(expression: a.takenAt, mode: OrderingMode.desc, nulls: NullsOrder.last), (a) => OrderingTerm.desc(a.id)])
        ..limit(limit))
      .watch();

  Future<String?> setting(String k) async => (await (select(settings)..where((s) => s.key.equals(k))).getSingleOrNull())?.value;
  Future<void> putSetting(String k, String v) => into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: k, value: v));
  Future<void> putSettingOrRemove(String k, String? v) => v == null ? (delete(settings)..where((s) => s.key.equals(k))).go() : putSetting(k, v);

  /// 분석 결과만 버리고 처음부터 다시 본다. 사진 목록과 설정은 남긴다.
  Future<void> resetAnalysis() => update(stages).write(const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)));

  Future<void> retryFailed() => (update(stages)..where((s) => s.state.equalsValue(StageState.failed))).write(const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)));

  /// 이 앱이 만든 기록을 모두 지운다. 원본 사진은 건드리지 않는다. 지운 값이 파일에 남지 않게 압축까지 한다.
  Future<void> wipe() async {
    await transaction(() async {
      for (final t in allTables.toList().reversed) {
        await delete(t).go();
      }
    });
    await customStatement('VACUUM');
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  }
}
