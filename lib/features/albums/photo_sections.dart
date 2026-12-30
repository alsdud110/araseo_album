import 'dart:math' as math;

import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../home/photo_thumb.dart';
import 'album_providers.dart';
import 'labels.dart';
import 'photo_viewer.dart';

/// 조건에 맞는 사진 전부를 날짜별로 보여 준다.
class PhotoListScreen extends ConsumerWidget {
  const PhotoListScreen({super.key, required this.title, required this.filter, this.note, this.actions = const []});
  final String title;
  final AlbumFilter filter;
  final String? note;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(sectionsProvider(filter)), sections = data.value;
    return Screen(title: title, actions: actions, slivers: [
      if (sections == null)
        SliverToBoxAdapter(child: data.hasError ? const Failed() : const Padding(padding: EdgeInsets.all(Gap.page), child: Align(alignment: Alignment.centerLeft, child: Spinner())))
      else if (sections.isEmpty)
        const SliverToBoxAdapter(child: StateView(lines: ['여기에는', '사진이 없어요'], note: '지웠거나, 지금 볼 수 없게 된 사진일 수 있어요.'))
      else ...[
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText(['${comma(sections.fold(0, (n, s) => n + s.ids.length))}장', ?note].join(', '), style: Type.body.copyWith(color: context.c.inkSoft)))),
        PhotoSections(sections),
      ],
    ]);
  }
}

/// 날짜 제목과 사진 줄을 한 목록으로 편다. 보이는 줄만 만들고, 높이를 미리 알아 수만 장에서도 바로 이동한다.
class PhotoSections extends StatelessWidget {
  const PhotoSections(this.sections, {super.key, this.title, this.guessed = const {}, this.onHold});
  final List<DaySection> sections;

  /// 묶음 제목. 없으면 날짜를 쓴다.
  final String Function(DaySection)? title;

  /// 위치를 짐작해 넣은 사진
  final Set<int> guessed;
  final ValueChanged<int>? onHold;
  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(builder: (context, box) {
        final width = box.crossAxisExtent, columns = math.max(3, (width / 130).floor()), cell = (width - _gap * (columns - 1)) / columns;
        final header = MediaQuery.textScalerOf(context).scale(Type.heading.fontSize!) * Type.heading.height! + Gap.xl + Gap.sm;
        // 줄 하나 = (묶음, 시작 위치). 시작이 -1이면 날짜 제목이다.
        final rows = <(int, int)>[
          for (final (i, s) in sections.indexed) ...[(i, -1), for (var k = 0; k < s.ids.length; k += columns) (i, k)],
        ];
        final sameYear = sections.map((s) => s.day == null ? null : s.day! ~/ 10000).toSet().length == 1;
        return SliverVariedExtentList.builder(
          itemCount: rows.length,
          itemExtentBuilder: (i, _) => i >= rows.length ? null : rows[i].$2 < 0 ? header : cell + _gap,
          itemBuilder: (context, i) {
            final (s, start) = rows[i];
            if (start < 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, Gap.sm),
                child: Semantics(header: true, child: Text((title?.call(sections[s]) ?? dayLabel(sections[s].day, year: !sameYear)).keepAll, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.heading)),
              );
            }
            final ids = sections[s].ids;
            return Padding(
              padding: const EdgeInsets.only(bottom: _gap),
              child: Row(children: [
                for (var k = 0; k < columns; k++) ...[
                  if (k > 0) const SizedBox(width: _gap),
                  SizedBox(width: cell, height: cell, child: start + k < ids.length ? PhotoById(ids[start + k], key: ValueKey(ids[start + k]), guessed: guessed.contains(ids[start + k]), onHold: onHold == null ? null : () => onHold!(ids[start + k]), onTap: () => _open(context, s, start + k)) : null),
                ],
              ]),
            );
          },
        );
      });

  void _open(BuildContext context, int section, int index) {
    final before = sections.take(section).fold(0, (n, s) => n + s.ids.length);
    push<void>(context, PhotoViewer(ids: [for (final s in sections) ...s.ids], initial: before + index));
  }
}

class PhotoById extends ConsumerWidget {
  const PhotoById(this.id, {super.key, this.onTap, this.onHold, this.guessed = false});
  final int id;
  final bool guessed;
  final VoidCallback? onTap, onHold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(assetProvider(id)).value;
    if (a == null) return ColoredBox(color: context.c.line);
    return PhotoCell(image: PhotoThumb(a), label: photoLabel(a), state: guessed ? PhotoState.estimated : PhotoState.normal, onTap: onTap, onHold: onHold);
  }
}

/// 목록 왼쪽의 작은 대표 사진
class Cover extends StatelessWidget {
  const Cover(this.id, {super.key});
  final int id;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: SizedBox.square(dimension: 56, child: PhotoById(id, key: ValueKey(id))));
}
