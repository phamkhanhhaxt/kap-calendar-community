# Tích hợp BMAD-METHOD

Dự án dùng BMAD-METHOD (bản `6.9.0`, module `bmm`) làm quy trình phát triển chính thức
(Analyst → PM → Architect → Dev → QA), cài qua Claude Code skills.

## Nội dung

- Cài bằng: `npx bmad-method@latest install --directory . --modules bmm --tools claude-code --yes`.
- Kết quả cài đặt:
  - `_bmad/` — cấu hình, script chia sẻ (installer-managed, coi như read-only; ghi đè
    khi cài lại). Override bền vững đặt ở `_bmad/custom/config.toml` (commit được),
    override cá nhân ở `_bmad/custom/config.user.toml` (đã có `.gitignore` riêng trong
    `_bmad/custom/`, không cần `.gitignore` gốc).
  - `_bmad-output/{planning-artifacts,implementation-artifacts}/` — nơi các skill BMAD
    ghi tài liệu (PRD, kiến trúc, epic/story, sprint...), hiện đang rỗng.
  - `.claude/skills/` — thêm 46 skill BMAD (giữ nguyên `luu-wiki` đã có từ trước, tổng
    47 skill, không xung đột). Agent chính: `bmad-agent-analyst` (Mary), `bmad-agent-pm`
    (John), `bmad-agent-architect` (Winston), `bmad-agent-dev` (Amelia),
    `bmad-agent-ux-designer` (Sally), `bmad-agent-tech-writer` (Paige).
- `_bmad/bmm/config.yaml`: `project_knowledge = docs/` — BMAD sẽ tự đọc
  `docs/lich-am-nghien-cuu.md` làm ngữ cảnh miền khi chạy các skill (research, PRD...).
- **Ngôn ngữ**: đã đặt override bền vững trong `_bmad/custom/config.toml`
  (`[core]`, team, commit được, không bị installer ghi đè khi cài lại):
  - `communication_language = "Vietnamese"` — khớp với ngôn ngữ làm việc thực tế.
  - `document_output_language = "Vietnamese, có thể song ngữ tiếng Anh khi cần (thuật
    ngữ kỹ thuật, tóm tắt song ngữ)"` — tài liệu BMAD sinh ra (PRD, kiến trúc...) mặc
    định tiếng Việt, cho phép chèn thêm tiếng Anh ở thuật ngữ/tóm tắt khi cần.
  - Xác minh bằng `python3 _bmad/scripts/resolve_config.py --project-root . --key core`
    (merge 4 lớp: `_bmad/config.toml` → `config.user.toml` → `custom/config.toml` →
    `custom/config.user.toml`) — 2 giá trị trên đã thắng thế đúng như kỳ vọng.
  - Không dùng skill `bmad-customize` cho việc này vì skill đó tự khai báo central
    config nằm ngoài phạm vi (v1) — sửa trực tiếp `_bmad/custom/config.toml`.
- **Ranh giới với `wiki/`**: `wiki/` (mô hình Karpathy, tự thiết lập) tiếp tục là bộ nhớ
  liên phiên tổng quát (quyết định, tóm tắt phiên làm việc dạng tự do). `_bmad-output/`
  là nơi chứa tài liệu chính thức theo template chuẩn của BMAD (PRD, architecture, epic,
  story...) — hai hệ thống không thay thế nhau: khi có tài liệu BMAD quan trọng, nên
  thêm 1 trang tóm tắt/link trong `wiki/pages/` trỏ tới, không copy nội dung.
- Trạng thái hiện tại (ngay sau khi cài): chưa có artifact nào trong
  `_bmad-output/` — dự án đang ở **phase 1-analysis** (chưa bắt buộc bước nào; bước bắt
  buộc đầu tiên là tạo PRD — `bmad-prd`, ở phase 2-planning, khuyến nghị làm trước
  `bmad-product-brief` vì đã có sẵn tài liệu domain + hướng tech stack sơ bộ).

## Nguồn
- File session tương ứng sẽ được thêm vào `wiki/sessions/` khi phiên này được xác nhận
  "chạy tốt" (theo quy trình Ingest ở `wiki/SCHEMA.md`); link sẽ cập nhật vào lúc đó.

_Cập nhật lần cuối: 2026-07-03_
