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
    // iOS처럼 사진 접근 구현이 아직 없는 플랫폼
    return runApp(const UnsupportedApp());
  }
  runApp(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), photoLibraryProvider.overrideWithValue(library)], child: const AlbumApp()));
}
