import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// 내용 태그 하나. 태그를 더하거나 빼는 일은 코드가 아니라 assets/tags.json에서 한다(tools/ai/build_tags.py가 만든다).
class ContentTag {
  ContentTag({required this.key, required this.label, required this.threshold, required this.unless, required this.vector});

  /// DB에 저장되는 이름표. 한 번 정하면 바꾸지 않는다.
  final String key;
  final String label;

  /// 시험 사진으로 정한 기준. null이면 모델로는 붙이지 않고, 규칙이나 사용자가 붙인 것만 쓴다.
  final double? threshold;

  /// 이 태그들이 붙었으면 붙이지 않는다. "그 밖의 동물"과 강아지처럼 겹치는 것을 거른다.
  final List<String> unless;
  final Float32List vector;
}

class TagSet {
  TagSet(this.version, this.model, this.tags);

  /// 문구나 기준을 바꾸면 올린다. 사진을 다시 열지 않고 저장해 둔 벡터로 다시 고른다.
  final int version;
  final String model;
  final List<ContentTag> tags;
  late final Map<String, ContentTag> byKey = {for (final t in tags) t.key: t};
  String labelOf(String key) => byKey[key]?.label ?? key;

  factory TagSet.parse(String source) {
    final j = jsonDecode(source) as Map<String, Object?>;
    return TagSet(j['version']! as int, j['model']! as String, [
      for (final t in (j['tags']! as List).cast<Map<String, Object?>>())
        ContentTag(
          key: t['key']! as String,
          label: t['label']! as String,
          threshold: (t['threshold'] as num?)?.toDouble(),
          unless: (t['unless'] as List? ?? const []).cast<String>(),
          vector: _scaled(base64Decode(t['vector']! as String), (t['scale']! as num).toDouble()),
        ),
    ]);
  }

  static Float32List _scaled(Uint8List bytes, double scale) {
    final v = Int8List.sublistView(bytes), out = Float32List(v.length);
    for (var i = 0; i < v.length; i++) {
      out[i] = v[i] * scale;
    }
    return out;
  }

  /// 기준을 넘은 태그와 점수. [embedding]은 int8 벡터이고 길이는 상관없다(방향만 본다).
  Map<String, double> match(Uint8List embedding) {
    final v = Int8List.sublistView(embedding);
    var square = 0;
    for (final x in v) {
      square += x * x;
    }
    if (square == 0) return const {};
    final norm = sqrt(square), hit = <String, double>{};
    for (final t in tags) {
      final limit = t.threshold;
      if (limit == null) continue;
      if (t.vector.length != v.length) throw StateError('벡터 길이가 다릅니다');
      var dot = 0.0;
      for (var i = 0; i < v.length; i++) {
        dot += v[i] * t.vector[i];
      }
      if (dot / norm >= limit) hit[t.key] = dot / norm;
    }
    return hit..removeWhere((k, _) => byKey[k]!.unless.any(hit.containsKey));
  }
}
