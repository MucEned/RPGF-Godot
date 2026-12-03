# ADR-12: Chỉ dùng định dạng text

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
File nhị phân không diff được, AI không đọc/ghi được.

## Quyết định
Chỉ `.rps`, `.tres`, `.tscn`, `.json`. Cấm `.res`/`.scn`. Story test và preset viết bằng JSON.

## Hệ quả
Kiểm tra tĩnh và validator báo lỗi khi gặp `.res`/`.scn`.

## Phương án khác đã cân nhắc
- `.res` nhỏ và nạp nhanh hơn: không đáng so với việc mất khả năng review.

## Giải thích cho người học
Text là định dạng mà con người, Git và AI cùng làm việc được.

## Code liên quan
`tools/smoke_test/static_check.py`
