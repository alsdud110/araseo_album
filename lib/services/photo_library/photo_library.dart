import 'dart:typed_data';

/// 사진 접근 범위. [partial]은 사용자가 고른 사진만 보이는 상태다.
enum AccessScope { none, partial, full }

class PhotoAccess {
  const PhotoAccess(this.scope, {required this.location});
  final AccessScope scope;

  /// 사진 속 위치를 읽을 수 있는가(Android의 ACCESS_MEDIA_LOCATION).
  final bool location;
}

/// 사진 저장소 하나(내장, SD 카드). iOS는 하나로 본다.
/// [version]이 바뀌면 ID를 믿을 수 없고, [generation]은 증분 조회의 기준점이다.
class PhotoVolume {
  const PhotoVolume(this.name, {required this.version, required this.generation});
  final String name, version;
  final int generation;
}

/// OS가 알려 준 사진 한 장. 원본 데이터는 들어 있지 않다.
class PhotoEntry {
  const PhotoEntry({required this.id, required this.name, required this.path, required this.mime, required this.size, required this.width, required this.height, required this.takenAt, required this.modifiedAt});
  final String id, name, path, mime;

  /// 바이트 수. 0이면 OS가 알려 주지 않은 것이다(iOS).
  final int size;
  final int width, height;

  /// UTC 밀리초. OS가 모르면 null이다. 파일 시각으로 대신 채우지 않는다.
  final int? takenAt;
  final int modifiedAt;
}

class Page<T> {
  const Page(this.items, this.next);
  final List<T> items;

  /// 다음 쪽의 시작점. 끝이면 null.
  final String? next;
}

/// 사진 파일에서 읽은 정보. [error]가 있으면 나머지는 의미가 없다.
class PhotoMeta {
  const PhotoMeta({this.latitude, this.longitude, this.takenAt, this.offsetMinutes, this.locationRead = false, this.mime, this.error});

  /// 목록에서 알 수 없는 파일 종류를 나중에 알아냈을 때만(iOS)
  final String? mime;
  final double? latitude, longitude;
  final int? takenAt, offsetMinutes;
  final bool locationRead;
  final String? error;
}

/// 작은 사진에서 얻은 값. [luma]는 64×64 밝기, [sharpness]는 같은 묶음 안에서만 견준다.
class PhotoPrint {
  const PhotoPrint(this.luma, {this.sharpness = 0, this.error});
  final Uint8List? luma;
  final double sharpness;
  final String? error;
}

/// [cloud]는 원본이 iCloud에만 있는데 내려받지 못한 경우
class ShareFailed implements Exception {
  const ShareFailed({this.cloud = false});
  final bool cloud;
}

/// 플랫폼 차이를 가리는 창구. 구현은 상태를 갖지 않는다. DB는 Dart 쪽에만 있다.
abstract interface class PhotoLibrary {
  Future<PhotoAccess> access();
  Future<PhotoAccess> requestAccess();
  Future<void> openSettings();

  /// OS 백업에서 제외되는, 분석 기록을 둘 폴더.
  Future<String> dataDirectory();

  Future<List<PhotoVolume>> volumes();

  /// [since]보다 뒤에 바뀐 사진만, 또는 전부. ID 순서로 이어 읽어 도중에 목록이 바뀌어도 건너뛰지 않는다.
  Future<Page<PhotoEntry>> entries(String volume, {String? cursor, int? since, int limit});
  Future<Page<String>> ids(String volume, {String? cursor, int limit});

  /// [ids]와 같은 순서로 돌려준다. 사진 하나의 실패가 전체를 실패시키지 않는다.
  Future<List<PhotoMeta>> readMeta(String volume, List<String> ids);
  Future<List<PhotoPrint>> prints(String volume, List<String> ids);

  /// 파일 전체의 SHA-256. 읽지 못하면 null.
  Future<List<String?>> digests(String volume, List<String> ids);
  /// [cloud]이면 iOS에서 원본이 iCloud에만 있을 때 받아 온다. 크게 볼 때만 쓴다.
  Future<Uint8List> thumbnail(String volume, String id, int size, {bool cloud = false});

  /// OS의 공유 창을 연다. 사용자가 누를 때만 부른다. 원본을 가져오지 못하면 [ShareFailed]를 던진다.
  Future<void> share(String volume, String id);

  /// 기기가 뜨거워 쉬어야 하는가.
  Future<bool> overheated();

  /// 앱이 켜진 동안 사진첩이 바뀌면 알린다.
  Stream<void> get changes;
}
