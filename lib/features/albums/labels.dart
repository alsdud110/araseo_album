import '../../core/database/database.dart';

const _week = ['월', '화', '수', '목', '금', '토', '일'];
DateTime dateOf(int day) => DateTime(day ~/ 10000, day ~/ 100 % 100, day % 100);
int dayNumber(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

String monthLabel(int month) => '${month ~/ 100}년 ${month % 100}월';
String dayLabel(int? day, {bool year = true}) {
  if (day == null) return '날짜를 모르는 사진';
  final d = dateOf(day);
  return '${year ? '${d.year}년 ' : ''}${d.month}월 ${d.day}일 ${_week[d.weekday - 1]}요일';
}

String rangeLabel(int from, int to) {
  if (from == to) return dayLabel(from);
  final a = dateOf(from), b = dateOf(to);
  return '${a.year}년 ${a.month}월 ${a.day}일 – ${a.year == b.year ? '' : '${b.year}년 '}${b.month}월 ${b.day}일';
}

/// 방문 기간. 하루면 하루만, 아니면 달 단위로 줄인다.
String visitLabel(int? from, int? to) {
  if (from == null || to == null) return '날짜를 몰라요';
  if (from == to) return dayLabel(from);
  final a = from ~/ 100, b = to ~/ 100;
  if (a == b) return monthLabel(a);
  return '${monthLabel(a)} – ${a ~/ 100 == b ~/ 100 ? '${b % 100}월' : monthLabel(b)}';
}

/// 찍은 곳의 시각
String timeLabel(Asset a) {
  if (a.takenAt == null) return '';
  final d = a.offsetMinutes == null ? DateTime.fromMillisecondsSinceEpoch(a.takenAt!) : DateTime.fromMillisecondsSinceEpoch(a.takenAt! + a.offsetMinutes! * 60000, isUtc: true);
  return '${d.hour < 12 ? '오전' : '오후'} ${d.hour % 12 == 0 ? 12 : d.hour % 12}:${'${d.minute}'.padLeft(2, '0')}';
}

String photoLabel(Asset a) => a.day == null ? '날짜를 모르는 사진' : '${dayLabel(a.day)} ${timeLabel(a)} 사진';

/// 해외 도시는 정확한 경계가 아니라 가까운 도시라서 "근처"를 붙인다.
String districtLabel(String country, String district) => district.isEmpty ? '도시를 모르는 곳' : country == 'KR' ? district : '$district 근처';
String regionLabel(String region) => region.isEmpty ? '지역을 모르는 곳' : region;
String placeLabel(PlaceRow p) => [p.country, p.region, if (p.district.isNotEmpty) districtLabel(p.countryCode, p.district)].where((s) => s.isNotEmpty).join(' ');

/// 계절. 겨울은 12월부터 이듬해 2월까지로 본다.
List<(String, String, int, int)> seasons(int year) => [
      ('봄', '3월 – 5월', year * 10000 + 301, year * 10000 + 531),
      ('여름', '6월 – 8월', year * 10000 + 601, year * 10000 + 831),
      ('가을', '9월 – 11월', year * 10000 + 901, year * 10000 + 1130),
      ('겨울', '12월 – 이듬해 2월', year * 10000 + 1201, (year + 1) * 10000 + 229),
    ];
