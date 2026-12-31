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
import '../albums/photo_viewer.dart';
import '../home/photo_thumb.dart';

String _title(SimilarSet g) => g.day == null ? '날짜를 모르는 사진' : '${g.day! ~/ 10000 == DateTime.now().year ? '' : '${g.day! ~/ 10000}년 '}${g.day! ~/ 100 % 100}월 ${g.day! % 100}일';

String _why(SimilarSet g) {
  final n = g.ids.indexOf(g.best) + 1;
  return switch (g.kind) {
    SimilarKind.same => '똑같은 파일이에요.',
    SimilarKind.copy => '크기나 화질만 다른 사본 같아요. $n번을 추천해요.',
    SimilarKind.burst => '잇따라 찍은 사진이에요. $n번이 가장 또렷해요.',
  };
}

/// 닮은 사진을 묶음으로 접어 보여 준다. 사진을 지우는 기능은 없다.
class TidyScreen extends ConsumerWidget {
  const TidyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(similarProvider), groups = data.value, s = ref.watch(organizerProvider), phase = s.phase;
    final prints = ref.watch(printsProvider).value ?? const Counts(), waiting = (ref.watch(basicsProvider).value?.counts.pending ?? 0) > 0, left = prints.pending > 0 && s.access.scope != AccessScope.none;
    final soft = Type.body.copyWith(color: context.c.inkSoft), busy = phase == Phase.syncing || phase == Phase.analyzing;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxl, Gap.page, 0),
          sliver: SliverList.list(children: [
            Semantics(header: true, child: const FlowText('정리', style: Type.title)),
            const SizedBox(height: Gap.sm),
            FlowText('닮은 사진을 묶어만 둬요. 사진을 지우지는 않아요.', style: soft),
          ]),
        ),
        if (left)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: Gap.lg),
              child: phase == Phase.cooling || (waiting && !s.paused)
                  ? Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText(phase == Phase.cooling ? '폰이 뜨거워서 잠깐 쉬고 있어요' : '날짜와 장소를 먼저 보고 있어요. 닮은 사진은 그다음에 찾아요.', style: Type.body))
                  : AnalysisBar(done: prints.done + prints.failed, total: prints.total, paused: s.paused, onToggle: () => ref.read(organizerProvider.notifier).setPaused(!s.paused)),
            ),
          ),
        if (groups == null)
          data.hasError ? const SliverToBoxAdapter(child: Failed()) : const LoadingSliver()
        else if (groups.isEmpty)
          SliverToBoxAdapter(child: left && s.paused ? const StateView(lines: ['닮은 사진 찾기를', '잠시 멈췄어요'], note: '이어 보기를 누르면 계속 찾아요.') : busy || left ? const StateView(lines: ['닮은 사진을', '찾고 있어요'], note: '사진을 모두 본 뒤에 묶음이 보여요.') : const StateView(lines: ['닮은 사진이', '없어요'], note: '똑같은 사진이나 잇따라 찍은 사진이 생기면 여기에 묶여요.'))
        else
          SliverList.builder(itemCount: groups.length, itemBuilder: (_, i) => _Folded(groups[i], key: ValueKey(groups[i].id))),
        const SliverToBoxAdapter(child: SizedBox(height: Gap.xxl)),
      ]),
    );
  }
}

/// 접힌 묶음. 네 장까지만 보이고, 고른 사진은 늘 보인다.
class _Folded extends StatelessWidget {
  const _Folded(this.group, {super.key});
  final SimilarSet group;

  @override
  Widget build(BuildContext context) {
    final ids = group.ids, best = ids.indexOf(group.best);
    final shown = [for (var i = 0; i < ids.length && i < 4; i++) i];
    if (best > 3) shown[3] = best;
    void open() => push<void>(context, SimilarScreen(group));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle('${_title(group)}, ${comma(ids.length)}장', action: '펼치기', onAction: open),
      Padding(padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.md), child: FlowText(_why(group), style: Type.small.copyWith(color: context.c.inkSoft))),
      FilmStrip(cells: [for (final i in shown) _Photo(ids[i], best: i == best && group.kind != SimilarKind.same, onTap: open)], marks: [for (final i in shown) '${i + 1}']),
    ]);
  }
}

class _Photo extends ConsumerWidget {
  const _Photo(this.id, {required this.best, required this.onTap});
  final int id;
  final bool best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(assetProvider(id)).value;
    if (a == null) return ColoredBox(color: context.c.line);
    return PhotoCell(image: PhotoThumb(a), label: photoLabel(a), selected: best, onTap: onTap);
  }
}

/// 묶음 안의 사진 전부
class SimilarScreen extends ConsumerWidget {
  const SimilarScreen(this.group, {super.key});
  final SimilarSet group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = group.ids;
    return Screen(
      title: _title(group),
      slivers: [
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.lg), child: FlowText('${comma(ids.length)}장. ${_why(group)}', style: Type.body.copyWith(color: context.c.inkSoft)))),
        SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisSpacing: 2, crossAxisSpacing: 2),
          itemCount: ids.length,
          itemBuilder: (_, i) => _Photo(ids[i], best: ids[i] == group.best && group.kind != SimilarKind.same, onTap: () => push<void>(context, PhotoViewer(ids: ids, initial: i))),
        ),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, 0), child: AlbumButton('묶음 풀기', kind: ButtonKind.outline, expand: true, onTap: () => _split(context, ref)))),
      ],
    );
  }

  Future<void> _split(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(databaseProvider).keepApart(group.ids);
      if (!context.mounted) return;
      showSnack(context, '묶음을 풀었어요');
      Navigator.of(context).pop();
    } catch (_) {
      if (context.mounted) showSnack(context, '풀지 못했어요. 다시 눌러 주세요');
    }
  }
}
