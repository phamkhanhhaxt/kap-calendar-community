---
name: luu-wiki
description: Chạy thủ công quy trình Ingest của wiki bộ nhớ dự án (wiki/) — tổng hợp phiên làm việc hiện tại vào wiki/sessions/ và wiki/pages/, cập nhật wiki/index.md và wiki/log.md. Dùng khi Claude bỏ sót việc tự động lưu sau khi được xác nhận code chạy tốt, hoặc muốn lưu giữa chừng phiên.
---

Thực hiện đúng quy trình **Ingest** mô tả tại `wiki/SCHEMA.md`:

1. Đọc `wiki/SCHEMA.md` để nắm quy ước/template hiện hành (có thể đã đổi so với lần
   trước).
2. Tóm tắt phiên làm việc hiện tại tính từ lần Ingest gần nhất (yêu cầu người dùng,
   quyết định, file đã tạo/sửa, commit nếu có) → ghi 1 file mới vào
   `wiki/sessions/YYYY-MM-DD-<slug>.md`.
3. Với mỗi chủ đề liên quan phát sinh, tạo mới hoặc cập nhật trang tương ứng trong
   `wiki/pages/<category>/` theo template ở SCHEMA.md — viết lại cho gọn, không chỉ
   nối thêm.
4. Cập nhật `wiki/index.md`.
5. Append 1 khối mới vào `wiki/log.md`.
6. KHÔNG tự ý `git commit` các thay đổi này — để dành gộp vào commit code tiếp theo mà
   người dùng yêu cầu.
7. Báo cáo ngắn gọn cho người dùng: đã ghi những file/trang nào.
