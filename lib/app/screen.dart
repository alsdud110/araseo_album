import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

/// 뒤로 가기와 제목이 있는 안쪽 화면
class Screen extends StatelessWidget {
  const Screen({super.key, required this.title, required this.slivers, this.actions = const [], this.bottom});
  final String title;
  final List<Widget> slivers, actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Row(children: [
              TapIcon(Icons.arrow_back, '뒤로', () => Navigator.of(context).pop()),
              Expanded(child: Semantics(header: true, child: Text(title.keepAll, maxLines: 1, overflow: TextOverflow.ellipsis, style: Type.heading))),
              ...actions,
              const SizedBox(width: Gap.xs),
            ]),
            Expanded(child: CustomScrollView(slivers: [...slivers, SliverToBoxAdapter(child: SizedBox(height: Gap.xxl + MediaQuery.paddingOf(context).bottom))])),
            ?bottom,
          ]),
        ),
      );
}

class TapIcon extends StatelessWidget {
  const TapIcon(this.icon, this.label, this.onTap, {super.key});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(tooltip: label, constraints: const BoxConstraints(minWidth: Gap.touch, minHeight: Gap.touch), icon: Icon(icon), color: context.c.ink, disabledColor: context.c.line, onPressed: onTap);
}

Future<T?> push<T>(BuildContext context, Widget screen) => Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

/// 기다리는 동안은 비워 두고, 실패하면 알린다.
class Failed extends StatelessWidget {
  const Failed({super.key});
  @override
  Widget build(BuildContext context) => const StateView(lines: ['기록을', '읽지 못했어요'], note: '앱을 닫았다가 다시 열어 주세요. 원본 사진은 그대로예요.');
}

/// 목록을 불러오는 동안 남은 화면 가운데에 도는 표시
class LoadingSliver extends StatelessWidget {
  const LoadingSliver({super.key});
  @override
  Widget build(BuildContext context) => const SliverFillRemaining(hasScrollBody: false, child: Center(child: Spinner()));
}
