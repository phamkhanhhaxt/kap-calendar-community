import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/models/note.dart';
import 'package:lunar_calendar_app/settings/note_store.dart';

Note _note(String id, {DateTime? startDate, bool archived = false}) {
  return Note(
    id: id,
    content: 'Ghi chú $id',
    startDate: startDate ?? DateTime(2026, 3, 10),
    archived: archived,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('load() với chưa có gì lưu trước đó -> danh sách rỗng', () async {
    final store = NoteStore();
    await store.load();
    expect(store.notes, isEmpty);
  });

  test('addNote lưu lại và load() ở lần sau đọc lại đúng', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1'));
    await store.addNote(_note('2', startDate: DateTime(2026, 5, 1)));

    expect(store.notes, hasLength(2));

    final reloaded = NoteStore();
    await reloaded.load();
    expect(reloaded.notes, hasLength(2));
    expect(reloaded.notes[0].content, 'Ghi chú 1');
    expect(reloaded.notes[1].startDate, DateTime(2026, 5, 1));
  });

  test('updateNote sửa đúng ghi chú theo id, giữ nguyên độ dài', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1'));
    await store.addNote(_note('2'));

    await store.updateNote(
      Note(
        id: '1',
        content: 'Đã sửa',
        startDate: DateTime(2026, 6, 1),
        repeatUnit: NoteRepeatUnit.month,
        repeatInterval: 3,
        archived: false,
      ),
    );

    expect(store.notes, hasLength(2));
    expect(store.notes[0].content, 'Đã sửa');
    expect(store.notes[0].repeatUnit, NoteRepeatUnit.month);
    expect(store.notes[0].repeatInterval, 3);
  });

  test('deleteNote xóa hẳn đúng 1 ghi chú, các ghi chú khác còn nguyên', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1'));
    await store.addNote(_note('2'));

    await store.deleteNote('1');

    expect(store.notes, hasLength(1));
    expect(store.notes.single.id, '2');

    final reloaded = NoteStore();
    await reloaded.load();
    expect(reloaded.notes, hasLength(1));
  });

  test('archiveNote/unarchiveNote không xóa dữ liệu, chỉ đổi trạng thái archived', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1'));

    await store.archiveNote('1');
    expect(store.notes, hasLength(1)); // vẫn còn trong danh sách toàn bộ.
    expect(store.activeNotes, isEmpty);
    expect(store.archivedNotes, hasLength(1));

    await store.unarchiveNote('1');
    expect(store.activeNotes, hasLength(1));
    expect(store.archivedNotes, isEmpty);
  });

  test('archiveMany/unarchiveMany áp dụng đúng cho nhiều id đã chọn', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1'));
    await store.addNote(_note('2'));
    await store.addNote(_note('3'));

    await store.archiveMany(['1', '2']);
    expect(store.activeNotes.map((n) => n.id), ['3']);
    expect(store.archivedNotes.map((n) => n.id).toSet(), {'1', '2'});

    await store.unarchiveMany(['1']);
    expect(store.activeNotes.map((n) => n.id).toSet(), {'1', '3'});
  });

  test('archiveByDateRange chỉ lưu trữ đúng ghi chú có startDate trong khoảng', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(_note('1', startDate: DateTime(2026, 1, 1)));
    await store.addNote(_note('2', startDate: DateTime(2026, 3, 15)));
    await store.addNote(_note('3', startDate: DateTime(2026, 6, 1)));

    final count = await store.archiveByDateRange(DateTime(2026, 2, 1), DateTime(2026, 4, 1));

    expect(count, 1);
    expect(store.archivedNotes.map((n) => n.id), ['2']);
    expect(store.activeNotes.map((n) => n.id).toSet(), {'1', '3'});
  });

  test('notesOn trả đúng ghi chú đến hạn vào 1 ngày, mặc định bỏ qua ghi chú đã lưu trữ', () async {
    final store = NoteStore();
    await store.load();
    await store.addNote(
      Note(
        id: '1',
        content: 'Lặp mỗi tháng',
        startDate: DateTime(2026, 3, 10),
        repeatUnit: NoteRepeatUnit.month,
        repeatInterval: 1,
        archived: false,
      ),
    );
    await store.addNote(_note('2', startDate: DateTime(2026, 4, 10), archived: true));

    expect(store.notesOn(DateTime(2026, 4, 10)).map((n) => n.id), ['1']);
    expect(
      store.notesOn(DateTime(2026, 4, 10), includeArchived: true).map((n) => n.id).toSet(),
      {'1', '2'},
    );
    expect(store.notesOn(DateTime(2026, 4, 11)), isEmpty);
  });
}
