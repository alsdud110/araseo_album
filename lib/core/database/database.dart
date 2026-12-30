import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

// 아래 enum은 번호로 저장된다. 순서를 바꾸거나 중간에 끼워 넣지 않는다.

/// [hidden]은 권한이 줄어 안 보이는 사진이다. 삭제와 구분한다.
enum Visibility { visible, hidden, deleted, detached }

enum StageState { pending, done, failed }

/// 태그가 붙은 까닭. [added]와 [removed]는 사용자가 고친 것이라 분석이 덮어쓰지 않는다.
enum TagSource { model, rule, added, removed }

/// 사진 한 장. [id]는 앱이 붙인 번호라 OS가 ID를 바꿔도 그대로다. 앨범과 사용자의 수정은 이 번호를 가리킨다.
@TableIndex(name: 'assets_timeline', columns: {#visibility, #takenAt})
@TableIndex(name: 'assets_day', columns: {#visibility, #day, #takenAt})
@TableIndex(name: 'assets_place', columns: {#visibility, #placeId, #day})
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
  /// 찍은 곳의 날짜(20261003). 시차를 모르면 읽을 때 기기의 시간대로 정한다. 날짜 앨범의 기준이다.
  IntColumn get day => integer().nullable()();

  /// 파일이 바뀐 시각. 촬영일로 쓰지 않는다.
  IntColumn get modifiedAt => integer()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  IntColumn get placeId => integer().nullable().references(Places, #id)();

  /// 위치 권한이 있는 상태에서 읽었는가. 아니면 권한을 받은 뒤 다시 읽는다.
  BoolColumn get locationRead => boolean().withDefault(const Constant(false))();
  IntColumn get visibility => intEnum<Visibility>().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [{volume, platformId}];
}

/// 사진이 찍힌 행정구역. 같은 곳은 한 줄만 둔다. 뜻은 album_geo의 Place와 같다.
@DataClassName('PlaceRow')
class Places extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get countryCode => text()();
  TextColumn get country => text()();
  TextColumn get region => text()();
  TextColumn get district => text()();

  @override
  List<Set<Column>> get uniqueKeys => [{countryCode, region, district}];
}

/// 사용자가 자주 간 곳에 붙인 이름. 분석을 다시 해도 지우지 않는다.
class SpotNames extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get name => text()();
}

/// 사진 내용을 나타내는 벡터(int8). 태그 기준만 바뀌면 사진을 다시 열지 않고 이것으로 다시 고른다.
/// 어느 모델이 만들었는지는 stages의 version이 말한다.
class Embeddings extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  BlobColumn get vector => blob()();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// 사진 × 태그. 한 장에 여러 개가 붙는다. 기준에 못 미친 태그는 저장하지 않는다.
/// [score]는 태그끼리 비교하거나 확률로 보여 줄 수 있는 값이 아니다.
@TableIndex(name: 'photo_tags_tag', columns: {#tag, #assetId})
class PhotoTags extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  TextColumn get tag => text()();
  RealColumn get score => real()();
  IntColumn get source => intEnum<TagSource>()();

  @override
  Set<Column> get primaryKey => {assetId, tag};
  @override
  bool get withoutRowId => true;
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

/// UTC 밀리초 → 찍은 곳의 날짜(20261003)
int? dayOf(int? takenAt, int? offsetMinutes) {
  if (takenAt == null) return null;
  final d = offsetMinutes == null ? DateTime.fromMillisecondsSinceEpoch(takenAt) : DateTime.fromMillisecondsSinceEpoch(takenAt + offsetMinutes * 60000, isUtc: true);
  return d.year * 10000 + d.month * 100 + d.day;
}

@DriftDatabase(tables: [Assets, Places, SpotNames, Embeddings, PhotoTags, Stages, SyncPoints, Settings])
class AlbumDatabase extends _$AlbumDatabase {
  AlbumDatabase(super.e);

  /// DB 작업은 별도 isolate에서 돌아 화면을 막지 않는다.
  factory AlbumDatabase.open(String directory) => AlbumDatabase(NativeDatabase.createInBackground(File('$directory/album.db'), setup: (db) {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
        db.execute('PRAGMA secure_delete = ON');
      }));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from > to) throw StateError('더 새로운 앱이 만든 기록입니다 ($from > $to)');
          if (from < 2) {
            await m.createTable(places);
            await m.createTable(spotNames);
            await m.addColumn(assets, assets.day);
            await m.addColumn(assets, assets.placeId);
            await customStatement('''UPDATE assets SET day=CAST(CASE WHEN offset_minutes IS NULL THEN strftime('%Y%m%d', taken_at/1000, 'unixepoch', 'localtime')
              ELSE strftime('%Y%m%d', taken_at/1000 + offset_minutes*60, 'unixepoch') END AS INTEGER) WHERE taken_at IS NOT NULL''');
            await m.createIndex(assetsDay);
            await m.createIndex(assetsPlace);
          }
          if (from < 3) {
            await m.createTable(embeddings);
            await m.createTable(photoTags);
            await m.createIndex(photoTagsTag);
          }
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Future<Counts> counts(int stage) => customSelect(
        '''SELECT COUNT(*) t, COALESCE(SUM(s.state=1),0) d, COALESCE(SUM(s.state=2),0) f, COALESCE(SUM(a.taken_at IS NULL),0) nd, COALESCE(SUM(a.latitude IS NULL),0) np
           FROM assets a LEFT JOIN stages s ON s.asset_id=a.id AND s.stage=? WHERE a.visibility=0''',
        variables: [Variable(stage)],
      ).getSingle().then((r) => Counts(total: r.read('t'), done: r.read('d'), failed: r.read('f'), noDate: r.read('nd'), noPlace: r.read('np')));

  /// [stages]를 모두 마친 사진을 본 것으로 센다. 하나라도 실패했으면 실패다.
  Future<Counts> progress(List<int> stages) => customSelect(
        '''SELECT COUNT(*) t, COALESCE(SUM(x.p=0 AND x.f=0),0) d, COALESCE(SUM(x.p=0 AND x.f>0),0) f
           FROM assets a JOIN (SELECT asset_id, SUM(state=0) p, SUM(state=2) f FROM stages WHERE stage IN (${stages.join(',')}) GROUP BY asset_id) x ON x.asset_id=a.id WHERE a.visibility=0''',
      ).getSingle().then((r) => Counts(total: r.read('t'), done: r.read('d'), failed: r.read('f')));

  Future<List<Asset>> recent(int limit) => (select(assets)
        ..where((a) => a.visibility.equalsValue(Visibility.visible))
        ..orderBy([(a) => OrderingTerm(expression: a.takenAt, mode: OrderingMode.desc, nulls: NullsOrder.last), (a) => OrderingTerm.desc(a.id)])
        ..limit(limit))
      .get();

  Future<String?> setting(String k) async => (await (select(settings)..where((s) => s.key.equals(k))).getSingleOrNull())?.value;
  Future<void> putSetting(String k, String v) => into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: k, value: v));
  Future<void> putSettingOrRemove(String k, String? v) => v == null ? (delete(settings)..where((s) => s.key.equals(k))).go() : putSetting(k, v);

  /// 분석 결과만 버리고 처음부터 다시 본다. 사진 목록과 설정은 남긴다.
  Future<void> resetAnalysis() => update(stages).write(const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)));

  Future<void> retryFailed() => (update(stages)..where((s) => s.state.equalsValue(StageState.failed))).write(const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)));

  /// 이 앱이 만든 기록을 모두 지운다. 원본 사진은 건드리지 않는다. 지운 값이 파일에 남지 않게 압축까지 한다.
  Future<void> wipe() async {
    await transaction(() async {
      await customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in allTables.toList().reversed) {
        await delete(t).go();
      }
    });
    await customStatement('VACUUM');
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
  }
}
