import 'package:lunar_engine/src/canchi/cung_menh.dart';
import 'package:test/test.dart';

/// Đối chiếu với 3 ví dụ độc lập tìm thấy trên các trang phong thủy phổ
/// biến (wiki.batdongsan.com.vn, vinhomes.vn...) — bao phủ cả nam/nữ và
/// trước/sau mốc năm 2000 (2 công thức khác nhau).
void main() {
  test('Nam sinh 1990 -> Khảm, Thủy, Đông Tứ Mệnh', () {
    final c = cungPhi(1990, Gender.nam);
    expect(c, CungPhi.kham);
    expect(c.nguHanh, 'Thủy');
    expect(c.laDongTuMenh, isTrue);
  });

  test('Nữ sinh 1990 -> Cấn, Thổ, Tây Tứ Mệnh', () {
    final c = cungPhi(1990, Gender.nu);
    expect(c, CungPhi.can);
    expect(c.nguHanh, 'Thổ');
    expect(c.laDongTuMenh, isFalse);
  });

  test('Nam sinh 2005 -> Tốn, Mộc, Đông Tứ Mệnh', () {
    final c = cungPhi(2005, Gender.nam);
    expect(c, CungPhi.ton);
    expect(c.nguHanh, 'Mộc');
    expect(c.laDongTuMenh, isTrue);
  });
}
