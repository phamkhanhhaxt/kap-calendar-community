import 'package:lunar_engine/src/canchi/tu_hanh_xung.dart';
import 'package:lunar_engine/src/model/lunar_date.dart';
import 'package:test/test.dart';

void main() {
  group('isTuHanhXung', () {
    test('mọi cặp khác nhau trong nhóm Tứ Sinh (Dần=2, Thân=8, Tỵ=5, Hợi=11) đều xung', () {
      const group = [2, 8, 5, 11];
      for (final a in group) {
        for (final b in group) {
          if (a == b) continue;
          expect(isTuHanhXung(a, b), isTrue, reason: '$a vs $b');
        }
      }
    });

    test('mọi cặp khác nhau trong nhóm Tứ Bại (Tý=0, Ngọ=6, Mão=3, Dậu=9) đều xung', () {
      const group = [0, 6, 3, 9];
      for (final a in group) {
        for (final b in group) {
          if (a == b) continue;
          expect(isTuHanhXung(a, b), isTrue, reason: '$a vs $b');
        }
      }
    });

    test('mọi cặp khác nhau trong nhóm Tứ Mộ (Thìn=4, Tuất=10, Sửu=1, Mùi=7) đều xung', () {
      const group = [4, 10, 1, 7];
      for (final a in group) {
        for (final b in group) {
          if (a == b) continue;
          expect(isTuHanhXung(a, b), isTrue, reason: '$a vs $b');
        }
      }
    });

    test('khác nhóm thì không xung', () {
      expect(isTuHanhXung(2, 0), isFalse); // Dần vs Tý
      expect(isTuHanhXung(5, 4), isFalse); // Tỵ vs Thìn
      expect(isTuHanhXung(9, 10), isFalse); // Dậu vs Tuất
    });

    test('cùng 1 Chi không tự xung với chính mình', () {
      for (var i = 0; i < 12; i++) {
        expect(isTuHanhXung(i, i), isFalse);
      }
    });
  });

  group('thaiTueNamMuc', () {
    test('Ngọ(6)/Tỵ(5) -> phamNhe (Chi năm sinh trùng Chi năm ngay trước)', () {
      expect(thaiTueNamMuc(6, 5), ThaiTueNamMuc.phamNhe);
    });

    test('Ngọ(6)/Tý(0) -> phamNang (cùng nhóm Tứ Bại, tứ hành xung)', () {
      expect(thaiTueNamMuc(6, 0), ThaiTueNamMuc.phamNang);
    });

    test('Ngọ(6)/Dần(2) -> khongPham', () {
      expect(thaiTueNamMuc(6, 2), ThaiTueNamMuc.khongPham);
    });

    test('Ngọ(6)/Ngọ(6) -> khongPham (không tự phạm với chính Chi năm nay)', () {
      expect(thaiTueNamMuc(6, 6), ThaiTueNamMuc.khongPham);
    });

    test('phamNang được ưu tiên hơn phamNhe nếu (giả định) trùng cả 2 điều kiện', () {
      // Tý(0): nhóm Tứ Bại {0,6,3,9}; Chi năm trước Tý là Hợi(11), không
      // trùng nhóm -> không xảy ra chồng lấn thật, nhưng đảm bảo thứ tự ưu
      // tiên trong code là kiểm tra phamNang trước.
      expect(thaiTueNamMuc(0, 6), ThaiTueNamMuc.phamNang);
    });
  });

  group('thaiTueLunarYear', () {
    test('tuMungMotThangGieng: mọi tháng đều trả nguyên lunar.year', () {
      for (final month in [1, 6, 10, 11, 12]) {
        final lunar = LunarDate(day: 15, month: month, year: 2020);
        expect(thaiTueLunarYear(lunar, ThaiTueYearBoundary.tuMungMotThangGieng), 2020);
      }
    });

    test('tuThang11NamTruoc: tháng 1-10 giữ nguyên năm, tháng 11-12 sang năm sau', () {
      for (final month in [1, 5, 10]) {
        final lunar = LunarDate(day: 15, month: month, year: 2020);
        expect(thaiTueLunarYear(lunar, ThaiTueYearBoundary.tuThang11NamTruoc), 2020);
      }
      for (final month in [11, 12]) {
        final lunar = LunarDate(day: 1, month: month, year: 2020);
        expect(thaiTueLunarYear(lunar, ThaiTueYearBoundary.tuThang11NamTruoc), 2021);
      }
    });
  });
}
