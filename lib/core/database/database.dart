import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'database.g.dart';

// 아래 enum은 번호로 저장된다. 순서를 바꾸거나 중간에 끼워 넣지 않는다.

/// [hidden]은 권한이 줄어 안 보이는 사진이다. 삭제와 구분한다.
enum Visibility { visible, hidden, deleted, detached }

enum StageState { pending, done, failed }

/// 닮은 까닭. [same]은 똑같은 파일, [copy]는 크기나 화질이 다르거나 조금 고친 사본, [burst]는 잇따라 찍은 비슷한 사진.
enum SimilarKind { same, copy, burst }

/// 사진 한 장. [id]는 앱이 붙인 번호라 OS가 ID를 바꿔도 그대로다. 앨범과 사용자의 수정은 이 번호를 가리킨다.
@TableIndex(name: 'assets_timeline', columns: {#visibility, #takenAt})
@TableIndex(name: 'assets_day', columns: {#visibility, #day, #takenAt})
@TableIndex(name: 'assets_place', columns: {#visibility, #placeId, #day})
@TableIndex(name: 'assets_print', columns: {#volume, #name, #path, #size})
@TableIndex(name: 'assets_bytes', columns: {#size, #width, #height})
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

/// 사진의 지문. 이것으로 원래 사진을 되살릴 수 없다.
@TableIndex(name: 'prints_hash', columns: {#hash})
class Prints extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  BlobColumn get hash => blob()();
  RealColumn get quality => real()();
  RealColumn get sharpness => real()();

  /// 파일 전체의 SHA-256. 크기가 같은 다른 사진이 있을 때만 구한다. 빈 값은 읽지 못한 것이다.
  TextColumn get digest => text().nullable()();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// 닮은 사진 묶음. 언제든 다시 만들 수 있다. [groupId]는 묶음에서 가장 작은 사진 번호다.
@TableIndex(name: 'similars_group', columns: {#groupId})
class Similars extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  IntColumn get groupId => integer()();
  IntColumn get kind => intEnum<SimilarKind>()();
  BoolColumn get best => boolean()();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// 사용자가 묶음을 푼 사진. 분석을 다시 해도 묶지 않는다.
class KeptApart extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {assetId};
}

/// [trip]은 평소 지내는 동네에서 먼 곳의 이어진 사진, [event]는 가까운 곳에서 짧은 동안 많이 찍은 사진.
enum TripKind { trip, event }

/// [guessed]는 위치가 없어 앞뒤 사진으로 짐작해 넣은 사진, [suggested]는 고친 여행에 넣을지 물어볼 사진, [removed]는 사용자가 뺀 사진.
enum TripPhotoState { sure, guessed, suggested, removed }

/// 여행. 찾을 때마다 새로 만들지만 [fixed](사용자가 고침)는 그대로 둔다.
class Trips extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get kind => intEnum<TripKind>()();

  /// 사용자가 붙인 이름. null이면 볼 때 장소로 짓는다.
  TextColumn get title => text().nullable()();

  /// 자주 찍는 동네와의 거리
  IntColumn get km => integer().nullable()();
  BoolColumn get fixed => boolean().withDefault(const Constant(false))();

  /// 사용자가 "여행이 아니에요"라고 한 묶음. 다시 만들지 않으려고 남겨 둔다.
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
}

/// 여행에 든 사진. 한 장은 한 여행에만 든다.
@TableIndex(name: 'trip_photos_trip', columns: {#tripId, #state})
class TripPhotos extends Table {
  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();
  IntColumn get tripId => integer().references(Trips, #id, onDelete: KeyAction.cascade)();
  IntColumn get state => intEnum<TripPhotoState>()();

  @override
  Set<Column> get primaryKey => {assetId};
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

@DriftDatabase(tables: [Assets, Places, SpotNames, Stages, Prints, Similars, KeptApart, Trips, TripPhotos, SyncPoints, Settings])
class AlbumDatabase extends _$AlbumDatabase {
  AlbumDatabase(super.e);

  /// DB 작업은 별도 isolate에서 돌아 화면을 막지 않는다.
  factory AlbumDatabase.open(String directory) => AlbumDatabase(NativeDatabase.createInBackground(File('$directory/album.db'), setup: (db) {
        db.execute('PRAGMA journal_mode = WAL');
        db.execute('PRAGMA synchronous = NORMAL');
        db.execute('PRAGMA secure_delete = ON');
      }));

  @override
  int get schemaVersion => 4;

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
            await m.createTable(prints);
            await m.createTable(similars);
            await m.createTable(keptApart);
            await m.createIndex(similarsGroup);
            await m.createIndex(assetsBytes);
          }
          if (from < 4) {
            await m.createTable(trips);
            await m.createTable(tripPhotos);
            await m.createIndex(tripPhotosTrip);
            await m.createIndex(printsHash);
          }
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  Future<Counts> counts(int stage) => customSelect(
        '''SELECT COUNT(*) t, COALESCE(SUM(s.state=1),0) d, COALESCE(SUM(s.state=2),0) f, COALESCE(SUM(a.taken_at IS NULL),0) nd, COALESCE(SUM(a.latitude IS NULL),0) np
           FROM assets a LEFT JOIN stages s ON s.asset_id=a.id AND s.stage=? WHERE a.visibility=0''',
        variables: [Variable(stage)],
      ).getSingle().then((r) => Counts(total: r.read('t'), done: r.read('d'), failed: r.read('f'), noDate: r.read('nd'), noPlace: r.read('np')));

  /// [ids] 단계를 모두 마친 사진을 센다. 하나라도 실패하고 나머지가 끝났으면 실패로 본다.
  Future<Counts> progress(List<int> ids) => customSelect(
        '''SELECT COUNT(*) t, COALESCE(SUM(d=?1),0) d, COALESCE(SUM(f>0 AND d+f=?1),0) f FROM (
           SELECT COALESCE(SUM(s.state=1),0) d, COALESCE(SUM(s.state=2),0) f FROM assets a LEFT JOIN stages s ON s.asset_id=a.id AND s.stage IN (${ids.join(',')}) WHERE a.visibility=0 GROUP BY a.id)''',
        variables: [Variable(ids.length)],
      ).getSingle().then((r) => Counts(total: r.read('t'), done: r.read('d'), failed: r.read('f')));

  /// [ids] 단계가 남은 사진 가운데 가장 최근 날짜. 최근 것부터 보므로 이보다 뒤의 사진은 다 봤다.
  Future<int?> reachedDay(List<int> ids) => customSelect('SELECT MAX(a.day) d FROM assets a WHERE a.visibility=0 AND EXISTS (SELECT 1 FROM stages s WHERE s.asset_id=a.id AND s.stage IN (${ids.join(',')}) AND s.state=0)').getSingle().then((r) => r.read('d'));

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
