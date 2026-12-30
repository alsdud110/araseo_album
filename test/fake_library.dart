import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:album_geo/album_geo.dart';
import 'package:araseo_album/services/geolocation/geo_worker.dart';
import 'package:araseo_album/services/image_ai/tag_set.dart';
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
  int _pages = 0;

  void put(int id, {int? taken, int size = 100, int modified = 1, String? name, double? lat = 37.5, double? lon = 127.0, int? fileTaken, String? error}) => photos[id] = FakePhoto(PhotoEntry(id: '$id', name: name ?? 'p$id.jpg', path: 'DCIM/', mime: 'image/jpeg', size: size, width: 10, height: 10, takenAt: taken, modifiedAt: modified), ++generation, lat, lon, fileTaken, error);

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
    onMeta?.call(ids);
    return [
      for (final id in ids)
        if (photos[int.parse(id)] case final p?)
          p.error != null ? PhotoMeta(error: p.error) : PhotoMeta(latitude: location ? p.lat : 0, longitude: location ? p.lon : 0, takenAt: p.fileTaken, offsetMinutes: 540, locationRead: location)
        else
          const PhotoMeta(error: 'missing'),
    ];
  }

  /// 사진 번호 → 벡터. 없으면 아무 태그와도 맞지 않는 벡터를 준다. null을 넣으면 읽기 실패다.
  final vectors = <int, Uint8List?>{};
  bool model = true;
  int embedCalls = 0;
  @override
  Future<List<PhotoVector>> embed(String volume, List<String> ids) async {
    embedCalls++;
    if (!model) throw const ModelUnavailable();
    return [for (final id in ids) vectors.containsKey(int.parse(id)) && vectors[int.parse(id)] == null ? const PhotoVector(null, error: 'broken') : PhotoVector(vectors[int.parse(id)] ?? Uint8List(768))];
  }

  @override
  Future<Uint8List> thumbnail(String volume, String id, int size) async => image ?? (throw StateError('그림 없음'));
  Uint8List? image;
  @override
  Future<bool> overheated() async => hot;
  @override
  Stream<void> get changes => const Stream.empty();
}

class FakePhoto {
  FakePhoto(this.entry, this.generation, this.lat, this.lon, this.fileTaken, this.error);
  final PhotoEntry entry;
  final int generation;
  final double? lat, lon;
  final int? fileTaken;
  final String? error;
}

/// 앱에 넣는 실제 태그 파일
final appTags = TagSet.parse(File('assets/tags.json').readAsStringSync());

/// 그 태그 쪽을 똑바로 가리키는 벡터
Uint8List vectorOf(String tag) {
  final v = appTags.byKey[tag]!.vector, top = v.fold(0.0, (m, x) => max(m, x.abs()));
  return Int8List.fromList([for (final x in v) (x / top * 127).round()]).buffer.asUint8List();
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
