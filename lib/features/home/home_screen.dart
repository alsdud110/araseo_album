import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import '../albums/album_providers.dart';
import '../albums/labels.dart';
import '../albums/photo_sections.dart';
import '../albums/photo_viewer.dart';
import '../settings/settings_screen.dart';
import 'photo_thumb.dart';

/// 진행 상태, 최근 사진, 살펴볼 사진. 여행은 PART 6에서 맨 위에 더한다.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(organizerProvider), organizer = ref.read(organizerProvider.notifier);
    final counts = ref.watch(countsProvider).value ?? const Counts(), photos = ref.watch(recentProvider).value ?? const <Asset>[];
    final noAccess = s.access.scope == AccessScope.none, looking = s.phase == Phase.syncing;
    final now = DateTime.now(), lastYear = AlbumFilter(from: dayNumber(now) - 10000, to: dayNumber(now) - 10000), memories = ref.watch(countProvider(lastYear)).value ?? 0, unknown = ref.watch(unknownProvider).value;
    return SafeArea(
        bottom: false,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TapIcon(Icons.settings_outlined, '설정', () => push<void>(context, const SettingsScreen())),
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
            if (s.limited) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, 0), child: FlowText('이 폰에서는 사진 내용을 알아보지 못했어요. 날짜와 장소 앨범은 그대로 쓸 수 있어요.', style: Type.small.copyWith(color: context.c.inkSoft)))),
            if (photos.isNotEmpty) SliverToBoxAdapter(child: SectionTitle('최근 사진', action: '모두 보기', onAction: () => push<void>(context, const PhotoListScreen(title: '모든 사진', filter: AlbumFilter())))),
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120, mainAxisSpacing: 2, crossAxisSpacing: 2),
              itemCount: photos.length,
              itemBuilder: (context, i) => PhotoCell(key: ValueKey(photos[i].id), image: PhotoThumb(photos[i]), label: photoLabel(photos[i]), onTap: () => push<void>(context, PhotoViewer(ids: [for (final p in photos) p.id], initial: i))),
            ),
            if (memories + (unknown?.date ?? 0) + (unknown?.place ?? 0) > 0)
              SliverList.list(children: [
                const SectionTitle('살펴볼 사진'),
                if (memories > 0) LineRow('작년 오늘', value: comma(memories), onTap: () => push<void>(context, PhotoListScreen(title: '작년 오늘', filter: lastYear))),
                if ((unknown?.date ?? 0) > 0) LineRow('날짜를 모르는 사진', value: comma(unknown!.date), onTap: () => push<void>(context, const PhotoListScreen(title: '날짜를 모르는 사진', filter: AlbumFilter(noDate: true)))),
                if ((unknown?.place ?? 0) > 0) LineRow('장소를 모르는 사진', value: comma(unknown!.place), onTap: () => push<void>(context, const PhotoListScreen(title: '장소를 모르는 사진', filter: AlbumFilter(noPlace: true)))),
              ]),
            const SliverToBoxAdapter(child: SizedBox(height: Gap.xxl)),
          ],
        ]),
    );
  }
}
