# 2026-07-06 — Tính năng Ghi chú (nhắc lặp lại tháng/năm, lưu trữ, sửa/xóa)

## Người dùng yêu cầu / quyết định gì
- Thêm chức năng **Ghi chú**: có thể nhắc lặp lại "mấy tháng, mấy năm 1
  lần"; có chỗ ở Cài đặt để ẩn/hiện tất cả ghi chú; có thể chọn nhiều ghi
  chú (hoặc chọn từ ngày đến ngày) để **lưu trữ** (không xóa, chỉ ẩn đi);
  hoặc có thể xóa/sửa từng ghi chú riêng lẻ.
- Qua `AskUserQuestion` (2 vòng, vòng đầu bị lỗi tool tạm thời, hỏi lại
  thành công), người dùng chốt:
  1. Thêm/sửa nhanh 1 ghi chú cho 1 ngày cụ thể làm ngay trong popup chi
     tiết ngày đã có sẵn ở tab Lịch (không cần mở màn khác).
  2. Trên lưới lịch tháng, ô ngày hiện **vài chữ nội dung ghi chú** (không
     phải icon), tự cắt "..." nếu dài.
  3. Cờ ẩn/hiện tất cả ghi chú trên lịch đặt ở Cài đặt.
  4. Kiểu lặp lại: mỗi N tháng hoặc N năm kể từ 1 ngày bắt đầu (không phải
     "ngày cố định hàng tháng" kiểu khác).
  5. Ghi chú đã lưu trữ cần xem lại/khôi phục được (không chỉ ẩn vĩnh
     viễn) — cần 1 mục "Đã lưu trữ" riêng.
  6. Màn danh sách TOÀN BỘ ghi chú (chọn nhiều, lưu trữ theo khoảng ngày,
     xem/khôi phục mục đã lưu trữ) đặt ở tab thứ 6 mới trên bottom nav.
- Cũng hỏi thêm: dữ liệu Hồ sơ/Ghi chú lưu ở đâu, cập nhật app có mất
  không — đã trả lời trực tiếp trong hội thoại (shared_preferences cục bộ
  trên máy, không mất khi cập nhật app bình thường, chỉ mất khi gỡ cài đặt/
  xóa dữ liệu app/reset máy).

## Claude đã làm gì
- Khảo sát codebase qua 2 Explore agent song song (pattern Store/persist +
  AppSettings + app shell; cấu trúc `_DayCell`/`_DayDetailSheet` để biết
  chỗ chèn ghi chú) trước khi lập plan qua Plan Mode.
- `Note` model (`app/lib/models/note.dart`): `NoteRepeatUnit {none, month,
  year}`, `occursOn(date)` thuần Dart (không phụ thuộc Flutter) — có kẹp
  ngày về cuối tháng khi tháng ngắn hơn ngày bắt đầu (VD 31/1 lặp hàng
  tháng, hoặc 29/2 năm nhuận lặp hàng năm vào năm thường).
- `NoteStore` (`app/lib/settings/note_store.dart`): nhân bản pattern
  `ProfileStore` — CRUD, `archiveNote`/`unarchiveNote` (đơn),
  `archiveMany`/`unarchiveMany` (hàng loạt), `archiveByDateRange`,
  `notesOn(date)`.
- `NoteFormDialog` dùng chung (`app/lib/widgets/note_form_dialog.dart`) —
  public (khác `_ProfileFormDialog` private) vì dùng ở cả popup chi tiết
  ngày lẫn màn Ghi chú.
- `AppSettings.showNotesOnGrid` (không persist, theo đúng pattern cờ Thái
  Tuế hiện có) + `SwitchListTile` mới ở `SettingsScreen`.
- `month_grid_screen.dart`: `_DayCell` thêm dòng text preview ghi chú (key
  `day-note-preview`); `_DayDetailSheet` thêm section "Ghi chú" (liệt kê +
  sửa/xóa + nút "+ Thêm ghi chú" luôn hiện).
- `NotesScreen` mới (`app/lib/features/notes/notes_screen.dart`): 2 tab
  con (hoạt động/lưu trữ), chọn nhiều qua long-press + lưu trữ/khôi phục
  hàng loạt, lưu trữ theo khoảng ngày (dialog chọn 2 mốc ngày qua
  `showVnDatePicker`), FAB thêm mới.
- Đăng ký `NoteStore` + thêm tab "Ghi chú" (index 1, ngay sau "Lịch") vào
  `app.dart`.
- Test mới: `note_test.dart` (9 case biên `occursOn`), `note_store_test.dart`
  (8 case CRUD/persist/archive), `notes_screen_test.dart` (8 case UI đầy
  đủ luồng). Test cập nhật: `month_grid_screen_test.dart` (+2 test ghi
  chú), `settings_screen_test.dart` (+1 test cờ mới, sửa 2 test cũ dùng
  `ensureVisible` thay `scrollUntilVisible`), `widget_test.dart` (5→6 tab).

## Bẫy khi viết test (đáng nhớ cho lần sau)
- `enterText` trên field có `onChanged` cập nhật điều kiện `_canSubmit`
  đôi khi cần `await tester.pump()` tường minh trước khi tap nút submit —
  lặp lại đúng bẫy đã gặp ở vòng sửa/xóa hồ sơ trước.
- `TabBarView(children: [...])` build gần như đồng thời cả 2 trang tab
  (không lazy) — không gây nhập nhằng cho `find.text` vì 1 ghi chú chỉ ở
  đúng 1 tab tại 1 thời điểm, nhưng **tương tác** vẫn cần chuyển tab trước.
- Nhiều `Scrollable` cùng lúc trên 1 màn (PageView lồng SingleChildScrollView
  lồng GridView) khiến `scrollUntilVisible` (mặc định đòi đúng 1
  `Scrollable`) ném lỗi "Too many elements", và cũng có thể dừng cuộn quá
  sớm (mục tiêu mới "1 phần" trong khung nhìn, tap trượt tâm) — dùng
  `WidgetTester.ensureVisible` thay thế, xử lý đúng cả 2 vấn đề.
- Thêm nội dung mới vào `SwitchListTile`/`ListView` có thể đẩy các mục sau
  nó ra ngoài vùng dựng sẵn ban đầu (lặp lại đúng bẫy banner About screen
  vòng trước) — phải rà lại test cũ của màn bị ảnh hưởng.

## Kiểm chứng
- `flutter analyze`: sạch. `flutter test` app: 72/72 pass (44 cũ + ~25 mới
  cho ghi chú, trừ hao 1 vài test cũ sửa nhẹ cách tương tác không đổi hành
  vi). `dart test` engine: 44/44 pass, không đổi (không sửa `lunar_engine`).
- Cập nhật `wiki/pages/features/notes.md` (mới), `wiki/index.md`,
  `wiki/log.md`.
- Commit + push `develop` tự động theo quy ước đã có (test pass là commit).

## Xác nhận
Plan được duyệt qua Plan Mode (`ExitPlanMode`, không sửa đổi nội dung khi
duyệt). Chưa có xác nhận "chạy tốt" trên thiết bị thật cho riêng tính năng
này tại thời điểm ghi — đặc biệt cần người dùng tự kiểm tra layout preview
text trên ô lịch (nguy cơ tràn viền dọc đã lường trước nhưng chưa test
được trên thiết bị thật do môi trường thiếu Android SDK/Chrome/GTK).
