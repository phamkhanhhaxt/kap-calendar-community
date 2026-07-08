# lunar_engine — engine tính lịch âm dương Việt Nam

Package Dart thuần (`app/packages/lunar_engine/`, không phụ thuộc Flutter)
implement thuật toán Hồ Ngọc Đức: Sóc, tiết khí, tháng nhuận, Can Chi, Nạp
Âm, Cung Phi. Đã có 32 test, tất cả xanh.

## Nội dung

### Cấu trúc

```
lib/src/
  astro/            # primitive thiên văn thuần (không biết gì về lịch VN)
    julian_day.dart     # jdFromDate/jdToDate (Meeus ch.7)
    sun_position.dart   # sunLongitude() — Meeus ch.25 rút gọn
    moon_position.dart  # newMoon(k) — Meeus ch.47 rút gọn
  timezone/
    vn_historical_offset.dart  # bảng múi giờ VN theo vùng Bắc/Nam + mốc thời gian
  lunar/
    new_moon_finder.dart  # newMoonLocalJdn(k) — Sóc quy đổi giờ VN
    solar_terms.dart      # majorTermIndex() — chỉ số 0-11 (30°/đơn vị)
    leap_month.dart        # lunarMonth11Start(), leapMonthOffset()
    lunar_calendar.dart    # solarToLunar()/lunarToSolar() — API chính
  canchi/
    can_chi.dart    # Can Chi năm/tháng/ngày/giờ
    nap_am.dart     # 60 Nạp Âm (Mệnh)
    cung_menh.dart  # Cung Phi Bát Trạch (năm sinh + giới tính)
  model/
    lunar_date.dart # LunarDate(day, month, year, isLeapMonth)
```

Barrel export công khai: `lib/lunar_engine.dart`.

### Quyết định kỹ thuật quan trọng

- **Engine tự viết**, không dùng package có sẵn làm runtime dependency (xem
  [decisions/tech-stack.md](../decisions/tech-stack.md)). `vnlunar` (BSD-3)
  chỉ là dev-dependency dùng để so khớp lúc test.
- **Múi giờ tham số hoá theo lịch sử thật** (`VnRegion.bac`/`nam`), không
  hardcode hằng UTC+7 như hầu hết implementation phổ biến khác — đây là
  điểm khác biệt chính so với `vnlunar`/`full_calender`. Mặc định dùng dòng
  thời gian Miền Bắc (`vnOfficialUtcOffsetHours`) làm "chính thức".
- **Can Chi tháng nhuận**: quy ước dùng chung Can Chi với tháng chính nó
  mang tên (vd tháng 4 nhuận = Can Chi tháng 4) — 1 trong vài quy ước tồn
  tại, không phải "chuẩn" duy nhất, ghi rõ trong code.
- **Giờ Can Chi**: giản lược không phân biệt "Tý sơ/Tý chính" (dùng Can Chi
  ngày dân sự 00:00-23:59 cho cả khung giờ Tý 23h-1h) — giản lược phổ biến
  ở lịch vạn niên phổ thông, ghi rõ trong code là giới hạn đã biết.

### Kiểm chứng (đã chạy, tất cả pass)

1. Primitive thiên văn đối chiếu mốc công bố độc lập: Đông Chí 2020
   (21/12 10:02 UTC), Xuân Phân 2020 (20/3 03:50 UTC), Sóc 6/1/2000 (18:14
   UTC) — nguồn timeanddate.com/almanac, sai số dưới ngưỡng kỳ vọng của
   công thức Meeus rút gọn.
2. Golden dates: Tết 2020/2023/2024 (25/1, 22/1, 10/2), biên tháng nhuận
   2020 (nhuận tháng 4 bắt đầu 23/5/2020) và 2023 (nhuận tháng 2, xác nhận
   nội bộ đúng 1 giai đoạn nhuận trong năm) — đối chiếu báo chí VN.
3. So khớp hàng loạt với `vnlunar` toàn bộ 1900-1942 và 1968-2100 (2 giai
   đoạn cả 2 bên đều UTC+7) — khớp tuyệt đối, không có ngày nào lệch.
4. Xác nhận CÓ lệch có chủ đích với `vnlunar` ở 1943-1967 (do
   `vn_historical_offset.dart` dùng đúng UTC+8/+9 lịch sử thay vì hằng
   UTC+7) — chứng minh việc mô hình hoá lịch sử có tác dụng thật.
5. Can Chi ngày 1/1/2000 = Mậu Ngọ (đối chiếu xemlicham.com/baonghean.vn).
6. Cung Phi (2026-07-08, đã SỬA LỖI công thức cũ): `cungPhi()` nay nhận
   tham số `birthLunarYear` (năm ÂM LỊCH, trước đây nhận nhầm năm dương
   lịch) và dùng công thức chuẩn Cửu Cung/số Kua (`x=birthLunarYear-1`,
   `y=x mod 9`, Nam `z=10-y`/Nữ `z=y+5`, `z-=9` nếu `z>9`) — công thức cũ
   sai ở ca số 5 (Nam ra Càn thay vì đúng phải là Khôn). Kiểm chứng 5 ví dụ
   độc lập: Nam 1990→Khảm, Nữ 1990→Cấn, Nam 2005→Tốn (3 ca này công thức cũ
   và mới trùng kết quả nên bug "vô hình" trước đây), **Nam 1995→Khôn** (ca
   số 5 — bắt đúng lỗi công thức cũ), Nữ 1996→Khôn (ca `z>9`).

### Giới hạn đã biết (chấp nhận theo phạm vi v1)

- Múi giờ Miền Nam giai đoạn 1945-1954 không có tư liệu rõ trong nghiên cứu
  gốc — tạm giả định nối tiếp UTC+7, ghi rõ trong code.
- Không xử lý nghi vấn lịch Tây Sơn 1789-1802.
- Chưa làm True Solar Time/EoT (để sau v1, xem tech-stack.md).

Xem thêm: [app-ui.md](app-ui.md) — 4 màn hình Flutter dùng engine này.

## Nguồn
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)
- Thuật toán gốc: `docs/lich-am-nghien-cuu.md`, và công bố Hồ Ngọc Đức
  (http://www.informatik.uni-leipzig.de/~duc/amlich/calrules_vn.html).

_Cập nhật lần cuối: 2026-07-03_
