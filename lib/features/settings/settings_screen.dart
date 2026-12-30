import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';
import '../../core/database/database.dart';
import '../../services/analysis_queue/organizer.dart';
import '../../services/photo_library/photo_library.dart';
import 'model_screen.dart';
import 'sources_screen.dart';

/// 지금 실제로 동작하는 항목만 둔다. 처리방침과 저장 공간은 해당 PART에서 더한다.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(organizerProvider), organizer = ref.read(organizerProvider.notifier), n = ref.watch(countsProvider).value ?? const Counts();
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.only(bottom: Gap.xxl), children: [
          Row(children: [
            IconButton(tooltip: '뒤로', constraints: const BoxConstraints(minWidth: Gap.touch, minHeight: Gap.touch), icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
            const Expanded(child: FlowText('설정', style: Type.heading)),
          ]),
          const SectionTitle('사진 살펴보기'),
          LineRow(s.paused ? '이어 보기' : '잠시 멈춤', note: '${comma(n.pending)}장 남았어요', onTap: () => organizer.setPaused(!s.paused)),
          if (n.failed > 0) LineRow('읽지 못한 사진 다시 보기', note: '${comma(n.failed)}장', onTap: organizer.retryFailed),
          LineRow('처음부터 다시 보기', note: '날짜, 장소, 내용을 다시 알아봐요. 직접 고친 태그는 그대로예요', onTap: () => _confirm(context, ['처음부터', '다시 볼까요?'], '사진이 많으면 오래 걸려요.', '다시 보기', '처음부터 다시 봐요', organizer.reanalyze)),
          const SectionTitle('개인정보'),
          LineRow('사진 접근', note: switch (s.access.scope) { AccessScope.full => '모든 사진', AccessScope.partial => '고른 사진만', AccessScope.none => '꺼짐' }, onTap: organizer.openSettings),
          LineRow('분석 기록 지우기', note: '원본 사진은 지워지지 않아요', onTap: () => _confirm(context, ['분석 기록을', '모두 지울까요?'], '날짜, 장소, 내용 기록과 직접 고친 태그가 사라지고 첫 화면으로 돌아가요. 원본 사진은 그대로예요.', '지우기', '기록을 지웠어요', organizer.wipe, leave: true)),
          const SectionTitle('앱'),
          LineRow('사진 내용을 알아보는 방법', onTap: () => push<void>(context, const ModelScreen())),
          LineRow('지도 자료 출처', onTap: () => push<void>(context, const SourcesScreen())),
          LineRow('오픈소스 라이선스', onTap: () => showLicensePage(context: context, applicationName: '알아서앨범')),
        ]),
      ),
    );
  }

  Future<void> _confirm(BuildContext context, List<String> title, String note, String yes, String done, Future<void> Function() run, {bool leave = false}) async {
    final ok = await showPopup<bool>(
      context,
      (x) => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        BrokenText(title, style: Type.title),
        const SizedBox(height: Gap.md),
        FlowText(note, style: Type.body.copyWith(color: x.c.inkSoft)),
        const SizedBox(height: Gap.xl),
        AlbumButton(yes, expand: true, onTap: () => Navigator.of(x).pop(true)),
        const SizedBox(height: Gap.sm),
        AlbumButton('그만두기', kind: ButtonKind.outline, expand: true, onTap: () => Navigator.of(x).pop(false)),
      ]),
    );
    if (ok != true || !context.mounted) return;
    try {
      await run();
      if (!context.mounted) return;
      showSnack(context, done);
      if (leave) Navigator.of(context).pop();
    } catch (_) {
      if (context.mounted) showSnack(context, '다 끝내지 못했어요. 다시 눌러 주세요');
    }
  }
}
