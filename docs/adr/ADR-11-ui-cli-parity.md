# ADR-11: Parity UI ↔ CLI

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
AI agent không nhìn được editor nhưng phải làm được việc của GD (G7).

## Quyết định
Tool editor và CLI `rpgf` gọi chung các service ở `services/`; tool UI không tự chứa logic.

## Hệ quả
Mỗi tính năng tool có một lệnh CLI tương ứng. Dễ test hơn vì service chạy headless.

## Phương án khác đã cân nhắc
- Viết logic trong tool rồi viết lại cho CLI: hai bản dễ lệch nhau (R7).

## Giải thích cho người học
Đây là kiến trúc **Ports & Adapters**: lõi (service) không biết ai gọi nó; editor và CLI chỉ là hai "adapter".

## Code liên quan
`addons/rpg_core/services/`, `addons/rpg_core/cli/rpgf.gd`
