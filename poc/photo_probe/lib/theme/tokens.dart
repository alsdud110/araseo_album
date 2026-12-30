import 'package:material_ui/material_ui.dart';

/// 방향: 계측기 표시창. 주황 단색 면 + 왼쪽에 붙인 큰 숫자 + 가는 선으로 나눈 기록지.
abstract final class AppColors {
  static const ink = Color(0xFF14201C);
  static const inkSoft = Color(0xFF46534E);
  static const inkFaint = Color(0xFF64706B);
  static const paper = Color(0xFFF1F4F2);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFCBD3CF);
  static const signal = Color(0xFFFF7A3D);
  static const rule = Color(0x3314201C);
}

abstract final class AppSpace {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;
}

abstract final class AppText {
  static const family = 'LINESeedKR';
  static const numberFamily = 'Bricolage';

  static const display = TextStyle(fontFamily: numberFamily, fontSize: 112, fontWeight: FontWeight.w700, height: 1, letterSpacing: -5, color: AppColors.ink);
  static const step = TextStyle(fontFamily: numberFamily, fontSize: 24, fontWeight: FontWeight.w700, height: 1.1, color: AppColors.ink);
  static const headline = TextStyle(fontFamily: family, fontSize: 20, fontWeight: FontWeight.w700, height: 1.4, color: AppColors.ink);
  static const action = TextStyle(fontFamily: family, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4, color: AppColors.ink);
  static const body = TextStyle(fontFamily: family, fontSize: 14, height: 1.5, color: AppColors.inkSoft);
  static const label = TextStyle(fontFamily: family, fontSize: 13, fontWeight: FontWeight.w700, height: 1.3, color: AppColors.inkSoft);
  static const caption = TextStyle(fontFamily: family, fontSize: 12, height: 1.4, color: AppColors.inkFaint);
}

ThemeData buildTheme() {
  final base = ThemeData(useMaterial3: true, colorSchemeSeed: AppColors.signal, fontFamily: AppText.family);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.paper,
    splashFactory: NoSplash.splashFactory,
    textTheme: base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
  );
}
