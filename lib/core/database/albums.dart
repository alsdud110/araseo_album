import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'database.dart';

/// 어떤 사진을 모을지. 앨범은 저장된 목록이 아니라 조건이다. 그래서 한 장이 여러 앨범에 들어가고, 새 사진이 저절로 들어온다.
/// 날짜는 20261003 모양이고 양 끝을 포함한다.
@immutable
class AlbumFilter {
  const AlbumFilter({this.from, this.to, this.noDate = false, this.country, this.region, this.district, this.noPlace = false, this.cells, this.screenshots = false});
  final int? from, to;
  final bool noDate, noPlace;
  final String? country, region, district;

  /// 자주 간 곳 하나를 이루는 격자 칸. "y:x"를 쉼표로 이은 값.
  final String? cells;

  /// 화면 캡처만. 사진 내용이 아니라 OS가 붙인 폴더와 파일 이름으로 알아본다.
  final bool screenshots;

  (String, List<Variable>) get where {
    final sql = StringBuffer('a.visibility=0'), v = <Variable>[];
    void add(String s, [Object? x]) {
      sql.write(' AND $s');
      if (x != null) v.add(Variable(x));
    }

    if (from != null) add('a.day>=?', from);
    if (to != null) add('a.day<=?', to);
    if (noDate) add('a.day IS NULL');
    if (noPlace) add('a.place_id IS NULL');
    if (country != null) {
      add('a.place_id IN (SELECT id FROM places WHERE country_code=?', country);
      if (region != null) add('region=?', region);
      if (district != null) add('district=?', district);
      sql.write(')');
    }
    if (cells != null) add("$cellY||':'||$cellX IN (SELECT value FROM json_each(?))", jsonEncode(cells!.split(',')));
    if (screenshots) add(isScreenshot);
    return ('$sql', v);
  }

  static const isScreenshot = "('/'||a.path LIKE '%/screenshots/%' OR '/'||a.path LIKE '%/screenshot/%' OR '/'||a.path LIKE '%/스크린샷/%' OR a.name LIKE 'screenshot%' OR a.name LIKE '스크린샷%')";

  /// 약 200m 격자. 값을 양수로 옮겨 두면 버림이 어디서나 같은 방향이다.
  static const cellY = 'CAST((a.latitude+90)*500 AS INTEGER)', cellX = 'CAST((a.longitude+180)*500 AS INTEGER)';

  @override
  bool operator ==(Object other) => other is AlbumFilter && other.from == from && other.to == to && other.noDate == noDate && other.noPlace == noPlace && other.country == country && other.region == region && other.district == district && other.cells == cells && other.screenshots == screenshots;
  @override
  int get hashCode => Object.hash(from, to, noDate, noPlace, country, region, district, cells, screenshots);
}

/// 하루치 사진 번호. 최근 것이 앞이다. [day]가 null이면 날짜를 모르는 사진.
@immutable
class DaySection {
  DaySection(this.day, this._ids);
  final int? day;
  final String _ids;
  late final List<int> ids = [for (final s in _ids.split(',')) int.parse(s)];
  @override
  bool operator ==(Object other) => other is DaySection && other.day == day && other._ids == _ids;
  @override
  int get hashCode => Object.hash(day, _ids);
}

/// 묶음 한 줄. [cover]는 가장 최근 사진.
@immutable
class AlbumGroup {
  const AlbumGroup(this.key, this.count, this.cover, {this.name = ''});
  final int count, cover;
  final Object key;
  final String name;
  @override
  bool operator ==(Object other) => other is AlbumGroup && other.key == key && other.count == count && other.cover == cover && other.name == name;
  @override
  int get hashCode => Object.hash(key, count, cover, name);
}

/// 닮은 사진 한 묶음. [ids]는 찍은 순서다. [best]는 가장 크거나 또렷한 사진이다.
@immutable
class SimilarSet {
  SimilarSet(this.id, this.kind, this.day, this.best, this._ids);
  final int id, best;
  final SimilarKind kind;
  final int? day;
  final String _ids;
  late final List<int> ids = [for (final s in _ids.split(',')) int.parse(s)];
  @override
  bool operator ==(Object other) => other is SimilarSet && other.id == id && other.kind == kind && other.day == day && other.best == best && other._ids == _ids;
  @override
  int get hashCode => Object.hash(id, kind, day, best, _ids);
}

enum DateUnit {
  year(10000),
  month(100),
  day(1);

  const DateUnit(this.divisor);
  final int divisor;
}

enum PlaceLevel { country, region, district }

/// 격자 한 칸에 모인 사진
class SpotCell {
  const SpotCell({required this.y, required this.x, required this.count, required this.latitude, required this.longitude, required this.cover, this.firstDay, this.lastDay});
  final int y, x, count, cover;
  final double latitude, longitude;
  final int? firstDay, lastDay;
}

extension AlbumQueries on AlbumDatabase {
  /// 사진 기록이 바뀔 때마다 다시 읽되 1초에 한 번을 넘기지 않는다. 분석 중에는 묶음마다 바뀌어 그대로 두면 저장보다 조회가 많아진다.
  Stream<T> live<T>(Future<T> Function() load, {Duration rest = const Duration(seconds: 1)}) {
    late final StreamController<T> out;
    StreamSubscription<void>? sub;
    Timer? timer;
    var busy = false, dirty = false;
    late void Function() later;
    Future<void> run() async {
      busy = true;
      dirty = false;
      try {
        final v = await load();
        if (!out.isClosed && out.hasListener) out.add(v);
      } catch (e, s) {
        if (!out.isClosed && out.hasListener) out.addError(e, s);
      }
      busy = false;
      if (dirty) later();
    }

    later = () {
      if (busy) {
        dirty = true;
      } else if (out.hasListener) {
        timer ??= Timer(rest, () {
          timer = null;
          unawaited(run());
        });
      }
    };
    out = StreamController<T>(
      onListen: () {
        sub = tableUpdates(TableUpdateQuery.onAllTables([assets, stages, places, spotNames, similars, trips, tripPhotos])).listen((_) => later());
        unawaited(run());
      },
      onCancel: () async {
        timer?.cancel();
        timer = null;
        await sub?.cancel();
      },
    );
    return out.stream;
  }

  Future<List<DaySection>> sections(AlbumFilter f) async {
    final (where, v) = f.where;
    final rows = await customSelect("SELECT a.day d, group_concat(a.id, ',' ORDER BY a.taken_at DESC, a.id DESC) ids FROM assets a WHERE $where GROUP BY a.day ORDER BY a.day IS NULL, a.day DESC", variables: v).get();
    return [for (final r in rows) DaySection(r.read('d'), r.read('ids'))];
  }

  Future<int> countOf(AlbumFilter f) async {
    final (where, v) = f.where;
    return (await customSelect('SELECT COUNT(*) n FROM assets a WHERE $where', variables: v).getSingle()).read<int>('n');
  }

  /// 해, 달, 날 단위 묶음. 최근 것이 앞이다. key는 2026, 202610, 20261003.
  Future<List<AlbumGroup>> dates(DateUnit unit, {AlbumFilter filter = const AlbumFilter()}) async {
    final (where, v) = filter.where;
    // MAX()와 함께 고른 id는 SQLite에서 그 최댓값이 있는 줄의 값이다.
    final rows = await customSelect('SELECT a.day/${unit.divisor} k, COUNT(*) n, a.id cover, MAX(a.taken_at) t FROM assets a WHERE $where AND a.day IS NOT NULL GROUP BY k ORDER BY k DESC', variables: v).get();
    return [for (final r in rows) AlbumGroup(r.read<int>('k'), r.read('n'), r.read('cover'))];
  }

  /// 나라, 지역, 도시 단위 묶음. 사진이 많은 곳이 앞이다.
  Future<List<AlbumGroup>> placeGroups(PlaceLevel level, {String? country, String? region}) async {
    final key = switch (level) { PlaceLevel.country => 'p.country_code', PlaceLevel.region => 'p.region', PlaceLevel.district => 'p.district' };
    final name = level == PlaceLevel.country ? 'p.country' : key;
    final rows = await customSelect(
      '''SELECT $key k, $name name, COUNT(*) n, a.id cover, MAX(COALESCE(a.taken_at,0)) t FROM assets a JOIN places p ON p.id=a.place_id
         WHERE a.visibility=0 AND (?1 IS NULL OR p.country_code=?1) AND (?2 IS NULL OR p.region=?2) GROUP BY k ORDER BY n DESC, k''',
      variables: [Variable<String>(country), Variable<String>(region)],
    ).get();
    return [for (final r in rows) AlbumGroup(r.read<String>('k'), r.read('n'), r.read('cover'), name: r.read('name'))];
  }

  Future<List<SpotCell>> spotCells(AlbumFilter f) async {
    final (where, v) = f.where;
    final rows = await customSelect(
      '''SELECT ${AlbumFilter.cellY} y, ${AlbumFilter.cellX} x, COUNT(*) n, AVG(a.latitude) lat, AVG(a.longitude) lon, MIN(a.day) d0, MAX(a.day) d1, a.id cover, MAX(COALESCE(a.taken_at,0)) t
         FROM assets a WHERE $where AND a.latitude IS NOT NULL GROUP BY y, x ORDER BY n DESC, y, x''',
      variables: v,
    ).get();
    return [for (final r in rows) SpotCell(y: r.read('y'), x: r.read('x'), count: r.read('n'), latitude: r.read('lat'), longitude: r.read('lon'), cover: r.read('cover'), firstDay: r.read('d0'), lastDay: r.read('d1'))];
  }

  /// 닮은 사진 묶음. 최근 것이 앞이다. 사진이 지워져 한 장만 남은 묶음은 뺀다.
  Future<List<SimilarSet>> similarSets() async {
    final rows = await customSelect("""SELECT s.group_id g, MIN(s.kind) k, MAX(a.day) d, COALESCE(MAX(CASE WHEN s.best THEN a.id END), MIN(a.id)) b, group_concat(a.id, ',' ORDER BY a.taken_at, a.id) ids
      FROM similars s JOIN assets a ON a.id=s.asset_id WHERE a.visibility=0 GROUP BY s.group_id HAVING COUNT(*)>1 ORDER BY MAX(a.taken_at) DESC NULLS LAST, s.group_id DESC""").get();
    return [for (final r in rows) SimilarSet(r.read('g'), SimilarKind.values[r.read<int>('k')], r.read('d'), r.read('b'), r.read('ids'))];
  }

  /// 묶음을 푼다. 다시 분석해도 이 사진들은 묶지 않는다.
  Future<void> keepApart(List<int> ids) => transaction(() async {
        await batch((b) => b.insertAll(keptApart, [for (final id in ids) KeptApartCompanion.insert(assetId: Value(id))], mode: InsertMode.insertOrIgnore));
        await (delete(similars)..where((s) => s.assetId.isIn(ids))).go();
      });

  Future<List<Asset>> byIds(List<int> ids) => (select(assets)..where((a) => a.id.isIn(ids))).get();

  Future<PlaceRow?> placeOf(int id) => (select(places)..where((p) => p.id.equals(id))).getSingleOrNull();

  /// 이름을 붙인다. 비우면 지운다. [old]는 그 자리에 있던 이름들이다.
  Future<void> nameSpot(double latitude, double longitude, String name, List<int> old) => transaction(() async {
        await (delete(spotNames)..where((s) => s.id.isIn(old))).go();
        if (name.trim().isNotEmpty) await into(spotNames).insert(SpotNamesCompanion.insert(latitude: latitude, longitude: longitude, name: name.trim()));
      });
}
