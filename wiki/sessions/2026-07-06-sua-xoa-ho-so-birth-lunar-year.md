# 2026-07-06 — Sửa/xóa hồ sơ, ngày sinh đầy đủ hoặc chỉ năm, miễn trừ trách nhiệm About

## Người dùng yêu cầu / quyết định gì
- Đổi lại quyết định cũ (2026-07-03: "chỉ bật/tắt, không xóa") — người dùng
  giờ muốn **sửa** và **xóa** hồ sơ.
- Cho nhập **đầy đủ ngày/tháng/năm sinh** (dương lịch) HOẶC **chỉ nhập
  năm** (cho người già không nhớ ngày sinh cụ thể). Lý do kỹ thuật người
  dùng nêu: cùng 1 năm dương lịch vẫn có thể ứng với 2 năm ÂM LỊCH khác
  nhau (VD sinh đầu tháng 1 dương, trước Tết, thuộc năm âm lịch trước) —
  ảnh hưởng trực tiếp đến Chi năm sinh dùng để tính Thái Tuế.
- Thêm 1 banner miễn trừ trách nhiệm ở đầu màn "Giới thiệu": nội dung tử
  vi/phong thủy trong app là quan điểm cá nhân người phát triển, không có
  giá trị khoa học, người phát triển miễn trừ trách nhiệm — người dùng nhờ
  Claude viết lại câu chữ cho khéo.

## Claude đã làm gì
- `Profile` (`app/lib/models/profile.dart`): thêm `birthMonth`/`birthDay`
  (nullable — cùng `null` là "chỉ nhớ năm sinh", cùng khác `null` là "biết
  đủ ngày sinh", không có trạng thái chỉ biết 1 trong 2). Thêm getter
  `hasFullBirthDate` và `birthLunarYear` (quy đổi qua `solarToLunar` nếu
  biết đủ ngày, ngược lại dùng thẳng `birthYear`). Giữ `copyWith({bool?
  enabled})` tối giản như cũ (không mở rộng thêm tham số) vì luồng sửa hồ
  sơ dựng `Profile` mới trực tiếp, không cần `copyWith` phức tạp hơn.
- `ProfileStore`: thêm `updateProfile(Profile)` và `deleteProfile(String
  id)`.
- `month_grid_screen.dart`: đổi đúng 2 chỗ `yearCanChiIndex(p.birthYear)`
  → `yearCanChiIndex(p.birthLunarYear)` trong `_profilesXungKhacChi` và
  `_profilesThaiTueNam` — đây là điểm duy nhất quyết định Chi năm sinh dùng
  cho Thái Tuế ở mọi cấp độ. Không đổi `cungPhi()` (Cung Phi vẫn đúng quy
  ước dùng năm dương lịch).
- `ProfileScreen`: viết lại `_ProfileFormDialog` dùng chung cho thêm/sửa
  (`existing: Profile?`), có `SwitchListTile` "Chỉ nhớ năm sinh" (mặc định
  tắt — ưu tiên ngày đầy đủ) chuyển đổi giữa `showVnDatePicker` (tái dùng
  từ vòng trước) và ô nhập năm cũ. `_ProfileTile.trailing` thêm 2
  `IconButton` sửa/xóa trước `Switch`, xóa có `AlertDialog` xác nhận.
- `about_screen.dart`: thêm banner đầu `ListView` (không phải
  `ExpansionTile` — luôn hiện ngay), nội dung: "Lưu ý: các nội dung liên
  quan tử vi, phong thủy trong app (Thái Tuế, Cung Phi Bát Trạch, Nạp
  Âm...) chỉ mang tính tham khảo dân gian, thể hiện góc nhìn cá nhân của
  người phát triển — không phải kết luận đã được khoa học kiểm chứng...".
- Test: viết lại `profile_screen_test.dart` (thêm qua ngày đầy đủ, thêm qua
  chỉ-năm, sửa, xóa có xác nhận); thêm `updateProfile`/`deleteProfile` vào
  `profile_store_test.dart`; thêm 1 test banner vào `about_screen_test.dart`
  (phải scroll tới "Lịch sử múi giờ Việt Nam" trước khi thao tác, vì banner
  mới đẩy mục đó ra ngoài vùng dựng sẵn ban đầu của `ListView`); thêm 1
  test minh họa `birthLunarYear` vào `month_grid_screen_test.dart` (hồ sơ
  sinh 20/1/2021 dương lịch — âm lịch 8/12/2020 — Thái Tuế phải tính theo
  Chi năm 2020, không phải Chi năm 2021 ghi trên hồ sơ).

## Bẫy gặp phải khi viết test
- `WidgetTester.enterText` trên `TextField` có `onChanged` cập nhật state
  điều kiện submit (`_canSubmit`) đôi khi cần thêm 1 `await tester.pump()`
  tường minh ngay sau đó trước khi tap nút submit — nếu không, nút vẫn có
  thể còn ở trạng thái `disabled` của frame trước tại thời điểm tap, khiến
  dialog không đóng và mọi thao tác sau đó thất bại dây chuyền (dễ nhầm
  tưởng là lỗi ở bước sau, phải cô lập test bằng debug harness riêng mới
  thấy đúng bước gây lỗi).
- Thêm nội dung dài (banner) vào đầu 1 `ListView` có thể đẩy các phần tử
  vốn "hiện luôn không cần cuộn" ra ngoài vùng dựng sẵn ban đầu (cache
  extent mặc định của Sliver) — test trước đó không cuộn vẫn qua, sau khi
  thêm banner phải thêm `scrollUntilVisible` mới tìm thấy.

## Kiểm chứng
- `flutter analyze`: sạch. `flutter test` app: 46 test pass (44 cũ + ~9 mới
  trừ đi việc gộp/rewrite 1 số test cũ trong `profile_screen_test.dart`).
  `dart test` engine: 44/44 pass, không đổi (không sửa `lunar_engine`).
- Cập nhật `wiki/pages/features/profile-thai-tue.md` (đánh dấu quyết định
  cũ "không xóa" đã bị thay thế, thêm mục sửa/xóa + `birthLunarYear`) và
  `wiki/pages/features/app-ui.md` (thêm banner About).
- Commit + push `develop` tự động theo quy ước đã có (test pass là commit).

## Xác nhận
Plan được duyệt qua Plan Mode (ExitPlanMode, không sửa đổi gì). Chưa có
xác nhận "chạy tốt" trên thiết bị thật cho riêng vòng này tại thời điểm
ghi.
