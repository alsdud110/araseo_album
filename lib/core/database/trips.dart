import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'albums.dart';
import 'database.dart';

/// 화면에 보일 여행 한 건. [from], [to]는 20261003 모양.
@immutable
class TripInfo {
  const TripInfo({required this.id, required this.kind, required this.title, required this.named, required this.from, required this.to, required this.count, required this.guessed, required this.suggested, required this.cover, required this.km});
  final int id, from, to, count, guessed, suggested, cover;
  final TripKind kind;
  final String title;

  /// 사용자가 이름을 붙였는가
  final bool named;
  final int? km;

  @override
  bool operator ==(Object other) => other is TripInfo && other.id == id && other.title == title && other.named == named && other.from == from && other.to == to && other.count == count && other.guessed == guessed && other.suggested == suggested && other.cover == cover && other.km == km && other.kind == kind;
  @override
  int get hashCode => Object.hash(id, title, named, from, to, count, guessed, suggested, cover, km);
}

/// 여행 속 하루. [place]는 그날 가장 많이 찍은 곳이고 모르면 빈 값이다. 사진은 찍은 순서다.
@immutable
class TripDay {
  const TripDay(this.section, this.place, this.guessed);
  final DaySection section;
  final String place;
  final Set<int> guessed;
  int get day => section.day!;
  List<int> get ids => section.ids;

  @override
  bool operator ==(Object other) => other is TripDay && other.section == section && other.place == place && setEquals(other.guessed, guessed);
  @override
  int get hashCode => Object.hash(section, place, guessed.length);
}

typedef Undo = Future<void> Function();

/// 날짜별로 가장 많이 찍은 곳
typedef DayPlace = ({int day, String country, String countryName, String region, String district});

/// 머문 날이 많은 곳으로 이름을 짓는다. 사진 수로 고르면 많이 찍은 하루가 이름을 차지한다.
String tripTitle(TripKind kind, int from, int to, List<DayPlace> days) {
  if (kind == TripKind.event) return '사진을 많이 찍은 날';
  final what = from == to ? '나들이' : '여행';
  List<String> rank(Iterable<String> names) {
    final n = <String, int>{};
    for (final x in names) {
      if (x.isNotEmpty) n[x] = (n[x] ?? 0) + 1;
    }
    final keys = n.keys.toList(), out = [...keys]..sort((a, b) => n[b] != n[a] ? n[b]! - n[a]! : keys.indexOf(a) - keys.indexOf(b));
    return [for (final x in out) if (n[x]! * 2 >= n[out.first]!) x];
  }

  final countries = rank(days.map((d) => d.countryName));
  if (countries.isEmpty) return '${from ~/ 100 % 100}월 $what';
  if (countries.length > 1) return '${countries.take(2).join('·')} $what';
  final here = [for (final d in days) if (d.countryName == countries.first) d];
  if (here.first.country == 'KR') return '${rank(here.map((d) => shortPlace(d.region, d.district))).take(2).join('·')} $what';
  // 해외 도시는 가까운 도시를 짐작한 값이다. 한 곳에 줄곧 머물렀고 한글 이름이 있을 때만 쓴다.
  final cities = rank(here.map((d) => d.district));
  return '${cities.length == 1 && RegExp('^[가-힣 ]+\$').hasMatch(cities.first) ? cities.first : countries.first} $what';
}

/// 강릉시 → 강릉, 부산광역시 해운대구 → 부산, 제주특별자치도 → 제주, 포항시남구 → 포항
/// 전남광주통합특별시는 시·군 이름으로 부르고, 구는 옛 광주라서 광주로 부른다.
String shortPlace(String region, String district) {
  final merged = region == '전남광주통합특별시';
  if (merged && district.endsWith('구')) return '광주';
  final r = region.replaceFirst(RegExp(r'(특별자치시|특별자치도|특별시|광역시)$'), '');
  if (merged && district.isEmpty) return '전남광주';
  if (r == '제주' || (region.endsWith('시') && !merged) || district.isEmpty) return r;
  final d = district.split(' ').first.replaceFirstMapped(RegExp(r'^(.+?시).+구$'), (m) => m[1]!);
  return d.length > 2 ? d.replaceFirst(RegExp(r'[시군]$'), '') : d;
}

extension TripQueries on AlbumDatabase {
  static const _in = '(0,1)'; // sure, guessed

  Future<Map<int, List<DayPlace>>> _places([int? trip]) async {
    final rows = await customSelect('''SELECT m.trip_id t, a.day d, p.country_code c, p.country n, p.region r, p.district x, COUNT(*) k FROM trip_photos m JOIN assets a ON a.id=m.asset_id JOIN places p ON p.id=a.place_id
      WHERE a.visibility=0 AND m.state IN $_in AND a.day IS NOT NULL ${trip == null ? '' : 'AND m.trip_id=$trip'} GROUP BY m.trip_id, a.day, p.id ORDER BY m.trip_id, a.day, k DESC, p.id''').get();
    final out = <int, List<DayPlace>>{};
    for (final r in rows) {
      final list = out[r.read<int>('t')] ??= [], day = r.read<int>('d');
      if (list.isEmpty || list.last.day != day) list.add((day: day, country: r.read('c'), countryName: r.read('n'), region: r.read('r'), district: r.read('x')));
    }
    return out;
  }

  /// 최근 것이 앞이다.
  Future<List<TripInfo>> tripList() async {
    final places = await _places();
    final rows = await customSelect('''SELECT t.id, t.kind, t.title, t.km, MIN(a.day) d0, MAX(a.day) d1, COUNT(*) n, SUM(m.state=1) g, MIN(a.taken_at) t0,
        (SELECT b.id FROM trip_photos q JOIN assets b ON b.id=q.asset_id WHERE q.trip_id=t.id AND q.state IN $_in AND b.visibility=0 ORDER BY b.taken_at, b.id LIMIT 1) cover,
        (SELECT COUNT(*) FROM trip_photos q JOIN assets b ON b.id=q.asset_id WHERE q.trip_id=t.id AND q.state=2 AND b.visibility=0) s
      FROM trips t JOIN trip_photos m ON m.trip_id=t.id JOIN assets a ON a.id=m.asset_id WHERE t.hidden=0 AND a.visibility=0 AND m.state IN $_in AND a.day IS NOT NULL GROUP BY t.id ORDER BY t0 DESC''').get();
    return [
      for (final r in rows)
        () {
          final id = r.read<int>('id'), kind = TripKind.values[r.read<int>('kind')], own = r.read<String?>('title'), from = r.read<int>('d0'), to = r.read<int>('d1');
          return TripInfo(id: id, kind: kind, title: own ?? tripTitle(kind, from, to, places[id] ?? const []), named: own != null, from: from, to: to, count: r.read('n'), guessed: r.read('g'), suggested: r.read('s'), cover: r.read('cover'), km: r.read('km'));
        }(),
    ];
  }

  Future<List<TripDay>> tripDays(int id) async {
    final places = {for (final p in (await _places(id))[id] ?? const <DayPlace>[]) p.day: p};
    final rows = await customSelect('''SELECT a.day d, group_concat(a.id, ',' ORDER BY a.taken_at, a.id) ids, COALESCE(group_concat(CASE WHEN m.state=1 THEN a.id END),'') g
      FROM trip_photos m JOIN assets a ON a.id=m.asset_id WHERE m.trip_id=? AND m.state IN $_in AND a.visibility=0 AND a.day IS NOT NULL GROUP BY a.day ORDER BY a.day''', variables: [Variable(id)]).get();
    return [
      for (final r in rows)
        TripDay(DaySection(r.read('d'), r.read('ids')), switch (places[r.read<int>('d')]) { null => '', final p => p.country == 'KR' ? (p.district.isEmpty ? p.region : p.district) : (p.district.isEmpty ? p.countryName : '${p.district} 근처') }, {for (final s in r.read<String>('g').split(',')) if (s.isNotEmpty) int.parse(s)}),
    ];
  }

  /// 고친 여행에 들어갈 만한 새 사진
  Future<List<int>> tripSuggestions(int id) async => [
        for (final r in await customSelect('SELECT a.id FROM trip_photos m JOIN assets a ON a.id=m.asset_id WHERE m.trip_id=? AND m.state=2 AND a.visibility=0 ORDER BY a.taken_at, a.id', variables: [Variable(id)]).get()) r.read('id'),
      ];

  /// 고치기의 공통 틀. 고친 여행은 다시 분석해도 바뀌지 않고, 돌려준 함수를 부르면 고치기 전으로 돌아간다.
  Future<Undo> _edit(List<int> ids, Future<List<int>> Function() change) => transaction(() async {
        final trip = await (select(trips)..where((t) => t.id.isIn(ids))).get(), photos = await (select(tripPhotos)..where((m) => m.tripId.isIn(ids))).get();
        await (update(trips)..where((t) => t.id.isIn(ids))).write(const TripsCompanion(fixed: Value(true)));
        final touched = [...ids, ...await change()];
        return () => transaction(() async {
              await (delete(tripPhotos)..where((m) => m.tripId.isIn(touched))).go();
              await (delete(trips)..where((t) => t.id.isIn(touched))).go();
              await batch((b) {
                b.insertAll(trips, trip, mode: InsertMode.insertOrReplace);
                b.insertAll(tripPhotos, photos, mode: InsertMode.insertOrReplace);
              });
            });
      });

  /// 비우면 자동 이름으로 돌아간다.
  Future<Undo> renameTrip(int id, String name) => _edit([id], () async {
        await (update(trips)..where((t) => t.id.equals(id))).write(TripsCompanion(title: Value(name.trim().isEmpty ? null : name.trim())));
        return const [];
      });

  /// [starts]의 날짜마다 새 여행이 시작된다.
  Future<Undo> splitTrip(int id, List<int> starts) => _edit([id], () async {
        final old = await (select(trips)..where((t) => t.id.equals(id))).getSingle(), made = <int>[];
        for (final day in [...starts]..sort()) {
          final next = await into(trips).insert(TripsCompanion.insert(kind: old.kind, km: Value(old.km), fixed: const Value(true)));
          await customUpdate('UPDATE trip_photos SET trip_id=?1 WHERE trip_id=?2 AND asset_id IN (SELECT id FROM assets WHERE day>=?3)', variables: [Variable(next), Variable(made.isEmpty ? id : made.last), Variable(day)], updates: {tripPhotos});
          made.add(next);
        }
        return made;
      });

  /// [other]를 [id]에 합친다.
  Future<Undo> mergeTrips(int id, int other) => _edit([id, other], () async {
        final a = await (select(trips)..where((t) => t.id.equals(id))).getSingle(), b = await (select(trips)..where((t) => t.id.equals(other))).getSingle();
        await (update(tripPhotos)..where((m) => m.tripId.equals(other))).write(TripPhotosCompanion(tripId: Value(id)));
        await (update(trips)..where((t) => t.id.equals(id))).write(TripsCompanion(title: Value(a.title ?? b.title), km: Value(a.km == null || (b.km ?? 0) > a.km! ? b.km : a.km)));
        await (delete(trips)..where((t) => t.id.equals(other))).go();
        return const [];
      });

  /// 묶음만 푼다. 사진은 그대로이고, 다시 분석해도 만들지 않는다.
  Future<Undo> dropTrip(int id) => _edit([id], () async {
        await (update(trips)..where((t) => t.id.equals(id))).write(const TripsCompanion(hidden: Value(true)));
        return const [];
      });

  Future<Undo> removeFromTrip(int id, int photo) => _edit([id], () async {
        await (update(tripPhotos)..where((m) => m.assetId.equals(photo))).write(const TripPhotosCompanion(state: Value(TripPhotoState.removed)));
        return const [];
      });

  Future<Undo> moveToTrip(int id, int other, int photo) => _edit([id, other], () async {
        await (update(tripPhotos)..where((m) => m.assetId.equals(photo))).write(TripPhotosCompanion(tripId: Value(other), state: const Value(TripPhotoState.sure)));
        return const [];
      });

  /// 물어본 사진을 넣거나([add]) 넣지 않는다.
  Future<Undo> answerSuggestions(int id, {required bool add}) => _edit([id], () async {
        await (update(tripPhotos)..where((m) => m.tripId.equals(id) & m.state.equalsValue(TripPhotoState.suggested))).write(TripPhotosCompanion(state: Value(add ? TripPhotoState.sure : TripPhotoState.removed)));
        return const [];
      });
}
