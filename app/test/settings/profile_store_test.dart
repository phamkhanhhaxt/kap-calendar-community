import 'package:flutter_test/flutter_test.dart';
import 'package:lunar_engine/lunar_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lunar_calendar_app/models/profile.dart';
import 'package:lunar_calendar_app/settings/profile_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('load() với chưa có gì lưu trước đó -> danh sách rỗng', () async {
    final store = ProfileStore();
    await store.load();
    expect(store.profiles, isEmpty);
  });

  test('addProfile lưu lại và load() ở lần sau đọc lại đúng', () async {
    final store = ProfileStore();
    await store.load();
    await store.addProfile(
      const Profile(id: '1', name: 'An', birthYear: 1990, gender: Gender.nam, enabled: true),
    );
    await store.addProfile(
      const Profile(id: '2', name: 'Bình', birthYear: 1995, gender: Gender.nu, enabled: true),
    );

    expect(store.profiles, hasLength(2));

    final reloaded = ProfileStore();
    await reloaded.load();
    expect(reloaded.profiles, hasLength(2));
    expect(reloaded.profiles[0].name, 'An');
    expect(reloaded.profiles[1].name, 'Bình');
    expect(reloaded.profiles[1].gender, Gender.nu);
  });

  test('toggleEnabled đổi đúng trạng thái và không xóa hồ sơ', () async {
    final store = ProfileStore();
    await store.load();
    await store.addProfile(
      const Profile(id: '1', name: 'An', birthYear: 1990, gender: Gender.nam, enabled: true),
    );

    await store.toggleEnabled('1');
    expect(store.profiles, hasLength(1));
    expect(store.profiles.single.enabled, isFalse);

    await store.toggleEnabled('1');
    expect(store.profiles.single.enabled, isTrue);

    final reloaded = ProfileStore();
    await reloaded.load();
    expect(reloaded.profiles.single.enabled, isTrue);
  });

  test('updateProfile sửa đúng hồ sơ theo id, giữ nguyên thứ tự/độ dài', () async {
    final store = ProfileStore();
    await store.load();
    await store.addProfile(
      const Profile(id: '1', name: 'An', birthYear: 1990, gender: Gender.nam, enabled: true),
    );
    await store.addProfile(
      const Profile(id: '2', name: 'Bình', birthYear: 1995, gender: Gender.nu, enabled: true),
    );

    await store.updateProfile(
      const Profile(
        id: '1',
        name: 'An Sửa',
        birthYear: 1991,
        birthMonth: 5,
        birthDay: 23,
        gender: Gender.nu,
        enabled: true,
      ),
    );

    expect(store.profiles, hasLength(2));
    expect(store.profiles[0].name, 'An Sửa');
    expect(store.profiles[0].birthYear, 1991);
    expect(store.profiles[0].gender, Gender.nu);
    expect(store.profiles[1].name, 'Bình');

    final reloaded = ProfileStore();
    await reloaded.load();
    expect(reloaded.profiles[0].name, 'An Sửa');
    expect(reloaded.profiles[0].birthMonth, 5);
  });

  test('deleteProfile xóa đúng 1 hồ sơ, các hồ sơ khác còn nguyên kể cả sau khi load lại', () async {
    final store = ProfileStore();
    await store.load();
    await store.addProfile(
      const Profile(id: '1', name: 'An', birthYear: 1990, gender: Gender.nam, enabled: true),
    );
    await store.addProfile(
      const Profile(id: '2', name: 'Bình', birthYear: 1995, gender: Gender.nu, enabled: true),
    );

    await store.deleteProfile('1');

    expect(store.profiles, hasLength(1));
    expect(store.profiles.single.name, 'Bình');

    final reloaded = ProfileStore();
    await reloaded.load();
    expect(reloaded.profiles, hasLength(1));
    expect(reloaded.profiles.single.name, 'Bình');
  });
}
