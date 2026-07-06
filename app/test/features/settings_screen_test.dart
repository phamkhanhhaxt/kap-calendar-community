import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';

import 'package:lunar_calendar_app/features/settings/settings_screen.dart';
import 'package:lunar_calendar_app/settings/app_settings.dart';

void main() {
  Future<AppSettings> pumpScreen(WidgetTester tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppSettings>.value(
        value: settings,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    return settings;
  }

  Switch switchFor(WidgetTester tester, String title) {
    return tester.widget<Switch>(
      find.descendant(of: find.widgetWithText(SwitchListTile, title), matching: find.byType(Switch)),
    );
  }

  testWidgets('Bật/tắt công tắc đổi đúng AppSettings.showCanChiOnGrid', (WidgetTester tester) async {
    final settings = await pumpScreen(tester);
    const title = 'Hiện Can Chi ngày trên lưới lịch';

    expect(settings.showCanChiOnGrid, isFalse);
    expect(switchFor(tester, title).value, isFalse);

    await tester.tap(find.widgetWithText(SwitchListTile, title));
    await tester.pumpAndSettle();
    expect(settings.showCanChiOnGrid, isTrue);
    expect(switchFor(tester, title).value, isTrue);

    await tester.tap(find.widgetWithText(SwitchListTile, title));
    await tester.pumpAndSettle();
    expect(settings.showCanChiOnGrid, isFalse);
  });

  final thaiTueCases = {
    'Thái Tuế năm': (AppSettings s) => s.showThaiTueNam,
    'Thái Tuế tháng': (AppSettings s) => s.showThaiTueThang,
    'Thái Tuế ngày': (AppSettings s) => s.showThaiTueNgay,
    'Thái Tuế giờ': (AppSettings s) => s.showThaiTueGio,
  };

  for (final entry in thaiTueCases.entries) {
    testWidgets('Bật/tắt công tắc "${entry.key}" đổi đúng cờ tương ứng, độc lập với cờ khác', (
      WidgetTester tester,
    ) async {
      final settings = await pumpScreen(tester);

      expect(entry.value(settings), isTrue); // mặc định bật.
      expect(switchFor(tester, entry.key).value, isTrue);

      await tester.tap(find.widgetWithText(SwitchListTile, entry.key));
      await tester.pumpAndSettle();

      expect(entry.value(settings), isFalse);
      expect(switchFor(tester, entry.key).value, isFalse);

      // Các cờ Thái Tuế khác không bị ảnh hưởng.
      for (final other in thaiTueCases.entries) {
        if (other.key == entry.key) continue;
        expect(other.value(settings), isTrue, reason: '${other.key} không nên đổi theo ${entry.key}');
      }
    });
  }

  testWidgets('Bật/tắt công tắc "Hiện ghi chú trên lịch" đổi đúng AppSettings.showNotesOnGrid', (
    WidgetTester tester,
  ) async {
    final settings = await pumpScreen(tester);
    const title = 'Hiện ghi chú trên lịch';

    expect(settings.showNotesOnGrid, isTrue);
    expect(switchFor(tester, title).value, isTrue);

    final toggle = find.widgetWithText(SwitchListTile, title);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(settings.showNotesOnGrid, isFalse);
  });

  testWidgets('Chọn radio "Thời điểm đổi năm Thái Tuế" đổi đúng AppSettings.thaiTueYearBoundary', (
    WidgetTester tester,
  ) async {
    final settings = await pumpScreen(tester);

    expect(settings.thaiTueYearBoundary, ThaiTueYearBoundary.tuMungMotThangGieng);

    final tuThang11Option = find.text('Từ tháng 11 (âm) năm trước đến hết tháng 10 (âm) năm hiện tại');
    await tester.ensureVisible(tuThang11Option);
    await tester.pumpAndSettle();
    await tester.tap(tuThang11Option);
    await tester.pumpAndSettle();
    expect(settings.thaiTueYearBoundary, ThaiTueYearBoundary.tuThang11NamTruoc);

    final tuMungMotOption = find.text('Từ mùng 1 tháng Giêng đến hết năm');
    await tester.ensureVisible(tuMungMotOption);
    await tester.pumpAndSettle();
    await tester.tap(tuMungMotOption);
    await tester.pumpAndSettle();
    expect(settings.thaiTueYearBoundary, ThaiTueYearBoundary.tuMungMotThangGieng);
  });
}
