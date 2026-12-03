extends Node
## Autoload `Rpg`: điểm truy cập chung của framework.
##
## Phase 0: chỉ giữ settings và bảo đảm input action tồn tại lúc chạy.
## Phase 2 sẽ thêm Command Registry (P2-07).

const RpgSettingsScript := preload("res://addons/rpg_core/settings/rpg_settings.gd")
const RpgRegistration := preload("res://addons/rpg_core/settings/rpg_registration.gd")
const RpgInfo := preload("res://addons/rpg_core/rpg_info.gd")

## Settings của project (tile_size, độ phân giải, đường dẫn nội dung…).
var settings: RpgSettingsScript


func _enter_tree() -> void:
	settings = RpgSettingsScript.load_or_default()
	RpgRegistration.ensure_runtime_input()


## Phiên bản addon, ví dụ "0.1.0".
func version() -> String:
	return RpgInfo.VERSION
