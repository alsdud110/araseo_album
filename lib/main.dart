import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/database/database.dart';
import 'services/analysis_queue/organizer.dart';
import 'services/photo_library/channel_photo_library.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;
  const library = ChannelPhotoLibrary();
  final AlbumDatabase db;
  try {
    db = AlbumDatabase.open(await library.dataDirectory());
  } catch (_) {
    // 사진 접근 구현이 없는 플랫폼이거나 기록 폴더를 만들지 못했다.
    return runApp(const UnsupportedApp());
  }
  runApp(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), photoLibraryProvider.overrideWithValue(library)], child: const AlbumApp()));
}
