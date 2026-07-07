import 'dart:math' as math;

import 'package:lunar_engine/src/astro/julian_day.dart';
import 'package:lunar_engine/src/astro/moon_position.dart';
import 'package:lunar_engine/src/astro/sun_position.dart';
import 'package:test/test.dart';

/// Test primitive thiên văn nền tảng đối chiếu với vài mốc đã công bố độc
/// lập (không tự suy từ thuật toán đang test). Đây là bước kiểm chứng đầu
/// tiên trong chiến lược validate — sai ở đây thì mọi thứ tính lịch phía
/// sau đều sai, nên phải qua bước này trước khi viết logic Sóc/tiết khí.
void main() {
  group('jdFromDate / jdToDate', () {
    test('round-trip cho vài ngày mốc', () {
      for (final d in [
        (1, 1, 2000),
        (21, 12, 2020),
        (29, 2, 2020), // năm nhuận dương lịch
        (6, 1, 2000),
        (1, 1, 1900),
      ]) {
        final jd = jdFromDate(d.$1, d.$2, d.$3);
        final back = jdToDate(jd);
        expect(back, CalendarDate(d.$1, d.$2, d.$3), reason: '$d');
      }
    });

    test('JD 2000-01-01 12:00 UTC = 2451545 (mốc J2000 chuẩn)', () {
      expect(jdFromDate(1, 1, 2000), 2451545);
    });
  });

  group('sunLongitude', () {
    test('Đông Chí 21/12/2020 lúc 10:02 UTC -> kinh độ Mặt Trời ~270°', () {
      // Nguồn đối chiếu độc lập: timeanddate.com, Đông Chí 2020 = 2020-12-21
      // 10:02 UTC (https://www.timeanddate.com/calendar/december-solstice.html).
      final jdNoon = jdFromDate(21, 12, 2020).toDouble();
      final jd = jdNoon - 0.5 + (10 + 2 / 60) / 24;
      final longitudeDeg = sunLongitude(jd) * 180 / math.pi;
      expect(longitudeDeg, closeTo(270.0, 0.05));
    });

    test('Xuân Phân 20/3/2020 lúc 03:50 UTC -> kinh độ Mặt Trời ~0°', () {
      // Nguồn: timeanddate.com, Xuân Phân 2020 = 2020-03-20 03:50 UTC.
      final jdNoon = jdFromDate(20, 3, 2020).toDouble();
      final jd = jdNoon - 0.5 + (3 + 50 / 60) / 24;
      final longitudeDeg = sunLongitude(jd) * 180 / math.pi;
      // Kinh độ gần 0/360 -> so bằng khoảng cách góc thay vì trừ trực tiếp.
      final diff = math.min(longitudeDeg, 360 - longitudeDeg);
      expect(diff, lessThan(0.05));
    });
  });

  group('newMoon', () {
    test('Sóc 6/1/2000 lúc 18:14 UTC (New Moon Wolf Moon)', () {
      // Nguồn đối chiếu độc lập: nhiều almanac (moongiant.com, mooninfo.org)
      // đều ghi Sóc đầu năm 2000 là 2000-01-06 18:14 UTC.
      final jdNoon = jdFromDate(6, 1, 2000).toDouble();
      final targetJd = jdNoon - 0.5 + (18 + 14 / 60) / 24;

      // Chưa biết chỉ số k tương ứng -> quét 1 khoảng nhỏ quanh ước lượng
      // theo chu kỳ synodic trung bình để tìm k khớp nhất.
      // k=0 tương ứng Sóc gần 1900-01-01 (mốc gốc Jd1 trong newMoon()).
      final kEstimate = ((targetJd - 2415020.75933) / 29.530588853).round();
      double bestDiff = double.infinity;
      for (var k = kEstimate - 2; k <= kEstimate + 2; k++) {
        final diff = (newMoon(k) - targetJd).abs();
        if (diff < bestDiff) bestDiff = diff;
      }
      // Sai số kỳ vọng của chuỗi Meeus rút gọn ở gần epoch J2000: dưới vài phút.
      expect(bestDiff, lessThan(10 / (24 * 60))); // < 10 phút
    });
  });
}
