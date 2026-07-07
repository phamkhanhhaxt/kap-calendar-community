/// Một ngày âm lịch: [day]/[month] trong năm âm lịch [year], có thể là
/// tháng nhuận ([isLeapMonth]).
///
/// Lưu ý: [year] là năm âm lịch (có thể lệch so với năm dương lịch chứa
/// ngày đó vào khoảng cuối/đầu năm — xem docs/lich-am-nghien-cuu.md).
class LunarDate {
  final int day;
  final int month;
  final int year;
  final bool isLeapMonth;

  const LunarDate({
    required this.day,
    required this.month,
    required this.year,
    this.isLeapMonth = false,
  });

  @override
  String toString() {
    final leap = isLeapMonth ? ' (nhuận)' : '';
    return '$day/$month$leap/$year';
  }

  @override
  bool operator ==(Object other) =>
      other is LunarDate &&
      other.day == day &&
      other.month == month &&
      other.year == year &&
      other.isLeapMonth == isLeapMonth;

  @override
  int get hashCode => Object.hash(day, month, year, isLeapMonth);
}
