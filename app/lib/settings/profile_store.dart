import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Danh sách hồ sơ cá nhân đã lưu, dùng chung giữa màn Hồ sơ và lưới lịch
/// (đánh dấu Thái Tuế). Lưu cục bộ qua `shared_preferences` dạng JSON — đủ
/// dùng cho vài hồ sơ, không cần database thật.
class ProfileStore extends ChangeNotifier {
  static const _prefsKey = 'profiles';

  List<Profile> _profiles = [];

  List<Profile> get profiles => List.unmodifiable(_profiles);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List<dynamic>;
    _profiles = list.map((e) => Profile.fromJson(e as Map<String, dynamic>)).toList();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_profiles.map((p) => p.toJson()).toList());
    await prefs.setString(_prefsKey, raw);
  }

  Future<void> addProfile(Profile profile) async {
    _profiles = [..._profiles, profile];
    notifyListeners();
    await _persist();
  }

  Future<void> toggleEnabled(String id) async {
    _profiles = _profiles.map((p) => p.id == id ? p.copyWith(enabled: !p.enabled) : p).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> updateProfile(Profile updated) async {
    _profiles = _profiles.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteProfile(String id) async {
    _profiles = _profiles.where((p) => p.id != id).toList();
    notifyListeners();
    await _persist();
  }
}
