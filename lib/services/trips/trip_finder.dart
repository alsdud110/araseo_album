import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import 'trip_detector.dart';

/// 여행을 다시 찾아 저장한다. 사용자가 고친 여행과 푼 묶음은 건드리지 않고, 거기에 들어갈 만한 새 사진은 따로 적어 두어 물어본다.
class TripFinder {
  const TripFinder(this.db);
  final AlbumDatabase db;

  /// 위치가 있으면 다운로드·메신저 폴더만 빼고, 위치가 없으면 카메라 폴더의 사진만 직접 찍은 것으로 본다.
  /// iOS에는 폴더가 없어 아이폰 카메라의 기본 형식(HEIC)인지로 짐작한다.
  static const _camera = '''CASE WHEN ${AlbumFilter.isScreenshot} THEN 0
    WHEN a.latitude IS NULL THEN a.path LIKE 'DCIM/%' OR (a.path='' AND a.mime IN ('image/heic','image/heif','image/x-adobe-dng'))
    ELSE NOT (a.path LIKE '%download%' OR a.path LIKE '%kakao%' OR a.path LIKE '%telegram%' OR a.path LIKE '%whatsapp%' OR a.path LIKE '%instagram%' OR a.path LIKE '%/line/%') END''';

  Future<bool> run({bool Function()? stop}) async {
    final mark = await _mark();
    if (mark == null || mark == await db.setting('trips')) return false;
    final rows = await db.customSelect("SELECT a.id, a.taken_at t, a.day, a.latitude, a.longitude, COALESCE(p.country_code,'') country, $_camera cam FROM assets a LEFT JOIN places p ON p.id=a.place_id WHERE a.visibility=0 AND a.taken_at IS NOT NULL AND a.day IS NOT NULL").get();
    final shots = [
      for (final r in rows) Shot(r.read('id'), r.read('t'), _serial(r.read('day')), lat: r.read('latitude'), lon: r.read('longitude'), country: r.read('country'), camera: r.read('cam')),
    ];
    final found = shots.length < 500 ? TripDetector(shots).run() : await _away(shots);
    if (stop?.call() ?? false) return false;
    await db.transaction(() => _save(found, {for (final s in shots) s.id: s.utc}, mark));
    return true;
  }

  static Future<List<Found>> _away(List<Shot> shots) => Isolate.run(() => TripDetector(shots).run());

  static int _serial(int day) => DateTime.utc(day ~/ 10000, day ~/ 100 % 100, day % 100).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  Future<void> _save(List<Found> found, Map<int, int> utc, String mark) async {
    final kept = <int, int>{}, before = <int, int>{}, hidden = <int>{};
    for (final r in await db.customSelect('SELECT m.asset_id a, m.trip_id t, t.fixed, t.hidden, m.state s FROM trip_photos m JOIN trips t ON t.id=m.trip_id').get()) {
      final id = r.read<int>('t');
      if (!r.read<bool>('fixed')) {
        before[r.read('a')] = id;
      } else if (r.read<int>('s') != TripPhotoState.suggested.index) {
        kept[r.read('a')] = id;
        if (r.read<bool>('hidden')) hidden.add(id);
      }
    }
    await db.customUpdate('DELETE FROM trip_photos WHERE state=? OR trip_id IN (SELECT id FROM trips WHERE fixed=0)', variables: [Variable(TripPhotoState.suggested.index)], updates: {db.tripPhotos});
    await db.customUpdate('DELETE FROM trips WHERE fixed=0', updates: {db.trips});

    final used = <int>{}, members = <TripPhotosCompanion>[];
    for (final f in found) {
      final all = [...f.sure, ...f.guessed]..sort((a, b) => utc[a]!.compareTo(utc[b]!)), fixed = [for (final a in all) if (kept.containsKey(a)) a];
      if (fixed.isNotEmpty) {
        // 고친 여행과 겹친다. 새 사진을 말없이 넣지 않는다. 푼 묶음이면 다시 만들지 않는다.
        var k = 0;
        for (final a in all) {
          if (kept.containsKey(a)) continue;
          // 나눈 여행이면 시간이 가장 가까운 쪽에 묻는다.
          while (k + 1 < fixed.length && (utc[fixed[k + 1]]! - utc[a]!).abs() <= (utc[fixed[k]]! - utc[a]!).abs()) {
            k++;
          }
          final to = kept[fixed[k]]!;
          if (!hidden.contains(to)) members.add(TripPhotosCompanion.insert(assetId: Value(a), tripId: to, state: TripPhotoState.suggested));
        }
        continue;
      }
      // 열어 둔 화면이 끊기지 않게, 같은 사진이 가장 많은 옛 여행의 번호를 이어 쓴다.
      final old = _most(all, before), reuse = old != null && used.add(old) ? old : null;
      final id = await db.into(db.trips).insert(TripsCompanion.insert(id: reuse == null ? const Value.absent() : Value(reuse), kind: f.kind, km: Value(f.km)));
      used.add(id);
      members.addAll([
        for (final a in f.sure) TripPhotosCompanion.insert(assetId: Value(a), tripId: id, state: TripPhotoState.sure),
        for (final a in f.guessed) TripPhotosCompanion.insert(assetId: Value(a), tripId: id, state: TripPhotoState.guessed),
      ]);
    }
    await db.batch((b) => b.insertAll(db.tripPhotos, members));
    await db.putSetting('trips', mark);
  }

  static int? _most(List<int> photos, Map<int, int> of) {
    final n = <int, int>{};
    for (final a in photos) {
      final t = of[a];
      if (t != null) n[t] = (n[t] ?? 0) + 1;
    }
    return n.isEmpty ? null : n.entries.reduce((x, y) => y.value > x.value ? y : x).key;
  }

  /// 여행 판정에 쓰는 값이 바뀌면 달라지는 표시. 위치를 읽은 사진이 아직 없으면 null이고, 있던 여행을 그대로 둔다.
  Future<String?> _mark() async {
    final r = await db.customSelect('''SELECT COUNT(*) n, COALESCE(SUM(a.id),0) i, COALESCE(SUM(a.taken_at%1000003),0) t, COALESCE(SUM(a.day%100003),0) d, COUNT(a.latitude) g,
      COALESCE(SUM(CAST((a.latitude+90)*1000+(a.longitude+180)*7000 AS INTEGER)),0) l, COALESCE(SUM(a.place_id),0) p, COALESCE(SUM($_camera),0) c
      FROM assets a WHERE a.visibility=0 AND a.taken_at IS NOT NULL AND a.day IS NOT NULL AND EXISTS (SELECT 1 FROM stages s WHERE s.asset_id=a.id AND s.stage=2 AND s.state=1)''').getSingle();
    if (r.read<int>('n') == 0) return null;
    return [TripDetector.version, for (final c in 'nitdglpc'.split('')) r.read<int>(c)].join('.');
  }
}
