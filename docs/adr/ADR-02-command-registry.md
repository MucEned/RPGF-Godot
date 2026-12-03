# ADR-02: Command là class, đăng ký vào Command Registry

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Framework phải mở rộng được bằng lệnh mới mà không sửa lõi (G4). Parser, validator, autocomplete và `rpgf docs` đều cần biết lệnh nào tồn tại và nhận tham số gì.

## Quyết định
Mỗi lệnh là một class `RpgCommand` có `execute(ctx)` (được `await`) và `summary()`. Lệnh đăng ký vào **Command Registry** với từ khóa, schema tham số và docs.

## Hệ quả
Mọi lệnh phải khai báo schema. Đổi lại, tool và tài liệu tự biết lệnh mới.

## Phương án khác đã cân nhắc
- `match` lớn trong interpreter: nhanh để viết nhưng thêm lệnh là sửa lõi.
- Lệnh là Resource: lưu được nhưng nặng, và không cần vì ADR-03 không serialize interpreter.

## Giải thích cho người học
Đây là hai pattern cổ điển: **Command** (gói một hành động thành object) và **Registry** (bảng tra từ tên sang class). Ghép lại thì "thêm tính năng" = "thêm một file", và mọi công cụ khác đọc cùng một nguồn sự thật.

## Code liên quan
`addons/rpg_core/logic/command_registry.gd`, `addons/rpg_core/commands/` (P2-07)
