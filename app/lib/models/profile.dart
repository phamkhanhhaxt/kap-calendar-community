import 'package:lunar_engine/lunar_engine.dart';

/// 1 hồ sơ cá nhân đã lưu — dùng để đánh dấu Thái Tuế trên lịch. Có thể
/// sửa, xóa, hoặc bật/tắt (ẩn khỏi lịch mà không mất dữ liệu).
///
/// [birthMonth]/[birthDay] cùng `null` nghĩa là chỉ nhớ năm sinh (không
/// nhớ ngày/tháng); cùng khác `null` nghĩa là biết đầy đủ ngày sinh dương
/// lịch — không có trạng thái chỉ biết 1 trong 2 (validate ở tầng UI).
class Profile {
  final String id;
  final String name;
  final int birthYear;
  final int? birthMonth;
  final int? birthDay;
  final Gender gender;
  final bool enabled;

  const Profile({
    required this.id,
    required this.name,
    required this.birthYear,
    this.birthMonth,
    this.birthDay,
    required this.gender,
    required this.enabled,
  });

  bool get hasFullBirthDate => birthMonth != null && birthDay != null;

  /// Năm ÂM LỊCH dùng để tính Chi năm sinh (Thái Tuế) VÀ Cung Phi — khác
  /// với [birthYear] (năm dương lịch, chỉ dùng để hiển thị). Quy đổi chính
  /// xác qua [solarToLunar] nếu biết đầy đủ ngày sinh; nếu chỉ biết năm,
  /// dùng thẳng năm đó (giản lược chấp nhận được khi không có ngày để quy
  /// đổi — có thể lệch cho người sinh đầu năm dương lịch, trước Tết).
  int get birthLunarYear =>
      hasFullBirthDate ? solarToLunar(birthDay!, birthMonth!, birthYear).year : birthYear;

  Profile copyWith({bool? enabled}) {
    return Profile(
      id: id,
      name: name,
      birthYear: birthYear,
      birthMonth: birthMonth,
      birthDay: birthDay,
      gender: gender,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthYear': birthYear,
        'birthMonth': birthMonth,
        'birthDay': birthDay,
        'gender': gender.name,
        'enabled': enabled,
      };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      name: json['name'] as String,
      birthYear: json['birthYear'] as int,
      birthMonth: json['birthMonth'] as int?,
      birthDay: json['birthDay'] as int?,
      gender: Gender.values.byName(json['gender'] as String),
      enabled: json['enabled'] as bool,
    );
  }
}
