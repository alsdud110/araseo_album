import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../photo_library/photo_library.dart';

class SyncReport {
  int added = 0, changed = 0, relinked = 0, gone = 0;
  bool full = false;
}

/// 사진첩과 DB를 맞춘다. 쪽마다 저장하므로 도중에 꺼져도 다시 돌리면 된다(여러 번 돌려도 결과가 같다).
class LibrarySync {
  LibrarySync(this.db, this.library, {required this.stages, this.pageSize = 1000});
  final AlbumDatabase db;
  final PhotoLibrary library;

  /// 새 사진에 만들어 둘 분석 단계: 번호 → 현재 버전
  final Map<int, int> stages;
  final int pageSize;

  Future<SyncReport> run(PhotoAccess access) async {
    final report = SyncReport();
    final volumes = access.scope == AccessScope.none ? const <PhotoVolume>[] : await library.volumes();
    for (final v in volumes) {
      await _volume(v, access.scope, report);
    }
    await _absent({for (final v in volumes) v.name}, access.scope);
    await _requeue(access);
    return report;
  }

  Future<void> _volume(PhotoVolume v, AccessScope scope, SyncReport report) async {
    final point = await (db.select(db.syncPoints)..where((s) => s.volume.equals(v.name))).getSingleOrNull();
    if (point != null && point.version != v.version) {
      // OS가 사진 목록을 새로 만들었다. 같은 ID가 다른 사진일 수 있으니 연결을 모두 끊고 파일 특징으로 다시 잇는다.
      await db.transaction(() async {
        await (db.update(db.assets)..where((a) => a.volume.equals(v.name))).write(const AssetsCompanion(platformId: Value(null)));
        await _point(v, null, generation: 0);
      });
    }
    final full = point == null || point.version != v.version || point.scope != scope.name;
    report.full |= full;
    if (full) await _point(v, null, generation: 0);

    String? cursor;
    do {
      final page = await library.entries(v.name, cursor: cursor, since: full ? null : point.generation, limit: pageSize);
      if (page.items.isNotEmpty) await db.transaction(() => _save(v.name, page.items, report));
      cursor = page.next;
    } while (cursor != null);

    await _reconcile(v.name, scope, report);
    // 기준점은 조회 전에 받은 값이다. 조회 중에 바뀐 사진은 다음 번에 다시 본다.
    await _point(v, scope.name, generation: v.generation);
  }

  Future<void> _point(PhotoVolume v, String? scope, {required int generation}) => db.into(db.syncPoints).insertOnConflictUpdate(SyncPointsCompanion.insert(volume: v.name, version: v.version, generation: generation, scope: Value(scope)));

  Future<void> _save(String volume, List<PhotoEntry> items, SyncReport report) async {
    final known = {
      for (final a in await db.customSelect('SELECT * FROM assets WHERE volume=? AND platform_id IN (SELECT value FROM json_each(?))', variables: [Variable(volume), Variable(jsonEncode([for (final e in items) e.id]))], readsFrom: {db.assets}).asyncMap((r) => db.assets.mapFromRow(r)).get()) a.platformId!: a,
    };
    final unlinked = await (db.selectOnly(db.assets)..addColumns([db.assets.id])..where(db.assets.volume.equals(volume) & db.assets.platformId.isNull())..limit(1)).get();

    final fresh = <PhotoEntry>[];
    final edits = <int, AssetsCompanion>{}, reset = <int>[];
    for (final e in items) {
      final old = known[e.id];
      if (old == null) {
        if (unlinked.isNotEmpty && await _relink(volume, e)) {
          report.relinked++;
          continue;
        }
        fresh.add(e);
      } else if (old.size == e.size && old.width == e.width && old.height == e.height && old.modifiedAt == e.modifiedAt) {
        final taken = e.takenAt ?? (old.takenFromFile ? old.takenAt : null);
        if (old.name != e.name || old.path != e.path || old.takenAt != taken || old.visibility != Visibility.visible) {
          edits[old.id] = AssetsCompanion(name: Value(e.name), path: Value(e.path), takenAt: Value(taken), takenFromFile: Value(e.takenAt == null && taken != null), day: Value(dayOf(taken, old.offsetMinutes)), visibility: const Value(Visibility.visible));
        }
      } else {
        // 내용이 바뀌었다. 앱 번호는 지키고 분석만 다시 한다.
        edits[old.id] = _row(volume, e);
        reset.add(old.id);
      }
    }
    report
      ..added += fresh.length
      ..changed += reset.length;
    // 한 번에 보낸다. 한 장씩 보내면 10만 장 색인이 수십 초로 늘어난다.
    await db.batch((b) {
      b.insertAll(db.assets, [for (final e in fresh) _row(volume, e)]);
      edits.forEach((id, c) => b.update(db.assets, c, where: (a) => a.id.equals(id)));
      b.update(db.stages, const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)), where: (s) => s.assetId.isIn(reset));
    });
    if (fresh.isEmpty) return;
    final ids = jsonEncode([for (final e in fresh) e.id]);
    for (final s in stages.keys) {
      await db.customUpdate('INSERT INTO stages(asset_id, stage) SELECT id, ? FROM assets WHERE volume=? AND platform_id IN (SELECT value FROM json_each(?))', variables: [Variable(s), Variable(volume), Variable(ids)], updates: {db.stages});
    }
  }

  /// 이름·경로·크기·수정 시각이 모두 같은 사진이 딱 하나일 때만 잇는다. 애매하면 새 사진으로 본다.
  Future<bool> _relink(String volume, PhotoEntry e) async {
    final hits = await (db.select(db.assets)
          ..where((a) => a.volume.equals(volume) & a.platformId.isNull() & a.name.equals(e.name) & a.path.equals(e.path) & a.size.equals(e.size) & a.modifiedAt.equals(e.modifiedAt))
          ..limit(2))
        .get();
    if (hits.length != 1) return false;
    await (db.update(db.assets)..where((a) => a.id.equals(hits.single.id))).write(AssetsCompanion(platformId: Value(e.id), visibility: const Value(Visibility.visible)));
    return true;
  }

  AssetsCompanion _row(String volume, PhotoEntry e) => AssetsCompanion(
        volume: Value(volume), platformId: Value(e.id), name: Value(e.name), path: Value(e.path), mime: Value(e.mime), size: Value(e.size), width: Value(e.width), height: Value(e.height),
        takenAt: Value(e.takenAt), day: Value(dayOf(e.takenAt, null)), placeId: const Value(null), takenFromFile: const Value(false), offsetMinutes: const Value(null), modifiedAt: Value(e.modifiedAt),
        latitude: const Value(null), longitude: const Value(null), locationRead: const Value(false), visibility: const Value(Visibility.visible),
      );

  /// 삭제는 증분 조회에 나오지 않는다. 지금 있는 ID 전체와 대조한다.
  Future<void> _reconcile(String volume, AccessScope scope, SyncReport report) async {
    await db.customStatement('CREATE TEMP TABLE IF NOT EXISTS seen(pid TEXT PRIMARY KEY) WITHOUT ROWID');
    await db.customStatement('DELETE FROM temp.seen');
    String? cursor;
    do {
      final page = await library.ids(volume, cursor: cursor, limit: pageSize * 5);
      await db.customStatement('INSERT OR IGNORE INTO temp.seen SELECT value FROM json_each(?)', [jsonEncode(page.items)]);
      cursor = page.next;
    } while (cursor != null);
    // 일부 접근에서는 삭제와 선택 해제를 구분할 수 없으므로 숨기기만 한다.
    final to = scope == AccessScope.full ? Visibility.deleted : Visibility.hidden;
    report.gone += await db.customUpdate(
      'UPDATE assets SET visibility=?1 WHERE volume=?2 AND visibility NOT IN (?1, 2) AND (platform_id IS NULL OR platform_id NOT IN (SELECT pid FROM temp.seen))',
      variables: [Variable(to.index), Variable(volume)],
      updates: {db.assets},
    );
    await db.customUpdate('UPDATE assets SET visibility=0 WHERE volume=? AND visibility<>0 AND platform_id IN (SELECT pid FROM temp.seen)', variables: [Variable(volume)], updates: {db.assets});
    await db.customStatement('DELETE FROM temp.seen');
  }

  /// 빠진 SD 카드와 꺼진 권한. 결과는 지우지 않고, 돌아오면 전체를 다시 대조한다.
  Future<void> _absent(Set<String> present, AccessScope scope) async {
    final to = scope == AccessScope.none ? Visibility.hidden : Visibility.detached;
    for (final p in await db.select(db.syncPoints).get()) {
      if (present.contains(p.volume)) continue;
      await db.transaction(() async {
        await (db.update(db.assets)..where((a) => a.volume.equals(p.volume) & a.visibility.equalsValue(Visibility.visible))).write(AssetsCompanion(visibility: Value(to)));
        await (db.update(db.syncPoints)..where((s) => s.volume.equals(p.volume))).write(const SyncPointsCompanion(scope: Value(null)));
      });
    }
  }

  /// 분석 방법이 바뀌었거나 새 단계가 생겼거나 위치 권한을 새로 받았으면 해당 사진만 다시 줄을 세운다.
  Future<void> _requeue(PhotoAccess access) => db.transaction(() async {
        for (final MapEntry(key: stage, value: version) in stages.entries) {
          await db.customUpdate('UPDATE stages SET state=0, attempts=0, error=NULL WHERE stage=? AND state<>0 AND version<?', variables: [Variable(stage), Variable(version)], updates: {db.stages});
          await db.customUpdate('INSERT OR IGNORE INTO stages(asset_id, stage) SELECT id, ? FROM assets', variables: [Variable(stage)], updates: {db.stages});
        }
        if (access.scope != AccessScope.none && access.location) {
          await db.customUpdate('UPDATE stages SET state=0, attempts=0, error=NULL WHERE stage=1 AND state=1 AND asset_id IN (SELECT id FROM assets WHERE location_read=0)', updates: {db.stages});
        }
      });
}
