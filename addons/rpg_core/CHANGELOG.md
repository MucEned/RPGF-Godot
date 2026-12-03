# Changelog — rpg_core

Theo [semver](https://semver.org/). Ghi mọi thay đổi ảnh hưởng tới người dùng addon (ADR-16).

## [Chưa phát hành]

### Thêm
- `plugin.gd` tự đăng ký autoload `Rpg`, `RpgEvents`, `RpgState`, `RpgInput`, `RpgMaps`, `RpgRunner`, `RpgQuests`, `RpgSave` (còn rỗng), input action `rpg_*` và file `rpg_settings.tres`, qua `ensure_registered()` idempotent.
- `RpgSettings`: `tile_size`, kiểu lọc texture, độ phân giải gốc, autosave, đường dẫn nội dung.
- Khung CLI `rpgf`: `--help`, `version`, `--json`, mã thoát.
- `RpgClock` (nguyên mẫu đồng hồ ảo cho spike).

## 0.1.0
Phiên bản khởi đầu (chưa phát hành).
