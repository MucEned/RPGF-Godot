@tool
class_name RpgSettings
extends Resource
## Cấu hình của framework (P0-02). Lưu ở file `.tres` của project, mặc định `rpg_settings.tres` ở gốc project.
##
## Mọi kích thước pixel lấy từ đây, không viết cứng trong code (ADR-07).
## Đường dẫn nội dung cũng lấy từ đây, để addon không tham chiếu ra ngoài thư mục của nó (ADR-16).

## Khóa trong ProjectSettings trỏ tới file settings. Project có thể đổi vị trí file.
const SETTING_PATH_KEY := "rpg/settings_path"
const DEFAULT_PATH := "res://rpg_settings.tres"  # rpg:allow-external-path (vị trí mặc định do ADR-16 quy định)

enum TextureFilter { PIXEL, SMOOTH }

@export_group("Lưới")
## Kích thước một ô, tính bằng pixel.
@export_range(1, 512, 1, "suffix:px") var tile_size: int = 16

@export_group("Hiển thị")
## PIXEL: nearest, giữ nét pixel art. SMOOTH: linear, cho sprite thường.
@export var texture_filter: TextureFilter = TextureFilter.PIXEL
## Độ phân giải gốc mà game được vẽ, trước khi phóng to theo cửa sổ.
@export var base_resolution: Vector2i = Vector2i(320, 180)

@export_group("Save")
## Tự động save sau mỗi event `talk`/`autorun` (ADR-04).
@export var autosave_enabled: bool = true

@export_group("Đường dẫn nội dung")
## Thư mục chứa map. Để trống nghĩa là project chưa cấu hình.
@export_dir var maps_dir: String = ""
## Thư mục chứa file `.rps`.
@export_dir var scripts_dir: String = ""
## Thư mục chứa data (variables, characters, quests).
@export_dir var data_dir: String = ""
## Thư mục chứa State Preset (`*.json`).
@export_dir var presets_dir: String = ""


## Đường dẫn file settings của project hiện tại.
static func settings_path() -> String:
	return String(ProjectSettings.get_setting(SETTING_PATH_KEY, DEFAULT_PATH))


## Nạp settings của project; nếu chưa có file thì trả về giá trị mặc định (và cảnh báo).
static func load_or_default() -> RpgSettings:
	var path := settings_path()
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is RpgSettings:
			return res
		push_warning("[rpg_core] %s không phải RpgSettings, dùng giá trị mặc định." % path)
	return RpgSettings.new()
