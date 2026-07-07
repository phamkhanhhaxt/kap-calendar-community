import 'dart:math' as math;

/// Thời điểm Sóc (New Moon) thứ [k] kể từ mốc gốc k=0 (Sóc gần
/// 1900-01-01), tính theo chuỗi lượng giác rút gọn của Jean Meeus
/// ("Astronomical Algorithms", chương 47) — cùng công thức thuật toán công
/// bố của Hồ Ngọc Đức dùng.
///
/// Trả về Julian Day (giờ UT xấp xỉ, đã trừ hiệu chỉnh ΔT).
double newMoon(int k) {
  final t = k / 1236.85; // thế kỷ Julian từ 1900-01-00.5
  final t2 = t * t;
  final t3 = t2 * t;
  const dr = math.pi / 180;

  var jd1 = 2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
  jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);

  // Dị thường trung bình Mặt Trời.
  final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
  // Dị thường trung bình Mặt Trăng.
  final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
  // Đối số vĩ độ Mặt Trăng.
  final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;

  var c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) + 0.0021 * math.sin(2 * dr * m);
  c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
  c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
  c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
  c1 = c1 - 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
  c1 = c1 - 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
  c1 = c1 + 0.0010 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));

  final double deltaT;
  if (t < -11) {
    deltaT = 0.001 +
        0.000839 * t +
        0.0002261 * t2 -
        0.00000845 * t3 -
        0.000000081 * t * t3;
  } else {
    deltaT = -0.000278 + 0.000265 * t + 0.000262 * t2;
  }

  return jd1 + c1 - deltaT;
}
