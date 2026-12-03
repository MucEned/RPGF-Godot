# ADR-08: ID ổn định

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Tên node và đường dẫn file hay đổi; nếu dùng làm khóa thì save và bản dịch hỏng.

## Quyết định
`map_id` export ở node gốc của map; `event_id` tự sinh trên `GameEvent` (sinh lại khi phát hiện trùng do duplicate); `#line:` ID cho mỗi câu thoại.

## Hệ quả
Tool tự sinh ID; validator báo trùng; `rpgf lines --fix` gắn ID còn thiếu.

## Phương án khác đã cân nhắc
- Dùng NodePath: hỏng khi đổi tên/di chuyển node.

## Giải thích cho người học
Khóa nên **không mang nghĩa và không đổi**. Tên để người đọc, ID để máy tra.

## Code liên quan
`addons/rpg_core/world/game_event.gd` (P2-09)
