# 2026-07-03 — Tùy chọn "thời điểm đổi năm" cho Thái Tuế

## Người dùng yêu cầu / quyết định gì
- Sau khi Thái Tuế đã có đủ 4 cấp (năm/tháng/ngày/giờ, mức nặng/nhẹ ở năm),
  người dùng muốn thêm tùy chọn xác định "năm Thái Tuế hiện tại" theo 3
  phương án ban đầu: (1) từ tháng 11 âm năm trước đến hết tháng 10 âm năm
  hiện tại, (2) từ 23/12 âm năm trước, (3) từ mùng 1 tháng Giêng đến hết
  năm. Nhấn mạnh: chỉ ảnh hưởng cách xác định năm Thái Tuế, **không** đổi
  cách hiểu năm sinh hồ sơ (sinh tháng 12 năm Tỵ vẫn là "sinh năm Tỵ", dù
  option 1 coi tháng đó thuộc "năm Thái Tuế kế tiếp").
- Claude phát hiện: code hiện tại (trước thay đổi này) luôn đổi năm đúng
  Mùng 1 Tết — khớp Option 3, không khớp mô tả "(như hiện tại)" người dùng
  gắn cho Option 2. Hỏi lại: mặc định cờ mới nên là Option 2 hay Option 3?
  → Người dùng chọn: **Option 3 (giữ nguyên hành vi hiện tại)**.
- Ngay sau khi duyệt plan (đã gồm cả 3 option), người dùng yêu cầu bỏ hẳn
  Option 2 (23/12) — chỉ giữ lại Option 1 và Option 3 (đổi tên lại thành
  "2 lựa chọn").

## Claude đã làm gì
- Engine: thêm `enum ThaiTueYearBoundary {tuThang11NamTruoc,
  tuMungMotThangGieng}` + hàm `thaiTueLunarYear(LunarDate lunar,
  ThaiTueYearBoundary boundary) -> int` trong `tu_hanh_xung.dart` (tháng 11
  không bao giờ nhuận do neo Đông Chí, không cần xử lý case nhuận). 2 test
  mới.
- `AppSettings`: thêm field enum `thaiTueYearBoundary` (mặc định
  `tuMungMotThangGieng`) + setter.
- `SettingsScreen`: thêm nhóm "Thời điểm đổi năm Thái Tuế" — 2
  `RadioListTile` bọc trong `RadioGroup` (API mới; `groupValue`/`onChanged`
  trực tiếp trên `RadioListTile` đã deprecated từ Flutter 3.32, dùng sẽ ra
  warning phá vỡ yêu cầu "flutter analyze sạch").
- `month_grid_screen.dart`: cả `_DayCell` và `_DayDetailSheet` tính
  `thaiTueYear = thaiTueLunarYear(lunar, settings.thaiTueYearBoundary)` rồi
  truyền vào `_profilesThaiTueNam` thay vì `lunar.year` trực tiếp. Tháng/
  ngày/giờ không đổi gì (đã xác nhận các hàm đó không nhận tham số năm).
- Test: 1 test mới trong `month_grid_screen_test.dart` dùng ngày 20/1/2021
  (âm lịch 8/12/2020, tháng Chạp — xác nhận qua chạy thử engine trực tiếp
  trước khi viết test, tránh đoán tay) + hồ sơ Chi năm sinh xung với Chi
  năm 2021 (Sửu) nhưng không xung năm 2020 (Tý, khác nhóm) → xác nhận mặc
  định chưa phạm, đổi boundary thì phạm. Thêm 1 test cho radio trong
  `settings_screen_test.dart`.
- `dart test` engine: 44/44 pass (42 cũ + 2 mới). `flutter test` app: 29/29
  pass (27 cũ + 1 mới cho month_grid + 1 mới cho settings). `flutter
  analyze` sạch (đã sửa dùng `RadioGroup` để tránh deprecation warning).
- Cập nhật `wiki/pages/features/profile-thai-tue.md` (thêm mục boundary).
- Commit + push `develop` tự động theo quy ước đã có.

## Xác nhận
Người dùng duyệt plan qua plan mode (bao gồm cả việc xác nhận mặc định
Option 3 qua AskUserQuestion, và yêu cầu bỏ Option 2 giữa chừng sau khi
duyệt lần đầu — Claude cập nhật lại plan rồi duyệt lại trước khi code).
Chưa có xác nhận "chạy tốt" trên thiết bị thật cho riêng tính năng này tại
thời điểm ghi.
