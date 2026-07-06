import 'package:flutter/foundation.dart';
import 'package:lunar_engine/lunar_engine.dart';

/// Cấu hình hiển thị của app, dùng chung giữa các tab (VD: có hiện Can Chi
/// ngày trực tiếp trên mỗi ô lịch hay không). Không lưu trữ cục bộ — reset
/// khi tắt app, giống hồ sơ cá nhân hiện tại (đúng phạm vi v1, không backend/
/// database). Có thể bổ sung lưu cục bộ (shared_preferences) sau nếu cần.
class AppSettings extends ChangeNotifier {
  bool _showCanChiOnGrid = false;
  bool _showThaiTueNam = true;
  bool _showThaiTueThang = true;
  bool _showThaiTueNgay = true;
  bool _showThaiTueGio = true;
  bool _showNotesOnGrid = true;
  ThaiTueYearBoundary _thaiTueYearBoundary = ThaiTueYearBoundary.tuMungMotThangGieng;

  bool get showCanChiOnGrid => _showCanChiOnGrid;
  bool get showThaiTueNam => _showThaiTueNam;
  bool get showThaiTueThang => _showThaiTueThang;
  bool get showThaiTueNgay => _showThaiTueNgay;
  bool get showThaiTueGio => _showThaiTueGio;
  bool get showNotesOnGrid => _showNotesOnGrid;
  ThaiTueYearBoundary get thaiTueYearBoundary => _thaiTueYearBoundary;

  void setShowCanChiOnGrid(bool value) {
    if (value == _showCanChiOnGrid) return;
    _showCanChiOnGrid = value;
    notifyListeners();
  }

  void setShowThaiTueNam(bool value) {
    if (value == _showThaiTueNam) return;
    _showThaiTueNam = value;
    notifyListeners();
  }

  void setShowThaiTueThang(bool value) {
    if (value == _showThaiTueThang) return;
    _showThaiTueThang = value;
    notifyListeners();
  }

  void setShowThaiTueNgay(bool value) {
    if (value == _showThaiTueNgay) return;
    _showThaiTueNgay = value;
    notifyListeners();
  }

  void setShowThaiTueGio(bool value) {
    if (value == _showThaiTueGio) return;
    _showThaiTueGio = value;
    notifyListeners();
  }

  void setShowNotesOnGrid(bool value) {
    if (value == _showNotesOnGrid) return;
    _showNotesOnGrid = value;
    notifyListeners();
  }

  void setThaiTueYearBoundary(ThaiTueYearBoundary value) {
    if (value == _thaiTueYearBoundary) return;
    _thaiTueYearBoundary = value;
    notifyListeners();
  }
}
