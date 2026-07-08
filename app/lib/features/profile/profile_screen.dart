import 'package:flutter/material.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';

import '../../models/profile.dart';
import '../../settings/profile_store.dart';
import '../../widgets/vn_date_picker.dart';

/// Màn hình Hồ sơ cá nhân — danh sách nhiều người đã lưu (persist qua
/// `ProfileStore`/shared_preferences). Mỗi người có thể sửa, xóa, hoặc bật/
/// tắt để theo dõi Thái Tuế trên lịch. Bấm "+" để thêm hồ sơ mới.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profiles = context.watch<ProfileStore>().profiles;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ cá nhân')),
      body: SafeArea(
        child: profiles.isEmpty
            ? const _EmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: profiles.length,
                itemBuilder: (context, index) => _ProfileTile(profile: profiles[index]),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProfileDialog(context),
        tooltip: 'Thêm hồ sơ',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showAddProfileDialog(BuildContext context) async {
    final store = context.read<ProfileStore>();
    await showDialog<void>(
      context: context,
      builder: (_) => _ProfileFormDialog(existing: null, onSubmit: store.addProfile),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Chưa có hồ sơ nào. Bấm nút "+" để thêm người cần theo dõi Thái Tuế '
          'trên lịch.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final Profile profile;

  const _ProfileTile({required this.profile});

  Future<void> _edit(BuildContext context) async {
    final store = context.read<ProfileStore>();
    await showDialog<void>(
      context: context,
      builder: (_) => _ProfileFormDialog(
        existing: profile,
        onSubmit: (updated) => store.updateProfile(updated),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final store = context.read<ProfileStore>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa hồ sơ'),
        content: Text('Xóa hồ sơ "${profile.name}"? Không thể hoàn tác.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Xóa')),
        ],
      ),
    );
    if (confirmed == true) {
      await store.deleteProfile(profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ketQua = cungPhi(profile.birthLunarYear, profile.gender);
    final genderLabel = profile.gender == Gender.nam ? 'Nam' : 'Nữ';
    final birthLabel = profile.hasFullBirthDate
        ? 'Sinh ${profile.birthDay}/${profile.birthMonth}/${profile.birthYear}'
        : 'Sinh năm ${profile.birthYear}';

    return Card(
      child: ListTile(
        title: Text(profile.name),
        subtitle: Text('$birthLabel · $genderLabel · Cung ${ketQua.tenHienThi} (${ketQua.nhomTuMenh})'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Sửa',
              onPressed: () => _edit(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Xóa',
              onPressed: () => _confirmDelete(context),
            ),
            Switch(
              value: profile.enabled,
              onChanged: (_) => context.read<ProfileStore>().toggleEnabled(profile.id),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog dùng chung cho thêm mới ([existing] = null) và sửa hồ sơ
/// ([existing] khác null, điền sẵn giá trị cũ). Cho chọn 1 trong 2 chế độ
/// nhập ngày sinh: đầy đủ ngày/tháng/năm (qua [showVnDatePicker], chính xác
/// hơn cho Thái Tuế vì quy đổi đúng năm âm lịch) hoặc chỉ năm sinh (cho
/// người không nhớ ngày sinh cụ thể).
class _ProfileFormDialog extends StatefulWidget {
  final Profile? existing;
  final Future<void> Function(Profile) onSubmit;

  const _ProfileFormDialog({required this.existing, required this.onSubmit});

  @override
  State<_ProfileFormDialog> createState() => _ProfileFormDialogState();
}

class _ProfileFormDialogState extends State<_ProfileFormDialog> {
  static const int _minYear = 1900;
  static const int _maxYear = 2100;

  late final TextEditingController _nameController;
  late final TextEditingController _yearController;
  Gender? _gender;
  String? _yearError;
  int? _yearOnlyValue;
  bool _yearOnly = false;
  DateTime? _fullBirthDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _gender = existing?.gender;
    if (existing != null && existing.hasFullBirthDate) {
      _fullBirthDate = DateTime(existing.birthYear, existing.birthMonth!, existing.birthDay!);
      _yearOnly = false;
      _yearController = TextEditingController();
    } else if (existing != null) {
      _yearOnly = true;
      _yearOnlyValue = existing.birthYear;
      _yearController = TextEditingController(text: existing.birthYear.toString());
    } else {
      _yearController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  void _onYearChanged(String value) {
    setState(() {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        _yearOnlyValue = null;
        _yearError = null;
        return;
      }
      final parsed = int.tryParse(trimmed);
      if (parsed == null) {
        _yearOnlyValue = null;
        _yearError = 'Năm sinh phải là số';
      } else if (parsed < _minYear || parsed > _maxYear) {
        _yearOnlyValue = null;
        _yearError = 'Năm sinh phải trong khoảng $_minYear-$_maxYear';
      } else {
        _yearOnlyValue = parsed;
        _yearError = null;
      }
    });
  }

  Future<void> _pickBirthDate() async {
    final picked = await showVnDatePicker(
      context: context,
      initialDate: _fullBirthDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(_minYear),
      lastDate: DateTime(_maxYear, 12, 31),
      helpText: 'Chọn ngày sinh',
    );
    if (picked != null) setState(() => _fullBirthDate = picked);
  }

  bool get _canSubmit {
    if (_nameController.text.trim().isEmpty || _gender == null) return false;
    return _yearOnly ? _yearOnlyValue != null : _fullBirthDate != null;
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final existing = widget.existing;
    final profile = Profile(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      birthYear: _yearOnly ? _yearOnlyValue! : _fullBirthDate!.year,
      birthMonth: _yearOnly ? null : _fullBirthDate!.month,
      birthDay: _yearOnly ? null : _fullBirthDate!.day,
      gender: _gender!,
      enabled: existing?.enabled ?? true,
    );
    await widget.onSubmit(profile);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return AlertDialog(
      title: Text(isEditing ? 'Sửa hồ sơ' : 'Thêm hồ sơ'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Tên', border: OutlineInputBorder()),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Chỉ nhớ năm sinh'),
              subtitle: const Text('Dành cho trường hợp không nhớ ngày/tháng sinh cụ thể.'),
              value: _yearOnly,
              onChanged: (value) => setState(() => _yearOnly = value),
            ),
            const SizedBox(height: 8),
            if (_yearOnly)
              TextField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Năm sinh',
                  hintText: 'Ví dụ: 1990',
                  border: const OutlineInputBorder(),
                  errorText: _yearError,
                ),
                onChanged: _onYearChanged,
              )
            else
              OutlinedButton.icon(
                onPressed: _pickBirthDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  _fullBirthDate == null
                      ? 'Chọn ngày sinh'
                      : 'Ngày sinh: ${_fullBirthDate!.day}/${_fullBirthDate!.month}/${_fullBirthDate!.year}',
                ),
              ),
            const SizedBox(height: 16),
            SegmentedButton<Gender>(
              segments: const [
                ButtonSegment(value: Gender.nam, label: Text('Nam')),
                ButtonSegment(value: Gender.nu, label: Text('Nữ')),
              ],
              selected: _gender == null ? const {} : {_gender!},
              emptySelectionAllowed: true,
              onSelectionChanged: (selected) {
                setState(() {
                  _gender = selected.isEmpty ? null : selected.first;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: Text(isEditing ? 'Lưu' : 'Thêm'),
        ),
      ],
    );
  }
}
