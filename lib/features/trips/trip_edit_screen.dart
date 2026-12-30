import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/trips.dart';
import '../albums/album_providers.dart';
import '../albums/labels.dart';
import '../albums/photo_sections.dart';
import 'trip_screen.dart';
import 'trip_widgets.dart';

/// 날짜 사이를 눌러 나누고, 앞뒤 여행과 합친다.
class TripEditScreen extends ConsumerStatefulWidget {
  const TripEditScreen(this.id, {super.key});
  final int id;
  @override
  ConsumerState<TripEditScreen> createState() => _TripEditScreenState();
}

class _TripEditScreenState extends ConsumerState<TripEditScreen> {
  /// 이 날짜부터 새 여행이다.
  final _cuts = <int>{};

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(tripsProvider).value ?? const <TripInfo>[], trip = all.where((t) => t.id == widget.id).firstOrNull, days = ref.watch(tripDaysProvider(widget.id)).value ?? const <TripDay>[];
    if (trip == null || days.isEmpty) return const Screen(title: '여행 고치기', slivers: []);
    final (before, after) = neighbors(all, trip);
    final cuts = [for (final d in days.skip(1)) if (_cuts.contains(d.day)) d.day], n = cuts.length + 1;
    return Screen(
      title: '여행 고치기',
      bottom: cuts.isEmpty
          ? null
          : Container(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: context.c.line))),
              padding: EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg + MediaQuery.paddingOf(context).bottom),
              child: AlbumButton('${n <= 4 ? const ['두', '세', '네'][n - 2] : '$n개'} 여행으로 저장', expand: true, onTap: () => _split(cuts)),
            ),
      slivers: [
        SliverToBoxAdapter(child: LineRow(trip.title, note: '이름', trailing: Icon(Icons.edit_outlined, color: context.c.ink), onTap: () => renameTrip(context, ref, trip))),
        if (before != null) SliverToBoxAdapter(child: _Between(Icons.add, '앞 여행과 합치기', () => _merge(trip, before))),
        SliverList.builder(
          itemCount: days.length,
          itemBuilder: (_, i) {
            final d = days[i], shown = d.ids.take(4).toList(), cut = _cuts.contains(d.day);
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (i > 0) _Between(cut ? Icons.content_cut : Icons.add, cut ? '여기서 나눴어요. 다시 누르면 붙어요' : '여기서 나누기', () => setState(() => cut ? _cuts.remove(d.day) : _cuts.add(d.day)), on: cut),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.sm),
                child: Row(children: [Expanded(child: Semantics(header: true, child: FlowText(tripDayLabel(d, trip), style: Type.action))), Text(comma(d.ids.length), style: Type.number)]),
              ),
              FilmStrip(height: 72, cells: [for (final id in shown) PhotoById(id, key: ValueKey(id))], marks: [for (final _ in shown) mark(d.day)]),
            ]);
          },
        ),
        if (after != null) SliverToBoxAdapter(child: _Between(Icons.add, '뒤 여행과 합치기', () => _merge(trip, after))),
      ],
    );
  }

  Future<void> _split(List<int> cuts) async {
    final nav = Navigator.of(context);
    if (await applyEdit(context, ref, '여행을 나눴어요', (db) => db.splitTrip(widget.id, cuts))) nav.pop();
  }

  Future<void> _merge(TripInfo t, TripInfo other) async {
    final ok = await showPopup<bool>(
      context,
      (x) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const BrokenText(['이 여행과', '합칠까요?'], style: Type.title),
        const SizedBox(height: Gap.md),
        FlowText(other.title, style: Type.action),
        FlowText('${rangeLabel(other.from, other.to)}, ${comma(other.count)}장', style: Type.body.copyWith(color: x.c.inkSoft)),
        const SizedBox(height: Gap.xl),
        AlbumButton('합치기', expand: true, onTap: () => Navigator.of(x).pop(true)),
        const SizedBox(height: Gap.sm),
        AlbumButton('그만두기', kind: ButtonKind.outline, expand: true, onTap: () => Navigator.of(x).pop(false)),
      ]),
    );
    if (ok != true || !mounted) return;
    final nav = Navigator.of(context);
    if (await applyEdit(context, ref, '여행을 합쳤어요', (db) => db.mergeTrips(t.id, other.id))) nav.pop();
  }
}

class _Between extends StatelessWidget {
  const _Between(this.icon, this.text, this.onTap, {this.on = false});
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final color = on ? context.c.wax : context.c.inkSoft;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Gap.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.sm),
            child: Row(children: [Icon(icon, size: 20, color: color), const SizedBox(width: Gap.sm), Expanded(child: FlowText(text, style: Type.body.copyWith(color: color, fontWeight: on ? FontWeight.w700 : null)))]),
          ),
        ),
      ),
    );
  }
}
