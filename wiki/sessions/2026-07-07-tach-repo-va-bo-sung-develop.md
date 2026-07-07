# 2026-07-07 — Tách repo từ phamkhanhhaxt/calendar, phát hiện bỏ sót nhánh develop

## Người dùng yêu cầu / quyết định gì
Tách `phamkhanhhaxt/calendar` thành 2 repo độc lập: `kap-calendar-community`
(public) và `kap-calendar-pro` (private), mỗi repo 1 commit khởi tạo (không
mang lịch sử cũ), nhánh `develop`/`master` giữ đúng quy ước gốc. Sau đó
người dùng hỏi lại vì thấy thiếu 2 tính năng (Hồ sơ sửa/xóa, Ghi chú) mà
họ nhớ đã yêu cầu/xác nhận xong trước đó.

## Claude đã làm gì
- Tạo snapshot ban đầu từ nhánh khớp `origin/master` của repo gốc — **lỗi**:
  không kiểm tra `origin/develop`, vốn đã đi trước `master` đúng 3 commit
  (làm ngày 2026-07-06) gồm 2 tính năng người dùng nhắc tới.
- Sau khi người dùng chỉ ra, kiểm tra lại và xác nhận: không phải nhớ nhầm,
  đúng là 2 commit thật (`0d782a3`, `7e35146`) tồn tại trên `develop` gốc
  nhưng bị bỏ sót lúc tách.
- Cherry-pick `0d782a3` + `7e35146` từ `phamkhanhhaxt/calendar` (remote tạm
  `calendar-origin`, gỡ sau khi xong) lên `develop` của cả 2 repo mới —
  community sạch hoàn toàn (chỉ auto-merge `wiki/index.md`).
- File đã sửa: xem chi tiết trong 2 commit cherry-pick (`Cho sửa/xóa hồ sơ,
  nhập đủ ngày sinh hoặc chỉ năm...`, `Thêm tính năng Ghi chú...`).
- Commit: `4c57e67` (develop), sau đó fast-forward `master` → `4c57e67`, kích
  hoạt CI build APK thành công.

## Xác nhận
"ngon rồi đấy" (sau khi build CI cả 2 repo chạy xong thành công).
