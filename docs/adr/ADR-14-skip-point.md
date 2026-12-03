# ADR-14: Skip cutscene bằng skip_point

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
Skip cutscene đúng cách thường cần mỗi lệnh tự biết "nhảy tới cuối".

## Quyết định
**Giữ phím skip** (~0,5 s) thì hủy các chuyển động đang chạy và nhảy tới nhãn `skip_point`. Các lệnh sau nhãn đặt trạng thái cuối.

## Hệ quả
Người viết phải đặt trạng thái cuối sau `skip_point`; validator nhắc nếu thiếu.

## Phương án khác đã cân nhắc
- `skip()` cho từng lệnh: chính xác hơn nhưng mọi lệnh phải tự cài.

## Giải thích cho người học
Chuyển trách nhiệm từ code sang nội dung một cách có kiểm soát: một nhãn duy nhất, dễ đoán, và validator đứng gác.

## Code liên quan
`addons/rpg_core/commands/flow/` (P4-08)
