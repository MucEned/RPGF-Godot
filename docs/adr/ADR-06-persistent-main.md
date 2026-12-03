# ADR-06: Main scene bền vững

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
`change_scene_to_file` hủy toàn bộ cây, gồm cả Player, UI và Camera.

## Quyết định
Main scene sống suốt game; chỉ thay `MapRoot` khi chuyển map.

## Hệ quả
Player, UI, Camera không bị hủy. Không dùng `change_scene_to_file` cho map.

## Phương án khác đã cân nhắc
- Mỗi map là một scene đầy đủ, Player là autoload: dễ lỗi thứ tự khởi tạo.

## Giải thích cho người học
Giữ những thứ "sống lâu" ở một chỗ cố định, chỉ thay phần "sống ngắn" (map). Ít thứ bị tạo lại thì ít lỗi trạng thái hơn.

## Code liên quan
`game/main.tscn`, `addons/rpg_core/autoload/map_manager.gd` (P1-08)
