# ADR-16: Addon tự đứng được

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Framework được dùng lại cho project game khác qua git subtree hoặc zip.

## Quyết định
(1) Code trong `addons/rpg_core/` không tham chiếu ra ngoài thư mục đó và không phụ thuộc addon khác; (2) `plugin.gd` đăng ký autoload, importer, input action, `rpg_settings.tres` qua **`ensure_registered()` idempotent trong `_enter_tree()`**, không dựa vào `_enable_plugin()`; (3) mọi `class_name` và autoload có tiền tố `Rpg`, input action có tiền tố `rpg_`; (4) đường dẫn nội dung lấy từ `RpgSettings`; (5) script dùng API editor chỉ được nạp từ `plugin.gd`; (6) semver + `CHANGELOG.md` + git tag; (7) smoke test trong project trắng.

## Hệ quả
Mọi task tuân theo từ Phase 0. Smoke test và kiểm tra tĩnh chạy mỗi vòng test và trong CI. Ngoại lệ có đánh dấu `rpg:allow-external-path` (vị trí mặc định của `rpg_settings.tres`).

## Phương án khác đã cân nhắc
- Đăng ký autoload bằng tay trong README: dễ quên, dễ sai khi cập nhật addon.
- Đăng ký trong `_enable_plugin()`: không chạy khi plugin được bật bằng cách sửa `project.godot` hoặc khi addon cập nhật có thêm autoload.

## Giải thích cho người học
Một package tốt **không đòi người dùng làm thủ công**. "Idempotent" nghĩa là gọi một lần hay mười lần đều cho cùng kết quả, nên ta có thể gọi nó ở mọi lần editor khởi động mà không sợ ghi đè cấu hình của người dùng.

## Code liên quan
`addons/rpg_core/plugin.gd`, `addons/rpg_core/settings/rpg_registration.gd`, `tools/smoke_test/`
