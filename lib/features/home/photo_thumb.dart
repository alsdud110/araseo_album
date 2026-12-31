import 'dart:ui' as ui;

import 'package:album_design/album_design.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';

/// OS가 만든 작은 사진을 보여 준다. 앱은 파일로 저장하지 않고, 메모리 상한은 Flutter의 이미지 캐시가 지킨다.
class PhotoThumb extends ConsumerWidget {
  const PhotoThumb(this.photo, {super.key});
  final Asset photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blank = ColoredBox(color: context.c.line);
    if (photo.platformId == null) return blank;
    return Image(
      image: ThumbProvider(ref.watch(photoLibraryProvider), photo.volume, photo.platformId!, photo.modifiedAt),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      frameBuilder: (_, child, frame, _) => frame == null ? blank : child,
      errorBuilder: (_, _, _) => blank,
    );
  }
}

@immutable
class ThumbProvider extends ImageProvider<ThumbProvider> {
  const ThumbProvider(this.library, this.volume, this.id, this.modifiedAt, {this.size = 256, this.cloud = false});
  final PhotoLibrary library;
  final String volume, id;

  /// 사진이 바뀌면 옛 그림을 쓰지 않는다.
  final int modifiedAt, size;
  final bool cloud;

  @override
  Future<ThumbProvider> obtainKey(ImageConfiguration c) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(ThumbProvider key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(_load(decode));

  Future<ImageInfo> _load(ImageDecoderCallback decode) async {
    final codec = await decode(await ui.ImmutableBuffer.fromUint8List(await library.thumbnail(volume, id, size, cloud: cloud)));
    return ImageInfo(image: (await codec.getNextFrame()).image);
  }

  @override
  bool operator ==(Object other) => other is ThumbProvider && other.volume == volume && other.id == id && other.modifiedAt == modifiedAt && other.size == size && other.cloud == cloud;
  @override
  int get hashCode => Object.hash(volume, id, modifiedAt, size, cloud);
}
