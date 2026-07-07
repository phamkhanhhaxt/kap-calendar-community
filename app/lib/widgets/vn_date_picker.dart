import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Mở dialog chọn ngày tiếng Việt, thay cho `showDatePicker` gốc của
/// Flutter. Lý do tự viết: `showDatePicker` có chế độ nhập tay riêng
/// (`InputDatePickerFormField`) nhưng KHÔNG cho tùy biến `inputFormatters`
/// — không thể tự động chèn dấu `/` khi gõ số như yêu cầu. Dialog này tái
/// dùng `CalendarDatePicker` (widget lưới lịch công khai của Flutter, tách
/// rời được khỏi `showDatePicker`) cho chế độ xem lịch, cộng thêm 1 ô nhập
/// tay tự viết có tự động chèn `/`.
Future<DateTime?> showVnDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String helpText = 'Chọn ngày',
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (context) => _VnDatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: helpText,
    ),
  );
}

class _VnDatePickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String helpText;

  const _VnDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.helpText,
  });

  @override
  State<_VnDatePickerDialog> createState() => _VnDatePickerDialogState();
}

class _VnDatePickerDialogState extends State<_VnDatePickerDialog> {
  bool _isKeyboardMode = false;
  late DateTime _selectedFromCalendar = widget.initialDate;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  DateTime? _parseVnDate(String text) {
    final parts = text.split('/');
    if (parts.length != 3 || parts[2].length != 4) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) return null;
    return date;
  }

  String? _validate(String? value) {
    final text = value?.trim() ?? '';
    final parsed = _parseVnDate(text);
    if (parsed == null) return 'Ngày không hợp lệ. Định dạng: ngày/tháng/năm.';
    if (parsed.isBefore(widget.firstDate) || parsed.isAfter(widget.lastDate)) {
      return 'Ngày phải trong khoảng ${_formatDate(widget.firstDate)} - '
          '${_formatDate(widget.lastDate)}.';
    }
    return null;
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  void _confirm() {
    if (_isKeyboardMode) {
      if (_formKey.currentState!.validate()) {
        Navigator.of(context).pop(_parseVnDate(_textController.text.trim()));
      }
    } else {
      Navigator.of(context).pop(_selectedFromCalendar);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(widget.helpText)),
          IconButton(
            icon: Icon(_isKeyboardMode ? Icons.calendar_today : Icons.keyboard),
            tooltip: _isKeyboardMode ? 'Chọn từ lịch' : 'Nhập bằng bàn phím',
            onPressed: () => setState(() => _isKeyboardMode = !_isKeyboardMode),
          ),
        ],
      ),
      content: SizedBox(
        width: 300,
        child: _isKeyboardMode
            ? Form(
                key: _formKey,
                child: TextFormField(
                  key: const ValueKey('vn-date-picker-text-field'),
                  controller: _textController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, _DateInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Ngày/Tháng/Năm',
                    hintText: 'ngày/tháng/năm',
                  ),
                  validator: _validate,
                ),
              )
            : CalendarDatePicker(
                initialDate: widget.initialDate,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                onDateChanged: (date) => _selectedFromCalendar = date,
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Hủy')),
        FilledButton(onPressed: _confirm, child: const Text('Chọn')),
      ],
    );
  }
}

/// Tự động chèn dấu `/` sau chữ số thứ 2 và thứ 4 khi gõ (định dạng
/// `ngày/tháng/năm`, tối đa 8 chữ số). Viết lại toàn bộ chuỗi từ đầu mỗi
/// lần sửa (chỉ dựa vào chữ số trong `newValue.text`) — con trỏ luôn nhảy
/// về cuối chuỗi sau mỗi lần gõ/xóa; đơn giản và đủ dùng cho 1 ô nhập ngắn,
/// không cố xử lý hoàn hảo việc sửa ở giữa chuỗi.
class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final limited = digits.length > 8 ? digits.substring(0, 8) : digits;

    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      buffer.write(limited[i]);
      if ((i == 1 || i == 3) && i != limited.length - 1) {
        buffer.write('/');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }
}
