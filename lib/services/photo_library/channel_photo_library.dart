import 'package:flutter/services.dart';

import 'photo_library.dart';

/// 네이티브 구현을 부른다. Android는 PhotoReader.kt, iOS는 PhotoReader.swift다.
class ChannelPhotoLibrary implements PhotoLibrary {
  const ChannelPhotoLibrary();
  static const _m = MethodChannel('araseo/photo_library'), _e = EventChannel('araseo/photo_library/changes');

  static PhotoAccess _access(Map<String, Object?>? m) => PhotoAccess(AccessScope.values.byName(m!['scope']! as String), location: m['location']! as bool);

  @override
  Future<PhotoAccess> access() async => _access(await _m.invokeMapMethod('access'));
  @override
  Future<PhotoAccess> requestAccess() async => _access(await _m.invokeMapMethod('requestAccess'));
  @override
  Future<void> openSettings() => _m.invokeMethod('openSettings');
  @override
  Future<String> dataDirectory() async => (await _m.invokeMethod<String>('dataDirectory'))!;
  @override
  Future<bool> overheated() async => (await _m.invokeMethod<bool>('overheated'))!;

  @override
  Future<List<PhotoVolume>> volumes() async => [for (final v in (await _m.invokeListMethod<Map<Object?, Object?>>('volumes'))!) PhotoVolume(v['name']! as String, version: v['version']! as String, generation: v['generation']! as int)];

  @override
  Future<Page<PhotoEntry>> entries(String volume, {String? cursor, int? since, int limit = 1000}) async {
    final m = (await _m.invokeMapMethod<String, Object?>('entries', {'volume': volume, 'cursor': cursor, 'since': since, 'limit': limit}))!;
    return Page([
      for (final e in (m['items']! as List).cast<Map<Object?, Object?>>())
        PhotoEntry(id: e['id']! as String, name: e['name']! as String, path: e['path']! as String, mime: e['mime']! as String, size: e['size']! as int, width: e['width']! as int, height: e['height']! as int, takenAt: e['takenAt'] as int?, modifiedAt: e['modifiedAt']! as int),
    ], m['next'] as String?);
  }

  @override
  Future<Page<String>> ids(String volume, {String? cursor, int limit = 5000}) async {
    final m = (await _m.invokeMapMethod<String, Object?>('ids', {'volume': volume, 'cursor': cursor, 'limit': limit}))!;
    return Page((m['items']! as List).cast<String>(), m['next'] as String?);
  }

  @override
  Future<List<PhotoMeta>> readMeta(String volume, List<String> ids) async => [
        for (final m in (await _m.invokeListMethod<Map<Object?, Object?>>('readMeta', {'volume': volume, 'ids': ids}))!)
          PhotoMeta(latitude: m['latitude'] as double?, longitude: m['longitude'] as double?, takenAt: m['takenAt'] as int?, offsetMinutes: m['offsetMinutes'] as int?, locationRead: m['locationRead'] as bool? ?? false, mime: m['mime'] as String?, error: m['error'] as String?),
      ];

  @override
  Future<List<PhotoPrint>> prints(String volume, List<String> ids) async => [
        for (final m in (await _m.invokeListMethod<Map<Object?, Object?>>('prints', {'volume': volume, 'ids': ids}))!) PhotoPrint(m['luma'] as Uint8List?, sharpness: m['sharpness'] as double? ?? 0, error: m['error'] as String?),
      ];

  @override
  Future<List<String?>> digests(String volume, List<String> ids) async => (await _m.invokeListMethod<String?>('digests', {'volume': volume, 'ids': ids}))!;

  @override
  Future<Uint8List> thumbnail(String volume, String id, int size, {bool cloud = false}) async => (await _m.invokeMethod<Uint8List>('thumbnail', {'volume': volume, 'id': id, 'size': size, 'cloud': cloud}))!;

  @override
  Future<void> share(String volume, String id) async {
    try {
      await _m.invokeMethod<void>('share', {'volume': volume, 'id': id});
    } on PlatformException catch (e) {
      throw ShareFailed(cloud: e.code == 'cloud');
    }
  }

  @override
  Stream<void> get changes => _e.receiveBroadcastStream();
}
