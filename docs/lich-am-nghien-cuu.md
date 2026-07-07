# Tổng hợp: Kiến thức & Yêu cầu xây dựng App Lịch Âm

## 1. Bản chất lịch âm dương Việt Nam

Lịch âm Việt Nam thực chất là **âm dương lịch** (lunisolar): tháng theo chu kỳ Mặt Trăng, nhưng có tháng nhuận để khớp với năm Mặt Trời — phục vụ nhu cầu vừa biết ngày (theo trăng) vừa biết mùa vụ (theo mặt trời).

- 12 tháng trăng ≈ 354 ngày, ngắn hơn năm mặt trời (~365.25 ngày) khoảng 11 ngày/năm.
- Cứ khoảng **19 năm có 7 năm nhuận** (chu kỳ Meton) để bù lại độ lệch này.

## 2. Ngày Sóc (mùng 1 đầu tháng)

- Sóc là thời điểm Mặt Trời – Mặt Trăng – Trái Đất thẳng hàng (trăng non). Ngày chứa thời điểm Sóc là mùng 1 âm lịch.
- Chu kỳ giao hội (**synodic month**, Sóc–Sóc) trung bình = **29.53059 ngày** — đây là con số đúng để tính lịch (KHÔNG phải sidereal month).
- Chu kỳ **sidereal** (Mặt Trăng quay 1 vòng quanh Trái Đất so với các sao) = **27.32 ngày** — khác với synodic vì Trái Đất cũng di chuyển quanh Mặt Trời trong lúc đó.
- Khoảng cách giữa 2 điểm Sóc liên tiếp dao động 29.27–29.83 ngày (do quỹ đạo Mặt Trăng là elip, tốc độ không đều) → tháng đủ (30 ngày) và tháng thiếu (29 ngày) xen kẽ **không cố định**, phải tính riêng từng tháng bằng thiên văn học, không theo quy luật cứng.
- Người xưa ban đầu quan sát trực tiếp (đêm không trăng), về sau chuyển sang tính toán bằng bảng thiên văn.

## 3. Tiết khí & tháng nhuận

- **24 tiết khí**: chia năm mặt trời thành 24 điểm, mỗi điểm cách nhau 15° kinh độ Mặt Trời trên hoàng đạo.
- 12 điểm chẵn gọi là **trung khí** (Vũ Thủy, Xuân Phân, Cốc Vũ, Hạ Chí, Đại Thử...) — trung khí gắn với thời tiết/mùa vụ, cách nhau trung bình 30.44 ngày.
- Vì trung khí (30.44 ngày) dài hơn tháng âm lịch (29.53 ngày) → sau một số tháng sẽ xuất hiện **1 tháng âm lịch không chứa trung khí nào** → tháng đó là **tháng nhuận**, mang tên tháng liền trước + chữ "nhuận".
- Quy tắc đầy đủ (theo Hồ Ngọc Đức):
  1. Ngày đầu tháng là ngày Sóc.
  2. Năm thường 12 tháng, năm nhuận 13 tháng.
  3. Ngày Đông Chí luôn rơi vào tháng 11.
  4. Trong năm nhuận, tháng không có trung khí là tháng nhuận. Nếu có 2 tháng không có trung khí, tháng đầu tiên sau Đông Chí được coi là tháng nhuận.
  5. Tính theo kinh tuyến pháp định (Việt Nam: 105°Đ; Trung Quốc: 120°Đ).

## 4. Vì sao chọn tháng 11 làm mốc (chứa Đông Chí)

- Đông Chí (kinh độ Mặt Trời 270°) là ngày ngắn nhất trong năm (ở Bắc bán cầu) — là điểm chí **duy nhất xác định được chính xác tuyệt đối bằng quan sát**, nên dùng làm mốc neo để tránh sai số tích lũy qua nhiều năm.
- Từ tháng chứa Đông Chí (= tháng 11), đếm tiến/lùi để đánh số các tháng còn lại.
- Lịch cổ (nhà Chu) coi tháng Tý (tháng 11) là tháng đầu năm.
- Quy ước 4 điểm chí/phân theo kinh độ Mặt Trời: Xuân Phân = 0°, Hạ Chí = 90°, Thu Phân = 180°, Đông Chí = 270°.

## 5. JDN (Julian Day Number) & lịch dương

- JDN: hệ thống đánh số ngày liên tục, mỗi ngày +1, dùng làm trục thời gian chuẩn cho tính toán thiên văn.
- **Lịch Julius**: do Julius Caesar giới thiệu năm 45 TCN, năm = 365.25 ngày, dùng đến khi có cải cách Gregory.
- **Lịch Gregory** (dương lịch hiện nay, từ 1582): dựa trên lịch Julius nhưng dịch chuyển vài ngày để sửa sai số tích lũy, và đổi quy tắc năm nhuận: chia hết 4 → nhuận; nhưng chia hết 100 thì KHÔNG nhuận; trừ khi chia hết 400 thì vẫn nhuận.

## 6. Lịch sử múi giờ Việt Nam (ảnh hưởng trực tiếp đến tính âm lịch)

| Giai đoạn | Múi giờ |
|---|---|
| Trước 1943 | UTC+7 |
| 1943 – đầu 1945 | UTC+8 (Pháp/Vichy) |
| 4/1945 – 8/1945 | UTC+9 (giờ Nhật) |
| Miền Bắc, 1945–1967 | UTC+8 |
| Miền Nam, 1955–1959 | UTC+7 |
| Miền Nam, 1960–1975 | UTC+8 |
| Miền Bắc, từ 1/1/1968 | UTC+7 (Quyết định 121-CP, 8/8/1967, TT Phạm Văn Đồng ký) |
| Cả nước, từ 13/6/1975 đến nay | UTC+7 (tái khẳng định tại QĐ 134/2002/QĐ-TTg) |

- Lý do đổi 1967: âm lịch phải tính theo giờ chính thức của Việt Nam để đúng với thời điểm trăng thực sự xuất hiện trên đất nước — tránh sai lệch ngày Sóc, tháng đủ/thiếu, năm/tháng nhuận.
- **Hệ quả lịch sử**: Tết Mậu Thân 1968, hai miền Nam–Bắc đón giao thừa lệch nhau gần 1 ngày do dùng múi giờ khác nhau khi tính lịch — được cho là một phần nguyên nhân khiến cuộc Tổng tiến công Tết Mậu Thân mất yếu tố bất ngờ đồng loạt.
- Vì Việt Nam dùng UTC+7 (kinh tuyến 105°) còn Trung Quốc dùng UTC+8 (kinh tuyến 120°, giờ Bắc Kinh), khi điểm Sóc/trung khí rơi sát nửa đêm, lịch âm 2 nước có thể lệch 1 ngày, kéo theo lệch cả tháng nhuận → có năm lịch âm Việt Nam và Trung Quốc khác nhau hẳn 1 tháng (ví dụ 1985, 2007).
- Tổ soạn lịch: Nha Khí tượng, ban đầu dưới chỉ đạo GS. Nguyễn Xiển (1959), sau này có Ban Lịch Nhà nước (tái lập 1998).

## 7. True Solar Time — tính giờ Tý, Ngọ chính xác

### Công thức tổng quát
```
True Solar Time = Giờ đồng hồ + 4×(Kinh độ nơi đó − Kinh độ chuẩn múi giờ) + EoT
```
- Kinh độ chuẩn múi giờ UTC+7 = 105°Đ.
- Mỗi 1° kinh độ lệch = 4 phút thời gian (Trái Đất quay 360°/24h = 15°/giờ = 1°/4 phút).
- Ví dụ Hà Nội (105.85°Đ): lệch = 4×(105.85−105) = +3.4 phút (LMST sớm hơn giờ đồng hồ).

### EoT (Equation of Time — phương trình thời gian)
- Là độ lệch giữa giờ Mặt Trời trung bình và giờ Mặt Trời thực, dao động khoảng −14 đến +16 phút/năm.
- Nguyên nhân: (1) quỹ đạo Trái Đất là elip — tháng 7 ở xa Mặt Trời (viễn nhật/aphelion) nên chạy chậm, tháng 1 gần Mặt Trời (cận nhật/perihelion) nên chạy nhanh (theo định luật Kepler 2: quét diện tích bằng nhau/đơn vị thời gian); (2) trục Trái Đất nghiêng 23.44°.
- Mặt Trời là 1 tiêu điểm của elip quỹ đạo Trái Đất (định luật Kepler 1).

### Công thức Meeus tính EoT chính xác (mục tiêu: sai số dưới 1 giây)
```
EoT = L₀ − 0.0057183° − α + Δψ×cos(ε)
```
- L₀: kinh độ trung bình Mặt Trời (Mean Longitude)
- α: xích kinh biểu kiến Mặt Trời (Apparent Right Ascension) — cần tính qua vị trí thực Mặt Trời
- Δψ: chương động kinh độ (nutation in longitude)
- ε: độ nghiêng hoàng đạo biểu kiến (obliquity of ecliptic)
- 0.0057183°: hiệu chỉnh quang sai (aberration)

Quy trình 6 bước (Meeus chương 28): (1) tính số thế kỷ Julian T từ J2000.0 → (2) tính L₀ → (3) tính dị thường trung bình M, độ lệch tâm e, phương trình tâm C → kinh độ thực → kinh độ biểu kiến λ (có nutation) → (4) tính ε, chuyển λ,ε sang hệ xích đạo ra α → (5) tính nutation Δψ (bảng đầy đủ 63 số hạng, hoặc rút gọn ~4 số hạng chính) → (6) ráp công thức EoT, đổi độ → phút (×4) hoặc giây (×240).

- Độ chính xác: bản đầy đủ (VSOP87 + nutation 63 số hạng) → sai số dưới 1 giây. Bản rút gọn → sai số vài giây đến ~0.1 phút.

### Xác định chính Ngọ / chính Tý
```
Giờ đồng hồ (chính Ngọ) = 12:00 − 4×(kinh độ − 105) − EoT
Giờ đồng hồ (chính Tý) = 00:00 − 4×(kinh độ − 105) − EoT
```

### Lưu ý khác
- Trái Đất tự quay KHÔNG đều (do thủy triều, khí quyển, biến thiên trục quay, ảnh hưởng các hành tinh khác) → tính chính xác cao cần thêm hệ số hiệu chỉnh ΔT (UT1 vs TT).
- Giờ Tý/Ngọ theo lịch cổ là khung 2 tiếng (Tý: 23h–1h, Ngọ: 11h–13h); "chính Tý/chính Ngọ" là tâm điểm chính xác trong khung đó.
- Việt Nam trải dài kinh độ ~102°–110°Đ → chênh lệch True Solar Time giữa 2 đầu đất nước có thể tới ~30 phút.

## 8. Giờ tốt: theo địa phương hay giờ chung?

- **Bản chất truyền thống**: hệ 12 giờ Địa Chi xây dựng dựa trên vị trí Mặt Trời thực tại nơi quan sát (True Solar Time theo địa phương).
- **Thực tế áp dụng hiện nay**: lịch vạn niên/tử vi phổ biến tính theo giờ hành chính UTC+7 thống nhất, KHÔNG hiệu chỉnh theo kinh độ từng vùng → gây sai số 10–20 phút ở các vùng xa kinh tuyến 105° (Cà Mau, Móng Cái...).
- **Gợi ý cho app**: mặc định hiển thị theo giờ hành chính chung (quen thuộc, khớp lịch phổ thông); có tùy chọn "hiệu chỉnh theo vị trí thực" cho người dùng cần độ chính xác cao — có thể làm tính năng nâng cao/khác biệt.

## 9. Hệ Can Chi

- Can (10: Giáp, Ất, Bính...) + Chi (12: Tý, Sửu, Dần...) ghép cặp, lặp chu kỳ 60 (Lục Thập Hoa Giáp).
- Gắn cho năm, tháng, ngày, giờ — dùng để tính tuổi, xem ngày tốt xấu, tử vi.

## 10. Công cụ/thư viện đề xuất

- **Astronomy Engine** (JS/Python) hoặc tương đương dùng VSOP87 — tránh tự code lại toàn bộ chuỗi biến đổi tọa độ thiên văn từ đầu.
- Tham khảo **thuật toán Hồ Ngọc Đức** làm chuẩn đối chiếu (đã kiểm chứng khớp lịch chính thức Việt Nam, http://www.informatik.uni-leipzig.de/~duc/amlich/).
- Sách gốc tham khảo thuật toán: *"Astronomical Algorithms"* — Jean Meeus.

---

# YÊU CẦU GHIM — App Lịch Âm (độ chính xác cao)

**Nguyên tắc cốt lõi**: Mọi tính toán thiên văn phải chính xác từng giây, dùng thuật toán chuẩn (Meeus/VSOP87), không dùng công thức xấp xỉ thô.

1. **Điểm Sóc**: dùng thuật toán chính xác (Meeus/ELP hoặc Astronomy Engine), quy đổi UTC → giờ Việt Nam theo đúng múi giờ lịch sử tương ứng (xem bảng mục 6).

2. **Tiết khí/trung khí**: dựa trên kinh độ Mặt Trời thực (apparent solar longitude), chia 24×15°. Trung khí xác định tháng nhuận theo đúng 5 quy tắc ở mục 3. Tháng chứa Đông Chí = tháng 11 (mốc neo).

3. **Múi giờ lịch sử**: hỗ trợ tra cứu chính xác theo từng giai đoạn (bảng mục 6), đặc biệt xử lý giai đoạn 1968–1975 (2 lịch Bắc/Nam khác nhau) và 1789–1802 (nghi vấn lịch Tây Sơn).

4. **True Solar Time cho giờ Tý/Ngọ, giờ Hoàng Đạo**: công thức đầy đủ mục 7, EoT tính theo Meeus đầy đủ (không dùng công thức lượng giác xấp xỉ), mục tiêu sai số dưới 1 giây. Cho phép nhập kinh độ cụ thể của người dùng, không mặc định cả nước dùng chung 105°. Mặc định hiển thị giờ hành chính chung, có tùy chọn hiệu chỉnh theo vị trí thực (tính năng nâng cao).

5. **Công cụ/thư viện**: Astronomy Engine (VSOP87) hoặc tương đương; đối chiếu kết quả với thuật toán Hồ Ngọc Đức.

6. **Trang About/Lịch sử lịch pháp**: app cần có mục giới thiệu cho người dùng đọc, bao gồm:
   - Giải thích ngày Sóc, chu kỳ synodic vs sidereal
   - Quy tắc tháng nhuận, trung khí
   - Vì sao chọn Đông Chí/tháng 11 làm mốc
   - Lịch sử múi giờ Việt Nam và ảnh hưởng đến âm lịch (bao gồm sự kiện Tết Mậu Thân 1968)
   - Khác biệt lịch âm Việt Nam vs Trung Quốc
   - Giải thích True Solar Time, EoT, giờ Tý/Ngọ

---

*Tài liệu này tổng hợp toàn bộ nội dung trao đổi, dùng làm input khi chuyển sang Claude Code để bắt đầu xây dựng app (theo quy trình BMAD: Analyst → PM → Architect → Dev/QA).*
