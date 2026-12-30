import 'dart:math';
import 'dart:typed_data';

/// 사진의 큰 모양을 256비트로 줄인 지문. PDQ와 같은 방식(64×64 밝기 → DCT 낮은 주파수 16×16 → 가운뎃값보다 큰가)을 직접 구현했다.
/// 크기나 압축률이 달라도 거의 같고, 다른 사진끼리는 평균 128비트쯤 다르다.
class ImageHash {
  const ImageHash(this.bits, this.quality);
  static const side = 64, _k = 16;

  /// 32바이트
  final Uint8List bits;

  /// 이웃한 점의 평균 밝기 차이. 작으면 하늘이나 벽처럼 밋밋해 지문을 믿을 수 없다.
  final double quality;

  static final _dct = Float64List.fromList([
    for (var k = 1; k <= _k; k++)
      for (var x = 0; x < side; x++) sqrt(2 / side) * cos(pi / (2 * side) * k * (2 * x + 1)),
  ]);

  static ImageHash of(Uint8List luma) {
    if (luma.length != side * side) throw ArgumentError('밝기 값은 ${side * side}개여야 합니다');
    final half = Float64List(_k * side), out = Float64List(_k * _k);
    for (var u = 0; u < _k; u++) {
      for (var y = 0; y < side; y++) {
        final w = _dct[u * side + y];
        for (var x = 0; x < side; x++) {
          half[u * side + x] += w * luma[y * side + x];
        }
      }
    }
    for (var u = 0; u < _k; u++) {
      for (var v = 0; v < _k; v++) {
        var s = 0.0;
        for (var x = 0; x < side; x++) {
          s += half[u * side + x] * _dct[v * side + x];
        }
        out[u * _k + v] = s;
      }
    }
    final sorted = Float64List.fromList(out)..sort(), mid = (sorted[127] + sorted[128]) / 2, bits = Uint8List(32);
    for (var i = 0; i < 256; i++) {
      if (out[i] > mid) bits[i >> 3] |= 1 << (i & 7);
    }
    var diff = 0;
    for (var y = 0; y < side; y++) {
      for (var x = 0; x < side; x++) {
        final p = luma[y * side + x];
        if (x + 1 < side) diff += (luma[y * side + x + 1] - p).abs();
        if (y + 1 < side) diff += (luma[(y + 1) * side + x] - p).abs();
      }
    }
    return ImageHash(bits, diff / (2 * side * (side - 1)));
  }
}
