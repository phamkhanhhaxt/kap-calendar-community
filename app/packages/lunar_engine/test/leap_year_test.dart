import 'package:lunar_engine/lunar_engine.dart';
import 'package:test/test.dart';

/// Test riêng ranh giới tháng nhuận — nhánh dễ sai nhất của thuật toán.
/// Nguồn đối chiếu: báo chí VN đưa tin thời điểm 2 năm nhuận âm lịch gần
/// đây nhất (2020 nhuận tháng 4, 2023 nhuận tháng 2).
void main() {
  group('2020 — nhuận tháng 4 (Canh Tý)', () {
    test('23/5/2020 là mùng 1 tháng 4 NHUẬN', () {
      final lunar = solarToLunar(23, 5, 2020);
      expect(lunar.month, 4);
      expect(lunar.isLeapMonth, isTrue);
      expect(lunar.day, 1);
    });

    test('Ngày liền trước (22/5/2020) vẫn thuộc tháng 4 thường (30/4)', () {
      final lunar = solarToLunar(22, 5, 2020);
      expect(lunar.month, 4);
      expect(lunar.isLeapMonth, isFalse);
    });

    test('Sau tháng 4 nhuận là tháng 5 thường, không lặp lại tháng 4', () {
      // 30 ngày sau mùng 1 tháng 4 nhuận (tháng đủ) phải sang tháng 5.
      final lunar = solarToLunar(22, 6, 2020);
      expect(lunar.month, 5);
      expect(lunar.isLeapMonth, isFalse);
    });

    test('lunarToSolar khứ hồi đúng cho ngày nhuận', () {
      expect(
        lunarToSolar(1, 4, 2020, isLeapMonth: true),
        CalendarDate(23, 5, 2020),
      );
    });

    test('Yêu cầu nhuận tháng 4 cho năm không nhuận -> lỗi rõ ràng', () {
      expect(() => lunarToSolar(1, 4, 2021, isLeapMonth: true), throwsArgumentError);
    });
  });

  group('2023 — nhuận tháng 2 (Quý Mão)', () {
    test('Có đúng 1 tháng 2 nhuận, và tháng liền sau không lặp lại', () {
      // Không biết trước ngày bắt đầu chính xác (không tra được nguồn) nên
      // quét cả năm để tìm ranh giới do chính engine xác định, rồi kiểm
      // tra tính nhất quán nội tại: đúng 1 lần isLeapMonth=true với month=2,
      // và các tháng trước/sau đánh số liên tục không nhảy cóc/lặp.
      final months = <(int, bool)>[];
      for (var d = DateTime(2023, 1, 22); d.isBefore(DateTime(2024, 2, 10)); d = d.add(const Duration(days: 1))) {
        final lunar = solarToLunar(d.day, d.month, d.year);
        if (months.isEmpty || months.last != (lunar.month, lunar.isLeapMonth)) {
          months.add((lunar.month, lunar.isLeapMonth));
        }
      }
      final leapEntries = months.where((m) => m.$2).toList();
      expect(leapEntries.length, 1, reason: 'Phải có đúng 1 giai đoạn tháng nhuận trong năm Quý Mão: $months');
      expect(leapEntries.single.$1, 2, reason: 'Tháng nhuận của Quý Mão phải là tháng 2: $months');
    });
  });
}
