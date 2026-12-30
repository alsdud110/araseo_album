import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

import 'mock.dart';

void _() {}

const nav = [NavItem('홈', Icons.home_outlined), NavItem('앨범', Icons.photo_library_outlined), NavItem('찾기', Icons.search), NavItem('정리', Icons.filter_none)];

class Shell extends StatelessWidget {
  const Shell({super.key, required this.children, this.tab, this.back, this.right, this.bottom});
  final List<Widget> children;
  final int? tab;
  final String? back;
  final Widget? right, bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            if (back != null || right != null)
              Padding(
                padding: EdgeInsets.fromLTRB(back == null ? Gap.page : Gap.xs, 0, Gap.xs, 0),
                child: Row(children: [
                  if (back != null) IconButton(tooltip: '뒤로', constraints: const BoxConstraints(minWidth: Gap.touch, minHeight: Gap.touch), onPressed: _, icon: const Icon(Icons.arrow_back)),
                  Expanded(child: Text(back ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.action)),
                  ?right,
                ]),
              ),
            Expanded(child: SingleChildScrollView(padding: const EdgeInsets.only(bottom: Gap.xxl), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children))),
            ?bottom,
          ]),
        ),
        bottomNavigationBar: tab == null ? null : AlbumNav(items: nav, index: tab!, onTap: (_) {}),
      );
}

Widget _pad(Widget w, [double top = 0]) => Padding(padding: EdgeInsets.fromLTRB(Gap.page, top, Gap.page, 0), child: w);
Widget _icon(IconData i, String tip) => IconButton(tooltip: tip, constraints: const BoxConstraints(minWidth: Gap.touch, minHeight: Gap.touch), onPressed: _, icon: Icon(i));
Widget _thumb(Scene s, int seed) => SizedBox.square(dimension: 56, child: FakePhoto(s, seed));

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});
  @override
  Widget build(BuildContext context) => Shell(
        bottom: Padding(
          padding: EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg + MediaQuery.paddingOf(context).bottom),
          child: const AlbumButton('사진 접근 허용하기', expand: true, onTap: _),
        ),
        children: [
          const SizedBox(height: Gap.xxxl),
          FilmStrip(cells: cells(day1, 1), marks: const ['10.3', '10.3', '10.3', '10.3']),
          const SizedBox(height: 2),
          FilmStrip(cells: cells(day2, 5), marks: const ['10.4', '10.4', '10.4', '10.4']),
          const SizedBox(height: Gap.xxl),
          _pad(const BrokenText(['찍기만 하세요.', '정리는 알아서.'], style: Type.hero)),
          const SizedBox(height: Gap.lg),
          _pad(FlowText('날짜와 장소를 보고 여행별로 묶어요. 사진은 이 폰 안에서만 살펴보고, 원본은 건드리지 않아요.', style: Type.body.copyWith(color: context.c.inkSoft))),
        ],
      );
}

class Home extends StatelessWidget {
  const Home({super.key, this.partial = false});
  final bool partial;
  @override
  Widget build(BuildContext context) => Shell(
        tab: 0,
        right: _icon(Icons.settings_outlined, '설정'),
        children: [
          if (partial) const Padding(padding: EdgeInsets.only(bottom: Gap.xl), child: Notice('고른 사진 320장만 보고 있어요', action: '더 고르기', onAction: _)),
          _pad(
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FlowText('새로 묶은 여행', style: Type.small.copyWith(color: context.c.inkSoft)),
              const SizedBox(height: Gap.sm),
              Transform.translate(offset: const Offset(-Gap.md, 0), child: const WaxCircle(child: FlowText('제주 여행', style: Type.hero))),
              const SizedBox(height: Gap.sm),
              const FlowText('10월 3일 토요일부터 사흘, 214장', style: Type.body),
              const SizedBox(height: Gap.lg),
            ]),
          ),
          FilmStrip(cells: cells(day1, 1), marks: const ['10.3', '10.3', '10.3', '10.3']),
          const SizedBox(height: 2),
          FilmStrip(cells: cells(day2, 5), marks: const ['10.4', '10.4', '10.4', '10.4']),
          const SizedBox(height: Gap.md),
          AnalysisBar(done: partial ? 320 : 31940, total: partial ? 320 : 48213, paused: false, onToggle: _),
          const SectionTitle('지난 여행', action: '모두 보기', onAction: _),
          LineRow('푸꾸옥 여행', note: '2026년 5월, 닷새', value: '388', leading: _thumb(Scene.sunset, 3), onTap: _),
          LineRow('강릉 나들이', note: '2026년 4월, 하루', value: '61', leading: _thumb(Scene.sea, 9), onTap: _),
          const SectionTitle('최근 사진'),
          PhotoGrid(cells: [...cells(day3, 20), ...cells(const [Scene.room, Scene.meal, Scene.street, Scene.night], 30)]),
          const SectionTitle('살펴볼 사진'),
          const LineRow('작년 오늘', value: '12', onTap: _),
          const LineRow('내용별 앨범', note: '음식, 바다, 문서 외 9개', value: '12', onTap: _),
          const LineRow('비슷한 사진', note: '묶음 수', value: '83', onTap: _),
          const LineRow('날짜나 장소를 모르는 사진', value: '1,204', onTap: _),
        ],
      );
}

class TripDetail extends StatelessWidget {
  const TripDetail({super.key});
  @override
  Widget build(BuildContext context) => Shell(
        back: '여행',
        right: Row(children: [_icon(Icons.edit_outlined, '여행 고치기'), _icon(Icons.more_vert, '더 보기')]),
        children: [
          _pad(const FlowText('제주 여행', style: Type.hero), Gap.sm),
          _pad(FlowText('2026년 10월 3일 – 5일, 214장', style: Type.body.copyWith(color: context.c.inkSoft)), Gap.xs),
          const Padding(padding: EdgeInsets.only(left: Gap.md, top: Gap.xs), child: Align(alignment: Alignment.centerLeft, child: AlbumButton('이렇게 묶은 이유', kind: ButtonKind.quiet, onTap: _))),
          const SectionTitle('3일 토요일, 제주시'),
          PhotoGrid(columns: 3, cells: [ph(Scene.sea, 1), ph(Scene.field, 2), ph(Scene.meal, 3, state: PhotoState.estimated), ph(Scene.sunset, 4), ph(Scene.street, 5), ph(Scene.night, 6)]),
          _pad(FlowText('점선 사진에는 위치 정보가 없어요. 앞뒤로 찍은 사진을 보고 넣었어요.', style: Type.small.copyWith(color: context.c.inkSoft)), Gap.sm),
          const SectionTitle('4일 일요일, 서귀포시'),
          PhotoGrid(columns: 3, cells: [ph(Scene.hill, 7), ph(Scene.hill, 8), ph(Scene.sea, 9), ph(Scene.meal, 10, state: PhotoState.waiting), ph(Scene.field, 11), ph(Scene.sunset, 12)]),
        ],
      );
}

class ReasonSheet extends StatelessWidget {
  const ReasonSheet({super.key});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const FlowText('이렇게 묶은 이유', style: Type.title),
        const SizedBox(height: Gap.lg),
        for (final (a, b) in const [('집에서 먼 곳', '자주 찍는 동네에서 450km 떨어져 있어요'), ('이어진 날짜', '10월 3일부터 5일까지 날마다 사진이 있어요'), ('짐작한 사진 37장', '위치는 없지만 앞뒤 6시간 안에 제주 사진이 있어요')])
          Padding(padding: const EdgeInsets.only(bottom: Gap.lg), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [FlowText(a, style: Type.action), FlowText(b, style: Type.body.copyWith(color: context.c.inkSoft))])),
        const Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [AlbumButton('짐작한 사진 보기', kind: ButtonKind.outline, onTap: _), AlbumButton('여행 고치기', onTap: _)]),
      ]);
}

/// 핵심 화면: 날짜 사이를 눌러 나누고, 앞뒤 여행과 합친다.
class TripEdit extends StatelessWidget {
  const TripEdit({super.key});
  @override
  Widget build(BuildContext context) {
    Widget day(String t, String n, List<Scene> s, int seed, String mark) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.sm), child: Row(children: [Expanded(child: FlowText(t, style: Type.action)), Text(n, style: Type.number)])),
          FilmStrip(height: 72, cells: cells(s, seed), marks: [mark, mark, mark, mark]),
        ]);
    Widget cut(String t, {bool on = false}) => Semantics(
          button: true,
          child: InkWell(
            onTap: _,
            child: Container(
              constraints: const BoxConstraints(minHeight: Gap.touch),
              padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.sm),
              child: Row(children: [
                Icon(on ? Icons.content_cut : Icons.add, size: 20, color: on ? context.c.wax : context.c.inkSoft),
                const SizedBox(width: Gap.sm),
                Expanded(child: FlowText(t, style: Type.body.copyWith(color: on ? context.c.wax : context.c.inkSoft, fontWeight: on ? FontWeight.w700 : null))),
              ]),
            ),
          ),
        );
    return Shell(
      back: '여행 고치기',
      bottom: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: context.c.line))),
        padding: EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg + MediaQuery.paddingOf(context).bottom),
        child: const AlbumButton('두 여행으로 저장', expand: true, onTap: _),
      ),
      children: [
        LineRow('제주 여행', note: '이름', trailing: const Icon(Icons.edit_outlined), onTap: _),
        cut('앞 여행과 합치기'),
        day('3일 토요일, 제주시', '96', day1, 1, '10.3'),
        cut('여기서 나누기'),
        day('4일 일요일, 서귀포시', '81', day2, 5, '10.4'),
        cut('여기서 나눴어요. 다시 누르면 붙어요', on: true),
        day('5일 월요일, 제주시', '37', day3, 20, '10.5'),
        cut('뒤 여행과 합치기'),
        _pad(FlowText('고친 내용은 다시 분석해도 바뀌지 않아요. 원본 사진은 그대로예요.', style: Type.small.copyWith(color: context.c.inkSoft)), Gap.md),
      ],
    );
  }
}

class Albums extends StatelessWidget {
  const Albums({super.key});
  @override
  Widget build(BuildContext context) => Shell(tab: 1, children: [
        _pad(const FlowText('앨범', style: Type.hero), Gap.lg),
        const SectionTitle('여행', action: '모두 보기', onAction: _),
        LineRow('제주 여행', note: '2026년 10월', value: '214', leading: _thumb(Scene.sea, 1), onTap: _),
        LineRow('푸꾸옥 여행', note: '2026년 5월', value: '388', leading: _thumb(Scene.sunset, 3), onTap: _),
        const SectionTitle('날짜', action: '달력', onAction: _),
        const LineRow('2026년', value: '9,120', onTap: _),
        const LineRow('2025년', value: '11,408', onTap: _),
        const SectionTitle('장소', action: '모두 보기', onAction: _),
        LineRow('대한민국', note: '서울, 제주, 강원 외 9곳', value: '40,377', leading: _thumb(Scene.street, 2), onTap: _),
        LineRow('베트남', note: '끼엔장성', value: '388', leading: _thumb(Scene.sunset, 3), onTap: _),
        const SectionTitle('내용', action: '모두 보기', onAction: _),
        LineRow('음식', value: '3,190', leading: _thumb(Scene.meal, 4), onTap: _),
        LineRow('스크린샷', value: '6,022', leading: _thumb(Scene.room, 4), onTap: _),
      ]);
}

class Find extends StatelessWidget {
  const Find({super.key});
  @override
  Widget build(BuildContext context) {
    Widget group(String t, List<(String, bool)> x) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionTitle(t),
          _pad(Wrap(spacing: Gap.sm, runSpacing: Gap.sm, children: [for (final (a, b) in x) Choice(a, selected: b, onTap: _)])),
        ]);
    return Shell(tab: 2, children: [
      _pad(const FlowText('찾기', style: Type.hero), Gap.lg),
      group('언제', const [('지난달', false), ('2026년', true), ('2025년', false), ('날짜 고르기', false)]),
      group('어디서', const [('제주', true), ('서울', false), ('베트남', false), ('더 보기', false)]),
      group('무엇을', const [('음식', true), ('동물', false), ('문서', false), ('스크린샷', false)]),
      const SectionTitle('2026년 제주 음식 사진', action: '조건 비우기', onAction: _),
      PhotoGrid(cells: [for (var i = 0; i < 8; i++) ph(Scene.meal, i, state: i == 5 ? PhotoState.estimated : PhotoState.normal)]),
    ]);
  }
}

class Tidy extends StatelessWidget {
  const Tidy({super.key});
  @override
  Widget build(BuildContext context) {
    Widget set(String t, String note, Scene s, int n) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(t, action: '펼치기', onAction: _),
          _pad(FlowText(note, style: Type.small.copyWith(color: context.c.inkSoft))),
          const SizedBox(height: Gap.sm),
          FilmStrip(cells: [for (var i = 0; i < 4; i++) ph(s, n, selected: i == 1)], marks: const ['1', '2', '3', '4']),
        ]);
    return Shell(tab: 3, children: [
      _pad(const FlowText('정리', style: Type.hero), Gap.lg),
      _pad(FlowText('닮은 사진을 묶어만 둬요. 사진을 지우지는 않아요.', style: Type.body.copyWith(color: context.c.inkSoft)), Gap.xs),
      set('10월 4일, 4장', '몇 초 사이에 찍은 사진이에요. 2번이 가장 또렷해요.', Scene.hill, 8),
      set('5월 12일, 4장', '같은 사진의 크기만 다른 복사본이에요.', Scene.sunset, 3),
      const SectionTitle('모아 보기'),
      const LineRow('오래된 스크린샷', note: '1년 넘은 것', value: '2,871', onTap: _),
      const LineRow('날짜를 모르는 사진', value: '340', onTap: _),
      const LineRow('장소를 모르는 사진', value: '864', onTap: _),
    ]);
  }
}

class Settings extends StatelessWidget {
  const Settings({super.key});
  @override
  Widget build(BuildContext context) => Shell(back: '설정', children: [
        const SectionTitle('사진 살펴보기'),
        LineRow('새 사진 자동으로 묶기', note: '앱을 열면 새 사진부터 봐요', trailing: Switch(value: true, onChanged: (_) {}, activeTrackColor: context.c.ink, activeThumbColor: context.c.paper)),
        const LineRow('잠시 멈춤', note: '16,273장 남았어요', onTap: _),
        const LineRow('처음부터 다시 보기', note: '직접 고친 여행은 그대로 둬요', onTap: _),
        const SectionTitle('개인정보'),
        const LineRow('사진 접근', note: '모든 사진', onTap: _),
        const LineRow('분석 기록 지우기', note: '원본 사진은 지워지지 않아요', onTap: _),
        const LineRow('개인정보 처리방침', onTap: _),
        const SectionTitle('앱'),
        const LineRow('쓰는 저장 공간', note: '분석 기록과 작은 사진', onTap: _),
        const LineRow('오픈소스와 지도 자료 출처', onTap: _),
        const LineRow('버전', note: '예시'),
      ]);
}

class NoAccess extends StatelessWidget {
  const NoAccess({super.key});
  @override
  Widget build(BuildContext context) => const Shell(tab: 0, children: [StateView(lines: ['사진을', '볼 수 없어요'], note: '사진 접근이 꺼져 있어요. 설정에서 켜면 하던 데부터 이어서 봐요.', action: '설정 열기', onAction: _)]);
}

class NoTrip extends StatelessWidget {
  const NoTrip({super.key});
  @override
  Widget build(BuildContext context) => const Shell(back: '여행', children: [StateView(lines: ['아직 묶은', '여행이 없어요'], note: '집에서 먼 곳에서 찍은 사진이 모이면 여기에 생겨요. 직접 만들 수도 있어요.', action: '여행 만들기', onAction: _)]);
}

const screens = <String, Widget>{
  '01_onboarding': Onboarding(), '02_home': Home(), '03_trip': TripDetail(), '05_trip_edit': TripEdit(), '06_albums': Albums(),
  '07_find': Find(), '08_tidy': Tidy(), '09_settings': Settings(), '10_no_access': NoAccess(), '11_no_trip': NoTrip(), '12_home_partial': Home(partial: true),
};
