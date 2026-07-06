import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunar_calendar_app/features/about/about_screen.dart';

void main() {
  testWidgets('Hiện banner miễn trừ trách nhiệm ngay khi mở màn, không cần mở mục nào', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.textContaining('tham khảo'), findsWidgets);
    expect(find.textContaining('không chịu trách nhiệm'), findsOneWidget);
  });

  testWidgets('Màn Giới thiệu hiển thị đủ các mục lịch pháp chính', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));

    expect(find.text('Giới thiệu & Lịch pháp'), findsOneWidget);

    // Tiêu đề các mục luôn hiển thị (ExpansionTile chưa mở).
    expect(find.textContaining('Sóc'), findsWidgets);
    expect(find.textContaining('nhuận'), findsWidgets);
    expect(find.textContaining('Đông Chí'), findsWidgets);

    // Mở mục lịch sử múi giờ để kiểm tra nội dung nhắc tới Tết Mậu Thân 1968
    // (banner miễn trừ trách nhiệm ở đầu trang đẩy mục này ra ngoài vùng
    // dựng sẵn ban đầu nên cần cuộn tới trước khi thao tác).
    final muiGioTitle = find.text('Lịch sử múi giờ Việt Nam');
    await tester.scrollUntilVisible(muiGioTitle, 200);
    expect(muiGioTitle, findsOneWidget);
    await tester.tap(muiGioTitle);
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
