# Yêu cầu UI/UX — Tool cho GD, UI người chơi, và AI agent làm thay

> **Phiên bản:** v2.2 (2026-12-03; đồng bộ số phiên bản với ROADMAP, lịch sử ở [§9](#9-changelog)) · Tài liệu đi kèm: [ROADMAP.md](../ROADMAP.md) · [AGENT_TEAM.md](AGENT_TEAM.md)
> Chủ sở hữu: `rpgf-tools-ux`. Wireframe chi tiết của từng tool: `docs/ux/<tool>.md`.
> Mã yêu cầu: **UX-Gxx** nguyên tắc chung · **UX-Txx** tool trong editor · **UX-Pxx** UI người chơi · **AI-xx** khả năng cho AI agent.

---

## 1. Người dùng & triết lý

| Persona | Mô tả | Cần gì | Không bắt họ làm |
|---|---|---|---|
| **GD / Writer** | Biết Godot ở mức mở scene, kéo node; **không viết GDScript** | Viết event bằng RPG Script có gợi ý; xem event làm gì; chơi thử ngay | Viết GDScript, sửa `.tscn` bằng tay, đọc stack trace |
| **Developer** | Viết GDScript | Thêm lệnh mới mà tool tự nhận ra | Tự làm UI riêng cho mỗi lệnh |
| **AI agent** | Làm việc qua file text và CLI, không nhìn được editor | Định dạng có tài liệu, CLI trả JSON, test tự động | Click UI, đoán định dạng |
| **Người chơi** | Chơi trên PC hoặc trình duyệt PC | Biết lúc nào tương tác được, đọc chữ thoải mái, save an toàn | — |

**Triết lý (theo ADR-01):** nội dung được **viết bằng RPG Script**. Tool **không thay thế script** mà giúp GD:
1. **Viết nhanh và đúng**: tô màu, gợi ý, báo lỗi ngay.
2. **Hiểu**: xem event có những page nào, page nào đang active, vì sao.
3. **Chỉnh nhanh** các thuộc tính trên map: vị trí, sprite, layer, event nào gắn với script nào.
4. **Chơi thử tức thì**.

Không làm GUI kéo thả để ghép lệnh hay điều kiện (để ở Phase 7 nếu cần).

---

## 2. Nguyên tắc chung (UX-G)

| ID | Yêu cầu | Tiêu chí chấp nhận |
|---|---|---|
| UX-G01 | **Không cần GDScript** cho mọi nội dung tường thuật | Gate 5A: GD hoàn thành S1–S5 không mở file `.gd` |
| UX-G02 | **Native Godot:** dock, bottom panel, inspector plugin, overlay 2D; không mở cửa sổ ngoài editor | — |
| UX-G03 | **Gợi ý thay vì nhớ:** khi viết script, autocomplete cung cấp biến, nhân vật, quest, nhãn, lệnh; thuộc tính tham chiếu trên node dùng dropdown | GD không phải nhớ tên biến |
| UX-G04 | **Lỗi hiện tại chỗ làm việc:** gạch đỏ trong script, icon trên event ở map, thông báo bằng lời thường, có gợi ý sửa | Lỗi nào cũng có "Đi tới" |
| UX-G05 | **Undo/Redo** cho thao tác tool trên scene/resource (script dùng undo của text editor) | Ctrl+Z hoàn tác được |
| UX-G06 | **Chơi thử tức thì** từ map, event hoặc dòng script | ≤ 2 click, ≤ 5 giây tới khi điều khiển được |
| UX-G07 | **Tìm nơi dùng** cho biến, nhân vật, quest, nhãn | Danh sách có thể click |
| UX-G08 | **Ngôn ngữ của GD** trong nhãn và thông báo ("Khi người chơi nói chuyện", không phải `Trigger.TALK`); tiếng Việt và Anh | — |
| UX-G09 | **Bàn phím trước:** thao tác thường dùng có phím tắt | — |
| UX-G10 | **Màu + icon theo nhóm lệnh** (Thoại, State, Flow, Map, Camera/Screen, Audio, Quest); không chỉ dựa vào màu | Bảng ở `docs/ux/style.md` |
| UX-G11 | **Hiệu năng:** reimport một `.rps` 500 dòng < 300 ms; validate toàn demo < 3 s | Đo ở Gate 5A |
| UX-G12 | **Đổi tên an toàn** cho biến, nhân vật, quest: cập nhật mọi script và data | Sau khi đổi, validator 0 lỗi |

---

## 3. Tool trong editor (UX-T)

| ID | Tool | Vị trí | Phase | Ưu tiên |
|---|---|---|---|---|
| UX-T01 | **Event Inspector** (xem → chỉnh nhanh) | Inspector khi chọn `GameEvent` | 2 → 5A | P0 |
| UX-T02 | **Script Editor** (`.rps`) | Bước 1: script editor có sẵn + `EditorSyntaxHighlighter`; bước 2 *(mở rộng)*: bottom panel riêng | 5A | P0 |
| UX-T03 | **Xem trước hội thoại** | Trong T02 | 5A | P1 |
| UX-T04 | **Database Dock** (Variables, Characters, Quests) | Dock | 3 → 5A (sửa: *mở rộng*) | P1 |
| UX-T05 | **Map Overlay + Cell Picker** | Viewport 2D | 3 → 5A | P1 |
| UX-T06 | **Playtest:** Play from here, State Preset | Toolbar, T01, T02 | 3 | P1 |
| UX-T07 | **Validator Panel** | Bottom panel | 5A | P1 |
| UX-T08 | **Debug Panel trong game (F9)** | Trong game | 2 | P0 |

Ưu tiên khớp với module trong ROADMAP §6 (M20, M35 = P0; M27, M28, M29, M36 = P1). Mục *(mở rộng)* theo Phạm vi MVP ở ROADMAP §7.

*Đã chuyển sang Phase 7:* GUI ghép điều kiện, command palette dạng GUI, ghi route bằng click, sơ đồ luồng quest, relationship editor, AI Assist panel, localization panel.

---

### UX-T01. Event Inspector

**v1 (Phase 2): chỉ xem**
```
┌ GameEvent: npc_mira ─────────────────────────────── [▶ Chạy thử] ┐
│ event_id: village/ev_0007 (tự sinh) [⧉]   map: village            │
│ Script: [village.rps ▾]   Entry: [mira ▾]          [↗ Mở script]  │
│ Layer: [Ngang nhân vật ▾]  Sprite: [mira.tres ▾]  Di chuyển: [Lang thang ▾] │
│ ─ PAGES (page khớp cuối cùng được dùng) ───────────────────────── │
│  Page 1          Khi người chơi nói chuyện                         │
│    điều kiện: (luôn đúng)                              ✓           │
│    💬 Mira: "Chào {player.name}!"                                   │
│    ❓ Lựa chọn (2)                                                  │
│    ✎ self.met = true                                               │
│  ★ Page 2        Khi người chơi nói chuyện       ← đang active      │
│    điều kiện: self.met                                  ✓          │
│    🖼 sprite mira_happy                                             │
│    💬 Mira: "Lại gặp cậu rồi!"                                      │
│  ⚠ village.rps:14 biến "has_kye" chưa khai báo — ý bạn là "has_key"? │
│                                  State dùng để đánh giá: [Mặc định ▾] │
└────────────────────────────────────────────────────────────────────┘
```
| ID | Yêu cầu | Phase |
|---|---|---|
| UX-T01-1 | Liệt kê page lấy từ script; ★ đánh dấu page active theo **State Preset đang chọn** (hoặc state thật khi chơi thử) | 2 |
| UX-T01-2 | Điều kiện mỗi page hiện ✓/✗; với biểu thức `and/or` thì hiện ✓/✗ cho từng vế | 2 |
| UX-T01-3 | Lệnh hiện một dòng tóm tắt (`summary()`), có icon theo nhóm; khối `if`/`choice` thụt lề, thu gọn được | 2 |
| UX-T01-4 | Click vào lệnh hoặc page → mở Script Editor tại dòng tương ứng | 2 (mở text editor mặc định), 5A (T02) |
| UX-T01-5 | Lỗi validator của event hiện ngay trong inspector | 2 |
| UX-T01-6 | *(mở rộng)* **Chỉnh nhanh (5A):** chọn `Script`/`Entry` bằng dropdown (liệt kê các `event` trong file); sprite, layer, di chuyển; nút "Tạo script mẫu" khi chưa có entry | 5A |
| UX-T01-7 | Nút "▶ Chạy thử": chạy game, đặt player trước event này, dùng preset đang chọn | 5A |

### UX-T02. Script Editor
```
┌ village.rps ─────────────────────────────────┬ Xem trước ─────────────────┐
│ 1  event mira                                 │ ┌────────────────────────┐ │
│ 2    page                                     │ │[😊] Mira               │ │
│ 3      trigger talk                           │ │ Chào Lan!             ▼│ │
│ 4      mira [smile]: Chào {player.name}! #line:mira_01│└──────────────┘ │
│ 5      choice                                 │ Preset: [Đầu chương 1 ▾]  │
│ 6        "Hỏi về làng" if quest.vil|          │ [◀] câu 1/4 [▶]  [▶ Game] │
│                         ┌──────────────────┐  │                           │
│                         │ quest.village    │  │ Outline                   │
│                         │ quest.villain_hunt│ │  ▾ event mira             │
│                         └──────────────────┘  │     page 1 (talk)         │
│ 7          mira: Làng này cũ lắm…             │     page 2 when self.met  │
│ ⚠ 6: điều kiện chưa hoàn chỉnh                │  ▸ event old_chest        │
└───────────────────────────────────────────────┴───────────────────────────┘
```
| ID | Yêu cầu |
|---|---|
| UX-T02-1 | **(bước 1)** Tô màu cú pháp: từ khóa, tên nhân vật, biểu cảm, chuỗi, biểu thức, comment, `#line:` (làm mờ) |
| UX-T02-2 | *(mở rộng)* Autocomplete theo ngữ cảnh: sau `set`/`if`/`when` gợi ý biến; đầu dòng thoại gợi ý **id** nhân vật; trong `[ ]` gợi ý biểu cảm của nhân vật đó; `jump`/`call` gợi ý nhãn/common; đầu dòng gợi ý lệnh từ **registry** (lệnh mới tự xuất hiện) |
| UX-T02-3 | Snippet: gõ `npc`, `chest`, `door`, `cutscene` + Tab ra khung mẫu |
| UX-T02-4 | Lỗi hiện khi lưu (bước 1); hiện khi gõ, debounce ~300 ms *(mở rộng)*, cùng bộ quy tắc với validator, có gợi ý "ý bạn là…" |
| UX-T02-5 | Outline: cây event/page/cutscene/common/label; click để nhảy tới |
| UX-T02-6 | Ctrl+Click vào biến, nhãn, nhân vật để nhảy tới nơi định nghĩa |
| UX-T02-7 | Lưu thì tự reimport; game đang chạy thử nhận bản mới khi vào lại map (hot reload đầy đủ để Phase 7) |
| UX-T02-8 | Có thể dùng trình soạn thảo ngoài (VS Code…) thay thế: định dạng là text thuần; validator CLI cho kết quả như nhau |

### UX-T03. Xem trước hội thoại
| ID | Yêu cầu |
|---|---|
| UX-T03-1 | Hiện hộp thoại giống trong game (portrait, tên, màu tên, `{var}` đã thay), bấm qua từng câu |
| UX-T03-2 | Chọn State Preset để thấy nhánh `choice … if` nào hiện; tại lựa chọn, click để đi theo nhánh |
| UX-T03-3 | Cảnh báo câu quá dài so với khung thoại (theo font và độ phân giải trong `RpgSettings`) |
| UX-T03-4 | "▶ Game": chạy game và phát event hoặc cutscene tại con trỏ |

### UX-T04. Database Dock
```
┌ RPG Database ──────────────────────────────┐
│ [Biến] [Nhân vật] [Quest]                   │
│ 🔍 [tìm...]               [+ Mới] [✎ Đổi tên]│
│ ▾ Chương 1                                  │
│    ◉ met_mira        bool    false    3↗    │
│    # flowers         int     0        5↗    │
│    ◉ has_key         bool    false    0↗ ⚠  │  ← chưa dùng ở đâu
│ ─────────────────────────────────────────── │
│ Mô tả: Người chơi đã gặp Mira lần đầu        │
└─────────────────────────────────────────────┘
```
| ID | Yêu cầu | Phase |
|---|---|---|
| UX-T04-1 | **Biến:** tên, kiểu (`bool/int/string`), mặc định, mô tả, nhóm; số chỗ dùng (click để xem); cảnh báo biến không dùng | 3 (xem), 5A (sửa) |
| UX-T04-2 | **Nhân vật:** id, tên hiển thị, portrait theo biểu cảm, sprite mặc định, màu tên | 3 → 5A |
| UX-T04-3 | **Quest:** id, tiêu đề, danh sách stage (mô tả, `complete_when` có tô màu biểu thức và ✓/✗ theo preset, `on_complete`); "Dùng ở đâu"; "▶ Chơi thử từ stage N" | 3 → 5A |
| UX-T04-4 | *(mở rộng)* **Đổi tên** (UX-G12): xem trước danh sách file sẽ đổi rồi mới xác nhận | 5A |
| UX-T04-5 | Mỗi mục lưu thành file text trong `game/data/` | 3 |

### UX-T05. Map Overlay + Cell Picker
| ID | Yêu cầu | Phase |
|---|---|---|
| UX-T05-1 | Icon trên mỗi event theo trigger; tên NPC; event không có page active (theo preset) thì mờ đi | 3 |
| UX-T05-2 | Vùng touch tô màu; spawn point có mũi tên hướng | 3 |
| UX-T05-3 | Cảnh báo: hai event SAME-layer trùng ô; event đặt trên ô không đi được | 3 |
| UX-T05-4 | **Cell Picker:** giữ phím (ví dụ Alt) và click một ô → copy `(x,y)`; hiện tọa độ ô dưới con trỏ | 4 |
| UX-T05-5 | *(mở rộng)* Event `transfer`: nhãn hoặc đường chỉ tới map đích; double-click mở map đích | 5A |
| UX-T05-6 | *(mở rộng)* Bộ lọc: chỉ hiện event dùng biến/quest/nhân vật X | 5A |
| UX-T05-7 | *(mở rộng)* Toolbar "+ NPC / + Cửa / + Rương / + Vùng": tạo node + entry mẫu trong script của map | 5A |

### UX-T06. Playtest
| ID | Yêu cầu |
|---|---|
| UX-T06-1 | **Play from here:** chạy tại map đang mở, tại ô con trỏ hoặc trước event đang chọn |
| UX-T06-2 | **State Preset:** file JSON trong `game/data/presets/`; tạo từ Debug Panel ("Lưu state hiện tại thành preset"); chọn preset trên toolbar. Bản headless: `rpgf preset save --from-story` hoặc `--base … --set …` |
| UX-T06-3 | Preset dùng chung cho chơi thử, Event Inspector (★, ✓/✗), xem trước hội thoại và story test |

### UX-T07. Validator Panel
| ID | Yêu cầu |
|---|---|
| UX-T07-1 | Danh sách lỗi, cảnh báo, gợi ý; lọc theo mức độ, file, loại |
| UX-T07-2 | Mỗi dòng: thông báo bằng lời thường, vị trí, "Đi tới", "Sửa nhanh" (nếu có, ví dụ sửa lỗi chính tả biến) |
| UX-T07-3 | Chạy khi lưu (bật/tắt được) và khi bấm nút |
| UX-T07-4 | Dùng chung service với `rpgf validate`: kết quả giống hệt nhau |

### UX-T08. Debug Panel trong game (F9)
| ID | Yêu cầu |
|---|---|
| UX-T08-1 | Biến toàn cục và cục bộ: tìm kiếm, sửa trực tiếp |
| UX-T08-2 | Quest: đặt state/stage; Teleport: map + spawn hoặc ô |
| UX-T08-3 | Event đang chạy: tên script, dòng hiện tại; nút "Dừng event" |
| UX-T08-4 | "Lưu state hiện tại thành preset" |
| UX-T08-5 | Log thay đổi state (thời điểm, ai đổi, giá trị cũ và mới) |
| UX-T08-6 | Không có trong bản release (tắt bằng feature tag) |

---

## 4. Kịch bản đo (Gate 5A)

Do **người dùng (vai GD)** thực hiện **trên nội dung chương 1 ở Gate 5A**. `rpgf-content-designer` làm lại cùng kịch bản bằng CLI/text để kiểm tra Parity. Bước nào cần tool *(mở rộng)* chưa làm thì GD dùng lệnh CLI tương ứng (ví dụ `rpgf add-event` thay cho "+ NPC"), mục tiêu thời gian giữ nguyên.

| Kịch bản | Các bước của GD | Mục tiêu |
|---|---|---|
| **S1. NPC chào hỏi** | Map Overlay "+ NPC" → chọn nhân vật → script mẫu mở ra → viết 1 câu → ▶ Chạy thử | ≤ 2 phút |
| **S2. NPC đổi lời sau lần gặp đầu** | Thêm `set self.met = true` và `page when self.met` → kiểm tra ★ trong Event Inspector với 2 preset | ≤ 3 phút |
| **S3. Quest 3 bước qua 2 NPC** | Database › Quest › Mới (3 stage, `complete_when`) → thêm `quest start/advance` vào 2 NPC → ▶ Chơi thử từ stage 1 | ≤ 15 phút |
| **S4. Hội thoại rẽ nhánh** | Viết `choice` có 1 lựa chọn kèm điều kiện → xem trước với 2 preset → chạy game | ≤ 10 phút |
| **S5. Cutscene ngắn** | Viết `cutscene` có `move` (lấy tọa độ bằng Cell Picker), `emote`, `fade`, `skip_point` → ▶ Game → thử skip | ≤ 15 phút |

---

## 5. UI người chơi (UX-P) — mức tối thiểu

| ID | Yêu cầu | Phase |
|---|---|---|
| UX-P01 | **Dấu nhắc tương tác:** biểu tượng nhỏ trên đầu khi đứng trước vật tương tác được (trigger `talk`) | 1 |
| UX-P02 | **Hộp thoại dễ đọc:** cỡ chữ tối thiểu tương đương 8 px ở độ phân giải gốc 320×180 (tự co theo `RpgSettings`); tương phản đủ; mũi tên "tiếp" khi chờ bấm | 2 |
| UX-P03 | **Tốc độ chữ** (chậm / vừa / nhanh / tức thì) và **tự chạy chữ** (auto-advance) trong Options | 2 (cấu hình), 5A (menu) |
| UX-P04 | **Gợi ý skip** ở góc màn hình trong cutscene có `skip_point` ("Giữ [phím] để bỏ qua"); phải **giữ** ~0,5 s mới skip, khớp ADR-14 | 4 |
| UX-P05 | **Save:** nút Save bị mờ kèm lý do khi không save được ("Đang trong hội thoại"); biểu tượng nhỏ "Đã lưu tự động" sau autosave | 3 |
| UX-P06 | **Điều khiển:** bàn phím và gamepad cho mọi màn hình; chuột cho menu; hiện biểu tượng phím theo thiết bị đang dùng (bàn phím hay gamepad) | 5A |
| UX-P07 | **Quest Log:** quest đang làm và mô tả stage hiện tại; quest đã xong | 5A |
| UX-P08 | Web PC: chạy được ở 1280×720 trở lên; không mất focus bàn phím khi click vào canvas | 6 |

---

## 6. Yêu cầu để AI agent làm thay GD (AI-xx)

**Ý tưởng:** việc GD làm bằng tool thì AI làm được bằng **file text + CLI**, và AI **tự kiểm tra được** mà không cần nhìn màn hình.

| ID | Yêu cầu | Tiêu chí chấp nhận |
|---|---|---|
| **AI-01** | **Parity:** tính năng tool nào cũng có cách làm bằng text hoặc CLI tương đương | Architect kiểm tra mỗi review |
| **AI-02** | **Chỉ định dạng text** (ADR-12); cấm `.res`/`.scn` | Validator báo lỗi nếu gặp |
| **AI-03** | **CLI `rpgf`** chạy headless, mọi lệnh có `--help` và ví dụ (§6.1) | — |
| **AI-04** | **Kết quả JSON** (`--json`) gồm `file, line, col, code, severity, message, fix_hint` (`severity`: `error`/`warning`/`info`); mã thoát ≠ 0 khi có lỗi (cảnh báo không làm đổi mã thoát). P2-15 dùng đúng định dạng này | Có JSON schema trong `docs/reference/` |
| **AI-05** | **Story Test** dạng JSON, chạy headless với đồng hồ ảo ở chế độ fast-forward (ADR-13, §6.2) | 1 story test < 5 s |
| **AI-06** | **Tài liệu tham chiếu sinh từ registry:** RPG Script, lệnh, biểu thức, Variable DB (Markdown + JSON) | `rpgf docs`; tester kiểm tra không lệch code |
| **AI-07** | **Không sửa `.tscn` bằng tay:** đặt hoặc sửa event qua `rpgf add-event/edit-event`. Logic nằm trong `.rps` nên phần lớn việc của AI chỉ là sửa text | Event tạo bằng CLI mở trong editor không cảnh báo |
| **AI-08** | **Tất định:** RNG có seed; story test chạy lại cho cùng kết quả | Chạy 10 lần giống nhau |
| **AI-09** | **Luồng yêu cầu qua file + Git:** `game/ai_requests/<id>.md` → làm trên branch `ai/<id>` → `<id>.result.md` | Có template |
| **AI-10** | **Ranh giới quyền:** agent nội dung chỉ ghi `game/scripts`, `game/data`, `tests/story`, `game/ai_requests`; scene chỉ qua CLI; **không** ghi `addons/` | Prompt + review diff; hook tùy chọn |
| **AI-11** | **Kiểm tra bằng hình (tùy chọn):** `rpgf screenshot` cho map hoặc một câu thoại + preset | — |
| **AI-12** | **Review được:** mọi thay đổi của AI xem được bằng `git diff`; AI tóm tắt bằng ngôn ngữ GD trong `result.md` | — |
| **AI-13** | **Hỏi khi không chắc:** yêu cầu mơ hồ về cốt truyện hay tính cách nhân vật thì ghi câu hỏi vào `result.md`, không tự quyết | — |
| **AI-14** | **Không sửa scene đang mở trong editor:** CLI cảnh báo nếu file scene có thay đổi chưa lưu hoặc mới được sửa gần đây; khuyến nghị GD đóng scene trước khi AI chạy | — |

### 6.1. Lệnh CLI `rpgf`
`$GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- <lệnh> [tham số]`

| Lệnh | Mục đích | Phase |
|---|---|---|
| `version`, `--help` | — | 0 |
| `validate [--json] [path]` | Kiểm tra toàn project hoặc một file | 2 |
| `query vars\|characters\|quests\|events\|maps [--json]` | Liệt kê dữ liệu đang có | 3 |
| `refs var\|character\|quest\|label <id> [--json]` | Được dùng ở đâu | 3 |
| `preset save <name> [--from-story <file> \| --base <preset> --set var=value …]`, `preset list`, `preset show <name>` | State Preset (headless lấy state từ story test hoặc preset gốc) | 3 |
| `story-test <file\|dir> [--json] [--seed N]` | Chạy story test | 3 |
| `new var\|character\|quest\|script <id> [...]` | Tạo dữ liệu theo template | 5A |
| `add-event --map <id> --cell x,y --entry <name> [--script f.rps] [--template npc\|door\|chest\|zone]` | Đặt event lên map | 5A |
| `edit-event --map <id> --event <event_id> --set <field>=<value>` | Sửa thuộc tính node | 5A |
| `rename var\|character\|quest <old> <new>` | Đổi tên toàn project | 5A |
| `lines [--fix]` | Kiểm tra/gắn `#line:` ID | 2 |
| `i18n export\|import <csv>` | Localization | 5A |
| `docs` | Sinh `docs/reference/` (v1: lệnh, biểu thức, cú pháp; v2: Variable DB, JSON schema) | 2 (v1), 5A (v2) |
| `screenshot --map <id> [--at x,y] [--line <line_id> --preset P] --out f.png` | Ảnh kiểm tra (chạy có cửa sổ) | 5A (tùy chọn) |
| `ai-install` | Chép agent/skills vào `.claude/` của project game | 5B |

### 6.2. Story Test (JSON)
```json
{
  "name": "Trả chìa khóa cho Mira hoàn thành quest ngôi làng",
  "preset": "ch1_start",
  "seed": 42,
  "steps": [
    { "goto": { "map": "village", "cell": [5, 8], "face": "up" } },
    { "talk": true },
    { "expect_say": { "speaker": "mira", "line": "mira_01" } },
    { "advance": true },
    { "choose": { "line": "mira_02" } },
    { "run_until_idle": true }
  ],
  "assert": [
    "quest.village.stage == 2",
    "has_key == false"
  ]
}
```
- `assert` dùng **chính cú pháp biểu thức** của RPG Script (ADR-09).
- `choose` chọn theo `#line:` ID của lựa chọn (`{ "line": "mira_02" }`) hoặc theo thứ tự trong các lựa chọn đang hiện (`{ "index": 0 }`). **Không** chọn theo chữ hiển thị, vì sẽ hỏng khi dịch hay sửa câu.
- `speaker` là **id nhân vật**, không phải tên hiển thị.
- Story test chạy ở chế độ fast-forward (ADR-13): `wait`, typewriter, fade, di chuyển xong ngay nhưng giữ thứ tự.
- Kết quả `--json`: `{ "name", "passed", "failed_step", "expected", "actual", "log": [...] }`.
- Cutscene: thêm bước `{ "skip": true }` để thử skip.

### 6.3. Skills cho GD dùng AI (Phase 5B)
| Skill | Ví dụ GD gõ | Agent làm |
|---|---|---|
| `rpg-new-npc` | "/rpg-new-npc Mira, bán hoa ở quảng trường, thân thiện" | `new character` → viết entry trong `.rps` → `add-event` → validate → (screenshot) |
| `rpg-write-dialogue` | "/rpg-write-dialogue thêm nhánh cho Mira khi đã xong quest làng" | Sửa `.rps` → validate → story test cho nhánh mới |
| `rpg-new-quest` | "/rpg-new-quest Tìm con mèo của bà Tư, 3 bước" | `new quest` → gắn lệnh vào event → viết story test → chạy |
| `rpg-new-cutscene` | "/rpg-new-cutscene Mira chạy tới báo tin" | Viết `cutscene` có `skip_point` → story test xem hết và skip |
| `rpg-playtest` | "/rpg-playtest chương 1" | Chạy toàn bộ story test, tóm tắt lỗi bằng lời GD |
| `rpg-review-content` | "/rpg-review-content" | Validate, biến không dùng, câu quá dài, quest không thể hoàn thành |

Quy trình chung:
```
Đọc yêu cầu → hỏi lại nếu mơ hồ (AI-13) → tạo branch ai/<id> → query dữ liệu
→ sửa .rps / data / CLI → validate (0 lỗi) → story-test (viết mới nếu cần)
→ ghi <id>.result.md → GD xem git diff → merge hoặc bỏ
```

---

## 7. Ma trận Parity (GD ↔ AI)

| Việc | GD (tool) | AI (text/CLI) | Kiểm tra |
|---|---|---|---|
| Viết hoặc sửa logic event | Script Editor (T02) | Sửa `.rps` | validate + story-test |
| Xem event làm gì | Event Inspector (T01) | Đọc `.rps`; `rpgf query events` | — |
| Đặt NPC/cửa/rương | Map Overlay "+ NPC" (T05) | `rpgf add-event` | validate |
| Đổi sprite, layer, entry | Event Inspector (T01) | `rpgf edit-event` | validate |
| Tạo biến, nhân vật, quest | Database Dock (T04) | `rpgf new …` hoặc sửa `.tres` | validate |
| Đổi tên | Database Dock | `rpgf rename` | validate |
| Lấy tọa độ ô | Cell Picker | `rpgf query events --map X`; tọa độ trong yêu cầu | — |
| Chơi thử | Play from here (T06) | `rpgf story-test` | — |
| Xem lỗi | Validator Panel (T07) | `rpgf validate --json` | — |
| Xem trước hội thoại | T03 | `rpgf screenshot --line` (tùy chọn) | — |

---

## 8. Phân bổ vào ROADMAP

| Phase | Tool cho GD | UI người chơi | AI |
|---|---|---|---|
| 0 | — | — | Khung CLI |
| 1 | — | UX-P01 | — |
| 2 | T01 v1 (xem), T08 | UX-P02, P03 (cấu hình) | `validate --json`, `docs` v1, `lines` |
| 3 | T04 (xem), T05 v1, T06 | UX-P05 | `query`, `refs`, `preset`, `story-test` |
| 4 | T05 Cell Picker | UX-P04 | Story test có `skip` |
| 5A | T02 (bước 1), T03, T07; *(mở rộng)* T01 v2, T02 bước 2, T04 (sửa, đổi tên), T05 v2 | UX-P03 (menu), P06, P07 | `new`, `add-event`, `edit-event`, `rename`, `i18n`, `docs` v2, `screenshot` |
| 5B | — | — | Agent nội dung, skills, `ai_requests` + Git branch, `ai-install` |
| 6 | (Tùy chọn) đo lại S1–S5 trên chương 1 hoàn thiện; lần đo chính là Gate 5A | UX-P08 | Một phần chương 1 do AI làm |

---

## 9. Changelog

### v2.2 — 2026-12-03 (sửa theo review tài liệu; nhảy từ v2 để đồng bộ số phiên bản với ROADMAP và AGENT_TEAM)
- §3: ưu tiên T04, T06, T07 đổi thành P1 cho khớp ROADMAP (M28, M27, M36); T02 bước 1 dùng script editor có sẵn của Godot; đánh dấu các mục *(mở rộng)* theo Phạm vi MVP.
- §3 T02: dòng thoại dùng id nhân vật.
- §4: S1–S5 đo ở Gate 5A trên chương 1; bước cần tool *(mở rộng)* chưa có thì dùng CLI.
- §5 UX-P04: skip bằng cách giữ phím, khớp ADR-14.
- §6: AI-04 nói rõ `severity` và mã thoát; AI-05 dùng đồng hồ ảo; `rpgf lines` và `rpgf docs` v1 lên Phase 2; `preset save` có cách dùng headless; story test `choose` theo line id hoặc index, `speaker` là id.
- §8: Phase 6 không còn là lần đo S1–S5 chính.

### v2 — 2026-12-03
Bản trước khi review.
