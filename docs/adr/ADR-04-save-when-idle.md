# ADR-04: Save chỉ khi rảnh, autosave sau event

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Save giữa chừng (đang hội thoại, đang chuyển map) đòi hỏi lưu trạng thái interpreter và mọi tween.

## Quyết định
Chỉ save khi **rảnh**: không có event chính đang chạy, không đang chuyển map, không mở menu chặn. **Autosave** khi event `talk`/`autorun` kết thúc; nếu lúc đó chưa rảnh (ví dụ event kết thúc bằng `transfer`) thì **hoãn** tới khi rảnh. Save = Dictionary → JSON. Parallel event khởi động lại khi load. `save_version` không khớp thì báo không tương thích.

## Hệ quả
Không cần trạng thái interpreter trong save. Không có migration save (P7-07).

## Phương án khác đã cân nhắc
- Save mọi lúc: cần serialize interpreter (ADR-03).
- Save bằng `ResourceSaver`: tiện nhưng dễ vô tình lưu cả Resource/đường dẫn, và khó đọc.

## Giải thích cho người học
Ràng buộc "chỉ lưu khi rảnh" làm bài toán nhỏ đi rất nhiều: lúc rảnh, toàn bộ trạng thái game chỉ là dữ liệu trong `RpgState`. Đây là ví dụ của việc **đổi một giới hạn nhỏ cho người chơi lấy sự đơn giản lớn trong code**.

## Code liên quan
`addons/rpg_core/autoload/save_manager.gd` (P3-06)
