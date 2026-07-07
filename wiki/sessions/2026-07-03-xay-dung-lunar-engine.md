# 2026-07-03 — Lập kế hoạch & xây dựng app Flutter lịch âm dương (engine + UI)

## Người dùng yêu cầu / quyết định gì

- Học nguyên lý lịch âm dương VN/TQ trước khi code (điểm Sóc, tiết khí, tháng
  nhuận, khác biệt VN-TQ do lệch múi giờ 105°Đ vs 120°Đ, ví dụ cụ thể năm 1985).
- Sau đó quyết định làm 1 **app di động Flutter** thử nghiệm (không phải web
  Next.js như quyết định cũ trong `tech-stack.md`) — chốt qua plan mode:
  - v1: lịch dạng lưới tháng kiểu Samsung cũ, hiện cả ngày dương/âm, tra cứu
    2 chiều, đầy đủ Can Chi (năm/tháng/ngày/**giờ**) + Nạp Âm (Mệnh) + Cung
    Phi Bát Trạch (Cung) — muốn cả 2 khái niệm Mệnh và Cung.
  - Cung Phi cần năm sinh + giới tính (profile cá nhân, tách biệt "hôm nay").
    Lưu ý domain: "giới tính" dùng cho Cung Phi cá nhân khác mục đích với
    quy ước "dùng bảng Nam" khi tra ngày tốt (tính năng sau, chưa làm).
  - Phạm vi năm: 1900–2100.
  - Không làm True Solar Time ở v1; khi làm sau, hỗ trợ nhập tọa độ tay hoặc
    GPS điện thoại (fallback nhập tay nếu không có GPS), có sẵn tọa độ mẫu
    (Hồ Gươm, Nhà Thờ Lớn, Tòa HUD 37 Lê Văn Lương, số 76 Vân Hồ 3, chợ Cống
    Thọ Nghiệp) + màn cấu hình thêm/sửa/xóa.
  - Giai đoạn lịch sử múi giờ Nam-Bắc khác nhau (1943-1975): hiện thêm mục
    "Khác" ở day_detail/date_lookup thay vì chỉ hiện 1 đáp án.
  - Engine tính lịch: tự viết (port thuật toán Hồ Ngọc Đức), KHÔNG dùng thẳng
    package có sẵn (`vnlunar`/`full_calender`) làm nguồn chính vì chưa đủ tin
    cậy — đã hỏi lại người dùng, xác nhận giữ hướng tự xây + validate kỹ.
  - Đã kiểm tra license (không có gì GPL/copyleft): tithi_engine Apache-2.0,
    vnlunar BSD-3-Clause, geolocator MIT.
- Plan đầy đủ lưu tại `/root/.claude/plans/1-app-di-ng-idempotent-floyd.md`
  (đường dẫn ngoài repo, thuộc hạ tầng phiên làm việc).

## Claude đã làm gì

- Cài Flutter SDK 3.44.4 vào môi trường (không có sẵn).
- Scaffold `app/` (Flutter) + `app/packages/lunar_engine/` (package Dart
  thuần, path dependency) theo đúng kiến trúc trong plan.
- Viết xong toàn bộ engine tính lịch, có test kèm theo, tất cả xanh (32 test):
  - `astro/`: `julian_day.dart` (JDN<->ngày dương), `sun_position.dart` (kinh
    độ Mặt Trời, Meeus rút gọn), `moon_position.dart` (thời điểm Sóc, Meeus
    ch.47) — test đối chiếu Đông Chí 2020, Xuân Phân 2020, Sóc 6/1/2000 với
    mốc thiên văn công bố độc lập (timeanddate.com, almanac).
  - `timezone/vn_historical_offset.dart`: bảng múi giờ lịch sử VN theo vùng
    (Bắc/Nam), có ghi chú rõ giới hạn/giả định cho giai đoạn thiếu tư liệu.
  - `lunar/`: `new_moon_finder.dart`, `solar_terms.dart` (majorTermIndex),
    `leap_month.dart` (5 quy tắc, neo Đông Chí=tháng11), `lunar_calendar.dart`
    (`solarToLunar`/`lunarToSolar` công khai).
  - `canchi/`: `can_chi.dart` (năm/tháng/ngày/giờ), `nap_am.dart` (bảng 60
    Nạp Âm), `cung_menh.dart` (Cung Phi Bát Trạch theo năm sinh+giới tính).
- Validate bằng nhiều lớp độc lập:
  - Golden dates: Tết 2020/2023/2024, biên tháng nhuận 2020 (nhuận T4) và
    2023 (nhuận T2), Can Chi ngày 1/1/2000=Mậu Ngọ, Cung Phi Nam1990=Khảm/
    Nữ1990=Cấn/Nam2005=Tốn — tất cả đối chiếu nguồn công khai qua WebSearch,
    không suy từ trí nhớ.
  - So khớp hàng loạt với package `vnlunar` (port độc lập khác của cùng
    thuật toán) trên 1900-1942 và 1968-2100 — khớp tuyệt đối. Xác nhận CÓ
    lệch có chủ đích ở 1943-1967 (vnlunar dùng hằng UTC+7, engine của ta
    dùng đúng múi giờ lịch sử UTC+8/+9 giai đoạn đó) — chứng minh việc mô
    hình hoá lịch sử múi giờ có tác dụng thật, không phải code thừa.
- File NOTICE.md ghi attribution tithi_engine (Apache-2.0)/vnlunar (BSD-3).
- Dựng app shell: `app.dart` (bottom navigation 4 tab) + `theme/` (`ThemeData`
  sáng/tối + `CalendarThemeExtension` riêng cho màu lịch: Chủ Nhật, mùng 1,
  rằm, tháng nhuận, hôm nay).
- Giao 4 subagent song song viết 4 màn hình (mỗi agent chỉ đụng đúng 1 file
  màn hình + 1 file test riêng, không đụng chung để tránh xung đột):
  - `month_grid_screen.dart`: lưới 7×6 kiểu Samsung cũ, mỗi ô hiện cả số
    dương/âm, mùng 1 hiện tên tháng âm (kèm "N" nếu nhuận), tô màu theo
    theme extension; tap vào ô mở bottom sheet chi tiết (Can Chi năm/tháng/
    ngày, Nạp Âm năm, mục "Khác" nếu `vnHasRegionalDivergence`).
  - `date_lookup_screen.dart`: tra cứu 2 chiều dương↔âm, bắt `ArgumentError`
    khi yêu cầu tháng nhuận không tồn tại (hiện thông báo thân thiện thay vì
    crash), có mục "Khác" so sánh mặc định vs `VnRegion.nam`.
  - `profile_screen.dart`: nhập năm sinh (validate 1900-2100) + giới tính,
    hiện Cung Phi (`tenHienThi`/`nguHanh`/`nhomTuMenh`) live, không cần nút
    submit; chưa lưu trữ cục bộ (đúng scope v1, ghi chú để dành sau).
  - `about_screen.dart`: 6 mục lịch pháp rút từ `docs/lich-am-nghien-cuu.md`
    (Sóc, tháng nhuận/trung khí, mốc Đông Chí, lịch sử múi giờ + Mậu Thân
    1968, khác biệt VN-TQ, True Solar Time — ghi rõ "TÍNH NĂNG NÂNG CAO
    CHƯA CÓ" cho mục cuối).
- Kết quả kiểm tra cuối: `flutter analyze` sạch (0 lỗi), tổng 9 widget test
  mới + 32 test engine + 1 widget test app shell = toàn bộ pass.
- Đã **commit và push** lên `claude/session-progress-check-rhyds7`
  (commit `1b78704`, 172 file, +7793 dòng) theo yêu cầu trực tiếp của người
  dùng ("commit trước đi").
- Cập nhật `wiki/pages/decisions/tech-stack.md` (chốt Flutter, đánh dấu
  quyết định Next.js cũ đã lỗi thời) và tạo `wiki/pages/features/lunar-engine.md`.

## Cập nhật (build APK qua CI + xác nhận chạy thật + vòng sửa UX)

- Sandbox Claude chặn `dl.google.com` (chính sách egress tổ chức, xác nhận
  qua `$HTTPS_PROXY/__agentproxy/status`) — không cài được Android SDK/chạy
  Gradle build tại đây. Hỏi người dùng, chọn hướng dùng **GitHub Actions**
  build hộ: thêm `.github/workflows/build-apk.yml` (Java 17, Flutter 3.44.4,
  `flutter build apk --debug`, upload artifact). Cũng phát hiện máy chủ lưu
  artifact của GitHub (`blob.core.windows.net`) CŨNG bị chặn nốt — Claude
  không tự tải APK về gửi qua chat được, chỉ hướng dẫn người dùng tự bấm
  link GitHub Actions tải bằng mạng của họ.
- Người dùng tải, cài, và **xác nhận chạy tốt trên điện thoại Android thật**
  — mốc quan trọng, giải quyết dứt điểm giới hạn "chưa chạy thử được" ở
  trên.
- Sau khi dùng thử, người dùng góp ý 6 điểm cho màn Lịch tháng (điểm 6
  "đánh dấu ngày" chủ động để sau). Lập plan mode riêng cho 5 điểm còn lại,
  dùng 1 Explore agent + 1 Plan agent để thiết kế, rồi Claude tự làm tuần tự
  (không giao subagent, vì các điểm phụ thuộc chặt nhau và đụng chung 1
  file): hiện "ngày/tháng" âm mọi ô, thêm tab "Cài đặt" + `AppSettings`
  (`ChangeNotifier` qua package `provider` — state dùng chung đầu tiên của
  app) để bật/tắt Can Chi trên lưới, đổi lưới tháng sang `PageView.builder`
  để vuốt trái/phải đổi tháng (đồng bộ với 2 nút mũi tên qua chung 1
  `PageController`), thêm nút "Chọn ngày" nhảy đến ngày bất kỳ, thêm Can Chi
  giờ (12 khối) vào bottom sheet chi tiết ngày. Commit `8a803aa`, push, CI
  build lại tự động. 13 widget test (app) + 32 test engine đều pass.

## Còn lại (chưa làm)

- Đánh dấu ngày (điểm 6, người dùng chủ động để sau).
- Các tính năng đã xác nhận nhưng cố tình để sau v1: ghi chú/nhắc lịch cá
  nhân, đồng bộ lịch hệ thống, so sánh lịch VN-TQ, True Solar Time (kèm
  nhập tọa độ tay/GPS + tọa độ mẫu dựng sẵn).

## Xác nhận

Người dùng đã tự tải APK (qua CI) và **xác nhận trực tiếp bằng lời "tôi tải
app chạy được rồi"** sau khi cài trên điện thoại Android thật — xác nhận
"chạy tốt" rõ ràng cho toàn bộ phần UI + engine tính đến mốc này.
