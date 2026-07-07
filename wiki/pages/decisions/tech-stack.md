# Tech stack & phạm vi v1 cho app lịch âm

**Đã chốt (thay thế quyết định Next.js cũ)**: **Flutter** (Dart), app di động
iOS+Android. v1 = lịch lưới tháng kiểu Samsung cũ + Can Chi/Nạp Âm/Cung Phi,
engine tự viết theo thuật toán Hồ Ngọc Đức.

## Nội dung

- **Nền tảng**: Flutter — 1 codebase Dart cho iOS+Android (người dùng chọn
  sau khi cân nhắc, thay cho đề xuất web Next.js ban đầu — xem mục "Lịch sử
  quyết định" bên dưới).
- **Kiến trúc**: tách `app/packages/lunar_engine/` (package Dart thuần,
  không phụ thuộc Flutter, path dependency) khỏi UI (`app/lib/`). Chi tiết
  cấu trúc thư mục và lý do xem trang
  [features/lunar-engine.md](../features/lunar-engine.md).
- **Engine tính lịch**: tự viết (port thuật toán công bố của Hồ Ngọc Đức),
  KHÔNG dùng thẳng package có sẵn (`vnlunar`, `full_calender`) làm nguồn
  chính chạy thật — 2 lý do: (1) không package nào đủ tin cậy đã kiểm chứng
  kỹ để trông cậy hoàn toàn, (2) người dùng xác nhận muốn giữ hướng tự xây +
  validate kỹ khi được hỏi lại. `vnlunar` chỉ dùng làm dev-dependency để so
  khớp hàng loạt lúc test.
- **Phạm vi v1 (đã chốt)**:
  - Lưới lịch tháng: mỗi ô hiện cả ngày dương và ngày âm.
  - Tra cứu 2 chiều dương↔âm.
  - Can Chi đầy đủ năm/tháng/ngày/**giờ**.
  - Nạp Âm (Mệnh: Kim/Mộc/Thủy/Hỏa/Thổ, từ Can Chi năm) VÀ Cung Phi Bát
    Trạch (Cung: Khảm/Khôn/Chấn/Tốn/Càn/Đoài/Cấn/Ly, từ năm sinh+giới tính)
    — cả 2 khái niệm, không phải chỉ 1. Cung Phi cần màn hồ sơ cá nhân riêng
    (năm sinh + giới tính, tách biệt "hôm nay").
  - Trang About/lịch pháp (từ `docs/lich-am-nghien-cuu.md`).
  - Phạm vi năm hỗ trợ: 1900–2100.
  - **Không** làm True Solar Time/giờ Hoàng Đạo/EoT ở v1 — để sau. Khi làm,
    yêu cầu đã ghi sẵn: hỗ trợ nhập tọa độ tay hoặc lấy GPS điện thoại (có
    fallback nhập tay), kèm danh sách tọa độ mẫu dựng sẵn có thể sửa/xóa/thêm.
  - Giai đoạn múi giờ Nam-Bắc khác nhau (1943-1975): hiện thêm mục "Khác" ở
    UI thay vì chỉ hiện 1 đáp án — không giấu sự khác biệt lịch sử.
- **Đối chiếu/validate**: đã thực hiện đầy đủ trong phiên xây dựng engine —
  xem [features/lunar-engine.md](../features/lunar-engine.md) mục kiểm chứng.
- **License**: đã kiểm tra, không có ràng buộc GPL/copyleft trong các thư
  viện dự kiến dùng (tithi_engine Apache-2.0, vnlunar BSD-3-Clause,
  geolocator MIT — permissive, chỉ cần giữ attribution).

Xem tài liệu domain gốc: `docs/lich-am-nghien-cuu.md`. Plan kỹ thuật đầy đủ
(kiến trúc thư mục, milestones, chiến lược kiểm chứng) từng được lưu tại
`/root/.claude/plans/1-app-di-ng-idempotent-floyd.md` trong phiên lập kế
hoạch — đường dẫn thuộc hạ tầng phiên làm việc, có thể không còn tồn tại ở
phiên sau; nội dung quan trọng đã được rút gọn vào trang này và
`features/lunar-engine.md`.

## Lịch sử quyết định (đã lỗi thời — giữ lại để biết bối cảnh)

Quyết định ban đầu (phiên 2026-07-02) nghiêng về Next.js + TypeScript +
`astronomy-engine`, chạy web, v1 chỉ core calendar. Quyết định này **đã bị
thay thế hoàn toàn** khi người dùng xác nhận muốn làm app di động (phiên
2026-07-03) — không còn áp dụng, giữ lại đoạn này chỉ để biết đã từng cân
nhắc phương án web.

## Nguồn
- [wiki/sessions/2026-07-02-thiet-lap-wiki-memory.md](../../sessions/2026-07-02-thiet-lap-wiki-memory.md) (quyết định cũ, đã lỗi thời)
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)

_Cập nhật lần cuối: 2026-07-03_
