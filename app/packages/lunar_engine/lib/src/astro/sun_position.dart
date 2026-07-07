import 'dart:math' as math;

/// Kinh độ thực (true geometric longitude) của Mặt Trời, tính theo công thức
/// rút gọn của Jean Meeus ("Astronomical Algorithms", chương 25) — độ chính
/// xác khoảng 0.01°, đủ dùng để xác định tiết khí (chia 24×15°). Đây cũng là
/// công thức mà thuật toán công bố của Hồ Ngọc Đức dùng cho lịch Việt Nam.
///
/// [jd] là Julian Day (có thể có phần thập phân, giờ UT).
/// Trả về kinh độ Mặt Trời theo **radian**, đã chuẩn hoá về [0, 2π).
double sunLongitude(double jd) {
  final t = (jd - 2451545.0) / 36525; // thế kỷ Julian từ J2000.0
  final t2 = t * t;
  const dr = math.pi / 180;
  final m = 357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
  final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
  var dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
  dl += (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
      0.000290 * math.sin(dr * 3 * m);
  var l = (l0 + dl) * dr;
  l -= 2 * math.pi * (l / (2 * math.pi)).floor();
  return l;
}
