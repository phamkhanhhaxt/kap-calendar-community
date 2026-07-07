# 2026-07-02 — Thiết lập tài liệu nghiên cứu ban đầu

## Người dùng yêu cầu / quyết định gì
Người dùng gửi một tài liệu tổng hợp nghiên cứu chi tiết về lịch âm dương Việt Nam:
bản chất âm dương lịch, ngày Sóc (synodic vs sidereal month), tiết khí/trung khí và
quy tắc tháng nhuận theo thuật toán Hồ Ngọc Đức, lý do neo mốc vào Đông Chí/tháng 11,
lịch sử múi giờ Việt Nam (và sự kiện Tết Mậu Thân 1968), True Solar Time / Equation
of Time cho giờ Tý/Ngọ, hệ Can Chi, và danh sách yêu cầu ghim cho việc xây app lịch
âm sau này (dùng astronomy-engine/VSOP87, đối chiếu thuật toán Hồ Ngọc Đức).

Ban đầu yêu cầu bị hiểu nhầm là "bắt đầu xây app ngay" — người dùng làm rõ đây mới chỉ
là giai đoạn trao đổi kiến thức, sau đó yêu cầu cụ thể: lưu tài liệu vào repo trước.

## Claude đã làm gì
- Kiểm tra repo `calendar`: hoàn toàn trống, chưa có commit nào.
- Tạo file `docs/lich-am-nghien-cuu.md` chứa nguyên văn tài liệu (tiếng Việt, Markdown).
- `git add`, commit ("Add lunar calendar research notes"), push lên branch
  `claude/hello-8bkcaa` (commit gốc `f121c67`).

## Xác nhận
Người dùng duyệt kế hoạch qua ExitPlanMode và không phản hồi lỗi sau khi xem kết quả
push; chuyển sang yêu cầu tiếp theo (thiết lập wiki bộ nhớ) — coi như xác nhận hoàn tất.
