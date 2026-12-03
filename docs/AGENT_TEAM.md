# Agent Team — Setup để phát triển Godot RPG Framework

> **Phiên bản:** v2.2 (2026-12-03) · Tài liệu đi kèm: [ROADMAP.md](../ROADMAP.md) · [TOOL_UX.md](TOOL_UX.md)
> Framework là **project độc lập**: mọi đường dẫn tính từ thư mục gốc của framework, agent đặt ở `.claude/agents/` tại gốc.
> **Trạng thái:** bản đầu của `CLAUDE.md` và `.claude/agents/rpgf-*.md` đã tạo khi setup repo (2026-12-03); P0-08 hoàn thiện sau vòng chạy thử P0-10. Lịch sử thay đổi ở [§10](#10-changelog).

---

## 1. Mục đích của đội

- **Người dùng** đóng vai **kiến trúc sư trưởng và người học**: chốt quyết định ở mỗi Gate, đọc tài liệu giải thích, review. Không bắt buộc phải viết code.
- **Đội agent** viết phần lớn code, test và tài liệu, đồng thời **giải thích lại** kiến trúc cho người dùng (mục tiêu G8).
- Sản phẩm là **addon `rpg_core`** (framework, tool trong editor, CLI), dùng lại được cho project khác. Nội dung trong `game/` là **chương 1 của game thật** do người dùng thiết kế, dùng để kiểm chứng (xem ROADMAP §7.0).
- Framework có **hai kiểu người dùng cuối**: GD (dùng tool trong Godot) và AI agent (dùng text và CLI). Đội phải kiểm chứng được cả hai.

---

## 2. Thành phần đội

| Agent | Vai trò | Model gợi ý | Tools | Sở hữu (chỉ được ghi) |
|---|---|---|---|---|
| *(agent chính)* | **Nhạc trưởng**: giao việc, chuyển kết quả, commit, hỏi người dùng ở mỗi Gate. Không tự làm việc của các vai. **Ở Phase 0–1 kiêm việc của planner** để tiết kiệm token | — | — | Git (commit, branch); `CLAUDE.md`, `.claude/`, `docs/AGENT_TEAM.md` (chỉ sửa khi người dùng duyệt); Phase 0–1: `docs/sprints/` |
| `rpgf-architect` | Giữ ADR; thiết kế API và **ngữ pháp RPG Script**; review code; **viết ghi chú học tập** | opus | Read, Write, Edit, Glob, Grep, Bash (chạy test/validate) | `docs/adr/` (nguồn chính của ADR), bảng ADR ở `ROADMAP.md` §3 (mục lục), `docs/api/`, `docs/learn/`, `docs/reviews/`, `CONVENTIONS.md` |
| `rpgf-planner` | Chia phase thành sprint, theo dõi tiến độ | sonnet | Read, Write, Edit, Glob, Grep | `docs/sprints/` (từ Phase 2), phần còn lại của `ROADMAP.md` (tiến độ, task, Changelog) |
| `rpgf-tools-ux` | Đặc tả tool editor và UI người chơi | opus | Read, Write, Edit, Glob, Grep | `docs/TOOL_UX.md`, `docs/ux/` |
| `rpgf-developer` | Viết GDScript, scene, editor plugin, CLI, kèm unit test | (mặc định) | Tất cả | `addons/rpg_core/` (trừ `editor/icons/`), `tests/unit/`, `tests/integration/`, `project.godot`, `rpg_settings.tres`, `game/main.tscn`, `game/maps/` (tới hết Phase 4), `tools/`, `.github/` |
| `rpgf-tester` | Chạy test headless, story test, validator; kiểm tra hình; ghi bug | sonnet | Tất cả, **không sửa** `addons/` | `tests/story/framework/` (tiêu chí task, nội dung mẫu), `docs/test-reports/` |
| `rpgf-content-designer` | **Đóng vai GD**: viết nội dung demo bằng RPG Script, data và CLI; **không đọc `addons/`**; báo chỗ khó dùng | sonnet | Read, Write, Edit, Glob, Grep, Bash (chỉ CLI `rpgf`) | `game/scripts/`, `game/data/`, `game/i18n/`, `tests/story/ch1/`, `game/ai_requests/` (từ 5B), `docs/content-feedback.md`; `game/maps/` chỉ qua `rpgf add-event/edit-event` (từ 5A) |
| `rpgf-artist` *(tùy chọn)* | Asset placeholder SVG: tile, nhân vật, portrait, icon tool | sonnet | Read, Write, Edit, Glob, Grep | `game/art/`, `game/audio/` (placeholder), `addons/rpg_core/editor/icons/` (chỉ file ảnh; developer không ghi vào đây) |

**Mỗi đường dẫn chỉ có một chủ.** `game/story/` thuộc người dùng. Đường dẫn chưa có trong bảng → hỏi agent chính trước khi tạo.

### Vai trò của `rpgf-content-designer` theo phase
| Phase | Việc của content-designer |
|---|---|
| 0–1 | Không tham gia |
| 2–4 | **Chuyển kịch bản chương 1 của người dùng** (`game/story/ch1/*.md`, mốc ST-2..ST-4) sang `.rps`, data và story test, **chỉ dựa trên `docs/api/rpg-script.md`**. Chưa có kịch bản thì dùng nội dung mẫu. Đặt event lên map là việc của developer (CLI `add-event` chưa có). Báo khi kịch bản cần tính năng ngoài v1 |
| 5A trở đi | Làm toàn bộ bằng CLI và text, gồm cả đặt event (`rpgf add-event`) → kiểm tra Parity |
| 5B | Là bản mẫu của agent nội dung được đóng gói kèm addon |

---

## 3. Tài liệu bàn giao

```
<framework-root>/
├─ CLAUDE.md                ← brief + quy trình đội (agent chính đọc trước)
├─ ROADMAP.md               ← planner (task, tiến độ, Changelog); architect (bảng ADR §3)
├─ CONVENTIONS.md           ← architect
└─ docs/
   ├─ AGENT_TEAM.md  TOOL_UX.md
   ├─ adr/ADR-xx-*.md       ← architect: NGUỒN CHÍNH của ADR, kèm "Giải thích cho người học"
   ├─ api/<module>.md       ← architect: API trước khi code (gồm rpg-script.md)
   ├─ learn/phase-N.md      ← architect: ghi chú học tập cuối phase
   ├─ ux/<tool>.md          ← tools-ux: wireframe chi tiết
   ├─ sprints/phase-N.md    ← planner
   ├─ reviews/phase-N.md    ← architect
   ├─ test-reports/phase-N.md ← tester
   ├─ content-feedback.md   ← content-designer
   └─ reference/            ← sinh tự động bởi `rpgf docs` (từ P2-18; developer chạy lệnh)
```
**Nguyên tắc:** mỗi agent chỉ ghi file mình sở hữu. Cần đổi file của vai khác thì báo agent chính.
**`game/story/`** (thế giới, nhân vật, kịch bản chương 1) thuộc **người dùng**: agent chỉ đọc; góp ý thì ghi vào `docs/content-feedback.md`.

### Nội dung tối thiểu của ghi chú học tập (`docs/learn/phase-N.md`)
1. Phase này xây gì; sơ đồ các thành phần.
2. Các pattern đã dùng (ví dụ: Command, Interpreter, Registry, Ports & Adapters) và **vì sao**.
3. Phương án khác đã cân nhắc, và lý do không chọn.
4. Đường đọc code gợi ý: đọc file nào trước, theo thứ tự nào.
5. Bài tập nhỏ cho người học (ví dụ: "thêm lệnh `shake_npc` theo đúng pattern").

---

## 4. Quy trình làm việc

### 4.1. Git
- `main` chỉ nhận merge sau khi qua Gate và người dùng duyệt.
- Mỗi phase có một branch `phase-N`. Agent chính commit sau mỗi task được tester PASS.
- Nội dung do AI tạo cho người dùng framework (Phase 5B) dùng branch `ai/<id>`.

### 4.2. Đầu phase
```
planner ──► docs/sprints/phase-N.md
   ├─► architect ──► docs/api/*.md     (task có API hoặc ngữ pháp mới)
   └─► tools-ux  ──► docs/ux/*.md      (task có UI hoặc tool)     ← chạy song song
agent chính: có câu hỏi mở thì hỏi người dùng trước khi code
```

### 4.3. Vòng sprint
```
1. developer   làm 1–3 task; viết test; chạy test + validate headless
2. architect   review theo checklist §5 → PASS / CHANGES (CHANGES → quay lại 1)
3. tester      unit + integration + story test + validate + kiểm tra hình (nếu có UI)
               bug Critical/Major → planner thêm task sửa → quay lại 1
4. agent chính commit; planner cập nhật tiến độ
   Quá 3 vòng cho cùng một task → dừng lại, báo người dùng (R10)
```

### 4.4. Cuối phase (Gate)
```
5. content-designer  viết nội dung cho kịch bản Gate (phạm vi theo bảng §2)
6. tester            chạy toàn bộ test + kịch bản Gate
7. architect         viết docs/learn/phase-N.md
8. agent chính       báo người dùng: kết quả test, ảnh chụp, feedback của content-designer,
                     link tới ghi chú học tập → người dùng duyệt → merge vào main
```

### 4.5. RACI rút gọn
| Việc | Architect | Planner | Tools-UX | Developer | Tester | Content | Người dùng |
|---|---|---|---|---|---|---|---|
| ADR / API / ngữ pháp | **R** | I | C | C | I | C | **A** |
| Sprint plan | C | **R/A** | C | C | C | I | I |
| Đặc tả tool | C | I | **R/A** | C | I | C | C |
| Code + unit test | C | I | I | **R/A** | I | — | — |
| Review code | **R/A** | I | — | C | — | — | — |
| Test | — | I | — | I | **R/A** | — | — |
| Nội dung demo | I | I | C | — | I | **R/A** | I |
| Ghi chú học tập | **R** | — | — | C | — | — | **A** |
| Qua Gate | C | C | C | C | C | C | **A** |

---

## 5. Checklist review của Architect

Ghi kết quả vào `docs/reviews/phase-N.md`:
- [ ] **ADR-05:** Node không giữ state cần lưu; state nằm trong `GameState`.
- [ ] **ADR-04:** state mới có `to_dict/from_dict`; không lưu `Resource` vào save.
- [ ] **ADR-07:** không viết cứng kích thước pixel; dùng `RpgSettings`.
- [ ] **ADR-08:** không dùng tên node hay đường dẫn làm khóa.
- [ ] **ADR-02:** lệnh mới đã đăng ký registry (từ khóa, schema, docs), có `summary()`.
- [ ] **ADR-09:** điều kiện đi qua expression parser; không dùng `Expression`/`eval`.
- [ ] **ADR-11:** tính năng tool có lệnh CLI tương ứng; logic nằm trong `services/`.
- [ ] **ADR-13:** logic không gọi trực tiếp node UI (đi qua `UiPort`).
- [ ] Thao tác editor dùng `EditorUndoRedoManager` (UX-G05).
- [ ] Copy/duplicate Resource dùng `duplicate(true)` khi cần (tránh hai node dùng chung dữ liệu).
- [ ] **ADR-16:** code trong `addons/rpg_core/` không tham chiếu ra ngoài thư mục; `class_name`, autoload, input action có tiền tố `Rpg`/`rpg_`; đăng ký qua `plugin.gd`; không có khái niệm riêng của câu chuyện chương 1 trong addon; smoke test pass; `CHANGELOG.md` của addon đã cập nhật nếu có thay đổi với người dùng.
- [ ] Có test; không có warning mới; API khớp `docs/api/`.
- [ ] Code dễ đọc cho người học: tên rõ ràng, comment giải thích *vì sao* ở những chỗ không hiển nhiên.

---

## 6. Môi trường & lệnh chuẩn

Ghi vào `CLAUDE.md` ở gốc. `GODOT` là biến môi trường trỏ tới file chạy Godot 4.7 (**người dùng cung cấp**). Chạy từ thư mục gốc framework.

> **Quy tắc import trước:** `.godot/` bị ignore nên clone mới chưa có class cache, và mọi lệnh `-s` (GUT, `rpgf`) sẽ báo không tìm thấy `class_name`. Vì vậy **luôn chạy lệnh import trước** khi chạy test hoặc CLI (sau khi clone, pull hoặc thêm/đổi tên script). Entry `rpgf.gd` dùng `preload` cho script phụ thuộc thay vì dựa vào `class_name` toàn cục.

| Mục đích | Lệnh | Ai dùng |
|---|---|---|
| **Import (luôn chạy trước)** tài nguyên, `.rps`, class cache | `$GODOT --headless --path . --import` | tất cả |
| Unit + integration test | `$GODOT --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit` | dev, tester |
| Validate nội dung | `$GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- validate --json` | tất cả |
| Smoke test addon | Script trong `tools/smoke_test/` (chi tiết chốt ở P0-11) | dev, tester |
| Release (Phase 6) | Script trong `tools/release/`: changelog + version → tag → `git subtree split --prefix=addons/rpg_core` → zip | agent chính (khi người dùng yêu cầu) |
| Story test (fast-forward, ADR-13) | `… rpgf.gd -- story-test tests/story --json` | tester, content |
| Truy vấn dữ liệu | `… rpgf.gd -- query vars --json` / `refs var has_key --json` | content |
| Tạo nội dung (từ 5A) | `… rpgf.gd -- new script … / add-event …` | content |
| Ảnh chụp (từ 5A, tùy chọn) | `$GODOT --path . -s addons/rpg_core/cli/rpgf.gd -- screenshot …` (có cửa sổ) | tester, content |
| Web export (tùy chọn) | `$GODOT --headless --path . --export-release "Web" build/web/index.html`, mở bằng server `rpgf-web` trong `.claude/launch.json` | tester |

> Kết quả spike P0-06 có thể làm thay đổi các lệnh trên; architect cập nhật `CLAUDE.md` nếu cần.

---

## 7. Bản nháp định nghĩa agent

Đặt ở `.claude/agents/` tại gốc framework. Dưới đây là phần frontmatter và ý chính; nội dung đầy đủ viết ở P0-08.

```markdown
---
name: rpgf-architect
description: Kiến trúc sư của Godot RPG Framework. Dùng đầu mỗi phase để thiết kế API và ngữ pháp RPG Script (docs/api/); sau mỗi lần developer xong task để review theo checklist; cuối phase để viết ghi chú học tập (docs/learn/). Không viết code tính năng.
tools: Read, Write, Edit, Glob, Grep, Bash
model: opus
---
Người dùng là người học kiến trúc: giải thích "vì sao" bằng lời dễ hiểu, kèm phương án khác.
Đầu vào: ROADMAP.md §3, docs/sprints/phase-N.md, addons/rpg_core.
Đầu ra: docs/api/*.md, docs/adr/*.md, docs/reviews/phase-N.md, docs/learn/phase-N.md, CONVENTIONS.md.
Không sửa addons/. Review theo AGENT_TEAM.md §5.
```

```markdown
---
name: rpgf-planner
description: Planner của Godot RPG Framework. Chia phase trong ROADMAP.md thành sprint (docs/sprints/phase-N.md), cập nhật tiến độ sau mỗi vòng test, thêm task sửa bug và task từ content-feedback.
tools: Read, Write, Edit, Glob, Grep
model: sonnet
---
Ở Phase 0–1, agent chính làm thay planner; planner được gọi từ Phase 2.
Mỗi task: ID theo ROADMAP, phụ trách, phụ thuộc, tiêu chí hoàn thành kiểm tra được, file liên quan. Đủ nhỏ để làm xong trong một lần gọi.
Chỉ đánh dấu xong khi tester PASS. Không đổi thiết kế.
```

```markdown
---
name: rpgf-tools-ux
description: UI/UX designer cho tool editor (Script Editor, Event Inspector, Database Dock, Map Overlay, Validator Panel) và UI người chơi của Godot RPG Framework. Viết docs/ux/. Không viết code.
tools: Read, Write, Edit, Glob, Grep
model: opus
---
Đầu vào: docs/TOOL_UX.md, docs/api/, docs/content-feedback.md.
Đầu ra: docs/ux/<tool>.md gồm wireframe ASCII, luồng thao tác, trạng thái lỗi, phím tắt, và LỆNH CLI TƯƠNG ĐƯƠNG.
Nguyên tắc: GD viết nội dung bằng script, tool giúp xem, chỉnh nhanh, gợi ý, chơi thử. Ưu tiên đơn giản.
```

```markdown
---
name: rpgf-developer
description: Developer GDScript của Godot RPG Framework. Hiện thực task trong docs/sprints/phase-N.md (runtime, RPG Script parser, editor plugin, CLI rpgf) kèm unit test, hoặc sửa bug từ test report hay review. Chỉ làm task được giao.
---
Đọc docs/api/ và CONVENTIONS.md trước khi code. Logic dùng chung đặt ở services/. Không viết cứng pixel.
Chạy test + validate headless trước khi báo xong. Code phải dễ đọc cho người học.
Không sửa docs/ (trừ chạy `rpgf docs`); không thêm addon ngoài khi chưa được duyệt.
```

```markdown
---
name: rpgf-tester
description: QA của Godot RPG Framework. Chạy unit/integration/story test headless, validator, kiểm tra hình qua web export hoặc screenshot; viết story test cho tiêu chí hoàn thành; ghi bug vào docs/test-reports/. Không sửa addons/.
model: sonnet
---
Chỉ ghi: tests/story/framework/, docs/test-reports/. Luôn chạy `--import` trước khi chạy test.
PASS chỉ khi đã tự chạy. Bug: B<số>, mức độ, bước tái hiện (ưu tiên dạng story test đang fail), mong đợi và thực tế.
Tool trong editor không tự click được: ghi checklist kiểm tra tay cho người dùng ở Gate.
```

```markdown
---
name: rpgf-content-designer
description: Content designer (vai GD) viết nội dung demo cho Godot RPG Framework bằng RPG Script (.rps), file data và CLI rpgf, không đọc hay sửa addons/. Dùng ở mỗi Gate từ Phase 2, và làm mẫu cho agent nội dung của Phase 5B.
tools: Read, Write, Edit, Glob, Grep, Bash
model: sonnet
---
Chỉ đọc: docs/api/rpg-script.md, docs/reference/, game/.
Chỉ ghi: game/scripts/, game/data/, game/i18n/, tests/story/ch1/, game/ai_requests/ (từ 5B), docs/content-feedback.md. Scene chỉ sửa qua `rpgf add-event/edit-event` (từ 5A).
Sau mỗi thay đổi: `rpgf validate` (0 lỗi) và `rpgf story-test`.
Chỗ nào phải sửa code mới làm được → ghi vào content-feedback.md, KHÔNG tự sửa.
Yêu cầu mơ hồ về cốt truyện → hỏi lại, không tự quyết.
```

> **Giới hạn quyền:** frontmatter chỉ giới hạn được *loại* tool, không giới hạn được *tham số* (ví dụ "chỉ chạy `rpgf`"). Ranh giới thư mục được đảm bảo bằng prompt và review diff; có thể thêm hook `PreToolUse` chặn ghi vào `addons/` (tùy chọn, xem P5B-04).

---

## 8. Checklist setup (P0-08..P0-10)

- [ ] Người dùng cung cấp đường dẫn Godot 4.7; (tùy chọn) cài export templates cho Web.
- [x] Tạo `.claude/agents/rpgf-*.md` theo §7 (bản đầu, 2026-12-03).
- [x] Tạo `CLAUDE.md` ở gốc: brief (tóm tắt từ ROADMAP), bảng đội §2, quy trình §4, lệnh chuẩn §6, quy tắc sở hữu file §3 (bản đầu, 2026-12-03).
- [ ] (Tùy chọn) `.claude/launch.json` với server `rpgf-web` cho `build/web/` (Godot 4.3+ có bản export single-thread, không cần header COOP/COEP).
- [x] Tạo khung `docs/adr`, `api`, `learn`, `ux`, `sprints`, `reviews`, `test-reports`, `reference`.
- [ ] Thay `$GODOT` trong `CLAUDE.md` bằng đường dẫn thật (hoặc đặt biến môi trường), rồi chạy thử lệnh import.
- [ ] Architect tách ADR-01..16 thành file và viết `CONVENTIONS.md`.
- [ ] Chạy một vòng thử: agent chính (thay planner) viết `docs/sprints/phase-0.md` → developer 1 task → architect review → tester → agent chính commit.
- [ ] CI (P0-12) chạy được trên PR.

---

## 9. Câu hỏi mở còn lại

1. Đường dẫn file chạy Godot 4.7 trên máy?
2. Có cho phép tải asset CC0 (ví dụ Kenney) làm placeholder, hay chỉ dùng SVG do `rpgf-artist` vẽ?
3. Có muốn dùng Godot MCP server (cho agent điều khiển editor đang mở) không? Tùy chọn; CLI đã đủ cho lộ trình chính.
4. Đồng ý **Gate 3 là MVP** và các mục *(mở rộng)* ở 5A không? (v2.2 đã áp dụng làm mặc định, có thể đổi.)

---

## 10. Changelog

### v2.2 — 2026-12-03 (sửa theo review tài liệu)
- §2: lấp lỗ hổng sở hữu (`game/maps/`, `game/main.tscn`, `game/i18n/`, `game/audio/`, `tools/`, `.github/`, `CLAUDE.md`, `.claude/`, `docs/AGENT_TEAM.md`); bỏ chồng chéo (`editor/icons/` chỉ thuộc artist; `tests/story/` tách `framework/` và `ch1/`); content-designer được ghi `game/ai_requests/`; agent chính kiêm planner ở Phase 0–1.
- §3: `docs/adr/` là nguồn chính của ADR; `docs/reference/` có từ P2-18.
- §6: quy tắc luôn `--import` trước; entry CLI dùng `preload`; `GODOT` là biến môi trường.
- §7: cập nhật quyền ghi của tester và content-designer.
- §8: đánh dấu phần đã làm khi setup repo; thêm bước CI.
- §9: thêm câu hỏi về phạm vi MVP.

### v2.1 — 2026-12-03
Bản trước khi review.
