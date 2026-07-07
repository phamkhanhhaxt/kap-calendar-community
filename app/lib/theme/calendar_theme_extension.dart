import 'package:flutter/material.dart';

/// Màu sắc riêng cho lịch (ngoài `ColorScheme` chuẩn của Material) — tách
/// thành `ThemeExtension` để đổi theme/màu sắc sau này không phải sửa code
/// widget, chỉ cần đổi giá trị ở đây hoặc cấu hình theme khác.
@immutable
class CalendarThemeExtension extends ThemeExtension<CalendarThemeExtension> {
  final Color solarTextColor;
  final Color lunarTextColor;
  final Color sundayColor;
  final Color mungMotColor; // màu đánh dấu mùng 1 âm lịch
  final Color ramColor; // màu đánh dấu ngày rằm (15 âm lịch)
  final Color leapMonthColor; // màu đánh dấu tháng nhuận
  final Color todayHighlightColor;

  const CalendarThemeExtension({
    required this.solarTextColor,
    required this.lunarTextColor,
    required this.sundayColor,
    required this.mungMotColor,
    required this.ramColor,
    required this.leapMonthColor,
    required this.todayHighlightColor,
  });

  static const light = CalendarThemeExtension(
    solarTextColor: Color(0xFF1B1B1B),
    lunarTextColor: Color(0xFF757575),
    sundayColor: Color(0xFFC62828),
    mungMotColor: Color(0xFF2E7D32),
    ramColor: Color(0xFF6A1B9A),
    leapMonthColor: Color(0xFFEF6C00),
    todayHighlightColor: Color(0xFF1565C0),
  );

  static const dark = CalendarThemeExtension(
    solarTextColor: Color(0xFFECECEC),
    lunarTextColor: Color(0xFFAAAAAA),
    sundayColor: Color(0xFFEF9A9A),
    mungMotColor: Color(0xFFA5D6A7),
    ramColor: Color(0xFFCE93D8),
    leapMonthColor: Color(0xFFFFB74D),
    todayHighlightColor: Color(0xFF90CAF9),
  );

  @override
  CalendarThemeExtension copyWith({
    Color? solarTextColor,
    Color? lunarTextColor,
    Color? sundayColor,
    Color? mungMotColor,
    Color? ramColor,
    Color? leapMonthColor,
    Color? todayHighlightColor,
  }) {
    return CalendarThemeExtension(
      solarTextColor: solarTextColor ?? this.solarTextColor,
      lunarTextColor: lunarTextColor ?? this.lunarTextColor,
      sundayColor: sundayColor ?? this.sundayColor,
      mungMotColor: mungMotColor ?? this.mungMotColor,
      ramColor: ramColor ?? this.ramColor,
      leapMonthColor: leapMonthColor ?? this.leapMonthColor,
      todayHighlightColor: todayHighlightColor ?? this.todayHighlightColor,
    );
  }

  @override
  CalendarThemeExtension lerp(ThemeExtension<CalendarThemeExtension>? other, double t) {
    if (other is! CalendarThemeExtension) return this;
    return CalendarThemeExtension(
      solarTextColor: Color.lerp(solarTextColor, other.solarTextColor, t)!,
      lunarTextColor: Color.lerp(lunarTextColor, other.lunarTextColor, t)!,
      sundayColor: Color.lerp(sundayColor, other.sundayColor, t)!,
      mungMotColor: Color.lerp(mungMotColor, other.mungMotColor, t)!,
      ramColor: Color.lerp(ramColor, other.ramColor, t)!,
      leapMonthColor: Color.lerp(leapMonthColor, other.leapMonthColor, t)!,
      todayHighlightColor: Color.lerp(todayHighlightColor, other.todayHighlightColor, t)!,
    );
  }
}

extension CalendarThemeGetter on BuildContext {
  CalendarThemeExtension get calendarColors =>
      Theme.of(this).extension<CalendarThemeExtension>() ?? CalendarThemeExtension.light;
}
