# Spike Phase 0 (P0-06)

> Chủ sở hữu: `rpgf-architect`. Cập nhật: 2026-12-03.
> Chưa có Godot trên máy người dùng, nên các mục được kiểm chứng bằng CI (Godot 4.7.2 headless trên Ubuntu). Mục nào chưa có kết quả CI thì ghi **Chưa xác minh**.

| Mục | Câu hỏi | Cách kiểm chứng | Kết quả |
|---|---|---|---|
| (a) | Autoload có được nạp khi chạy `godot -s`? `class_name` dùng được trong clone mới sau `--import`? | CI: `rpgf spike-autoload --json`; CI chạy GUT từ clone sạch sau `--import` | **Đạt (CI):** autoload `Rpg` đã có ngay khi lệnh CLI bắt đầu (`autoload_before_frame: true`). GUT tìm được `class_name` sau `--import` trong clone sạch |
| (b) | Custom importer chạy với `--headless --import`? | Cần importer `.rps` (P2-06). Có thể làm sớm một importer rỗng nếu cần | Chưa làm |
| (c) | Web export single-thread chạy được? | Cần export template Web; làm khi có máy người dùng hoặc thêm job CI | Chưa làm |
| (d) | Service không cần `EditorInterface`? | `rpg_registration.gd` và `RpgSettings` chạy được trong GUT (không có editor) | **Đạt (CI)** cho phần đã có; kiểm tra lại khi có `services/` ở Phase 2 |
| (e) | Importer chỉ lưu source + AST thuần | `tests/unit/spike/test_spike_ast_roundtrip.gd` | **Đã chạy (CI):** AST lồng nhau lưu/nạp giống hệt. **Bất ngờ:** object lệnh (RefCounted có script) cũng lưu/nạp được kèm dữ liệu, nên lý do "mất lệnh" của review không đúng; quyết định lưu AST vẫn giữ vì lý do khác (ROADMAP §4) |
| (f) | `ensure_registered()` chạy khi plugin được bật bằng cách sửa `project.godot` | CI: import 2 lần, project.godot không đổi ở lần 2; smoke test bật plugin trong project trắng chỉ bằng `project.godot` | **Đạt (CI):** import lần 1 tự thêm 8 autoload + 9 input action; lần 2 không đổi gì; clone sạch + import không làm repo bẩn. Smoke test trong project trắng: **PASS** |
| (g) | Đồng hồ ảo: `wait 2.0` ở fast-forward xong ngay, giữ thứ tự | `tests/unit/spike/test_spike_clock.gd` | **Đạt (CI):** `wait 2.0` xong < 100 ms, thứ tự giữ nguyên. Ghi chú: `SceneTreeTimer` đếm theo delta frame nên frame đầu có thể mang delta lớn; bộ lập lịch cho nhiều interpreter làm ở P2-08 |

## Kết luận (CI, Godot 4.7.2, 2026-12-03)
- (a), (d), (e), (f), (g) đạt. Lệnh chuẩn trong `CLAUDE.md` giữ nguyên.
- (e) có kết quả bất ngờ: Godot 4.7 lưu được object lệnh. Quyết định lưu AST vẫn giữ (ROADMAP §4), người dùng có thể xem lại ở P2-04.
- (b) chờ importer `.rps` (P2-06); (c) chờ export template Web. Cả hai không chặn Gate 0 nhưng phải làm trước khi dựa vào chúng.
