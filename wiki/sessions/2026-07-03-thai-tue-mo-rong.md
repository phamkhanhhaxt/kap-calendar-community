# 2026-07-03 — Mở rộng Thái Tuế: tháng/ngày/giờ + tùy chọn ẩn/hiện riêng + mức nhẹ

## Người dùng yêu cầu / quyết định gì
- Sau khi đã merge `develop`→`master` + build APK (commit `2656a76`), người
  dùng yêu cầu: thêm Thái Tuế theo **tháng, ngày, giờ** (trước đó chỉ có
  năm), và icon đánh dấu của **từng loại** (năm/tháng/ngày/giờ) phải tùy
  chọn ẩn/hiện **độc lập** với nhau qua màn Cài đặt.
- Xác nhận rõ: tháng/ngày/giờ vẫn so trực tiếp với Chi năm sinh qua công
  thức tứ hành xung như thiết kế ban đầu (không có gì đặc biệt thêm).
- Ngay sau khi duyệt plan, người dùng bổ sung thêm 1 quy tắc **chỉ áp dụng
  cho cấp năm**: ngoài tứ hành xung, nếu Chi năm sinh trùng với Chi của năm
  **ngay trước** năm hiện tại thì cũng phạm Thái Tuế, nhưng ở mức nhẹ hơn
  (đánh dấu nhạt hơn). Ví dụ năm nay Ngọ, năm trước Tỵ → người sinh Tỵ cũng
  phạm Thái Tuế năm nay (mức nhẹ).

## Claude đã làm gì
- Engine (`packages/lunar_engine`): thêm `enum ThaiTueNamMuc {khongPham,
  phamNang, phamNhe}` + hàm `thaiTueNamMuc(currentYearChiIndex,
  birthChiIndex)` trong `tu_hanh_xung.dart` (dùng lại `isTuHanhXung` cho
  mức nặng, thêm điều kiện Chi năm trước cho mức nhẹ). 5 test mới.
- `AppSettings`: thêm 4 cờ `showThaiTueNam/Thang/Ngay/Gio` (mặc định `true`
  cả 4), mỗi cờ 1 setter riêng theo đúng pattern cũ.
- `SettingsScreen`: đổi từ 1 `SwitchListTile` sang `ListView` gồm tile cũ +
  4 tile mới dưới nhóm "Đánh dấu Thái Tuế trên lịch".
- `month_grid_screen.dart`:
  - Tổng quát hàm cũ `_profilesPhamThaiTue` (chỉ nhận năm) thành
    `_profilesXungKhacChi` (nhận thẳng Chi bất kỳ) dùng chung cho tháng/
    ngày/giờ; thêm hàm riêng `_profilesThaiTueNam` trả về 2 danh sách
    nặng/nhẹ cho cấp năm.
  - `_DayCell`: tối đa 3 icon cạnh nhau (năm/tháng/ngày), năm có 2 biến thể
    (đậm/nhạt tùy mức độ). Đổi key cũ `thai-tue-marker` thành
    `thai-tue-year-marker` + thêm `thai-tue-year-marker-nhe`,
    `thai-tue-month-marker`, `thai-tue-day-marker`.
  - `_DayDetailSheet`: section "Thái Tuế" tách theo cấp độ + mức độ, thêm
    liệt kê từng khối giờ (trong 12 khối Can Chi giờ có sẵn) có hồ sơ xung
    khắc.
- Cập nhật `wiki/pages/features/profile-thai-tue.md` (viết lại toàn bộ cho
  phạm vi mới).
- Test: viết lại toàn bộ phần Thái Tuế trong `month_grid_screen_test.dart`
  (7 test: nặng/nhẹ ở năm, tháng, ngày, giờ, và 1 test xác nhận các cờ ẩn/
  hiện độc lập nhau), viết lại `settings_screen_test.dart` (5 test, dùng
  `find.descendant` để nhắm đúng switch theo tên tile vì giờ có nhiều
  switch trên cùng màn).
- Sự cố khi viết test: ban đầu giả định 1 profile "xung giờ Tý" sẽ không
  ảnh hưởng ngày/tháng/năm, nhưng Chi giờ Tý (index 0) trùng nhóm tứ hành
  xung với Chi năm 2020 (cũng Tý) → gây xung năm ngoài ý muốn, phá test.
  Sửa bằng cách tìm động (vòng lặp tại lúc chạy test) 1 tổ hợp Chi giờ +
  năm sinh không xung năm/tháng/ngày của ngày đang test, thay vì giả định
  thủ công. Tương tự, ban đầu kỳ vọng "không ô nào trong lưới hiện icon
  ngày" cho hồ sơ test khác — sai vì Chi ngày lặp chu kỳ 12 ngày nên nhiều
  ô khác trong cùng lưới tháng cũng trùng nhóm; sửa lại chỉ kiểm tra đúng 1
  ô cụ thể bằng `find.descendant`.
- `dart test` engine: 42/42 pass (37 cũ + 5 mới). `flutter test` app: 27/27
  pass. `flutter analyze` sạch.
- Commit + push lên `develop` tự động ngay sau khi test pass (theo quy tắc
  mới đã ghi ở vòng trước — không cần người dùng bảo "commit").

## Xác nhận
Người dùng duyệt plan qua plan mode (bao gồm cả phần bổ sung mức "nhẹ" cho
Thái Tuế năm được thêm giữa chừng, trước khi implement). Chưa có xác nhận
"chạy tốt" trên thiết bị thật cho riêng tính năng này tại thời điểm ghi.
