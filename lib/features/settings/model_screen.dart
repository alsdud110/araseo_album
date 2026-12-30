import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';

/// 이미지 모델이 하는 일과 출처. Apache-2.0은 고지와 바꾼 사실의 표시를 요구한다.
class ModelScreen extends StatelessWidget {
  const ModelScreen({super.key});
  @override
  Widget build(BuildContext context) => Screen(title: '사진 내용을 알아보는 방법', slivers: [
        SliverList.list(children: const [
          LineRow('폰 안에서만 봐요', note: '앱에 든 모델이 작은 사진을 보고 태그를 골라요. 사진도 결과도 밖으로 나가지 않아요.'),
          LineRow('틀릴 수 있어요', note: '확실하지 않으면 태그를 붙이지 않아요. 잘못 붙은 태그는 사진을 열어 고칠 수 있어요.'),
          LineRow('SigLIP 2 B/32-256', note: '이미지 모델. Google, Apache License 2.0. onnx-community의 ONNX 판을 int8로 줄여서 써요. huggingface.co/google/siglip2-base-patch32-256'),
          LineRow('ONNX Runtime', note: '모델을 돌리는 프로그램. Microsoft, MIT License. 사용 정보를 보내는 기능이 없는 1.28.0을 써요. github.com/microsoft/onnxruntime'),
        ]),
      ]);
}
