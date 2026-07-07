/// Chuyển đổi giữa ngày lịch Dương (Gregorian, hoặc Julian trước 1582) và
/// Julian Day Number (JDN) — trục thời gian nguyên dùng chung cho mọi tính
/// toán thiên văn trong package này.
///
/// Công thức theo Jean Meeus, "Astronomical Algorithms", chương 7 — cùng
/// công thức mà thuật toán công bố của Hồ Ngọc Đức sử dụng.
library;

/// Ngày dương lịch: [day]/[month]/[year] -> JDN (tại 12:00 UTC trưa ngày đó).
int jdFromDate(int day, int month, int year) {
  final a = ((14 - month) / 12).floor();
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  var jd = day +
      ((153 * m + 2) / 5).floor() +
      365 * y +
      (y / 4).floor() -
      (y / 100).floor() +
      (y / 400).floor() -
      32045;
  if (jd < 2299161) {
    // Trước 15/10/1582: lịch Julius, không có hiệu chỉnh /100 và /400.
    jd = day + ((153 * m + 2) / 5).floor() + 365 * y + (y / 4).floor() - 32083;
  }
  return jd;
}

/// Kết quả chuyển JDN ngược lại thành ngày dương lịch.
class CalendarDate {
  final int day;
  final int month;
  final int year;

  const CalendarDate(this.day, this.month, this.year);

  @override
  String toString() =>
      '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.day == day &&
      other.month == month &&
      other.year == year;

  @override
  int get hashCode => Object.hash(day, month, year);
}

/// JDN -> ngày dương lịch.
CalendarDate jdToDate(int jd) {
  int a, b, c;
  if (jd > 2299160) {
    // Sau 5/10/1582: lịch Gregory.
    a = jd + 32044;
    b = ((4 * a + 3) / 146097).floor();
    c = a - ((b * 146097) / 4).floor();
  } else {
    b = 0;
    c = jd + 32082;
  }
  final d = ((4 * c + 3) / 1461).floor();
  final e = c - ((1461 * d) / 4).floor();
  final m = ((5 * e + 2) / 153).floor();
  final day = e - ((153 * m + 2) / 5).floor() + 1;
  final month = m + 3 - 12 * (m / 10).floor();
  final year = b * 100 + d - 4800 + (m / 10).floor();
  return CalendarDate(day, month, year);
}
