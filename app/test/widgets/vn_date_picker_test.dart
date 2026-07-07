import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lunar_calendar_app/widgets/vn_date_picker.dart';

void main() {
  const fieldKey = ValueKey('vn-date-picker-text-field');

  Future<void> pumpAndOpen(
    WidgetTester tester, {
    required ValueSetter<DateTime?> onResult,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                final result = await showVnDatePicker(
                  context: context,
                  initialDate: initialDate ?? DateTime(2020, 5, 1),
                  firstDate: firstDate ?? DateTime(1900),
                  lastDate: lastDate ?? DateTime(2100),
                );
                onResult(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('Mặc định mở ở chế độ lịch (CalendarDatePicker)', (tester) async {
    await pumpAndOpen(tester, onResult: (_) {});
    expect(find.byType(CalendarDatePicker), findsOneWidget);
    expect(find.byKey(fieldKey), findsNothing);
  });

  testWidgets('Gõ số không cần dấu / -> tự động chèn / đúng vị trí khi đang gõ', (tester) async {
    await pumpAndOpen(tester, onResult: (_) {});

    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    expect(find.byKey(fieldKey), findsOneWidget);

    await tester.enterText(find.byKey(fieldKey), '2');
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.enterText(find.byKey(fieldKey), '23');
    await tester.pump();
    expect(find.text('23'), findsOneWidget);

    await tester.enterText(find.byKey(fieldKey), '230');
    await tester.pump();
    expect(find.text('23/0'), findsOneWidget);

    await tester.enterText(find.byKey(fieldKey), '23052020');
    await tester.pump();
    expect(find.text('23/05/2020'), findsOneWidget);
  });

  testWidgets('Nhập đủ ngày hợp lệ rồi bấm "Chọn" -> trả đúng DateTime', (tester) async {
    DateTime? result;
    await pumpAndOpen(tester, onResult: (v) => result = v);

    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(fieldKey), '23052020');
    await tester.pump();

    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(result, DateTime(2020, 5, 23));
  });

  testWidgets('Nhập ngày không hợp lệ (32/13) -> hiện lỗi, không đóng dialog', (tester) async {
    DateTime? result;
    await pumpAndOpen(tester, onResult: (v) => result = v);

    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(fieldKey), '32132020');
    await tester.pump();

    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(find.textContaining('không hợp lệ'), findsOneWidget);
    expect(find.byKey(fieldKey), findsOneWidget); // dialog vẫn còn mở.
    expect(result, isNull);
  });

  testWidgets('Nhập ngày ngoài khoảng firstDate-lastDate -> hiện lỗi', (tester) async {
    DateTime? result;
    await pumpAndOpen(
      tester,
      onResult: (v) => result = v,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime(2020, 12, 31),
    );

    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(fieldKey), '01011900');
    await tester.pump();

    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(find.textContaining('phải trong khoảng'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('Chọn 1 ngày trên lịch rồi bấm "Chọn" -> trả đúng ngày đó', (tester) async {
    DateTime? result;
    await pumpAndOpen(tester, onResult: (v) => result = v, initialDate: DateTime(2020, 5, 1));

    await tester.tap(find.text('10'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(result, DateTime(2020, 5, 10));
  });

  testWidgets('Bấm "Hủy" -> trả null', (tester) async {
    DateTime? result = DateTime(1999, 1, 1);
    await pumpAndOpen(tester, onResult: (v) => result = v);

    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
