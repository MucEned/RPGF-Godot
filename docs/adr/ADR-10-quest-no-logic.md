# ADR-10: Quest không tự chạy logic

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Nếu quest tự chạy lệnh, sẽ có hai nơi thực thi nội dung, khó đoán thứ tự.

## Quyết định
Objective là biểu thức điều kiện trên state. "Đã nói chuyện với X" được ghi thành biến trong script. `on_complete` được **xếp hàng như autorun** và chỉ chạy khi rảnh.

## Hệ quả
Một nơi thực thi duy nhất (G2). GD phải `set` biến ở chỗ phù hợp.

## Phương án khác đã cân nhắc
- Quest có hook chạy lệnh ngay khi đổi stage: dễ chạy chồng lên event đang chạy.

## Giải thích cho người học
Quest chỉ **quan sát** state, không **ra lệnh**. Phân biệt rõ "ai đọc" và "ai ghi" giúp tránh lỗi thứ tự.

## Code liên quan
`addons/rpg_core/autoload/quest_manager.gd` (P3-05)
