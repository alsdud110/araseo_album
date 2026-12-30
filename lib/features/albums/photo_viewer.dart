import 'package:album_design/album_design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../home/photo_thumb.dart';
import 'album_providers.dart';
import 'labels.dart';

final _placeProvider = FutureProvider.autoDispose.family<PlaceRow?, int>((ref, id) => ref.watch(databaseProvider).placeOf(id));

/// 한 장씩 크게 본다. 태그만 고칠 수 있고, 사진을 고치거나 지우는 기능은 없다.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({super.key, required this.ids, required this.initial});
  final List<int> ids;
  final int initial;
  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _index = widget.initial;
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Theme(
          data: albumTheme(Brightness.dark),
          child: Builder(
            builder: (context) => Scaffold(
              backgroundColor: context.c.film,
              body: SafeArea(
                child: Column(children: [
                  Row(children: [
                    TapIcon(Icons.arrow_back, '뒤로', () => Navigator.of(context).pop()),
                    Expanded(child: Text('${comma(_index + 1)} / ${comma(widget.ids.length)}', textAlign: TextAlign.end, style: Type.body.copyWith(color: context.c.inkSoft))),
                    TapIcon(Icons.sell_outlined, '태그 고치기', () => _editTags(context, widget.ids[_index])),
                    const SizedBox(width: Gap.sm),
                  ]),
                  Expanded(
                    child: PageView.builder(
                      controller: _pages,
                      physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                      itemCount: widget.ids.length,
                      onPageChanged: (i) => setState(() {
                        _index = i;
                        _zoomed = false;
                      }),
                      itemBuilder: (_, i) => _Page(widget.ids[i], key: ValueKey(widget.ids[i]), onZoom: (z) {
                        if (z != _zoomed) setState(() => _zoomed = z);
                      }),
                    ),
                  ),
                  _Info(widget.ids[_index]),
                ]),
              ),
            ),
          ),
        ),
      );
}

Future<void> _editTags(BuildContext context, int id) => showPopup<void>(context, (_) => _TagEditor(id));

/// 누르는 즉시 저장한다. 고친 것은 다시 분석해도 바뀌지 않는다.
class _TagEditor extends ConsumerWidget {
  const _TagEditor(this.id);
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = {for (final t in ref.watch(photoTagsProvider(id)).value ?? const <PhotoTag>[]) t.tag};
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      const BrokenText(['무엇이', '찍혔나요?'], style: Type.title),
      const SizedBox(height: Gap.lg),
      Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [
            for (final t in ref.watch(tagSetProvider).tags)
              Choice(t.label, selected: on.contains(t.key), onTap: () async {
                try {
                  await ref.read(databaseProvider).setTag(id, t.key, !on.contains(t.key));
                } catch (_) {
                  if (context.mounted) showSnack(context, '저장하지 못했어요. 다시 눌러 주세요');
                }
              }),
      ]),
      const SizedBox(height: Gap.lg),
      AlbumButton('닫기', expand: true, onTap: () => Navigator.of(context).pop()),
    ]);
  }
}

class _Page extends ConsumerStatefulWidget {
  const _Page(this.id, {super.key, required this.onZoom});
  final int id;
  final ValueChanged<bool> onZoom;
  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page> {
  final _view = TransformationController();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(assetProvider(widget.id)).value;
    if (a == null || a.platformId == null) return const SizedBox();
    final library = ref.watch(photoLibraryProvider);
    return InteractiveViewer(
      transformationController: _view,
      maxScale: 4,
      onInteractionEnd: (_) => widget.onZoom(_view.value.getMaxScaleOnAxis() > 1.01),
      child: Image(
        image: ThumbProvider(library, a.volume, a.platformId!, a.modifiedAt, size: 1600),
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: photoLabel(a),
        frameBuilder: (_, child, frame, _) => frame == null ? const Center(child: Spinner()) : child,
        errorBuilder: (_, _, _) => Center(child: Padding(padding: const EdgeInsets.all(Gap.page), child: FlowText('사진을 열지 못했어요. 지웠거나 옮긴 사진일 수 있어요.', style: Type.body.copyWith(color: context.c.onFilm)))),
      ),
    );
  }
}

class _Info extends ConsumerWidget {
  const _Info(this.id);
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(assetProvider(id)).value, soft = Type.small.copyWith(color: context.c.inkSoft);
    final tags = ref.watch(photoTagsProvider(id)).value ?? const [], set = ref.watch(tagSetProvider);
    final place = a?.placeId == null ? null : ref.watch(_placeProvider(a!.placeId!)).value;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 88, minWidth: double.infinity),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg),
        child: a == null
            ? null
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FlowText(a.day == null ? '찍은 날을 몰라요' : '${dayLabel(a.day)} ${timeLabel(a)}', style: Type.action),
                if (place != null) FlowText(placeLabel(place), style: Type.body),
                if (tags.isNotEmpty) FlowText([for (final t in set.tags) if (tags.any((x) => x.tag == t.key)) t.label].join(', '), style: soft),
                // 파일 시각은 촬영일이 아니다. 섞어 쓰지 않고 따로 알려 준다.
                if (a.day == null) FlowText('파일이 바뀐 날은 ${dayLabel(dayNumber(DateTime.fromMillisecondsSinceEpoch(a.modifiedAt * 1000)))}이에요', style: soft),
              ]),
      ),
    );
  }
}
