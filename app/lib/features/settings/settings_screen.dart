import 'package:flutter/material.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:provider/provider.dart';

import '../../settings/app_settings.dart';

/// Màn hình "Cài đặt" — các tùy chọn hiển thị cho toàn app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Hiện Can Chi ngày trên lưới lịch'),
            subtitle: const Text(
              'Hiện thêm Can Chi ngày ngay trên mỗi ô của màn Lịch, không cần bấm vào xem chi tiết.',
            ),
            value: settings.showCanChiOnGrid,
            onChanged: (value) => context.read<AppSettings>().setShowCanChiOnGrid(value),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Đánh dấu Thái Tuế trên lịch', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SwitchListTile(
            title: const Text('Thái Tuế năm'),
            value: settings.showThaiTueNam,
            onChanged: (value) => context.read<AppSettings>().setShowThaiTueNam(value),
          ),
          SwitchListTile(
            title: const Text('Thái Tuế tháng'),
            value: settings.showThaiTueThang,
            onChanged: (value) => context.read<AppSettings>().setShowThaiTueThang(value),
          ),
          SwitchListTile(
            title: const Text('Thái Tuế ngày'),
            value: settings.showThaiTueNgay,
            onChanged: (value) => context.read<AppSettings>().setShowThaiTueNgay(value),
          ),
          SwitchListTile(
            title: const Text('Thái Tuế giờ'),
            value: settings.showThaiTueGio,
            onChanged: (value) => context.read<AppSettings>().setShowThaiTueGio(value),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Ghi chú', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          SwitchListTile(
            title: const Text('Hiện ghi chú trên lịch'),
            subtitle: const Text('Hiện nội dung ghi chú ngay trên mỗi ô của màn Lịch.'),
            value: settings.showNotesOnGrid,
            onChanged: (value) => context.read<AppSettings>().setShowNotesOnGrid(value),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Thời điểm đổi năm Thái Tuế', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          RadioGroup<ThaiTueYearBoundary>(
            groupValue: settings.thaiTueYearBoundary,
            onChanged: (value) => context.read<AppSettings>().setThaiTueYearBoundary(value!),
            child: Column(
              children: const [
                RadioListTile<ThaiTueYearBoundary>(
                  title: Text('Từ mùng 1 tháng Giêng đến hết năm'),
                  subtitle: Text('Cách tính mặc định — theo đúng năm âm lịch thông thường.'),
                  value: ThaiTueYearBoundary.tuMungMotThangGieng,
                ),
                RadioListTile<ThaiTueYearBoundary>(
                  title: Text('Từ tháng 11 (âm) năm trước đến hết tháng 10 (âm) năm hiện tại'),
                  value: ThaiTueYearBoundary.tuThang11NamTruoc,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
