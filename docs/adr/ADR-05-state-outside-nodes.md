# ADR-05: State tách khỏi Node

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Nếu Node giữ dữ liệu cần lưu, load xong phải đi tìm từng Node để khôi phục, và dễ sai page (R2).

## Quyết định
`RpgState` giữ biến toàn cục, biến cục bộ của event, quest, map và vị trí player, BGM. Vị trí event và `erase` **không lưu**: vào lại map thì reset. Muốn event nhớ thì dùng `self.x`.

## Hệ quả
Load chỉ cần dựng map rồi đọc state. Mọi state mới phải có trong `to_dict/from_dict`.

## Phương án khác đã cân nhắc
- Mỗi Node tự `save()/load()`: phân tán, khó kiểm tra đủ hay thiếu.

## Giải thích cho người học
Tách **dữ liệu** khỏi **cách hiển thị** là nguyên tắc nền (giống Model trong MVC). Node chỉ là "hình chiếu" của state: đổi state thì gọi `refresh()`.

## Code liên quan
`addons/rpg_core/autoload/game_state.gd` (P2-01)
