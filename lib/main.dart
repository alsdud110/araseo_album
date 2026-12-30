import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/database/database.dart';
import 'services/analysis_queue/organizer.dart';
import 'services/image_ai/tag_set.dart';
import 'services/photo_library/channel_photo_library.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PaintingBinding.instance.imageCache.maximumSizeBytes = 48 << 20;
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const ['SigLIP 2'], await rootBundle.loadString('assets/licenses/siglip2.txt'));
    yield LicenseEntryWithLineBreaks(const ['ONNX Runtime'], '${await rootBundle.loadString('assets/licenses/onnxruntime.txt')}\n\n${await rootBundle.loadString('assets/licenses/onnxruntime-third-party.txt')}');
  });
  const library = ChannelPhotoLibrary();
  final AlbumDatabase db;
  try {
    db = AlbumDatabase.open(await library.dataDirectory());
  } catch (_) {
    // iOS처럼 사진 접근 구현이 아직 없는 플랫폼
    return runApp(const UnsupportedApp());
  }
  final tags = TagSet.parse(await rootBundle.loadString('assets/tags.json'));
  runApp(ProviderScope(overrides: [tagSetProvider.overrideWithValue(tags), databaseProvider.overrideWithValue(db), photoLibraryProvider.overrideWithValue(library)], child: const AlbumApp()));
}
