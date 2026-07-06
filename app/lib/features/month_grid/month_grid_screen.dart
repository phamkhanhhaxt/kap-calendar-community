import 'package:flutter/material.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';

import '../../models/note.dart';
import '../../models/profile.dart';
import '../../settings/app_settings.dart';
import '../../settings/note_store.dart';
import '../../settings/profile_store.dart';
import '../../theme/calendar_theme_extension.dart';
import '../../widgets/note_form_dialog.dart';
import '../../widgets/vn_date_picker.dart';

/// Nhãn 7 cột của lưới — quy ước tuần bắt đầu từ Thứ Hai, Chủ Nhật xếp cuối
/// (cách trình bày quen thuộc trên lịch giấy/lịch treo tường Việt Nam).
const List<String> _weekdayShortLabels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

/// Tên đầy đủ của thứ trong tuần, dùng cho phần chi tiết ngày.
const List<String> _weekdayFullNames = [
  'Thứ Hai',
  'Thứ Ba',
  'Thứ Tư',
  'Thứ Năm',
  'Thứ Sáu',
  'Thứ Bảy',
  'Chủ Nhật',
];

/// Màn hình chính (tab "Lịch") của app: lưới lịch tháng kiểu app Lịch
/// (Samsung cũ) — mỗi ô hiện đồng thời ngày dương (số to, nổi bật) và
/// "ngày/tháng" âm (nhỏ bên dưới, hậu tố "N" nếu tháng nhuận) để luôn rõ
/// tháng âm mà không cần bấm vào ô.
class MonthGridScreen extends StatefulWidget {
  /// Ngày dùng làm mốc cho THÁNG hiển thị ban đầu (mặc định: hôm nay).
  /// Tham số này tồn tại chủ yếu để test có thể cố định vào 1 tháng biết
  /// trước, thay vì phụ thuộc ngày giờ thực tế lúc chạy.
  final DateTime? initialDate;

  const MonthGridScreen({super.key, this.initialDate});

  @override
  State<MonthGridScreen> createState() => _MonthGridScreenState();
}

/// Mốc gốc để đánh số trang của [PageView] — khớp phạm vi 1900-2100 đã dùng
/// ở các màn khác (date_lookup, engine).
const int _epochYear = 1900;
const int _totalMonths = (2100 - _epochYear + 1) * 12;

int _monthIndexFor(DateTime month) => (month.year - _epochYear) * 12 + (month.month - 1);

/// Các hồ sơ (đã bật) có Chi năm sinh "tứ hành xung" với Chi [targetChiIndex]
/// — dùng chung cho Thái Tuế tháng/ngày/giờ (chỉ 1 mức, không có "nhẹ" như
/// cấp năm — xem [_profilesThaiTueNam]).
List<Profile> _profilesXungKhacChi(Iterable<Profile> profiles, int targetChiIndex) {
  return profiles.where((p) {
    final birthChiIndex = yearCanChiIndex(p.birthLunarYear).$2;
    return isTuHanhXung(targetChiIndex, birthChiIndex);
  }).toList();
}

/// Hồ sơ (đã bật) phạm Thái Tuế NĂM [lunarYear], tách theo mức độ nặng/nhẹ
/// (xem [thaiTueNamMuc]).
({List<Profile> phamNang, List<Profile> phamNhe}) _profilesThaiTueNam(
  Iterable<Profile> profiles,
  int lunarYear,
) {
  final yearChiIndex = yearCanChiIndex(lunarYear).$2;
  final nang = <Profile>[];
  final nhe = <Profile>[];
  for (final p in profiles) {
    final birthChiIndex = yearCanChiIndex(p.birthLunarYear).$2;
    switch (thaiTueNamMuc(yearChiIndex, birthChiIndex)) {
      case ThaiTueNamMuc.phamNang:
        nang.add(p);
      case ThaiTueNamMuc.phamNhe:
        nhe.add(p);
      case ThaiTueNamMuc.khongPham:
        break;
    }
  }
  return (phamNang: nang, phamNhe: nhe);
}

DateTime _monthForIndex(int index) => DateTime(_epochYear + index ~/ 12, index % 12 + 1, 1);

class _MonthGridScreenState extends State<MonthGridScreen> {
  /// Luôn là ngày mùng 1 (dương lịch) của tháng đang xem — cập nhật theo
  /// [PageController] (vuốt tay lẫn bấm nút/chọn ngày đều hội tụ về đây qua
  /// callback `onPageChanged`, không có 2 luồng cập nhật state tách rời).
  late DateTime _visibleMonth;
  late final PageController _pageController;

  /// Ngày đang được "chọn" (khung vuông) trên lưới — nhấn 1 lần vào 1 ô mới
  /// chỉ chọn; nhấn tiếp vào đúng ô đang chọn mới mở chi tiết (xem
  /// [_handleDayTap]). `null` nghĩa là chưa ô nào được chọn.
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final base = widget.initialDate ?? DateTime.now();
    _visibleMonth = DateTime(base.year, base.month, 1);
    _pageController = PageController(initialPage: _monthIndexFor(_visibleMonth));
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _animateToMonth(DateTime month) {
    _pageController.animateToPage(
      _monthIndexFor(month),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _changeMonth(int delta) {
    _animateToMonth(DateTime(_visibleMonth.year, _visibleMonth.month + delta, 1));
  }

  void _goToToday() {
    final now = DateTime.now();
    _animateToMonth(DateTime(now.year, now.month, 1));
  }

  /// Mở date picker (cùng phạm vi 1900-2100 dùng ở màn Tra cứu) rồi nhảy
  /// thẳng lưới lịch đến tháng chứa ngày được chọn, mở luôn chi tiết ngày đó.
  Future<void> _pickAndJumpToDate() async {
    final picked = await showVnDatePicker(
      context: context,
      initialDate: _visibleMonth,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Chọn ngày',
    );
    if (picked == null || !mounted) return;
    _animateToMonth(DateTime(picked.year, picked.month, 1));
    _showDayDetail(picked);
  }

  /// Sinh đủ 42 ô (6 hàng x 7 cột) cho lưới của [month], gồm cả những ngày
  /// đệm đầu/cuối tháng thuộc về tháng liền trước/liền sau (hiển thị mờ đi).
  List<DateTime> _buildGridDays(DateTime month) {
    final leadingCount = month.weekday - 1; // Thứ Hai=1 -> 0 ô đệm.
    final gridStart = month.subtract(Duration(days: leadingCount));
    return List.generate(42, (i) => gridStart.add(Duration(days: i)));
  }

  bool _isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  void _showDayDetail(DateTime date) {
    setState(() => _selectedDate = date);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _DayDetailSheet(date: date),
    ).then((_) {
      // Bỏ chọn sau khi đóng chi tiết (dù đóng bằng cách nào) — lần sau
      // nhấn lại đúng ô này phải chọn lại từ đầu rồi mới mở, không tự mở
      // ngay do còn "nhớ" trạng thái đã chọn từ trước.
      if (mounted) setState(() => _selectedDate = null);
    });
  }

  /// Xử lý nhấn vào 1 ô lịch: nếu ô đó đã đang được chọn thì mở chi tiết,
  /// ngược lại chỉ chọn (chuyển khung vuông sang ô này).
  void _handleDayTap(DateTime date) {
    if (_selectedDate != null && _isSameDay(date, _selectedDate!)) {
      _showDayDetail(date);
    } else {
      setState(() => _selectedDate = date);
    }
  }

  /// Dựng phần lưới (nhãn thứ + 6x7 ô) cho đúng 1 [month] — dùng làm 1 trang
  /// của [PageView], tách khỏi `build()` để mỗi trang tự render tháng của nó.
  Widget _buildMonthGrid(DateTime month) {
    final days = _buildGridDays(month);
    final today = DateTime.now();

    return Column(
      children: [
        Row(
          children: _weekdayShortLabels
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const Divider(height: 1),
        // Dùng lưới Column/Row (thay vì GridView) để 6 hàng luôn vừa khít
        // chiều cao còn lại của màn hình, không bị cuộn dở dang giữa
        // chừng như GridView mặc định — giống cách các app lịch quen
        // thuộc hiển thị trọn 1 tháng trong 1 màn hình.
        Expanded(
          child: Column(
            children: List.generate(6, (row) {
              return Expanded(
                child: Row(
                  children: List.generate(7, (col) {
                    final date = days[row * 7 + col];
                    return Expanded(
                      child: _DayCell(
                        date: date,
                        isCurrentMonth: date.month == month.month,
                        isToday: _isSameDay(date, today),
                        isSelected: _selectedDate != null && _isSameDay(date, _selectedDate!),
                        onTap: () => _handleDayTap(date),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Tháng trước',
          onPressed: () => _changeMonth(-1),
        ),
        title: Text('Tháng ${_visibleMonth.month}, ${_visibleMonth.year}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_calendar_outlined),
            tooltip: 'Chọn ngày',
            onPressed: _pickAndJumpToDate,
          ),
          IconButton(
            icon: const Icon(Icons.today_outlined),
            tooltip: 'Về hôm nay',
            onPressed: _goToToday,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Tháng sau',
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _totalMonths,
        onPageChanged: (index) => setState(() => _visibleMonth = _monthForIndex(index)),
        itemBuilder: (context, index) => _buildMonthGrid(_monthForIndex(index)),
      ),
    );
  }
}

/// Một ô ngày trong lưới: số dương lịch to + "ngày/tháng" âm nhỏ, có tô màu
/// theo Chủ Nhật / mùng 1 / rằm / hôm nay.
class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool isCurrentMonth;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.isCurrentMonth,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.calendarColors;
    final settings = context.watch<AppSettings>();
    final showCanChi = settings.showCanChiOnGrid;
    final enabledProfiles = context.watch<ProfileStore>().profiles.where((p) => p.enabled);
    final lunar = solarToLunar(date.day, date.month, date.year);

    final matchingNotes = settings.showNotesOnGrid ? context.watch<NoteStore>().notesOn(date) : const <Note>[];

    final thaiTueYear = thaiTueLunarYear(lunar, settings.thaiTueYearBoundary);
    final thaiTueNam = _profilesThaiTueNam(enabledProfiles, thaiTueYear);
    final hasThaiTueNamNang = settings.showThaiTueNam && thaiTueNam.phamNang.isNotEmpty;
    final hasThaiTueNamNhe =
        settings.showThaiTueNam && thaiTueNam.phamNhe.isNotEmpty && thaiTueNam.phamNang.isEmpty;

    final yearCanIndex = yearCanChiIndex(lunar.year).$1;
    final monthChiIndex = monthCanChiIndex(lunar.month, yearCanIndex).$2;
    final hasThaiTueThang =
        settings.showThaiTueThang && _profilesXungKhacChi(enabledProfiles, monthChiIndex).isNotEmpty;

    final dayChiIndex = dayCanChiIndex(date.day, date.month, date.year).$2;
    final hasThaiTueNgay =
        settings.showThaiTueNgay && _profilesXungKhacChi(enabledProfiles, dayChiIndex).isNotEmpty;

    final isSunday = date.weekday == DateTime.sunday;

    final solarColor = isSunday ? colors.sundayColor : colors.solarTextColor;

    // Màu đánh dấu: mùng 1 (nhuận hay không) / rằm / ngày thường.
    late final Color lunarColor;
    if (lunar.day == 1) {
      lunarColor = lunar.isLeapMonth ? colors.leapMonthColor : colors.mungMotColor;
    } else if (lunar.day == 15) {
      lunarColor = colors.ramColor;
    } else {
      lunarColor = colors.lunarTextColor;
    }
    // Luôn hiện "ngày/tháng" âm (không chỉ ở mùng 1) để rõ ranh giới tháng
    // âm mọi lúc; hậu tố "N" cho mọi ngày thuộc tháng nhuận.
    final lunarLabel = '${lunar.day}/${lunar.month}${lunar.isLeapMonth ? 'N' : ''}';

    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration:
              isToday ? BoxDecoration(color: colors.todayHighlightColor, shape: BoxShape.circle) : null,
          child: Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isToday ? Colors.white : solarColor,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(lunarLabel, style: TextStyle(fontSize: 10, color: lunarColor)),
        if (showCanChi) ...[
          const SizedBox(height: 1),
          Text(
            dayCanChi(date.day, date.month, date.year),
            style: TextStyle(fontSize: 9, color: colors.lunarTextColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (matchingNotes.isNotEmpty) ...[
          const SizedBox(height: 1),
          Text(
            matchingNotes.map((n) => n.content).join(' · '),
            key: const ValueKey('day-note-preview'),
            style: TextStyle(fontSize: 8, color: colors.lunarTextColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (!isCurrentMonth) {
      // Ngày đệm thuộc tháng trước/sau: làm mờ đi nhưng vẫn giữ nguyên các
      // màu đánh dấu (Chủ Nhật, mùng 1, rằm...) để không mất thông tin.
      content = Opacity(opacity: 0.38, child: content);
    }

    final markers = <Widget>[
      if (hasThaiTueNamNang)
        Icon(
          Icons.warning_amber_rounded,
          size: 10,
          color: colors.sundayColor,
          key: const ValueKey('thai-tue-year-marker'),
        ),
      if (hasThaiTueNamNhe)
        Opacity(
          opacity: 0.4,
          child: Icon(
            Icons.warning_amber_rounded,
            size: 10,
            color: colors.sundayColor,
            key: const ValueKey('thai-tue-year-marker-nhe'),
          ),
        ),
      if (hasThaiTueThang)
        Icon(
          Icons.warning_amber_rounded,
          size: 10,
          color: colors.sundayColor,
          key: const ValueKey('thai-tue-month-marker'),
        ),
      if (hasThaiTueNgay)
        Icon(
          Icons.warning_amber_rounded,
          size: 10,
          color: colors.sundayColor,
          key: const ValueKey('thai-tue-day-marker'),
        ),
    ];

    if (markers.isNotEmpty) {
      content = Stack(
        alignment: Alignment.topCenter,
        children: [
          content,
          Positioned(
            top: 0,
            child: Row(mainAxisSize: MainAxisSize.min, children: markers),
          ),
        ],
      );
    }

    return Container(
      key: ValueKey('day-frame-${date.year}-${date.month}-${date.day}'),
      decoration: BoxDecoration(
        border: isSelected ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : null,
      ),
      child: InkWell(
        key: ValueKey('day-${date.year}-${date.month}-${date.day}'),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Giờ bắt đầu (giờ dân sự 0-23) của 12 khối 2 tiếng theo Chi, thứ tự khớp
/// index của [chiNames] (Tý=0 ... Hợi=11): Tý 23h-1h, Sửu 1h-3h, Dần 3h-5h...
const List<int> _chiHourStartHours = [23, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21];

/// Bottom sheet chi tiết 1 ngày: ngày dương/âm, các Can Chi liên quan, Nạp
/// Âm năm, Can Chi 12 khung giờ, và mục "Khác" khi ngày đó rơi vào giai đoạn
/// 2 miền dùng múi giờ khác nhau (xem [vnHasRegionalDivergence]).
class _DayDetailSheet extends StatelessWidget {
  final DateTime date;

  const _DayDetailSheet({required this.date});

  @override
  Widget build(BuildContext context) {
    final lunar = solarToLunar(date.day, date.month, date.year);
    final (yearCanIndex, yearChiIndex) = yearCanChiIndex(lunar.year);
    final dayCanIndex = dayCanChiIndex(date.day, date.month, date.year).$1;
    final hasDivergence = vnHasRegionalDivergence(year: date.year, month: date.month, day: date.day);
    final weekdayName = _weekdayFullNames[date.weekday - 1];
    final leapSuffix = lunar.isLeapMonth ? ' (nhuận)' : '';
    final settings = context.watch<AppSettings>();
    final enabledProfiles = context.watch<ProfileStore>().profiles.where((p) => p.enabled);

    final thaiTueYear = thaiTueLunarYear(lunar, settings.thaiTueYearBoundary);
    final thaiTueNam = _profilesThaiTueNam(enabledProfiles, thaiTueYear);
    final monthChiIndex = monthCanChiIndex(lunar.month, yearCanIndex).$2;
    final thaiTueThangProfiles = _profilesXungKhacChi(enabledProfiles, monthChiIndex);
    final thaiTueNgayProfiles = _profilesXungKhacChi(
      enabledProfiles,
      dayCanChiIndex(date.day, date.month, date.year).$2,
    );
    final thaiTueGioEntries = <(int startHour, int endHour, String chiName, List<Profile> profiles)>[];
    if (settings.showThaiTueGio) {
      for (var i = 0; i < 12; i++) {
        final startHour = _chiHourStartHours[i];
        final endHour = (startHour + 2) % 24;
        final hourChiIndex = hourCanChiIndex(startHour, dayCanIndex).$2;
        final matched = _profilesXungKhacChi(enabledProfiles, hourChiIndex);
        if (matched.isNotEmpty) {
          thaiTueGioEntries.add((startHour, endHour, chiNames[i], matched));
        }
      }
    }
    final namNangShown = settings.showThaiTueNam && thaiTueNam.phamNang.isNotEmpty;
    final namNheShown = settings.showThaiTueNam && thaiTueNam.phamNhe.isNotEmpty;
    final thangShown = settings.showThaiTueThang && thaiTueThangProfiles.isNotEmpty;
    final ngayShown = settings.showThaiTueNgay && thaiTueNgayProfiles.isNotEmpty;
    final hasAnyThaiTue = namNangShown || namNheShown || thangShown || ngayShown || thaiTueGioEntries.isNotEmpty;
    final notesForDay = context.watch<NoteStore>().notesOn(date);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$weekdayName, ${date.day}/${date.month}/${date.year}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Âm lịch: ${lunar.day}/${lunar.month}/${lunar.year}$leapSuffix',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Divider(height: 24),
            _InfoRow(label: 'Can Chi năm', value: yearCanChi(lunar.year)),
            _InfoRow(label: 'Can Chi tháng', value: monthCanChi(lunar.month, yearCanIndex)),
            _InfoRow(label: 'Can Chi ngày', value: dayCanChi(date.day, date.month, date.year)),
            _InfoRow(label: 'Nạp âm năm', value: napAmName(yearCanIndex, yearChiIndex)),
            if (hasDivergence) ...[
              const Divider(height: 24),
              Text(
                'Khác (Miền Nam giai đoạn này dùng múi giờ khác)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Builder(
                builder: (context) {
                  final lunarNam = solarToLunar(date.day, date.month, date.year, region: VnRegion.nam);
                  final leapNamSuffix = lunarNam.isLeapMonth ? ' (nhuận)' : '';
                  return Text(
                    'Âm lịch (Miền Nam): ${lunarNam.day}/${lunarNam.month}/${lunarNam.year}$leapNamSuffix',
                  );
                },
              ),
            ],
            const Divider(height: 24),
            Text(
              'Can Chi giờ',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 4.2,
              children: List.generate(12, (i) {
                final startHour = _chiHourStartHours[i];
                final endHour = (startHour + 2) % 24;
                final canChi = hourCanChi(startHour, dayCanIndex);
                return Text(
                  '${chiNames[i]} (${startHour}h-${endHour}h): $canChi',
                  style: Theme.of(context).textTheme.bodySmall,
                );
              }),
            ),
            if (hasAnyThaiTue) ...[
              const Divider(height: 24),
              Text(
                'Thái Tuế',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              if (namNangShown)
                for (final profile in thaiTueNam.phamNang) Text('Thái Tuế (năm): ${profile.name}'),
              if (namNheShown)
                for (final profile in thaiTueNam.phamNhe) Text('Thái Tuế (năm, nhẹ): ${profile.name}'),
              if (thangShown)
                for (final profile in thaiTueThangProfiles) Text('Thái Tuế (tháng): ${profile.name}'),
              if (ngayShown)
                for (final profile in thaiTueNgayProfiles) Text('Thái Tuế (ngày): ${profile.name}'),
              for (final entry in thaiTueGioEntries)
                for (final profile in entry.$4)
                  Text(
                    'Thái Tuế giờ ${entry.$3} (${entry.$1}h-${entry.$2}h): ${profile.name}',
                  ),
            ],
            const Divider(height: 24),
            Text(
              'Ghi chú',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            for (final note in notesForDay)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(note.content)),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      tooltip: 'Sửa ghi chú',
                      onPressed: () => showNoteFormDialog(
                        context: context,
                        initialDate: date,
                        existing: note,
                        onSubmit: (updated) => context.read<NoteStore>().updateNote(updated),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      tooltip: 'Xóa ghi chú',
                      onPressed: () => _confirmDeleteNote(context, note),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              onPressed: () => showNoteFormDialog(
                context: context,
                initialDate: date,
                onSubmit: (note) => context.read<NoteStore>().addNote(note),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Thêm ghi chú'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Xác nhận trước khi xóa hẳn 1 ghi chú (khác lưu trữ — không phục hồi
/// được), dùng chung cho nút xóa trong popup chi tiết ngày.
Future<void> _confirmDeleteNote(BuildContext context, Note note) async {
  final store = context.read<NoteStore>();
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text('$label: $value'),
    );
  }
}
