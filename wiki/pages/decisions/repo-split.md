# Tách 2 repo: kap-calendar-community & kap-calendar-pro

Ngày 2026-07-07: dự án được tách từ `phamkhanhhaxt/calendar` (repo gốc, không
còn phát triển tiếp) thành 2 repo độc lập, mỗi repo có 1 commit khởi tạo riêng
(không mang theo lịch sử cũ):

- **kap-calendar-community** (public) — bản community, đầy đủ tính năng lịch
  âm dương hiện có tại thời điểm tách.
- **kap-calendar-pro** (private) — bản pro, sẽ bổ sung tính năng nâng cao
  riêng theo thời gian.

## Quy ước làm việc song song

- Code chung (không phải tính năng pro-only): sửa ở repo nào cũng được.
- Đồng bộ code chung: merge **MỘT CHIỀU** `community → pro`. Không bao giờ
  merge ngược `pro → community` (tránh lộ code/tính năng pro-only ra bản
  public).
- Tính năng pro-only: chỉ code/commit trên `kap-calendar-pro`, không đưa sang
  community.
- Nhánh: giữ nguyên quy ước `develop`/`master` như repo gốc — xem
  [git-branching.md](git-branching.md). Code mới lên `develop`; chỉ merge
  `master` khi được bảo "build".

## Lưu ý kỹ thuật: merge community → pro lần đầu

Vì 2 repo có lịch sử git độc lập (không chung ancestor — mỗi bên tự init
riêng), lần merge `community → pro` **đầu tiên** cần:

```
git remote add community <url-kap-calendar-community>
git fetch community
git merge --allow-unrelated-histories community/develop
```

Lần đầu sẽ là merge trống (nội dung khởi tạo giống hệt nhau giữa 2 repo). Sau
lần đó, 2 lịch sử đã "bắt tay" (có chung ancestor) — mọi lần merge tiếp theo
dùng `git merge`/PR bình thường như thường lệ, không cần cờ
`--allow-unrelated-histories` nữa.

## Ghi chú riêng theo từng repo (không đồng bộ)

Mỗi repo có thể có file `PRIVATE_NOTES.md` ở gốc — file cục bộ chứa quy ước
riêng giữa người dùng và Claude, nằm trong `.gitignore`, không bao giờ commit.
File này **không copy/sync giữa 2 repo**. Vì môi trường làm việc là container
tạm thời, nội dung file này **không tồn tại lâu dài** — mất khi chuyển sang
session/container mới, người dùng cần tự nhắc lại nếu muốn áp dụng tiếp.
