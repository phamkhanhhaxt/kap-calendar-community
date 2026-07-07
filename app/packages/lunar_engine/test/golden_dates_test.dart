import 'package:lunar_engine/lunar_engine.dart';
import 'package:test/test.dart';

/// Bộ ngày tham chiếu lấy từ nguồn công khai độc lập (báo chí/almanac VN),
/// KHÔNG suy từ chính thuật toán đang test. Nguồn cụ thể ghi ở từng test.
void main() {
  group('Mùng 1 Tết (Nguyên Đán) — đối chiếu ngày dương lịch công bố', () {
    test('Tết Canh Tý 2020 = 25/1/2020', () {
      final lunar = solarToLunar(25, 1, 2020);
      expect(lunar, LunarDate(day: 1, month: 1, year: 2020));
    });

    test('Tết Quý Mão 2023 = 22/1/2023', () {
      final lunar = solarToLunar(22, 1, 2023);
      expect(lunar, LunarDate(day: 1, month: 1, year: 2023));
    });

    test('Tết Giáp Thìn 2024 = 10/2/2024', () {
      final lunar = solarToLunar(10, 2, 2024);
      expect(lunar, LunarDate(day: 1, month: 1, year: 2024));
    });
  });

  group('Chiều ngược lại: âm -> dương cho cùng bộ ngày', () {
    test('Mùng 1 Tết Canh Tý -> 25/1/2020', () {
      expect(lunarToSolar(1, 1, 2020), CalendarDate(25, 1, 2020));
    });

    test('Mùng 1 Tết Quý Mão -> 22/1/2023', () {
      expect(lunarToSolar(1, 1, 2023), CalendarDate(22, 1, 2023));
    });
  });
}
