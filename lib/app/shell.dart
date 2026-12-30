import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

import '../features/albums/albums_screen.dart';
import '../features/home/home_screen.dart';

/// 하단 탭. 찾기와 정리는 기능이 생기는 PART에서 더한다.
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  final _bucket = PageStorageBucket();

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: _tab == 0,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) setState(() => _tab = 0);
        },
        child: Scaffold(
          body: PageStorage(bucket: _bucket, child: _tab == 0 ? const HomeScreen(key: PageStorageKey('home')) : const AlbumsScreen(key: PageStorageKey('albums'))),
          bottomNavigationBar: AlbumNav(items: const [NavItem('홈', Icons.home_outlined), NavItem('앨범', Icons.photo_library_outlined)], index: _tab, onTap: (i) => setState(() => _tab = i)),
        ),
      );
}
