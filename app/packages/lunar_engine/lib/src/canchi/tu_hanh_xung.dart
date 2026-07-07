import '../model/lunar_date.dart';

int _mod(int a, int n) => ((a % n) + n) % n;

/// 3 nhóm "tứ hành xung" theo chỉ số Chi (Tý=0...Hợi=11, xem [chiNames]).
/// Chi trong cùng 1 nhóm coi là xung khắc với nhau.
const List<Set<int>> _tuHanhXungGroups = [
  {2, 8, 5, 11}, // Tứ Sinh: Dần, Thân, Tỵ, Hợi
  {0, 6, 3, 9}, // Tứ Bại (Đào Hoa): Tý, Ngọ, Mão, Dậu
  {4, 10, 1, 7}, // Tứ Mộ (Tứ Khố): Thìn, Tuất, Sửu, Mùi
];

/// Hai Chi [chiIndexA]/[chiIndexB] có "tứ hành xung" hay không: cùng nằm
/// trong 1 trong 3 nhóm ở trên và khác nhau (1 Chi không tự xung với chính
/// nó).
bool isTuHanhXung(int chiIndexA, int chiIndexB) {
  final a = _mod(chiIndexA, 12);
  final b = _mod(chiIndexB, 12);
  if (a == b) return false;
  for (final group in _tuHanhXungGroups) {
    if (group.contains(a) && group.contains(b)) return true;
  }
  return false;
}

/// Mức độ phạm Thái Tuế NĂM.
enum ThaiTueNamMuc { khongPham, phamNang, phamNhe }

/// Mức độ phạm Thái Tuế NĂM của người có Chi năm sinh [birthChiIndex] khi
/// Chi năm hiện tại là [currentYearChiIndex]: "phạm nặng" nếu tứ hành xung,
/// "phạm nhẹ" nếu Chi năm sinh trùng Chi của năm ngay trước năm hiện tại
/// (quy tắc bổ sung riêng cho cấp năm, theo yêu cầu người dùng — KHÔNG áp
/// dụng cho tháng/ngày/giờ).
ThaiTueNamMuc thaiTueNamMuc(int currentYearChiIndex, int birthChiIndex) {
  if (isTuHanhXung(currentYearChiIndex, birthChiIndex)) return ThaiTueNamMuc.phamNang;
  if (_mod(currentYearChiIndex - 1, 12) == _mod(birthChiIndex, 12)) return ThaiTueNamMuc.phamNhe;
  return ThaiTueNamMuc.khongPham;
}

/// Mốc xác định "năm Thái Tuế" ứng với 1 ngày âm lịch — xem [thaiTueLunarYear].
enum ThaiTueYearBoundary { tuThang11NamTruoc, tuMungMotThangGieng }

/// Năm âm lịch dùng để tính Thái Tuế NĂM cho ngày có [lunar], theo mốc
/// [boundary] người dùng chọn. Không ảnh hưởng năm sinh hồ sơ (vẫn dùng
/// nguyên năm đã nhập) hay Thái Tuế tháng/ngày/giờ (3 cấp đó không phụ
/// thuộc khái niệm "năm").
int thaiTueLunarYear(LunarDate lunar, ThaiTueYearBoundary boundary) {
  switch (boundary) {
    case ThaiTueYearBoundary.tuMungMotThangGieng:
      return lunar.year;
    case ThaiTueYearBoundary.tuThang11NamTruoc:
      return (lunar.month == 11 || lunar.month == 12) ? lunar.year + 1 : lunar.year;
  }
}
