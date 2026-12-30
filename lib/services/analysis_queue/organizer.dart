import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../geolocation/geo_worker.dart';
import '../geolocation/place_stage.dart';
import '../photo_library/photo_library.dart';
import '../similar/print_stage.dart';
import '../similar/similar_finder.dart';
import '../trips/trip_finder.dart';
import 'analysis_engine.dart';
import 'analysis_stage.dart';
import 'library_sync.dart';

final databaseProvider = Provider<AlbumDatabase>((_) => throw UnimplementedError('main에서 넣는다'));
final photoLibraryProvider = Provider<PhotoLibrary>((_) => throw UnimplementedError('main에서 넣는다'));
final placeResolverProvider = Provider<PlaceResolver>((ref) {
  final worker = GeoWorker();
  ref.onDispose(worker.close);
  return worker;
});
final stagesProvider = Provider<List<AnalysisStage<Object?>>>((ref) => [MetadataStage(ref.watch(photoLibraryProvider)), PlaceStage(ref.watch(placeResolverProvider)), PrintStage(ref.watch(photoLibraryProvider))]);
final countsProvider = StreamProvider<Counts>((ref) {
  final db = ref.watch(databaseProvider);
  return db.live(() => db.progress(const [MetadataStage.stageId, PrintStage.stageId]));
});
final organizerProvider = NotifierProvider<Organizer, OrganizerState>(Organizer.new);

enum Phase { loading, intro, idle, syncing, analyzing, cooling, failed }

@immutable
class OrganizerState {
  const OrganizerState({this.phase = Phase.loading, this.access = const PhotoAccess(AccessScope.none, location: false), this.paused = false});
  final Phase phase;
  final PhotoAccess access;
  final bool paused;
  OrganizerState copyWith({Phase? phase, PhotoAccess? access, bool? paused}) => OrganizerState(phase: phase ?? this.phase, access: access ?? this.access, paused: paused ?? this.paused);
}

/// 권한 확인 → 동기화 → 분석의 순서를 맡는다. 앱을 열 때, 돌아올 때, 사진첩이 바뀔 때 다시 돈다.
class Organizer extends Notifier<OrganizerState> {
  Future<void>? _running;
  bool _again = false, _hold = false;
  Timer? _debounce, _cooldown;

  AlbumDatabase get _db => ref.read(databaseProvider);
  PhotoLibrary get _library => ref.read(photoLibraryProvider);
  late AnalysisEngine _engine;

  @override
  OrganizerState build() {
    final stages = ref.watch(stagesProvider), library = ref.watch(photoLibraryProvider);
    _engine = AnalysisEngine(ref.watch(databaseProvider), stages, overheated: library.overheated);
    final sub = library.changes.listen((_) {
      // 연속 촬영이나 복사 중에는 알림이 쏟아진다. 잠잠해진 뒤 한 번만 본다.
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 1500), refresh);
    }, onError: (Object _) {});
    ref.onDispose(() {
      _debounce?.cancel();
      _cooldown?.cancel();
      unawaited(sub.cancel());
      unawaited(_engine.stop());
    });
    unawaited(Future.microtask(refresh));
    return const OrganizerState();
  }

  /// 도는 중에 부르면 끝난 뒤 한 번 더 돈다.
  Future<void> refresh() {
    if (_hold) return Future.value();
    if (_running != null) {
      _again = true;
      if (_engine.isRunning) unawaited(_engine.stop());
      return _running!;
    }
    return _running = _cycle().whenComplete(() => _running = null);
  }

  Future<void> _cycle() async {
    do {
      _again = false;
      _cooldown?.cancel();
      try {
        final started = await _db.setting('started') != null, paused = await _db.setting('paused') != null, access = await _library.access();
        if (!ref.mounted) return;
        state = state.copyWith(access: access, paused: paused, phase: started ? Phase.syncing : Phase.intro);
        if (!started) return;
        await LibrarySync(_db, _library, stages: {for (final s in ref.read(stagesProvider)) s.id: s.version}).run(access);
        if (!ref.mounted) return;
        if (_hold) return;
        if (_again) continue;
        if (paused || access.scope == AccessScope.none) {
          state = state.copyWith(phase: Phase.idle);
          continue;
        }
        state = state.copyWith(phase: Phase.analyzing);
        // 사진이 많으면 분석이 여러 날 걸린다. 지난번까지 본 사진은 먼저 묶어서 보여 준다.
        await _group();
        if (!ref.mounted) return;
        if (_again || _hold) continue;
        final why = await _engine.run();
        if (!ref.mounted) return;
        if (why == StopReason.finished) await _group();
        if (!ref.mounted) return;
        state = state.copyWith(phase: why == StopReason.overheated ? Phase.cooling : Phase.idle);
        if (why == StopReason.overheated) _cooldown = Timer(const Duration(minutes: 1), refresh);
      } catch (e) {
        // 오류 내용에는 파일 경로가 들어갈 수 있다. 종류만, 개발 중에만 남긴다.
        if (kDebugMode) debugPrint('organizer: ${e.runtimeType}');
        if (!ref.mounted) return;
        state = state.copyWith(phase: Phase.failed);
      }
    } while (_again && !_hold);
  }

  /// 여러 사진을 함께 봐야 하는 일. 여행은 저장된 값만 읽어 빠르므로 먼저 한다.
  Future<void> _group() async {
    bool stop() => _again || _hold || !ref.mounted;
    await TripFinder(_db).run(stop: stop);
    if (!stop()) await SimilarFinder(_db, _library).run(stop: stop);
  }

  Future<void> requestAccess() async {
    await _library.requestAccess();
    await _db.putSetting('started', '1');
    await refresh();
  }

  Future<void> openSettings() => _library.openSettings();

  Future<void> setPaused(bool v) async {
    await _db.putSettingOrRemove('paused', v ? '1' : null);
    state = state.copyWith(paused: v);
    await refresh();
  }

  Future<void> reanalyze() => _exclusive(_db.resetAnalysis);
  Future<void> retryFailed() => _exclusive(_db.retryFailed);

  /// 이 앱의 기록을 모두 지우고 처음 화면으로 돌아간다. 원본 사진은 그대로다.
  Future<void> wipe() => _exclusive(_db.wipe);

  /// 분석과 동기화가 완전히 멈춘 뒤에 실행한다. 지운 직후 옛 작업이 다시 써 넣는 일을 막는다.
  Future<void> _exclusive(Future<void> Function() f) async {
    _hold = true;
    try {
      await _engine.stop();
      await _running;
      await f();
    } finally {
      _hold = false;
    }
    await refresh();
  }
}
