# ADR-07: Grid movement, kích thước ô cấu hình được

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Có thể đổi từ pixel art 16 px sang sprite lớn hơn sau này.

## Quyết định
Di chuyển theo lưới; `tile_size` lấy từ `RpgSettings` (mặc định 16). Kiểu lọc texture và độ phân giải gốc là cấu hình. **Cấm viết cứng kích thước pixel.**

## Hệ quả
Review kiểm tra không có hằng số pixel. Test chạy với `tile_size` 16 và 32.

## Phương án khác đã cân nhắc
- Hằng số 16 khắp nơi: nhanh lúc đầu, đổi về sau rất đắt.

## Giải thích cho người học
"Magic number" là con số viết thẳng trong code mà không có tên. Gom chúng vào một Resource cấu hình giúp đổi một chỗ là đổi cả game.

## Code liên quan
`addons/rpg_core/settings/rpg_settings.gd` (P0-02)
