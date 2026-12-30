import 'package:album_design/album_design.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/analysis_queue/organizer.dart';

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});
  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  bool _asking = false;

  Future<void> _ask() async {
    setState(() => _asking = true);
    try {
      await ref.read(organizerProvider.notifier).requestAccess();
    } catch (_) {
      if (mounted) showSnack(context, '권한 창을 열지 못했어요. 다시 눌러 주세요');
    } finally {
      if (mounted) setState(() => _asking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xxxl * 2, Gap.page, Gap.xl),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const BrokenText(['찍기만 하세요.', '정리는 알아서.'], style: Type.hero),
                  const SizedBox(height: Gap.lg),
                  FlowText('날짜와 장소를 보고 여행별로 묶어요. 사진은 이 폰 안에서만 살펴보고, 원본은 건드리지 않아요.', style: Type.body.copyWith(color: context.c.inkSoft)),
                ]),
              ),
            ),
            Padding(padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.lg), child: AlbumButton('사진 접근 허용하기', expand: true, onTap: _asking ? null : _ask)),
          ]),
        ),
      );
}
