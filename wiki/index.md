# Danh mục wiki

Đọc file này đầu mỗi phiên để nắm lại ngữ cảnh/quyết định trước khi bắt tay vào việc.
Quy ước: xem [wiki/SCHEMA.md](SCHEMA.md).

## decisions/

- [repo-split.md](pages/decisions/repo-split.md) — **Repo này là bản community
  (public)**, tách từ `phamkhanhhaxt/calendar` cùng lúc với `kap-calendar-pro`
  (private). Merge code chung **một chiều** `community → pro` (không ngược
  lại); tính năng pro-only chỉ nằm ở `kap-calendar-pro`. Đọc trang này trước
  khi merge/sync giữa 2 repo.
- [tech-stack.md](pages/decisions/tech-stack.md) — **Đã chốt**: Flutter (app di
  động), engine tự viết theo thuật toán Hồ Ngọc Đức, v1 gồm lưới lịch tháng + Can
  Chi/Nạp Âm/Cung Phi (không True Solar Time). Thay thế quyết định Next.js cũ.
- [wiki-memory-system.md](pages/decisions/wiki-memory-system.md) — Hệ thống wiki bộ
  nhớ dự án theo mô hình Karpathy: 3 lớp, trigger tự động + `/luu-wiki`.
- [bmad-integration.md](pages/decisions/bmad-integration.md) — Tích hợp BMAD-METHOD
  (module `bmm`, 46 skill trong `.claude/skills/`) làm quy trình phát triển chính thức;
  ranh giới với `wiki/`; trạng thái hiện tại đang ở phase 1-analysis, chưa có artifact.
  (Lưu ý: việc code app thực tế đang đi ngoài luồng BMAD chính thức, xem
  `sessions/2026-07-03-xay-dung-lunar-engine.md`.)
- [git-branching.md](pages/decisions/git-branching.md) — Quy trình nhánh: code mới
  push lên `develop`, chỉ merge sang `master` khi được bảo "build"; CI chỉ tự chạy
  trên `master`.
- [collaboration-workflow.md](pages/decisions/collaboration-workflow.md) — Tổng hợp
  cách làm việc giữa người dùng và Claude: **code + wiki đều tự động commit/push khi
  xong việc và test pass** (không cần người dùng bảo "commit" nữa), nhánh git, giới
  hạn hạ tầng (sandbox chặn Google/Azure), **luôn ghi rõ trong wiki khi 1 tính năng
  tử vi/lịch pháp khác truyền thống** (mục "⚠️ Khác biệt..." đầu trang feature), và
  các quy ước trao đổi khác. Đọc trang này đầu phiên để nắm quy trình nhanh.
- [ui-interaction-patterns.md](pages/decisions/ui-interaction-patterns.md) — Pattern
  UI "chọn trước, nhấn lại mới thực thi" (thay vì double-tap) cho hành động nặng
  trên danh sách/lưới — áp dụng đầu tiên ở lưới lịch tháng. Gợi ý dùng lại khi có
  tình huống tương tự.

## domain/

_(chưa có trang — tri thức miền lịch âm hiện nằm ở `docs/lich-am-nghien-cuu.md`)_

## features/

- [lunar-engine.md](pages/features/lunar-engine.md) — Package `lunar_engine` (Dart
  thuần): Sóc, tiết khí, tháng nhuận, Can Chi, Nạp Âm, Cung Phi. 32 test xanh, đã
  kiểm chứng nhiều lớp (mốc thiên văn độc lập, golden dates, so khớp `vnlunar`).
- [app-ui.md](pages/features/app-ui.md) — App shell (tên hiển thị **"KAP Lịch"**,
  bottom nav 5 tab, theme, `AppSettings`/Provider) + 5 màn hình (lịch tháng có
  vuốt/jump-to-date/Can Chi giờ, tra cứu ngày, hồ sơ Cung Phi, Cài đặt, About/lịch
  pháp). Dialog "Chọn ngày" tự viết (`showVnDatePicker`) — tiếng Việt, gõ số tự
  chèn dấu `/`, không dùng `showDatePicker` gốc của Flutter (không hỗ trợ tùy biến
  input format). Đã build APK qua CI và **người dùng xác nhận chạy tốt trên điện
  thoại thật**.
- [build-ci.md](pages/features/build-ci.md) — Workflow GitHub Actions build APK
  debug (sandbox Claude bị chặn `dl.google.com` nên không tự build được).
- [notes.md](pages/features/notes.md) — Tab thứ 6 "Ghi chú": nhắc lặp lại mỗi N
  tháng/năm kể từ 1 ngày bắt đầu (`Note.occursOn`), preview text (không icon)
  trên ô lịch, thêm/sửa nhanh ngay trong popup chi tiết ngày, màn danh sách
  riêng hỗ trợ chọn nhiều/lưu trữ theo khoảng ngày/khôi phục từ mục lưu trữ. Cờ
  ẩn/hiện trên lịch ở Cài đặt (`AppSettings.showNotesOnGrid`, không persist).
- [profile-thai-tue.md](pages/features/profile-thai-tue.md) — Đa hồ sơ cá nhân lưu
  trữ (`shared_preferences`, **sửa/xóa được** — thay quyết định cũ "chỉ bật/tắt")
  + đánh dấu Thái Tuế **năm/tháng/ngày/giờ** trên lịch (công thức tứ hành xung;
  riêng năm có thêm mức "phạm nhẹ" khi Chi năm sinh trùng Chi năm ngay trước). 4
  cờ ẩn/hiện độc lập theo từng cấp độ ở màn Cài đặt, cộng thêm tùy chọn "thời
  điểm đổi năm Thái Tuế" (2 lựa chọn: mùng 1 Tết — mặc định, hoặc tháng 11 âm năm
  trước). Hồ sơ có thể nhập **đầy đủ ngày sinh** (chính xác hơn, quy đổi năm âm
  lịch qua `Profile.birthLunarYear`) hoặc **chỉ năm sinh**. "Ngày Tuyệt Mệnh" (đặt
  tên riêng) **chưa làm** — không có cách tính chuẩn theo ngày cho khái niệm đó.

## open-questions/

_(chưa có)_
