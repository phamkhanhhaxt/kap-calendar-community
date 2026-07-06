import 'package:flutter_test/flutter_test.dart';

import 'package:lunar_calendar_app/models/note.dart';

Note _note({
  DateTime? startDate,
  NoteRepeatUnit repeatUnit = NoteRepeatUnit.none,
  int repeatInterval = 1,
}) {
  return Note(
    id: '1',
    content: 'test',
    startDate: startDate ?? DateTime(2026, 3, 10),
    repeatUnit: repeatUnit,
    repeatInterval: repeatInterval,
    archived: false,
  );
}

void main() {
  group('Note.occursOn — không lặp lại', () {
    test('đúng ngày bắt đầu -> true', () {
      final note = _note(startDate: DateTime(2026, 3, 10));
      expect(note.occursOn(DateTime(2026, 3, 10)), isTrue);
    });

    test('ngày khác -> false', () {
      final note = _note(startDate: DateTime(2026, 3, 10));
      expect(note.occursOn(DateTime(2026, 3, 11)), isFalse);
      expect(note.occursOn(DateTime(2026, 4, 10)), isFalse);
      expect(note.occursOn(DateTime(2027, 3, 10)), isFalse);
    });
  });

  group('Note.occursOn — trước ngày bắt đầu', () {
    test('luôn false dù kiểu lặp lại nào', () {
      final none = _note(startDate: DateTime(2026, 3, 10));
      final monthly = _note(startDate: DateTime(2026, 3, 10), repeatUnit: NoteRepeatUnit.month);
      final yearly = _note(startDate: DateTime(2026, 3, 10), repeatUnit: NoteRepeatUnit.year);
      final before = DateTime(2026, 3, 9);

      expect(none.occursOn(before), isFalse);
      expect(monthly.occursOn(before), isFalse);
      expect(yearly.occursOn(before), isFalse);
    });
  });

  group('Note.occursOn — lặp lại mỗi N tháng', () {
    test('N=1: đến hạn mỗi tháng đúng ngày', () {
      final note = _note(
        startDate: DateTime(2026, 3, 10),
        repeatUnit: NoteRepeatUnit.month,
        repeatInterval: 1,
      );
      expect(note.occursOn(DateTime(2026, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2026, 4, 10)), isTrue);
      expect(note.occursOn(DateTime(2027, 3, 10)), isTrue); // 12 tháng sau.
      expect(note.occursOn(DateTime(2026, 4, 11)), isFalse); // sai ngày.
    });

    test('N=6: chỉ đến hạn đúng bội số 6 tháng kể từ ngày bắt đầu', () {
      final note = _note(
        startDate: DateTime(2026, 3, 10),
        repeatUnit: NoteRepeatUnit.month,
        repeatInterval: 6,
      );
      expect(note.occursOn(DateTime(2026, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2026, 9, 10)), isTrue);
      expect(note.occursOn(DateTime(2027, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2026, 6, 10)), isFalse); // chỉ 3 tháng, chưa đủ 6.
      expect(note.occursOn(DateTime(2026, 12, 10)), isFalse); // 9 tháng, không phải bội 6.
    });

    test('tháng ngắn hơn ngày bắt đầu -> kẹp về ngày cuối tháng', () {
      final note = _note(
        startDate: DateTime(2026, 1, 31),
        repeatUnit: NoteRepeatUnit.month,
        repeatInterval: 1,
      );
      // Tháng 2/2026 (không nhuận) chỉ có 28 ngày.
      expect(note.occursOn(DateTime(2026, 2, 28)), isTrue);
      expect(note.occursOn(DateTime(2026, 2, 27)), isFalse);
      // Tháng 3 có đủ 31 ngày -> về đúng ngày 31.
      expect(note.occursOn(DateTime(2026, 3, 31)), isTrue);
    });
  });

  group('Note.occursOn — lặp lại mỗi N năm', () {
    test('N=1: đến hạn mỗi năm đúng ngày/tháng', () {
      final note = _note(
        startDate: DateTime(2026, 3, 10),
        repeatUnit: NoteRepeatUnit.year,
        repeatInterval: 1,
      );
      expect(note.occursOn(DateTime(2026, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2027, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2027, 4, 10)), isFalse); // sai tháng.
      expect(note.occursOn(DateTime(2027, 3, 11)), isFalse); // sai ngày.
    });

    test('N=2: chỉ đến hạn đúng bội số 2 năm kể từ ngày bắt đầu', () {
      final note = _note(
        startDate: DateTime(2026, 3, 10),
        repeatUnit: NoteRepeatUnit.year,
        repeatInterval: 2,
      );
      expect(note.occursOn(DateTime(2026, 3, 10)), isTrue);
      expect(note.occursOn(DateTime(2027, 3, 10)), isFalse);
      expect(note.occursOn(DateTime(2028, 3, 10)), isTrue);
    });

    test('năm nhuận 29/2 lặp mỗi năm -> kẹp về 28/2 ở năm thường', () {
      final note = _note(
        startDate: DateTime(2024, 2, 29), // 2024 là năm nhuận.
        repeatUnit: NoteRepeatUnit.year,
        repeatInterval: 1,
      );
      expect(note.occursOn(DateTime(2024, 2, 29)), isTrue);
      expect(note.occursOn(DateTime(2025, 2, 28)), isTrue); // 2025 không nhuận.
      expect(note.occursOn(DateTime(2025, 2, 27)), isFalse);
      expect(note.occursOn(DateTime(2028, 2, 29)), isTrue); // 2028 lại nhuận.
    });
  });
}
