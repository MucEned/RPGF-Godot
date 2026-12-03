# Spike Phase 0 (P0-06)

> Chủ sở hữu: `rpgf-architect`. Cập nhật: 2026-12-03.
> Chưa có Godot trên máy người dùng, nên các mục được kiểm chứng bằng CI (Godot 4.7.2 headless trên Ubuntu). Mục nào chưa có kết quả CI thì ghi **Chưa xác minh**.

| Mục | Câu hỏi | Cách kiểm chứng | Kết quả |
|---|---|---|---|
| (a) | Autoload có được nạp khi chạy `godot -s`? `class_name` dùng được trong clone mới sau `--import`? | CI: `rpgf spike-autoload --json` (in `autoload_before_frame`, `autoload_after_frame`); CI chạy GUT từ clone sạch sau `--import` | Chưa xác minh |
| (b) | Custom importer chạy với `--headless --import`? | Cần importer `.rps` (P2-06). Có thể làm sớm một importer rỗng nếu cần | Chưa làm |
| (c) | Web export single-thread chạy được? | Cần export template Web; làm khi có máy người dùng hoặc thêm job CI | Chưa làm |
| (d) | Service không cần `EditorInterface`? | `rpg_registration.gd` và `RpgSettings` chạy được trong GUT (không có editor) | Chưa xác minh |
| (e) | Importer chỉ lưu source + AST thuần | `tests/unit/spike/test_spike_ast_roundtrip.gd` | **Đã chạy (CI):** AST lồng nhau lưu/nạp giống hệt. **Bất ngờ:** object lệnh (RefCounted có script) cũng lưu/nạp được kèm dữ liệu, nên lý do "mất lệnh" của review không đúng; quyết định lưu AST vẫn giữ vì lý do khác (ROADMAP §4) |
| (f) | `ensure_registered()` chạy khi plugin được bật bằng cách sửa `project.godot` | CI: import 2 lần, project.godot không đổi ở lần 2; smoke test bật plugin trong project trắng chỉ bằng `project.godot` | **Đạt (CI):** import lần 1 tự thêm 8 autoload + 9 input action; lần 2 không đổi gì; clone sạch + import không làm repo bẩn. Smoke test: chờ CI |
| (g) | Đồng hồ ảo: `wait 2.0` ở fast-forward xong ngay, giữ thứ tự | `tests/unit/spike/test_spike_clock.gd` | Chưa xác minh |

## Kết luận
Sẽ điền sau khi CI chạy. Nếu (a) cho thấy autoload chưa có trước frame đầu, CLI phải `await process_frame` trước khi dùng autoload (khung `rpgf.gd` đã làm vậy).
