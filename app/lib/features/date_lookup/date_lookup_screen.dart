import 'package:flutter/material.dart';
import 'package:lunar_engine/lunar_engine.dart';

import '../../widgets/vn_date_picker.dart';

/// Chế độ tra cứu: Dương lịch → Âm lịch hoặc ngược lại.
enum _LookupMode { solarToLunar, lunarToSolar }

/// Màn hình "Tra cứu ngày" — chuyển đổi hai chiều Dương ↔ Âm lịch, kèm
/// thông tin Can Chi, Nạp Âm và cảnh báo khác biệt vùng miền (múi giờ lịch
/// sử) khi có.
class DateLookupScreen extends StatefulWidget {
  const DateLookupScreen({super.key});

  @override
  State<DateLookupScreen> createState() => _DateLookupScreenState();
}

class _DateLookupScreenState extends State<DateLookupScreen> {
  _LookupMode _mode = _LookupMode.solarToLunar;

  // --- Trạng thái chiều Dương → Âm ---
  DateTime? _pickedSolarDate;

  // --- Trạng thái chiều Âm → Dương ---
  final _lunarDayController = TextEditingController(text: '1');
  final _lunarMonthController = TextEditingController(text: '1');
  final _lunarYearController = TextEditingController(text: '2020');
  bool _lunarIsLeapMonth = false;

  // --- Kết quả / lỗi chung ---
  Widget? _resultWidget;
  String? _errorMessage;

  @override
  void dispose() {
    _lunarDayController.dispose();
    _lunarMonthController.dispose();
    _lunarYearController.dispose();
    super.dispose();
  }

  void _resetResult() {
    setState(() {
      _resultWidget = null;
      _errorMessage = null;
    });
  }

  Future<void> _pickSolarDate() async {
    final now = DateTime.now();
    final initial = _pickedSolarDate ?? now;
    final picked = await showVnDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Chọn ngày dương lịch',
    );
    if (picked == null) return;
    setState(() {
      _pickedSolarDate = picked;
      _errorMessage = null;
      _resultWidget = _buildSolarToLunarResult(picked.day, picked.month, picked.year);
    });
  }

  /// Tính và dựng widget kết quả cho chiều Dương → Âm, bao gồm cả phần
  /// "Khác" nếu ngày dương lịch tương ứng rơi vào giai đoạn có khác biệt
  /// vùng miền về múi giờ.
  Widget _buildSolarToLunarResult(int day, int month, int year) {
    final lunar = solarToLunar(day, month, year);
    final canChiNam = yearCanChi(lunar.year);
    final canChiNgay = dayCanChi(day, month, year);
    final (canIndex, chiIndex) = yearCanChiIndex(lunar.year);
    final napAm = napAmName(canIndex, chiIndex);

    final hasDivergence = vnHasRegionalDivergence(year: year, month: month, day: day);
    LunarDate? lunarNam;
    if (hasDivergence) {
      lunarNam = solarToLunar(day, month, year, region: VnRegion.nam);
    }

    return _ResultCard(
      title: 'Kết quả Âm lịch',
      children: [
        _ResultRow(label: 'Ngày âm lịch', value: _formatLunar(lunar)),
        _ResultRow(label: 'Can Chi năm', value: canChiNam),
        _ResultRow(label: 'Can Chi ngày', value: canChiNgay),
        _ResultRow(label: 'Nạp Âm năm', value: napAm),
        if (hasDivergence && lunarNam != null)
          _DivergenceSection(
            children: [
              _ResultRow(label: 'Mặc định (chính thức)', value: _formatLunar(lunar)),
              _ResultRow(
                label: 'Khác (Miền Nam giai đoạn này dùng múi giờ khác)',
                value: _formatLunar(lunarNam),
              ),
            ],
          ),
      ],
    );
  }

  String _formatLunar(LunarDate lunar) {
    final leapSuffix = lunar.isLeapMonth ? ' (nhuận)' : '';
    return 'Ngày ${lunar.day}/${lunar.month}$leapSuffix/${lunar.year}';
  }

  String _formatSolar(CalendarDate solar) {
    return '${solar.day}/${solar.month}/${solar.year}';
  }

  void _submitLunarToSolar() {
    final day = int.tryParse(_lunarDayController.text.trim());
    final month = int.tryParse(_lunarMonthController.text.trim());
    final year = int.tryParse(_lunarYearController.text.trim());

    if (day == null || month == null || year == null) {
      setState(() {
        _resultWidget = null;
        _errorMessage = 'Vui lòng nhập đầy đủ ngày, tháng, năm âm lịch hợp lệ.';
      });
      return;
    }
    if (day < 1 || day > 30) {
      setState(() {
        _resultWidget = null;
        _errorMessage = 'Ngày âm lịch phải trong khoảng 1-30.';
      });
      return;
    }
    if (month < 1 || month > 12) {
      setState(() {
        _resultWidget = null;
        _errorMessage = 'Tháng âm lịch phải trong khoảng 1-12.';
      });
      return;
    }

    try {
      final solar = lunarToSolar(day, month, year, isLeapMonth: _lunarIsLeapMonth);
      final hasDivergence = vnHasRegionalDivergence(
        year: solar.year,
        month: solar.month,
        day: solar.day,
      );

      CalendarDate? solarNam;
      if (hasDivergence) {
        solarNam = lunarToSolar(
          day,
          month,
          year,
          isLeapMonth: _lunarIsLeapMonth,
          region: VnRegion.nam,
        );
      }

      setState(() {
        _errorMessage = null;
        _resultWidget = _ResultCard(
          title: 'Kết quả Dương lịch',
          children: [
            _ResultRow(label: 'Ngày dương lịch', value: _formatSolar(solar)),
            if (hasDivergence && solarNam != null)
              _DivergenceSection(
                children: [
                  _ResultRow(label: 'Mặc định (chính thức)', value: _formatSolar(solar)),
                  _ResultRow(
                    label: 'Khác (Miền Nam giai đoạn này dùng múi giờ khác)',
                    value: _formatSolar(solarNam),
                  ),
                ],
              ),
          ],
        );
      });
    } on ArgumentError {
      setState(() {
        _resultWidget = null;
        _errorMessage =
            'Năm $year không có tháng ${_lunarIsLeapMonth ? "nhuận " : ""}$month âm lịch '
            'như đã nhập. Vui lòng kiểm tra lại tháng nhuận hoặc thử năm khác.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tra cứu ngày')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<_LookupMode>(
                segments: const [
                  ButtonSegment(
                    value: _LookupMode.solarToLunar,
                    label: Text('Dương → Âm'),
                    icon: Icon(Icons.wb_sunny_outlined),
                  ),
                  ButtonSegment(
                    value: _LookupMode.lunarToSolar,
                    label: Text('Âm → Dương'),
                    icon: Icon(Icons.nightlight_outlined),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) {
                  setState(() {
                    _mode = selection.first;
                    _resetResult();
                  });
                },
              ),
              const SizedBox(height: 20),
              if (_mode == _LookupMode.solarToLunar)
                _buildSolarToLunarForm()
              else
                _buildLunarToSolarForm(),
              const SizedBox(height: 20),
              if (_errorMessage != null) _ErrorBanner(message: _errorMessage!),
              ?_resultWidget,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSolarToLunarForm() {
    final label = _pickedSolarDate == null
        ? 'Chưa chọn ngày dương lịch'
        : 'Ngày đã chọn: ${_formatSolar(
            CalendarDate(
              _pickedSolarDate!.day,
              _pickedSolarDate!.month,
              _pickedSolarDate!.year,
            ),
          )}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _pickSolarDate,
              icon: const Icon(Icons.calendar_today),
              label: const Text('Chọn ngày dương lịch'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLunarToSolarForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lunarDayController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ngày (1-30)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lunarMonthController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tháng (1-12)'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _lunarYearController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Năm âm lịch'),
                  ),
                ),
              ],
            ),
            CheckboxListTile(
              value: _lunarIsLeapMonth,
              onChanged: (value) => setState(() => _lunarIsLeapMonth = value ?? false),
              title: const Text('Tháng nhuận'),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _submitLunarToSolar,
              icon: const Icon(Icons.search),
              label: const Text('Tra cứu ngày dương lịch'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          Expanded(flex: 3, child: Text(value)),
        ],
      ),
    );
  }
}

/// Phần "Khác" — hiển thị khi ngày dương lịch liên quan rơi vào giai đoạn
/// Miền Nam từng dùng múi giờ khác Miền Bắc, dẫn tới kết quả âm lịch có
/// thể khác nhau giữa hai miền.
class _DivergenceSection extends StatelessWidget {
  const _DivergenceSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Khác',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}
