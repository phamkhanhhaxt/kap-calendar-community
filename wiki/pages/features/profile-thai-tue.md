# Đa hồ sơ cá nhân + đánh dấu Thái Tuế (năm/tháng/ngày/giờ)

Màn Hồ sơ lưu được nhiều người (persist qua `shared_preferences`), mỗi
người sửa/xóa/bật-tắt được (xem mục **Sửa/xóa hồ sơ + ngày sinh đầy đủ**
bên dưới — **thay thế** quyết định "chỉ bật/tắt, không xóa" của phiên
2026-07-03, đổi lại theo yêu cầu người dùng); lịch tháng đánh dấu Thái Tuế ở
cả 4 cấp độ (năm/tháng/ngày/giờ), mỗi cấp độ ẩn/hiện được độc lập qua màn
Cài đặt.

## ⚠️ Khác biệt so với cách tính truyền thống / phổ biến

Đọc mục này trước khi dùng số liệu Thái Tuế trong app để tư vấn cho người
khác — 3 điểm sau đây là **tùy chỉnh của app / theo yêu cầu riêng của người
dùng**, không phải tra cứu từ 1 nguồn tử vi/lịch vạn niên chuẩn nào. Nội
dung này cũng đã hiện ngay trong app, ở tab "Giới thiệu" → mục "Thái Tuế
trong app này — khác với cách tính truyền thống" (`about_screen.dart`).

1. **Thái Tuế tháng/ngày/giờ không phải khái niệm truyền thống.** Sách vở
   và lịch vạn niên phổ thông chỉ nói đến Thái Tuế theo **năm**. App tự mở
   rộng, dùng lại đúng công thức tứ hành xung của năm để áp cho tháng/ngày/
   giờ, theo yêu cầu người dùng — đây là quy ước riêng của app, không phải
   thứ có tên gọi/công thức chuẩn ở những cấp đó trong tử vi truyền thống.
2. **Mức "phạm nhẹ" ở Thái Tuế năm** (Chi năm sinh trùng Chi năm ngay
   trước năm hiện tại, VD năm nay Ngọ thì người sinh năm Tỵ cũng phạm mức
   nhẹ) — quy tắc này do **người dùng tự đặt ra và yêu cầu code thẳng**,
   Claude **chưa nghiên cứu/đối chiếu** với nguồn tử vi truyền thống nào
   (có thể trùng hoặc gần với khái niệm "Phạm Tiền Thái Tuế" ở 1 số trường
   phái, nhưng chưa xác minh — không nên coi là đã kiểm chứng).
3. **Tùy chọn đổi năm Thái Tuế từ tháng 11 âm năm trước.** Đa số lịch vạn
   niên/tử vi phổ thông đổi năm Thái Tuế đúng **Mùng 1 Tết** — đây cũng là
   mặc định của app. Tùy chọn "từ tháng 11 âm năm trước" (đổi sớm 2 tháng)
   là do người dùng chủ động yêu cầu thêm để dùng riêng, tự nhận đây là
   cách làm khác số đông, không phải quy ước phổ biến.

## Nội dung

### Tứ hành xung (công thức nền dùng cho cả 4 cấp độ)
3 nhóm 4 Chi, cùng nhóm mà khác nhau thì coi là xung khắc:
- Tứ Sinh: Dần, Thân, Tỵ, Hợi
- Tứ Bại (Đào Hoa): Tý, Ngọ, Mão, Dậu
- Tứ Mộ (Tứ Khố): Thìn, Tuất, Sửu, Mùi

Hàm `isTuHanhXung(chiIndexA, chiIndexB)` ở
`packages/lunar_engine/lib/src/canchi/tu_hanh_xung.dart` (export qua
barrel). Tháng/ngày/giờ đều so trực tiếp Chi cấp đó với Chi năm sinh qua
hàm này (không có mức độ nặng/nhẹ, chỉ 1 mức phạm/không phạm).

### Thái Tuế NĂM — riêng cấp này có 2 mức độ
Ngoài tứ hành xung ("phạm nặng"), người dùng bổ sung thêm quy tắc: nếu Chi
năm sinh **trùng với Chi của năm ngay trước năm hiện tại** thì cũng phạm
Thái Tuế, nhưng ở mức **nhẹ hơn** (icon mờ hơn trên lịch). Ví dụ năm nay
Ngọ, năm trước là Tỵ → người sinh năm Tỵ phạm Thái Tuế năm nay (mức nhẹ).
Quy tắc "nhẹ" này **chỉ áp dụng cho năm**, không áp dụng cho tháng/ngày/giờ.

Hàm `thaiTueNamMuc(currentYearChiIndex, birthChiIndex) -> ThaiTueNamMuc`
(cùng file `tu_hanh_xung.dart`) trả về `phamNang` / `phamNhe` /
`khongPham`, ưu tiên kiểm tra `phamNang` trước.

**Lưu ý minh bạch domain**: "Thái Tuế" đúng nghĩa truyền thống chỉ tính theo
**năm**. Việc áp dụng công thức tứ hành xung cho tháng/ngày/giờ là **mở
rộng theo yêu cầu người dùng**, không phải khái niệm chuẩn có tên gọi
truyền thống riêng ở các mức đó — đặt tên "Thái Tuế (tháng/ngày/giờ)" theo
đúng cách người dùng gọi. Tương tự, "ngày Tuyệt Mệnh" (nghiên cứu domain
trước đó cho thấy không có công thức chuẩn theo ngày cho khái niệm Bát
Trạch Du Niên này) **không** được dùng làm tên gọi ở đây.

### Lưu trữ hồ sơ
- `Profile` (`app/lib/models/profile.dart`): id, name, birthYear,
  `birthMonth`/`birthDay` (nullable), gender, enabled + `toJson`/`fromJson`.
- `ProfileStore extends ChangeNotifier` (`app/lib/settings/profile_store.dart`):
  load/lưu danh sách dạng JSON qua `shared_preferences` (key `profiles`).
  `addProfile`, `toggleEnabled(id)`, `updateProfile(updated)`,
  `deleteProfile(id)`.

### Sửa/xóa hồ sơ + ngày sinh đầy đủ hoặc chỉ năm (2026-07-06)
Theo yêu cầu người dùng, đổi lại quyết định cũ "chỉ bật/tắt, không xóa":
- `ProfileScreen` (`app/lib/features/profile/profile_screen.dart`):
  `_ProfileTile.trailing` giờ có thêm 2 `IconButton` (sửa/xóa) trước
  `Switch`. Xóa có `AlertDialog` xác nhận trước khi gọi
  `store.deleteProfile`.
- Dialog thêm/sửa gộp chung thành `_ProfileFormDialog(existing: Profile?)`
  — `existing == null` là thêm mới, khác `null` là sửa (điền sẵn dữ liệu
  cũ, giữ nguyên `id`/`enabled` khi submit).
- Form có thêm `SwitchListTile` "Chỉ nhớ năm sinh" (mặc định **tắt** — ưu
  tiên nhập đầy đủ ngày sinh vì chính xác hơn cho Thái Tuế):
  - Tắt (mặc định): nút mở `showVnDatePicker` (dialog chọn ngày tiếng Việt
    có sẵn từ vòng trước) để chọn đủ ngày/tháng/năm sinh dương lịch.
  - Bật: hiện lại `TextField` "Năm sinh" (chỉ nhập số năm) — dành cho
    người không nhớ ngày/tháng sinh cụ thể (VD người già).

**Vì sao cần biết đủ ngày sinh**: cùng 1 năm dương lịch vẫn có thể ứng với
2 năm ÂM LỊCH khác nhau (VD sinh đầu tháng 1 dương, trước Tết, thuộc năm âm
lịch TRƯỚC năm dương lịch ghi trên giấy khai sinh) — ảnh hưởng trực tiếp
đến Chi năm sinh dùng để tính Thái Tuế. `Profile.birthLunarYear` (getter,
`app/lib/models/profile.dart`) giải quyết việc này:
```dart
bool get hasFullBirthDate => birthMonth != null && birthDay != null;

int get birthLunarYear =>
    hasFullBirthDate ? solarToLunar(birthDay!, birthMonth!, birthYear).year : birthYear;
```
Nếu biết đủ ngày sinh, quy đổi chính xác qua `solarToLunar`; nếu chỉ biết
năm, chấp nhận dùng thẳng năm đó (giản lược, có thể lệch cho người sinh đầu
năm dương lịch trước Tết — không tránh được nếu không biết ngày). **Toàn bộ
tính Chi năm sinh cho Thái Tuế (`_profilesXungKhacChi`,
`_profilesThaiTueNam` ở `month_grid_screen.dart`) đã đổi từ `p.birthYear`
sang `p.birthLunarYear`** — hồ sơ chỉ biết năm thì `birthLunarYear ==
birthYear` nên hành vi giữ nguyên, không phá vỡ dữ liệu/test cũ.

Cập nhật (2026-07-08): `cungPhi()` (Cung Phi Bát Trạch) trước đây dùng
`birthYear` (năm DƯƠNG lịch) — **sai**, quy ước Cung Phi chuẩn tính theo
năm ÂM lịch. Đã sửa `profile_screen.dart` để gọi
`cungPhi(profile.birthLunarYear, profile.gender)` — dùng chung getter
`birthLunarYear` với Thái Tuế. Xem chi tiết công thức mới ở
[lunar-engine.md](lunar-engine.md) mục "Cung Phi".

### Tùy chọn ẩn/hiện độc lập từng cấp độ (`AppSettings` + `SettingsScreen`)
4 cờ độc lập trong `AppSettings`: `showThaiTueNam`, `showThaiTueThang`,
`showThaiTueNgay`, `showThaiTueGio` (mặc định `true` cả 4). `SettingsScreen`
hiện 4 `SwitchListTile` riêng dưới nhóm "Đánh dấu Thái Tuế trên lịch" — bật/
tắt loại nào không ảnh hưởng loại khác.

### Thời điểm đổi năm Thái Tuế (chỉ ảnh hưởng cấp NĂM)
`AppSettings.thaiTueYearBoundary` (`ThaiTueYearBoundary`, radio 2 lựa chọn ở
`SettingsScreen`, dùng `RadioGroup` — API mới thay `groupValue`/`onChanged`
trực tiếp trên `RadioListTile` đã bị deprecated từ Flutter 3.32):
- `tuMungMotThangGieng` (**mặc định**, khớp hành vi gốc): năm Thái Tuế = luôn
  `lunar.year` (đổi đúng Mùng 1 Tết).
- `tuThang11NamTruoc`: nếu ngày đang xem rơi vào tháng âm 11 hoặc 12, tính
  là năm Thái Tuế kế tiếp (`lunar.year + 1`) — coi như "sang năm" sớm 2
  tháng; tháng 1-10 giữ nguyên.

Hàm `thaiTueLunarYear(LunarDate lunar, ThaiTueYearBoundary boundary) -> int`
ở `tu_hanh_xung.dart`. **Chỉ** ảnh hưởng năm dùng để so Chi ở cấp NĂM — không
đổi năm sinh hồ sơ (`Profile.birthYear` là số cố định người dùng nhập, không
suy ra từ ngày), và không ảnh hưởng Thái Tuế tháng/ngày/giờ (3 cấp đó dùng
thẳng Chi tháng/ngày/giờ, không phụ thuộc khái niệm "năm nào" — xem
`monthCanChiIndex`/`dayCanChiIndex`/`hourCanChiIndex`, không nhận tham số
năm). Phương án "từ 23/12 năm trước" đã được cân nhắc rồi người dùng yêu cầu
bỏ, chỉ giữ 2 lựa chọn trên.

### UI hiển thị (`month_grid_screen.dart`)
- `_DayCell`: tối đa 3 icon cạnh nhau (năm/tháng/ngày, mỗi icon chỉ hiện
  nếu cờ tương ứng bật VÀ có hồ sơ đang bật phạm ở cấp đó): key
  `thai-tue-year-marker` (đậm, phạm nặng), `thai-tue-year-marker-nhe` (mờ
  hơn, chỉ hiện khi không có ai phạm nặng), `thai-tue-month-marker`,
  `thai-tue-day-marker`. Không có icon riêng cho giờ (1 ô = 1 ngày, không
  có khái niệm giờ ở mức lưới).
- `_DayDetailSheet`: section "Thái Tuế" liệt kê từng hồ sơ theo cấp độ
  ("Thái Tuế (năm): <tên>" / "(năm, nhẹ)" / "(tháng)" / "(ngày)"), cộng
  thêm 1 dòng riêng cho mỗi khối trong 12 khối Can Chi giờ có hồ sơ xung
  khắc ("Thái Tuế giờ <Chi> (<start>h-<end>h): <tên>") nếu `showThaiTueGio`
  bật.

### Bẫy khi test
- `ProfileStore.addProfile`/`toggleEnabled` gọi `SharedPreferences.getInstance()`
  thật — mọi test file dùng đến (kể cả gián tiếp qua widget) đều phải có
  `SharedPreferences.setMockInitialValues({})` trong `setUp`, nếu không
  `flutter test` sẽ **treo vô thời hạn** (platform channel không có handler
  trong môi trường test).
- Chi **ngày** lặp lại theo chu kỳ 12 ngày trong khi Chi **năm/tháng** gần
  như không đổi trong cả 1 lưới tháng đang xem — khi viết test kiểm tra
  "không có icon nào trong cả lưới", chỉ áp dụng được cho năm/tháng; với
  ngày phải giới hạn kiểm tra vào đúng 1 ô cụ thể (`find.descendant`), vì
  nhiều ô khác trong cùng lưới hoàn toàn có thể tình cờ trùng nhóm tứ hành
  xung với hồ sơ đang test.

## Nguồn
- [wiki/sessions/2026-07-03-da-ho-so-thai-tue.md](../../sessions/2026-07-03-da-ho-so-thai-tue.md)
- [wiki/sessions/2026-07-03-thai-tue-mo-rong.md](../../sessions/2026-07-03-thai-tue-mo-rong.md)
- [wiki/sessions/2026-07-03-thai-tue-boundary.md](../../sessions/2026-07-03-thai-tue-boundary.md)
- [wiki/sessions/2026-07-06-sua-xoa-ho-so-birth-lunar-year.md](../../sessions/2026-07-06-sua-xoa-ho-so-birth-lunar-year.md)

_Cập nhật lần cuối: 2026-07-06_
