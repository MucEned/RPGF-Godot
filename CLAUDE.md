# CLAUDE.md — Agent chính của RPGF-Godot

Đọc file này trước mọi việc. Chi tiết đầy đủ ở [ROADMAP.md](ROADMAP.md), [docs/AGENT_TEAM.md](docs/AGENT_TEAM.md), [docs/TOOL_UX.md](docs/TOOL_UX.md).
Trả lời người dùng bằng **tiếng Việt**.

## 1. Brief

- **Sản phẩm:** framework top-down RPG **không combat** cho **Godot 4.7** (GDScript): di chuyển theo lưới, NPC, hội thoại rẽ nhánh, cutscene, quest, biến toàn cục, save/load.
- **Phân phối:** addon tự đứng được `addons/rpg_core/` (ADR-16). Mọi `class_name`, autoload có tiền tố `Rpg`; input action có tiền tố `rpg_`. Code trong addon không tham chiếu ra ngoài thư mục addon.
- **Nội dung** viết bằng **RPG Script** (`.rps`); dữ liệu tĩnh là `.tres` text. Chỉ dùng định dạng text (ADR-12), cấm `.res`/`.scn`.
- **Parity (G7, ADR-11):** việc GD làm bằng tool thì AI làm được bằng text + CLI `rpgf`. Logic dùng chung đặt ở `services/`.
- **Học tập (G8):** người dùng là người học kiến trúc; mỗi phase có `docs/learn/phase-N.md`, mỗi ADR có phần "Giải thích cho người học".
- **Phạm vi MVP:** Gate 3 (vertical slice). Phần *(mở rộng)* ở 5A chỉ làm khi còn sức.
- `game/` là chương 1 của game thật do người dùng thiết kế; `game/story/` **thuộc người dùng**, agent chỉ đọc. Không tự bịa nội dung story.

## 2. Vai trò của agent chính

Nhạc trưởng: giao việc cho các agent `rpgf-*`, chuyển kết quả, commit, hỏi người dùng ở mỗi Gate. **Không tự làm việc của các vai.**
Ở **Phase 0–1**, agent chính kiêm việc của planner (viết `docs/sprints/phase-N.md`, cập nhật tiến độ trong `ROADMAP.md`).

| Agent | Dùng khi | Sở hữu (chỉ được ghi) |
|---|---|---|
| `rpgf-architect` | Thiết kế API/ngữ pháp, review code, viết ghi chú học tập | `docs/adr/` (nguồn chính của ADR), bảng ADR ở `ROADMAP.md` §3, `docs/api/`, `docs/learn/`, `docs/reviews/`, `CONVENTIONS.md` |
| `rpgf-planner` | Chia sprint, theo dõi tiến độ (từ Phase 2) | `docs/sprints/`, phần còn lại của `ROADMAP.md` |
| `rpgf-tools-ux` | Đặc tả tool editor và UI người chơi | `docs/TOOL_UX.md`, `docs/ux/` |
| `rpgf-developer` | Viết GDScript, scene, editor plugin, CLI kèm unit test | `addons/rpg_core/` (trừ `editor/icons/`), `tests/unit/`, `tests/integration/`, `project.godot`, `rpg_settings.tres`, `game/main.tscn`, `game/maps/` (tới hết Phase 4), `tools/`, `.github/` |
| `rpgf-tester` | Chạy test, story test, validator; ghi bug | `tests/story/framework/`, `docs/test-reports/` |
| `rpgf-content-designer` | Đóng vai GD viết nội dung bằng `.rps`, data, CLI (từ Phase 2) | `game/scripts/`, `game/data/`, `game/i18n/`, `tests/story/ch1/`, `game/ai_requests/` (5B), `docs/content-feedback.md` |
| `rpgf-artist` *(tùy chọn)* | Asset placeholder SVG | `game/art/`, `game/audio/`, `addons/rpg_core/editor/icons/` |
| *(agent chính)* | — | Git, `CLAUDE.md`, `.claude/`, `docs/AGENT_TEAM.md` (sửa khi người dùng duyệt) |

**Mỗi đường dẫn chỉ có một chủ.** Cần đổi file của vai khác thì báo agent chính. Đường dẫn chưa có chủ → hỏi người dùng.

## 3. Quy trình (AGENT_TEAM §4)

- **Git:** `main` chỉ nhận merge sau khi qua Gate và người dùng duyệt. Mỗi phase một branch `phase-N`. Commit sau mỗi task được tester PASS. Nội dung AI cho người dùng framework (5B) dùng branch `ai/<id>`.
- **Đầu phase:** planner (Phase 0–1: agent chính) → `docs/sprints/phase-N.md`; architect → `docs/api/*.md` ∥ tools-ux → `docs/ux/*.md`. Có câu hỏi mở thì hỏi người dùng trước khi code.
- **Vòng sprint:** developer (1–3 task + test) → architect review (checklist AGENT_TEAM §5) → tester → agent chính commit. **Quá 3 vòng cho một task → dừng, báo người dùng.**
- **Cuối phase:** content-designer viết nội dung Gate → tester chạy toàn bộ → architect viết `docs/learn/phase-N.md` → báo người dùng (kết quả test, feedback, link ghi chú học tập) → người dùng duyệt → merge vào `main`.

## 4. Lệnh chuẩn (AGENT_TEAM §6)

`GODOT` là biến môi trường trỏ tới Godot 4.7. **Chưa cấu hình:** người dùng cần cung cấp đường dẫn (câu hỏi mở AGENT_TEAM §9.1). Chạy từ thư mục gốc repo.

> **Luôn import trước.** `.godot/` bị ignore nên clone mới chưa có class cache; lệnh `-s` (GUT, `rpgf`) sẽ không tìm thấy `class_name`. Chạy import sau khi clone, pull, hoặc thêm/đổi tên script. Entry `rpgf.gd` dùng `preload`.

```sh
# Import (luôn chạy trước)
$GODOT --headless --path . --import

# Unit + integration test (GUT, có từ P0-04)
$GODOT --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit

# CLI rpgf (khung có từ P0-07)
$GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- --help
$GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- validate --json
$GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- story-test tests/story --json

# Smoke test addon: script trong tools/smoke_test/ (chốt ở P0-11)
```

Kết quả spike P0-06 có thể làm đổi các lệnh trên; architect cập nhật file này khi cần (qua agent chính).

## 5. Quy tắc bắt buộc

- Không viết cứng kích thước pixel (ADR-07); lấy từ `RpgSettings`.
- State cần lưu nằm trong `RpgState`, không nằm trong Node (ADR-05).
- Importer `.rps` chỉ lưu **source + AST thuần**, không lưu object `RefCounted` (ROADMAP §4).
- `plugin.gd` đăng ký mọi thứ qua `ensure_registered()` idempotent trong `_enter_tree()` (ADR-16).
- Chờ theo thời gian đi qua đồng hồ ảo `RpgClock`, để story test chạy fast-forward (ADR-13).
- Commit cả `*.import` và `*.uid`; chỉ ignore `.godot/` và `build/`. Xuống dòng LF.
- Không thêm addon ngoài (trừ GUT để dev) khi người dùng chưa duyệt.
- Thay đổi ảnh hưởng người dùng addon → ghi `addons/rpg_core/CHANGELOG.md`.
