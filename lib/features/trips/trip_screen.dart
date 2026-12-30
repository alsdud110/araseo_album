import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/database.dart';
import '../../core/database/trips.dart';
import '../albums/album_providers.dart';
import '../albums/labels.dart';
import '../albums/name_form.dart';
import '../albums/photo_sections.dart';
import '../albums/photo_viewer.dart';
import 'trip_edit_screen.dart';
import 'trip_widgets.dart';

String tripDayLabel(TripDay d, TripInfo t) {
  final full = dayLabel(d.day, year: false), text = t.from ~/ 100 == t.to ~/ 100 ? full.substring(full.indexOf(' ') + 1) : full;
  return d.place.isEmpty ? text : '$text, ${d.place}';
}

Future<void> renameTrip(BuildContext context, WidgetRef ref, TripInfo t) async {
  final name = await showPopup<String>(context, (_) => NameForm(t.named ? t.title : '', lines: const ['뭐라고', '부를까요?'], help: '비우면 자동으로 지은 이름을 써요'));
  if (name == null || !context.mounted) return;
  await applyEdit(context, ref, '이름을 바꿨어요', (db) => db.renameTrip(t.id, name));
}

class TripScreen extends ConsumerWidget {
  const TripScreen(this.id, {super.key});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(tripsProvider), trip = list.value?.where((t) => t.id == id).firstOrNull, data = ref.watch(tripDaysProvider(id)), days = data.value;
    if (list.hasError || data.hasError) return const Screen(title: '여행', slivers: [SliverToBoxAdapter(child: Failed())]);
    if (list.value == null || days == null) return const Screen(title: '여행', slivers: [SliverToBoxAdapter(child: Padding(padding: EdgeInsets.all(Gap.page), child: Align(alignment: Alignment.centerLeft, child: Spinner())))]);
    if (trip == null || days.isEmpty) return const Screen(title: '여행', slivers: [SliverToBoxAdapter(child: StateView(lines: ['이 묶음은', '이제 없어요'], note: '풀었거나, 사진이 바뀌어 다시 묶였어요.'))]);
    final event = trip.kind == TripKind.event, guessed = {for (final d in days) ...d.guessed}, soft = Type.body.copyWith(color: context.c.inkSoft);
    return Screen(
      title: event ? '많이 찍은 날' : '여행',
      actions: [
        if (!event) TapIcon(Icons.edit_outlined, '여행 고치기', () => push<void>(context, TripEditScreen(id))),
        TapIcon(Icons.more_vert, '더 보기', () => _more(context, ref, trip)),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, 0),
          sliver: SliverList.list(children: [
            Semantics(header: true, child: FlowText(trip.title, style: Type.hero)),
            const SizedBox(height: Gap.sm),
            FlowText('${rangeLabel(trip.from, trip.to)}, ${comma(trip.count)}장', style: soft),
          ]),
        ),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(left: Gap.md), child: Align(alignment: Alignment.centerLeft, child: AlbumButton('이렇게 묶은 이유', kind: ButtonKind.quiet, onTap: () => _why(context, trip, days))))),
        if (trip.suggested > 0) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(top: Gap.lg), child: Notice('이 여행에 넣을 만한 사진이 ${comma(trip.suggested)}장 있어요', action: '보기', onAction: () => push<void>(context, _SuggestedScreen(trip))))),
        PhotoSections([for (final d in days) d.section], title: (s) => tripDayLabel(days.firstWhere((d) => d.section == s), trip), guessed: guessed, onHold: (photo) => _photo(context, ref, trip, photo)),
        if (guessed.isNotEmpty) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, 0), child: FlowText('점선 사진에는 위치 정보가 없어요. 앞뒤로 찍은 사진을 보고 넣었어요.', style: Type.small.copyWith(color: context.c.inkSoft)))),
        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, 0), child: FlowText('사진을 길게 누르면 빼거나 옮길 수 있어요.', style: Type.small.copyWith(color: context.c.inkSoft)))),
      ],
    );
  }

  Future<void> _more(BuildContext context, WidgetRef ref, TripInfo t) async {
    final pick = await showSheet<int>(
      context,
      (x) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        _Pick('이름 바꾸기', () => Navigator.of(x).pop(0)),
        _Pick(t.kind == TripKind.event ? '묶음 풀기' : '여행이 아니에요', () => Navigator.of(x).pop(1), note: '묶음만 풀고 사진은 그대로 둬요'),
      ]),
    );
    if (pick == null || !context.mounted) return;
    if (pick == 0) return renameTrip(context, ref, t);
    final nav = Navigator.of(context);
    if (await applyEdit(context, ref, '묶음을 풀었어요', (db) => db.dropTrip(t.id))) nav.pop();
  }

  Future<void> _photo(BuildContext context, WidgetRef ref, TripInfo t, int photo) async {
    final (before, after) = neighbors(ref.read(tripsProvider).value ?? const [], t);
    final pick = await showSheet<int>(
      context,
      (x) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        _Pick(t.kind == TripKind.event ? '이 묶음에서 빼기' : '이 여행에서 빼기', () => Navigator.of(x).pop(-1), note: '사진은 지우지 않아요'),
        if (before != null) _Pick('앞 여행으로 옮기기', () => Navigator.of(x).pop(before.id), note: '${before.title}, ${tripNote(before)}'),
        if (after != null) _Pick('뒤 여행으로 옮기기', () => Navigator.of(x).pop(after.id), note: '${after.title}, ${tripNote(after)}'),
      ]),
    );
    if (pick == null || !context.mounted) return;
    await applyEdit(context, ref, pick < 0 ? '사진을 뺐어요' : '사진을 옮겼어요', (db) => pick < 0 ? db.removeFromTrip(t.id, photo) : db.moveToTrip(t.id, pick, photo));
  }

  void _why(BuildContext context, TripInfo t, List<TripDay> days) {
    final soft = Type.body.copyWith(color: context.c.inkSoft), every = days.length == tripLength(t);
    Widget line(String title, String text) => Padding(
          padding: const EdgeInsets.only(bottom: Gap.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [FlowText(title, style: Type.action), FlowText(text, style: soft)]),
        );
    showSheet<void>(
      context,
      (x) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const FlowText('이렇게 묶은 이유', style: Type.title),
        const SizedBox(height: Gap.lg),
        if (t.kind == TripKind.event)
          line('짧은 동안 많이 찍음', '쉬지 않고 ${comma(t.count)}장을 찍었어요. 무슨 날인지는 사진만 보고 알 수 없어요')
        else ...[
          if (t.km != null) line('집에서 먼 곳', '자주 찍는 동네에서 ${comma(t.km!)}km쯤 떨어져 있어요'),
          if (t.from != t.to) line('이어진 날짜', every ? '${rangeLabel(t.from, t.to)}, 날마다 사진이 있어요' : '${daysWord(tripLength(t))} 가운데 ${daysWord(days.length)} 동안 찍었어요'),
          if (t.guessed > 0) line('짐작한 사진 ${comma(t.guessed)}장', '위치는 없지만 앞뒤 6시간 안에 이 여행의 사진이 있어요'),
        ],
        if (t.guessed > 0)
          AlbumButton('짐작한 사진 보기', kind: ButtonKind.outline, expand: true, onTap: () {
            Navigator.of(x).pop();
            push<void>(context, _PhotosScreen('짐작한 사진', [for (final d in days) for (final id in d.ids) if (d.guessed.contains(id)) id]));
          }),
        if (t.kind == TripKind.trip) ...[
          const SizedBox(height: Gap.sm),
          AlbumButton('여행 고치기', expand: true, onTap: () {
            Navigator.of(x).pop();
            push<void>(context, TripEditScreen(id));
          }),
        ],
      ]),
    );
  }
}

/// 날짜로 바로 앞과 뒤의 여행
(TripInfo?, TripInfo?) neighbors(List<TripInfo> all, TripInfo t) {
  final trips = [for (final x in all) if (x.kind == TripKind.trip && x.id != t.id) x];
  return (trips.where((x) => x.from <= t.from).firstOrNull, trips.where((x) => x.from > t.from).lastOrNull);
}

class _Pick extends StatelessWidget {
  const _Pick(this.text, this.onTap, {this.note});
  final String text;
  final String? note;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: Gap.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [FlowText(text, style: Type.action), if (note != null) FlowText(note!, style: Type.small.copyWith(color: context.c.inkSoft))]),
          ),
        ),
      );
}

class _PhotosScreen extends StatelessWidget {
  const _PhotosScreen(this.title, this.ids, {this.bottom});
  final String title;
  final List<int> ids;
  final Widget? bottom;
  @override
  Widget build(BuildContext context) => Screen(title: title, bottom: bottom, slivers: [
        SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 140, mainAxisSpacing: 2, crossAxisSpacing: 2),
          itemCount: ids.length,
          itemBuilder: (_, i) => PhotoById(ids[i], key: ValueKey(ids[i]), onTap: () => push<void>(context, PhotoViewer(ids: ids, initial: i))),
        ),
      ]);
}

/// 고친 여행에 새 사진을 말없이 넣지 않고 물어본다.
class _SuggestedScreen extends ConsumerWidget {
  const _SuggestedScreen(this.trip);
  final TripInfo trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> answer(bool add) async {
      final nav = Navigator.of(context);
      if (await applyEdit(context, ref, add ? '사진을 넣었어요' : '넣지 않았어요', (db) => db.answerSuggestions(trip.id, add: add))) nav.pop();
    }

    return _PhotosScreen(
      '넣을 만한 사진',
      ref.watch(tripSuggestionsProvider(trip.id)).value ?? const [],
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg + MediaQuery.paddingOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AlbumButton('이 여행에 넣기', expand: true, onTap: () => answer(true)),
          const SizedBox(height: Gap.sm),
          AlbumButton('넣지 않기', kind: ButtonKind.outline, expand: true, onTap: () => answer(false)),
        ]),
      ),
    );
  }
}
