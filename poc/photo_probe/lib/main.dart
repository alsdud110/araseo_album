import 'dart:convert';
import 'dart:ui' show FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/tokens.dart';
import 'ui/line_break.dart';
import 'ui/motion.dart';
import 'ui/text_anim.dart';

const ch = MethodChannel('probe');

void main() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['LINE Seed KR', 'Bricolage Grotesque'], await rootBundle.loadString('assets/fonts/LICENSE.txt'));
  });
  runApp(const ProbeApp());
}

class ProbeApp extends StatelessWidget {
  const ProbeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(title: '사진 측정', debugShowCheckedModeBanner: false, theme: buildTheme(), home: const Probe());
}

/// PART 0.5 측정 화면. 제품 UI가 아니다. 집계값만 보여 주며 사진과 좌표는 표시하지 않는다.
class Probe extends StatefulWidget {
  const Probe({super.key});
  @override
  State<Probe> createState() => _ProbeState();
}

class _ProbeState extends State<Probe> with WidgetsBindingObserver {
  Map<String, dynamic> stats = {}, last = {};
  String? running; // 'sync' | 'analyze'
  int progress = 0, frames = 0, slow = 0;
  bool asked = false, stopping = false;

  String get scope => stats['scope'] as String? ?? 'none';
  int n(String k) => (stats[k] as num?)?.toInt() ?? 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addTimingsCallback(_timings);
    ch.setMethodCallHandler((c) async {
      if (c.method == 'progress' && mounted) setState(() => progress = c.arguments as int);
    });
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WidgetsBinding.instance.removeTimingsCallback(_timings);
    super.dispose();
  }

  void _timings(List<FrameTiming> t) {
    for (final f in t) {
      frames++;
      if (f.totalSpan.inMilliseconds > 32) slow++;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed && running == null) _refresh();
  }

  Future<Map<String, dynamic>?> _call(String m, [Map<String, Object>? a]) async {
    try {
      return (await ch.invokeMapMethod<String, dynamic>(m, a)) ?? {};
    } on PlatformException catch (e) {
      debugPrint('$m 실패 (${e.code})'); // 상세에는 파일 정보가 섞일 수 있어 남기지 않는다
      return null;
    }
  }

  Future<void> _refresh() async {
    final r = await _call('stats');
    if (!mounted || r == null) return;
    setState(() => stats = r);
    if (asked) {
      asked = false;
      showAppSnack(context, switch (scope) { 'full' => '사진을 볼 수 있어요', 'partial' => '고른 사진만 볼 수 있어요', _ => '사진 권한이 꺼져 있어요' });
    }
  }

  Future<void> _ask() async {
    asked = true;
    await _call('request');
  }

  Future<void> _sync() async {
    setState(() => running = 'sync');
    final r = await _call('sync');
    if (!mounted) return;
    setState(() => running = null);
    if (r == null) return showAppSnack(context, '목록을 못 만들었어요. 다시 눌러주세요');
    await _refresh();
    if (!mounted) return;
    final added = (r['added'] as num).toInt(), gone = (r['gone'] as num).toInt();
    showAppSnack(context, added + gone == 0 ? '바뀐 사진이 없어요' : '새 사진 ${comma(added)}장, 사라진 사진 ${comma(gone)}장');
  }

  Future<void> _analyze([int? limit]) async {
    if (n('pending') == 0) return showAppSnack(context, '새로 잴 사진이 없어요');
    setState(() { running = 'analyze'; progress = frames = slow = 0; stopping = false; });
    final r = await _call('analyze', {'n': ?limit});
    if (!mounted) return;
    setState(() {
      running = null;
      if (r != null) last = {...r, 'frames': frames, 'slowFrames': slow};
    });
    if (r == null) return showAppSnack(context, '측정이 멈췄어요. 다시 누르면 이어서 재요');
    await _refresh();
    if (mounted) showAppSnack(context, '${comma((r['n'] as num).toInt())}장을 쟀어요');
  }

  Future<void> _confirmAll() async {
    if (n('pending') == 0) return showAppSnack(context, '새로 잴 사진이 없어요');
    final ok = await showAppPopup<bool>(context, (c) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            FlowText('남은 ${comma(n('pending'))}장을 모두 잴까요?', style: AppText.headline),
            const SizedBox(height: AppSpace.sm),
            const FlowText('사진이 많으면 폰이 뜨거워져요. 화면은 켜 두세요. 중간에 멈춰도 이어서 잴 수 있어요.', style: AppText.body),
            const SizedBox(height: AppSpace.xl),
            Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: [
              InkButton('모두 재기', onTap: () => Navigator.pop(c, true)),
              InkButton('나중에', filled: false, onTap: () => Navigator.pop(c, false)),
            ]),
          ]),
        ));
    if (ok == true && mounted) await _analyze();
  }

  void _raw() {
    final text = const JsonEncoder.withIndent('  ').convert({'summary': stats, 'measure': last});
    showAppSheet<void>(context, (c) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Align(alignment: Alignment.centerLeft, child: MaskReveal('측정값 원본', style: AppText.headline)),
            const SizedBox(height: AppSpace.xs),
            const FlowText('개수와 시간만 있어요. 사진 이름과 위치는 없어요.', style: AppText.body),
            const SizedBox(height: AppSpace.lg),
            InkButton('복사', onTap: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (c.mounted) showAppToast(c, '복사했어요');
            }),
            const SizedBox(height: AppSpace.lg),
            SelectableText(text, style: AppText.caption),
          ]),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final seen = scope != 'none', listed = n('visible') > 0, idle = running == null;
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // 스크롤한 내용이 상태바와 겹치지 않게 막는다
          ColoredBox(color: AppColors.signal, child: SizedBox(height: MediaQuery.paddingOf(context).top)),
          Expanded(child: SingleChildScrollView(padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + AppSpace.xl), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _panel(context),
          StepRow(1, '사진 접근 허용', switch (scope) { 'full' => '모든 사진을 볼 수 있어요', 'partial' => '고른 사진만 보여요. 모두 재려면 다시 눌러주세요', _ => '사진은 폰 밖으로 나가지 않아요' },
              done: scope == 'full', next: !seen, onTap: idle ? _ask : null),
          StepRow(2, '목록 만들기', listed ? '사진이 바뀌었으면 다시 눌러주세요' : '폰에 있는 사진을 세요', done: listed, next: seen && !listed, onTap: idle && seen ? _sync : null),
          StepRow(3, '1,000장 재기', '최근 사진부터 속도를 재요', done: n('visible') > 0 && n('pending') == 0, next: listed && n('pending') > 0, onTap: idle && listed ? () => _analyze(1000) : null),
          if (last.isNotEmpty) _results(),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xl, AppSpace.xl, 0),
            child: Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.sm, children: [
              InkButton('남은 사진 모두 재기', filled: false, onTap: idle && listed ? _confirmAll : null),
              InkButton('원본 값 보기', filled: false, onTap: idle && stats.isNotEmpty ? _raw : null),
            ]),
          ),
        ]))),
        ]),
      ),
    );
  }

  Widget _panel(BuildContext context) {
    final analyzing = running == 'analyze', shown = analyzing ? progress : n('visible');
    final line = analyzing
        ? (stopping ? '저장하고 멈추는 중이에요' : '재는 중이에요. 화면을 켜 두세요')
        : running == 'sync'
            ? '사진을 세고 있어요'
            : scope == 'none'
                ? '먼저 사진 접근을 허용해 주세요'
                : n('visible') == 0
                    ? '이제 사진 목록을 만들어요'
                    : n('pending') == 0
                        ? '모두 쟀어요'
                        : '${comma(n('pending'))}장이 남았어요';
    return Container(
      color: AppColors.signal,
      padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.lg, AppSpace.xl, AppSpace.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const FlowText('사진 측정 · 시험용', style: TextStyle(fontFamily: AppText.family, fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: AppSpace.xxl),
        Semantics(
          label: '${analyzing ? '잰 사진' : '전체 사진'} $shown장',
          excludeSemantics: true,
          child: SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                // 재는 동안에는 숫자만 바꾼다. 움직임을 넣으면 프레임과 속도 측정값이 달라진다.
                analyzing ? Text(comma(shown), style: AppText.display) : CountUpText(value: shown, style: AppText.display),
                const SizedBox(width: AppSpace.sm),
                const Text('장', style: AppText.headline),
              ]),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Row(children: [
          if (running == 'sync') const Padding(padding: EdgeInsets.only(right: AppSpace.sm), child: LinearSpinner()),
          Expanded(child: Semantics(liveRegion: !analyzing, child: FlowText(line, style: AppText.headline))),
        ]),
        if (analyzing) ...[
          const SizedBox(height: AppSpace.lg),
          InkButton('멈추기', onTap: stopping ? null : () { setState(() => stopping = true); _call('stop'); }),
        ],
      ]),
    );
  }

  Widget _results() {
    double d(String k) => (last[k] as num?)?.toDouble() ?? 0;
    final count = d('n');
    const heat = ['정상', '조금 따뜻함', '따뜻함', '뜨거움', '매우 뜨거움', '위험', '종료 직전'];
    final rows = <(String, String)>[
      ('잰 사진', '${comma(count.round())}장'),
      ('한 장당 평균 (${d('workers').round()}장씩 동시에)', count == 0 ? '없음' : '${(d('ms') / count).toStringAsFixed(1)} ms'),
      ('작은 사진 읽기', '${d('decodeP50').toStringAsFixed(1)} ms · 느릴 때 ${d('decodeP95').toStringAsFixed(1)} ms'),
      ('촬영 정보 읽기', '${d('exifP50').toStringAsFixed(1)} ms · 느릴 때 ${d('exifP95').toStringAsFixed(1)} ms'),
      ('위치 정보', last['location'] == true ? '읽음' : '권한이 없어 못 읽음'),
      ('가장 많이 쓴 메모리', '${d('peakPssMB').round()} MB'),
      ('폰 온도', heat[d('thermal').round().clamp(0, 6)]),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xxl, AppSpace.xl, 0),
      child: LineStagger(key: ValueKey(last), children: [
        const Text('이번 측정', style: AppText.headline),
        const SizedBox(height: AppSpace.sm),
        for (final (k, v) in rows)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
            child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AppSpace.lg, children: [
              FlowText(k, style: AppText.body),
              FlowText(v, style: AppText.body.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700)),
            ]),
          ),
      ]),
    );
  }
}

/// 번호가 붙은 순서 한 줄. 지금 할 차례만 진하게 칠한다.
class StepRow extends StatelessWidget {
  const StepRow(this.no, this.title, this.note, {super.key, required this.done, required this.next, this.onTap});
  final int no;
  final String title, note;
  final bool done, next;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = next ? AppColors.card : onTap == null ? AppColors.inkFaint : AppColors.ink;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: next ? AppColors.ink : AppColors.paper,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 80),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.lg),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
            child: Row(children: [
              ConstrainedBox(constraints: const BoxConstraints(minWidth: AppSpace.xxl), child: Text('$no', style: AppText.step.copyWith(color: next ? AppColors.signal : fg))),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FlowText(title, style: AppText.action.copyWith(color: fg)),
                  FlowText(note, style: AppText.body.copyWith(color: next ? AppColors.line : AppColors.inkFaint)),
                ]),
              ),
              if (done) Icon(Icons.check, color: fg, semanticLabel: '끝남'),
            ]),
          ),
        ),
      ),
    );
  }
}

class InkButton extends StatelessWidget {
  const InkButton(this.text, {super.key, this.onTap, this.filled = true});
  final String text;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    return Semantics(
      button: true,
      enabled: !off,
      child: Material(
        color: filled ? AppColors.ink : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: BorderSide(color: off ? AppColors.line : AppColors.ink)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpace.xxxl),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
              child: FitLine(text, alignment: Alignment.center, style: AppText.action.copyWith(color: filled ? AppColors.card : off ? AppColors.inkFaint : AppColors.ink)),
            ),
          ),
        ),
      ),
    );
  }
}
