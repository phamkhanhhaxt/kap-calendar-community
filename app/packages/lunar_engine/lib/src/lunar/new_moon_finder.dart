import '../astro/julian_day.dart';
import '../astro/moon_position.dart' as astro;
import '../timezone/vn_historical_offset.dart';

/// Tìm JDN (số ngày, theo giờ địa phương Việt Nam) của điểm Sóc thứ [k].
///
/// [k]=0 tương ứng Sóc gần 1900-01-01 (xem `astro/moon_position.dart`).
/// [region] quyết định bảng múi giờ lịch sử áp dụng (mặc định: dùng
/// [vnOfficialUtcOffsetHours] nếu không truyền [region]).
///
/// Vì múi giờ VN đổi theo từng giai đoạn lịch sử (mục 6 tài liệu), offset
/// cần dùng phụ thuộc vào chính ngày kết quả — nên tính lặp: ước lượng
/// offset từ ngày UTC trước, tính ra ngày địa phương, rồi tra lại offset
/// đúng theo ngày địa phương đó (đủ hội tụ vì offset chỉ đổi ở ranh giới
/// hiếm khi trùng đúng lúc Sóc xảy ra).
int newMoonLocalJdn(int k, {VnRegion? region}) {
  final jdUt = astro.newMoon(k);

  double offsetFor(double jd) {
    final date = jdToDate(jd.floor());
    return region == null
        ? vnOfficialUtcOffsetHours(year: date.year, month: date.month, day: date.day)
        : vnUtcOffsetHours(year: date.year, month: date.month, day: date.day, region: region);
  }

  var offset = offsetFor(jdUt);
  var localJdn = (jdUt + 0.5 + offset / 24).floor();

  final refined = offsetFor(jdUt + offset / 24);
  if (refined != offset) {
    offset = refined;
    localJdn = (jdUt + 0.5 + offset / 24).floor();
  }
  return localJdn;
}
