/// 30 tên Nạp Âm (Mệnh Kim/Mộc/Thủy/Hỏa/Thổ), mỗi tên ứng với 2 năm Can Chi
/// liên tiếp trong chu kỳ 60 Hoa Giáp (bắt đầu từ Giáp Tý).
/// Nguồn: bảng Lục Thập Hoa Giáp truyền thống (phổ biến rộng rãi, vd.
/// lichngaytot.com, tuvikhoahoc.vn — không có 1 nguồn "chính thức" duy nhất
/// nhưng nội dung thống nhất giữa các nguồn đối chiếu).
const List<String> _napAmNames = [
  'Hải Trung Kim', // Giáp Tý, Ất Sửu
  'Lư Trung Hỏa', // Bính Dần, Đinh Mão
  'Đại Lâm Mộc', // Mậu Thìn, Kỷ Tỵ
  'Lộ Bàng Thổ', // Canh Ngọ, Tân Mùi
  'Kiếm Phong Kim', // Nhâm Thân, Quý Dậu
  'Sơn Đầu Hỏa', // Giáp Tuất, Ất Hợi
  'Giản Hạ Thủy', // Bính Tý, Đinh Sửu
  'Thành Đầu Thổ', // Mậu Dần, Kỷ Mão
  'Bạch Lạp Kim', // Canh Thìn, Tân Tỵ
  'Dương Liễu Mộc', // Nhâm Ngọ, Quý Mùi
  'Tuyền Trung Thủy', // Giáp Thân, Ất Dậu
  'Ốc Thượng Thổ', // Bính Tuất, Đinh Hợi
  'Tích Lịch Hỏa', // Mậu Tý, Kỷ Sửu
  'Tùng Bách Mộc', // Canh Dần, Tân Mão
  'Trường Lưu Thủy', // Nhâm Thìn, Quý Tỵ
  'Sa Trung Kim', // Giáp Ngọ, Ất Mùi
  'Sơn Hạ Hỏa', // Bính Thân, Đinh Dậu
  'Bình Địa Mộc', // Mậu Tuất, Kỷ Hợi
  'Bích Thượng Thổ', // Canh Tý, Tân Sửu
  'Kim Bạch Kim', // Nhâm Dần, Quý Mão
  'Phú Đăng Hỏa', // Giáp Thìn, Ất Tỵ
  'Thiên Hà Thủy', // Bính Ngọ, Đinh Mùi
  'Đại Trạch Thổ', // Mậu Thân, Kỷ Dậu
  'Thoa Xuyến Kim', // Canh Tuất, Tân Hợi
  'Tang Đố Mộc', // Nhâm Tý, Quý Sửu
  'Đại Khê Thủy', // Giáp Dần, Ất Mão
  'Sa Trung Thổ', // Bính Thìn, Đinh Tỵ
  'Thiên Thượng Hỏa', // Mậu Ngọ, Kỷ Mùi
  'Thạch Lựu Mộc', // Canh Thân, Tân Dậu
  'Đại Hải Thủy', // Nhâm Tuất, Quý Hợi
];

int _mod(int a, int n) => ((a % n) + n) % n;

/// Chỉ số vị trí (0-59) trong chu kỳ 60 Hoa Giáp ứng với cặp (can, chi).
/// Giáp Tý=0, Ất Sửu=1, ..., Quý Hợi=59. Chỉ tồn tại nghiệm khi can, chi
/// cùng tính chẵn/lẻ (đúng 60 trong 120 tổ hợp có thể của 10 can x 12 chi).
int sexagenaryIndex(int canIndex, int chiIndex) {
  final can = _mod(canIndex, 10);
  final chi = _mod(chiIndex, 12);
  for (var i = 0; i < 60; i++) {
    if (i % 10 == can && i % 12 == chi) return i;
  }
  throw ArgumentError('Tổ hợp Can=$can Chi=$chi không hợp lệ (không cùng tính chẵn/lẻ).');
}

/// Tên Nạp Âm (Mệnh) ứng với cặp Can Chi (thường là Can Chi **năm**).
String napAmName(int canIndex, int chiIndex) {
  final i = sexagenaryIndex(canIndex, chiIndex);
  return _napAmNames[i ~/ 2];
}
