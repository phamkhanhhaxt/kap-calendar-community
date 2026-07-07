import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunar_calendar_app/features/date_lookup/date_lookup_screen.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DateLookupScreen()));
  }

  Future<void> switchToLunarToSolar(WidgetTester tester) async {
    await tester.tap(find.text('Âm → Dương'));
    await tester.pumpAndSettle();
  }

  Future<void> enterLunarDate(
    WidgetTester tester, {
    required String day,
    required String month,
    required String year,
  }) async {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), day);
    await tester.enterText(fields.at(1), month);
    await tester.enterText(fields.at(2), year);
  }

  Future<void> checkLeapMonth(WidgetTester tester) async {
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text('Tra cứu ngày dương lịch'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Âm → Dương: 1/4 nhuận/2020 cho ra kết quả dương lịch 23/5/2020',
    (tester) async {
      await pumpScreen(tester);
      await switchToLunarToSolar(tester);

      await enterLunarDate(tester, day: '1', month: '4', year: '2020');
      await checkLeapMonth(tester);
      await submit(tester);

      expect(find.text('23/5/2020'), findsOneWidget);
    },
  );

  testWidgets(
    'Âm → Dương: tháng nhuận không tồn tại (1/4 nhuận/2021) hiện thông báo lỗi thân thiện, '
    'không crash',
    (tester) async {
      await pumpScreen(tester);
      await switchToLunarToSolar(tester);

      await enterLunarDate(tester, day: '1', month: '4', year: '2021');
      await checkLeapMonth(tester);
      await submit(tester);

      // Không có exception nào lọt ra cây widget (ErrorWidget / FlutterError).
      expect(tester.takeException(), isNull);
      expect(find.byType(ErrorWidget), findsNothing);

      // Có hiển thị thông báo lỗi thân thiện, nhắc tới năm và tháng nhuận.
      expect(find.textContaining('không có tháng'), findsOneWidget);
    },
  );
}
