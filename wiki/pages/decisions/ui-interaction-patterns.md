# Pattern tương tác UI: "chọn trước, nhấn lại mới thực thi"

Pattern chung cho các hành động "nặng" (mở popup, điều hướng, thao tác khó
hoàn tác) trên danh sách/lưới — nhấn 1 lần chỉ chọn (feedback nhẹ, VD khung
viền), nhấn lại đúng mục **đang được chọn** mới thực thi hành động thật.

## Nội dung

### Vấn đề
Màn lưới lịch tháng (`MonthGridScreen`) ban đầu: nhấn 1 lần vào 1 ô là mở
ngay bottom sheet chi tiết ngày. Người dùng thấy dễ nhấn nhầm/mở popup
ngoài ý muốn khi lướt ngón tay qua lưới, muốn có 1 bước "xác nhận nhẹ"
trước khi mở.

### Vì sao KHÔNG dùng double-tap gesture của Flutter
Cách "hiển nhiên" là dùng `onDoubleTap` (2 lần chạm liên tiếp trong
`kDoubleTapTimeout` ~300ms). Đã đề xuất nhưng người dùng từ chối: double-tap
đòi hỏi 2 lần chạm đúng nhịp thời gian, không tự nhiên bằng việc chỉ cần
"nhấn 2 lần" không giới hạn thời gian. Ngoài ra khi 1 widget có cả `onTap`
và `onDoubleTap`, Flutter phải trễ ~300ms sau lần chạm đầu để phân biệt 2
gesture — độ trễ này không tránh được nếu dùng double-tap thật.

### Pattern đã chọn: state "đang chọn" + rẽ nhánh trong `onTap`
Không dùng gesture đặc biệt nào — vẫn chỉ 1 `onTap` bình thường. Widget cha
(nơi giữ danh sách/lưới) lưu 1 state "mục đang được chọn" (VD `DateTime?
_selectedDate`). Khi nhấn vào 1 mục:
- Nếu mục đó **chưa** được chọn → chỉ đổi state sang chọn mục này (hiện
  feedback nhẹ, VD khung viền `Border.all(...)` quanh mục), KHÔNG thực thi
  gì thêm.
- Nếu mục đó **đã đang** được chọn (tức đây là lần nhấn thứ 2 liên tiếp vào
  đúng mục này, không giới hạn thời gian chờ) → thực thi hành động thật
  (VD mở bottom sheet).
- Nhấn vào 1 mục khác trong khi đang có mục khác được chọn → chuyển state
  sang mục mới (giống hệt lần nhấn đầu), không thực thi gì.

**Quan trọng**: đặt logic rẽ nhánh này ở widget CHA (nơi giữ state), không
đặt trong widget con hiển thị từng mục (con chỉ nhận `isSelected` + 1
callback `onTap` duy nhất, không tự quyết định hành vi) — giữ widget con
thuần hiển thị (dumb widget), dễ test độc lập.

**Sau khi hành động thật thực thi xong** (VD bottom sheet đóng lại, dù đóng
bằng cách nào — vuốt xuống, bấm back, gọi `Navigator.pop()` thủ công), nên
reset state "đang chọn" về `null` (dùng `.then()` trên `Future` mà
`showModalBottomSheet`/`showDialog` trả về). Lý do: nếu không reset, lần
sau nhấn lại đúng mục đó sẽ **mở ngay lập tức** (vì code vẫn coi mục đó
"đang được chọn" từ trước) thay vì cần chọn lại — vừa gây bug tinh vi khi
viết test (nhấn 2 lần như thường lệ nhưng lần 2 vô tình rơi vào bottom sheet
vừa mở, dễ đóng nhầm sheet), vừa không khớp trực giác người dùng (khung chọn
NHÌN đã biến mất khi đóng popup, nhưng logic bên trong vẫn coi là đang chọn).

### Khi nào nên dùng lại pattern này
Khi có 1 hành động "nặng" (mở popup, điều hướng sang màn khác, xóa dữ liệu)
gắn trên 1 mục trong danh sách/lưới hay bị nhấn nhầm, mà KHÔNG muốn dùng
dialog xác nhận rườm rà ("Bạn có chắc chắn?") — pattern này cho 1 bước xác
nhận "rẻ" hơn (chỉ cần nhấn thêm 1 lần đúng chỗ), trực quan hơn nhờ có
feedback hình ảnh ngay (khung viền) trước khi hành động thật xảy ra.

### Cách test
Vì không dùng gesture đặc biệt, test chỉ cần gọi `tester.tap` 2 lần liên
tiếp (có `tester.pump()` nhẹ ở giữa để state kịp cập nhật `isSelected`),
không cần quan tâm khoảng cách thời gian như test double-tap thật. Xem ví
dụ `_tapTwiceToOpen` trong
`app/test/features/month_grid_screen_test.dart`.

## Nguồn
- [wiki/sessions/2026-07-03-chon-truoc-nhan-mo.md](../../sessions/2026-07-03-chon-truoc-nhan-mo.md)

_Cập nhật lần cuối: 2026-07-03_
