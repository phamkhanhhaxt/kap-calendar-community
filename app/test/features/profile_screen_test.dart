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

  Future<void> addProfile(
    WidgetTester tester, {
    required String name,
    required String year,
    required String genderLabel,
  }) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Tên'), name);
    await tester.enterText(find.widgetWithText(TextField, 'Năm sinh'), year);
    await tester.tap(find.text(genderLabel));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm'));
    await tester.pumpAndSettle();
  }

  testWidgets('Chưa có hồ sơ nào -> hiện trạng thái rỗng', (WidgetTester tester) async {
    await pumpScreen(tester);
    expect(find.textContaining('Chưa có hồ sơ nào'), findsOneWidget);
  });

  testWidgets('Thêm 1 hồ sơ -> hiện đúng trong danh sách', (WidgetTester tester) async {
    await pumpScreen(tester);

    await addProfile(tester, name: 'An', year: '1990', genderLabel: 'Nam');

    expect(find.text('An'), findsOneWidget);
    expect(find.textContaining('Sinh 1990'), findsOneWidget);
    expect(find.textContaining('Cung Khảm'), findsOneWidget);
  });

  testWidgets('Thêm người thứ 2 không mất người thứ nhất', (WidgetTester tester) async {
    await pumpScreen(tester);

    await addProfile(tester, name: 'An', year: '1990', genderLabel: 'Nam');
    await addProfile(tester, name: 'Bình', year: '1995', genderLabel: 'Nữ');

    expect(find.text('An'), findsOneWidget);
    expect(find.text('Bình'), findsOneWidget);
  });

  testWidgets('Bật/tắt switch đổi đúng trạng thái enabled trong store', (WidgetTester tester) async {
    final store = await pumpScreen(tester);
    await addProfile(tester, name: 'An', year: '1990', genderLabel: 'Nam');

    expect(store.profiles.single.enabled, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(store.profiles.single.enabled, isFalse);
  });
}
