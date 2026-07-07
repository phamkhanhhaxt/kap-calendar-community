# 2026-07-03 — Đa hồ sơ cá nhân (lưu trữ) + đánh dấu Thái Tuế

## Người dùng yêu cầu / quyết định gì
- Màn Hồ sơ cần hỗ trợ **nhiều người**, **lưu lại được** (trước đó chỉ 1
  người, mất khi tắt app), có **bật/tắt** từng người (không xóa) để theo dõi
  Thái Tuế trên lịch.
- Ban đầu người dùng còn muốn cả đánh dấu "ngày Tuyệt Mệnh"; sau khi Claude
  nghiên cứu domain và báo không tìm được cách tính chuẩn cho Tuyệt Mệnh
  theo **ngày** (Bát Trạch Du Niên chỉ có công thức cho hướng nhà/phòng),
  người dùng chốt: **chỉ làm Thái Tuế theo năm** ở phiên này, để phần ngày
  lại cho sau (cùng lúc với việc "đánh dấu ngày" đã hoãn ở vòng góp ý UX
  trước).
- Cách tính Thái Tuế: theo **tứ hành xung** (3 nhóm 4 Chi) — đơn giản hơn bộ
  5 loại Trực/Xung/Hại/Phá/Hình Thái Tuế đã nghiên cứu trước đó, theo yêu
  cầu rút gọn của người dùng.
- Người dùng đặt thêm 1 quy ước làm việc mới: **từ nay code tự động commit +
  push khi làm xong 1 việc và test pass** (thay quy tắc cũ "chỉ commit khi
  được bảo"), làm cùng lúc với việc lưu wiki.

## Claude đã làm gì
- Engine (`packages/lunar_engine`): thêm `isTuHanhXung(chiA, chiB)` ở
  `lib/src/canchi/tu_hanh_xung.dart` — 3 nhóm hardcode theo chỉ số Chi (Tứ
  Sinh, Tứ Bại/Đào Hoa, Tứ Mộ/Tứ Khố), export qua barrel. Test riêng
  `test/tu_hanh_xung_test.dart` (5 test: mọi cặp cùng nhóm, khác nhóm, trùng
  Chi).
- Thêm dependency `shared_preferences` cho app.
- Model `Profile` (`app/lib/models/profile.dart`) + `ProfileStore extends
  ChangeNotifier` (`app/lib/settings/profile_store.dart`) — load/lưu danh
  sách hồ sơ dạng JSON qua `shared_preferences`, method `addProfile`,
  `toggleEnabled` (không có method xóa — đúng yêu cầu).
- `app.dart`: đổi `ChangeNotifierProvider` đơn thành `MultiProvider`, thêm
  `ProfileStore()..load()`.
- Viết lại `ProfileScreen` thành danh sách nhiều hồ sơ (`ListView` + `Switch`
  bật/tắt mỗi dòng + dialog "+" thêm hồ sơ mới, tái dùng pattern validate
  năm sinh/`SegmentedButton<Gender>` từ bản cũ).
- `month_grid_screen.dart`: thêm hàm `_profilesPhamThaiTue` (dùng
  `isTuHanhXung` so Chi năm hiện tại với Chi năm sinh từng hồ sơ đã bật).
  `_DayCell` hiện icon cảnh báo nhỏ nếu có hồ sơ phạm Thái Tuế năm đó;
  `_DayDetailSheet` thêm section "Thái Tuế" liệt kê tên hồ sơ liên quan.
- Test: viết lại `profile_screen_test.dart` (danh sách nhiều người, thêm,
  toggle), thêm `test/settings/profile_store_test.dart` (round-trip qua
  `SharedPreferences.setMockInitialValues`), thêm 1 test Thái Tuế trong
  `month_grid_screen_test.dart` (hồ sơ sinh 1990 (Ngọ), năm 2020 (Tý) cùng
  nhóm Tứ Bại → phạm Thái Tuế, tắt hồ sơ thì hết đánh dấu).
- Sự cố trong lúc làm: quên mock `SharedPreferences` trong
  `month_grid_screen_test.dart` khiến `flutter test` treo (gọi
  `addProfile`→`_persist()`→`SharedPreferences.getInstance()` trên platform
  channel không có handler trong test) — phải kill tiến trình và thêm
  `SharedPreferences.setMockInitialValues({})` vào `setUp` mới hết treo.
- Kết quả kiểm chứng: `dart test` engine 37/37 pass (32 cũ + 5 mới),
  `flutter test` app 18/18 pass, `flutter analyze` sạch.
- Cập nhật `CLAUDE.md` + `wiki/pages/decisions/collaboration-workflow.md`:
  ghi nhận quy ước mới — code tự động commit+push lên `develop` khi xong
  việc và test pass (không cần người dùng bảo "commit" nữa).
- Commit + push code lên `develop` theo quy ước mới này (không tự merge
  `master`/build APK).

## Xác nhận
Người dùng phê duyệt phạm vi qua plan mode (đồng ý bỏ phần "ngày Tuyệt
Mệnh", chỉ làm Thái Tuế theo tứ hành xung) và chủ động đặt quy tắc tự động
commit khi test pass — chưa có xác nhận "chạy tốt" trên thiết bị thật cho
riêng tính năng này tại thời điểm ghi (sẽ bổ sung khi người dùng test và
xác nhận).
