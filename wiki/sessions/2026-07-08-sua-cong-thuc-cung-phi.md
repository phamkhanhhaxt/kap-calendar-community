# 2026-07-08 — Sửa công thức Cung Phi (bugfix chung, đồng bộ từ repo pro)

## Người dùng yêu cầu / quyết định gì
- Trong lúc Claude giải thích code Cung Phi hiện tại (bên repo pro, theo
  câu hỏi "hồ sơ lấy mốc gì để tính cung"), người dùng phát hiện công thức
  đang SAI ("thế thì chưa đúng cung phi rồi"), yêu cầu chờ để cung cấp công
  thức đúng.
- Người dùng cung cấp công thức đầy đủ (nhận năm sinh ÂM LỊCH):
  `x = birthLunarYear - 1`; `y = x mod 9`; Nam `z = 10 - y`, Nữ `z = y + 5`;
  nếu `z > 9` thì `z -= 9`; tra 1-9: 1=Khảm,2=Khôn,3=Chấn,4=Tốn,
  5=(Nam→Khôn, Nữ→Cấn),6=Càn,7=Đoài,8=Cấn,9=Ly.
- Qua Plan Mode, Claude phát hiện điểm mơ hồ ở bước 1 ("lấy năm sinh trừ 1"
  — trừ trên năm gì, số nguyên hay chuỗi?) và hỏi lại; người dùng xác nhận
  **"1-a, 2-cả 2 repo, bên pro chỉ hơn phần giới thiệu thôi"**: (a)
  `x = birthLunarYear - 1` (phép trừ số nguyên đơn giản trên năm đã quy đổi
  âm lịch); (2) công thức sửa lỗi áp dụng **CẢ 2 REPO** (bugfix code
  chung) — repo này chỉ nhận phần sửa công thức, KHÔNG có phần giải thích
  mở rộng trên màn Giới thiệu (phần đó chỉ làm bên pro).

## Claude đã làm gì
- `cung_menh.dart`: viết lại `cungPhi()` theo công thức mới, đổi tên tham
  số `birthYear` → `birthLunarYear` (đổi Ý NGHĨA tham số, ghi rõ trong doc
  comment — hàm giờ nhận năm ÂM LỊCH, không phải dương lịch như trước);
  sửa `_cungPhiFromDigit` case 5: `CungPhi.cang` → `CungPhi.khon` (Nam).
  Xóa hoàn toàn công thức cũ (nhánh trước/sau năm 2000, dùng năm dương
  lịch).
- `cung_menh_test.dart`: thay 3 test cũ bằng 5 test theo công thức mới, mỗi
  test ghi chú tính tay từng bước; đặc biệt thêm ca **Nam sinh 1995 →
  Khôn** để bắt lỗi hồi quy — đây chính là ca số 5 mà công thức cũ từng
  tính sai thành Càn (3 ca cũ 1990 Nam/Nữ, 2005 Nam đều KHÔNG rơi vào ca số
  5 nên công thức cũ và mới trùng kết quả — giải thích vì sao bug tồn tại
  âm thầm từ trước tới giờ mà không ai phát hiện qua test cũ).
- `profile_screen.dart`: đổi lời gọi `cungPhi(profile.birthYear, ...)` →
  `cungPhi(profile.birthLunarYear, ...)` — đây là điểm gọi DUY NHẤT trong
  toàn bộ app layer.
- `profile.dart`: sửa lại doc comment của `birthLunarYear` — câu cũ nói
  `birthYear` (dương lịch) "dùng cho Cung Phi" nay sai, cập nhật thành
  "dùng cho Chi năm sinh (Thái Tuế) VÀ Cung Phi". Không đổi code, getter đã
  đúng sẵn từ trước (dùng chung cho cả 2 tính năng).
- Wiki: cập nhật mục kiểm chứng Cung Phi ở `lunar-engine.md` (sửa ý 6), sửa
  đoạn SAI ở `profile-thai-tue.md` (trước đây viết nhầm "cungPhi vẫn dùng
  birthYear dương lịch, không đổi", nay đã sai vì đã đổi sang
  `birthLunarYear`).

## Kiểm chứng
- `dart test` (lunar_engine): 46/46 pass.
- `flutter analyze`: sạch, không lỗi/warning.
- `flutter test` (app): 72/72 pass (không đổi test nào ngoài
  `cung_menh_test.dart` — repo này không có màn About screen mở rộng nên
  không cần sửa `about_screen_test.dart` như bên pro).

## Xác nhận
Plan được duyệt qua Plan Mode (ExitPlanMode với 2 câu hỏi làm rõ, người
dùng trả lời "1-a, 2-cả 2 repo, bên pro chỉ hơn phần giới thiệu thôi").
Chưa có xác nhận "chạy tốt" trên thiết bị thật cho riêng vòng sửa lỗi này
tại thời điểm ghi.
