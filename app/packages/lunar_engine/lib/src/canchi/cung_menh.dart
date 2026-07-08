/// Giới tính — chỉ dùng để tính Cung Phi cá nhân (định danh riêng của một
/// người, dựa trên năm sinh). KHÔNG dùng cho việc tra bảng "ngày tốt/ngày
/// đẹp theo cung" ở tính năng khác sau này — quy ước ở đó là dùng chung
/// bảng của Nam cho mọi người, một mục đích sử dụng "giới tính" hoàn toàn
/// khác, cố tình không gộp logic vào đây để tránh nhầm lẫn.
enum Gender { nam, nu }

/// Cửu Cung Bát Trạch — 1 trong 9 cung (thực tế chỉ 8 cung có người, "Trung"
/// ở giữa không dùng làm Cung Phi cá nhân — số 5 được quy ước gán lại theo
/// giới tính, xem [cungPhi]).
enum CungPhi {
  kham('Khảm', 'Thủy'),
  khon('Khôn', 'Thổ'),
  chan('Chấn', 'Mộc'),
  ton('Tốn', 'Mộc'),
  cang('Càn', 'Kim'),
  doai('Đoài', 'Kim'),
  can('Cấn', 'Thổ'),
  ly('Ly', 'Hỏa');

  final String tenHienThi;
  final String nguHanh;

  const CungPhi(this.tenHienThi, this.nguHanh);

  /// Đông Tứ Mệnh (Khảm, Chấn, Tốn, Ly) hay Tây Tứ Mệnh (Càn, Khôn, Cấn, Đoài).
  bool get laDongTuMenh => this == kham || this == chan || this == ton || this == ly;

  String get nhomTuMenh => laDongTuMenh ? 'Đông Tứ Mệnh' : 'Tây Tứ Mệnh';
}

int _mod(int a, int n) => ((a % n) + n) % n;

/// Cung Phi Bát Trạch của người sinh năm ÂM LỊCH [birthLunarYear] (**không
/// phải năm dương lịch** — truyền năm âm lịch đã quy đổi, ví dụ qua
/// `Profile.birthLunarYear`, KHÔNG truyền thẳng năm dương lịch vào đây),
/// giới tính [gender].
///
/// Công thức (chuẩn Cửu Cung / số Kua):
/// 1. `x = birthLunarYear - 1` (mốc Công Nguyên bắt đầu từ năm 1, không có
///    năm 0, nên phải lùi lại 1 năm trước khi chia).
/// 2. `y = x mod 9` (dư khi chia cho 9, vì công thức xoay quanh Cửu Cung —
///    9 cung tạo thành 1 chu kỳ lặp lại).
/// 3. Nam: `z = 10 - y`; Nữ: `z = y + 5` (Nam/Nữ đối xứng nhau qua Lạc Thư).
/// 4. Nếu `z > 9` thì `z = z - 9`.
/// 5. Với mọi y trong khoảng 0-8 (cả 2 giới tính), z luôn rơi vào 1-9 —
///    không phát sinh trường hợp z = 0 cần xử lý riêng.
/// 6. Số 5 không có cung riêng (cung Trung, ở giữa Lạc Thư), quy ước gán:
///    Nam -> Khôn, Nữ -> Cấn.
///
/// Đã kiểm chứng với 5 ví dụ độc lập (năm sinh ÂM LỊCH): Nam 1990 -> Khảm,
/// Nữ 1990 -> Cấn, Nam 2005 -> Tốn, Nam 1995 -> Khôn (ca số 5 — trường hợp
/// công thức cũ, trước khi sửa lỗi, từng tính sai thành Càn), Nữ 1996 ->
/// Khôn (ca z > 9, phải trừ lại 9). Xem chi tiết từng bước tính tay ở
/// `test/cung_menh_test.dart`.
CungPhi cungPhi(int birthLunarYear, Gender gender) {
  final x = birthLunarYear - 1;
  final y = _mod(x, 9);
  var z = gender == Gender.nam ? 10 - y : y + 5;
  if (z > 9) z -= 9;
  return _cungPhiFromDigit(z, gender);
}

CungPhi _cungPhiFromDigit(int digit, Gender gender) {
  switch (digit) {
    case 1:
      return CungPhi.kham;
    case 2:
      return CungPhi.khon;
    case 3:
      return CungPhi.chan;
    case 4:
      return CungPhi.ton;
    case 5:
      return gender == Gender.nam ? CungPhi.khon : CungPhi.can;
    case 6:
      return CungPhi.cang;
    case 7:
      return CungPhi.doai;
    case 8:
      return CungPhi.can;
    case 9:
      return CungPhi.ly;
    default:
      throw StateError('digit=$digit không hợp lệ (phải trong khoảng 1-9).');
  }
}
