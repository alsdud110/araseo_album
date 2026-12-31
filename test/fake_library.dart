import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:album_geo/album_geo.dart';
import 'package:araseo_album/services/geolocation/geo_worker.dart';
import 'package:araseo_album/services/photo_library/photo_library.dart';

/// Mock 사진첩. MediaStore의 규칙(증분 조회, 저장소 버전, 일부 접근)을 흉내 낸다.
class FakeLibrary implements PhotoLibrary {
  AccessScope scope = AccessScope.full;
  bool location = true, hot = false;
  String version = 'v1', volume = 'main';
  bool mounted = true;
  int generation = 0, metaCalls = 0;
  final photos = <int, FakePhoto>{};

  /// 일부 접근에서 보이는 사진
  Set<int> picked = {};
  void Function(List<String> ids)? onMeta;
  int? failPageAt;

  /// 읽기를 잡아 두고 중간 화면을 볼 때 쓴다.
  Future<void> Function()? beforeMeta, beforePrints;
  int _pages = 0;

  void put(int id, {int? taken, int size = 100, int modified = 1, String? name, String path = 'DCIM/', String mime = 'image/jpeg', int width = 10, int height = 10, double? lat = 37.5, double? lon = 127.0, int? fileTaken, String? error}) => photos[id] = FakePhoto(PhotoEntry(id: '$id', name: name ?? 'p$id.jpg', path: path, mime: mime, size: size, width: width, height: height, takenAt: taken, modifiedAt: modified), ++generation, lat, lon, fileTaken, error);

  void renumber(int by) {
    final old = Map.of(photos);
    photos.clear();
    old.forEach((k, p) {
      final e = p.entry;
      photos[k + by] = FakePhoto(PhotoEntry(id: '${k + by}', name: e.name, path: e.path, mime: e.mime, size: e.size, width: e.width, height: e.height, takenAt: e.takenAt, modifiedAt: e.modifiedAt), 1, p.lat, p.lon, p.fileTaken, p.error);
    });
    version = '$version+';
    generation = 1;
  }

  List<int> _ids(String? cursor) => (photos.keys.where((k) => k > int.parse(cursor ?? '-1') && (scope == AccessScope.full || picked.contains(k))).toList()..sort());

  @override
  Future<PhotoAccess> access() async => PhotoAccess(scope, location: location);
  @override
  Future<PhotoAccess> requestAccess() => access();
  @override
  Future<void> openSettings() async {}
  @override
  Future<String> dataDirectory() async => '';
  @override
  Future<List<PhotoVolume>> volumes() async => [if (mounted) PhotoVolume(volume, version: version, generation: generation)];

  @override
  Future<Page<PhotoEntry>> entries(String volume, {String? cursor, int? since, int limit = 1000}) async {
    if (failPageAt != null && ++_pages == failPageAt) {
      failPageAt = null;
      throw StateError('조회 실패');
    }
    final all = _ids(cursor).where((k) => since == null || photos[k]!.generation > since).toList(), take = all.take(limit).toList();
    return Page([for (final k in take) photos[k]!.entry], all.length > limit ? '${take.last}' : null);
  }

  @override
  Future<Page<String>> ids(String volume, {String? cursor, int limit = 5000}) async {
    final all = _ids(cursor);
    return Page([for (final k in all.take(limit)) '$k'], all.length > limit ? '${all[min(limit, all.length) - 1]}' : null);
  }

  @override
  Future<List<PhotoMeta>> readMeta(String volume, List<String> ids) async {
    metaCalls++;
    await beforeMeta?.call();
    onMeta?.call(ids);
    return [
      for (final id in ids)
        if (photos[int.parse(id)] case final p?)
          p.error != null ? PhotoMeta(error: p.error) : PhotoMeta(latitude: location ? p.lat : 0, longitude: location ? p.lon : 0, takenAt: p.fileTaken, offsetMinutes: 540, locationRead: location)
        else
          const PhotoMeta(error: 'missing'),
    ];
  }

  /// 사진 번호 → 밝기. 없으면 번호마다 다른 무늬, null이면 읽기 실패.
  final lumas = <int, Uint8List?>{};
  final sharp = <int, double>{};

  /// 사진 번호 → 파일 내용. 없으면 번호마다 다르다.
  final bytes = <int, String>{};
  final digested = <String>[];
  @override
  Future<List<PhotoPrint>> prints(String volume, List<String> ids) async {
    await beforePrints?.call();
    return [
        for (final id in ids.map(int.parse)) lumas.containsKey(id) && lumas[id] == null ? const PhotoPrint(null, error: 'broken') : PhotoPrint(lumas[id] ?? pattern(id), sharpness: sharp[id] ?? 1),
      ];
  }
  @override
  Future<List<String?>> digests(String volume, List<String> ids) async {
    digested.addAll(ids);
    return [for (final id in ids) bytes[int.parse(id)] ?? 'file-$id'];
  }

  @override
  Future<Uint8List> thumbnail(String volume, String id, int size, {bool cloud = false}) async {
    if (cloud) await cloudWait;
    return image ?? (throw StateError('그림 없음'));
  }

  Uint8List? image;

  /// iCloud에서 받는 중인 것처럼 큰 그림을 붙잡아 둔다.
  Future<void>? cloudWait;
  @override
  Future<bool> overheated() async => hot;
  final shared = <String>[];
  Exception? shareError;
  @override
  Future<void> share(String volume, String id) async {
    if (shareError case final e?) throw e;
    shared.add(id);
  }

  @override
  Stream<void> get changes => const Stream.empty();
}

/// 씨앗마다 다른 부드러운 무늬. [shift]만큼 옆으로 밀고 [noise]만큼 잡티를 넣는다.
Uint8List pattern(int seed, {double shift = 0, int noise = 0}) {
  final r = Random(seed), n = Random(seed * 7 + noise), waves = [for (var i = 0; i < 24; i++) (r.nextDouble() * 8, r.nextDouble() * 8, r.nextDouble() * 2 * pi, 6 + r.nextDouble() * 10)];
  return Uint8List.fromList([
    for (var y = 0; y < 64; y++)
      for (var x = 0; x < 64; x++) (128 + waves.fold(0.0, (s, w) => s + w.$4 * sin((w.$1 * (x + shift) + w.$2 * y) * pi / 64 + w.$3)) + (noise == 0 ? 0 : n.nextInt(noise * 2 + 1) - noise)).round().clamp(0, 255),
  ]);
}

class FakePhoto {
  FakePhoto(this.entry, this.generation, this.lat, this.lon, this.fileTaken, this.error);
  final PhotoEntry entry;
  final int generation;
  final double? lat, lon;
  final int? fileTaken;
  final String? error;
}

/// 실제 경계 자료로 판정하되 isolate 없이 바로 답한다.
class DirectResolver implements PlaceResolver {
  static Uint8List _f(String n) => File('packages/album_geo/assets/$n.bin').readAsBytesSync();
  static final geo = GeoLocator(korea: _f('kr_sgg'), countries: _f('country'), admin1: _f('admin1'), cities: _f('cities'));
  int calls = 0;
  @override
  Future<List<Place?>> locate(List<(double, double)?> points) async {
    calls++;
    return [for (final p in points) p == null ? null : geo.locate(p.$1, p.$2)];
  }

  @override
  Future<List<Region>> shapes(String country) async => geo.shapes(country);
}
