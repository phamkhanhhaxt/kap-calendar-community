import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/features/notes/notes_screen.dart';
import 'package:lunar_calendar_app/settings/note_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<NoteStore> pumpScreen(WidgetTester tester) async {
    final store = NoteStore();
    await tester.pumpWidget(
      ChangeNotifierProvider<NoteStore>.value(
        value: store,
        child: const MaterialApp(home: NotesScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  /// Thêm ghi chú qua FAB (dialog `showNoteFormDialog`). Nếu truyền
  /// [day]/[month]/[year], đổi ngày bắt đầu qua chế độ bàn phím của
  /// `showVnDatePicker` (ổn định hơn bấm ngày trên lịch); nếu không, giữ
  /// mặc định (hôm nay).
  Future<void> addNote(
    WidgetTester tester, {
    required String content,
    bool repeatMonthly = false,
    String interval = '1',
    String? day,
    String? month,
    String? year,
  }) async {
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Nội dung'), content);
    await tester.pump();

    if (day != null) {
      await tester.tap(find.textContaining('Ngày bắt đầu'));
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
    }

    if (repeatMonthly) {
      await tester.tap(find.text('Mỗi ... tháng'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Số tháng 1 lần'), interval);
      await tester.pump();
    }

    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
  }

  testWidgets('Chưa có ghi chú nào -> hiện trạng thái rỗng ở cả 2 tab', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Chưa có ghi chú nào. Bấm nút "+" để thêm.'), findsOneWidget);

    await tester.tap(find.text('Đã lưu trữ'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có ghi chú nào đã lưu trữ.'), findsOneWidget);
  });

  testWidgets('Thêm ghi chú không lặp lại -> hiện đúng trong danh sách hoạt động', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Đóng tiền điện');

    expect(find.text('Đóng tiền điện'), findsOneWidget);
    expect(find.textContaining('Không lặp lại'), findsOneWidget);
    expect(store.activeNotes.single.content, 'Đóng tiền điện');
  });

  testWidgets('Thêm ghi chú lặp lại mỗi N tháng -> hiện đúng mô tả lặp lại', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Trả góp', repeatMonthly: true, interval: '3');

    expect(find.text('Trả góp'), findsOneWidget);
    expect(find.textContaining('Lặp lại mỗi 3 tháng'), findsOneWidget);
    expect(store.activeNotes.single.repeatInterval, 3);
  });

  testWidgets('Bấm sửa -> đổi nội dung -> danh sách cập nhật', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Ghi chú gốc');

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Ghi chú gốc'), 'Ghi chú đã sửa');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Ghi chú gốc'), findsNothing);
    expect(find.text('Ghi chú đã sửa'), findsOneWidget);
    expect(store.activeNotes.single.content, 'Ghi chú đã sửa');
  });

  testWidgets('Bấm xóa -> xác nhận -> ghi chú biến mất', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Sẽ bị xóa');

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Xóa ghi chú'), findsOneWidget);

    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('Sẽ bị xóa'), findsNothing);
    expect(store.notes, isEmpty);
  });

  testWidgets('Lưu trữ 1 ghi chú -> chuyển sang lưu trữ, hiện ở tab Đã lưu trữ, khôi phục được', (
    tester,
  ) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Cần lưu trữ');

    await tester.tap(find.byIcon(Icons.archive_outlined));
    await tester.pumpAndSettle();

    expect(store.activeNotes, isEmpty);
    expect(store.archivedNotes, hasLength(1));

    await tester.tap(find.text('Đã lưu trữ'));
    await tester.pumpAndSettle();
    expect(find.text('Cần lưu trữ'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.unarchive_outlined));
    await tester.pumpAndSettle();

    expect(store.activeNotes, hasLength(1));
    expect(store.archivedNotes, isEmpty);
  });

  testWidgets('Long-press vào chế độ chọn nhiều -> lưu trữ hàng loạt', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Ghi chú A');
    await addNote(tester, content: 'Ghi chú B');
    await addNote(tester, content: 'Ghi chú C');

    await tester.longPress(find.text('Ghi chú A'));
    await tester.pumpAndSettle();
    expect(find.text('1 đã chọn'), findsOneWidget);

    await tester.tap(find.text('Ghi chú B'));
    await tester.pumpAndSettle();
    expect(find.text('2 đã chọn'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.archive_outlined));
    await tester.pumpAndSettle();

    expect(store.archivedNotes.map((n) => n.content).toSet(), {'Ghi chú A', 'Ghi chú B'});
    expect(store.activeNotes.single.content, 'Ghi chú C');
    // Thoát chế độ chọn sau khi hành động xong.
    expect(find.text('Ghi chú'), findsOneWidget);
  });

  testWidgets('Lưu trữ theo khoảng ngày (icon AppBar) lưu trữ đúng ghi chú trong khoảng', (tester) async {
    final store = await pumpScreen(tester);
    await addNote(tester, content: 'Trong khoảng', day: '15', month: '03', year: '2026');
    await addNote(tester, content: 'Ngoài khoảng', day: '15', month: '06', year: '2026');

    await tester.tap(find.byIcon(Icons.date_range_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn từ ngày'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('vn-date-picker-text-field')), '01022026');
    await tester.pump();
    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn đến ngày'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('vn-date-picker-text-field')), '01042026');
    await tester.pump();
    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lưu trữ'));
    await tester.pumpAndSettle();

    expect(store.archivedNotes.map((n) => n.content).toList(), ['Trong khoảng']);
    expect(store.activeNotes.single.content, 'Ngoài khoảng');
    expect(find.text('Đã lưu trữ 1 ghi chú'), findsOneWidget);
  });
}
