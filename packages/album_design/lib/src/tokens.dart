import 'package:material_ui/material_ui.dart';

/// 방향: 필름 밀착인화지. 검은 띠에 붙은 사진 + 색연필 동그라미 하나. 나머지는 조용하게 둔다.
@immutable
class AlbumColors extends ThemeExtension<AlbumColors> {
  const AlbumColors({required this.paper, required this.raised, required this.ink, required this.inkSoft, required this.line, required this.wax, required this.film, required this.onFilm, required this.scrim});

  /// 바탕, 시트처럼 떠 있는 면, 본문, 보조 글자, 구분선
  final Color paper, raised, ink, inkSoft, line;

  /// 색연필. 묶음 표시, 진행, 현재 위치에만 쓴다. 삭제·오류 표시로 쓰지 않는다.
  final Color wax;

  /// 사진을 붙이는 검은 띠와 그 위 글자. 두 모드에서 거의 같다.
  final Color film, onFilm;
  final Color scrim;

  static const light = AlbumColors(paper: Color(0xFFF6F7F4), raised: Color(0xFFFFFFFF), ink: Color(0xFF1A1C1A), inkSoft: Color(0xFF5A605B), line: Color(0xFFD6DAD4), wax: Color(0xFFC93A16), film: Color(0xFF1A1C1A), onFilm: Color(0xFFE9ECE6), scrim: Color(0x80000000));
  static const dark = AlbumColors(paper: Color(0xFF121412), raised: Color(0xFF1F2220), ink: Color(0xFFF0F2ED), inkSoft: Color(0xFFA6ADA7), line: Color(0xFF363B37), wax: Color(0xFFFF7A52), film: Color(0xFF000000), onFilm: Color(0xFFE9ECE6), scrim: Color(0xA6000000));

  @override
  AlbumColors copyWith() => this;

  @override
  AlbumColors lerp(AlbumColors? o, double t) {
    if (o == null) return this;
    Color m(Color a, Color b) => Color.lerp(a, b, t)!;
    return AlbumColors(paper: m(paper, o.paper), raised: m(raised, o.raised), ink: m(ink, o.ink), inkSoft: m(inkSoft, o.inkSoft), line: m(line, o.line), wax: m(wax, o.wax), film: m(film, o.film), onFilm: m(onFilm, o.onFilm), scrim: m(scrim, o.scrim));
  }
}

/// 4의 배수만 쓴다.
abstract final class Gap {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0, xxxl = 48.0;

  /// 화면 좌우 여백과 최소 터치 크기
  static const page = 20.0, touch = 48.0;
}

abstract final class Corner {
  static const control = 4.0, sheet = 12.0;
}

/// 글꼴은 하나, 굵기는 둘.
abstract final class Type {
  static const _kr = 'packages/album_design/LINESeedKR';
  static const hero = TextStyle(fontFamily: _kr, fontSize: 36, fontWeight: FontWeight.w700, height: 1.2);
  static const title = TextStyle(fontFamily: _kr, fontSize: 24, fontWeight: FontWeight.w700, height: 1.3);
  static const heading = TextStyle(fontFamily: _kr, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35);
  static const action = TextStyle(fontFamily: _kr, fontSize: 16, fontWeight: FontWeight.w700, height: 1.35);
  static const body = TextStyle(fontFamily: _kr, fontSize: 15, height: 1.5);
  static const small = TextStyle(fontFamily: _kr, fontSize: 13, height: 1.4);
  static const number = TextStyle(fontFamily: _kr, fontSize: 18, fontWeight: FontWeight.w700, height: 1.2, fontFeatures: [FontFeature.tabularFigures()]);
  static const frame = TextStyle(fontFamily: _kr, fontSize: 11, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: 0.4);
}

extension AlbumTheme on BuildContext {
  AlbumColors get c => Theme.of(this).extension<AlbumColors>()!;
}

ThemeData albumTheme(Brightness b) {
  final c = b == Brightness.light ? AlbumColors.light : AlbumColors.dark;
  final base = ThemeData(brightness: b, colorScheme: ColorScheme.fromSeed(seedColor: c.wax, brightness: b, surface: c.paper, onSurface: c.ink, primary: c.ink, onPrimary: c.paper), fontFamily: Type._kr);
  return base.copyWith(
    scaffoldBackgroundColor: c.paper,
    splashFactory: NoSplash.splashFactory,
    textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
    iconTheme: IconThemeData(color: c.ink, size: 24),
    extensions: [c],
  );
}

/// 1234567 → 1,234,567
String comma(int n) => '$n'.replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',');
