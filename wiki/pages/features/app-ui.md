# App UI — 5 màn hình + app shell (Flutter)

Giao diện app lịch âm dương **"KAP Lịch"** (tên hiển thị, đổi 2026-07-03):
bottom navigation 5 tab, dùng thẳng `lunar_engine` (xem
[lunar-engine.md](lunar-engine.md)). Đã build APK qua CI và người dùng xác
nhận chạy tốt trên điện thoại thật.

## Nội dung

### App shell
- `app/lib/app.dart`: `MaterialApp` bọc trong
  `ChangeNotifierProvider<AppSettings>` (xem mục Cài đặt bên dưới) + `HomeShell`
  (bottom `NavigationBar` 5 tab, `IndexedStack` giữ state từng tab).
- `app/lib/theme/`: `app_theme.dart` (ThemeData sáng/tối, Material 3) +
  `calendar_theme_extension.dart` (`CalendarThemeExtension` — màu riêng cho
  lịch: Chủ Nhật, mùng 1, rằm, tháng nhuận, hôm nay).
- `app/lib/settings/app_settings.dart`: `AppSettings extends ChangeNotifier`
  — state dùng chung ĐẦU TIÊN của app (trước đó mỗi tab hoàn toàn độc lập,
  không có cơ chế chia sẻ nào). Hiện chỉ có 1 cờ (`showCanChiOnGrid`), không
  lưu trữ cục bộ (reset khi tắt app, chấp nhận được ở v1). Dùng package
  `provider` (không dùng Riverpod — thừa cho đúng 1 boolean).

### 5 màn hình (`app/lib/features/`)
- **month_grid/** — màn chính: lưới 7×6 kiểu Samsung cũ. Mỗi ô hiện số
  dương (to) + **"ngày/tháng" âm** (nhỏ, MỌI ngày chứ không chỉ mùng 1, hậu
  tố "N" cho mọi ngày của tháng nhuận). Đã đổi từ `Column` tĩnh sang
  `PageView.builder` (đánh số trang theo tháng-kể-từ-1900) để **vuốt trái/
  phải đổi tháng**; 2 nút mũi tên cũ giờ gọi `PageController.animateToPage`
  thay vì set thẳng state, nên vuốt tay và bấm nút luôn hội tụ cùng 1 luồng
  cập nhật. Thêm nút **"Chọn ngày"** (icon `edit_calendar_outlined`) dùng
  `showVnDatePicker` (`app/lib/widgets/vn_date_picker.dart`, tự viết — xem
  ghi chú riêng bên dưới) (1900-2100) để nhảy thẳng đến 1 ngày bất kỳ, tự
  mở luôn bottom sheet chi tiết ngày đó. Nếu bật cờ `showCanChiOnGrid` (ở tab Cài
  đặt), mỗi ô hiện thêm 1 dòng nhỏ Can Chi ngày. **Tương tác chọn ô (đổi
  2026-07-03)**: nhấn 1 lần vào 1 ô chỉ **chọn** (hiện khung viền vuông,
  không mở gì); nhấn lại đúng ô đang được chọn mới mở bottom sheet chi
  tiết — không dùng double-tap gesture, xem pattern chung ở
  [ui-interaction-patterns.md](../decisions/ui-interaction-patterns.md).
  Bottom sheet chi tiết ngày:
  Can Chi năm/tháng/ngày, Nạp Âm năm, **Can Chi giờ (12 khối 2 tiếng, mới
  thêm)**, mục "Khác" khi có phân kỳ vùng miền — đã bọc `SingleChildScrollView`
  vì sheet dài hơn sau khi thêm mục giờ.
- **date_lookup/** — tra cứu 2 chiều dương↔âm, bắt `ArgumentError` khi tháng
  nhuận không tồn tại, mục "Khác" khi có phân kỳ vùng miền.
- **profile/** — nhập năm sinh + giới tính, hiện Cung Phi Bát Trạch
  (`cungPhi()`) live, không lưu trữ cục bộ.
- **settings/** (mới) — `SettingsScreen`: 1 `SwitchListTile` bật/tắt hiện
  Can Chi ngày trên lưới lịch, đọc/ghi qua `AppSettings`. Nơi đặt các tùy
  chọn hiển thị khác sau này.
- **about/** — nội dung tĩnh rút từ `docs/lich-am-nghien-cuu.md`, mục True
  Solar Time ghi rõ "TÍNH NĂNG NÂNG CAO CHƯA CÓ". Đầu trang (2026-07-06) có
  thêm 1 banner miễn trừ trách nhiệm — luôn hiện ngay, không cần mở
  `ExpansionTile` nào — nói rõ nội dung tử vi/phong thủy (Thái Tuế, Cung
  Phi, Nạp Âm) chỉ mang tính tham khảo dân gian/quan điểm cá nhân người
  phát triển, không phải kết luận khoa học.

### Dialog chọn ngày tự viết (`showVnDatePicker`, 2026-07-03)
`app/lib/widgets/vn_date_picker.dart` — thay cho `showDatePicker` gốc của
Flutter ở cả 2 nơi dùng (nút "Chọn ngày" ở lưới lịch tháng, "Chọn ngày
dương lịch" ở màn Tra cứu). Lý do tự viết: `InputDatePickerFormField` (ô
nhập tay bên trong `showDatePicker` gốc) **không có tham số
`inputFormatters` công khai** — không thể chèn logic tự động thêm dấu `/`
khi gõ số. Thiết kế:
- Chế độ lịch: tái dùng thẳng `CalendarDatePicker` (widget lưới lịch công
  khai của Flutter, tách rời được khỏi `showDatePicker`).
- Chế độ nhập tay: `TextFormField` tự viết + `_DateInputFormatter` (tự
  viết lại toàn bộ chuỗi từ chữ số trong `newValue.text` mỗi lần sửa, chèn
  `/` sau vị trí thứ 2 và thứ 4) — gõ số liên tục không cần gõ `/`, tự động
  hiện đúng `ngày/tháng/năm`.
- Cả app đã thêm `flutter_localizations` + `locale: vi_VN` (`app.dart`) để
  `CalendarDatePicker` hiện tên tháng/thứ tiếng Việt (widget này vẫn phụ
  thuộc `MaterialLocalizations` dù chế độ nhập tay là tự viết).

### Quy trình xây dựng (đáng ghi nhớ cho lần sau)
- 4 màn hình gốc: giao 4 subagent chạy **song song**, mỗi agent chỉ đụng
  đúng 1 file màn hình + 1 file test riêng — tách biệt để tránh xung đột.
- Vòng sửa UX (5 điểm theo phản hồi dùng thử thật): làm **tuần tự bởi
  Claude** (không giao subagent) vì có phụ thuộc chặt giữa các điểm (label
  → state dùng chung → PageView → jump-to-date dựa trên PageView → Can Chi
  giờ) và tất cả đụng chung 1 file `month_grid_screen.dart`.

### Kiểm chứng
- `flutter analyze`: sạch. Test: 13 widget test (app) + 32 test engine —
  tất cả pass.
- **Đã build APK qua CI và chạy thật thành công** trên điện thoại Android
  của người dùng — không còn là giới hạn "chưa chạy được app thật" như mốc
  trước (xem [build-ci.md](build-ci.md)).
- Người dùng dùng thử xong góp ý 6 điểm cho màn Lịch tháng; điểm thứ 6
  ("đánh dấu ngày") chủ động để sau, 5 điểm còn lại đã sửa và có test riêng
  cho từng điểm (xem file test `month_grid_screen_test.dart`,
  `settings_screen_test.dart`).

## Nguồn
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)
- Commit engine+UI gốc: `1b78704`; commit CI: `c5966f4`; commit vòng sửa UX: `8a803aa`.

_Cập nhật lần cuối: 2026-07-03_
