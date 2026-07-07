# 2026-07-02 — Thiết lập hệ thống wiki bộ nhớ dự án

## Người dùng yêu cầu / quyết định gì
Người dùng chia sẻ gist của Andrej Karpathy (`442a6bf555914893e9891c11519de94f`) mô tả
mô hình "LLM Wiki" — 3 lớp Raw Sources / Wiki / Schema, cộng `index.md` + `log.md`,
3 quy trình Ingest/Query/Lint — và muốn dựng một thư mục bộ nhớ theo mô hình này: sau
mỗi phiên làm việc đã xác nhận chạy tốt, mọi thông tin người dùng nhập và những gì
Claude đã sửa được tổng hợp và lưu tối ưu (không phải dump thô), để phiên sau không
phải dựng lại ngữ cảnh từ đầu.

Quyết định qua AskUserQuestion:
- Cơ chế kích hoạt: **tự động** (Claude tự nhận biết khi được xác nhận "chạy tốt")
  **kèm lệnh dự phòng thủ công** `/luu-wiki`.
- Giữ **đủ 3 lớp** theo đúng gist (không rút gọn còn 2 lớp).
- Đặt tên thư mục gốc là **`wiki/`** (không phải `memory/`).

## Claude đã làm gì
- Tạo `CLAUDE.md` ở root: mô tả dự án + chỉ dẫn đọc `wiki/index.md` đầu phiên, thực
  hiện Ingest cuối phiên khi được xác nhận "chạy tốt", không tự commit riêng cho wiki.
- Tạo `wiki/SCHEMA.md`: quy ước đặt tên, cấu trúc thư mục, template trang/session,
  quy trình Ingest/Query/Lint chi tiết.
- Tạo cấu trúc `wiki/sessions/`, `wiki/pages/{decisions,domain,features,open-questions}/`.
- Bootstrap 2 session đầu tiên (file này + `2026-07-02-thiet-lap-du-an.md`) và 2 trang
  quyết định: `wiki/pages/decisions/tech-stack.md`,
  `wiki/pages/decisions/wiki-memory-system.md`.
- Tạo `wiki/index.md`, `wiki/log.md`.
- Tạo skill dự án `.claude/skills/luu-wiki/SKILL.md` làm lệnh dự phòng thủ công.

## Xác nhận
Đang chờ người dùng xác nhận sau khi xem cấu trúc — session này được ghi trước như một
phần của chính việc bootstrap hệ thống (tự tham chiếu).
