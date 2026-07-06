/// Kiểu lặp lại của 1 ghi chú — `none` là ghi chú 1 lần duy nhất vào
/// [Note.startDate]; `month`/`year` lặp lại mỗi [Note.repeatInterval]
/// tháng/năm kể từ [Note.startDate].
enum NoteRepeatUnit { none, month, year }

/// 1 ghi chú đã lưu — có thể nhắc lặp lại theo tháng/năm, gắn với 1 ngày cụ
/// thể trên lịch. Có thể sửa, xóa, hoặc lưu trữ (archive — ẩn khỏi danh
/// sách hoạt động mà không mất dữ liệu, khác với xóa hẳn).
class Note {
  final String id;
  final String content;
  final DateTime startDate;
  final NoteRepeatUnit repeatUnit;
  final int repeatInterval;
  final bool archived;

  const Note({
    required this.id,
    required this.content,
    required this.startDate,
    this.repeatUnit = NoteRepeatUnit.none,
    this.repeatInterval = 1,
    required this.archived,
  });

  /// Ghi chú có "đến hạn" vào [date] không (so theo ngày, bỏ qua giờ).
  bool occursOn(DateTime date) {
    final target = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (target.isBefore(start)) return false;
    switch (repeatUnit) {
      case NoteRepeatUnit.none:
        return target == start;
      case NoteRepeatUnit.month:
        final months = (target.year - start.year) * 12 + (target.month - start.month);
        if (months % repeatInterval != 0) return false;
        return target.day == _clampedDay(start.day, target.year, target.month);
      case NoteRepeatUnit.year:
        if (target.month != start.month) return false;
        final years = target.year - start.year;
        if (years % repeatInterval != 0) return false;
        return target.day == _clampedDay(start.day, target.year, target.month);
    }
  }

  Note copyWith({
    String? content,
    DateTime? startDate,
    NoteRepeatUnit? repeatUnit,
    int? repeatInterval,
    bool? archived,
  }) {
    return Note(
      id: id,
      content: content ?? this.content,
      startDate: startDate ?? this.startDate,
      repeatUnit: repeatUnit ?? this.repeatUnit,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      archived: archived ?? this.archived,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'content': content,
        'startDate': startDate.toIso8601String(),
        'repeatUnit': repeatUnit.name,
        'repeatInterval': repeatInterval,
        'archived': archived,
      };

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'] as String,
      content: json['content'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      repeatUnit: NoteRepeatUnit.values.byName(json['repeatUnit'] as String),
      repeatInterval: json['repeatInterval'] as int,
      archived: json['archived'] as bool,
    );
  }
}

/// Ngày trong tháng "kẹp" về ngày cuối cùng nếu tháng đó ngắn hơn (VD bắt
/// đầu 31/1, lặp hàng tháng -> tháng 2 tính vào 28 hoặc 29).
int _clampedDay(int day, int year, int month) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return day > lastDay ? lastDay : day;
}
