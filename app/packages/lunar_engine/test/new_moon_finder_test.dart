import 'package:lunar_engine/src/astro/julian_day.dart';
import 'package:lunar_engine/src/lunar/new_moon_finder.dart';
import 'package:test/test.dart';

void main() {
  test('Sóc UTC 6/1/2000 18:14 -> ngày VN là 7/1/2000 (UTC+7, qua nửa đêm)', () {
    // k=1237 là chỉ số Sóc gần đúng cho mốc này (xác nhận qua astro_reference_test).
    const k = 1237;
    final jdn = newMoonLocalJdn(k);
    final date = jdToDate(jdn);
    expect(date, CalendarDate(7, 1, 2000));
  });
}
