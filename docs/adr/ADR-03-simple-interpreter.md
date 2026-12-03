# ADR-03: Interpreter đơn giản, không serialize

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Interpreter có thể phức tạp nếu phải lưu trạng thái giữa chừng (save giữa hội thoại).

## Quyết định
Interpreter chạy danh sách lệnh bằng `await`, có call stack (call/common/label). **Không serialize** trạng thái interpreter.

## Hệ quả
Code interpreter ngắn, dễ học. Không save được giữa hội thoại/cutscene (chấp nhận theo ADR-04; P7-06 nếu cần).

## Phương án khác đã cân nhắc
- Interpreter dạng máy trạng thái có chỉ số lệnh, lưu được: cần mọi lệnh idempotent và có `skip()`, phức tạp hơn nhiều.

## Giải thích cho người học
`await` trong GDScript biến mỗi lệnh thành một coroutine: interpreter chỉ cần `for cmd in commands: await cmd.execute(ctx)`. Vì không bao giờ lưu giữa chừng, ta không phải biến coroutine thành dữ liệu, vốn là phần khó nhất.

## Code liên quan
`addons/rpg_core/logic/interpreter.gd` (P2-08)
