# CONVENTIONS — Quy ước code của RPGF-Godot

Chủ sở hữu: `rpgf-architect`. Áp dụng cho mọi code trong repo; quan trọng nhất là `addons/rpg_core/`.

## 1. Đặt tên (ADR-16)

| Loại | Quy ước | Ví dụ |
|---|---|---|
| `class_name` | **Bắt buộc tiền tố `Rpg`**, PascalCase | `RpgSettings`, `RpgClock` |
| Autoload | Tiền tố `Rpg` | `Rpg`, `RpgState`, `RpgSave` |
| Input action | Tiền tố `rpg_`, snake_case | `rpg_confirm`, `rpg_move_up` |
| Khóa ProjectSettings | Nhóm `rpg/` | `rpg/settings_path` |
| File, hàm, biến | snake_case | `rpg_settings.gd`, `ensure_registered()` |
| Hằng số | UPPER_SNAKE | `DEFAULT_PATH` |
| Signal | thì quá khứ | `changed`, `advanced` |
| Hàm/biến nội bộ | tiền tố `_` | `_key()` |

Script không cần làm kiểu dùng chung thì **không đặt `class_name`** (tránh trùng tên toàn cục với game).

## 2. Ranh giới addon (ADR-16)

- Code trong `addons/rpg_core/` chỉ dùng `res://addons/rpg_core/...`. Đường dẫn nội dung lấy từ `RpgSettings`.
- Ngoại lệ hiếm hoi phải có chú thích `# rpg:allow-external-path` trên cùng dòng, kèm lý do. Hiện chỉ có vị trí mặc định của `rpg_settings.tres`.
- Không phụ thuộc addon khác (GUT chỉ dùng trong `tests/`).
- Script dùng API editor (`EditorPlugin`, `EditorInterface`…) chỉ được nạp từ `plugin.gd`. Script dùng chung cho editor và runtime nhận plugin dưới kiểu `Object`.
- Không đưa khái niệm riêng của câu chuyện chương 1 vào addon (R16).
- Kiểm tra tự động: `python3 tools/smoke_test/static_check.py addons/rpg_core`.

## 3. `preload` hay `class_name`

- **Entry point chạy bằng `-s`** (CLI `rpgf.gd`, script test của tool) và mọi script mà entry đó nạp: dùng `const X := preload("res://addons/rpg_core/...")`. Không dựa vào class cache toàn cục, vì clone mới chưa có `.godot/` (R17).
- Trong phần còn lại của addon, dùng `class_name` khi giúp đọc code dễ hơn (kiểu trong khai báo, `is`).
- Vẫn luôn chạy `$GODOT --headless --path . --import` trước khi chạy test hoặc CLI.

## 4. Phong cách GDScript

- Thụt lề bằng **tab** (mặc định của Godot). Xuống dòng LF (`.gitattributes`).
- **Kiểu tĩnh** ở mọi chỗ có thể: `var x: int`, `func f(a: String) -> void`, `:=` khi kiểu rõ ràng.
- Doc comment `##` ở đầu file và cho hàm public: nói *làm gì* và **vì sao** ở chỗ không hiển nhiên. Comment và tài liệu viết tiếng Việt; tên trong code bằng tiếng Anh.
- Không viết cứng kích thước pixel (ADR-07). Không dùng `Expression`/`eval` (ADR-09).
- Không gọi trực tiếp node UI từ logic; đi qua `UiPort` (ADR-13). Không tự tạo timer trong lệnh; dùng `await clock.wait(...)` (ADR-13).
- State cần lưu nằm trong `RpgState` và có `to_dict/from_dict` (ADR-04, ADR-05).
- Resource lưu ra file chỉ chứa dữ liệu thuần trong thuộc tính `@export`; không chứa object `RefCounted` (ROADMAP §4, spike P0-06 e).
- Thứ tự trong file: `@tool` → `class_name` → `extends` → doc → signal → enum → const → `@export` → biến → hàm built-in (`_init`, `_enter_tree`, `_ready`…) → hàm public → hàm `_` nội bộ.

## 5. Định dạng file (ADR-12)

- Chỉ `.gd`, `.rps`, `.tres`, `.tscn`, `.json`, `.cfg`, `.md`. Cấm `.res`/`.scn`.
- **Commit cả `*.import` và `*.uid`**. Chỉ ignore `.godot/` và `build/`.

## 6. Test

- GUT, file `tests/unit/**/test_*.gd`, `extends GutTest`, hàm `test_*`.
- Test không được ghi `project.godot` hay file trong repo; dùng `user://` cho file tạm và dọn trong `after_all()`.
- Test có chờ thời gian dùng `RpgClock` ở chế độ fast-forward, trừ test riêng cho chế độ thời gian thật.
- Lệnh mới: test cho phần parse và phần `execute`. Lỗi cú pháp mới: test cho thông báo lỗi.

## 7. CLI `rpgf`

- Mã thoát 0 = OK, 1 = lỗi. Cảnh báo không làm đổi mã thoát.
- `--json`: kết quả là **một dòng JSON ở cuối stdout** (Godot in banner ở đầu). Lỗi theo AI-04: `file, line, col, code, severity, message, fix_hint`.
- Mỗi lệnh có trong `--help` kèm ví dụ.

## 8. Git

- Branch `phase-N`; `main` chỉ nhận merge sau Gate. Commit message tiếng Việt, dòng đầu ngắn gọn.
- Thay đổi ảnh hưởng người dùng addon → `addons/rpg_core/CHANGELOG.md`.
