import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/database.dart';
import '../../core/database/trips.dart';
import '../../services/analysis_queue/organizer.dart';
import '../albums/album_providers.dart';
import '../albums/labels.dart';
import '../albums/photo_sections.dart';
import 'trip_screen.dart';

/// 하루, 이틀, 사흘
String daysWord(int n) => n <= 10 ? const ['하루', '이틀', '사흘', '나흘', '닷새', '엿새', '이레', '여드레', '아흐레', '열흘'][n - 1] : '$n일';
int tripLength(TripInfo t) => dateOf(t.to).difference(dateOf(t.from)).inHours ~/ 24 + 1;
String tripNote(TripInfo t) => t.from == t.to ? dayLabel(t.from) : '${monthLabel(t.from ~/ 100)}, ${daysWord(tripLength(t))}';
String mark(int day) => '${day ~/ 100 % 100}.${day % 100}';

/// 고치고, 되돌리기를 5초 보여 준다. 저장하지 못했으면 false.
Future<bool> applyEdit(BuildContext context, WidgetRef ref, String done, Future<Undo> Function(AlbumDatabase db) edit) async {
  try {
    final undo = await edit(ref.read(databaseProvider));
    if (context.mounted) showSnack(context, done, undo: undo);
    return true;
  } catch (_) {
    if (context.mounted) showSnack(context, '고치지 못했어요. 다시 눌러 주세요');
    return false;
  }
}

class TripRow extends StatelessWidget {
  const TripRow(this.trip, {super.key});
  final TripInfo trip;
  @override
  Widget build(BuildContext context) => LineRow(trip.title, note: tripNote(trip), value: comma(trip.count), leading: Cover(trip.cover), onTap: () => push<void>(context, TripScreen(trip.id)));
}

/// 홈 맨 위의 가장 최근 여행
class TripHero extends ConsumerWidget {
  const TripHero(this.trip, {super.key});
  final TripInfo trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = [for (final d in ref.watch(tripDaysProvider(trip.id)).value ?? const <TripDay>[]) for (final id in d.ids) (id, d.day)];
    // 하루에 몰리지 않게 여행 전체에서 고르게 뽑는다.
    final n = all.length >= 8 ? 8 : all.length.clamp(0, 4), picks = [for (var i = 0; i < n; i++) all[i * all.length ~/ n]];
    void open() => push<void>(context, TripScreen(trip.id));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.lg),
        child: InkWell(
          onTap: open,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FlowText('최근 여행', style: Type.small.copyWith(color: context.c.inkSoft)),
            const SizedBox(height: Gap.sm),
            Semantics(header: true, button: true, child: WaxCircle(key: ValueKey(trip.id), child: FlowText(trip.title, style: Type.hero))),
            const SizedBox(height: Gap.md),
            FlowText('${dayLabel(trip.from, year: trip.from ~/ 10000 != DateTime.now().year)}${trip.from == trip.to ? '' : '부터 ${daysWord(tripLength(trip))}'}, ${comma(trip.count)}장', style: Type.body),
          ]),
        ),
      ),
      for (var i = 0; i < picks.length; i += 4) ...[
        if (i > 0) const SizedBox(height: 2),
        FilmStrip(cells: [for (final p in picks.skip(i).take(4)) PhotoById(p.$1, key: ValueKey(p.$1), onTap: open)], marks: [for (final p in picks.skip(i).take(4)) mark(p.$2)]),
      ],
      const SizedBox(height: Gap.xl),
    ]);
  }
}

class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(tripsProvider), all = data.value;
    final trips = [for (final t in all ?? const <TripInfo>[]) if (t.kind == TripKind.trip) t], events = [for (final t in all ?? const <TripInfo>[]) if (t.kind == TripKind.event) t];
    return Screen(title: '여행', slivers: [
      if (all == null) SliverToBoxAdapter(child: data.hasError ? const Failed() : const Padding(padding: EdgeInsets.all(Gap.page), child: Align(alignment: Alignment.centerLeft, child: Spinner()))),
      if (all != null && all.isEmpty) const SliverToBoxAdapter(child: StateView(lines: ['아직', '여행이 없어요'], note: tripHelp)),
      SliverList.builder(itemCount: trips.length, itemBuilder: (_, i) => TripRow(trips[i])),
      if (events.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SectionTitle('사진을 많이 찍은 날')),
        SliverList.builder(itemCount: events.length, itemBuilder: (_, i) => events[i].named ? TripRow(events[i]) : LineRow(dayLabel(events[i].from), value: comma(events[i].count), leading: Cover(events[i].cover), onTap: () => push<void>(context, TripScreen(events[i].id)))),
      ],
    ]);
  }
}

const tripHelp = '평소 지내는 동네에서 먼 곳의 사진을 여행으로 묶어요. 위치가 담긴 사진이 석 달 넘게 쌓여야 동네를 알 수 있어요.';
