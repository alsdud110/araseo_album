import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import '../settings/settings_screen.dart';
import 'photo_thumb.dart';

/// PART 2의 기반 화면: 진행 상태와 최근 사진만 있다. 탭과 앨범은 PART 3에서 만든다.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(organizerProvider), organizer = ref.read(organizerProvider.notifier);
    final counts = ref.watch(countsProvider).value ?? const Counts(), photos = ref.watch(recentProvider).value ?? const <Asset>[];
    final noAccess = s.access.scope == AccessScope.none, looking = s.phase == Phase.syncing;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              IconButton(tooltip: '설정', constraints: const BoxConstraints(minWidth: Gap.touch, minHeight: Gap.touch), icon: const Icon(Icons.settings_outlined), onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()))),
              const SizedBox(width: Gap.sm),
            ]),
          ),
          if (noAccess)
            SliverToBoxAdapter(child: StateView(lines: const ['사진을', '볼 수 없어요'], note: '사진 접근이 꺼져 있어요. 설정에서 켜면 하던 데부터 이어서 봐요.', action: '설정 열기', onAction: organizer.openSettings))
          else ...[
            if (s.access.scope == AccessScope.partial) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(bottom: Gap.xl), child: Notice('고른 사진 ${comma(counts.total)}장만 보고 있어요', action: '더 고르기', onAction: organizer.requestAccess))),
            SliverToBoxAdapter(
              child: switch (s.phase) {
                Phase.failed => StateView(lines: const ['사진첩을', '다 읽지 못했어요'], note: '본 데까지는 저장했어요. 다시 누르면 이어서 읽어요.', action: '다시 읽기', onAction: organizer.refresh),
                _ when counts.total == 0 && looking => const Padding(padding: EdgeInsets.all(Gap.page), child: Row(children: [Spinner(), SizedBox(width: Gap.md), Expanded(child: FlowText('사진첩을 읽고 있어요', style: Type.body))])),
                _ when counts.total == 0 => const StateView(lines: ['아직', '사진이 없어요'], note: '사진을 찍고 다시 열면 여기에 보여요.'),
                Phase.cooling => const Padding(padding: EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('폰이 뜨거워서 잠깐 쉬고 있어요', style: Type.body)),
                _ => AnalysisBar(done: counts.done + counts.failed, total: counts.total, paused: s.paused, onToggle: () => organizer.setPaused(!s.paused)),
              },
            ),
            if (photos.isNotEmpty) const SliverToBoxAdapter(child: SectionTitle('최근 사진')),
            SliverPadding(
              padding: EdgeInsets.only(bottom: Gap.xxl + MediaQuery.paddingOf(context).bottom),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120, mainAxisSpacing: 2, crossAxisSpacing: 2),
                itemCount: photos.length,
                itemBuilder: (_, i) => PhotoCell(key: ValueKey(photos[i].id), image: PhotoThumb(photos[i]), label: _label(photos[i])),
              ),
            ),
          ],
        ]),
      ),
    );
  }

  static String _label(Asset a) {
    if (a.takenAt == null) return '날짜를 모르는 사진';
    final d = DateTime.fromMillisecondsSinceEpoch(a.takenAt!);
    return '${d.year}년 ${d.month}월 ${d.day}일 사진';
  }
}
