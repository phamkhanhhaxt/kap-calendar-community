import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/features/profile/profile_screen.dart';
import 'package:lunar_calendar_app/settings/profile_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProfileStore> pumpScreen(WidgetTester tester) async {
    final store = ProfileStore();
    await tester.pumpWidget(
      ChangeNotifierProvider<ProfileStore>.value(
        value: store,
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  /// Điền tên + giới tính trong dialog thêm/sửa hồ sơ đang mở sẵn (không tự
  /// mở/đóng dialog — dùng chung cho cả thêm mới lẫn sửa).
  Future<void> fillNameAndGender(
    WidgetTester tester, {
    required String name,
    required String genderLabel,
  }) async {
    await tester.enterText(find.widgetWithText(TextField, 'Tên'), name);
    await tester.tap(find.text(genderLabel));
    await tester.pumpAndSettle();
  }

  /// Thêm hồ sơ qua chế độ mặc định (nhập đầy đủ ngày sinh qua
  /// [showVnDatePicker], dùng chế độ bàn phím trong đó cho ổn định).
  Future<void> addProfileFullDate(
    WidgetTester tester, {
    required String name,
    required String day,
    required String month,
    required String year,
    required String genderLabel,
  }) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await fillNameAndGender(tester, name: name, genderLabel: genderLabel);

    await tester.tap(find.text('Chọn ngày sinh'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('vn-date-picker-text-field')),
      '$day$month$year',
    );
    await tester.pump();
    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm'));
    await tester.pumpAndSettle();
  }

  /// Thêm hồ sơ qua chế độ "chỉ nhớ năm sinh".
  Future<void> addProfileYearOnly(
    WidgetTester tester, {
    required String name,
    required String year,
    required String genderLabel,
  }) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await fillNameAndGender(tester, name: name, genderLabel: genderLabel);

    await tester.tap(find.text('Chỉ nhớ năm sinh'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Năm sinh'), year);
    await tester.pump();

    await tester.tap(find.text('Thêm'));
    await tester.pumpAndSettle();
  }

  testWidgets('Chưa có hồ sơ nào -> hiện trạng thái rỗng', (WidgetTester tester) async {
    await pumpScreen(tester);
    expect(find.textContaining('Chưa có hồ sơ nào'), findsOneWidget);
  });

  testWidgets('Thêm hồ sơ qua ngày sinh đầy đủ -> hiện đúng ngày/tháng/năm', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await addProfileFullDate(
      tester,
      name: 'An',
      day: '23',
      month: '05',
      year: '1990',
      genderLabel: 'Nam',
    );

    expect(find.text('An'), findsOneWidget);
    expect(find.textContaining('Sinh 23/5/1990'), findsOneWidget);
  });

  testWidgets('Thêm hồ sơ qua chế độ chỉ nhớ năm sinh -> hiện đúng năm', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    await addProfileYearOnly(tester, name: 'Cụ Ba', year: '1940', genderLabel: 'Nữ');

    expect(find.text('Cụ Ba'), findsOneWidget);
    expect(find.textContaining('Sinh năm 1940'), findsOneWidget);
  });

  testWidgets('Thêm người thứ 2 không mất người thứ nhất', (WidgetTester tester) async {
    await pumpScreen(tester);

    await addProfileYearOnly(tester, name: 'An', year: '1990', genderLabel: 'Nam');
    await addProfileYearOnly(tester, name: 'Bình', year: '1995', genderLabel: 'Nữ');

    expect(find.text('An'), findsOneWidget);
    expect(find.text('Bình'), findsOneWidget);
  });

  testWidgets('Bật/tắt switch đổi đúng trạng thái enabled trong store', (
    WidgetTester tester,
  ) async {
    final store = await pumpScreen(tester);
    await addProfileYearOnly(tester, name: 'An', year: '1990', genderLabel: 'Nam');

    expect(store.profiles.single.enabled, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(store.profiles.single.enabled, isFalse);
  });

  testWidgets('Bấm sửa -> dialog điền sẵn dữ liệu cũ, đổi tên -> danh sách cập nhật', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);
    await addProfileYearOnly(tester, name: 'An', year: '1990', genderLabel: 'Nam');

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'An'), findsOneWidget);
    expect(find.widgetWithText(TextField, '1990'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'An'), 'An Sửa');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('An'), findsNothing);
    expect(find.text('An Sửa'), findsOneWidget);
    expect(find.textContaining('Sinh năm 1990'), findsOneWidget);
  });

  testWidgets('Bấm xóa -> hiện dialog xác nhận, Hủy giữ nguyên, Xóa xóa hồ sơ', (
    WidgetTester tester,
  ) async {
    final store = await pumpScreen(tester);
    await addProfileYearOnly(tester, name: 'An', year: '1990', genderLabel: 'Nam');

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Xóa hồ sơ'), findsOneWidget);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(find.text('An'), findsOneWidget);
    expect(store.profiles, hasLength(1));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('An'), findsNothing);
    expect(store.profiles, isEmpty);
  });
}
