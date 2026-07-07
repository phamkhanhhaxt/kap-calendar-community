# Schema — Wiki bộ nhớ dự án

Mô hình "LLM Wiki" (Andrej Karpathy, gist `442a6bf555914893e9891c11519de94f`) áp dụng
cho dự án này: thay vì lưu trữ thô, Claude tự tổng hợp và duy trì các trang tri thức
có liên kết chéo, ngày càng "dày" lên qua các phiên làm việc (compounding), thay vì
retrieve lại tài liệu gốc mỗi lần.

## 3 lớp

1. **Raw Sources** (`wiki/sessions/`) — bất biến. Mỗi phiên làm việc đã được xác nhận
   "chạy tốt" tạo đúng 1 file, không sửa lại sau khi ghi.
2. **Wiki** (`wiki/pages/`) — luôn cập nhật, có liên kết chéo. Tổng hợp/rút gọn từ các
   session, tổ chức theo chủ đề (category), không phải theo thời gian.
3. **Schema** (chính file này) — quy ước, template, quy trình vận hành.

`docs/lich-am-nghien-cuu.md` là tài liệu nguồn tham khảo gốc ở cấp dự án (không phải
do Claude tổng hợp) — các trang trong `wiki/pages/domain/` nên **link tới** file đó
thay vì copy lại nội dung.

## Cấu trúc thư mục

```
wiki/
  SCHEMA.md              # file này
  index.md                # danh mục toàn bộ trang trong wiki/pages/
  log.md                   # nhật ký append-only, mỗi lần Ingest 1 khối
  sessions/                # raw, bất biến, 1 file/phiên
    YYYY-MM-DD-<slug>.md
  pages/                   # wiki, tổng hợp, luôn cập nhật
    decisions/              # quyết định kiến trúc/công nghệ/phạm vi
    domain/                  # tri thức miền (lịch âm...), link tới docs/
    features/                # theo tính năng/module code (tạo dần khi có code)
    open-questions/          # câu hỏi/việc còn treo
```

Category mới có thể thêm khi cần (ví dụ `bugs/`, `conventions/`) — cập nhật danh sách
category ở đây khi thêm.

## Quy ước đặt tên

- File session: `wiki/sessions/YYYY-MM-DD-<slug-khong-dau>.md`. Nếu 1 ngày có nhiều
  phiên, thêm hậu tố `-2`, `-3`...
- File trang wiki: `wiki/pages/<category>/<slug-khong-dau>.md`, tên ngắn gọn theo chủ đề
  (không theo ngày).

## Template 1 trang wiki (`wiki/pages/<category>/*.md`)

```markdown
# <Tiêu đề>

<Tóm tắt 1-2 dòng — dùng làm mô tả trong index.md>

## Nội dung
...

## Nguồn
- [wiki/sessions/YYYY-MM-DD-slug.md](../../sessions/YYYY-MM-DD-slug.md)

_Cập nhật lần cuối: YYYY-MM-DD_
```

## Template 1 file session (`wiki/sessions/*.md`)

```markdown
# YYYY-MM-DD — <Chủ đề phiên>

## Người dùng yêu cầu / quyết định gì
...

## Claude đã làm gì
- File đã tạo/sửa: ...
- Commit (nếu có): ...

## Xác nhận
"<câu xác nhận của người dùng, hoặc mô tả cách xác nhận>"
```

## Quy trình

### Ingest (kích hoạt khi được xác nhận "chạy tốt", hoặc gọi `/luu-wiki`)

1. Tóm tắt phiên hiện tại (yêu cầu người dùng, quyết định, file đã sửa, commit nếu có)
   → ghi file mới vào `wiki/sessions/`.
2. Với mỗi chủ đề liên quan phát sinh trong phiên, tạo mới hoặc cập nhật trang tương
   ứng trong `wiki/pages/<category>/` theo template ở trên. Thêm link tới session vừa
   tạo vào mục "Nguồn". Nếu trang đã tồn tại, hợp nhất/viết lại phần nội dung cho gọn
   (không chỉ nối thêm) — mục tiêu là trang luôn phản ánh hiểu biết mới nhất, không
   phải nhật ký thay đổi.
3. Cập nhật `wiki/index.md`: thêm dòng mới hoặc sửa tóm tắt của trang đã đổi.
4. Append 1 khối vào `wiki/log.md`.
5. KHÔNG tự ý `git commit` riêng cho các thay đổi này — để dành gộp vào commit code
   tiếp theo mà người dùng yêu cầu.

### Query (khi người dùng hỏi về quyết định/kiến thức cũ)

Đọc `wiki/index.md` trước để định vị trang liên quan, thay vì dò lại toàn bộ lịch sử
hội thoại hoặc git log. Nếu câu trả lời tạo ra tri thức mới đáng lưu, coi như một phiên
Ingest nhỏ.

### Lint (định kỳ, thủ công — không tự động)

Rà soát: trang trong `wiki/pages/` không có mặt trong `index.md` (mồ côi); thông tin
mâu thuẫn giữa các trang; trang trùng chủ đề nên gộp; trang nói về quyết định đã bị
thay thế bởi quyết định mới hơn (nên đánh dấu "đã lỗi thời, xem <trang khác>" thay vì
xoá, để giữ lịch sử).
