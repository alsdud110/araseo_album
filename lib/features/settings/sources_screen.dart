import 'package:album_design/album_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/screen.dart';

/// 장소 이름과 지도 경계의 출처. CC BY 4.0 자료는 출처와 바꾼 내용을 밝혀야 한다.
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});
  @override
  Widget build(BuildContext context) => Screen(title: '지도 자료 출처', slivers: [
        SliverList.list(children: const [
          LineRow('통계청 SGIS, vuski/admdongkor', note: '국내 시군구 경계. CC BY 4.0. 경계선을 단순하게 줄였어요. github.com/vuski/admdongkor'),
          LineRow('Natural Earth', note: '나라와 해외 지역 경계. 퍼블릭 도메인. naturalearthdata.com'),
          LineRow('GeoNames', note: '해외 도시 이름. CC BY 4.0. 일부 이름을 한글로 바꿨어요. geonames.org'),
          LineRow('표기 안내', note: '경계와 이름은 사진을 묶으려고 쓴 것이며 영토에 관한 입장을 나타내지 않아요. 바티칸에서 찍은 사진은 이탈리아로 나올 수 있어요.'),
        ]),
      ]);
}
