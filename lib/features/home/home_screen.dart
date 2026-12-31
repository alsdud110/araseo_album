import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../core/database/trips.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import '../albums/album_providers.dart';
import '../albums/labels.dart';
import '../albums/photo_sections.dart';
import '../albums/photo_viewer.dart';
import '../settings/settings_screen.dart';
import '../trips/trip_widgets.dart';
import 'photo_thumb.dart';

/// 몇 장인지보다 어디까지 봤고 무엇을 찾았는지 알린다.
String _reached(Counts n, int? day, int trips) {
  final seen = n.done + n.failed == 0 ? '최근 사진부터 보고 있어요.' : day == null ? '거의 다 봤어요.' : '${monthLabel(day ~/ 100)} 사진까지 봤어요.';
  return trips == 0 ? seen : '$seen 여행 ${comma(trips)}개를 찾았어요.';
}

/// 최근 여행, 진행 상태, 지난 여행, 최근 사진, 살펴볼 사진
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.onTidy});
  final VoidCallback onTidy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(organizerProvider), organizer = ref.read(organizerProvider.notifier);
    final basics = ref.watch(basicsProvider).value, counts = basics?.counts ?? const Counts(), prints = ref.watch(printsProvider).value ?? const Counts(), photos = ref.watch(recentProvider).value ?? const <Asset>[];
    final noAccess = s.access.scope == AccessScope.none, looking = s.phase == Phase.syncing;
    final now = DateTime.now(), lastYear = AlbumFilter(from: dayNumber(now) - 10000, to: dayNumber(now) - 10000), memories = ref.watch(countProvider(lastYear)).value ?? 0, unknown = ref.watch(unknownProvider).value, similar = ref.watch(similarProvider).value?.length ?? 0;
    final trips = [for (final t in ref.watch(tripsProvider).value ?? const <TripInfo>[]) if (t.kind == TripKind.trip) t];
    // 다 읽기 전에는 아직 판정하지 않은 사진이 섞여 있다.
    final noPlace = counts.pending > 0 ? 0 : unknown?.place ?? 0;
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
            if (trips.isNotEmpty) SliverToBoxAdapter(child: TripHero(trips.first)),
            if (counts.total == 0 && looking)
              const SliverFillRemaining(hasScrollBody: false, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Spinner(), SizedBox(height: Gap.md), FlowText('사진첩을 읽고 있어요', style: Type.body, textAlign: TextAlign.center)]))
            else
              SliverToBoxAdapter(
                child: switch (s.phase) {
                  Phase.failed => StateView(lines: const ['사진첩을', '다 읽지 못했어요'], note: '본 데까지는 저장했어요. 다시 누르면 이어서 읽어요.', action: '다시 읽기', onAction: organizer.refresh),
                  _ when counts.total == 0 => const StateView(lines: ['아직', '사진이 없어요'], note: '사진을 찍고 다시 열면 여기에 보여요.'),
                  _ when counts.pending == 0 => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                      child: FlowText(prints.pending == 0 ? '사진 ${comma(counts.total)}장을 모두 봤어요' : '사진 ${comma(counts.total)}장의 날짜와 장소를 다 봤어요.${s.paused ? '' : ' 닮은 사진은 정리 탭에서 이어서 찾아요.'}', style: Type.body),
                    ),
                  Phase.cooling => const Padding(padding: EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('폰이 뜨거워서 잠깐 쉬고 있어요', style: Type.body)),
                  _ => AnalysisBar(done: counts.done + counts.failed, total: counts.total, paused: s.paused, onToggle: () => organizer.setPaused(!s.paused), text: _reached(counts, basics?.day, trips.length), note: s.paused ? null : '앱을 닫아도 괜찮아요. 다시 열면 이어서 봐요.'),
                },
              ),
            if (trips.length > 1)
              SliverList.list(children: [
                SectionTitle('지난 여행', action: '모두 보기', onAction: () => push<void>(context, const TripsScreen())),
                for (final t in trips.skip(1).take(3)) TripRow(t),
              ]),
            if (photos.isNotEmpty) SliverToBoxAdapter(child: SectionTitle('최근 사진', action: '모두 보기', onAction: () => push<void>(context, const PhotoListScreen(title: '모든 사진', filter: AlbumFilter())))),
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120, mainAxisSpacing: 2, crossAxisSpacing: 2),
              itemCount: photos.length,
              itemBuilder: (context, i) => PhotoCell(key: ValueKey(photos[i].id), image: PhotoThumb(photos[i]), label: photoLabel(photos[i]), onTap: () => push<void>(context, PhotoViewer(ids: [for (final p in photos) p.id], initial: i))),
            ),
            if (memories + (unknown?.date ?? 0) + noPlace + similar > 0)
              SliverList.list(children: [
                const SectionTitle('살펴볼 사진'),
                if (memories > 0) LineRow('작년 오늘', value: comma(memories), onTap: () => push<void>(context, PhotoListScreen(title: '작년 오늘', filter: lastYear))),
                if (similar > 0) LineRow('닮은 사진 묶음', value: comma(similar), onTap: onTidy),
                if ((unknown?.date ?? 0) > 0) LineRow('날짜를 모르는 사진', value: comma(unknown!.date), onTap: () => push<void>(context, const PhotoListScreen(title: '날짜를 모르는 사진', filter: AlbumFilter(noDate: true)))),
                if (noPlace > 0) LineRow('장소를 모르는 사진', value: comma(noPlace), onTap: () => push<void>(context, const PhotoListScreen(title: '장소를 모르는 사진', filter: AlbumFilter(noPlace: true)))),
              ]),
            const SliverToBoxAdapter(child: SizedBox(height: Gap.xxl)),
          ],
        ]),
    );
  }
}
