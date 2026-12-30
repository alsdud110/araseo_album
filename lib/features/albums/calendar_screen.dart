import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import 'album_providers.dart';
import 'labels.dart';
import 'photo_sections.dart';

/// 달력으로 찾기. 날짜를 누르면 그날, "기간 고르기"를 켜면 두 날짜 사이의 사진을 본다.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key, required this.initialMonth});

  /// 2026이면 그 해에서 사진이 있는 마지막 달, 202610이면 그 달
  final int initialMonth;
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  int? _month, _from;
  bool _range = false;

  void _tap(int day, int count) {
    if (!_range) {
      if (count > 0) push<void>(context, PhotoListScreen(title: dayLabel(day), filter: AlbumFilter(from: day, to: day)));
      return;
    }
    if (_from == null) return setState(() => _from = day);
    final a = _from! < day ? _from! : day, b = _from! < day ? day : _from!;
    setState(() {
      _range = false;
      _from = null;
    });
    push<void>(context, PhotoListScreen(title: '고른 기간', note: rangeLabel(a, b), filter: AlbumFilter(from: a, to: b)));
  }

  @override
  Widget build(BuildContext context) {
    // 사진이 있는 달만 오간다. 최근 달이 앞이다.
    final months = [for (final g in ref.watch(datesProvider((DateUnit.month, const AlbumFilter()))).value ?? const <AlbumGroup>[]) g.key as int];
    if (months.isEmpty) return const Screen(title: '달력', slivers: []);
    final want = _month ?? widget.initialMonth;
    final month = want > 9999 ? (months.contains(want) ? want : months.first) : months.firstWhere((m) => m ~/ 100 == want, orElse: () => months.first);
    final at = months.indexOf(month), c = context.c;
    final days = {for (final g in ref.watch(datesProvider((DateUnit.day, AlbumFilter(from: month * 100, to: month * 100 + 31)))).value ?? const <AlbumGroup>[]) g.key as int: g};
    final first = DateTime(month ~/ 100, month % 100), length = DateTime(first.year, first.month + 1, 0).day, lead = first.weekday % 7;
    return Screen(
      title: '달력',
      actions: [
        AlbumButton(_range ? '그만두기' : '기간 고르기', kind: ButtonKind.quiet, onTap: () => setState(() {
              _range = !_range;
              _from = null;
            })),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Row(children: [
            const SizedBox(width: Gap.sm),
            TapIcon(Icons.chevron_left, '사진이 있는 이전 달', at < months.length - 1 ? () => setState(() => _month = months[at + 1]) : null),
            Expanded(child: Semantics(liveRegion: true, child: FitLine(monthLabel(month), alignment: Alignment.center, style: Type.title))),
            TapIcon(Icons.chevron_right, '사진이 있는 다음 달', at > 0 ? () => setState(() => _month = months[at - 1]) : null),
            const SizedBox(width: Gap.sm),
          ]),
        ),
        if (_range) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.sm), child: FlowText(_from == null ? '첫날을 누르세요' : '${dayLabel(_from)}부터예요. 마지막 날을 누르세요', style: Type.body))),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.sm, Gap.md, Gap.sm, 0),
          sliver: SliverGrid.count(crossAxisCount: 7, mainAxisSpacing: 2, crossAxisSpacing: 2, children: [
            for (final d in const ['일', '월', '화', '수', '목', '금', '토']) ExcludeSemantics(child: Center(child: FitLine(d, alignment: Alignment.center, style: Type.small.copyWith(color: c.inkSoft)))),
            for (var i = 0; i < lead; i++) const SizedBox(),
            for (var d = 1; d <= length; d++) _Day(month * 100 + d, days[month * 100 + d], picked: _from == month * 100 + d, onTap: _tap, pickable: _range),
          ]),
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, this.group, {required this.picked, required this.pickable, required this.onTap});
  final int day;
  final AlbumGroup? group;
  final bool picked, pickable;
  final void Function(int day, int count) onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c, n = group?.count ?? 0, on = pickable || n > 0;
    return Semantics(
      label: '${dayLabel(day)}, ${n == 0 ? '사진 없음' : '${comma(n)}장'}',
      button: on,
      selected: picked,
      excludeSemantics: true,
      onTap: on ? () => onTap(day, n) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: on ? () => onTap(day, n) : null,
        child: Container(
          foregroundDecoration: picked ? BoxDecoration(border: Border.all(color: c.wax, width: 4)) : null,
          child: Stack(fit: StackFit.expand, children: [
            if (group != null) PhotoById(group!.cover, key: ValueKey(group!.cover)),
            Align(
              alignment: Alignment.topLeft,
              child: Container(
                color: n > 0 ? AlbumColors.light.film : null,
                padding: const EdgeInsets.symmetric(horizontal: Gap.xs, vertical: 1),
                child: Text('${day % 100}', textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4), style: Type.small.copyWith(fontWeight: n > 0 ? FontWeight.w700 : null, color: n > 0 ? AlbumColors.light.onFilm : c.inkSoft)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
