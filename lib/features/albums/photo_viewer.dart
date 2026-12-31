import 'package:album_design/album_design.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import '../home/photo_thumb.dart';
import 'album_providers.dart';
import 'labels.dart';

final _placeProvider = FutureProvider.autoDispose.family<PlaceRow?, int>((ref, id) => ref.watch(databaseProvider).placeOf(id));

/// 한 장씩 크게 보고 공유한다. 고치거나 지우는 기능은 없다.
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
  bool _zoomed = false, _dragging = false;
  double _drag = 0;

  double get _fade => (1 - _drag / 120).clamp(0.0, 1.0);

  /// 아이폰 사진 앱처럼 아래로 쓸어내리면 닫는다. 조금만 내렸다 놓으면 제자리로 돌아온다.
  void _dragEnd(DragEndDetails d) {
    if (_drag > 120 || (d.primaryVelocity ?? 0) > 800) return Navigator.of(context).pop();
    setState(() {
      _dragging = false;
      _drag = 0;
    });
  }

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
                  Opacity(opacity: _fade, child: Row(children: [
                    TapIcon(Icons.arrow_back, '뒤로', () => Navigator.of(context).pop()),
                    Expanded(child: Text('${comma(_index + 1)} / ${comma(widget.ids.length)}', textAlign: TextAlign.end, style: Type.body.copyWith(color: context.c.inkSoft))),
                    const SizedBox(width: Gap.sm),
                    _Share(widget.ids[_index]),
                    const SizedBox(width: Gap.sm),
                  ])),
                  Expanded(
                    // 크게 키운 동안은 위아래로 밀어 사진을 보는 것이라 닫지 않는다.
                    child: GestureDetector(
                      onVerticalDragStart: _zoomed ? null : (_) => setState(() => _dragging = true),
                      onVerticalDragUpdate: _zoomed ? null : (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, double.infinity)),
                      onVerticalDragEnd: _zoomed ? null : _dragEnd,
                      child: AnimatedContainer(
                        duration: _dragging ? Duration.zero : Motion.of(context, Motion.popup),
                        curve: Curves.easeOut,
                        transform: Matrix4.translationValues(0, _drag, 0),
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
                    ),
                  ),
                  Opacity(opacity: _fade, child: _Info(widget.ids[_index])),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// 원본이 iCloud에만 있으면 받아 오느라 오래 걸릴 수 있어, 창이 뜰 때까지 도는 표시를 보인다.
class _Share extends ConsumerStatefulWidget {
  const _Share(this.id);
  final int id;
  @override
  ConsumerState<_Share> createState() => _ShareState();
}

class _ShareState extends ConsumerState<_Share> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(assetProvider(widget.id)).value;
    if (_busy) return const SizedBox.square(dimension: Gap.touch, child: Center(child: Spinner()));
    return TapIcon(Theme.of(context).platform == TargetPlatform.iOS ? Icons.ios_share : Icons.share_outlined, '공유하기', a?.platformId == null ? null : () => _share(a!));
  }

  Future<void> _share(Asset a) async {
    setState(() => _busy = true);
    try {
      await ref.read(photoLibraryProvider).share(a.volume, a.platformId!);
    } catch (e) {
      if (mounted) showSnack(context, e is ShareFailed && e.cloud ? 'iCloud에서 사진을 받지 못했어요. 인터넷 연결을 확인해 주세요' : '공유하지 못했어요. 다시 눌러 주세요');
    }
    if (mounted) setState(() => _busy = false);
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
    Image picture({bool cloud = false, ImageFrameBuilder? frameBuilder, ImageErrorWidgetBuilder? errorBuilder}) => Image(
          image: ThumbProvider(library, a.volume, a.platformId!, a.modifiedAt, size: 1600, cloud: cloud),
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          semanticLabel: photoLabel(a),
          frameBuilder: frameBuilder,
          errorBuilder: errorBuilder,
        );
    // 기기에 있는 그림을 먼저 보이고, iCloud에서 원본을 받는 동안 가운데에 도는 표시를 둔다. 못 받으면 있는 그림을 그대로 쓴다.
    final local = picture(
      frameBuilder: (_, child, frame, _) => frame == null ? const SizedBox.expand() : child,
      errorBuilder: (_, _, _) => Center(child: Padding(padding: const EdgeInsets.all(Gap.page), child: FlowText('사진을 열지 못했어요. 지웠거나 옮긴 사진일 수 있어요.', style: Type.body.copyWith(color: context.c.onFilm)))),
    );
    return InteractiveViewer(
      transformationController: _view,
      maxScale: 4,
      onInteractionEnd: (_) => widget.onZoom(_view.value.getMaxScaleOnAxis() > 1.01),
      child: picture(
        cloud: true,
        frameBuilder: (_, child, frame, _) => frame == null ? Stack(alignment: Alignment.center, children: [local, const Spinner()]) : child,
        errorBuilder: (_, _, _) => local,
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
                // 파일 시각은 촬영일이 아니다. 섞어 쓰지 않고 따로 알려 준다.
                if (a.day == null) FlowText('파일이 바뀐 날은 ${dayLabel(dayNumber(DateTime.fromMillisecondsSinceEpoch(a.modifiedAt * 1000)))}이에요', style: soft),
              ]),
      ),
    );
  }
}
