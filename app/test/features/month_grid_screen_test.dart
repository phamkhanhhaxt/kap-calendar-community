import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/features/month_grid/month_grid_screen.dart';
import 'package:lunar_calendar_app/models/note.dart';
import 'package:lunar_calendar_app/models/profile.dart';
import 'package:lunar_calendar_app/settings/app_settings.dart';
import 'package:lunar_calendar_app/settings/note_store.dart';
import 'package:lunar_calendar_app/settings/profile_store.dart';

/// Bọc widget cần test trong `ChangeNotifierProvider<AppSettings>`,
/// `ChangeNotifierProvider<ProfileStore>` và `ChangeNotifierProvider<NoteStore>`
/// — bắt buộc từ khi `_DayCell`/`_DayDetailSheet` đọc cả 3 qua `context.watch`,
/// nếu không sẽ ném `ProviderNotFoundException`.
Widget _wrapWithSettings(
  Widget child, {
  AppSettings? settings,
  ProfileStore? profileStore,
  NoteStore? noteStore,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppSettings>.value(value: settings ?? AppSettings()),
      ChangeNotifierProvider<ProfileStore>.value(value: profileStore ?? ProfileStore()),
      ChangeNotifierProvider<NoteStore>.value(value: noteStore ?? NoteStore()),
    ],
    child: child,
  );
}

/// Mô phỏng "chạm để chọn rồi chạm lại để mở chi tiết" — nhấn 1 lần vào ô
/// (chọn), rồi nhấn lại đúng ô đó (mở bottom sheet). Không phải double-tap
/// gesture của Flutter — chỉ là 2 lần `tap` liên tiếp, không giới hạn thời
/// gian (xem `_MonthGridScreenState._handleDayTap`).
Future<void> _tapTwiceToOpen(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.tap(finder);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Lưới lịch tháng 5/2020 hiển thị đúng, bottom sheet ngày 23/5 hiện đúng '
    'thông tin âm lịch/Can Chi (23/5/2020 = mùng 1 tháng 4 nhuận)',
    (WidgetTester tester) async {
      final initialDate = DateTime(2020, 5, 1);

      await tester.pumpWidget(
        _wrapWithSettings(MaterialApp(home: MonthGridScreen(initialDate: initialDate))),
      );
      await tester.pumpAndSettle();

      // Header tháng/năm hiển thị đúng tháng ban đầu được truyền vào.
      expect(find.text('Tháng 5, 2020'), findsOneWidget);

      // Lưới có đủ 42 ô: 4 ngày đệm cuối tháng 4 (27-30/4, vì 1/5/2020 là
      // Thứ Sáu) + 31 ngày tháng 5 + 7 ngày đệm đầu tháng 6 (1-7/6).
      expect(find.byKey(const ValueKey('day-2020-4-27')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-4-30')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-5-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-5-23')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-5-31')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-6-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('day-2020-6-7')), findsOneWidget);

      // Xác nhận trước bằng chính engine: 23/5/2020 = mùng 1 tháng 4 nhuận
      // (đây là mốc nhuận đã được kiểm chứng trong test của lunar_engine).
      final lunar = solarToLunar(23, 5, 2020);
      expect(lunar.day, 1);
      expect(lunar.month, 4);
      expect(lunar.isLeapMonth, isTrue);

      // Bấm vào ô 23/5/2020 để mở bottom sheet chi tiết.
      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();

      // Ngày âm lịch hiện đúng "1/4/2020" kèm "(nhuận)".
      expect(find.textContaining('1/4/2020'), findsOneWidget);
      expect(find.textContaining('nhuận'), findsWidgets);

      // Các dòng Can Chi / Nạp Âm khớp với giá trị tính trực tiếp từ engine.
      final yearCanIndex = yearCanChiIndex(lunar.year).$1;
      final yearChiIndex = yearCanChiIndex(lunar.year).$2;
      expect(find.textContaining('Can Chi năm: ${yearCanChi(lunar.year)}'), findsOneWidget);
      expect(
        find.textContaining('Can Chi tháng: ${monthCanChi(lunar.month, yearCanIndex)}'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Can Chi ngày: ${dayCanChi(23, 5, 2020)}'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Nạp âm năm: ${napAmName(yearCanIndex, yearChiIndex)}'),
        findsOneWidget,
      );

      // 23/5/2020 nằm sau mốc thống nhất múi giờ 13/6/1975 nên 2 miền không
      // còn khác biệt -> không hiện mục "Khác".
      expect(vnHasRegionalDivergence(year: 2020, month: 5, day: 23), isFalse);
      expect(find.textContaining('Khác'), findsNothing);

      // Can Chi giờ: đủ 12 khối, đối chiếu trực tiếp với engine cho 2 khối
      // tiêu biểu (Tý và Ngọ).
      final dayCanIndex = dayCanChiIndex(23, 5, 2020).$1;
      for (final chiName in chiNames) {
        expect(find.textContaining('$chiName ('), findsOneWidget);
      }
      expect(
        find.textContaining('Tý (23h-1h): ${hourCanChi(23, dayCanIndex)}'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Ngọ (11h-13h): ${hourCanChi(11, dayCanIndex)}'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Ngày rơi vào giai đoạn 2 miền khác múi giờ thì hiện mục "Khác" trong '
    'bottom sheet',
    (WidgetTester tester) async {
      // Tháng 8/1970 nằm trong giai đoạn Miền Nam dùng UTC+8 trong khi
      // Miền Bắc đã dùng UTC+7 từ 1968 -> có phân kỳ vùng miền.
      final initialDate = DateTime(1970, 8, 1);
      expect(vnHasRegionalDivergence(year: 1970, month: 8, day: 15), isTrue);

      await tester.pumpWidget(
        _wrapWithSettings(MaterialApp(home: MonthGridScreen(initialDate: initialDate))),
      );
      await tester.pumpAndSettle();

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-1970-8-15')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Khác'), findsOneWidget);

      final lunarNam = solarToLunar(15, 8, 1970, region: VnRegion.nam);
      final leapSuffix = lunarNam.isLeapMonth ? ' (nhuận)' : '';
      expect(
        find.textContaining(
          'Âm lịch (Miền Nam): ${lunarNam.day}/${lunarNam.month}/${lunarNam.year}$leapSuffix',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Bật "hiện Can Chi trên lưới" thì ô lịch hiện thêm Can Chi ngày', (
    WidgetTester tester,
  ) async {
    final settings = AppSettings();
    final initialDate = DateTime(2020, 5, 1);

    await tester.pumpWidget(
      _wrapWithSettings(
        MaterialApp(home: MonthGridScreen(initialDate: initialDate)),
        settings: settings,
      ),
    );
    await tester.pumpAndSettle();

    final expectedCanChi = dayCanChi(23, 5, 2020);

    // Mặc định tắt -> không hiện Can Chi trên ô.
    expect(find.text(expectedCanChi), findsNothing);

    settings.setShowCanChiOnGrid(true);
    await tester.pumpAndSettle();

    expect(find.text(expectedCanChi), findsOneWidget);

    settings.setShowCanChiOnGrid(false);
    await tester.pumpAndSettle();

    expect(find.text(expectedCanChi), findsNothing);
  });

  testWidgets('Vuốt trái/phải đổi tháng, khớp với kết quả bấm nút mũi tên', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithSettings(
        MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tháng 5, 2020'), findsOneWidget);

    // Vuốt sang trái (dx âm) -> tháng sau. Dùng fling (có vận tốc) để chắc
    // chắn vượt ngưỡng đổi trang của PageView, tránh flaky vì quãng kéo
    // không đủ so với chiều rộng khung test.
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 6, 2020'), findsOneWidget);
    expect(find.byKey(const ValueKey('day-2020-6-15')), findsOneWidget);

    // Vuốt sang phải (dx dương) x2 -> lùi lại tháng 4.
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Tháng 4, 2020'), findsOneWidget);

    // Bấm nút "Tháng sau" phải cho đúng kết quả như vuốt tay.
    await tester.tap(find.byTooltip('Tháng sau'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 5, 2020'), findsOneWidget);
  });

  testWidgets('Nút "Chọn ngày" mở date picker và nhảy đến đúng tháng', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithSettings(
        MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Chọn ngày'));
    await tester.pumpAndSettle();

    // Dialog chọn ngày tự viết (`showVnDatePicker`) hỗ trợ chế độ nhập tay
    // qua icon bàn phím — dễ điều khiển trong test hơn là bấm đúng ô ngày
    // trên lưới calendar picker. Định dạng luôn là ngày/tháng/năm (Việt
    // Nam), không phụ thuộc locale, và không cần gõ dấu `/`.
    await tester.tap(find.byIcon(Icons.keyboard));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('vn-date-picker-text-field')), '01032087');
    await tester.pump();
    await tester.tap(find.text('Chọn'));
    await tester.pumpAndSettle();

    expect(find.text('Tháng 3, 2087'), findsOneWidget);
    // Sau khi nhảy đến, bottom sheet chi tiết ngày 1/3/2087 mở luôn.
    expect(find.textContaining('1/3/2087'), findsOneWidget);
  });

  testWidgets(
    'Nhấn 1 lần vào ô chỉ chọn (hiện khung vuông), chưa mở chi tiết; nhấn '
    'lại đúng ô đang chọn mới mở bottom sheet',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
        ),
      );
      await tester.pumpAndSettle();

      BoxDecoration frameDecoration(String key) =>
          tester.widget<Container>(find.byKey(ValueKey(key))).decoration as BoxDecoration;

      expect(frameDecoration('day-frame-2020-5-23').border, isNull);
      expect(frameDecoration('day-frame-2020-5-10').border, isNull);

      // Nhấn 1 lần: chỉ chọn, hiện khung vuông, chưa mở bottom sheet.
      await tester.tap(find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pump();
      expect(frameDecoration('day-frame-2020-5-23').border, isNotNull);
      expect(find.textContaining('Can Chi năm'), findsNothing);

      // Nhấn 1 lần vào ô khác: khung chuyển sang ô mới, ô cũ hết khung, vẫn
      // chưa mở gì.
      await tester.tap(find.byKey(const ValueKey('day-2020-5-10')));
      await tester.pump();
      expect(frameDecoration('day-frame-2020-5-23').border, isNull);
      expect(frameDecoration('day-frame-2020-5-10').border, isNotNull);
      expect(find.textContaining('Can Chi năm'), findsNothing);

      // Nhấn lại đúng ô đang được chọn (2020-5-10): mở bottom sheet.
      await tester.tap(find.byKey(const ValueKey('day-2020-5-10')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Can Chi năm'), findsOneWidget);
    },
  );

  testWidgets(
    'Hồ sơ bật, sinh năm Ngọ (1990): năm Tý (2020, cùng nhóm Tứ Bại) hiện '
    'đánh dấu Thái Tuế (nặng); tắt hồ sơ thì hết hiện',
    (WidgetTester tester) async {
      final profileStore = ProfileStore();
      await profileStore.addProfile(
        const Profile(id: '1', name: 'Bé An', birthYear: 1990, gender: Gender.nam, enabled: true),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      // Đối chiếu trước bằng engine: 1990 (Ngọ) và 2020 (Tý) cùng nhóm Tứ
      // Bại (Đào Hoa) -> tứ hành xung -> phạm Thái Tuế (nặng).
      expect(
        isTuHanhXung(yearCanChiIndex(2020).$2, yearCanChiIndex(1990).$2),
        isTrue,
      );

      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsWidgets);
      expect(find.byKey(const ValueKey('thai-tue-year-marker-nhe')), findsNothing);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(find.text('Thái Tuế (năm): Bé An'), findsOneWidget);

      Navigator.of(tester.element(find.text('Thái Tuế (năm): Bé An'))).pop();
      await tester.pumpAndSettle();

      await profileStore.toggleEnabled('1');
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsNothing);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Thái Tuế'), findsNothing);
    },
  );

  testWidgets(
    'Hồ sơ sinh năm Tỵ (1989), xem năm Ngọ (2002, Chi năm ngay trước Ngọ) -> '
    'phạm Thái Tuế mức NHẸ (icon nhạt, không phải icon đậm)',
    (WidgetTester tester) async {
      // Đối chiếu trước bằng engine: Tỵ(5) không cùng nhóm tứ hành xung với
      // Ngọ(6) (không phạm nặng), nhưng Tỵ = Ngọ - 1 (phạm nhẹ).
      expect(isTuHanhXung(yearCanChiIndex(2002).$2, yearCanChiIndex(1989).$2), isFalse);
      expect(thaiTueNamMuc(yearCanChiIndex(2002).$2, yearCanChiIndex(1989).$2), ThaiTueNamMuc.phamNhe);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        const Profile(id: '1', name: 'Ông Tỵ', birthYear: 1989, gender: Gender.nam, enabled: true),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2002, 5, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      expect(solarToLunar(15, 5, 2002).year, 2002);
      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsNothing);
      expect(find.byKey(const ValueKey('thai-tue-year-marker-nhe')), findsWidgets);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2002-5-15')));
      await tester.pumpAndSettle();
      expect(find.text('Thái Tuế (năm, nhẹ): Ông Tỵ'), findsOneWidget);
      expect(find.text('Thái Tuế (năm): Ông Tỵ'), findsNothing);
    },
  );

  testWidgets(
    'Thái Tuế THÁNG: hồ sơ sinh năm Dần (1986) phạm ở tháng âm có Chi Tỵ '
    '(23/5/2020 = tháng 4 nhuận, cùng nhóm Tứ Sinh với Dần)',
    (WidgetTester tester) async {
      final lunar = solarToLunar(23, 5, 2020);
      final yearCanIndex = yearCanChiIndex(lunar.year).$1;
      final monthChiIndex = monthCanChiIndex(lunar.month, yearCanIndex).$2;
      expect(isTuHanhXung(monthChiIndex, yearCanChiIndex(1986).$2), isTrue);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        const Profile(id: '1', name: 'Cô Dần', birthYear: 1986, gender: Gender.nu, enabled: true),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-month-marker')), findsWidgets);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(find.text('Thái Tuế (tháng): Cô Dần'), findsOneWidget);
    },
  );

  testWidgets(
    'Thái Tuế NGÀY: hồ sơ có Chi năm sinh xung với Chi ngày 23/5/2020',
    (WidgetTester tester) async {
      final dayChiIndex = dayCanChiIndex(23, 5, 2020).$2;
      final birthYear = _findBirthYearXungWithChi(dayChiIndex);
      expect(isTuHanhXung(dayChiIndex, yearCanChiIndex(birthYear).$2), isTrue);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        Profile(id: '1', name: 'Người Ngày', birthYear: birthYear, gender: Gender.nam, enabled: true),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      // Chi ngày lặp lại mỗi 12 ngày -> nhiều ô trong lưới cùng phạm, không
      // chỉ riêng ngày 23/5.
      expect(find.byKey(const ValueKey('thai-tue-day-marker')), findsWidgets);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(find.text('Thái Tuế (ngày): Người Ngày'), findsOneWidget);
    },
  );

  testWidgets(
    'Thái Tuế GIỜ: hồ sơ chỉ xung ở 1 khối giờ cụ thể (không xung năm/tháng/'
    'ngày) hiện dòng riêng trong bottom sheet, không có icon trên ô lịch',
    (WidgetTester tester) async {
      final lunar = solarToLunar(23, 5, 2020);
      final yearChiIndex = yearCanChiIndex(lunar.year).$2;
      final monthChiIndex = monthCanChiIndex(lunar.month, yearCanChiIndex(lunar.year).$1).$2;
      final dayChiIndex = dayCanChiIndex(23, 5, 2020).$2;

      // Tìm 1 Chi giờ (0-11, khớp thứ tự block trong bottom sheet) + 1 năm
      // sinh sao cho: xung với Chi giờ đó, nhưng KHÔNG xung với Chi năm/
      // tháng/ngày của 23/5/2020 — đảm bảo phép thử chỉ kích hoạt đúng mức
      // GIỜ, không lẫn qua 3 mức kia (tránh giả định thủ công dễ sai vì các
      // Chi lặp lại theo chu kỳ 12).
      int? chosenHourChiIndex;
      int? birthYear;
      for (var hourChi = 0; hourChi < 12 && birthYear == null; hourChi++) {
        if (hourChi == yearChiIndex || hourChi == monthChiIndex || hourChi == dayChiIndex) continue;
        for (var y = 1950; y < 1962; y++) {
          final birthChi = yearCanChiIndex(y).$2;
          if (isTuHanhXung(hourChi, birthChi) &&
              !isTuHanhXung(yearChiIndex, birthChi) &&
              !isTuHanhXung(monthChiIndex, birthChi) &&
              !isTuHanhXung(dayChiIndex, birthChi)) {
            chosenHourChiIndex = hourChi;
            birthYear = y;
            break;
          }
        }
      }
      expect(birthYear, isNotNull, reason: 'Không tìm được tổ hợp Chi giờ/năm sinh phù hợp để test độc lập');

      // Chi block giờ i luôn bắt đầu ở giờ (2*i - 1) mod 24 (Tý=23h, Sửu=1h,
      // Dần=3h... khớp `_chiHourStartHours` trong màn hình).
      final startHour = (2 * chosenHourChiIndex! - 1) % 24;
      final endHour = (startHour + 2) % 24;
      final chiName = chiNames[chosenHourChiIndex];

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        Profile(id: '1', name: 'Người Giờ', birthYear: birthYear!, gender: Gender.nam, enabled: true),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      // Không có khái niệm "giờ" ở mức ô lịch -> không có icon riêng. Chi
      // năm/tháng không đổi trong cả lưới tháng này nên đảm bảo không hồ sơ
      // nào xung -> không ô nào hiện marker năm/tháng. Chi NGÀY thì đổi theo
      // từng ô (chu kỳ 12 ngày) nên chỉ kiểm tra riêng ô 23/5 không xung
      // ngày, không kiểm tra cả lưới (các ô khác có thể tình cờ trùng nhóm).
      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsNothing);
      expect(find.byKey(const ValueKey('thai-tue-month-marker')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('day-2020-5-23')),
          matching: find.byKey(const ValueKey('thai-tue-day-marker')),
        ),
        findsNothing,
      );

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Thái Tuế giờ $chiName (${startHour}h-${endHour}h): Người Giờ'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Tắt riêng cờ showThaiTueThang: chỉ đánh dấu tháng biến mất, năm/ngày '
    'vẫn còn (các cờ độc lập nhau)',
    (WidgetTester tester) async {
      final lunar = solarToLunar(23, 5, 2020);
      final yearCanIndex = yearCanChiIndex(lunar.year).$1;
      final monthChiIndex = monthCanChiIndex(lunar.month, yearCanIndex).$2;
      final dayChiIndex = dayCanChiIndex(23, 5, 2020).$2;
      final monthBirthYear = _findBirthYearXungWithChi(monthChiIndex);
      final dayBirthYear = _findBirthYearXungWithChi(dayChiIndex);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        const Profile(id: '1', name: 'Người Năm', birthYear: 1990, gender: Gender.nam, enabled: true),
      );
      await profileStore.addProfile(
        Profile(id: '2', name: 'Người Tháng', birthYear: monthBirthYear, gender: Gender.nam, enabled: true),
      );
      await profileStore.addProfile(
        Profile(id: '3', name: 'Người Ngày', birthYear: dayBirthYear, gender: Gender.nam, enabled: true),
      );

      final settings = AppSettings();
      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          settings: settings,
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsWidgets);
      expect(find.byKey(const ValueKey('thai-tue-month-marker')), findsWidgets);
      expect(find.byKey(const ValueKey('thai-tue-day-marker')), findsWidgets);

      settings.setShowThaiTueThang(false);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-month-marker')), findsNothing);
      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsWidgets);
      expect(find.byKey(const ValueKey('thai-tue-day-marker')), findsWidgets);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Thái Tuế (tháng)'), findsNothing);
      expect(find.text('Thái Tuế (năm): Người Năm'), findsOneWidget);
      expect(find.text('Thái Tuế (ngày): Người Ngày'), findsOneWidget);
    },
  );

  testWidgets(
    'Đổi "Thời điểm đổi năm Thái Tuế": ngày 20/1/2021 (âm lịch 8/12/2020, '
    'tháng Chạp) — mặc định (mùng 1 Tết) chưa tính là năm 2021 nên chưa phạm '
    'Thái Tuế; đổi sang "từ tháng 11 năm trước" thì tính là năm 2021 và phạm',
    (WidgetTester tester) async {
      // Đối chiếu trước bằng engine: 20/1/2021 -> âm lịch 8/12/2020 (đã xác
      // nhận qua solarToLunar), tức lunar.month=12, lunar.year=2020.
      final lunar = solarToLunar(20, 1, 2021);
      expect(lunar.month, 12);
      expect(lunar.year, 2020);

      // Chi năm 2020 = Tý(0, nhóm Tứ Bại), Chi năm 2021 = Sửu(1, nhóm Tứ
      // Mộ) — 2 nhóm khác nhau nên hồ sơ dưới đây chỉ xung với 1 trong 2.
      final birthYear = _findBirthYearXungWithChi(yearCanChiIndex(2021).$2);
      expect(isTuHanhXung(yearCanChiIndex(2021).$2, yearCanChiIndex(birthYear).$2), isTrue);
      expect(isTuHanhXung(yearCanChiIndex(2020).$2, yearCanChiIndex(birthYear).$2), isFalse);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        Profile(id: '1', name: 'Người Sửu', birthYear: birthYear, gender: Gender.nam, enabled: true),
      );
      final settings = AppSettings();

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2021, 1, 1))),
          settings: settings,
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      // Mặc định: tuMungMotThangGieng -> năm Thái Tuế vẫn là 2020 -> chưa phạm.
      expect(settings.thaiTueYearBoundary, ThaiTueYearBoundary.tuMungMotThangGieng);
      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsNothing);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2021-1-20')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Thái Tuế (năm)'), findsNothing);
      Navigator.of(tester.element(find.text('Can Chi giờ'))).pop();
      await tester.pumpAndSettle();

      // Đổi sang tuThang11NamTruoc -> năm Thái Tuế thành 2021 -> phạm.
      settings.setThaiTueYearBoundary(ThaiTueYearBoundary.tuThang11NamTruoc);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsWidgets);

      await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2021-1-20')));
      await tester.pumpAndSettle();
      expect(find.text('Thái Tuế (năm): Người Sửu'), findsOneWidget);
    },
  );

  testWidgets(
    'Hồ sơ biết đủ ngày sinh 20/1/2021 (âm lịch 8/12/2020) -> Thái Tuế tính '
    'theo năm ÂM LỊCH sinh (2020), khác với năm dương lịch ghi trên hồ sơ '
    '(2021)',
    (WidgetTester tester) async {
      final lunar = solarToLunar(20, 1, 2021);
      expect(lunar.year, 2020);

      // Tìm 1 năm để xem lịch mà Chi của nó xung với Chi năm ÂM LỊCH sinh
      // (2020) nhưng KHÔNG xung với Chi năm DƯƠNG LỊCH ghi trên hồ sơ
      // (2021) — nếu code lỡ dùng nhầm birthYear thay vì birthLunarYear,
      // test này sẽ không thấy marker và thất bại.
      final viewedYear = _findBirthYearXungWithChi(yearCanChiIndex(2020).$2);
      expect(isTuHanhXung(yearCanChiIndex(viewedYear).$2, yearCanChiIndex(2020).$2), isTrue);
      expect(isTuHanhXung(yearCanChiIndex(viewedYear).$2, yearCanChiIndex(2021).$2), isFalse);

      final profileStore = ProfileStore();
      await profileStore.addProfile(
        Profile(
          id: '1',
          name: 'Người Đầu Năm',
          birthYear: 2021,
          birthMonth: 1,
          birthDay: 20,
          gender: Gender.nam,
          enabled: true,
        ),
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(viewedYear, 7, 1))),
          profileStore: profileStore,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('thai-tue-year-marker')), findsWidgets);
    },
  );

  testWidgets(
    'Ô lịch hiện vài chữ ghi chú khi có ghi chú khớp ngày (kể cả lần lặp lại '
    'không phải ngày bắt đầu); ẩn khi tắt cờ "Hiện ghi chú trên lịch"',
    (WidgetTester tester) async {
      final noteStore = NoteStore();
      await noteStore.addNote(
        Note(
          id: '1',
          content: 'Đóng tiền điện nước hàng tháng',
          startDate: DateTime(2020, 3, 23),
          repeatUnit: NoteRepeatUnit.month,
          repeatInterval: 1,
          archived: false,
        ),
      );
      final settings = AppSettings();

      await tester.pumpWidget(
        _wrapWithSettings(
          MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
          settings: settings,
          noteStore: noteStore,
        ),
      );
      await tester.pumpAndSettle();

      // 23/5/2020 khớp lần lặp lại tháng 5 (không phải ngày bắt đầu 23/3).
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('day-frame-2020-5-23')),
          matching: find.byKey(const ValueKey('day-note-preview')),
        ),
        findsOneWidget,
      );

      settings.setShowNotesOnGrid(false);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('day-note-preview')), findsNothing);
    },
  );

  testWidgets('Popup chi tiết ngày: thêm/sửa/xóa ghi chú ngay trong bottom sheet', (
    WidgetTester tester,
  ) async {
    final noteStore = NoteStore();
    await tester.pumpWidget(
      _wrapWithSettings(
        MaterialApp(home: MonthGridScreen(initialDate: DateTime(2020, 5, 1))),
        noteStore: noteStore,
      ),
    );
    await tester.pumpAndSettle();

    await _tapTwiceToOpen(tester, find.byKey(const ValueKey('day-2020-5-23')));
    await tester.pumpAndSettle();

    // Dùng `ensureVisible` (không phải `scrollUntilVisible`) vì màn có 2
    // Scrollable cùng lúc (PageView vuốt tháng của MonthGridScreen +
    // SingleChildScrollView của bottom sheet, cộng GridView "Can Chi giờ"
    // lồng bên trong) — `scrollUntilVisible` đòi tìm đúng 1 Scrollable nên
    // sẽ ném lỗi "Too many elements"; `ensureVisible` tự cuộn đúng ancestor
    // cần thiết mà không cần chỉ định.
    final themGhiChu = find.text('Thêm ghi chú');
    await tester.ensureVisible(themGhiChu);
    await tester.pumpAndSettle();
    await tester.tap(themGhiChu);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nội dung'), 'Ghi chú test');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    // Nội dung hiện ở 2 nơi: preview trên ô lịch (mặc định showNotesOnGrid
    // bật) và trong danh sách của bottom sheet.
    expect(find.text('Ghi chú test'), findsNWidgets(2));
    expect(noteStore.notes.single.startDate, DateTime(2020, 5, 23));

    final editIcon = find.byIcon(Icons.edit_outlined);
    await tester.ensureVisible(editIcon);
    await tester.pumpAndSettle();
    await tester.tap(editIcon);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Ghi chú test'), 'Đã sửa');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Đã sửa'), findsNWidgets(2));

    final deleteIcon = find.byIcon(Icons.delete_outline);
    await tester.ensureVisible(deleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Đã sửa'), findsNothing);
    expect(noteStore.notes, isEmpty);
  });
}

/// Tìm 1 năm sinh (trong khoảng thử 12 năm liên tiếp, đủ 1 chu kỳ Chi) có
/// Chi "tứ hành xung" với [targetChiIndex] — dùng để dựng test không phụ
/// thuộc việc nhẩm tay bảng Can Chi.
int _findBirthYearXungWithChi(int targetChiIndex) {
  for (var y = 1950; y < 1950 + 12; y++) {
    if (isTuHanhXung(targetChiIndex, yearCanChiIndex(y).$2)) return y;
  }
  throw StateError('Không tìm được năm sinh xung khắc với Chi $targetChiIndex');
}
