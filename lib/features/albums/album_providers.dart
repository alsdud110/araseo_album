import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../core/database/trips.dart';
import '../../services/analysis_queue/organizer.dart';
import 'spots.dart';

StreamProvider<T> _live<T>(Future<T> Function(AlbumDatabase) load) => StreamProvider.autoDispose((ref) {
      final db = ref.watch(databaseProvider);
      return db.live(() => load(db));
    });

final yearsProvider = _live((db) => db.dates(DateUnit.year));
final countriesProvider = _live((db) => db.placeGroups(PlaceLevel.country));
final unknownProvider = _live((db) async => (date: await db.countOf(const AlbumFilter(noDate: true)), place: await db.countOf(const AlbumFilter(noPlace: true))));
final similarProvider = _live((db) => db.similarSets());
final tripsProvider = _live((db) => db.tripList());
final recentProvider = _live((db) => db.recent(12));

final sectionsProvider = StreamProvider.autoDispose.family<List<DaySection>, AlbumFilter>((ref, f) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.sections(f));
});
final tripDaysProvider = StreamProvider.autoDispose.family<List<TripDay>, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.tripDays(id));
});
final tripSuggestionsProvider = StreamProvider.autoDispose.family<List<int>, int>((ref, id) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.tripSuggestions(id));
});
final countProvider = StreamProvider.autoDispose.family<int, AlbumFilter>((ref, f) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.countOf(f));
});
final datesProvider = StreamProvider.autoDispose.family<List<AlbumGroup>, (DateUnit, AlbumFilter)>((ref, a) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.dates(a.$1, filter: a.$2));
});
final placesProvider = StreamProvider.autoDispose.family<List<AlbumGroup>, (String, String?)>((ref, a) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.placeGroups(a.$2 == null ? PlaceLevel.region : PlaceLevel.district, country: a.$1, region: a.$2));
});
final spotsProvider = StreamProvider.autoDispose.family<List<Spot>, AlbumFilter>((ref, f) {
  final db = ref.watch(databaseProvider);
  return db.live(() async => groupSpots(await db.spotCells(f), await db.select(db.spotNames).get()));
});

/// 화면에 보이는 칸들이 한꺼번에 묻는 사진 정보를 한 번의 조회로 모은다.
class AssetLoader {
  AssetLoader(this.db);
  final AlbumDatabase db;
  final _waiting = <int, Completer<Asset?>>{};

  Future<Asset?> load(int id) {
    if (_waiting.isEmpty) Timer.run(_flush);
    return (_waiting[id] ??= Completer()).future;
  }

  Future<void> _flush() async {
    final batch = Map.of(_waiting);
    _waiting.clear();
    try {
      final found = {for (final a in await db.byIds(batch.keys.toList())) a.id: a};
      batch.forEach((id, c) => c.complete(found[id]));
    } catch (e) {
      for (final c in batch.values) {
        c.completeError(e);
      }
    }
  }
}

final _loaderProvider = Provider((ref) => AssetLoader(ref.watch(databaseProvider)));
final assetProvider = FutureProvider.autoDispose.family<Asset?, int>((ref, id) {
  // 스크롤로 칸이 사라졌다 돌아올 때 다시 묻지 않게 잠시 들고 있는다.
  final keep = ref.keepAlive(), timer = Timer(const Duration(minutes: 5), keep.close);
  ref.onDispose(timer.cancel);
  return ref.watch(_loaderProvider).load(id);
});
