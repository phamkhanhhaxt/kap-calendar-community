import 'dart:math' as math;

import '../astro/julian_day.dart';
import '../astro/sun_position.dart';
import '../timezone/vn_historical_offset.dart';

/// Chỉ số "cung hoàng đạo Mặt Trời" (0-11), mỗi đơn vị = 30° kinh độ Mặt
/// Trời — tương ứng khoảng cách giữa 2 trung khí liên tiếp. Đông Chí (kinh
/// độ 270°) rơi vào chỉ số 9.
///
/// Tính tại thời điểm 00:00 giờ địa phương của ngày [localJdn] (JDN theo
/// giờ địa phương, ví dụ lấy từ [newMoonLocalJdn]).
int majorTermIndex(int localJdn, {VnRegion? region}) {
  final date = jdToDate(localJdn);
  final offset = region == null
      ? vnOfficialUtcOffsetHours(year: date.year, month: date.month, day: date.day)
      : vnUtcOffsetHours(year: date.year, month: date.month, day: date.day, region: region);
  final jdUt = localJdn - 0.5 - offset / 24;
  return (sunLongitude(jdUt) * 6 / math.pi).floor();
}
