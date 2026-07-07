# Quy trình nhánh git: develop / master

Từ 2026-07-03: code mới push lên `develop`, chỉ merge `develop` → `master`
khi người dùng chủ động bảo "build". CI build APK chỉ tự chạy trên `master`.

## Nội dung

- **`develop`**: nhánh làm việc chính, mọi commit của Claude từ giờ đẩy vào
  đây. Tạo từ tip của `claude/session-progress-check-rhyds7` (nhánh do hạ
  tầng phiên làm việc chỉ định ban đầu — người dùng đã cho phép chuyển sang
  `develop`, ghi đè quy ước mặc định của phiên).
- **`master`**: nhánh "bản build" — chỉ cập nhật (merge từ `develop`) khi
  người dùng nói "build". Chưa tồn tại tại thời điểm quyết định này; sẽ tạo
  khi có yêu cầu build đầu tiên theo quy trình mới.
- **CI**: `.github/workflows/build-apk.yml` đã sửa trigger từ `on: push`
  (mọi nhánh) thành `on: push: branches: [master]` + giữ `workflow_dispatch`
  (vẫn bấm chạy tay trên `develop` được nếu cần build thử trước khi merge).
  Lý do đổi: tránh mỗi lần push nhỏ lên `develop` cũng tự động build APK,
  tốn tài nguyên CI và không khớp ý "bảo build mới build".
- Nhánh cũ `claude/session-progress-check-rhyds7` và `claude/hello-8bkcaa`
  (nhánh mặc định gốc, đặt tên không chuẩn) vẫn còn trên GitHub, không xóa
  — chỉ đơn giản là không dùng tiếp từ giờ.

## Nguồn
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)

_Cập nhật lần cuối: 2026-07-03_
