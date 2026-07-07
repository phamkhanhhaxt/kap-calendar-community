/// Bảng múi giờ lịch sử Việt Nam — ảnh hưởng trực tiếp đến việc quy đổi
/// thời điểm Sóc/tiết khí (tính theo UTC) sang "ngày địa phương" dùng để
/// đánh số ngày âm lịch.
///
/// Nguồn: docs/lich-am-nghien-cuu.md, mục 6.
///
/// **Giới hạn đã biết** (chấp nhận theo kế hoạch — không phải mọi giai đoạn
/// đều có tư liệu chính xác tuyệt đối):
/// - Giai đoạn Miền Nam 1945–1954 không có tư liệu rõ ràng trong nghiên cứu
///   gốc; tạm coi là nối tiếp mốc UTC+7 trước 1943 cho đến khi có dữ liệu
///   Miền Nam 1955 — đây là suy đoán hợp lý, không phải sự thật lịch sử đã
///   kiểm chứng.
/// - Ranh giới ngày chính xác của các mốc "đầu 1945" (Pháp -> Nhật) và
///   1975 (thống nhất múi giờ) lấy tương đối theo tài liệu, không tra cứu
///   văn bản pháp quy gốc.
library;

enum VnRegion { bac, nam }

/// Offset UTC (giờ) chính thức áp dụng cho [region] tại ngày dương lịch
/// [year]-[month]-[day].
///
/// Dùng cho engine tính lịch (quy đổi thời điểm UTC -> ngày địa phương).
double vnUtcOffsetHours({
  required int year,
  required int month,
  required int day,
  required VnRegion region,
}) {
  // Biểu diễn ngày dạng số nguyên yyyymmdd để so sánh mốc cho gọn.
  final ymd = year * 10000 + month * 100 + day;

  if (ymd < 19430101) return 7; // Trước 1943: UTC+7.
  if (ymd < 19450401) return 8; // 1943 – đầu 1945: Pháp/Vichy, UTC+8.
  if (ymd < 19450901) return 9; // 4/1945 – 8/1945: giờ Nhật, UTC+9.

  // Từ đây trở đi, 2 miền có thể khác nhau.
  if (region == VnRegion.bac) {
    if (ymd < 19680101) return 8; // Miền Bắc 1945–1967: UTC+8.
    return 7; // Miền Bắc từ 1/1/1968: UTC+7.
  } else {
    if (ymd < 19550101) return 7; // Giả định nối tiếp mốc trước 1943 (xem ghi chú giới hạn).
    if (ymd < 19600101) return 7; // Miền Nam 1955–1959: UTC+7.
    if (ymd < 19750613) return 8; // Miền Nam 1960–1975 (đến trước thống nhất múi giờ): UTC+8.
    return 7; // Từ 13/6/1975: cả nước thống nhất UTC+7.
  }
}

/// Offset "chính thức" dùng làm mặc định cho engine — chọn dòng thời gian
/// Miền Bắc vì đây là dòng dẫn tới múi giờ thống nhất cả nước hiện nay
/// (Quyết định 121-CP 8/8/1967, tái khẳng định 1975/2002).
double vnOfficialUtcOffsetHours({
  required int year,
  required int month,
  required int day,
}) =>
    vnUtcOffsetHours(year: year, month: month, day: day, region: VnRegion.bac);

/// True nếu ngày dương lịch [year]-[month]-[day] rơi vào giai đoạn 2 miền
/// dùng múi giờ khác nhau (dùng để quyết định có hiện mục "Khác" hay không).
bool vnHasRegionalDivergence({
  required int year,
  required int month,
  required int day,
}) {
  final bac = vnUtcOffsetHours(year: year, month: month, day: day, region: VnRegion.bac);
  final nam = vnUtcOffsetHours(year: year, month: month, day: day, region: VnRegion.nam);
  return bac != nam;
}
