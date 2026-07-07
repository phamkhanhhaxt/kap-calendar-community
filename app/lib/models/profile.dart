import 'package:lunar_engine/lunar_engine.dart';

/// 1 hồ sơ cá nhân đã lưu — dùng để đánh dấu Thái Tuế trên lịch. Có thể bật/
/// tắt (không xóa được) để tạm ẩn khỏi lịch mà không mất dữ liệu.
class Profile {
  final String id;
  final String name;
  final int birthYear;
  final Gender gender;
  final bool enabled;

  const Profile({
    required this.id,
    required this.name,
    required this.birthYear,
    required this.gender,
    required this.enabled,
  });

  Profile copyWith({bool? enabled}) {
    return Profile(
      id: id,
      name: name,
      birthYear: birthYear,
      gender: gender,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'birthYear': birthYear,
        'gender': gender.name,
        'enabled': enabled,
      };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      name: json['name'] as String,
      birthYear: json['birthYear'] as int,
      gender: Gender.values.byName(json['gender'] as String),
      enabled: json['enabled'] as bool,
    );
  }
}
