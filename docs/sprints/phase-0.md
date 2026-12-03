# Sprint — Phase 0: Nền móng

> Viết bởi agent chính (kiêm planner ở Phase 0–1). Cập nhật: 2026-12-03.
> **Bối cảnh:** chưa có đường dẫn Godot trên máy người dùng. Phần cần chạy Godot được kiểm chứng bằng **CI** (GitHub Actions tải Godot 4.7.2, P0-12). Phần nào chưa chạy được thì ghi **Chưa xác minh**.

Trạng thái: ✅ xong và đã kiểm chứng · 🟡 đã làm, chờ CI xác minh · ⬜ chưa làm

| ID | Task | Phụ trách | Trạng thái | Kiểm chứng |
|---|---|---|---|---|
| P0-01 | Git, `.gitignore`, `.gitattributes`, README | agent chính | ✅ | CI bước "Repo phải sạch sau import" |
| P0-02 | `RpgSettings` (`tile_size`, lọc texture, độ phân giải, autosave, đường dẫn nội dung) + `rpg_settings.tres` | developer | ✅ | `tests/unit/test_rpg_settings.gd` |
| P0-03 | `plugin.cfg` 0.1.0, `plugin.gd` → `ensure_registered()` trong `_enter_tree()`, 8 autoload rỗng | developer | ✅ | `test_rpg_registration.gd`; CI import 2 lần; smoke test |
| P0-04 | GUT 9.7.1 + test mẫu, chạy headless | developer | ✅ | CI bước "Unit test (GUT)" |
| P0-05 | Input action `rpg_*` (bàn phím + gamepad), không ghi đè action đã tùy chỉnh | developer | ✅ | `test_rpg_registration.gd` |
| P0-06 | Spike (a)–(g), xem `docs/learn/spike-phase0.md` | architect | 🟡 (b), (c) chưa làm | Xem file spike |
| P0-07 | Khung CLI `rpgf`: `--help`, `version`, `--json`, mã thoát; chỉ dùng `preload` | developer | ✅ | CI bước "CLI rpgf" |
| P0-08 | `CLAUDE.md`, `.claude/agents/rpgf-*.md` | agent chính | ✅ | Đã merge ở PR #1 |
| P0-09 | ADR-01..16 thành file (`docs/adr/`), `CONVENTIONS.md` | architect | ✅ | Người dùng đọc và duyệt |
| P0-10 | Vòng chạy thử của đội agent | agent chính | ⬜ | Làm sau khi CI xanh, với một task nhỏ của Phase 1 |
| P0-11 | Smoke test v0 (`tools/smoke_test/`) | developer | ✅ | `smoke_test.sh --static-only` đã pass; phần Godot chạy trong CI |
| P0-12 | CI GitHub Actions | developer | ✅ | Xanh trên PR #2: 15/15 test, smoke test PASS |

## Ghi chú
- Ở Phase 0 các vai được làm trực tiếp bởi agent chính (để tiết kiệm token, theo đề xuất review). Vòng chạy thử đúng quy trình là P0-10.
- Còn mở: LICENSE của addon (người dùng chọn), đường dẫn Godot trên máy (AGENT_TEAM §9.1).

## Gate 0 (ROADMAP)
`main.tscn` chạy · test pass headless · `rpgf --help` chạy · spike có kết luận · smoke test pass · CI xanh · đội agent đã chạy một vòng.
