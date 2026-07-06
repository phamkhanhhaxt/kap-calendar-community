import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App khởi động, hiện đủ 6 tab điều hướng', (WidgetTester tester) async {
    await tester.pumpWidget(const LunarCalendarApp());

    expect(find.text('Lịch'), findsOneWidget);
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('Tra cứu'), findsOneWidget);
    expect(find.text('Hồ sơ'), findsOneWidget);
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Giới thiệu'), findsOneWidget);
  });
}
