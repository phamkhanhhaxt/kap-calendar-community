# Calendar — App Lịch Âm Việt Nam

Dự án xây dựng app lịch âm dương Việt Nam độ chính xác cao (tính điểm Sóc, tiết khí,
tháng nhuận theo thuật toán Hồ Ngọc Đức, lịch sử múi giờ VN, Can Chi). Tài liệu tham
khảo gốc: `docs/lich-am-nghien-cuu.md`.

## Repo này là bản community (public)

Từ 2026-07-07: dự án tách thành 2 repo độc lập — repo này (`kap-calendar-community`,
public) và `kap-calendar-pro` (private, tính năng nâng cao riêng). Code chung sửa
ở repo nào cũng được, đồng bộ **một chiều** `community → pro` (không bao giờ ngược
lại). Chi tiết/quy ước merge: `wiki/pages/decisions/repo-split.md`.

## Wiki bộ nhớ dự án

Dự án dùng mô hình "LLM Wiki" (Andrej Karpathy) để lưu bộ nhớ liên phiên trong
thư mục `wiki/`. Quy ước và quy trình đầy đủ nằm ở `wiki/SCHEMA.md` — đọc file đó
trước khi thao tác với `wiki/`.

**Đầu mỗi phiên**: đọc `wiki/index.md` trước khi bắt tay vào việc, để nắm lại
ngữ cảnh/quyết định của các phiên trước. Đọc thêm các trang liên quan trong
`wiki/pages/` nếu chủ đề khớp với yêu cầu hiện tại.

**Cuối mỗi phiên có xác nhận chạy tốt**: ngay khi người dùng xác nhận trong hội
thoại rằng code/thay đổi đã chạy tốt (các cụm như "ok", "chạy tốt", "hoạt động tốt",
"được rồi", "done", v.v., cả tiếng Việt lẫn tiếng Anh), thực hiện quy trình **Ingest**
mô tả ở `wiki/SCHEMA.md` trước khi kết thúc lượt trả lời đó — không cần người dùng
yêu cầu riêng. Nếu bỏ sót, người dùng có thể gọi `/luu-wiki` để kích hoạt thủ công.

**Cập nhật (2026-07-03)**: thay đổi trong `wiki/` được **tự do commit + push riêng**
ngay khi hoàn thành 1 tính năng/mốc công việc, không cần đợi người dùng yêu cầu.
Chi tiết/lý do xem `wiki/pages/decisions/collaboration-workflow.md`.

**Cập nhật (2026-07-03, lần 2)**: **code cũng tự động commit + push** (lên
`develop`) ngay khi 1 việc/tính năng làm xong VÀ toàn bộ test liên quan
(engine `dart test` + app `flutter test`, cộng `flutter analyze` sạch) đều
pass — không cần người dùng chủ động bảo "commit" nữa (thay thế quy tắc cũ
"chỉ commit khi được bảo"). Làm cùng lúc với wiki Ingest ở trên. Nếu test
KHÔNG pass thì không commit, báo lỗi cho người dùng trước.
