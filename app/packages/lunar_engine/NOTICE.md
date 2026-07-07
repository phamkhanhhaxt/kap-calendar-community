# Ghi công (Attribution)

Package này tự viết thuật toán tính lịch âm dương Việt Nam (theo công bố của
Hồ Ngọc Đức, http://www.informatik.uni-leipzig.de/~duc/amlich/), nhưng có tham
khảo/dùng lại 1 phần từ các nguồn mở sau:

## tithi_engine

- Nguồn: https://pub.dev/packages/tithi_engine
- Giấy phép: Apache License 2.0
- Phạm vi dùng: tham khảo cách triển khai các hàm thiên văn nền tảng (vị trí
  Mặt Trời theo VSOP87, vị trí Mặt Trăng theo Meeus, hiệu chỉnh ΔT) khi viết
  `lib/src/astro/`. Nếu có đoạn mã được port/vendor trực tiếp, sẽ ghi chú
  nguồn gốc ngay trong file đó theo đúng yêu cầu của Apache-2.0.

## vnlunar

- Nguồn: https://pub.dev/packages/vnlunar
- Giấy phép: BSD 3-Clause
- Phạm vi dùng: dev_dependency, chỉ dùng làm "oracle" độc lập để so khớp hàng
  loạt kết quả chuyển đổi dương↔âm trong test (`test/vnlunar_diff_test.dart`),
  không đóng gói vào mã nguồn chạy thật của app.

Cả hai giấy phép trên đều permissive (không copyleft), không ràng buộc việc
mở mã nguồn của dự án này.
