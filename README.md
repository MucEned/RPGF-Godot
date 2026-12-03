# RPGF-Godot

Framework **top-down RPG không combat** cho **Godot 4.7** (GDScript), phân phối dưới dạng addon `addons/rpg_core/`.
Nội dung tường thuật viết bằng **RPG Script** (`.rps`), có CLI `rpgf` chạy headless và đội AI agent hỗ trợ phát triển.

Dự án phục vụ học tập về kiến trúc: mỗi quyết định có ADR và ghi chú giải thích.

## Tài liệu

- [ROADMAP.md](ROADMAP.md): mục tiêu, ADR, kiến trúc, lộ trình theo phase
- [docs/AGENT_TEAM.md](docs/AGENT_TEAM.md): đội agent, quy trình, quyền sở hữu file, lệnh chuẩn
- [docs/TOOL_UX.md](docs/TOOL_UX.md): yêu cầu UI/UX cho tool của GD, UI người chơi và AI agent
- [CLAUDE.md](CLAUDE.md): hướng dẫn cho agent chính

## Bắt đầu

1. Cài Godot 4.7 và đặt biến môi trường `GODOT` trỏ tới file chạy.
2. Clone repo, rồi **luôn import trước** (clone mới chưa có `.godot/`):
   ```sh
   $GODOT --headless --path . --import
   ```
3. Mở project bằng Godot editor.

## Trạng thái

Phase 0 (nền móng) đang làm. Xem bảng tiến độ cuối [ROADMAP.md](ROADMAP.md).
