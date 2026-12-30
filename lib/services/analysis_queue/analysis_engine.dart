import 'package:drift/drift.dart';

import '../../core/database/database.dart';
import '../photo_library/photo_library.dart';
import 'analysis_stage.dart';

/// [limited]는 모델을 켜지 못해 그 단계만 건너뛰고 나머지를 마친 것이다.
enum StopReason { finished, paused, overheated, limited }

/// 줄 선 사진을 최근 것부터 묶음으로 처리한다. 묶음마다 결과와 완료 표시를 함께 저장하므로 언제 꺼져도 이어서 할 수 있다.
class AnalysisEngine {
  AnalysisEngine(this.db, this.stages, {this.overheated});
  final AlbumDatabase db;

  /// 앞에 있는 단계부터 돌아가며 처리한다.
  final List<AnalysisStage<Object?>> stages;
  final Future<bool> Function()? overheated;
  static const maxAttempts = 3;

  bool _stop = false;
  Future<StopReason>? _running;
  bool get isRunning => _running != null;

  /// 이미 돌고 있으면 그 작업을 함께 기다린다. 두 개가 동시에 돌지 않는다.
  Future<StopReason> run() {
    _stop = false;
    return _running ??= _loop().whenComplete(() => _running = null);
  }

  /// 지금 하던 묶음만 저장하고 멈춘다.
  Future<void> stop() async {
    _stop = true;
    try {
      await _running;
    } catch (_) {/* 실패는 run()을 부른 쪽이 받는다 */}
  }

  Future<StopReason> _loop() async {
    var worked = true;
    final off = <int>{};
    while (worked) {
      worked = false;
      for (final stage in stages) {
        if (off.contains(stage.id)) continue;
        for (var i = 0; i < stage.burst; i++) {
          if (_stop) return StopReason.paused;
          if (await overheated?.call() ?? false) return StopReason.overheated;
          final batch = await _claim(stage);
          if (batch.isEmpty) break;
          worked = true;
          final List<Object?> results;
          try {
            results = await stage.process(batch.first.volume, batch);
          } on ModelUnavailable {
            await db.customUpdate('UPDATE stages SET attempts=attempts-1 WHERE stage=? AND asset_id IN (${batch.map((a) => a.id).join(',')})', variables: [Variable(stage.id)], updates: const {});
            off.add(stage.id);
            break;
          }
          if (results.length != batch.length) throw StateError('단계 ${stage.id}: 결과 수가 다릅니다');
          await _commit(stage, batch, results);
        }
      }
    }
    return off.isEmpty ? StopReason.finished : StopReason.limited;
  }

  /// 다음 묶음을 고르고 시도 횟수를 먼저 올린다.
  /// 전에 끝내지 못한 사진은 하나씩 처리해, 앱을 죽이는 사진 한 장이 같은 묶음까지 막지 않게 한다.
  Future<List<Asset>> _claim(AnalysisStage<Object?> stage) => db.transaction(() async {
        while (true) {
          final q = db.select(db.assets).join([innerJoin(db.stages, db.stages.assetId.equalsExp(db.assets.id))])
            ..where(db.stages.stage.equals(stage.id) & db.stages.state.equalsValue(StageState.pending) & db.assets.visibility.equalsValue(Visibility.visible) & db.assets.platformId.isNotNull())
            ..orderBy([OrderingTerm(expression: db.assets.takenAt, mode: OrderingMode.desc, nulls: NullsOrder.last), OrderingTerm.desc(db.assets.id)])
            ..limit(stage.batchSize);
          if (stage.after case final after?) {
            final before = db.alias(db.stages, 'before');
            q.where(existsQuery(db.select(before)..where((b) => b.assetId.equalsExp(db.assets.id) & b.stage.equals(after) & b.state.equalsValue(StageState.pending).not())));
          }
          final rows = await q.get();
          if (rows.isEmpty) return const [];
          final first = rows.first, tried = first.readTable(db.stages).attempts;
          if (tried >= maxAttempts) {
            await _mark(stage, [first.readTable(db.assets).id], const StagesCompanion(state: Value(StageState.failed), error: Value('interrupted')));
            continue;
          }
          final volume = first.readTable(db.assets).volume;
          final batch = tried > 0 ? [first.readTable(db.assets)] : [for (final r in rows) if (r.readTable(db.stages).attempts == 0 && r.readTable(db.assets).volume == volume) r.readTable(db.assets)];
          await db.customUpdate('UPDATE stages SET attempts=attempts+1 WHERE stage=? AND asset_id IN (${batch.map((a) => a.id).join(',')})', variables: [Variable(stage.id)], updates: const {});
          return batch;
        }
      });

  Future<void> _commit(AnalysisStage<Object?> stage, List<Asset> batch, List<Object?> results) => db.transaction(() async {
        final current = {for (final a in await (db.select(db.assets)..where((a) => a.id.isIn([for (final p in batch) p.id]))).get()) a.id: a};
        final done = <int>[], failed = <int, String>{};
        await db.batch((b) {
          for (final (i, photo) in batch.indexed) {
            // 처리하는 사이에 사진이 바뀌었으면 옛 결과를 버린다. 새 내용으로 다시 줄을 서 있다.
            final now = current[photo.id];
            if (now == null || now.platformId != photo.platformId || now.modifiedAt != photo.modifiedAt || now.size != photo.size) continue;
            final error = stage.errorOf(results[i]);
            if (error == null) {
              stage.save(b, db, now, results[i]);
              done.add(photo.id);
            } else {
              failed[photo.id] = error;
            }
          }
        });
        await _mark(stage, done, StagesCompanion(state: const Value(StageState.done), version: Value(stage.version), error: const Value(null)));
        for (final next in stages.where((s) => s.after == stage.id)) {
          await (db.update(db.stages)..where((s) => s.stage.equals(next.id) & s.assetId.isIn(done) & s.state.equalsValue(StageState.pending).not())).write(const StagesCompanion(state: Value(StageState.pending), attempts: Value(0), error: Value(null)));
        }
        for (final MapEntry(key: id, value: error) in failed.entries) {
          await _mark(stage, [id], StagesCompanion(state: const Value(StageState.failed), version: Value(stage.version), error: Value(error)));
        }
      });

  Future<void> _mark(AnalysisStage<Object?> stage, List<int> ids, StagesCompanion c) => (db.update(db.stages)..where((s) => s.stage.equals(stage.id) & s.assetId.isIn(ids))).write(c);
}
