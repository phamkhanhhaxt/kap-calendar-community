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

/// Cung Phi Bát Trạch của người sinh năm [birthYear] (năm sinh — theo cách
/// dùng phổ biến ở lịch vạn niên, đây là số năm quen thuộc, không phân biệt
/// âm/dương vì công thức chỉ dùng 2 chữ số cuối), giới tính [gender].
///
/// Công thức (dạng số học, tương đương công thức "cộng rút gọn chữ số"
/// phổ biến hơn — đã đối chiếu khớp 3 ví dụ độc lập: Nam 1990 -> Khảm,
/// Nữ 1990 -> Cấn, Nam 2005 -> Tốn):
/// - Sinh trước 2000: Nam = (100 - 2 số cuối năm sinh) mod 9;
///   Nữ = (2 số cuối năm sinh - 4) mod 9.
/// - Sinh từ 2000: Nam = (99 - 2 số cuối năm sinh) mod 9;
///   Nữ = (2 số cuối năm sinh - 3) mod 9.
/// - Kết quả 0 -> coi là 9.
/// - Số 5 không có cung riêng, quy ước: Nam -> Càn, Nữ -> Cấn.
CungPhi cungPhi(int birthYear, Gender gender) {
  final last2 = birthYear % 100;
  int digit;
  if (birthYear < 2000) {
    digit = gender == Gender.nam ? _mod(100 - last2, 9) : _mod(last2 - 4, 9);
  } else {
    digit = gender == Gender.nam ? _mod(99 - last2, 9) : _mod(last2 - 3, 9);
  }
  if (digit == 0) digit = 9;
  return _cungPhiFromDigit(digit, gender);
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
      return gender == Gender.nam ? CungPhi.cang : CungPhi.can;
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
