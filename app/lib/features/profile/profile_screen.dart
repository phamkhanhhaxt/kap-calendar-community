import 'package:flutter/material.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';

import '../../models/profile.dart';
import '../../settings/profile_store.dart';

/// Màn hình Hồ sơ cá nhân — danh sách nhiều người đã lưu (persist qua
/// `ProfileStore`/shared_preferences), mỗi người có thể bật/tắt (không xóa)
/// để theo dõi Thái Tuế trên lịch. Bấm "+" để thêm hồ sơ mới.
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
      builder: (_) => _AddProfileDialog(onAdd: store.addProfile),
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

  @override
  Widget build(BuildContext context) {
    final ketQua = cungPhi(profile.birthYear, profile.gender);
    final genderLabel = profile.gender == Gender.nam ? 'Nam' : 'Nữ';

    return Card(
      child: ListTile(
        title: Text(profile.name),
        subtitle: Text(
          'Sinh ${profile.birthYear} · $genderLabel · Cung ${ketQua.tenHienThi} (${ketQua.nhomTuMenh})',
        ),
        trailing: Switch(
          value: profile.enabled,
          onChanged: (_) => context.read<ProfileStore>().toggleEnabled(profile.id),
        ),
      ),
    );
  }
}

class _AddProfileDialog extends StatefulWidget {
  final Future<void> Function(Profile) onAdd;

  const _AddProfileDialog({required this.onAdd});

  @override
  State<_AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<_AddProfileDialog> {
  static const int _minYear = 1900;
  static const int _maxYear = 2100;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  Gender? _gender;
  String? _yearError;
  int? _birthYear;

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
        _birthYear = null;
        _yearError = null;
        return;
      }
      final parsed = int.tryParse(trimmed);
      if (parsed == null) {
        _birthYear = null;
        _yearError = 'Năm sinh phải là số';
      } else if (parsed < _minYear || parsed > _maxYear) {
        _birthYear = null;
        _yearError = 'Năm sinh phải trong khoảng $_minYear-$_maxYear';
      } else {
        _birthYear = parsed;
        _yearError = null;
      }
    });
  }

  bool get _canSubmit => _nameController.text.trim().isNotEmpty && _birthYear != null && _gender != null;

  Future<void> _submit() async {
    if (!_canSubmit) return;
    await widget.onAdd(
      Profile(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        birthYear: _birthYear!,
        gender: _gender!,
        enabled: true,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm hồ sơ'),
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
        FilledButton(onPressed: _canSubmit ? _submit : null, child: const Text('Thêm')),
      ],
    );
  }
}
