import 'package:lunar_engine/src/canchi/cung_menh.dart';
import 'package:test/test.dart';

/// Công thức mới (chuẩn Cửu Cung / số Kua), nhận năm sinh ÂM LỊCH:
/// x = birthLunarYear - 1; y = x mod 9; Nam: z = 10 - y, Nữ: z = y + 5;
/// nếu z > 9 thì z -= 9; tra 1-9: 1=Khảm,2=Khôn,3=Chấn,4=Tốn,
/// 5=(Nam->Khôn, Nữ->Cấn),6=Càn,7=Đoài,8=Cấn,9=Ly.
void main() {
  test('Nam sinh (âm lịch) 1990 -> Khảm, Thủy, Đông Tứ Mệnh', () {
    // x=1989, y=1989 mod 9=0, z=10-0=10>9 -> z=1 -> Khảm.
    final c = cungPhi(1990, Gender.nam);
    expect(c, CungPhi.kham);
    expect(c.nguHanh, 'Thủy');
    expect(c.laDongTuMenh, isTrue);
  });

  test('Nữ sinh (âm lịch) 1990 -> Cấn, Thổ, Tây Tứ Mệnh', () {
    // x=1989, y=0, z=0+5=5 -> Nữ ca 5 -> Cấn.
    final c = cungPhi(1990, Gender.nu);
    expect(c, CungPhi.can);
    expect(c.nguHanh, 'Thổ');
    expect(c.laDongTuMenh, isFalse);
  });

  test('Nam sinh (âm lịch) 2005 -> Tốn, Mộc, Đông Tứ Mệnh', () {
    // x=2004, y=2004 mod 9=6, z=10-6=4 -> Tốn.
    final c = cungPhi(2005, Gender.nam);
    expect(c, CungPhi.ton);
    expect(c.nguHanh, 'Mộc');
    expect(c.laDongTuMenh, isTrue);
  });

  test(
    'Nam sinh (âm lịch) 1995 -> Khôn (ca số 5 — xác nhận sửa lỗi công thức '
    'cũ từng tính sai thành Càn ở trường hợp này)',
    () {
      // x=1994, y=1994 mod 9=5, z=10-5=5 -> Nam ca 5 -> Khôn.
      final c = cungPhi(1995, Gender.nam);
      expect(c, CungPhi.khon);
      expect(c.nguHanh, 'Thổ');
      expect(c.laDongTuMenh, isFalse);
    },
  );

  test('Nữ sinh (âm lịch) 1996 -> Khôn (ca z > 9, phải trừ lại 9)', () {
    // x=1995, y=1995 mod 9=6, z=6+5=11>9 -> z=2 -> Khôn.
    final c = cungPhi(1996, Gender.nu);
    expect(c, CungPhi.khon);
    expect(c.nguHanh, 'Thổ');
    expect(c.laDongTuMenh, isFalse);
  });
}
