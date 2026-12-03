# ADR-01: Logic tường thuật viết bằng RPG Script

**Trạng thái:** Chấp nhận (2026-12-03, ROADMAP v2.2)

## Bối cảnh
GD cần viết event, hội thoại, cutscene mà không viết GDScript. Nếu logic nằm trong Inspector (mảng lệnh kiểu RPG Maker) thì khó diff, khó review và AI khó đọc/ghi.

## Quyết định
Logic tường thuật (event, page, hội thoại, cutscene, common event) viết bằng **RPG Script** (`.rps`, text, thụt lề). Dữ liệu tĩnh (Variables, Characters, Quests, Settings) là `.tres` dạng text. Inspector chỉ để **xem** và **chỉnh nhanh** thuộc tính node.

## Hệ quả
Cần lexer, parser, importer (Phase 2, rủi ro cao nhất R1). Ngữ pháp phải chốt sớm (P2-04) và có `format_version`.

## Phương án khác đã cân nhắc
- Danh sách lệnh trong Inspector (như RPG Maker): trực quan nhưng khó diff, khó cho AI.
- Dùng thẳng Yarn Spinner / Dialogue Manager: mạnh về hội thoại nhưng không bao event/page/cutscene theo cách framework cần, và thêm phụ thuộc ngoài.
- GDScript cho người viết nội dung: trái G1.

## Giải thích cho người học
Một **DSL** (ngôn ngữ chuyên biệt) là ngôn ngữ nhỏ chỉ để làm một việc. Đổi lại công sức viết parser, ta được: một nơi duy nhất chứa nội dung, Git diff đọc được, và AI viết nội dung như viết văn bản. Đây cũng là bài học thực hành về lexer → parser → AST (xem *Crafting Interpreters*).

## Code liên quan
`addons/rpg_core/script/` (Phase 2)
