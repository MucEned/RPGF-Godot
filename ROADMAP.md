# Lộ trình phát triển — Godot Top-down RPG Framework (không combat)

> **Phiên bản tài liệu:** v2.2 (2026-12-03). Lịch sử thay đổi ở [§14 Changelog](#14-changelog).
> **Engine:** Godot 4.7 (GDScript). **Nền tảng:** PC (Windows/macOS/Linux) và Web trên PC. Touch để sau.
> **Phạm vi:** framework top-down RPG thuần tương tác: di chuyển trên map, tương tác với NPC/vật thể, hội thoại, cutscene, quest, biến toàn cục, save/load.
> **Không có:** combat, chỉ số, trang bị, kẻ địch. **Social progression** (affinity/quan hệ) để mở rộng sau.
> **Tính chất:** framework **phục vụ học tập** về kiến trúc và cách triển khai. Phần lớn code do đội AI agent viết; người dùng tham khảo cấu trúc, quyết định và review. Kỹ thuật phức tạp mà ít ảnh hưởng tới gameplay hay quá trình làm game thì **bỏ qua, để mở rộng sau**.
> **Project độc lập:** mọi đường dẫn trong tài liệu tính từ thư mục gốc của framework.
> **Phân phối:** framework là **addon Godot** (`addons/rpg_core/`) tự đứng được (ADR-16). Project game khác dùng nó qua **git subtree** (khi phát triển song song) hoặc **file zip phát hành** (bản ổn định).
> **Song song với framework:** luồng **Thiết kế thế giới & story** ([§7.0](#70-luồng-song-song--thiết-kế-thế-giới--story)). Chương 1 của game thật được dùng làm nội dung kiểm chứng ở các Gate.
>
> **Tài liệu đi kèm:**
> - [docs/AGENT_TEAM.md](docs/AGENT_TEAM.md): đội agent, quy trình, quyền sở hữu file, lệnh chuẩn
> - [docs/TOOL_UX.md](docs/TOOL_UX.md): yêu cầu UI/UX cho tool của GD (UX-xx), cho người chơi (UX-P), và để AI agent làm thay (AI-xx)

---

## Mục lục
1. [Mục tiêu & phi mục tiêu](#1-mục-tiêu--phi-mục-tiêu)
2. [Godot cung cấp gì / Framework phải làm gì](#2-godot-cung-cấp-gì--framework-phải-làm-gì)
3. [Quyết định kiến trúc (ADR)](#3-quyết-định-kiến-trúc-adr)
4. [Kiến trúc tổng thể & RPG Script](#4-kiến-trúc-tổng-thể--rpg-script)
5. [Cấu trúc thư mục](#5-cấu-trúc-thư-mục)
6. [Danh mục module](#6-danh-mục-module)
7. [Lộ trình theo phase](#7-lộ-trình-theo-phase)
8. [Danh mục lệnh RPG Script theo phase](#8-danh-mục-lệnh-rpg-script-theo-phase)
9. [Chiến lược kiểm thử](#9-chiến-lược-kiểm-thử)
10. [Rủi ro & giảm thiểu](#10-rủi-ro--giảm-thiểu)
11. [Definition of Done](#11-definition-of-done)
12. [Tài liệu tham khảo](#12-tài-liệu-tham-khảo)
13. [Thuật ngữ](#13-thuật-ngữ)
14. [Changelog](#14-changelog)
15. [Theo dõi tiến độ](#theo-dõi-tiến-độ)

Luồng song song: [§7.0 Thiết kế thế giới & story](#70-luồng-song-song--thiết-kế-thế-giới--story)

---

## 1. Mục tiêu & phi mục tiêu

### Mục tiêu
- **G1:** Người viết nội dung (không phải lập trình viên) tạo được NPC, hội thoại rẽ nhánh, quest và cutscene **mà không viết GDScript**.
- **G2:** Mọi tương tác tường thuật đi qua **một interpreter duy nhất**, chạy các lệnh viết bằng **RPG Script** (DSL dạng text).
- **G3:** **Save đơn giản:** người chơi save thủ công khi đang tự do di chuyển; game **tự động save sau mỗi event hội thoại**. Không save giữa hội thoại hay cutscene.
- **G4:** Mở rộng bằng cách **thêm class command mới** và đăng ký từ khóa, không sửa lõi.
- **G5:** Đóng gói thành addon `addons/rpg_core` **tự đứng được**: chép hoặc gắn vào một project Godot khác, bật plugin là chạy, không phải chỉnh `project.godot` bằng tay (ADR-16).
- **G6:** GD làm việc **trong Godot editor** với tool hỗ trợ: xem, chỉnh nhanh, viết script có gợi ý, chơi thử.
- **G7:** Mọi việc GD làm bằng tool thì **AI agent cũng làm được** qua file text và CLI `rpgf`, và tự kiểm tra được (nguyên tắc Parity).
- **G8:** **Giá trị học tập:** mỗi quyết định kiến trúc có tài liệu giải thích *vì sao*, có phương án khác và chỉ tới code tương ứng.

### Phi mục tiêu (không làm trong lộ trình chính; một số có ở Phase 7)
- Combat, stats, equipment, enemy AI.
- Social progression / affinity / quan hệ (Phase 7, đã chừa sẵn điểm mở rộng).
- Save giữa hội thoại hay cutscene; migration giữa các phiên bản save.
- Touch / mobile; pixel movement (chỉ làm grid movement).
- Tự viết map editor (dùng Godot editor và `TileMapLayer`).
- Giao diện kéo thả để tạo điều kiện hay lệnh (thay bằng script có autocomplete).
- Thời gian trong ngày, lịch trình NPC, inventory, multiplayer.

---

## 2. Godot cung cấp gì / Framework phải làm gì

| Nhu cầu | Godot có sẵn | Framework cần làm |
|---|---|---|
| Game loop, scene, asset, renderer, y-sort | `SceneTree`, `ResourceLoader`, `y_sort_enabled` | — |
| Input | `InputMap` | **InputRouter** (stack consumer) |
| Tilemap, autotile | `TileMapLayer`, Terrains, Custom Data | Đọc `walkable`; kích thước ô lấy từ cấu hình |
| Tìm đường trên lưới | `AStarGrid2D` | Bọc cho lệnh `move … to (x,y)` |
| Camera | `Camera2D` | Lệnh pan/follow/shake |
| Event bus | Signals | Autoload `EventBus` |
| Typewriter | `RichTextLabel.visible_ratio`, BBCode | `{var}`, `[wait]`, `[speed]` |
| Tween / Animation | `Tween`, `AnimationPlayer` | Bọc thành lệnh |
| Localization | `TranslationServer`, CSV | Line ID ổn định, xuất/nhập CSV |
| Import file tự định nghĩa | `EditorImportPlugin` | Importer cho `.rps` |
| UI & focus | `Control`, `Theme` | Các màn hình cụ thể |
| **RPG Script (parser, importer)** | ✗ | **Toàn bộ** |
| **Event/Page, Interpreter, Condition** | ✗ | **Toàn bộ** |
| **Quest, Save, Story test, CLI** | ✗ | **Toàn bộ** |

---

## 3. Quyết định kiến trúc (ADR)

Mỗi ADR sẽ được tách thành file `docs/adr/ADR-xx-*.md`, kèm phần **"Giải thích cho người học"** (xem G8). Sau P0-09, **`docs/adr/` là nguồn chính**; bảng dưới chỉ là mục lục tóm tắt. Nếu hai nơi lệch nhau thì theo `docs/adr/` (architect cập nhật cả hai).

| ID | Quyết định | Lý do | Hệ quả |
|---|---|---|---|
| ADR-01 | **Logic tường thuật viết bằng RPG Script** (`.rps`, text): event, page, hội thoại, cutscene, common event. **Dữ liệu tĩnh** (Variables, Characters, Quests, Settings) là `.tres` dạng text | Một nơi duy nhất để viết nội dung; dễ diff; AI đọc và ghi được | Cần parser và importer (Phase 2). Inspector chỉ để **xem** và **chỉnh nhanh** thuộc tính node |
| ADR-02 | **Command là class** `EventCommand` có `execute(ctx)` (được `await`), đăng ký vào **Command Registry** với từ khóa và schema tham số | Mở rộng bằng cách thêm class (G4). Registry phục vụ chung parser, validator, autocomplete, docs | Mọi lệnh phải khai báo schema |
| ADR-03 | **Interpreter đơn giản:** chạy danh sách lệnh bằng `await`, có call stack (call/common/label). **Không serialize** | Nhờ ADR-04 nên không cần lưu trạng thái giữa chừng | Code interpreter ngắn, dễ học |
| ADR-04 | **Save chỉ khi rảnh:** khi không có event chính đang chạy, không đang chuyển map, không mở menu chặn. **Autosave** khi một event có trigger `talk`/`autorun` kết thúc. Save = Dictionary → JSON. Parallel event khởi động lại khi load. `save_version` không khớp thì báo không tương thích (không migrate) | Đơn giản nhất mà vẫn đủ cho gameplay | Không cần trạng thái interpreter trong save |
| ADR-05 | **State tách khỏi Node:** `GameState` giữ biến toàn cục, biến cục bộ của event, quest, map và vị trí player, BGM. Vị trí event và lệnh `erase` **không lưu**: vào lại map thì reset (giống RPG Maker) | Load chỉ cần dựng map rồi đọc state | Muốn event "nhớ" thì dùng biến cục bộ (`self.x`) |
| ADR-06 | **Main scene bền vững**, chỉ thay `MapRoot` khi chuyển map | Player, UI, Camera không bị hủy | Không dùng `change_scene_to_file` cho map |
| ADR-07 | **Grid movement**, `tile_size` lấy từ `RpgSettings` (mặc định 16). Kiểu lọc texture (pixel hoặc mượt) và độ phân giải gốc là cấu hình. **Cấm viết cứng kích thước pixel** | Sau này chuyển sang sprite thường hoặc ô lớn hơn mà không sửa code | Review kiểm tra không có hằng số pixel |
| ADR-08 | **ID ổn định:** `map_id` export ở node gốc của map; `event_id` tự sinh trên `GameEvent`; `#line:` ID cho mỗi câu thoại. Không dùng tên node hay đường dẫn file làm khóa | Đổi tên hay chuyển file không làm hỏng save và bản dịch | Tool tự sinh ID; validator báo trùng |
| ADR-09 | **Một ngôn ngữ điều kiện duy nhất:** biểu thức theo cú pháp RPG Script (`quest.village.stage >= 2 and not self.opened`), parse thành AST, **validate theo Variable DB**. Không dùng `Expression` hay `eval` của Godot | GD học một cú pháp; validator bắt lỗi chính tả biến | Tự viết parser biểu thức (nhỏ) |
| ADR-10 | **Quest không tự chạy logic:** objective là biểu thức điều kiện trên state. Sự kiện kiểu "đã nói chuyện với X" được ghi thành biến trong script | Một nơi thực thi duy nhất (G2) | GD phải `set` biến ở chỗ phù hợp |
| ADR-11 | **Parity UI ↔ CLI:** tool editor và CLI `rpgf` gọi chung các service ở `services/`; tool UI không tự chứa logic | AI làm được việc của GD (G7); dễ test | Mỗi tính năng tool có một lệnh CLI tương ứng |
| ADR-12 | **Chỉ dùng định dạng text:** `.rps`, `.tres`, `.tscn`, `.json`. Cấm `.res`/`.scn`. Story test và preset viết bằng **JSON** (Godot có sẵn parser) | Diff được, AI đọc/ghi được, review bằng Git | — |
| ADR-13 | **Logic chạy được headless:** UI giao tiếp với logic qua `UiPort` (bản thật và bản giả) | Story test và CLI chạy không cần cửa sổ | Thêm một lớp interface. **Đồng hồ ảo** (`RpgClock`): mọi chờ theo thời gian (`wait`, typewriter, fade, tween, di chuyển) đi qua đồng hồ của interpreter. Story test và CLI chạy ở chế độ **fast-forward**: thời gian nhảy tức thì nhưng thứ tự sự kiện giữ nguyên, nên vừa nhanh (< 5 s) vừa tất định (AI-08) |
| ADR-14 | **Skip cutscene bằng `skip_point`:** **giữ phím skip** (~0,5 s, tránh bấm nhầm; UX-P04) thì hủy các chuyển động đang chạy và nhảy tới nhãn `skip_point`. Các lệnh sau nhãn đặt trạng thái cuối | Đơn giản, dự đoán được, không cần `skip()` cho từng lệnh | Người viết phải đặt trạng thái cuối sau `skip_point`; validator nhắc nếu thiếu |
| ADR-15 | **Hợp nhất biến:** chỉ có biến toàn cục kiểu `bool`/`int`/`string` (khai báo trong Variable DB) và biến cục bộ của event (`self.x`). Không có khái niệm "switch" riêng | Ít khái niệm hơn cho người học và GD | — |
| ADR-16 | **Addon tự đứng được:** (1) code trong `addons/rpg_core/` không tham chiếu ra ngoài thư mục đó và không phụ thuộc addon khác; (2) `plugin.gd` tự đăng ký autoload, importer `.rps`, input action mặc định, tạo `rpg_settings.tres` nếu chưa có, qua hàm **`ensure_registered()` idempotent gọi trong `_enter_tree()`**: chỉ thêm phần còn thiếu, không ghi đè phần project đã tùy chỉnh. Không dựa vào `_enable_plugin()`, vì hàm này chỉ chạy khi bật plugin trên giao diện editor; bật bằng cách sửa `project.godot` (smoke test) hay cập nhật addon có thêm autoload qua subtree sẽ không gọi nó; (3) mọi `class_name` và autoload có **tiền tố `Rpg`**; (4) đường dẫn nội dung (scripts, data, presets, maps) lấy từ `RpgSettings`; (5) script dùng API editor chỉ được nạp từ `plugin.gd`; (6) semver trong `plugin.cfg` + `CHANGELOG.md` + git tag; (7) **smoke test** trong project trắng | Dùng lại cho project game khác giống một package; tránh trùng tên toàn cục với code của game | Mọi task phải tuân theo từ Phase 0; smoke test chạy mỗi vòng test |

---

## 4. Kiến trúc tổng thể & RPG Script

```
┌──────────────────────────── Main (scene bền vững) ───────────────────────────┐
│  CameraRig    UI Layer (MessageBox, Choice, Fade, Letterbox, Menus, Debug)     │
│  MapRoot ──► <map>.tscn   (map_id)                                             │
│                ├─ TileMapLayer × N (ground / deco; custom data walkable)       │
│                ├─ Entities (y_sort)                                            │
│                │    ├─ Player                                                  │
│                │    └─ GameEvent × N  (event_id, script.rps + entry, layer)    │
│                └─ SpawnPoint × N                                               │
└────────────────────────────────────────────────────────────────────────────────┘

Autoloads (plugin.gd tự đăng ký; tên có tiền tố Rpg – ADR-16)
  Rpg ──────────── RpgSettings (tile_size, filter, resolution, đường dẫn nội dung, autosave…) + registry
  RpgEvents ────── signal toàn cục (EventBus)
  RpgState ─────── vars / self vars / quests / map_id / player pos+dir / bgm (GameState)
  RpgInput ─────── stack: [Player] → [MessageBox] → [Menu] (InputRouter)
  RpgMaps ──────── transfer, spawn, fade, occupancy, AStarGrid2D (MapManager)
  RpgRunner ────── main interpreter + parallel interpreters (InterpreterHub)
  RpgQuests ────── API quest; kiểm tra objective khi state đổi (QuestManager)
  RpgSave ──────── can_save(), save/load JSON, autosave (SaveManager)

  Trong tài liệu, tên trong ngoặc là tên vai trò; trong code dùng tên có tiền tố.
  Class cũng vậy: GameEvent → RpgGameEvent, Interpreter → RpgInterpreter, EventCommand → RpgCommand…

Pipeline nội dung
  *.rps ──(RpsImporter: parse + validate)──► RpgScript (Resource đã import: source + AST thuần)
  RpgScript ──(compile lúc load, có cache)──► EventDef.pages ──► Page.commands (RpgCommand)
  GameEvent.script + entry ──► EventDef ──► Interpreter
  CLI và story test có thể parse thẳng file .rps, không cần bước import
```

> **Vì sao importer chỉ lưu source + AST (spike P0-06e, đã chạy trên Godot 4.7.2 qua CI):** spike cho thấy `.tres` **lưu và nạp lại được** object `RefCounted` có script kèm giá trị biến (giả định "mất hết lệnh" của review là sai). Quyết định vẫn giữ vì: (1) CLI và story test đọc thẳng `.rps` nên dù sao cũng cần parse lúc chạy; (2) file đã import không gắn vào cấu trúc bên trong của từng class lệnh, đổi lệnh không làm hỏng dữ liệu đã import; (3) dữ liệu thuần dễ xem, dễ so sánh, dễ học hơn. Đổi lại phải compile AST lúc load (có cache). Người dùng có thể xem lại quyết định này ở P2-04.

### 4.1. RPG Script: ví dụ (cú pháp sẽ chốt ở P2-04)
Cú pháp dựa trên thụt lề, gần với Yarn Spinner / Python. Dòng thoại bắt đầu bằng **id nhân vật** (`mira`), tên hiển thị lấy từ Character data (§4.3).
```
# game/scripts/village.rps

event mira                                     # gắn với GameEvent có entry = "mira"
  page                                         # page 1 (mặc định)
    trigger talk
    mira [smile]: Chào {player.name}!          #line:mira_01
    choice
      "Hỏi về ngôi làng" if quest.village.stage < 2   #line:mira_02
        mira: Làng này cũ lắm…                 #line:mira_03
        quest advance village
      "Tạm biệt"                               #line:mira_04
    set self.met = true
  page when self.met                           # page khớp cuối cùng được dùng
    trigger talk
    sprite mira_happy
    mira: Lại gặp cậu rồi!                     #line:mira_05

event old_chest
  page
    trigger talk
    sprite chest_closed
    set self.opened = true
    set has_key = true
    say "Bạn nhặt được chiếc chìa khóa."       #line:chest_01
  page when self.opened
    trigger none
    sprite chest_open

cutscene intro                                 # khóa input, skip được; chạy bằng `play cutscene intro` (§4.3)
  letterbox on
  move mira to (5,7) nowait
  move player to (6,7)
  wait_for mira
  emote mira "!"
  mira: Ai đó?                                 #line:intro_01
  skip_point                                   # bấm skip → nhảy tới đây
  place mira at (5,7) facing down
  place player at (6,7) facing left
  letterbox off

common reward_key
  set has_key = true
  say "Nhận: Chìa khóa"                         #line:common_01
```

### 4.2. Phác thảo các class chính
> Phác thảo dùng tên ngắn cho dễ đọc. Tên thật có tiền tố `Rpg` (ADR-16).
```gdscript
# logic/event_command.gd – tạo ra bởi parser, KHÔNG phải Resource
class_name EventCommand extends RefCounted
var source_line: int
func execute(ctx: InterpreterContext) -> void: pass   # được await
func summary() -> String: return ""                    # dùng cho Inspector

# logic/command_registry.gd
# keyword → {class, params schema, docs}; parser, validator, autocomplete, `rpgf docs` dùng chung

# logic/expr.gd – AST của biểu thức điều kiện/giá trị
class_name Expr extends RefCounted
func evaluate(state: GameStateApi) -> Variant: return null

# script/rpg_script.gd – Resource sinh ra bởi importer: CHỈ dữ liệu thuần
class_name RpgScript extends Resource
@export var format_version: int
@export var source_path: String
@export var source: String          # nội dung .rps gốc
@export var ast: Dictionary         # AST thuần (Dictionary/Array/String/số), không chứa object
func compile() -> CompiledScript    # dựng EventDef/PageDef/EventCommand, cache trong bộ nhớ

# script/compiled_script.gd – chỉ tồn tại lúc chạy, KHÔNG BAO GIỜ được lưu
class_name CompiledScript extends RefCounted
var events: Dictionary      # name → EventDef { pages: Array[PageDef] }
var cutscenes: Dictionary   # name → CommandList
var commons: Dictionary     # name → CommandList
# PageDef: condition: Expr, trigger, sprite, commands: Array[EventCommand]

# world/game_event.gd
@tool
class_name GameEvent extends Node2D
@export var event_id: StringName            # tự sinh, chỉ đọc
@export var script_file: RpgScript
@export var entry: StringName               # tên event trong script
@export var layer: Layer = Layer.SAME       # BELOW / SAME / ABOVE (như RPG Maker)
@export var sprite_frames: SpriteFrames     # mặc định; page có thể đổi
@export var movement: MovementPattern
func refresh() -> void                      # chọn page khớp cuối cùng
```

### 4.3. Điểm thiết kế cần chốt ở P2-04
Đề xuất mặc định (architect có thể đổi; người dùng duyệt cùng đặc tả P2-04):

| Điểm | Đề xuất |
|---|---|
| **Khởi chạy cutscene** | `cutscene <tên>` chỉ là định nghĩa. Chạy bằng lệnh `play cutscene <tên>` từ một event (thường là event `autorun` có `when` để chỉ chạy một lần). Không có cutscene tự chạy ngầm |
| **Namespace biến** | Tên biến toàn cục **không chứa dấu chấm**. Tiền tố `self.`, `quest.`, `player.` được dành riêng; validator báo lỗi nếu Variable DB khai báo tên trùng tiền tố |
| **Người nói** | Dòng thoại dùng **id nhân vật** (`mira [smile]: …`); tên hiển thị, màu tên, portrait lấy từ Character data. Story test và validator cũng dùng id. `say` là lời dẫn không có người nói |
| **Asset của `sprite`** | `sprite <id>` tra trong Character data (danh sách sprite của nhân vật) hoặc thư mục sprite khai báo trong `RpgSettings`. Không ghi đường dẫn file trong script |
| **`#line:` ID** | Thiếu ID chỉ là **cảnh báo**; `rpgf lines --fix` (P2-19) tự gắn ID. Gõ tay ID không bắt buộc |
| **`on_complete` của quest** | `QuestManager` không chạy script ngay (ADR-10). Script được **xếp hàng như autorun** và chỉ chạy khi rảnh |
| **Autosave khi event kết thúc bằng `transfer`** | Lúc đó `can_save()` là false, nên đánh dấu **autosave hoãn** và thực hiện ngay khi trở lại rảnh (sau khi đã vào map mới) |
| **`event_id` trùng khi Ctrl+D** | `GameEvent` (`@tool`) phát hiện ID trùng trong cùng map khi vào cây scene và sinh ID mới; validator vẫn báo trùng như lưới an toàn |

---

## 5. Cấu trúc thư mục

```
<framework-root>/
├─ project.godot   rpg_settings.tres   .gitignore   .gitattributes   README.md
├─ .github/workflows/            ← CI (P0-12)
├─ CLAUDE.md                     ← quy trình đội agent (agent chính đọc trước)
├─ ROADMAP.md                    ← file này
├─ CONVENTIONS.md                ← architect viết (Phase 0)
├─ .claude/
│  ├─ agents/  rpgf-*.md         ← đội phát triển framework
│  └─ launch.json                ← (tùy chọn) server cho bản web export
├─ addons/rpg_core/              ← FRAMEWORK = thứ duy nhất được phân phối (ADR-16)
│  ├─ plugin.cfg (version), plugin.gd (đăng ký autoload/importer/input), CHANGELOG.md, LICENSE
│  ├─ templates/  rpg_settings mặc định, script mẫu, map mẫu (cho project mới)
│  ├─ autoload/   rpg.gd, event_bus.gd, game_state.gd, input_router.gd,
│  │              map_manager.gd, interpreter_hub.gd, quest_manager.gd, save_manager.gd
│  ├─ settings/   rpg_settings.gd
│  ├─ world/      grid_mover.gd, character.gd, player.gd, game_event.gd, map.gd,
│  │              spawn_point.gd, movement_pattern.gd
│  ├─ script/     lexer.gd, parser.gd, expr_parser.gd, rpg_script.gd, compiled_script.gd,
│  │              rps_importer.gd
│  ├─ logic/      event_command.gd, command_registry.gd, interpreter.gd,
│  │              interpreter_context.gd, expr.gd, ui_port.gd
│  ├─ commands/   flow/ message/ state/ map/ movement/ screen/ audio/ quest/ system/
│  ├─ data/       variable_db.gd, character_data.gd, quest_data.gd
│  ├─ narrative/  message_box.tscn, choice_list.tscn, emote.tscn, fade.tscn, letterbox.tscn
│  ├─ ui/         debug_panel.tscn, title.tscn, pause.tscn, quest_log.tscn,
│  │              save_load.tscn, options.tscn, interact_prompt.tscn
│  ├─ services/   content_service.gd, validator_service.gd, refs_service.gd,
│  │              story_runner.gd, preset_service.gd     (dùng chung cho tool + CLI)
│  ├─ cli/        rpgf.gd
│  ├─ editor/     event_inspector/, script_editor/, database_dock/, map_overlay/,
│  │              validator_panel/, icons/
│  └─ ai/         agent & skill templates cho người dùng framework (Phase 5B)
├─ game/                         ← NỘI DUNG KIỂM CHỨNG = chương 1 của game thật (§7.0)
│  ├─ main.tscn
│  ├─ story/  world.md  characters.md  outline.md  ch1/*.md (kịch bản dạng screenplay)
│  ├─ maps/  scripts/ (*.rps)  art/  audio/  i18n/
│  ├─ data/  variables.tres  characters/  quests/  presets/ (*.json)
│  └─ ai_requests/               ← GD ↔ AI agent (Phase 5B)
├─ tools/
│  ├─ smoke_test/  ← script chép addon vào project trắng, bật plugin, import, validate, story test
│  └─ release/     ← script tạo branch `addon` (subtree split) và file zip phát hành
├─ addons/gut/                   ← chỉ dùng để dev; KHÔNG nằm trong rpg_core
├─ tests/
│  ├─ unit/        (GUT: parser, expr, game_state, interpreter, save, services)
│  ├─ integration/ (scene test: map, event, transfer, cutscene)
│  └─ story/       (*.story.json)  framework/ (tester: tiêu chí task, nội dung mẫu) · ch1/ (content-designer)
└─ docs/
   ├─ AGENT_TEAM.md  TOOL_UX.md
   ├─ adr/  api/  ux/  sprints/  reviews/  test-reports/
   ├─ learn/        ← giải thích kiến trúc cho người học (G8)
   └─ reference/    ← sinh tự động bởi `rpgf docs`
```

---

## 6. Danh mục module

**Priority:** P0 = bắt buộc · P1 = cần cho game hoàn chỉnh · P2 = nên có · P3 = mở rộng · **Độ khó:** ★ → ★★★★★

| ID | Module | Priority | Độ khó | Phase |
|---|---|---|---|---|
| M01 | Project setup, `RpgSettings`, Git, GUT | P0 | ★ | 0 |
| M02 | Agent team setup | P0 | ★ | 0 |
| M03 | CLI `rpgf` (khung) | P0 | ★ | 0 |
| M04 | EventBus | P0 | ★ | 0 |
| M05 | InputRouter | P0 | ★★ | 1 |
| M06 | GridMover + Character | P0 | ★★ | 1 |
| M07 | Passability, Occupancy, Layer | P0 | ★★ | 1 |
| M08 | Player, interact probe, interact prompt | P0 | ★ | 1 |
| M09 | Camera rig | P0 | ★ | 1 |
| M10 | MapManager (map registry, transfer, spawn, fade) | P0 | ★★ | 1 |
| M11 | GameState + Variable DB | P0 | ★★ | 2 |
| M12 | Expression parser (điều kiện/giá trị) | P0 | ★★★ | 2 |
| M13 | **RPG Script**: lexer, parser, importer | P0 | ★★★★ | 2 |
| M14 | Command Registry + Interpreter + Hub + UiPort | P0 | ★★★★ | 2 |
| M15 | GameEvent + Page | P0 | ★★★ | 2 |
| M16 | MessageBox + Choice | P0 | ★★★ | 2 |
| M17 | Character data | P0 | ★ | 2 |
| M18 | Validator service + `rpgf validate` | P0 | ★★★ | 2 |
| M19 | Debug panel | P1 | ★ | 2 |
| M20 | Event Inspector (xem → chỉnh nhanh) | P0 | ★★★ | 2 → 5A |
| M21 | Trigger touch/autorun/parallel | P0 | ★★ | 3 |
| M22 | Common event, lệnh map/entity | P1 | ★★ | 3 |
| M23 | NPC movement pattern (RNG có seed) | P1 | ★★ | 3 |
| M24 | Quest | P1 | ★★★ | 3 |
| M25 | Save (khi rảnh + autosave) | P1 | ★★ | 3 |
| M26 | State Preset + Story Test | P1 | ★★★ | 3 |
| M27 | Play from here | P1 | ★★ | 3 |
| M28 | Database Dock | P1 | ★★ | 3 → 5A |
| M29 | Map Overlay + cell picker | P1 | ★★ | 3 → 5A |
| M30 | Refs service + `rpgf query/refs` | P1 | ★★ | 3 |
| M31 | Move (AStarGrid2D) + wait_for | P1 | ★★★ | 4 |
| M32 | Camera, Screen FX, Emote, Animation | P1 | ★★ | 4 |
| M33 | Skip point | P1 | ★★ | 4 |
| M34 | Audio | P1 | ★ | 4 |
| M35 | Script Editor (tô màu, autocomplete, lỗi, xem trước) | P0 | ★★★★ | 5A |
| M36 | Validator Panel | P1 | ★★ | 5A |
| M37 | Localization (line ID, CSV) | P2 | ★★ | 5A |
| M38 | UI người chơi (title, pause, quest log, save/load, options) | P1 | ★★ | 5A |
| M39 | CLI tạo nội dung (`new`, `add-event`, `edit-event`, `rename`, `docs`, `screenshot`) | P1 | ★★★ | 5A |
| M40 | AI workflow (agent nội dung, skills, `ai_requests`, Git branch) | P2 | ★★ | 5B |
| M41 | Demo + tài liệu + đóng gói | P1 | ★★★ | 6 |
| M42 | Mở rộng (xem Phase 7) | P3 | ★★–★★★★★ | 7 |
| M43 | **Phân phối addon:** plugin tự đăng ký, smoke test, phiên bản, release (subtree + zip) | P0 | ★★ | 0 → 6 |

---

## 7. Lộ trình theo phase

> **Ước lượng** tính theo khối lượng công việc (1 người, part-time). Vì phần lớn code do agent viết, thời gian thật phụ thuộc chủ yếu vào **tốc độ review và quyết định của bạn ở mỗi Gate**. Mỗi phase kết thúc bằng **một bản chơi được**, một **Gate** và một **ghi chú học tập** (`docs/learn/phase-N.md`).

```
Phase:  0     1     2           3       4      5A         5B    6      7
Tuần:  [1-2][--2--][----4-5----][--3--][-2-3-][---4-5---][1-2][-2-3-][ … ]
Tổng Phase 0–6 ≈ 19–25 tuần (ước lượng lạc quan, xem Phạm vi MVP bên dưới)
```

> **Quy trình mỗi phase** (chi tiết ở `docs/AGENT_TEAM.md` §4): planner → architect ∥ tools-ux → (developer → architect review → tester)* → content-designer viết nội dung cho Gate → architect viết ghi chú học tập → **Gate: người dùng duyệt**.

> **Phạm vi MVP:** **Gate 3 (vertical slice) là MVP.** Phase 4 trở đi là mở rộng theo sức. Ở 5A, task hoặc phần task đánh dấu *(mở rộng)* chỉ làm khi còn sức. Điểm nghẽn thật là người dùng (vừa viết story, vừa đóng vai GD, vừa duyệt Gate), nên mỗi Gate nên giữ nhỏ. Ở Phase 0–1, agent chính kiêm việc của planner để tiết kiệm token (AGENT_TEAM §2).

---

### 7.0. Luồng song song — Thiết kế thế giới & story

**Ý tưởng:** người dùng (vai GD) thiết kế game thật **song song** với framework. **Chương 1** của game được dùng làm nội dung kiểm chứng ở các Gate, thay cho nội dung mẫu. Lợi ích: framework được thử trên nhu cầu thật; đến Phase 6, chương 1 đã hoàn thiện và chuyển sang repo game riêng.

**Phân vai:**
- **Người dùng:** viết thiết kế và kịch bản (`game/story/`), duyệt nội dung.
- **`rpgf-content-designer`:** chuyển kịch bản sang `.rps`, data và story test; báo chỗ kịch bản vượt khả năng framework.
- **`rpgf-artist`** (tùy chọn): asset placeholder theo đặc tả asset (P1-11).

**Phương án dự phòng:** nếu một mốc story chưa sẵn sàng đúng lúc, content-designer dùng **nội dung mẫu** (Mira, rương, quest ngôi làng) cho Gate đó. **Framework không bao giờ phải chờ story.**

| Mốc | Cần xong trước | Bàn giao (`game/story/`) | Dùng cho |
|---|---|---|---|
| **ST-0 Nền tảng** | Gate 0 | `world.md` (bối cảnh, tông), `characters.md` (nhân vật chính, vai trò), `outline.md` (cốt truyện chính theo chương), **phạm vi chương 1**, danh sách **cờ cốt truyện** dự kiến | Kiểm tra phạm vi (bên dưới) |
| **ST-1 Không gian chương 1** | giữa Phase 1 | Sơ đồ địa điểm chương 1 (map nào nối map nào, cửa ở đâu), hướng art (pixel hay sprite thường, tile 16 hay lớn hơn) | P1-10 (2 map đầu), P1-11 (đặc tả asset) |
| **ST-2 Kịch bản Gate 2** | trước khi duyệt P2-04 | `ch1/*.md`: 2 map, 2–3 NPC, hội thoại có lựa chọn và cờ, dạng screenplay | Ví dụ thật để chốt ngữ pháp RPG Script; nội dung Gate 2 |
| **ST-3 Quest chương 1** | giữa Phase 3 | Quest chương 1: các bước, điều kiện hoàn thành, NPC liên quan | Nội dung Gate 3 |
| **ST-4 Cutscene chương 1** | giữa Phase 4 | 1–2 cutscene: ai đi đâu, thoại, cảm xúc, trạng thái sau cảnh | Nội dung Gate 4 |
| **ST-5 Chương 1 đầy đủ** | trong Phase 5A | Phần còn lại của chương 1 | Kịch bản S1–S5 (Gate 5A) làm trên nội dung chương 1; một phần giao cho AI ở Gate 5B |
| **ST-6 Hoàn thiện** | Phase 6 | Chương 1 chơi được từ đầu đến cuối | P6-01, P6-08 (chuyển sang repo game) |

**Kiểm tra phạm vi (ở ST-0, lặp lại mỗi mốc):** framework v1 có hội thoại, lựa chọn, biến/cờ, quest, chuyển map, cutscene, save. **Chưa có:** combat, affinity, thời gian trong ngày, inventory. Nếu chương 1 **bắt buộc** cần một tính năng chưa có → báo agent chính để đưa task đó lên sớm hơn (người dùng quyết định). Nếu chỉ là "có thì hay" → thay bằng cờ cốt truyện.

**Định dạng kịch bản (screenplay)** gần với RPG Script để chuyển đổi dễ:
```
## Cảnh: Nhà Mira — lần đầu gặp            (map: mira_house, NPC: mira)
Điều kiện: chưa có cờ đã_gặp_mira
Mira (vui): Cậu quay lại rồi!
  > Hỏi về ngôi làng        [chỉ khi quest làng < bước 2]
      Mira: Làng này cũ lắm…
      → quest làng: sang bước tiếp
  > Tạm biệt
→ đặt cờ: đã_gặp_mira
```

---

### Phase 0 — Nền móng (≈ 1–2 tuần)

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P0-01 | `git init`; `.gitignore` chỉ bỏ qua `.godot/`, `build/` và file rác của OS; **commit cả `*.import` và `*.uid`** (Godot 4.4+ dùng `.uid` làm ID ổn định cho script/shader); `.gitattributes` với `* text=auto eol=lf`; README | M01 | — | Commit đầu tiên; clone mới rồi chạy `--import` không làm `git status` có thay đổi |
| P0-02 | Tạo project Godot 4.7; `RpgSettings` (`tile_size = 16`, kiểu lọc texture, độ phân giải gốc, autosave bật/tắt) | M01 | P0-01 | Đổi cấu hình không cần sửa code |
| P0-03 | Cấu trúc `addons/rpg_core`, `game/`, `tests/`, `tools/`, `docs/`; `plugin.cfg` (version `0.1.0`); **`plugin.gd` tự đăng ký** các autoload rỗng có tiền tố `Rpg` bằng `ensure_registered()` idempotent trong `_enter_tree()`, gỡ khi tắt plugin (ADR-16) | M01, M04, M43 | P0-02 | Bật/tắt plugin thì autoload được thêm/gỡ; bật plugin bằng cách sửa `project.godot` (không qua UI) rồi chạy `--import` cũng có đủ autoload; gọi `ensure_registered()` hai lần không tạo thay đổi |
| P0-04 | Cài **GUT**, viết 1 test mẫu, chạy được headless | M01 | P0-03 | Lệnh test trả mã thoát đúng |
| P0-05 | Input action mặc định có tiền tố (`rpg_move_up`, `rpg_confirm`, `rpg_cancel`, `rpg_menu`, `rpg_debug`, `rpg_skip`…) do **`ensure_registered()` thêm nếu chưa có**, không ghi đè action project đã tùy chỉnh. Bàn phím + gamepad; chuột cho UI | M01, M43 | P0-03 | Bật plugin trong project trắng là có đủ action |
| P0-06 | **Spike kỹ thuật** (ghi kết quả vào `docs/learn/spike-phase0.md`): (a) autoload có được nạp khi chạy `godot -s`, và `class_name` có dùng được trong clone mới (chưa có `.godot/`) sau khi chạy `--import`; (b) custom importer chạy được với `--headless --import`; (c) web export single-thread chạy được; (d) service không cần `EditorInterface`; **(e) importer chỉ lưu source + AST thuần:** lưu một `RpgScript` có AST lồng nhau, load lại, so sánh bằng nhau; xác nhận object `RefCounted` đặt trong resource bị mất khi lưu; **(f) `ensure_registered()`** chạy trong `_enter_tree()` khi plugin được bật bằng cách sửa `project.godot` (như smoke test) và khi addon có thêm autoload mới; **(g) đồng hồ ảo:** một `wait 2.0` ở chế độ fast-forward xong ngay mà vẫn giữ thứ tự sự kiện | M01, M03 | P0-04 | Có kết luận cho từng mục; ADR được chỉnh nếu cần |
| P0-07 | Khung CLI `rpgf.gd`: `--help`, `version`, mã thoát (0 = OK, 1 = lỗi), `--json`. Entry dùng **`preload`** cho các script phụ thuộc, không dựa vào class cache toàn cục | M03 | P0-06 | Chạy headless trong clone mới (sau `--import`), trả JSON hợp lệ |
| P0-08 | Đội agent: các file `.claude/agents/rpgf-*.md`, file `CLAUDE.md` ở gốc (xem AGENT_TEAM §8) | M02 | — | Agent chính gọi được từng agent |
| P0-09 | Architect: tách ADR-01..16 thành file; viết `CONVENTIONS.md` (gồm quy tắc tiền tố và "không tham chiếu ra ngoài addon") | M02 | P0-08 | — |
| P0-10 | **Vòng chạy thử** của đội: planner → developer (1 task nhỏ) → architect review → tester | M02 | P0-07..09 | Quy trình chạy trọn một vòng |
| P0-11 | **Smoke test v0** (`tools/smoke_test/`): tạo project trắng tạm thời, chép `addons/rpg_core`, bật plugin, chạy headless; kèm kiểm tra tĩnh: không có `res://` trỏ ra ngoài `addons/rpg_core/`, mọi `class_name` có tiền tố `Rpg` | M43 | P0-03, P0-06 | Chạy bằng một lệnh, trả mã thoát 0 |
| P0-12 | **CI** (GitHub Actions): tải Godot 4.7, `--import`, GUT, `rpgf validate`, smoke test trên mỗi push và PR, chạy từ clone sạch | M01, M43 | P0-04, P0-07, P0-11 | PR hiện trạng thái CI; CI đỏ thì không merge |

**🏁 Gate 0:** `main.tscn` chạy; test pass headless; `rpgf --help` chạy; spike có kết luận; **smoke test pass**; **CI xanh**; đội agent đã chạy một vòng.

---

### Phase 1 — Thế giới đi được (≈ 2 tuần)

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P1-01 | `InputRouter`: `push/pop`, chỉ consumer trên cùng nhận input | M05 | P0-05 | Unit test |
| P1-02 | `GridMover`: đi 1 ô bằng Tween, 4 hướng, giữ phím đi liên tục, tốc độ chỉnh được; **ô lấy từ `RpgSettings`** | M06 | P0-02 | Unit test chạy với `tile_size` 16 và 32 |
| P1-03 | `Character`: animation theo hướng, `face(dir)` | M06 | P1-02 | — |
| P1-04 | Passability từ Custom Data `walkable` | M07 | P1-02 | Không đi xuyên tường |
| P1-05 | Occupancy + `layer` (BELOW đi qua được, SAME chặn, ABOVE vẽ trên đầu) | M07 | P1-04 | Không xuyên NPC; đi qua được thảm cửa |
| P1-06 | `Player` + probe ô trước mặt + **dấu nhắc tương tác** (UX-P01) | M08 | P1-01, P1-03 | Dấu nhắc hiện khi đứng trước vật tương tác được |
| P1-07 | `CameraRig`: follow, giới hạn theo map | M09 | P1-06 | Không thấy vùng ngoài map |
| P1-08 | `Main` bền vững; **map registry** (`map_id` → scene); `MapManager.transfer(map_id, spawn_id, dir)` có fade | M10 | P1-06 | Đổi map không hủy Player/UI |
| P1-09 | `SpawnPoint`; cửa tạm (thay bằng event ở Phase 3) | M10 | P1-08 | — |
| P1-10 | 2 map đầu tiên **theo bản phác map chương 1** (ST-1); tileset placeholder nếu chưa có art | — | P1-04 | — |
| P1-11 | **Đặc tả asset** (`docs/api/assets.md`): quy ước TileSet (custom data `walkable`), định dạng sprite sheet nhân vật (số hướng, số frame), portrait — để làm art song song | M06, M07 | P1-03, P1-04 | Artist/người dùng làm được asset đúng chuẩn mà không hỏi lại |
| P1-12 | `RpgSettings` thêm **đường dẫn nội dung** (thư mục maps, scripts, data, presets); map registry đọc từ đó | M43 | P1-08 | Đổi đường dẫn trong settings, game vẫn chạy |
| P1-13 | Smoke test v1: project trắng + plugin + **một map mẫu từ `templates/`** chạy được và di chuyển được (headless) | M43 | P0-11, P1-12 | — |

**🏁 Gate 1:** đi qua lại 2 map; không xuyên tường/NPC; tìm trong code không thấy hằng số pixel nào viết cứng; smoke test v1 pass.

---

### Phase 2 — RPG Script, lõi logic & hội thoại (≈ 4–5 tuần) ⚠️ RỦI RO CAO NHẤT

**Mục tiêu:** NPC nói chuyện bằng script; câu chuyện đổi theo biến. **Ngữ pháp RPG Script và Command Registry được chốt ở phase này.**

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P2-01 | `GameState`: biến toàn cục, biến cục bộ (`map_id/event_id/name`), signal `changed`, `to_dict/from_dict` | M11 | P0-03 | Unit test |
| P2-02 | **Variable DB** (`game/data/variables.tres`): tên, kiểu, mặc định, mô tả, nhóm; biến tích hợp `player.name` | M11 | P2-01 | Khởi tạo state từ DB; truy cập biến lạ thì báo lỗi |
| P2-03 | **Expression parser**: literal, `var`, `self.x`, `quest.id.stage/state`, so sánh, `+ -`, `and/or/not`, ngoặc; báo lỗi kèm vị trí | M12 | P2-01 | Unit test, gồm cả các trường hợp lỗi |
| P2-04 | **Đặc tả RPG Script v1** (`docs/api/rpg-script.md`): `event/page/when/trigger/sprite`, câu thoại, `say`, `choice … if`, `if/elif/else`, `set`, `wait`, `call`, `label/jump`, `end`, comment, `#line:`; chốt các điểm ở [§4.3](#43-điểm-thiết-kế-cần-chốt-ở-p2-04). Ví dụ trong đặc tả **viết lại từ kịch bản ST-2** (nếu đã có) | M13 | P2-03 | Architect và người dùng duyệt; kịch bản ST-2 viết lại được bằng cú pháp này |
| P2-05 | Lexer + Parser `.rps` → AST thuần (Dictionary/Array), rồi bước compile AST → `RpgCommand` (có cache); lỗi kèm dòng/cột | M13 | P2-04, P2-07 | Unit test mọi cấu trúc; AST lưu bằng `ResourceSaver` rồi load lại vẫn giống hệt |
| P2-06 | `RpsImporter` (`EditorImportPlugin`, **do `plugin.gd` đăng ký**): validate rồi lưu `RpgScript` (source + AST thuần, **không** lưu command); tự import lại khi sửa file; chạy được với `--headless --import` | M13, M43 | P2-05 | Sửa `.rps`, chạy game thấy thay đổi; importer hoạt động trong smoke test |
| P2-07 | `EventCommand` + **Command Registry** (từ khóa, schema tham số, docs) | M14 | — | Parser lấy schema từ registry |
| P2-08 | `Interpreter` (await, call stack, label/jump, stop) + `InterpreterHub` (main + parallel) + `UiPort` (thật/giả) + **đồng hồ ảo `RpgClock`** (thời gian thật / fast-forward, ADR-13) | M14 | P2-07 | Unit test chạy headless với UI giả; hội thoại có `wait` và typewriter chạy xong < 100 ms ở chế độ fast-forward |
| P2-09 | `GameEvent` (`@tool`): tự sinh `event_id` (sinh lại khi phát hiện trùng do duplicate node, §4.3), `script_file` + `entry`, `layer`, `refresh()` khi state đổi | M15 | P2-06, P2-01 | Đổi biến thì page đổi ngay |
| P2-10 | Trigger `talk`: confirm → probe → chạy page; NPC quay về phía player | M15 | P2-08, P2-09 | — |
| P2-11 | **Character data** (`game/data/characters/*.tres`): id, tên hiển thị, portrait theo biểu cảm, màu tên | M17 | — | — |
| P2-12 | `MessageBox`: typewriter, tên, portrait, `{var}`, `[wait]`, `[speed]`; tốc độ chữ trong cấu hình | M16 | P2-11 | Ổn với câu dài nhiều trang |
| P2-13 | `ChoiceList`: lựa chọn ẩn theo điều kiện; bàn phím, gamepad, chuột | M16 | P2-03 | — |
| P2-14 | Lệnh bộ 1: câu thoại/`say`, `choice`, `set`, `if`, `wait`, `call`, `label/jump`, `end` | M14 | P2-08, P2-12, P2-13 | Mỗi lệnh có test |
| P2-15 | `ValidatorService` v1 + `rpgf validate --json`: lỗi cú pháp, biến/nhân vật/nhãn không tồn tại, trùng `event_id`/`map_id`, file nhị phân | M18 | P2-05, P2-02 | JSON theo AI-04: `file, line, col, code, severity, message, fix_hint`; thiếu `#line:` chỉ là cảnh báo |
| P2-16 | Debug panel (F9): xem/sửa biến, teleport | M19 | P2-01, P1-08 | — |
| P2-17 | **Event Inspector v1 (chỉ xem):** danh sách page có ★ (page đang active), điều kiện ✓/✗ theo state, tóm tắt lệnh, nút "Mở script tại dòng" | M20 | P2-09 | Hiểu event làm gì mà không mở script |
| P2-18 | `rpgf docs` v1: sinh `docs/reference/` (lệnh, biểu thức, cú pháp) từ Command Registry, để content-designer đọc được từ Gate 2 | M39 | P2-07, P2-14 | `docs/reference/` khớp registry; tester kiểm tra không lệch code |
| P2-19 | `rpgf lines [--fix]`: kiểm tra và tự gắn `#line:` ID còn thiếu, không đổi ID đã có | M37 | P2-05 | Chạy hai lần liên tiếp thì lần sau không đổi gì |

**🏁 Gate 2:** nội dung **ST-2 của chương 1** (hoặc nội dung mẫu) chạy được, và tối thiểu có: NPC A hỏi → chọn một lựa chọn → NPC B ở map khác nói câu khác. Toàn bộ viết bằng `.rps`; `rpgf validate` báo 0 lỗi. `rpgf-content-designer` viết script chỉ bằng cách đọc `docs/api/rpg-script.md`.

---

### Phase 3 — Tiến trình, Save & công cụ chơi thử (≈ 3 tuần)

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P3-01 | Trigger `touch` (player bước lên/vào), `autorun` (khóa input), `parallel` (không lưu, khởi động lại khi vào map) | M21 | P2-10 | — |
| P3-02 | Lệnh: `transfer`, `place` (tạm thời), `erase` (tạm thời), `face`, `fade` cơ bản (out/in, dùng khi chuyển map) | M22 | P1-08 | Cửa là event; rương nhớ trạng thái qua `self.opened` |
| P3-03 | `common` trong script + `call common` | M22 | P2-08 | Gọi lồng nhau được |
| P3-04 | `MovementPattern` (đứng yên, đi ngẫu nhiên trong vùng, route lặp); dừng khi được nói chuyện; **RNG có seed** | M23 | P1-05 | Chạy lại cùng seed cho cùng kết quả |
| P3-05 | **Quest** (`game/data/quests/*.tres`): id, title, stages {id, mô tả, `complete_when` (biểu thức), `on_complete` (tham chiếu script, **xếp hàng như autorun, chỉ chạy khi rảnh**)}. `QuestManager` kiểm tra khi state đổi, không tự chạy lệnh (ADR-10). Lệnh `quest start/advance/complete/fail` | M24 | P2-03 | Quest tự sang stage khi đủ điều kiện |
| P3-06 | **SaveManager**: `can_save()` (rảnh), save thủ công, **autosave** khi event `talk`/`autorun` kết thúc (có thể tắt), nếu lúc đó chưa rảnh (ví dụ event kết thúc bằng `transfer`) thì **hoãn** tới khi rảnh; 3 slot + 1 autosave; `save_version` | M25 | P2-01 | Save rồi load khôi phục đúng map, vị trí, biến, quest; autosave sau event kết thúc bằng `transfer` lưu đúng map mới |
| P3-07 | UI save/load tạm + lệnh `save_menu`; nút save bị mờ kèm lý do khi đang bận (UX-P05) | M25 | P3-06 | — |
| P3-08 | **State Preset** (`game/data/presets/*.json`): lưu từ Debug Panel; `rpgf preset save/list/show`. Khi chạy headless, `preset save` lấy state từ **trạng thái cuối của một story test** (`--from-story <file>`) hoặc từ preset khác cộng thay đổi (`--base <preset> --set var=value`) | M26 | P3-06 | — |
| P3-09 | **Story Test** (`tests/story/*.story.json`) + `rpgf story-test --json` | M26 | P2-08, P3-08 | Story test của Gate 3 chạy headless < 5 s (fast-forward, ADR-13); bước `choose` dùng `#line:` ID hoặc index, không dùng chữ hiển thị |
| P3-10 | **Play from here**: chạy tại map, ô hoặc event đang chọn, kèm preset | M27 | P3-08 | ≤ 2 click |
| P3-11 | Database Dock v1: danh sách Variables (số chỗ dùng), Characters, Quests; mở file | M28 | P2-02, P3-05 | — |
| P3-12 | `RefsService` + `rpgf query`, `rpgf refs` | M30 | P2-15 | Đếm đúng chỗ dùng trong `.rps` và quest |
| P3-13 | Map Overlay v1: icon theo trigger, vùng touch, spawn, cảnh báo trùng ô | M29 | P2-09 | — |
| P3-14 | Smoke test v2: project trắng + plugin + script, data, preset mẫu từ `templates/` → `rpgf validate` 0 lỗi và 1 story test mẫu pass | M43 | P1-13, P3-09 | Chạy trong mỗi vòng test từ đây |

**🏁 Gate 3 — Vertical slice:** quest **ST-3 của chương 1** (hoặc mẫu), tối thiểu bao phủ: quest 3 bước qua 2 map: nói chuyện → nhặt vật (biến cục bộ) → trả lại → quest hoàn thành → mở hội thoại mới. Save khi đang tự do di chuyển và autosave sau hội thoại đều load lại đúng. Story test của toàn bộ slice pass headless.

---

### Phase 4 — Cutscene (≈ 2–3 tuần)

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P4-01 | `move <ai> to (x,y)` (tìm đường bằng `AStarGrid2D`) và `move <ai> up 3, left 2`; tùy chọn `nowait`; `speed <ai> <mức>`, `through <ai> on/off` (đi xuyên vật cản) | M31 | P1-05 | — |
| P4-02 | `wait_for <ai…>` | M31 | P4-01 | 3 nhân vật đi song song rồi đồng bộ |
| P4-03 | Camera: `camera pan/follow/shake` | M32 | P1-07 | Pan xong trả camera về player |
| P4-04 | `fade` đầy đủ (màu, thời gian; bản cơ bản có từ P3-02), `tint`, `flash`, `letterbox` | M32 | — | — |
| P4-05 | `emote <ai> "<loại>"` | M32 | — | Bám theo nhân vật đang đi |
| P4-06 | `play_anim <node> <anim>` (AnimationPlayer) cho cảnh dựng tay | M32 | — | — |
| P4-07 | Audio: `bgm`, `bgs`, `se`, crossfade; BGM hiện tại lưu vào save | M34 | — | — |
| P4-08 | **`skip_point`** (ADR-14): **giữ** phím skip (~0,5 s) trong `cutscene` → hủy chuyển động, nhảy tới nhãn; validator nhắc khi cutscene thiếu `skip_point` | M33 | P4-01..07 | Skip ở mọi thời điểm cho cùng trạng thái cuối |
| P4-09 | Cutscene **ST-4 của chương 1** (hoặc mẫu) + story test (xem hết và skip giữa chừng ra cùng state) | — | P4-08, P3-09 | — |
| P4-10 | **Cell picker** trong Map Overlay: click ô thì copy `(x,y)` để dán vào script | M29 | P3-13 | — |
| P4-11 | Lệnh `play cutscene <tên>` và quy tắc khởi chạy cutscene (§4.3) | M33 | P2-08 | Cutscene chạy một lần từ event `autorun`; story test bắt đầu được từ một cutscene |

**🏁 Gate 4:** cutscene 3 nhân vật, có camera, emote, nhạc; skip ở bất kỳ thời điểm nào cũng ra cùng trạng thái cuối; autosave sau cutscene đúng.

---

### Phase 5A — Tool cho GD & UI người chơi (≈ 4–5 tuần)

Yêu cầu chi tiết: `docs/TOOL_UX.md`. Đặc tả từng tool do `rpgf-tools-ux` viết ở `docs/ux/` trước khi developer bắt tay.

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P5-01 | **Script Editor** (UX-T02). **Bước 1 (bắt buộc):** mở `.rps` trong script editor có sẵn của Godot, tô màu bằng `EditorSyntaxHighlighter`, lỗi từ validator khi lưu (kiểm tra khả thi ở đầu 5A). **Bước 2 *(mở rộng)*:** panel riêng có autocomplete (từ khóa, biến, nhân vật, quest, nhãn, lệnh trong registry), lỗi hiện khi gõ, nhảy tới nhãn | M35 | P2-15 | Kịch bản S4 đạt thời gian mục tiêu |
| P5-02 | **Xem trước hội thoại** (UX-T03) với State Preset | M35 | P5-01, P3-08 | — |
| P5-03 | "▶ Chạy" từ một event hoặc một dòng script | M35 | P3-10 | — |
| P5-04 | *(mở rộng)* **Event Inspector v2 (chỉnh nhanh)**: chọn `entry` từ dropdown, sprite, layer, movement; nút "Tạo script mẫu" | M20 | P2-17 | Kịch bản S1, S2 đạt thời gian mục tiêu |
| P5-05 | *(mở rộng)* **Map Overlay v2**: đường chuyển map, bộ lọc theo biến/quest/nhân vật, nút "+ NPC/Cửa/Rương/Vùng" (tạo node + script mẫu) | M29 | P3-13 | — |
| P5-06 | *(mở rộng)* **Database Dock v2**: tạo/sửa biến, nhân vật, quest tại chỗ; **đổi tên biến** cập nhật mọi script (`rpgf rename`) | M28 | P3-11, P3-12 | Đổi tên xong validator 0 lỗi |
| P5-07 | **Validator Panel** (UX-T07): lọc, Đi tới, chạy khi lưu; dùng chung service với CLI | M36 | P2-15 | Kết quả trùng `rpgf validate` |
| P5-08 | Undo/Redo cho các thao tác tool trên scene và resource (`EditorUndoRedoManager`) | M20 | P5-04 | Ctrl+Z hoàn tác được |
| P5-09 | Localization: xuất/nhập CSV (`rpgf i18n`), lệnh `language`, đổi ngôn ngữ lúc chạy (`rpgf lines` đã có từ P2-19) | M37 | P2-19 | Chèn thêm câu không làm lệch bản dịch |
| P5-10 | UI người chơi: Title, Pause, Quest Log, Save/Load, Options (âm lượng, tốc độ chữ, tự chạy chữ, ngôn ngữ); lệnh `menu` | M38 | P3-06 | Dùng hoàn toàn bằng bàn phím, gamepad, chuột |
| P5-11 | CLI tạo nội dung: `rpgf new var/character/quest/script`, `add-event`, `edit-event` (`ContentService`, sau này Map Overlay v2 dùng chung) | M39 | P3-13 | Event tạo bằng CLI mở trong editor không cảnh báo |
| P5-12 | `rpgf docs` v2: thêm Variable DB, JSON schema của kết quả `--json` (AI-04) và của story test | M39 | P2-18 | `docs/reference/` khớp với code |
| P5-13 | `rpgf screenshot` (map; hoặc một câu thoại + preset) — *P2, có thể bỏ* | M39 | P3-08 | — |
| P5-14 | Nhãn tool tiếng Việt/Anh; icon và màu theo nhóm lệnh | M20 | P5-04 | — |

**🏁 Gate 5A:** **bạn (vai GD)** hoàn thành kịch bản S1–S5 (`TOOL_UX.md` §4) **trên nội dung chương 1** trong thời gian mục tiêu, không viết GDScript. Bước nào cần tool *(mở rộng)* chưa làm thì GD dùng lệnh CLI tương ứng (`rpgf add-event`, `rpgf new`), mục tiêu thời gian giữ nguyên. `rpgf-content-designer` làm cùng kịch bản chỉ bằng CLI và file text (kiểm tra Parity). Validator 0 lỗi.

---

### Phase 5B — AI agent làm thay GD (≈ 1–2 tuần)

**Không bắt buộc:** framework vẫn đầy đủ khi không dùng AI. Review dựa trên **Git** (không làm panel riêng trong editor).

| ID | Task | Module | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|---|
| P5B-01 | Đóng gói agent nội dung (bản dành cho người dùng framework) vào `addons/rpg_core/ai/`; lệnh `rpgf ai-install` chép vào `.claude/` của project game | M40 | Gate 5A | Cài vào project trắng của smoke test bằng 1 lệnh |
| P5B-02 | Skills: `rpg-new-npc`, `rpg-write-dialogue`, `rpg-new-quest`, `rpg-new-cutscene`, `rpg-playtest`, `rpg-review-content` | M40 | P5-11, P5-12 | Mỗi skill có ví dụ chạy thành công trên demo |
| P5B-03 | Luồng yêu cầu: GD ghi `game/ai_requests/<id>.md` → AI làm trên **branch `ai/<id>`** → ghi `<id>.result.md` (đã đổi gì, kết quả validate/test, câu hỏi) → GD xem diff rồi merge hoặc bỏ | M40 | P5B-01 | Có template và một ví dụ trọn vẹn |
| P5B-04 | Ranh giới quyền: agent nội dung chỉ ghi `game/scripts`, `game/data`, `tests/story`, `game/ai_requests` và scene qua CLI. Hướng dẫn kèm hook kiểm tra (tùy chọn) | M40 | P5B-01 | — |
| P5B-05 | Hướng dẫn "Làm việc với AI" cho GD | M40 | P5B-02 | — |

**🏁 Gate 5B:** GD viết yêu cầu cho **một NPC phụ và một quest phụ của chương 1** (ví dụ: *"Thêm NPC bà Tư ở chợ, có quest tìm mèo 3 bước, chỉ mở sau khi xong quest ngôi làng"*). AI làm trên branch riêng; validator 0 lỗi; story test mới pass; GD xem diff và merge.

---

### Phase 6 — Hoàn thiện chương 1, tài liệu, release (≈ 2–3 tuần)

| ID | Task | Phụ thuộc | Tiêu chí hoàn thành |
|---|---|---|---|
| P6-01 | **Hoàn thiện chương 1** (ST-6), quy mô tối thiểu: 3–4 map, 4–5 NPC, 3 quest, 2 cutscene. Ít nhất 1 NPC + 1 quest do AI làm qua skills | Phase 5B | Chơi hết không lỗi; quest nào cũng có story test |
| P6-02 | Ghi lại "chỗ phải hack" khi làm demo → backlog | P6-01 | Mỗi hack được xử lý hoặc chuyển vào Phase 7 |
| P6-03 | Hiệu năng cơ bản: parallel chỉ chạy trên map hiện tại; profile map lớn nhất | P6-01 | Không giật khi chơi demo |
| P6-04 | Tài liệu: Getting Started (cài addon bằng subtree hoặc zip), RPG Script Reference, viết lệnh mới, hướng dẫn tool cho GD, Làm việc với AI, **chính sách phiên bản** (thay đổi nào là breaking); **tổng hợp `docs/learn/`** | Phase 5B | — |
| P6-05 | Getting Started thử trên project trắng (smoke test làm theo tài liệu, không dùng script) | P6-04 | Theo Getting Started 30 phút có NPC biết nói |
| P6-06 | Export Windows + Web | P6-01 | Build chạy được |
| P6-07 | **Quy trình release** (`tools/release/`): cập nhật `CHANGELOG.md` + version trong `plugin.cfg` → tag `vX.Y.Z` → cập nhật branch `addon` bằng `git subtree split --prefix=addons/rpg_core` → tạo `rpg_core-vX.Y.Z.zip` | P6-05 | Phát hành `v1.0.0` bằng một lệnh |
| P6-08 | **Tách game thật sang repo riêng:** tạo project game mới, gắn addon qua `git subtree add` từ branch `addon`, chuyển nội dung chương 1 (`game/`) sang; thử cập nhật addon một lần bằng `git subtree pull` | P6-07 | Game chạy trong repo mới; cập nhật addon không xung đột |

**🏁 Gate 6 — Framework v1.0:** đã phát hành `v1.0.0`; game thật chạy trong repo riêng với addon gắn qua subtree.

---

### Phase 7 — Mở rộng (tùy chọn)

| ID | Tính năng | Độ khó | Ghi chú |
|---|---|---|---|
| P7-01 | **Social progression / affinity** | ★★ | Điểm mở rộng đã chừa: biến `int` cho từng nhân vật + bảng rank trong Character data + hàm biểu thức `rank(mira)` + lệnh `affinity` |
| P7-02 | Touch input | ★★ | Chạm để đi (AStarGrid2D có sẵn), nút ảo |
| P7-03 | Trigger `event_touch` (NPC chạm vào player) | ★ | |
| P7-04 | Backlog hội thoại; tua nhanh câu đã đọc | ★★ | |
| P7-05 | Đổi phím trong game | ★★ | |
| P7-06 | Save giữa hội thoại/cutscene | ★★★★ | Cần serialize interpreter |
| P7-07 | Migration save giữa các phiên bản | ★★ | |
| P7-08 | GUI ghép điều kiện; ghi route bằng click; sơ đồ luồng quest | ★★★ | |
| P7-09 | AI Assist Panel trong editor | ★★★ | Hiện đang dùng Git thay thế |
| P7-10 | Dialogue graph editor (`GraphEdit`) | ★★★★ | |
| P7-11 | Thời gian trong ngày / lịch trình NPC | ★★★–★★★★★ | |
| P7-12 | Inventory / key items, followers, codex | ★★ | |
| P7-13 | Pixel movement | ★★★★ | |

---

## 8. Danh mục lệnh RPG Script theo phase

| Nhóm | Phase 2 | Phase 3 | Phase 4 | Phase 5A+ |
|---|---|---|---|---|
| **Cấu trúc** | `event`, `page`, `when`, `trigger talk/none`, `sprite`, `label`, `#line:` | `trigger touch/autorun/parallel`, `common` | `cutscene`, `skip_point` | — |
| **Flow** | `if/elif/else`, `jump`, `call`, `end`, `wait` | `call common` | `wait_for`, `play cutscene` | — |
| **Thoại** | `<id nhân vật> [biểu cảm]: …`, `say`, `choice … if` | — | — | — |
| **State** | `set var = expr`, `set self.x = expr` | — | — | — |
| **Map/Entity** | — | `transfer`, `place`, `erase`, `face` | `move`, `speed`, `through` | — |
| **Camera/Screen** | — | `fade` (dùng khi chuyển map) | `camera`, `tint`, `flash`, `letterbox`, `emote`, `play_anim` | — |
| **Audio** | — | — | `bgm`, `bgs`, `se` | — |
| **Quest** | — | `quest start/advance/complete/fail` | — | — |
| **System** | — | `save_menu` | — | `menu`, `language` |

**Biểu thức (Phase 2):** literal, biến, `self.x`, `player.name`, `quest.<id>.state/stage`, `== != < <= > >=`, `and or not`, `+ -`. **Phase 7:** `rank(<nhân vật>)`.

---

## 9. Chiến lược kiểm thử

| Tầng | Công cụ | Nội dung | Khi nào |
|---|---|---|---|
| Unit | GUT (headless) | Lexer, parser, expr, GameState, interpreter (UI giả), save, services | Mỗi task |
| Integration | GUT scene test | Event trigger, transfer, quest, save/load, cutscene | Cuối mỗi phase |
| Story test | `rpgf story-test` (headless, có seed, đồng hồ ảo fast-forward) | Kịch bản chơi từ góc nhìn người chơi; quest nào cũng có ít nhất 1 | Từ Phase 3, mỗi vòng test |
| Nội dung | `rpgf validate` | Cú pháp, biến, nhân vật, nhãn, ID, file nhị phân | Mỗi lần sửa nội dung; trước build |
| Hình | Web export trong browser hoặc `rpgf screenshot` | Bố cục UI, hộp thoại | Khi có thay đổi UI |
| Thủ công | Debug panel + checklist | Spam phím, các trường hợp biên của input | Mỗi Gate |
| Trải nghiệm tool | Kịch bản S1–S5 do **người dùng** thực hiện | Tool cho GD | Gate 5A |
| Parity | `rpgf-content-designer` làm S1–S5 bằng CLI/text | AI làm được như GD | Gate 5A, 5B |
| **Smoke test addon** | `tools/smoke_test/` (project trắng + plugin) | Addon tự đứng được: tự đăng ký, không tham chiếu ra ngoài, tiền tố `Rpg` | Từ Phase 0, mỗi vòng test |
| **CI** | GitHub Actions (P0-12) | Clone sạch → `--import` → GUT → validate → smoke test | Mỗi push và PR |

**Quy tắc:** lệnh mới phải có test cho phần parse và phần `execute`; lỗi cú pháp mới phải có test cho thông báo lỗi.

---

## 10. Rủi ro & giảm thiểu

| # | Rủi ro | Mức | Dấu hiệu sớm | Giảm thiểu |
|---|---|---|---|---|
| R1 | **Ngữ pháp RPG Script thiết kế chưa tốt**, phải đổi khi đã có nhiều nội dung | Cao | GD/AI viết sai thường xuyên; parser có nhiều trường hợp đặc biệt | Chốt đặc tả P2-04 trước khi code; content-designer thử viết ngay ở Gate 2; ngữ pháp có `format_version` |
| R2 | State rải rác trong Node | Cao | Load xong sai page | ADR-05; checklist review |
| R3 | Đổi tên thuộc tính `@export` hoặc từ khóa script làm mất hay hỏng nội dung mà không báo | Trung bình | Lỗi load sau refactor | Validator chạy trên toàn bộ nội dung demo trong mỗi vòng test; đổi tên phải kèm ghi chú migration |
| R4 | Xung đột input | Trung bình | Player vẫn đi khi đang hội thoại | InputRouter từ Phase 1 |
| R5 | Importer hoặc CLI không chạy headless như dự kiến | Trung bình | Spike P0-06 thất bại | Kết quả spike quyết định trước khi xây; importer chỉ lưu source + AST nên luôn parse được lúc runtime; CLI đọc thẳng `.rps` |
| R6 | Phình phạm vi | Cao | Muốn thêm tính năng ngoài lộ trình | Mọi thứ mới vào Phase 7 |
| R7 | Tool UI và CLI lệch nhau | Trung bình | AI làm được việc mà GD không làm được, hoặc ngược lại | ADR-11; architect kiểm tra mỗi review |
| R8 | Editor plugin tốn thời gian hơn dự kiến | Cao | Phase 5A trễ > 2 tuần | Thứ tự ưu tiên: Script Editor, Event Inspector, Validator Panel, Play from here; phần còn lại có thể dời |
| R9 | AI viết sai nội dung mà không ai phát hiện | Trung bình | Lỗi cốt truyện lọt vào build | Branch riêng cho AI; validator + story test bắt buộc; GD xem diff |
| R10 | Vòng review/test của agent kéo dài, tốn token | Trung bình | Một task qua > 3 vòng | Chia task nhỏ hơn; agent chính báo người dùng khi vượt 3 vòng |
| R11 | **Mất giá trị học tập** vì agent viết hết code | Trung bình | Người dùng không giải thích lại được kiến trúc | Ghi chú `docs/learn/` mỗi phase; Gate có phần đọc hiểu cùng người dùng |
| R12 | API Godot 4.7 khác dự kiến | Thấp | Warning deprecated | Spike P0-06; đối chiếu docs |
| R13 | **Addon vô tình phụ thuộc vào repo framework** (đường dẫn `res://game/`, autoload đăng ký tay, GUT) | Trung bình | Smoke test fail | ADR-16; smoke test mỗi vòng từ Phase 0 |
| R14 | **Trùng tên** `class_name`/autoload/input action với project game | Trung bình | Lỗi "class already exists" khi cài vào project khác | Tiền tố `Rpg` bắt buộc; smoke test kiểm tra tĩnh |
| R15 | **Story chương 1 cần tính năng ngoài v1**, hoặc story chậm hơn framework | Trung bình | Kiểm tra phạm vi ở các mốc ST báo vượt | Người dùng quyết định đưa tính năng lên sớm hay thay bằng cờ; Gate luôn có nội dung mẫu dự phòng |
| R16 | Framework bị "may đo" theo chương 1, khó dùng cho game khác | Thấp | API có tên hoặc khái niệm riêng của câu chuyện | Architect review: không có khái niệm của câu chuyện trong `addons/`; smoke test dùng nội dung mẫu, không dùng chương 1 |
| R17 | **Clone mới thiếu class cache** (`.godot/` bị ignore) | Trung bình | `-s rpgf.gd` hoặc GUT báo không tìm thấy `class_name` | Lệnh chuẩn luôn chạy `--import` trước; entry CLI dùng `preload`; CI chạy từ clone sạch |
| R18 | **Story test chậm hoặc không tất định** vì chờ theo thời gian thật | Trung bình | Story test > 5 s; kết quả khác nhau giữa các lần chạy | ADR-13: đồng hồ ảo, chế độ fast-forward; RNG có seed |

---

## 11. Definition of Done

**Task:**
- [ ] Đúng thư mục (§5), tuân theo `CONVENTIONS.md`.
- [ ] Có unit test và test pass headless; không có warning mới.
- [ ] Clone sạch: `--import` rồi chạy test vẫn pass (CI xanh).
- [ ] Lệnh mới: đã đăng ký registry kèm schema và docs; có `summary()`.
- [ ] Có state mới: đã có trong `to_dict/from_dict`, test save/load pass.
- [ ] Không có hằng số pixel viết cứng (ADR-07).
- [ ] Tính năng tool có lệnh CLI tương ứng (ADR-11).
- [ ] `rpgf validate` trên nội dung demo: 0 lỗi.
- [ ] **ADR-16:** không tham chiếu ra ngoài `addons/rpg_core/`; tên toàn cục có tiền tố `Rpg`; smoke test pass.
- [ ] Thay đổi ảnh hưởng người dùng addon đã ghi vào `addons/rpg_core/CHANGELOG.md`.
- [ ] Đã commit trên branch của phase.

**Phase:** đạt Gate · có `docs/learn/phase-N.md` · người dùng đã duyệt · merge vào `main`.

---

## 12. Tài liệu tham khảo

- RPG Maker MZ — `rmmz_objects.js`: `Game_Interpreter`, `Game_Event.refresh()`, `Game_SelfSwitches`.
- Yarn Spinner — cú pháp hội thoại theo thụt lề, line ID (`#line:`), localization.
- Ink (Inkle) — cách thiết kế ngôn ngữ tường thuật.
- Dialogue Manager (Nathan Hoad), Dialogic 2 — DSL và tool hội thoại trong Godot.
- Godot docs: `TileMapLayer`, `AStarGrid2D`, `EditorImportPlugin`, `EditorInspectorPlugin`, `EditorUndoRedoManager`, `CodeEdit`/`SyntaxHighlighter`, Internationalization, command line.
- *Crafting Interpreters* (Robert Nystrom) — viết lexer, parser, AST.
- GUT — unit test cho GDScript.

---

## 13. Thuật ngữ

| Thuật ngữ | Nghĩa |
|---|---|
| **RPG Script (`.rps`)** | Ngôn ngữ text để viết event, hội thoại, cutscene, common event |
| **Event** | Thực thể trên map, gắn với một `event` trong script qua `entry` |
| **Page** | Một trạng thái của event: điều kiện `when`, trigger, sprite, danh sách lệnh. Page khớp **cuối cùng** được dùng |
| **Command** | Một lệnh trong script (`set`, `move`, câu thoại…), là một class trong registry |
| **Interpreter** | Bộ chạy danh sách lệnh |
| **Biến toàn cục** | Khai báo trong Variable DB, kiểu `bool/int/string` |
| **Biến cục bộ (`self.x`)** | Biến riêng của một event, khóa `map_id/event_id/x` |
| **Common event** | Danh sách lệnh dùng chung, gọi bằng `call common` |
| **Trigger** | `talk`, `touch`, `autorun`, `parallel`, `none` |
| **Layer** | BELOW (đi qua được), SAME (chặn), ABOVE (vẽ trên đầu) |
| **Skip point** | Nhãn trong cutscene; bấm skip thì nhảy tới đây |
| **State Preset** | Ảnh chụp state có tên, dùng cho chơi thử và story test |
| **Story Test** | Kịch bản chơi tự động dạng JSON, chạy headless |
| **Gate** | Điều kiện để kết thúc một phase |
| **Parity** | Việc GD làm bằng tool thì AI làm được bằng text/CLI, và ngược lại |
| **Addon** | Thư mục `addons/rpg_core/` — phần duy nhất được phân phối sang project khác |
| **Smoke test** | Kiểm tra nhanh addon trong một project trắng |
| **Git subtree** | Cách gắn thư mục của repo khác vào repo game, cập nhật bằng `git subtree pull` |
| **Mốc ST** | Mốc bàn giao của luồng Thế giới & Story (§7.0) |

---

## 14. Changelog

### v2.2 — 2026-12-03 (sửa theo review tài liệu)
| # | Thay đổi | Ảnh hưởng |
|---|---|---|
| D13 | Importer chỉ lưu **source + AST thuần**; command dựng lúc load (`CompiledScript`). Spike P0-06e cho thấy Godot 4.7 lưu được object lệnh, nhưng quyết định giữ vì lý do khác (§4) | §4 pipeline, §4.2, P0-06 (e), P2-05, P2-06, R5 |
| D14 | Plugin đăng ký bằng **`ensure_registered()` idempotent** trong `_enter_tree()`, không dựa vào `_enable_plugin()` | ADR-16 (2), P0-03, P0-05, P0-06 (f) |
| D15 | Git: commit `.import` và `.uid`, chỉ ignore `.godot/` và `build/`; thêm `.gitattributes` (`eol=lf`) | P0-01, §5 |
| D16 | Luôn `--import` trước khi chạy `-s` (CLI, GUT); entry CLI dùng `preload`; thêm **CI** | P0-06 (a), P0-07, P0-12, Gate 0, §9, §11, R17; AGENT_TEAM §6 |
| D17 | **Đồng hồ ảo / fast-forward** cho interpreter và story test | ADR-13, P0-06 (g), P2-08, P3-09, R18 |
| D18 | Chốt đề xuất cho các điểm thiết kế mở | Thêm §4.3 (khởi chạy cutscene, namespace biến, người nói dùng id, asset của `sprite`, `on_complete`, autosave hoãn, `event_id` trùng, `#line:` chỉ cảnh báo); P2-04, P2-09, P3-05, P3-06, P4-11 |
| D19 | Đồng bộ ROADMAP với TOOL_UX | P2-15 dùng JSON của AI-04; `rpgf docs` v1 và `rpgf lines` lên Phase 2 (P2-18, P2-19); preset headless (P3-08); story test `choose` theo line id/index; skip = giữ phím; thêm task cho `speed`, `through`, `save_menu`, `menu`, `language`, `fade` cơ bản, `+ -`; bỏ `set self.x` lặp ở P3-02 |
| D20 | Phạm vi: **Gate 3 là MVP**; P5-01 bắt đầu bằng script editor có sẵn của Godot; P5-04/05/06 là *(mở rộng)*; agent chính kiêm planner ở Phase 0–1 | §7, P5-01, P5-04..06, Gate 5A |
| D21 | Một nguồn chính cho ADR (`docs/adr/` sau P0-09); quyền sở hữu file không còn lỗ hổng hay chồng chéo | §3, §5; AGENT_TEAM §2 |

### v2.1 — 2026-12-03
| # | Thay đổi | Ảnh hưởng |
|---|---|---|
| D11 | Framework dùng lại cho project game khác như một package | Thêm **ADR-16** (addon tự đứng được), module M43; task P0-03/05/11, P1-12/13, P2-06, P3-14, P6-07/08; smoke test từ Phase 0; tiền tố `Rpg` cho class/autoload/input; release bằng git subtree + zip; R13, R14 |
| D12 | Thiết kế thế giới & story song song với framework | Thêm **§7.0** (mốc ST-0..ST-6); chương 1 làm nội dung kiểm chứng ở Gate 2–6 (có nội dung mẫu dự phòng); P1-10, P1-11 (đặc tả asset), P2-04, P4-09, P6-01; `game/story/`; R15, R16 |

### v2 — 2026-12-03 (theo quyết định của người dùng sau buổi review)
| # | Quyết định | Ảnh hưởng |
|---|---|---|
| D1 | Dự án học tập; agent viết phần lớn code | Thêm G8, `docs/learn/`, R11; ước lượng phụ thuộc vào tốc độ review |
| D2 | Save chỉ khi rảnh + autosave sau hội thoại | ADR-03/04 viết lại; **bỏ** serialize interpreter, quy tắc idempotent, `skip()` cho từng lệnh, các test "save giữa chừng" |
| D3 | PC + Web PC; touch để sau | Thông tin nền tảng; P7-02 |
| D4 | `tile_size` cấu hình được, mặc định 16, không viết cứng | ADR-07, `RpgSettings`, tiêu chí Gate 1 |
| D5 | Bỏ social progression khỏi lộ trình chính | Bỏ Relationship (module, lệnh, tool); chuyển sang P7-01 |
| D6 | DSL viết mọi event; Inspector để xem và chỉnh nhanh | ADR-01 (RPG Script), parser lên Phase 2, ADR-09 (một ngôn ngữ điều kiện) |
| D7 | Dùng Git | P0-01; review nội dung AI qua branch |
| D8 | Framework là project độc lập | Đường dẫn tính từ gốc framework; `.claude/` ở gốc |
| D9 | Ưu tiên đơn giản | ADR-14 (skip_point), ADR-15 (hợp nhất biến); bỏ GUI ghép điều kiện, ghi route, AI panel, sơ đồ quest (→ Phase 7); story test dùng JSON |
| D10 | Sửa mâu thuẫn trong v1 | Variable DB, `event_id`, `map_id` lên Phase 2; gộp các task validator và inspector trùng nhau; `CONVENTIONS.md` giao cho architect |

### v1 — 2026-12-03
Bản đầu tiên.

---

## Theo dõi tiến độ

| Phase | Trạng thái | Bắt đầu | Kết thúc | Ghi chú |
|---|---|---|---|---|
| 0 — Nền móng | 🟡 Đang làm | 2026-12-03 | | Chưa có Godot trên máy: kiểm chứng bằng CI. Chi tiết ở `docs/sprints/phase-0.md` |
| 1 — Thế giới đi được | ⬜ | | | |
| 2 — RPG Script & hội thoại | ⬜ | | | |
| 3 — Tiến trình & Save | ⬜ | | | |
| 4 — Cutscene | ⬜ | | | |
| 5A — Tool cho GD & UI | ⬜ | | | |
| 5B — AI agent làm thay GD | ⬜ | | | |
| 6 — Chương 1, tài liệu, release | ⬜ | | | |
| 7 — Mở rộng | ⬜ | | | |

| Mốc Story | Trạng thái | Cần trước | Ghi chú |
|---|---|---|---|
| ST-0 Nền tảng | ⬜ | Gate 0 | |
| ST-1 Không gian chương 1 | ⬜ | giữa Phase 1 | |
| ST-2 Kịch bản Gate 2 | ⬜ | duyệt P2-04 | |
| ST-3 Quest chương 1 | ⬜ | giữa Phase 3 | |
| ST-4 Cutscene chương 1 | ⬜ | giữa Phase 4 | |
| ST-5 Chương 1 đầy đủ | ⬜ | Phase 5A | |
| ST-6 Hoàn thiện | ⬜ | Phase 6 | |
