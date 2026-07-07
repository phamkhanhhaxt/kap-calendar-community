import '../astro/julian_day.dart';
import '../model/lunar_date.dart';
import '../timezone/vn_historical_offset.dart';
import 'leap_month.dart';
import 'new_moon_finder.dart';

const _synodicMonth = 29.530588853;
const _epochNewMoon = 2415021.076998695;

/// Thuật toán chuyển đổi dương lịch <-> âm lịch, theo đúng cấu trúc thuật
/// toán công bố của Hồ Ngọc Đức (xem docs/lich-am-nghien-cuu.md mục 3-4).
///
/// [region] chọn dòng thời gian múi giờ lịch sử (Bắc/Nam) — mặc định dùng
/// múi giờ "chính thức" (dòng Miền Bắc, xem [vnOfficialUtcOffsetHours]).

/// Ngày dương lịch [day]/[month]/[year] -> ngày âm lịch tương ứng.
LunarDate solarToLunar(int day, int month, int year, {VnRegion? region}) {
  final dayNumber = jdFromDate(day, month, year);
  final k = ((dayNumber - _epochNewMoon) / _synodicMonth).floor();
  var monthStart = newMoonLocalJdn(k + 1, region: region);
  if (monthStart > dayNumber) {
    monthStart = newMoonLocalJdn(k, region: region);
  }

  var a11 = lunarMonth11Start(year, region: region);
  var b11 = a11;
  int lunarYear;
  if (a11 >= monthStart) {
    lunarYear = year;
    a11 = lunarMonth11Start(year - 1, region: region);
  } else {
    lunarYear = year + 1;
    b11 = lunarMonth11Start(year + 1, region: region);
  }

  final lunarDay = dayNumber - monthStart + 1;
  final diff = ((monthStart - a11) / 29).floor();
  var lunarLeap = false;
  var lunarMonth = diff + 11;

  if (b11 - a11 > 365) {
    final leapMonthDiff = leapMonthOffset(a11, region: region);
    if (diff >= leapMonthDiff) {
      lunarMonth = diff + 10;
      if (diff == leapMonthDiff) lunarLeap = true;
    }
  }
  if (lunarMonth > 12) lunarMonth -= 12;
  if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;

  return LunarDate(day: lunarDay, month: lunarMonth, year: lunarYear, isLeapMonth: lunarLeap);
}

/// Ngày âm lịch -> ngày dương lịch tương ứng.
///
/// Ném [ArgumentError] nếu [isLeapMonth] là true nhưng tháng [month] của
/// năm âm lịch [year] thực ra không phải là tháng nhuận (yêu cầu không hợp
/// lệ — ví dụ năm đó không nhuận, hoặc nhuận tháng khác).
CalendarDate lunarToSolar(int day, int month, int year, {bool isLeapMonth = false, VnRegion? region}) {
  int a11, b11;
  if (month < 11) {
    a11 = lunarMonth11Start(year - 1, region: region);
    b11 = lunarMonth11Start(year, region: region);
  } else {
    a11 = lunarMonth11Start(year, region: region);
    b11 = lunarMonth11Start(year + 1, region: region);
  }

  final k = (0.5 + (a11 - _epochNewMoon) / _synodicMonth).floor();
  var off = month - 11;
  if (off < 0) off += 12;

  if (b11 - a11 > 365) {
    final leapOff = leapMonthOffset(a11, region: region);
    var leapMonth = leapOff - 2;
    if (leapMonth < 0) leapMonth += 12;
    if (isLeapMonth && month != leapMonth) {
      throw ArgumentError('Năm $year không nhuận tháng $month.');
    } else if (isLeapMonth || off >= leapOff) {
      off += 1;
    }
  } else if (isLeapMonth) {
    throw ArgumentError('Năm $year không có tháng nhuận.');
  }

  final monthStart = newMoonLocalJdn(k + off, region: region);
  return jdToDate(monthStart + day - 1);
}
