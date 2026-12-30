import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import 'album_providers.dart';
import 'calendar_screen.dart';
import 'photo_sections.dart';
import 'labels.dart';

class YearScreen extends ConsumerWidget {
  const YearScreen(this.year, {super.key});
  final int year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = AlbumFilter(from: year * 10000, to: year * 10000 + 1231);
    final months = ref.watch(datesProvider((DateUnit.month, filter))).value ?? const [];
    return Screen(title: '$year년', actions: [TapIcon(Icons.calendar_month_outlined, '달력', () => push<void>(context, CalendarScreen(initialMonth: year)))], slivers: [
      SliverList.list(children: [
        LineRow('$year년 사진 모두 보기', value: comma(months.fold(0, (n, m) => n + m.count)), onTap: () => push<void>(context, PhotoListScreen(title: '$year년', filter: filter))),
        const SectionTitle('달'),
        for (final m in months) LineRow('${(m.key as int) % 100}월', value: comma(m.count), leading: Cover(m.cover), onTap: () => push<void>(context, PhotoListScreen(title: monthLabel(m.key as int), filter: AlbumFilter(from: (m.key as int) * 100, to: (m.key as int) * 100 + 31)))),
        const SectionTitle('계절'),
        for (final (name, note, from, to) in seasons(year)) _Season('$year년 $name', note, AlbumFilter(from: from, to: to)),
      ]),
    ]);
  }
}

class _Season extends ConsumerWidget {
  const _Season(this.title, this.note, this.filter);
  final String title, note;
  final AlbumFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(countProvider(filter)).value ?? 0;
    if (n == 0) return const SizedBox();
    return LineRow(title, note: note, value: comma(n), onTap: () => push<void>(context, PhotoListScreen(title: title, note: note, filter: filter)));
  }
}
