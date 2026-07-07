# Cách làm việc giữa người dùng và Claude (quy ước phiên này)

Tổng hợp các quy ước về quy trình làm việc đã thống nhất qua nhiều phiên —
đọc trước khi bắt đầu việc mới để không hỏi lại từ đầu.

## Nội dung

### Commit code vs commit wiki
- **Code** (đổi 2026-07-03, lần 2 — thay thế quy tắc cũ "chỉ commit khi được
  bảo"): **tự động `git commit` + `push` lên `develop`** ngay khi 1 việc/tính
  năng làm xong VÀ toàn bộ test liên quan pass (`dart test` cho
  `lunar_engine`, `flutter test` cho app, `flutter analyze` sạch) — không cần
  người dùng chủ động nói "commit" nữa. Nếu test không pass thì KHÔNG commit,
  báo lỗi cho người dùng trước để cùng xử lý.
- **Wiki** (từ 2026-07-03): **tự do commit + push riêng** ngay khi hoàn thành
  1 tính năng/mốc công việc, không cần đợi yêu cầu — làm cùng lúc với việc
  commit code ở trên. Lý do: wiki là bộ nhớ liên phiên, càng cập nhật kịp
  thời càng ít rủi ro quên/lệch thông tin giữa các phiên.

### Nhánh git: develop / master
Xem chi tiết [git-branching.md](git-branching.md). Tóm tắt: code push lên
`develop`; chỉ merge sang `master` khi người dùng bảo "build" — CI build APK
chỉ tự chạy trên `master`.

### Ingest wiki khi được xác nhận "chạy tốt"
Quy trình gốc ở `wiki/SCHEMA.md`. Các cụm xác nhận kích hoạt: "ok", "chạy
tốt", "hoạt động tốt", "được rồi", "done"... (cả tiếng Việt lẫn Anh). Có thể
gọi thủ công bằng `/luu-wiki` nếu Claude bỏ sót.

### Trao đổi/góp ý tính năng: gom nhiều lượt trước khi code
Khi người dùng nói kiểu "tôi cứ nói ra làm mấy lượt, bạn chưa code vội" —
nghĩa là đang liệt kê nhiều điểm góp ý liên tiếp, CHỈ bắt đầu code sau khi
họ xác nhận đã nói xong (không code giữa chừng khi mới nghe 1-2 ý).

### Plan mode: chỉ trình phần MỚI, không lặp lại phần đã xong
Khi 1 vòng việc mới bắt đầu (VD sau khi 1 tính năng đã hoàn thành, commit,
xác nhận chạy tốt), viết plan mới **không nhắc lại** nội dung các vòng cũ đã
hoàn thành — phần đó đã có trong `wiki/pages/features/` rồi, chỉ cần ghi 1
dòng trỏ tới thay vì copy lại. Giữ file plan gọn để người dùng duyệt nhanh,
không phải cuộn qua lịch sử cũ.

### Giới hạn hạ tầng cần nhớ
- Sandbox Claude **chặn** `dl.google.com` (Android SDK/Maven) VÀ
  `*.blob.core.windows.net` (nơi GitHub Actions lưu artifact tạm) — không tự
  cài Android SDK, không tự tải file APK về gửi qua chat được. Xem
  [build-ci.md](../features/build-ci.md).
- Build APK phải qua GitHub Actions (chạy trên `master`); người dùng tự bấm
  link Actions trên GitHub để tải APK bằng mạng của họ, không tốn dữ liệu
  của họ cho phần build (chỉ tốn lúc tải file APK về, ~vài chục MB).

### Ghi chú "khác truyền thống" khi thêm tính năng liên quan tử vi/lịch pháp
Từ 2026-07-03: bất cứ khi nào 1 tính năng (Thái Tuế, Cung Phi, hay tính năng
tử vi/lịch pháp nào sau này) có phần **khác với cách tính truyền thống/phổ
biến** (mở rộng riêng của app, quy tắc do người dùng tự đặt chưa đối chiếu
nguồn nào, tùy chỉnh không phải mặc định của số đông...), Claude ghi rõ ở
**2 nơi**, không cần đợi người dùng nhắc lại mỗi lần:
1. **Wiki**: 1 mục riêng đặt ngay đầu trang `wiki/pages/features/...` tương
   ứng, dạng như "⚠️ Khác biệt so với cách tính truyền thống / phổ biến".
2. **Trong app**: 1 mục tương ứng ở màn "Giới thiệu" (`about_screen.dart`,
   thêm 1 `_AboutSection` mới) — viết lại ngắn gọn, dễ hiểu cho người dùng
   cuối (không cần kỹ thuật như bản wiki), để ai đọc app cũng thấy được,
   không chỉ người đọc code/wiki.

Mẫu tham khảo: [profile-thai-tue.md](../features/profile-thai-tue.md) (mục
đầu trang) + section "Thái Tuế trong app này" trong `about_screen.dart`.

### Ngôn ngữ & thuật ngữ
Giao tiếp bằng tiếng Việt. Khi dùng thuật ngữ BMAD/kỹ thuật lần đầu, mở
ngoặc giải thích ngắn gọn ngay lần xuất hiện đầu tiên trong phiên (người
dùng yêu cầu việc này khi mới làm quen với BMAD).

## Nguồn
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)
- `CLAUDE.md` (mục Wiki bộ nhớ dự án)

_Cập nhật lần cuối: 2026-07-03_
