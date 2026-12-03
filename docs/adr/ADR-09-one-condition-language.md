# ADR-09: Một ngôn ngữ điều kiện duy nhất

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Điều kiện xuất hiện ở page, choice, quest, story test. Nhiều cú pháp thì GD phải học nhiều thứ.

## Quyết định
Biểu thức theo cú pháp RPG Script (`quest.village.stage >= 2 and not self.opened`), parse thành AST, **validate theo Variable DB**. Không dùng `Expression` hay `eval` của Godot.

## Hệ quả
Tự viết parser biểu thức nhỏ (P2-03).

## Phương án khác đã cân nhắc
- `Expression` của Godot: có sẵn, nhưng không kiểm tra được tên biến trước khi chạy và cho phép gọi hàm tùy ý.

## Giải thích cho người học
Có AST thì ta **phân tích được trước khi chạy**: biết biểu thức dùng biến nào, báo lỗi chính tả, hiện ✓/✗ cho từng vế trong Inspector.

## Code liên quan
`addons/rpg_core/script/expr_parser.gd`, `addons/rpg_core/logic/expr.gd` (P2-03)
