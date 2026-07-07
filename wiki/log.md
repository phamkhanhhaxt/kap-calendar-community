# Log

Nhật ký append-only — mỗi lần Ingest thêm 1 khối mới ở cuối file (không sửa khối cũ).

## 2026-07-02 — Thiết lập dự án

- Session: [2026-07-02-thiet-lap-du-an.md](sessions/2026-07-02-thiet-lap-du-an.md)
- Trang tạo/cập nhật: —
- Ghi chú: commit `docs/lich-am-nghien-cuu.md` (tài liệu nghiên cứu gốc), commit gốc
  `f121c67`, push lên `claude/hello-8bkcaa`.

## 2026-07-02 — Thiết lập wiki bộ nhớ

- Session: [2026-07-02-thiet-lap-wiki-memory.md](sessions/2026-07-02-thiet-lap-wiki-memory.md)
- Trang tạo/cập nhật:
  - [pages/decisions/tech-stack.md](pages/decisions/tech-stack.md) (mới)
  - [pages/decisions/wiki-memory-system.md](pages/decisions/wiki-memory-system.md) (mới)
- Ghi chú: khởi tạo `CLAUDE.md`, `wiki/SCHEMA.md`, `wiki/index.md`, `wiki/log.md`,
  skill `/luu-wiki`.

## 2026-07-03 — Chốt Flutter + xây dựng lunar_engine

- Session: [2026-07-03-xay-dung-lunar-engine.md](sessions/2026-07-03-xay-dung-lunar-engine.md)
- Trang tạo/cập nhật:
  - [pages/decisions/tech-stack.md](pages/decisions/tech-stack.md) (viết lại — chốt
    Flutter, thay thế quyết định Next.js cũ)
  - [pages/features/lunar-engine.md](pages/features/lunar-engine.md) (mới)
- Ghi chú: học nguyên lý lịch âm dương VN/TQ, lập plan qua plan mode, cài Flutter SDK,
  scaffold `app/` + `app/packages/lunar_engine/`, code xong toàn bộ engine (Sóc, tiết
  khí, tháng nhuận, Can Chi, Nạp Âm, Cung Phi) — 32 test xanh. Ghi theo yêu cầu chủ
  động của người dùng (lưu wiki ngay khi xong từng phần, không chờ hết phiên); chưa
  commit code (chờ người dùng yêu cầu riêng).

## 2026-07-03 — Hoàn thiện UI, commit & push

- Session: [2026-07-03-xay-dung-lunar-engine.md](sessions/2026-07-03-xay-dung-lunar-engine.md) (cập nhật)
- Trang tạo/cập nhật:
  - [pages/features/app-ui.md](pages/features/app-ui.md) (mới)
  - [pages/features/lunar-engine.md](pages/features/lunar-engine.md) (thêm link chéo)
- Ghi chú: 4 subagent song song viết xong 4 màn hình (lịch tháng, tra cứu ngày, hồ
  sơ Cung Phi, About/lịch pháp) + app shell (bottom nav, theme). `flutter analyze`
  sạch, 9 widget test mới + 32 test engine đều pass. Đã commit (`1b78704`) và push
  lên `claude/session-progress-check-rhyds7` theo yêu cầu người dùng. Giới hạn:
  chưa chạy thử được app thật (môi trường thiếu Android SDK/Chrome/GTK).

## 2026-07-03 — Build APK qua CI, chạy thật thành công, sửa 5 điểm UX

- Session: [2026-07-03-xay-dung-lunar-engine.md](sessions/2026-07-03-xay-dung-lunar-engine.md) (cập nhật)
- Trang tạo/cập nhật:
  - [pages/features/build-ci.md](pages/features/build-ci.md) (mới)
  - [pages/features/app-ui.md](pages/features/app-ui.md) (viết lại — 5 tab, PageView,
    Provider/AppSettings, Can Chi giờ, xác nhận chạy thật thành công)
- Ghi chú: thêm `.github/workflows/build-apk.yml` (sandbox Claude bị chặn
  `dl.google.com`, không tự build Android được — dùng GitHub Actions build hộ);
  người dùng tải APK, cài, **chạy tốt trên điện thoại Android thật** (xác nhận trực
  tiếp). Góp ý 6 điểm cho màn Lịch tháng, làm 5 điểm trước (đánh dấu ngày để sau):
  hiện "ngày/tháng" âm mọi ô, tab Cài đặt + `AppSettings` (Provider) để bật/tắt Can
  Chi trên lưới, vuốt trái/phải đổi tháng (PageView), chọn ngày bất kỳ, Can Chi giờ
  trong bottom sheet. Commit `8a803aa`, đã push, CI build lại tự động. 13 widget
  test + 32 test engine đều pass.

## 2026-07-03 — Đổi quy trình nhánh git (develop/master)

- Session: [2026-07-03-xay-dung-lunar-engine.md](sessions/2026-07-03-xay-dung-lunar-engine.md) (cập nhật)
- Trang tạo/cập nhật:
  - [pages/decisions/git-branching.md](pages/decisions/git-branching.md) (mới)
- Ghi chú: theo yêu cầu người dùng, từ giờ push code lên nhánh `develop` (tạo từ tip
  `claude/session-progress-check-rhyds7`), chỉ merge sang `master` khi được bảo
  "build". Sửa `.github/workflows/build-apk.yml`: trigger `push` giới hạn lại chỉ
  còn nhánh `master` (trước đó chạy trên mọi nhánh), giữ `workflow_dispatch` để vẫn
  bấm chạy tay được. `master` chưa tồn tại, sẽ tạo khi có yêu cầu build đầu tiên.

## 2026-07-03 — Ghi nhận quy ước làm việc, wiki tự do commit/push

- Session: [2026-07-03-xay-dung-lunar-engine.md](sessions/2026-07-03-xay-dung-lunar-engine.md) (cập nhật)
- Trang tạo/cập nhật:
  - [pages/decisions/collaboration-workflow.md](pages/decisions/collaboration-workflow.md) (mới)
  - `CLAUDE.md` (sửa mục Wiki bộ nhớ dự án — bỏ ràng buộc "chỉ commit wiki cùng code")
- Ghi chú: người dùng cho phép Claude **tự do commit + push wiki riêng** ngay khi
  hoàn thành 1 tính năng (khác với code — code vẫn chỉ commit khi được bảo). Tổng
  hợp lại toàn bộ quy ước làm việc đã hình thành qua các phiên (nhánh git, giới hạn
  hạ tầng, cách trao đổi góp ý, cách trình plan mode) vào 1 trang duy nhất để đọc
  nhanh đầu phiên sau. Đây là commit wiki đầu tiên được tự ý thực hiện theo quy tắc
  mới (không đợi người dùng bảo).

## 2026-07-03 — Đa hồ sơ cá nhân + Thái Tuế (tứ hành xung), tự động commit code

- Session: [2026-07-03-da-ho-so-thai-tue.md](sessions/2026-07-03-da-ho-so-thai-tue.md)
- Trang tạo/cập nhật:
  - [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md) (mới)
  - [pages/decisions/collaboration-workflow.md](pages/decisions/collaboration-workflow.md)
    (cập nhật — bỏ quy tắc "chỉ commit code khi được bảo")
  - `CLAUDE.md` (thêm mục cập nhật lần 2 về commit code tự động)
- Ghi chú: thêm `isTuHanhXung` vào `lunar_engine` (3 nhóm tứ hành xung), màn Hồ sơ
  viết lại thành danh sách nhiều người lưu qua `shared_preferences` (bật/tắt, không
  xóa), lịch tháng đánh dấu năm phạm Thái Tuế. Bỏ phần "ngày Tuyệt Mệnh" theo yêu cầu
  rút gọn của người dùng (không có cách tính chuẩn theo ngày). 37/37 test engine +
  18/18 test app pass, `flutter analyze` sạch. Người dùng đặt quy tắc mới: code tự
  động commit + push khi xong việc và test pass (không cần bảo "commit" nữa) — áp
  dụng từ đây, đây là commit code đầu tiên theo quy tắc mới.

## 2026-07-03 — Merge lên `master` + build APK, mở rộng Thái Tuế tháng/ngày/giờ + mức nhẹ

- Session: [2026-07-03-thai-tue-mo-rong.md](sessions/2026-07-03-thai-tue-mo-rong.md)
- Trang tạo/cập nhật:
  - [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md) (viết
    lại — mở rộng phạm vi năm/tháng/ngày/giờ + mức nặng/nhẹ)
- Ghi chú: merge `develop` → `master` (tạo nhánh `master` lần đầu) theo yêu cầu
  "build", CI tự chạy. Sau đó mở rộng Thái Tuế sang tháng/ngày/giờ (vẫn so trực
  tiếp Chi cấp đó với Chi năm sinh qua `isTuHanhXung`), thêm 4 cờ ẩn/hiện độc lập
  từng cấp độ ở màn Cài đặt. Bổ sung riêng cho cấp năm: `ThaiTueNamMuc` (nặng/nhẹ)
  — phạm nhẹ khi Chi năm sinh trùng Chi năm ngay trước năm hiện tại, đánh dấu icon
  nhạt hơn. 42/42 test engine + 27/27 test app pass, `flutter analyze` sạch. Sự cố
  đáng chú ý khi viết test: Chi giờ/Chi ngày có thể tình cờ trùng nhóm tứ hành xung
  với Chi năm/tháng của cùng 1 ngày hoặc với các ô khác trong cùng lưới tháng (do
  chu kỳ lặp 12) — phải tìm tổ hợp test bằng vòng lặp tại runtime thay vì giả định
  thủ công, và giới hạn phạm vi assertion đúng 1 ô cụ thể khi cần (xem chi tiết ở
  trang feature). Commit + push `develop` tự động theo quy tắc đã ghi ở vòng trước.

## 2026-07-03 — Tùy chọn "thời điểm đổi năm" cho Thái Tuế

- Session: [2026-07-03-thai-tue-boundary.md](sessions/2026-07-03-thai-tue-boundary.md)
- Trang tạo/cập nhật:
  - [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md) (thêm
    mục "Thời điểm đổi năm Thái Tuế")
- Ghi chú: thêm `ThaiTueYearBoundary` + `thaiTueLunarYear` vào `lunar_engine` — 2 lựa
  chọn xác định năm dùng tính Thái Tuế NĂM: mặc định "mùng 1 Tết" (khớp hành vi gốc,
  đã xác nhận qua code khi người dùng tưởng nhầm hành vi gốc là mốc 23/12) hoặc
  "từ tháng 11 âm năm trước". Phương án thứ 3 (23/12 năm trước) bị người dùng yêu
  cầu bỏ ngay sau khi duyệt plan lần đầu. Chỉ ảnh hưởng cấp năm, không đổi năm sinh
  hồ sơ hay Thái Tuế tháng/ngày/giờ. `SettingsScreen` dùng `RadioGroup` (API mới,
  tránh deprecation warning của `groupValue`/`onChanged` trực tiếp trên
  `RadioListTile` từ Flutter 3.32). 44/44 test engine + 29/29 test app pass,
  `flutter analyze` sạch. Commit + push `develop` tự động theo quy tắc đã có.

## 2026-07-03 — Ghi rõ các điểm khác biệt so với truyền thống trong tài liệu Thái Tuế

- Trang cập nhật: [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md)
  (thêm mục "⚠️ Khác biệt so với cách tính truyền thống / phổ biến")
- Ghi chú: theo yêu cầu người dùng, gộp rõ vào 1 mục riêng (đặt ngay đầu trang) 3
  điểm mà tính năng Thái Tuế đang làm khác cách tính truyền thống/phổ biến: (1)
  Thái Tuế tháng/ngày/giờ là mở rộng riêng của app, không phải khái niệm truyền
  thống (Thái Tuế truyền thống chỉ có ở cấp năm); (2) mức "phạm nhẹ" (trùng Chi
  năm trước) là quy tắc người dùng tự đặt, Claude chưa đối chiếu nguồn tử vi nào
  xác nhận; (3) tùy chọn đổi năm từ tháng 11 âm năm trước là tùy chỉnh người dùng
  tự yêu cầu, khác với mặc định "Mùng 1 Tết" mà đa số lịch vạn niên dùng. Không có
  thay đổi code, chỉ làm rõ tài liệu để không ai nhầm các số liệu này là tra cứu
  chuẩn. Commit + push `develop` theo yêu cầu trực tiếp của người dùng.

## 2026-07-03 — Đưa ghi chú "khác truyền thống" vào cả màn Giới thiệu trong app

- Trang cập nhật:
  - [pages/decisions/collaboration-workflow.md](pages/decisions/collaboration-workflow.md)
    (mở rộng quy ước — ghi ở cả wiki VÀ màn Giới thiệu trong app)
  - [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md) (thêm
    link trỏ tới mục tương ứng trong app)
- Ghi chú: người dùng yêu cầu ghi thêm vào tab "Giới thiệu" của app (không chỉ
  wiki) — thêm 1 `_AboutSection` mới "Thái Tuế trong app này — khác với cách
  tính truyền thống" trong `about_screen.dart`, viết lại 3 điểm khác biệt (tháng/
  ngày/giờ mở rộng riêng, mức "phạm nhẹ" chưa đối chiếu nguồn, tùy chọn đổi năm từ
  tháng 11) theo văn phong dễ hiểu cho người dùng cuối. Cập nhật quy ước làm việc:
  từ nay ghi chú "khác truyền thống" luôn làm ở **2 nơi** — wiki (kỹ thuật) và
  màn Giới thiệu trong app (dễ hiểu). Thêm test kiểm tra section mới hiện đúng
  nội dung. 29/29 test app pass, `flutter analyze` sạch. Commit + push `develop`
  theo yêu cầu trực tiếp của người dùng.

## 2026-07-03 — Đổi tương tác ô lịch: chọn trước (khung vuông), nhấn lại mới mở

- Session: [2026-07-03-chon-truoc-nhan-mo.md](sessions/2026-07-03-chon-truoc-nhan-mo.md)
- Trang tạo/cập nhật:
  - [pages/decisions/ui-interaction-patterns.md](pages/decisions/ui-interaction-patterns.md)
    (mới — pattern "chọn trước, nhấn lại mới thực thi")
  - [pages/features/app-ui.md](pages/features/app-ui.md) (cập nhật mục lưới lịch
    tháng, trỏ tới trang pattern mới)
- Ghi chú: ô lịch trong tab Lịch đổi từ "nhấn 1 lần mở ngay chi tiết" sang "nhấn 1
  lần chỉ chọn (khung vuông viền), nhấn lại đúng ô đang chọn mới mở". Ban đầu đề
  xuất double-tap gesture, người dùng từ chối (không cần đúng nhịp thời gian) —
  đổi sang state "đang chọn" tự quản trong `_MonthGridScreenState`, rẽ nhánh ngay
  trong `onTap` thường. Phát hiện + sửa 1 bug lúc viết test: phải reset trạng thái
  "đang chọn" khi đóng bottom sheet, nếu không lần nhấn sau vào đúng ô đó sẽ mở
  ngay lập tức thay vì cần chọn lại từ đầu. Ghi lại pattern này thành 1 trang
  quyết định UI riêng (không gắn với 1 feature cụ thể) để gợi ý dùng lại sau này,
  theo đúng yêu cầu của người dùng. 30/30 test app pass (thêm 1 test mới), 44/44
  test engine không đổi, `flutter analyze` sạch. Commit + push `develop` tự động.

## 2026-07-03 — Popup chọn ngày tiếng Việt tự động format + đổi tên app "KAP Lịch"

- Session: [2026-07-03-vn-date-picker-ten-app.md](sessions/2026-07-03-vn-date-picker-ten-app.md)
- Trang cập nhật: [pages/features/app-ui.md](pages/features/app-ui.md) (mục dialog
  chọn ngày tự viết + tên app mới)
- Ghi chú: khảo sát source Flutter xác nhận `showDatePicker` gốc không hỗ trợ tùy
  biến `inputFormatters` cho ô nhập tay — tự viết `showVnDatePicker`
  (`app/lib/widgets/vn_date_picker.dart`), tái dùng `CalendarDatePicker` (public
  widget) cho chế độ lịch + `TextFormField` tự viết có `_DateInputFormatter` tự
  chèn dấu `/` khi gõ số cho chế độ nhập tay. Thêm `flutter_localizations` +
  `locale: vi_VN` để lịch hiện tiếng Việt. Đổi tên hiển thị app thành "KAP Lịch"
  (`MaterialApp.title`, `AndroidManifest.xml`, `Info.plist` — giữ nguyên
  `pubspec.yaml name:`/`CFBundleName` vì đó là định danh package nội bộ). Thay cả
  2 nơi dùng `showDatePicker` gốc (lưới lịch tháng, tra cứu ngày) sang dialog mới.
  37/37 test app pass (7 test mới cho dialog), 44/44 test engine không đổi,
  `flutter analyze` sạch. Commit + push `develop` tự động.

## 2026-07-06 — Sửa/xóa hồ sơ, ngày sinh đầy đủ hoặc chỉ năm, miễn trừ trách nhiệm About

- Session: [2026-07-06-sua-xoa-ho-so-birth-lunar-year.md](sessions/2026-07-06-sua-xoa-ho-so-birth-lunar-year.md)
- Trang tạo/cập nhật:
  - [pages/features/profile-thai-tue.md](pages/features/profile-thai-tue.md) (đánh
    dấu quyết định cũ "chỉ bật/tắt, không xóa" đã bị thay thế; thêm mục sửa/xóa hồ
    sơ + `Profile.birthLunarYear`)
  - [pages/features/app-ui.md](pages/features/app-ui.md) (thêm banner miễn trừ
    trách nhiệm ở màn About)
- Ghi chú: theo yêu cầu người dùng, đảo ngược quyết định cũ — hồ sơ giờ **sửa/xóa**
  được (`ProfileStore.updateProfile`/`deleteProfile`, `_ProfileFormDialog` gộp
  thêm/sửa, `_ProfileTile` thêm nút sửa/xóa + dialog xác nhận xóa). Cho nhập đầy đủ
  ngày/tháng/năm sinh (tái dùng `showVnDatePicker`) HOẶC chỉ năm sinh (người già
  không nhớ ngày) qua `SwitchListTile` "Chỉ nhớ năm sinh". Thêm
  `Profile.birthLunarYear` quy đổi năm ÂM LỊCH chính xác qua `solarToLunar` khi biết
  đủ ngày sinh — sửa `month_grid_screen.dart` dùng giá trị này thay `birthYear` thô
  cho MỌI cấp Thái Tuế (trước đó dùng nhầm năm dương lịch làm Chi năm sinh, sai cho
  người sinh đầu tháng 1 dương trước Tết). Không đổi `cungPhi()` (vẫn đúng quy ước
  dùng năm dương lịch). Thêm banner miễn trừ trách nhiệm đầu màn About (luôn hiện,
  không cần mở mục nào) theo yêu cầu người dùng. Bẫy khi viết test: `enterText` đôi
  khi cần thêm `pump()` tường minh trước khi tap nút submit phụ thuộc điều kiện
  (nếu không nút vẫn "disabled" ở tap đó, gây lỗi dây chuyền các bước sau); thêm nội
  dung dài vào đầu `ListView` có thể đẩy phần tử "hiện luôn" ra ngoài vùng dựng sẵn
  ban đầu, cần `scrollUntilVisible`. 46/46 test app pass, 44/44 test engine không
  đổi, `flutter analyze` sạch. Commit + push `develop` tự động theo quy tắc đã có.

## 2026-07-06 — Tính năng Ghi chú (nhắc lặp lại tháng/năm, lưu trữ, sửa/xóa)

- Session: [2026-07-06-tinh-nang-ghi-chu.md](sessions/2026-07-06-tinh-nang-ghi-chu.md)
- Trang tạo/cập nhật:
  - [pages/features/notes.md](pages/features/notes.md) (mới)
- Ghi chú: thêm tab thứ 6 "Ghi chú" — ghi chú lặp lại được mỗi N tháng/năm kể từ
  1 ngày bắt đầu (`Note.occursOn`, thuần Dart, có kẹp ngày cuối tháng/năm nhuận),
  hiện preview TEXT (không phải icon, tự cắt "...") trên ô lịch theo cờ
  `AppSettings.showNotesOnGrid` (Cài đặt), thêm/sửa nhanh 1 ghi chú cho 1 ngày cụ
  thể ngay trong popup chi tiết ngày có sẵn, và màn danh sách riêng (`NotesScreen`)
  quản lý toàn bộ: sửa/xóa từng ghi chú, lưu trữ (không xóa) đơn lẻ hoặc chọn nhiều
  qua long-press, lưu trữ theo khoảng ngày, xem lại/khôi phục mục đã lưu trữ ở tab
  con riêng. `NoteStore` nhân bản pattern `ProfileStore` (shared_preferences).
  Cũng trả lời câu hỏi người dùng về nơi lưu dữ liệu (shared_preferences cục bộ,
  không mất khi cập nhật app bình thường). Bẫy test đáng nhớ: `TabBarView(children:)`
  build đồng thời cả 2 tab (không lazy); nhiều `Scrollable` lồng nhau (PageView +
  SingleChildScrollView + GridView) khiến `scrollUntilVisible` mặc định ném lỗi
  "Too many elements" — phải dùng `ensureVisible` thay thế. 72/72 test app pass,
  44/44 test engine không đổi, `flutter analyze` sạch. Commit + push `develop` tự
  động theo quy tắc đã có.

## 2026-07-07 — Tách repo từ phamkhanhhaxt/calendar, bù nhánh develop bị bỏ sót

- Session: [2026-07-07-tach-repo-va-bo-sung-develop.md](sessions/2026-07-07-tach-repo-va-bo-sung-develop.md)
- Trang tạo/cập nhật:
  - [pages/decisions/repo-split.md](pages/decisions/repo-split.md) (thêm mục
    "Sự cố lúc tách: bỏ sót nhánh develop gốc")
- Ghi chú: repo này được tách từ `phamkhanhhaxt/calendar` làm bản community
  (public), cùng lúc với `kap-calendar-pro` (private). Lúc tách chỉ so với
  `origin/master`, bỏ sót `origin/develop` (đi trước 3 commit) — người dùng
  phát hiện thiếu 2 tính năng đã yêu cầu trước đó (Hồ sơ sửa/xóa, Ghi chú),
  đã cherry-pick bù `0d782a3` + `7e35146` từ `develop` gốc vào `develop` của
  repo này (sạch, chỉ auto-merge `wiki/index.md`, không conflict thật).
  Merge `develop` → `master`, CI build APK thành công.
