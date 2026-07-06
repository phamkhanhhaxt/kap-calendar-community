import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'features/about/about_screen.dart';
import 'features/date_lookup/date_lookup_screen.dart';
import 'features/month_grid/month_grid_screen.dart';
import 'features/notes/notes_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_screen.dart';
import 'settings/app_settings.dart';
import 'settings/note_store.dart';
import 'settings/profile_store.dart';
import 'theme/app_theme.dart';

class LunarCalendarApp extends StatelessWidget {
  const LunarCalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettings()),
        // `load()` chạy nền (fire-and-forget): UI hiện danh sách rỗng trong
        // khoảnh khắc ngắn lúc mở app rồi tự cập nhật qua notifyListeners()
        // khi đọc xong shared_preferences — không cần splash/loading riêng.
        ChangeNotifierProvider(create: (_) => ProfileStore()..load()),
        ChangeNotifierProvider(create: (_) => NoteStore()..load()),
      ],
      child: MaterialApp(
        title: 'KAP Lịch',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('vi', 'VN')],
        locale: const Locale('vi', 'VN'),
        theme: buildLightTheme(),
        darkTheme: buildDarkTheme(),
        home: const HomeShell(),
      ),
    );
  }
}

/// Điều hướng chính bằng bottom navigation — đơn giản, đủ dùng cho 6 màn
/// hiện tại, không cần thêm package định tuyến (go_router...) cho app thử
/// nghiệm này.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _screens = [
    MonthGridScreen(),
    NotesScreen(),
    DateLookupScreen(),
    ProfileScreen(),
    SettingsScreen(),
    AboutScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_month), label: 'Lịch'),
          NavigationDestination(icon: Icon(Icons.sticky_note_2_outlined), label: 'Ghi chú'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Tra cứu'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Hồ sơ'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Cài đặt'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'Giới thiệu'),
        ],
      ),
    );
  }
}
