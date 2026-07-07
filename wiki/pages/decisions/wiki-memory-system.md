# Hệ thống wiki bộ nhớ dự án

Dự án dùng mô hình "LLM Wiki" của Andrej Karpathy để lưu bộ nhớ liên phiên trong
thư mục `wiki/`, giúp các phiên sau không phải dựng lại ngữ cảnh từ đầu.

## Nội dung

- Nguồn cảm hứng: gist Andrej Karpathy `442a6bf555914893e9891c11519de94f` — mô hình
  3 lớp Raw Sources (bất biến) → Wiki (LLM tổng hợp, luôn cập nhật, liên kết chéo) →
  Schema (quy ước), cộng `index.md` (danh mục) + `log.md` (nhật ký append-only), 3 quy
  trình Ingest/Query/Lint.
- Áp dụng cho dự án này tại `wiki/`: xem đầy đủ quy ước và quy trình ở
  [wiki/SCHEMA.md](../../SCHEMA.md).
- **Trigger Ingest**: tự động — Claude tự nhận biết khi người dùng xác nhận trong hội
  thoại rằng code/thay đổi đã chạy tốt (đa dạng cách diễn đạt, VN/EN) — kèm lệnh dự
  phòng thủ công `/luu-wiki` (skill tại `.claude/skills/luu-wiki/SKILL.md`) phòng khi
  Claude bỏ sót.
- Chỉ dẫn kích hoạt tự động được đặt ở `CLAUDE.md` (root) vì đó là file Claude Code
  luôn tự đọc đầu mỗi phiên.
- Thư mục `docs/` (tài liệu nguồn do người dùng cung cấp, ví dụ
  `docs/lich-am-nghien-cuu.md`) tách biệt với `wiki/` (do Claude tổng hợp) — không
  trộn lẫn hai vai trò.
- Thay đổi trong `wiki/` không tự commit riêng — gộp vào lần commit code tiếp theo mà
  người dùng chủ động yêu cầu, tuân theo quy tắc chung "chỉ commit khi được yêu cầu".

## Nguồn
- [wiki/sessions/2026-07-02-thiet-lap-wiki-memory.md](../../sessions/2026-07-02-thiet-lap-wiki-memory.md)

_Cập nhật lần cuối: 2026-07-02_
