import '../astro/julian_day.dart';

/// 10 Thiên Can, thứ tự chuẩn (index 0-9).
const List<String> canNames = [
  'Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu', 'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý',
];

/// 12 Địa Chi, thứ tự chuẩn (index 0-11).
const List<String> chiNames = [
  'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ', 'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
];

int _mod(int a, int n) => ((a % n) + n) % n;

/// Tên ghép "Can Chi" từ chỉ số can (0-9) và chi (0-11).
String canChiName(int canIndex, int chiIndex) => '${canNames[_mod(canIndex, 10)]} ${chiNames[_mod(chiIndex, 12)]}';

/// Can Chi của **năm âm lịch** [lunarYear].
/// Công thức chuẩn: can = (year+6) mod 10, chi = (year+8) mod 12
/// (tương đương can=(year-4) mod10, chi=(year-4) mod12).
(int canIndex, int chiIndex) yearCanChiIndex(int lunarYear) => (_mod(lunarYear + 6, 10), _mod(lunarYear + 8, 12));

String yearCanChi(int lunarYear) {
  final (can, chi) = yearCanChiIndex(lunarYear);
  return canChiName(can, chi);
}

/// Can Chi của **tháng âm lịch** [lunarMonth] (1-12) thuộc năm âm lịch có
/// Can năm là [yearCanIndex] (0-9, lấy từ [yearCanChiIndex]).
///
/// Quy ước cho tháng nhuận: dùng chung Can Chi với tháng chính nó mang tên
/// (vd tháng 4 nhuận dùng chung Can Chi với tháng 4) — đây là quy ước phổ
/// biến ở lịch vạn niên phổ thông, không phải giá trị "chuẩn" duy nhất
/// (một số tài liệu chuyên sâu tính tiếp nối chuỗi qua cả tháng nhuận).
(int canIndex, int chiIndex) monthCanChiIndex(int lunarMonth, int yearCanIndex) {
  final chiIndex = _mod(lunarMonth + 1, 12); // tháng 1 = Dần(2), ... tháng 11 = Tý(0).
  final canIndexForMonth1 = _mod((_mod(yearCanIndex, 5)) * 2 + 2, 10); // "Ngũ Hổ Độn".
  final canIndex = _mod(canIndexForMonth1 + (lunarMonth - 1), 10);
  return (canIndex, chiIndex);
}

String monthCanChi(int lunarMonth, int yearCanIndex) {
  final (can, chi) = monthCanChiIndex(lunarMonth, yearCanIndex);
  return canChiName(can, chi);
}

/// Can Chi của **ngày dương lịch** [day]/[month]/[year] — công thức công bố
/// của Hồ Ngọc Đức: can=(JD+9) mod 10, chi=(JD+1) mod 12. Chỉ phụ thuộc
/// JDN, không phụ thuộc âm/dương lịch hay múi giờ.
(int canIndex, int chiIndex) dayCanChiIndex(int day, int month, int year) {
  final jd = jdFromDate(day, month, year);
  return (_mod(jd + 9, 10), _mod(jd + 1, 12));
}

String dayCanChi(int day, int month, int year) {
  final (can, chi) = dayCanChiIndex(day, month, year);
  return canChiName(can, chi);
}

/// Can Chi của **giờ** [hour] (0-23) trong ngày dương lịch có Can ngày là
/// [dayCanIndex] (0-9, lấy từ [dayCanChiIndex]).
///
/// Giản lược: dùng Can Chi ngày theo lịch dương dân sự (00:00-23:59) cho cả
/// khung giờ Tý (23h-1h), KHÔNG áp dụng phân biệt "Tý sơ/Tý chính" (giờ Tý
/// 23h-24h thuộc về ngày Can Chi hôm sau theo 1 số trường phái tử vi
/// chuyên sâu) — đây là giản lược phổ biến ở lịch vạn niên phổ thông.
(int canIndex, int chiIndex) hourCanChiIndex(int hour, int dayCanIndex) {
  final chiIndex = _mod((hour + 1) ~/ 2, 12); // Tý=23h-1h -> index 0, ...
  final canIndexForZi = _mod(_mod(dayCanIndex, 5) * 2, 10); // "Ngũ Thử Độn".
  final canIndex = _mod(canIndexForZi + chiIndex, 10);
  return (canIndex, chiIndex);
}

String hourCanChi(int hour, int dayCanIndex) {
  final (can, chi) = hourCanChiIndex(hour, dayCanIndex);
  return canChiName(can, chi);
}
