import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/intro_screen.dart';
import '../services/analysis_queue/organizer.dart';
import 'shell.dart';

class AlbumApp extends ConsumerStatefulWidget {
  const AlbumApp({super.key});
  @override
  ConsumerState<AlbumApp> createState() => _AlbumAppState();
}

class _AlbumAppState extends ConsumerState<AlbumApp> {
  /// 설정에서 권한을 바꾸거나 다른 앱에서 사진을 지우고 돌아온 경우를 잡는다.
  late final _life = AppLifecycleListener(onResume: () => ref.read(organizerProvider.notifier).refresh());
  var _opening = true;

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: '알아서앨범',
        debugShowCheckedModeBanner: false,
        theme: albumTheme(Brightness.light),
        darkTheme: albumTheme(Brightness.dark),
        scrollBehavior: const StillScroll(),
        home: Consumer(
          builder: (_, ref, _) => switch (ref.watch(organizerProvider.select((s) => s.phase))) {
            // 다 쌓인 뒤에도 기록을 읽는 중이면 쌓인 모습으로 기다린다.
            _ when _opening => Scaffold(body: Center(child: StackSplash(onDone: () => setState(() => _opening = false)))),
            Phase.loading => Scaffold(body: Center(child: StackSplash(onDone: () {}))),
            Phase.intro => const IntroScreen(),
            _ => const AppShell(),
          },
        ),
      );
}

class UnsupportedApp extends StatelessWidget {
  const UnsupportedApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        theme: albumTheme(Brightness.light),
        darkTheme: albumTheme(Brightness.dark),
        scrollBehavior: const StillScroll(),
        home: const Scaffold(body: SafeArea(child: StateView(lines: ['이 기기에서는', '아직 쓸 수 없어요'], note: '사진을 읽는 기능을 만드는 중이에요.'))),
      );
}
