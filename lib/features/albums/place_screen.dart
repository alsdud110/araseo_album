import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/albums.dart';
import '../../services/analysis_queue/organizer.dart';
import 'album_providers.dart';
import 'labels.dart';
import 'map_screen.dart';
import 'photo_sections.dart';
import 'spots.dart';

/// 나라 → 지역 → 도시 → 찍은 자리. 아래 단계가 하나도 없으면 바로 찍은 자리를 보여 준다.
class PlaceScreen extends ConsumerWidget {
  const PlaceScreen({super.key, required this.country, required this.title, this.region, this.district});
  final String country, title;
  final String? region, district;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = AlbumFilter(country: country, region: region, district: district), total = ref.watch(countProvider(filter)).value ?? 0;
    final groups = district != null ? const <AlbumGroup>[] : ref.watch(placesProvider((country, region))).value;
    final leaf = groups != null && (groups.isEmpty || groups.length == 1 && groups.first.key == '');
    final spots = leaf ? ref.watch(spotsProvider(filter)).value ?? const <Spot>[] : const <Spot>[];
    return Screen(title: title, actions: [if (region == null) TapIcon(Icons.map_outlined, '지도', () => push<void>(context, MapScreen(country: country, title: title)))], slivers: [
      SliverToBoxAdapter(child: LineRow('사진 모두 보기', value: comma(total), onTap: () => push<void>(context, PhotoListScreen(title: title, filter: filter)))),
      if (!leaf) ...[
        SliverToBoxAdapter(child: SectionTitle(region == null ? '지역' : '도시')),
        SliverList.builder(
          itemCount: groups?.length ?? 0,
          itemBuilder: (_, i) {
            final g = groups![i], key = g.key as String, label = region == null ? regionLabel(key) : districtLabel(country, key);
            return LineRow(label, value: comma(g.count), leading: Cover(g.cover), onTap: () => push<void>(context, PlaceScreen(country: country, title: label, region: region ?? key, district: region == null ? null : key)));
          },
        ),
      ] else if (spots.isNotEmpty) ...[
        const SliverToBoxAdapter(child: SectionTitle('사진 찍은 자리')),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('가까이에서 찍은 사진끼리 모았어요. 가게나 건물 이름은 알 수 없어서, 직접 이름을 붙일 수 있어요.', style: Type.small.copyWith(color: context.c.inkSoft)))),
        SliverList.builder(itemCount: spots.length, itemBuilder: (_, i) => LineRow(spots[i].name ?? '이름 없는 곳', note: visitLabel(spots[i].firstDay, spots[i].lastDay), value: comma(spots[i].count), leading: Cover(spots[i].cover), onTap: () => push<void>(context, _SpotScreen(spots[i], title)))),
      ],
    ]);
  }
}

class _SpotScreen extends ConsumerStatefulWidget {
  const _SpotScreen(this.spot, this.where);
  final Spot spot;
  final String where;
  @override
  ConsumerState<_SpotScreen> createState() => _SpotScreenState();
}

class _SpotScreenState extends ConsumerState<_SpotScreen> {
  late String? _name = widget.spot.name;
  late List<int> _old = widget.spot.nameIds;

  Future<void> _rename() async {
    final name = await showPopup<String>(context, (_) => _NameForm(_name ?? ''));
    if (name == null || !mounted) return;
    try {
      final db = ref.read(databaseProvider);
      await db.nameSpot(widget.spot.latitude, widget.spot.longitude, name, _old);
      _old = Spot(widget.spot.cells, await db.select(db.spotNames).get()).nameIds;
      if (!mounted) return;
      setState(() => _name = name.trim().isEmpty ? null : name.trim());
      showSnack(context, _name == null ? '이름을 지웠어요' : '이름을 붙였어요');
    } catch (_) {
      if (mounted) showSnack(context, '이름을 저장하지 못했어요. 다시 눌러 주세요');
    }
  }

  @override
  Widget build(BuildContext context) => PhotoListScreen(title: _name ?? '이름 없는 곳', note: widget.where, filter: AlbumFilter(cells: widget.spot.key), actions: [TapIcon(Icons.edit_outlined, '이름 붙이기', _rename)]);
}

class _NameForm extends StatefulWidget {
  const _NameForm(this.initial);
  final String initial;
  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const BrokenText(['여기를 뭐라고', '부를까요?'], style: Type.title),
        const SizedBox(height: Gap.lg),
        TextField(controller: _text, autofocus: true, maxLength: 20, style: Type.body.copyWith(color: context.c.ink), cursorColor: context.c.ink, textInputAction: TextInputAction.done, onSubmitted: (v) => Navigator.of(context).pop(v), decoration: InputDecoration(labelText: '이름', helperText: '비우면 붙인 이름을 지워요', helperMaxLines: 3, helperStyle: Type.small, counterText: '', enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.c.line)), focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: context.c.ink, width: 2)))),
        const SizedBox(height: Gap.lg),
        AlbumButton('저장', expand: true, onTap: () => Navigator.of(context).pop(_text.text)),
        const SizedBox(height: Gap.sm),
        AlbumButton('그만두기', kind: ButtonKind.outline, expand: true, onTap: () => Navigator.of(context).pop()),
      ]);
}
