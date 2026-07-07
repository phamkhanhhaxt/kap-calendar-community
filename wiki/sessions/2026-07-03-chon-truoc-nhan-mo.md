# 2026-07-03 — Đổi tương tác ô lịch: chọn trước, nhấn lại mới mở chi tiết

## Người dùng yêu cầu / quyết định gì
- Ô lịch trong tab "Lịch" hiện nhấn 1 lần là mở ngay bottom sheet chi tiết —
  người dùng muốn: nhấn 1 lần chỉ **đánh dấu khung vuông** quanh ô (chọn),
  nhấn tiếp mới mở popup.
- Claude đề xuất ban đầu dùng `onDoubleTap` (double-tap gesture của
  Flutter) — người dùng từ chối, yêu cầu đơn giản hơn: "nhấn 2 lần" không
  cần đúng nhịp thời gian như double-tap thật, chỉ cần nhấn 1 lần có ô
  vuông, nhấn lại vào đúng ô vuông đó thì hiện popup.
- Người dùng yêu cầu thêm: lưu lại cách thiết kế tương tác này vào wiki để
  sau này Claude có thể gợi ý áp dụng lại ở chỗ khác.

## Claude đã làm gì
- `month_grid_screen.dart`:
  - `_MonthGridScreenState` thêm state `DateTime? _selectedDate` + method
    `_handleDayTap(date)`: nếu `date` đã là `_selectedDate` thì mở bottom
    sheet (`_showDayDetail`), ngược lại chỉ `setState` chọn ô đó.
  - `_showDayDetail` giờ tự `setState` chọn ngày trước khi mở sheet, và
    dùng `.then()` trên `Future` của `showModalBottomSheet` để **bỏ chọn
    khi sheet đóng** (dù đóng bằng cách nào) — tránh bug: nếu không reset,
    lần nhấn tiếp theo vào đúng ô đó sẽ mở ngay lập tức (vì code còn nhớ
    trạng thái "đã chọn" từ trước), không khớp trực giác người dùng.
  - `_DayCell` thêm field `isSelected`, bọc nội dung trong 1 `Container`
    luôn tồn tại (key `day-frame-<y>-<m>-<d>`, tách với key `InkWell` cũ)
    có `border: isSelected ? Border.all(...) : null`.
- Test: viết `_tapTwiceToOpen` helper (tap 2 lần liên tiếp, không cần đúng
  nhịp double-tap) thay cho tất cả 11 chỗ trong
  `month_grid_screen_test.dart` đang tap 1 lần rồi kỳ vọng bottom sheet mở
  ngay. Thêm 1 test mới riêng cho hành vi chọn (nhấn 1 lần → khung hiện,
  chưa mở; nhấn ô khác → khung chuyển; nhấn lại đúng ô đang chọn → mở).
- Phát hiện + sửa bug lúc viết test: nếu không reset `_selectedDate` khi
  đóng sheet, `_tapTwiceToOpen` gọi lần 2 trong cùng 1 test (sau khi đã mở
  sheet 1 lần và đóng lại) sẽ mở sheet ngay ở tap đầu tiên rồi tap thứ 2 rơi
  vào sheet/backdrop — có thể đóng nhầm sheet vừa mở. Sửa bằng cách reset
  `_selectedDate = null` khi sheet đóng (xem code ở trên).
- Wiki: trang mới
  [pages/decisions/ui-interaction-patterns.md](../pages/decisions/ui-interaction-patterns.md)
  ghi lại pattern "chọn trước, nhấn lại mới thực thi" — lý do không dùng
  double-tap, cách áp dụng, cách test, khi nào nên dùng lại. Cập nhật
  `pages/features/app-ui.md` (mục lưới lịch tháng) trỏ tới trang pattern
  mới.
- Kiểm chứng: `flutter analyze` sạch, `flutter test` app 30/30 pass
  (29 cũ + 1 test mới), `dart test` engine 44/44 pass (không đổi).
- Commit + push `develop` tự động theo quy ước đã có.

## Xác nhận
Người dùng duyệt plan qua plan mode (điều chỉnh giữa chừng: bỏ double-tap,
đổi sang "nhấn 2 lần" đơn giản). Chưa có xác nhận "chạy tốt" trên thiết bị
thật cho riêng thay đổi này tại thời điểm ghi.
