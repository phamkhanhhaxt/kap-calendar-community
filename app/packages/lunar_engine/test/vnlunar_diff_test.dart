import 'package:lunar_engine/lunar_engine.dart';
import 'package:test/test.dart';
import 'package:vnlunar/vnlunar.dart' as vnlunar;

/// So khớp hàng loạt với package `vnlunar` (1 port độc lập khác của cùng
/// thuật toán Hồ Ngọc Đức) — khớp là tín hiệu hồi quy tốt, không phải bằng
/// chứng tuyệt đối (2 bên có thể chung 1 lỗi), nhưng kết hợp với
/// golden_dates_test/leap_year_test (nguồn độc lập bên ngoài) thì đủ tin cậy.
///
/// `vnlunar` luôn dùng múi giờ hằng UTC+7 (`vnTimezone`), trong khi engine
/// của ta dùng bảng múi giờ lịch sử thật (mục 6 tài liệu) làm mặc định ->
/// 2 bên SẼ khác nhau có chủ đích trong giai đoạn 1943-1967 (Miền Bắc dùng
/// UTC+8/+9 thời đó). Test này vì vậy chỉ so khớp trong các giai đoạn mà cả
/// 2 bên đều dùng UTC+7 (trước 1943 và từ 1968 trở đi), và test riêng rằng
/// giai đoạn 1943-1967 có khác biệt như dự kiến (không phải bug thầm lặng).
void main() {
  test('Khớp vnlunar trên 1900-1942 (cả 2 đều UTC+7 giai đoạn này)', () {
    _diffRange(DateTime(1900, 3, 1), DateTime(1942, 12, 31));
  });

  test('Khớp vnlunar trên 1968-2100 (cả 2 đều UTC+7 giai đoạn này)', () {
    _diffRange(DateTime(1968, 1, 1), DateTime(2100, 12, 31));
  });

  test('1943-1967: lệch có chủ đích với vnlunar (Miền Bắc dùng UTC+8/+9)', () {
    var divergentDays = 0;
    var d = DateTime(1943, 1, 1);
    final end = DateTime(1967, 12, 31);
    while (!d.isAfter(end)) {
      final ours = solarToLunar(d.day, d.month, d.year);
      final theirs = vnlunar.convertSolar2Lunar(d.day, d.month, d.year);
      if (ours.day != theirs[0] || ours.month != theirs[1] || ours.year != theirs[2]) {
        divergentDays++;
      }
      d = d.add(const Duration(days: 1));
    }
    // Không cần chính xác con số, chỉ cần xác nhận CÓ lệch (chứng minh khác
    // biệt múi giờ thực sự ảnh hưởng, đúng như tài liệu domain mô tả) —
    // tránh trường hợp code có bug khiến 2 bên "tình cờ" luôn khớp.
    expect(divergentDays, greaterThan(0));
  });
}

void _diffRange(DateTime start, DateTime end) {
  var d = start;
  final mismatches = <String>[];
  while (!d.isAfter(end)) {
    final ours = solarToLunar(d.day, d.month, d.year);
    final theirs = vnlunar.convertSolar2Lunar(d.day, d.month, d.year);
    final theirsLeap = theirs[3] != 0;
    if (ours.day != theirs[0] ||
        ours.month != theirs[1] ||
        ours.year != theirs[2] ||
        ours.isLeapMonth != theirsLeap) {
      mismatches.add(
        '${d.toIso8601String().substring(0, 10)}: ours=$ours vs vnlunar=${theirs[0]}/${theirs[1]}'
        '${theirsLeap ? "(nhuận)" : ""}/${theirs[2]}',
      );
      if (mismatches.length > 20) break; // đủ bằng chứng, tránh log quá dài
    }
    d = d.add(const Duration(days: 1));
  }
  expect(mismatches, isEmpty, reason: mismatches.join('\n'));
}
