import 'package:lunar_engine/src/canchi/can_chi.dart';
import 'package:lunar_engine/src/canchi/nap_am.dart';
import 'package:test/test.dart';

void main() {
  group('Can Chi năm', () {
    // Đối chiếu với các năm đã xác nhận trong golden_dates_test.dart.
    test('2020 = Canh Tý, 2023 = Quý Mão, 2024 = Giáp Thìn', () {
      expect(yearCanChi(2020), 'Canh Tý');
      expect(yearCanChi(2023), 'Quý Mão');
      expect(yearCanChi(2024), 'Giáp Thìn');
    });
  });

  group('Can Chi ngày (dương lịch)', () {
    test('1/1/2000 là ngày Mậu Ngọ', () {
      // Nguồn đối chiếu độc lập: xemlicham.com / baonghean.vn.
      expect(dayCanChi(1, 1, 2000), 'Mậu Ngọ');
    });
  });

  group('Can Chi tháng', () {
    test('Tháng 11 luôn là Tý, tháng giêng luôn là Dần (bất kể năm)', () {
      for (var yearCan = 0; yearCan < 10; yearCan++) {
        expect(monthCanChiIndex(11, yearCan).$2, 0); // Tý
        expect(monthCanChiIndex(1, yearCan).$2, 2); // Dần
      }
    });

    test('Năm Giáp/Kỷ (canIndex 0,5): tháng giêng Can = Bính', () {
      expect(monthCanChiIndex(1, 0).$1, 2); // Bính
      expect(monthCanChiIndex(1, 5).$1, 2); // Bính
    });
  });

  group('Can Chi giờ', () {
    test('Khung giờ Tý (23h và 0h) cùng 1 Chi', () {
      expect(hourCanChiIndex(23, 0).$2, hourCanChiIndex(0, 0).$2);
    });

    test('Ngày Giáp/Kỷ (dayCanIndex 0,5): giờ Tý Can = Giáp', () {
      expect(hourCanChiIndex(23, 0).$1, 0); // Giáp
      expect(hourCanChiIndex(23, 5).$1, 0); // Giáp
    });
  });

  group('Nạp Âm', () {
    test('Giáp Tý và Ất Sửu cùng Hải Trung Kim', () {
      expect(napAmName(0, 0), 'Hải Trung Kim'); // Giáp Tý
      expect(napAmName(1, 1), 'Hải Trung Kim'); // Ất Sửu
    });

    test('Nhâm Tuất và Quý Hợi cùng Đại Hải Thủy (cặp cuối chu kỳ 60)', () {
      expect(napAmName(8, 10), 'Đại Hải Thủy'); // Nhâm Tuất
      expect(napAmName(9, 11), 'Đại Hải Thủy'); // Quý Hợi
    });

    test('2020 Canh Tý -> Nạp Âm Bích Thượng Thổ', () {
      final (can, chi) = yearCanChiIndex(2020);
      expect(napAmName(can, chi), 'Bích Thượng Thổ');
    });
  });
}
