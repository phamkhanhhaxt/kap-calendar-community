import '../astro/julian_day.dart';
import '../timezone/vn_historical_offset.dart';
import 'new_moon_finder.dart';
import 'solar_terms.dart';

/// JDN (giờ địa phương) của ngày Sóc bắt đầu **tháng 11 âm lịch** của năm
/// dương lịch [year] — tháng luôn chứa Đông Chí, dùng làm mốc neo để đếm
/// các tháng còn lại trong năm (xem docs/lich-am-nghien-cuu.md mục 4).
int lunarMonth11Start(int year, {VnRegion? region}) {
  const referenceJdn = 2415021; // hằng số gốc theo thuật toán tham chiếu.
  final off = jdFromDate(31, 12, year) - referenceJdn;
  final k = (off / 29.530588853).floor();
  var nm = newMoonLocalJdn(k, region: region);
  final sunLong = majorTermIndex(nm, region: region);
  if (sunLong >= 9) {
    // Sóc này rơi sau Đông Chí -> tháng chứa Đông Chí là tháng Sóc trước đó.
    nm = newMoonLocalJdn(k - 1, region: region);
  }
  return nm;
}

/// Số tháng (kể từ tháng 11, đếm 1-based: tháng liền sau tháng 11 = 1, ...)
/// là tháng nhuận trong năm âm lịch có tháng 11 bắt đầu tại Sóc [a11]— tức
/// tháng đầu tiên không chứa trung khí, sau khi đã xác nhận năm đó có 13
/// tháng (hàm gọi phải tự kiểm tra điều kiện này trước).
int leapMonthOffset(int a11, {VnRegion? region}) {
  const epoch = 2415021.076998695;
  final k = ((a11 - epoch) / 29.530588853 + 0.5).floor();
  var last = 0;
  var i = 1;
  var arc = majorTermIndex(newMoonLocalJdn(k + i, region: region), region: region);
  do {
    last = arc;
    i++;
    arc = majorTermIndex(newMoonLocalJdn(k + i, region: region), region: region);
  } while (arc != last && i < 14);
  return i - 1;
}
