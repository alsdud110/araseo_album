import 'dart:async';
import 'dart:isolate';

import 'package:album_geo/album_geo.dart';
import 'package:flutter/services.dart';

abstract interface class PlaceResolver {
  /// 같은 순서로 돌려준다. 좌표가 없거나 어디인지 모르면 null.
  Future<List<Place?>> locate(List<(double, double)?> points);

  /// 지도에 그릴 경계
  Future<List<Region>> shapes(String country);
}

/// 경계 자료 약 10MB를 별도 isolate에 한 번만 올려 두고 묻는다. 처음 쓸 때 시작한다.
class GeoWorker implements PlaceResolver {
  static const _files = ['kr_sgg', 'country', 'admin1', 'cities'];
  Future<SendPort>? _port;
  Isolate? _isolate;
  bool _closed = false;

  Future<SendPort> _start() async {
    final data = [for (final f in _files) TransferableTypedData.fromList([Uint8List.sublistView(await rootBundle.load('packages/album_geo/assets/$f.bin'))])];
    final ready = ReceivePort();
    _isolate = await Isolate.spawn(_main, (ready.sendPort, data));
    if (_closed) _isolate!.kill();
    return await ready.first as SendPort;
  }

  Future<T> _ask<T>(Object question) async {
    // 시작에 실패하면 다음 번에 다시 시도한다.
    final port = await (_port ??= _start().catchError((Object e) {
      _port = null;
      throw e;
    }));
    final reply = ReceivePort();
    port.send((reply.sendPort, question));
    final answer = await reply.first;
    if (answer is RemoteError) throw answer;
    return answer as T;
  }

  @override
  Future<List<Place?>> locate(List<(double, double)?> points) => _ask(points);
  @override
  Future<List<Region>> shapes(String country) => _ask(country);

  void close() {
    _closed = true;
    _isolate?.kill();
  }

  static void _main((SendPort, List<TransferableTypedData>) a) {
    final [korea, countries, admin1, cities] = [for (final d in a.$2) d.materialize().asUint8List()];
    final geo = GeoLocator(korea: korea, countries: countries, admin1: admin1, cities: cities);
    final inbox = ReceivePort();
    a.$1.send(inbox.sendPort);
    inbox.listen((m) {
      final (SendPort reply, Object question) = m as (SendPort, Object);
      try {
        reply.send(switch (question) {
          String country => geo.shapes(country),
          List<(double, double)?> points => _locate(geo, points),
          _ => throw ArgumentError(),
        });
      } catch (e) {
        reply.send(RemoteError('${e.runtimeType}', ''));
      }
    });
  }

  /// 한자리에서 여러 장 찍은 사진이 많아 같은 좌표는 한 번만 찾는다.
  static List<Place?> _locate(GeoLocator geo, List<(double, double)?> points) {
    final seen = <(double, double), Place?>{};
    return [for (final p in points) p == null ? null : seen.putIfAbsent(p, () => geo.locate(p.$1, p.$2))];
  }
}
