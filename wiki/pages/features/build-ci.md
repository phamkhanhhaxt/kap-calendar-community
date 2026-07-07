# CI build APK (GitHub Actions)

Workflow `.github/workflows/build-apk.yml` build APK debug trên máy chủ
GitHub (không bị chặn mạng như sandbox Claude) để người dùng tải về cài thử
trên điện thoại thật.

## Nội dung

### Vì sao cần
Môi trường sandbox Claude chặn `dl.google.com` (nơi chứa Android SDK +
Maven repo của Google) theo chính sách egress của tổ chức — xác nhận qua
`$HTTPS_PROXY/__agentproxy/status` (`connect_rejected`, "policy denial").
Không thể cài Android SDK hay chạy Gradle build ngay trong phiên làm việc.
GitHub Actions runner (`ubuntu-latest`) không bị chặn, nên build hộ ở đó.

### Cấu hình workflow
- Trigger: `push` (build ngay khi có code mới) + `workflow_dispatch` (chạy
  tay khi cần).
- Job: checkout → `actions/setup-java@v4` (Temurin 17) →
  `subosito/flutter-action@v2` (pin `3.44.4`) → `flutter pub get` (thư mục
  `app/`) → `dart test` cho `lunar_engine` → `flutter analyze` →
  `flutter test` → `flutter build apk --debug` → `actions/upload-artifact@v4`
  đính kèm `app-debug.apk`.
- Không cần signing key (bản debug thử nghiệm).

### Giới hạn khi tải APK về
Máy chủ lưu artifact tạm thời của GitHub Actions
(`*.blob.core.windows.net`) cũng bị chặn bởi sandbox Claude — nên Claude
**không tự tải APK về để gửi qua chat được**, chỉ có thể hướng dẫn người
dùng tự bấm link GitHub Actions (`.../actions/runs/<id>`) → mục Artifacts →
tải trực tiếp bằng mạng của người dùng (không đi qua sandbox nên không bị
chặn). Cần đăng nhập GitHub trên điện thoại vì repo private.

### Đã xác nhận hoạt động
- Run đầu tiên (commit `c5966f4`): build thành công, người dùng tải và cài
  thành công trên Android thật.
- Run thứ hai (commit `8a803aa`, vòng sửa UX 5 điểm): build lại tự động khi
  push.

## Nguồn
- [wiki/sessions/2026-07-03-xay-dung-lunar-engine.md](../../sessions/2026-07-03-xay-dung-lunar-engine.md)
- `.github/workflows/build-apk.yml`

_Cập nhật lần cuối: 2026-07-03_
