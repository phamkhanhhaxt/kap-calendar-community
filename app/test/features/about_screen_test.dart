import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunar_calendar_app/features/about/about_screen.dart';

void main() {
  testWidgets('Màn Giới thiệu hiển thị đủ các mục lịch pháp chính', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('Giới thiệu & Lịch pháp'), findsOneWidget);

    // Tiêu đề các mục luôn hiển thị (ExpansionTile chưa mở).
    expect(find.textContaining('Sóc'), findsWidgets);
    expect(find.textContaining('nhuận'), findsWidgets);
    expect(find.textContaining('Đông Chí'), findsWidgets);
    expect(find.textContaining('múi giờ'), findsWidgets);

    // Mở mục lịch sử múi giờ để kiểm tra nội dung nhắc tới Tết Mậu Thân 1968.
    await tester.tap(find.text('Lịch sử múi giờ Việt Nam'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1968'), findsWidgets);

    // Mở mục True Solar Time để kiểm tra ghi chú tính năng nâng cao chưa có.
    final trueSolarTitle = find.text('Giờ Mặt Trời thực & giờ Tý, Ngọ chính xác');
    await tester.scrollUntilVisible(trueSolarTitle, 200);
    await tester.tap(trueSolarTitle);
    await tester.pumpAndSettle();
    expect(find.textContaining('TÍNH NĂNG NÂNG CAO'), findsOneWidget);

    // Mở mục Thái Tuế để kiểm tra ghi chú khác biệt so với truyền thống.
    final thaiTueTitle = find.text('Thái Tuế trong app này — khác với cách tính truyền thống');
    await tester.scrollUntilVisible(thaiTueTitle, 200);
    await tester.tap(thaiTueTitle);
    await tester.pumpAndSettle();
    expect(find.textContaining('mở rộng riêng của app'), findsOneWidget);
    expect(find.textContaining('chưa được đối chiếu'), findsOneWidget);
  });
}
