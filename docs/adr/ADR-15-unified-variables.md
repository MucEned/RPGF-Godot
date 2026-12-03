# ADR-15: Hợp nhất biến

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
RPG Maker có switch, variable, self switch: nhiều khái niệm cho người học và GD.

## Quyết định
Chỉ có biến toàn cục kiểu `bool`/`int`/`string` (khai báo trong Variable DB) và biến cục bộ của event (`self.x`). Tên biến toàn cục không chứa dấu chấm; tiền tố `self.`, `quest.`, `player.` được dành riêng.

## Hệ quả
Ít khái niệm hơn. Validator kiểm tra kiểu theo Variable DB.

## Phương án khác đã cân nhắc
- Giữ switch riêng: quen với người dùng RPG Maker nhưng thừa.

## Giải thích cho người học
Một khái niệm tổng quát thay cho ba khái niệm đặc biệt: ít thứ phải nhớ, ít code phải viết.

## Code liên quan
`addons/rpg_core/data/variable_db.gd` (P2-02)
