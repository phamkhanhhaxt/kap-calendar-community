import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/note.dart';
import '../../settings/note_store.dart';
import '../../widgets/note_form_dialog.dart';
import '../../widgets/vn_date_picker.dart';

/// Màn hình "Ghi chú" — danh sách toàn bộ ghi chú đã lưu (persist qua
/// `NoteStore`/shared_preferences), tách 2 tab "Đang hoạt động"/"Đã lưu
/// trữ". Hỗ trợ sửa/xóa từng ghi chú, chọn nhiều (long-press) để lưu trữ/
/// khôi phục hàng loạt, và lưu trữ theo khoảng ngày qua icon trên AppBar.
/// Thêm/sửa nhanh 1 ghi chú cho 1 ngày cụ thể vẫn làm được ngay trong popup
/// chi tiết ngày ở màn Lịch (xem `month_grid_screen.dart`).
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _selectionMode = false;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() {
        if (_tabController.indexIsChanging) {
          setState(() {
            _selectionMode = false;
            _selectedIds.clear();
          });
        }
      });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSelected(String id) {
    setState(() {
      if (!_selectedIds.remove(id)) _selectedIds.add(id);
      if (_selectedIds.isEmpty) _selectionMode = false;
    });
  }

  void _enterSelectionMode(String id) {
    setState(() {
      _selectionMode = true;
      _selectedIds.add(id);
    });
  }

  Future<void> _archiveByDateRange() async {
    final range = await showDialog<(DateTime, DateTime)>(
      context: context,
      builder: (_) => const _ArchiveByDateRangeDialog(),
    );
    if (range == null || !mounted) return;
    final store = context.read<NoteStore>();
    final count = await store.archiveByDateRange(range.$1, range.$2);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã lưu trữ $count ghi chú')));
  }

  Future<void> _bulkAction() async {
    final store = context.read<NoteStore>();
    if (_tabController.index == 1) {
      await store.unarchiveMany(_selectedIds);
    } else {
      await store.archiveMany(_selectedIds);
    }
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<NoteStore>();
    final isArchivedTab = _tabController.index == 1;
    return Scaffold(
      appBar: AppBar(
        title: _selectionMode ? Text('${_selectedIds.length} đã chọn') : const Text('Ghi chú'),
        bottom: _selectionMode
            ? null
            : TabBar(
                controller: _tabController,
                tabs: const [Tab(text: 'Đang hoạt động'), Tab(text: 'Đã lưu trữ')],
              ),
        actions: [
          if (_selectionMode)
            IconButton(
              icon: Icon(isArchivedTab ? Icons.unarchive_outlined : Icons.archive_outlined),
              tooltip: isArchivedTab ? 'Khôi phục đã chọn' : 'Lưu trữ đã chọn',
              onPressed: _bulkAction,
            )
          else
            IconButton(
              icon: const Icon(Icons.date_range_outlined),
              tooltip: 'Lưu trữ theo khoảng ngày',
              onPressed: _archiveByDateRange,
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _NoteList(
            notes: store.activeNotes,
            archivedView: false,
            selectionMode: _selectionMode,
            selectedIds: _selectedIds,
            onToggleSelected: _toggleSelected,
            onLongPress: _enterSelectionMode,
          ),
          _NoteList(
            notes: store.archivedNotes,
            archivedView: true,
            selectionMode: _selectionMode,
            selectedIds: _selectedIds,
            onToggleSelected: _toggleSelected,
            onLongPress: _enterSelectionMode,
          ),
        ],
      ),
      floatingActionButton: !isArchivedTab && !_selectionMode
          ? FloatingActionButton(
              onPressed: () => showNoteFormDialog(
                context: context,
                initialDate: DateTime.now(),
                onSubmit: (note) => context.read<NoteStore>().addNote(note),
              ),
              tooltip: 'Thêm ghi chú',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _NoteList extends StatelessWidget {
  final List<Note> notes;
  final bool archivedView;
  final bool selectionMode;
  final Set<String> selectedIds;
  final void Function(String id) onToggleSelected;
  final void Function(String id) onLongPress;

  const _NoteList({
    required this.notes,
    required this.archivedView,
    required this.selectionMode,
    required this.selectedIds,
    required this.onToggleSelected,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            archivedView
                ? 'Chưa có ghi chú nào đã lưu trữ.'
                : 'Chưa có ghi chú nào. Bấm nút "+" để thêm.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return _NoteTile(
          note: note,
          selectionMode: selectionMode,
          selected: selectedIds.contains(note.id),
          archivedView: archivedView,
          onToggleSelected: () => onToggleSelected(note.id),
          onLongPress: () => onLongPress(note.id),
        );
      },
    );
  }
}

class _NoteTile extends StatelessWidget {
  final Note note;
  final bool selectionMode;
  final bool selected;
  final bool archivedView;
  final VoidCallback onToggleSelected;
  final VoidCallback onLongPress;

  const _NoteTile({
    required this.note,
    required this.selectionMode,
    required this.selected,
    required this.archivedView,
    required this.onToggleSelected,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final store = context.read<NoteStore>();
    return Card(
      child: ListTile(
        onTap: selectionMode ? onToggleSelected : null,
        onLongPress: onLongPress,
        leading: selectionMode ? Checkbox(value: selected, onChanged: (_) => onToggleSelected()) : null,
        title: Text(note.content, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text('Từ ${_formatDate(note.startDate)} · ${_repeatLabel(note)}'),
        trailing: selectionMode
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Sửa',
                    onPressed: () => showNoteFormDialog(
                      context: context,
                      initialDate: note.startDate,
                      existing: note,
                      onSubmit: (updated) => store.updateNote(updated),
                    ),
                  ),
                  if (archivedView)
                    IconButton(
                      icon: const Icon(Icons.unarchive_outlined),
                      tooltip: 'Khôi phục',
                      onPressed: () => store.unarchiveNote(note.id),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.archive_outlined),
                      tooltip: 'Lưu trữ',
                      onPressed: () => store.archiveNote(note.id),
                    ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Xóa',
                    onPressed: () => _confirmDeleteNote(context, store, note),
                  ),
                ],
              ),
      ),
    );
  }
}

Future<void> _confirmDeleteNote(BuildContext context, NoteStore store, Note note) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Xóa ghi chú'),
      content: Text('Xóa ghi chú "${note.content}"? Không thể hoàn tác.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Hủy')),
        FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Xóa')),
      ],
    ),
  );
  if (confirmed == true) {
    await store.deleteNote(note.id);
  }
}

String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

String _repeatLabel(Note note) {
  switch (note.repeatUnit) {
    case NoteRepeatUnit.none:
      return 'Không lặp lại';
    case NoteRepeatUnit.month:
      return 'Lặp lại mỗi ${note.repeatInterval} tháng';
    case NoteRepeatUnit.year:
      return 'Lặp lại mỗi ${note.repeatInterval} năm';
  }
}

/// Dialog chọn khoảng ngày (từ-đến) để lưu trữ hàng loạt ghi chú có ngày
/// bắt đầu nằm trong khoảng đó — trả về `(from, to)` qua `Navigator.pop`.
class _ArchiveByDateRangeDialog extends StatefulWidget {
  const _ArchiveByDateRangeDialog();

  @override
  State<_ArchiveByDateRangeDialog> createState() => _ArchiveByDateRangeDialogState();
}

class _ArchiveByDateRangeDialogState extends State<_ArchiveByDateRangeDialog> {
  DateTime? _from;
  DateTime? _to;

  Future<void> _pickFrom() async {
    final picked = await showVnDatePicker(
      context: context,
      initialDate: _from ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Từ ngày',
    );
    if (picked != null) setState(() => _from = picked);
  }

  Future<void> _pickTo() async {
    final picked = await showVnDatePicker(
      context: context,
      initialDate: _to ?? _from ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Đến ngày',
    );
    if (picked != null) setState(() => _to = picked);
  }

  bool get _canConfirm => _from != null && _to != null && !_to!.isBefore(_from!);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lưu trữ ghi chú theo khoảng ngày'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _pickFrom,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(_from == null ? 'Chọn từ ngày' : 'Từ: ${_formatDate(_from!)}'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickTo,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(_to == null ? 'Chọn đến ngày' : 'Đến: ${_formatDate(_to!)}'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
        FilledButton(
          onPressed: _canConfirm ? () => Navigator.of(context).pop((_from!, _to!)) : null,
          child: const Text('Lưu trữ'),
        ),
      ],
    );
  }
}
