import 'package:flutter/material.dart';

import '../models/note.dart';
import 'vn_date_picker.dart';

/// Mở dialog thêm/sửa 1 ghi chú — dùng chung giữa popup chi tiết ngày (lưới
/// lịch tháng) và màn Ghi chú. [existing] = null là thêm mới (ngày bắt đầu
/// mặc định [initialDate]); khác null là sửa (điền sẵn dữ liệu cũ).
Future<void> showNoteFormDialog({
  required BuildContext context,
  required DateTime initialDate,
  Note? existing,
  required Future<void> Function(Note) onSubmit,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _NoteFormDialog(initialDate: initialDate, existing: existing, onSubmit: onSubmit),
  );
}

class _NoteFormDialog extends StatefulWidget {
  final DateTime initialDate;
  final Note? existing;
  final Future<void> Function(Note) onSubmit;

  const _NoteFormDialog({required this.initialDate, required this.existing, required this.onSubmit});

  @override
  State<_NoteFormDialog> createState() => _NoteFormDialogState();
}

class _NoteFormDialogState extends State<_NoteFormDialog> {
  static const int _minYear = 1900;
  static const int _maxYear = 2100;

  late final TextEditingController _contentController;
  late final TextEditingController _intervalController;
  late DateTime _startDate;
  NoteRepeatUnit _repeatUnit = NoteRepeatUnit.none;
  int? _repeatInterval;
  String? _intervalError;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _contentController = TextEditingController(text: existing?.content ?? '');
    _startDate = existing?.startDate ?? widget.initialDate;
    _repeatUnit = existing?.repeatUnit ?? NoteRepeatUnit.none;
    _repeatInterval = existing?.repeatInterval ?? 1;
    _intervalController = TextEditingController(text: (_repeatInterval ?? 1).toString());
  }

  @override
  void dispose() {
    _contentController.dispose();
    _intervalController.dispose();
    super.dispose();
  }

  void _onIntervalChanged(String value) {
    setState(() {
      final parsed = int.tryParse(value.trim());
      if (parsed == null || parsed < 1) {
        _repeatInterval = null;
        _intervalError = 'Số lần phải là số nguyên dương';
      } else {
        _repeatInterval = parsed;
        _intervalError = null;
      }
    });
  }

  Future<void> _pickStartDate() async {
    final picked = await showVnDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(_minYear),
      lastDate: DateTime(_maxYear, 12, 31),
      helpText: 'Chọn ngày bắt đầu',
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  bool get _canSubmit {
    if (_contentController.text.trim().isEmpty) return false;
    if (_repeatUnit == NoteRepeatUnit.none) return true;
    return _repeatInterval != null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final existing = widget.existing;
    final note = Note(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      content: _contentController.text.trim(),
      startDate: _startDate,
      repeatUnit: _repeatUnit,
      repeatInterval: _repeatUnit == NoteRepeatUnit.none ? 1 : _repeatInterval!,
      archived: existing?.archived ?? false,
    );
    await widget.onSubmit(note);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Sửa ghi chú' : 'Thêm ghi chú'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _contentController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Nội dung', border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickStartDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Ngày bắt đầu: ${_startDate.day}/${_startDate.month}/${_startDate.year}'),
            ),
            const SizedBox(height: 16),
            SegmentedButton<NoteRepeatUnit>(
              segments: const [
                ButtonSegment(value: NoteRepeatUnit.none, label: Text('Không lặp lại')),
                ButtonSegment(value: NoteRepeatUnit.month, label: Text('Mỗi ... tháng')),
                ButtonSegment(value: NoteRepeatUnit.year, label: Text('Mỗi ... năm')),
              ],
              selected: {_repeatUnit},
              onSelectionChanged: (selected) => setState(() => _repeatUnit = selected.first),
            ),
            if (_repeatUnit != NoteRepeatUnit.none) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _intervalController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _repeatUnit == NoteRepeatUnit.month ? 'Số tháng 1 lần' : 'Số năm 1 lần',
                  errorText: _intervalError,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _onIntervalChanged,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
        FilledButton(onPressed: _canSubmit ? _submit : null, child: const Text('Lưu')),
      ],
    );
  }
}
