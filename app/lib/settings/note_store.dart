import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

/// Danh sách ghi chú đã lưu — dùng chung giữa màn Ghi chú và lưới lịch
/// (hiện preview + popup chi tiết ngày). Lưu cục bộ qua `shared_preferences`
/// dạng JSON, theo đúng pattern `ProfileStore`.
class NoteStore extends ChangeNotifier {
  static const _prefsKey = 'notes';

  List<Note> _notes = [];

  List<Note> get notes => List.unmodifiable(_notes);
  List<Note> get activeNotes => _notes.where((n) => !n.archived).toList();
  List<Note> get archivedNotes => _notes.where((n) => n.archived).toList();

  /// Ghi chú (chưa lưu trữ, trừ khi [includeArchived]) đến hạn vào [date].
  List<Note> notesOn(DateTime date, {bool includeArchived = false}) {
    return _notes.where((n) => (includeArchived || !n.archived) && n.occursOn(date)).toList();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _notes = list.map((e) => Note.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_notes.map((n) => n.toJson()).toList());
    await prefs.setString(_prefsKey, raw);
  }

  Future<void> addNote(Note note) async {
    _notes = [..._notes, note];
    notifyListeners();
    await _persist();
  }

  Future<void> updateNote(Note updated) async {
    _notes = _notes.map((n) => n.id == updated.id ? updated : n).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteNote(String id) async {
    _notes = _notes.where((n) => n.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> archiveNote(String id) => archiveMany([id]);
  Future<void> unarchiveNote(String id) => unarchiveMany([id]);

  Future<void> archiveMany(Iterable<String> ids) => _setArchived(ids, true);
  Future<void> unarchiveMany(Iterable<String> ids) => _setArchived(ids, false);

  Future<void> _setArchived(Iterable<String> ids, bool archived) async {
    final idSet = ids.toSet();
    _notes = _notes.map((n) => idSet.contains(n.id) ? n.copyWith(archived: archived) : n).toList();
    notifyListeners();
    await _persist();
  }

  /// Lưu trữ mọi ghi chú có `startDate` nằm trong [from, to] (cả 2 đầu).
  Future<int> archiveByDateRange(DateTime from, DateTime to) async {
    final fromDate = DateTime(from.year, from.month, from.day);
    final toDate = DateTime(to.year, to.month, to.day);
    final ids = _notes
        .where((n) => !n.archived)
        .where((n) {
          final d = DateTime(n.startDate.year, n.startDate.month, n.startDate.day);
          return !d.isBefore(fromDate) && !d.isAfter(toDate);
        })
        .map((n) => n.id)
        .toList();
    if (ids.isNotEmpty) await archiveMany(ids);
    return ids.length;
  }
}
