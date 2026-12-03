# ADR-13: Logic chạy được headless, có đồng hồ ảo

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Story test và CLI phải chạy không cửa sổ, nhanh (< 5 s) và tất định.

## Quyết định
UI giao tiếp với logic qua `UiPort` (bản thật và bản giả). Mọi chờ theo thời gian đi qua **đồng hồ ảo `RpgClock`**; story test và CLI chạy ở chế độ **fast-forward**: thời gian nhảy tức thì nhưng thứ tự giữ nguyên.

## Hệ quả
Thêm một lớp interface và một quy tắc: không tự tạo timer trong lệnh.

## Phương án khác đã cân nhắc
- Chạy story test theo thời gian thật: chậm và dễ chập chờn.
- Tăng `Engine.time_scale`: vẫn phụ thuộc frame, không tất định.

## Giải thích cho người học
Thời gian là một **phụ thuộc** như mọi phụ thuộc khác. Đưa nó vào qua một object (thay vì gọi timer trực tiếp) thì test thay được bằng đồng hồ giả. Đây là kỹ thuật "inject clock" quen thuộc trong test.

## Code liên quan
`addons/rpg_core/logic/rpg_clock.gd` (nguyên mẫu spike P0-06 g), `addons/rpg_core/logic/ui_port.gd` (P2-08)
