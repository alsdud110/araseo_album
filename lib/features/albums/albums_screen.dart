import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../core/database/trips.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import '../trips/trip_widgets.dart';
import 'album_providers.dart';
import 'calendar_screen.dart';
import 'map_screen.dart';
import 'photo_sections.dart';
import 'place_screen.dart';
import 'year_screen.dart';

class AlbumsScreen extends ConsumerWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final years = ref.watch(yearsProvider), countries = ref.watch(countriesProvider), unknown = ref.watch(unknownProvider).value, shots = ref.watch(countProvider(const AlbumFilter(screenshots: true))).value ?? 0;
    final access = ref.watch(organizerProvider.select((s) => s.access)), y = years.value ?? const [], p = countries.value ?? const [];
    final groups = ref.watch(tripsProvider).value ?? const <TripInfo>[], trips = [for (final t in groups) if (t.kind == TripKind.trip) t];
    return SafeArea(
      bottom: false,
      child: ListView(padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xxl), children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: Semantics(header: true, child: const FlowText('앨범', style: Type.hero))),
        if (years.hasError || countries.hasError) const Failed(),
        if (years.hasValue && y.isEmpty && (unknown?.date ?? 0) == 0) const StateView(lines: ['아직', '앨범이 없어요'], note: '사진을 읽으면 날짜와 장소별로 여기에 모여요.'),
        if (groups.isNotEmpty) ...[
          SectionTitle('여행', action: '모두 보기', onAction: () => push<void>(context, const TripsScreen())),
          if (trips.isEmpty) Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('사진을 많이 찍은 날 ${comma(groups.length)}번을 찾았어요.', style: Type.body)),
          for (final t in trips.take(3)) TripRow(t),
        ] else if (y.isNotEmpty && p.isNotEmpty) ...[
          const SectionTitle('여행'),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText(tripHelp, style: Type.body.copyWith(color: context.c.inkSoft))),
        ],
        if (y.isNotEmpty) ...[
          SectionTitle('날짜', action: '달력', onAction: () => push<void>(context, CalendarScreen(initialMonth: y.first.key as int))),
          for (final g in y) LineRow('${g.key}년', value: comma(g.count), leading: Cover(g.cover), onTap: () => push<void>(context, YearScreen(g.key as int))),
        ],
        if (p.isNotEmpty) ...[
          SectionTitle('장소', action: '지도', onAction: () => push<void>(context, MapScreen(country: p.length == 1 ? p.first.key as String : '', title: p.length == 1 ? p.first.name : '지도'))),
          for (final g in p) LineRow(g.name, value: comma(g.count), leading: Cover(g.cover), onTap: () => push<void>(context, PlaceScreen(country: g.key as String, title: g.name))),
        ] else if (y.isNotEmpty) ...[
          const SectionTitle('장소'),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText(access.location ? '위치가 담긴 사진이 아직 없어요. 카메라 설정에서 위치 저장을 켜고 찍으면 여기에 모여요.' : '사진 속 위치를 볼 권한이 꺼져 있어요.', style: Type.body)),
        ],
        if (!access.location && access.scope != AccessScope.none && y.isNotEmpty) Padding(padding: const EdgeInsets.only(left: Gap.md), child: Align(alignment: Alignment.centerLeft, child: AlbumButton('위치 보기 허용하기', kind: ButtonKind.quiet, onTap: ref.read(organizerProvider.notifier).requestAccess))),
        if (shots > 0) ...[
          const SectionTitle('모아 보기'),
          LineRow('스크린샷', value: comma(shots), onTap: () => push<void>(context, const PhotoListScreen(title: '스크린샷', filter: AlbumFilter(screenshots: true)))),
        ],
        if (unknown != null && unknown.date + unknown.place > 0) ...[
          const SectionTitle('날짜나 장소를 모르는 사진'),
          if (unknown.date > 0) LineRow('날짜를 모르는 사진', value: comma(unknown.date), onTap: () => push<void>(context, const PhotoListScreen(title: '날짜를 모르는 사진', filter: AlbumFilter(noDate: true)))),
          if (unknown.place > 0) LineRow('장소를 모르는 사진', value: comma(unknown.place), onTap: () => push<void>(context, const PhotoListScreen(title: '장소를 모르는 사진', filter: AlbumFilter(noPlace: true)))),
        ],
      ]),
    );
  }
}
