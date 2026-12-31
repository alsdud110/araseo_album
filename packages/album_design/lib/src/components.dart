import 'package:material_ui/material_ui.dart';

import 'line_break.dart';
import 'tokens.dart';

enum ButtonKind { primary, outline, quiet }

class AlbumButton extends StatelessWidget {
  const AlbumButton(this.text, {super.key, required this.onTap, this.kind = ButtonKind.primary, this.expand = false});
  final String text;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.c, off = onTap == null, solid = kind == ButtonKind.primary;
    final fg = off ? c.inkSoft : solid ? c.paper : c.ink;
    return Semantics(
      button: true,
      enabled: !off,
      child: Material(
        color: solid ? (off ? c.line : c.ink) : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.control), side: kind == ButtonKind.outline ? BorderSide(color: off ? c.line : c.ink) : BorderSide.none),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: expand ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: Gap.touch, minWidth: Gap.touch),
            padding: EdgeInsets.symmetric(horizontal: kind == ButtonKind.quiet ? Gap.sm : Gap.lg, vertical: Gap.md),
            child: FitLine(text, alignment: Alignment.center, style: Type.action.copyWith(color: fg, decoration: kind == ButtonKind.quiet ? TextDecoration.underline : null, decorationColor: fg)),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxl, Gap.md, Gap.sm),
        child: Row(children: [
          Expanded(child: Semantics(header: true, child: FlowText(text, style: Type.heading))),
          if (action != null) AlbumButton(action!, kind: ButtonKind.quiet, onTap: onAction),
        ]),
      );
}

/// 가는 선으로 나눈 목록 한 줄. 카드 대신 쓴다.
class LineRow extends StatelessWidget {
  const LineRow(this.title, {super.key, this.note, this.value, this.leading, this.trailing, this.onTap});
  final String title;
  final String? note;

  /// 오른쪽 숫자. 숫자와 쉼표만 넣는다.
  final String? value;
  final Widget? leading, trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            margin: const EdgeInsets.symmetric(horizontal: Gap.page),
            padding: const EdgeInsets.symmetric(vertical: Gap.md),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
            child: Row(children: [
              if (leading != null) Padding(padding: const EdgeInsets.only(right: Gap.md), child: leading),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FlowText(title, style: Type.action, maxLines: 2),
                  if (note != null) FlowText(note!, style: Type.small.copyWith(color: c.inkSoft)),
                ]),
              ),
              if (value != null) Padding(padding: const EdgeInsets.only(left: Gap.md), child: Text(value!, style: Type.number)),
              if (trailing != null) Padding(padding: const EdgeInsets.only(left: Gap.md), child: trailing),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 분석 진행. 화면을 막지 않고 한 자리에 머문다.
class AnalysisBar extends StatelessWidget {
  const AnalysisBar({super.key, required this.done, required this.total, required this.paused, required this.onToggle, this.text, this.note});
  final int done, total;

  /// 장수 대신 보일 말과, 막대 아래의 작은 설명
  final String? text, note;
  final bool paused;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.c, v = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    if (done >= total) return Padding(padding: const EdgeInsets.symmetric(horizontal: Gap.page), child: FlowText('사진 ${comma(total)}장을 모두 봤어요', style: Type.body));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: FlowText(text ?? '${comma(total)}장 중 ${comma(done)}장 봤어요', style: Type.body)),
          Transform.translate(offset: const Offset(Gap.sm, 0), child: AlbumButton(paused ? '이어 보기' : '잠시 멈춤', kind: ButtonKind.quiet, onTap: onToggle)),
        ]),
        Semantics(label: '분석 진행', value: '${(v * 100).floor()}%', child: SizedBox(height: 4, child: Stack(children: [ColoredBox(color: c.line, child: const SizedBox.expand()), FractionallySizedBox(widthFactor: v, child: ColoredBox(color: paused ? c.inkSoft : c.wax, child: const SizedBox.expand()))]))),
        if (note != null) Padding(padding: const EdgeInsets.only(top: Gap.sm), child: FlowText(note!, style: Type.small.copyWith(color: c.inkSoft))),
      ]),
    );
  }
}

/// 조건 고르기. 고른 것은 색과 함께 체크 표시로 알린다.
class Choice extends StatelessWidget {
  const Choice(this.text, {super.key, required this.selected, required this.onTap});
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c, fg = selected ? c.paper : c.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.ink : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Corner.control), side: BorderSide(color: selected ? c.ink : c.line)),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Gap.touch, minWidth: Gap.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: Gap.sm),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (selected) Padding(padding: const EdgeInsets.only(right: Gap.xs), child: Icon(Icons.check, size: 18, color: fg)),
                Flexible(child: FlowText(text, style: Type.body.copyWith(color: fg))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// 빈 화면, 권한 없음, 실패를 한 모양으로. 무슨 일인지와 다음 행동을 함께 준다.
class StateView extends StatelessWidget {
  const StateView({super.key, required this.lines, required this.note, this.action, this.onAction});
  final List<String> lines;
  final String note;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.xxxl),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          BrokenText(lines, style: Type.title),
          const SizedBox(height: Gap.md),
          FlowText(note, style: Type.body.copyWith(color: context.c.inkSoft)),
          if (action != null) Padding(padding: const EdgeInsets.only(top: Gap.xl), child: AlbumButton(action!, onTap: onAction)),
        ]),
      );
}

/// 화면 위에 붙는 한 줄 알림. 예: 일부 사진만 허용한 상태.
class Notice extends StatelessWidget {
  const Notice(this.text, {super.key, required this.action, required this.onAction});
  final String text, action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: context.c.line))),
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.md, Gap.sm),
        child: Row(children: [Expanded(child: FlowText(text, style: Type.body)), const SizedBox(width: Gap.sm), AlbumButton(action, kind: ButtonKind.quiet, onTap: onAction)]),
      );
}

class NavItem {
  const NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// 하단 탭. 현재 위치는 위쪽 색연필 선, 굵은 글자로 알린다.
class AlbumNav extends StatelessWidget {
  const AlbumNav({super.key, required this.items, required this.index, required this.onTap});
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: c.paper,
      child: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Row(children: [
          for (final (i, x) in items.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: InkWell(
                  onTap: () => onTap(i),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(height: 3, width: 32, color: i == index ? c.wax : Colors.transparent),
                    Padding(
                      padding: const EdgeInsets.only(top: Gap.sm, bottom: Gap.sm),
                      child: Column(children: [
                        Icon(x.icon, color: i == index ? c.ink : c.inkSoft),
                        const SizedBox(height: 2),
                        Text(x.label, maxLines: 1, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3), style: Type.small.copyWith(color: i == index ? c.ink : c.inkSoft, fontWeight: i == index ? FontWeight.w700 : null)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
