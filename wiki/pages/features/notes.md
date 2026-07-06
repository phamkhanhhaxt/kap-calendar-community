# Ghi chú (nhắc lặp lại theo tháng/năm, lưu trữ, sửa/xóa)

Tính năng mới: tab thứ 6 "Ghi chú" trên bottom nav. Ghi chú có thể lặp lại
mỗi N tháng hoặc mỗi N năm kể từ 1 ngày bắt đầu, hiện preview text (không
phải icon) ngay trên ô lịch, và thêm/sửa nhanh được ngay trong popup chi
tiết ngày ở tab Lịch.

## Nội dung

### `Note` model + `occursOn` — `app/lib/models/note.dart`
```dart
enum NoteRepeatUnit { none, month, year }

class Note {
  final String id;
  final String content;
  final DateTime startDate;
  final NoteRepeatUnit repeatUnit;
  final int repeatInterval;   // N tháng/năm, bỏ qua nếu repeatUnit == none
  final bool archived;

  bool occursOn(DateTime date) { ... }
}
```
`occursOn(date)` là hàm thuần Dart (không phụ thuộc Flutter), quyết định 1
ghi chú có "đến hạn" vào 1 ngày cụ thể không:
- `none`: chỉ đúng `startDate`.
- `month`/`year`: số tháng/năm giữa `date` và `startDate` phải là bội số
  của `repeatInterval`, VÀ ngày trong tháng phải khớp (có "kẹp" về ngày
  cuối tháng nếu tháng đó ngắn hơn ngày bắt đầu — VD bắt đầu 31/1, lặp hàng
  tháng thì tháng 2 tính vào 28 hoặc 29; bắt đầu 29/2 năm nhuận, lặp hàng
  năm thì năm thường tính vào 28/2).
- Luôn `false` nếu `date` trước `startDate`.

Đã test đầy đủ edge case ở `app/test/models/note_test.dart` (tháng ngắn,
năm nhuận, N=1 và N>1, ngày trước `startDate`).

### `NoteStore` — `app/lib/settings/note_store.dart`
Nhân bản pattern `ProfileStore` (`ChangeNotifier` + `shared_preferences`,
key `'notes'`, list bất biến + `notifyListeners()` ngay + `_persist()`
sau):
- `addNote`, `updateNote`, `deleteNote` (xóa hẳn).
- `archiveNote`/`unarchiveNote` (đơn lẻ) và `archiveMany`/`unarchiveMany`
  (hàng loạt, cho multi-select) — chỉ đổi cờ `archived`, KHÔNG xóa dữ liệu.
- `archiveByDateRange(from, to)` — lưu trữ mọi ghi chú có `startDate` nằm
  trong khoảng, trả về số lượng đã lưu trữ.
- `notes`/`activeNotes`/`archivedNotes` (getter lọc theo `archived`).
- `notesOn(date, {includeArchived = false})` — dùng ở cả ô lịch lẫn popup
  chi tiết ngày; quét tuyến tính (số ghi chú cá nhân dự kiến nhỏ, không cần
  đánh index theo ngày).

### `NoteFormDialog` dùng chung — `app/lib/widgets/note_form_dialog.dart`
`showNoteFormDialog({context, initialDate, existing, onSubmit})` — theo
mẫu `_ProfileFormDialog` (gộp thêm/sửa qua `existing: Note?`), nhưng
**public** (không phải private của 1 file) vì dùng ở cả 2 nơi: popup chi
tiết ngày (`month_grid_screen.dart`) và màn Ghi chú (`notes_screen.dart`).
Form: nội dung, ngày bắt đầu (tái dùng `showVnDatePicker`), và
`SegmentedButton` 3 lựa chọn lặp lại (không/tháng/năm) kèm ô nhập số N.

### Tích hợp vào lưới lịch — `app/lib/features/month_grid/month_grid_screen.dart`
- `_DayCell`: nếu `AppSettings.showNotesOnGrid` bật (mặc định `true`) và
  có ghi chú khớp ngày (`NoteStore.notesOn(date)`), thêm 1 dòng `Text` nhỏ
  (8sp, `maxLines: 1, overflow: TextOverflow.ellipsis` — Flutter tự cắt
  "..." nếu dài, không cần tự viết logic rút gọn) vào cuối `Column`
  content của ô, key `'day-note-preview'`. Đây là **text**, không phải
  icon — khác hẳn cách Thái Tuế đánh dấu (icon), theo đúng yêu cầu người
  dùng.
- `_DayDetailSheet`: thêm section "Ghi chú" sau section Thái Tuế — liệt kê
  ghi chú khớp `date` (kể cả các lần lặp lại, không chỉ đúng `startDate`),
  mỗi dòng có nút sửa/xóa (xóa có `AlertDialog` xác nhận), cộng 1 nút
  "+ Thêm ghi chú" luôn hiện (kể cả khi chưa có ghi chú nào cho ngày đó)
  mở `showNoteFormDialog` với `initialDate: date`. Đây là nơi **thêm/sửa
  nhanh 1 ghi chú cho 1 ngày cụ thể** — theo đúng yêu cầu người dùng, không
  cần vào tab Ghi chú riêng.

### Màn "Ghi chú" — `app/lib/features/notes/notes_screen.dart`
Tab thứ 6 trên bottom nav (`app/lib/app.dart`, đặt ngay sau "Lịch"), dùng
để quản lý TOÀN BỘ ghi chú (khác popup chi tiết ngày — chỉ thao tác nhanh
cho 1 ngày):
- 2 tab con (`TabController`, `physics: NeverScrollableScrollPhysics` —
  không vuốt, chỉ chuyển qua `TabBar`): "Đang hoạt động" / "Đã lưu trữ".
- Mỗi dòng ghi chú: nội dung, ngày bắt đầu + mô tả lặp lại, nút sửa/xóa,
  nút lưu trữ (tab hoạt động) hoặc khôi phục (tab lưu trữ).
- **Chọn nhiều** (long-press 1 dòng bật chế độ chọn, checkbox hiện ở mọi
  dòng, AppBar đổi thành đếm số đã chọn + nút hành động hàng loạt — "Lưu
  trữ đã chọn"/"Khôi phục đã chọn" tùy tab). Rời tab tự thoát chế độ chọn
  (qua `TabController.addListener` + `indexIsChanging`).
- **Lưu trữ theo khoảng ngày**: icon riêng trên AppBar (khi không ở chế độ
  chọn) mở dialog chọn 2 mốc ngày (tái dùng `showVnDatePicker` 2 lần), xác
  nhận thì gọi `archiveByDateRange`, báo số lượng qua `SnackBar`.
- FAB "+" (chỉ hiện ở tab hoạt động) mở `showNoteFormDialog` thêm ghi chú
  mới, mặc định ngày hôm nay.

### Cờ ẩn/hiện ghi chú trên lịch — `AppSettings` + `SettingsScreen`
`AppSettings.showNotesOnGrid` (mặc định `true`) — theo đúng pattern các cờ
Thái Tuế hiện có: **không persist**, reset khi tắt app (nhất quán với toàn
bộ `AppSettings`, không tự ý thêm hạ tầng lưu riêng cho 1 cờ). 1
`SwitchListTile` mới ở `SettingsScreen`. Cờ này **chỉ ảnh hưởng preview
text trên ô lịch** — popup chi tiết ngày luôn liệt kê ghi chú bất kể cờ
này bật/tắt.

### Bẫy khi viết test
- `WidgetTester.enterText` trên field có `onChanged` cập nhật điều kiện
  submit đôi khi cần thêm `await tester.pump()` tường minh trước khi tap
  nút submit — nếu không, nút có thể vẫn ở trạng thái "disabled" của frame
  trước tại thời điểm tap (đã gặp lại y hệt bẫy này từ vòng sửa/xóa hồ sơ
  trước, xem `sua-xoa-ho-so-birth-lunar-year.md`).
- `TabBarView(children: [...])` (không phải `.builder`) build gần như đồng
  thời CẢ 2 trang tab cùng lúc (không lazy như tưởng) — 1 ghi chú chỉ tồn
  tại đúng 1 trong 2 danh sách (hoạt động/lưu trữ) tại 1 thời điểm nên
  `find.text(nội dung)` không bị nhập nhằng, nhưng **tương tác** (tap) vào
  nội dung của tab không đang hiển thị vẫn cần chuyển tab trước (nằm ngoài
  vùng nhìn thấy dù đã được build).
- Màn có 2+ `Scrollable` cùng lúc (VD `PageView` vuốt tháng của
  `MonthGridScreen` lồng bên trong 1 `SingleChildScrollView` của bottom
  sheet, cộng `GridView` "Can Chi giờ" lồng bên trong sheet) khiến
  `WidgetTester.scrollUntilVisible` (mặc định tìm đúng 1 `Scrollable`) ném
  lỗi "Too many elements" — dùng `WidgetTester.ensureVisible` thay thế
  (tự tìm đúng ancestor cần cuộn, không cần chỉ định `scrollable`).
  `scrollUntilVisible` cũng có thể dừng sớm khi mục tiêu mới chỉ "một phần"
  vào vùng nhìn thấy (không đủ để tap trúng tâm) — `ensureVisible` xử lý
  đúng cả trường hợp này.
- Thêm nội dung mới vào ô lịch/danh sách cài đặt có thể đẩy các phần tử
  "hiện luôn không cần cuộn" trước đó ra ngoài vùng dựng sẵn ban đầu của
  `ListView`/`Sliver` — lặp lại đúng bẫy đã gặp ở banner About screen vòng
  trước, phải rà lại toàn bộ test cũ dùng chung màn bị ảnh hưởng
  (`settings_screen_test.dart`).

## Nguồn
- [wiki/sessions/2026-07-06-tinh-nang-ghi-chu.md](../../sessions/2026-07-06-tinh-nang-ghi-chu.md)

_Cập nhật lần cuối: 2026-07-06_
