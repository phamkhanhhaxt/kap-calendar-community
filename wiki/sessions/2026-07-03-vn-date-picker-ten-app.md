# 2026-07-03 — Popup chọn ngày tiếng Việt tự động format + đổi tên app "KAP Lịch"

## Người dùng yêu cầu / quyết định gì
- Popup "Chọn ngày" (tab Lịch + tab Tra cứu) phải hiển thị tiếng Việt, và
  khi nhập tay không cần gõ dấu `/` — app tự động chèn dấu `/` khi đang gõ.
- Đổi tên app thành "KAP Lịch".

## Claude đã làm gì
- Khảo sát source Flutter SDK (`input_date_picker_form_field.dart`): xác
  nhận `InputDatePickerFormField` (ô nhập tay trong `showDatePicker` gốc)
  không có tham số `inputFormatters` công khai — không thể chèn tự động
  format vào widget có sẵn của Flutter. Quyết định: tự viết 1 dialog chọn
  ngày riêng, tái dùng `CalendarDatePicker` (public widget) cho chế độ
  lịch.
- File mới `app/lib/widgets/vn_date_picker.dart`: `showVnDatePicker(...)` +
  `_VnDatePickerDialog` (toggle 2 chế độ lịch/nhập tay, icon giống
  `showDatePicker` gốc) + `_DateInputFormatter` (tự viết lại toàn bộ chuỗi
  từ chữ số mỗi lần sửa, chèn `/` sau vị trí thứ 2 và thứ 4, con trỏ luôn
  về cuối — đơn giản, đủ dùng cho ô nhập ngắn 1 chiều).
- Thêm `flutter_localizations` vào `pubspec.yaml`; `app.dart` cấu hình
  `localizationsDelegates` + `supportedLocales`/`locale: vi_VN` (cần cho
  `CalendarDatePicker` hiện tên tháng/thứ tiếng Việt), đồng thời đổi
  `MaterialApp.title` thành "KAP Lịch".
- Thay cả 2 chỗ gọi `showDatePicker` gốc (`month_grid_screen.dart`,
  `date_lookup_screen.dart`) sang `showVnDatePicker`.
- Đổi tên hiển thị app: `android/app/src/main/AndroidManifest.xml`
  (`android:label`), `ios/Runner/Info.plist` (`CFBundleDisplayName`) — giữ
  nguyên `pubspec.yaml name:`/`CFBundleName` (định danh package nội bộ,
  không phải tên hiển thị, đổi sẽ kéo theo sửa import không cần thiết).
- Test: `app/test/widgets/vn_date_picker_test.dart` (mới, 7 test: mặc định
  mở chế độ lịch, gõ số tự chèn `/` từng bước, nhập hợp lệ trả đúng
  `DateTime`, nhập sai định dạng/ngoài khoảng báo lỗi không đóng dialog,
  chọn qua lịch, bấm Hủy). Cập nhật `month_grid_screen_test.dart` (test nút
  "Chọn ngày" đổi từ mô phỏng `showDatePicker` gốc theo locale en_US
  (`MM/dd/yyyy`) sang dialog mới, định dạng Việt Nam cố định
  `ngày/tháng/năm`, không phụ thuộc locale nữa).
- Kiểm chứng: `flutter analyze` sạch, `flutter test` app 37/37 pass (30 cũ
  + 7 mới), `dart test` engine 44/44 không đổi.
- Commit + push `develop` tự động theo quy ước đã có.

## Xác nhận
Chưa có xác nhận "chạy tốt" trên thiết bị thật cho riêng thay đổi này tại
thời điểm ghi — cần build APK mới khi được bảo "build" để người dùng kiểm
tra trực tiếp cách gõ ngày và tên app hiển thị trên điện thoại.
