extends SceneTree
## CLI `rpgf` (P0-07). Chạy headless:
##   $GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- <lệnh> [tham số] [--json]
##
## Quy ước:
## - Mã thoát: 0 = OK, 1 = lỗi.
## - Với `--json`, kết quả là **một dòng JSON ở cuối stdout** (Godot in banner phiên bản ở đầu,
##   nên người gọi lấy dòng cuối cùng).
## - Entry này chỉ dùng `preload`, không dựa vào `class_name` toàn cục: nếu class cache chưa có
##   (clone mới chưa import) thì CLI vẫn nạp được các script cần thiết. Dù vậy vẫn nên chạy
##   `--import` trước (CLAUDE.md §4).

const RpgInfo := preload("res://addons/rpg_core/rpg_info.gd")

const EXIT_OK := 0
const EXIT_ERROR := 1

const HELP := """rpgf %s — CLI của RPG Core (rpg_core)

Cách dùng:
  $GODOT --headless --path . -s addons/rpg_core/cli/rpgf.gd -- <lệnh> [tham số] [--json]

Lệnh:
  version            In phiên bản addon và Godot
  --help, help       In hướng dẫn này

Tùy chọn chung:
  --json             In kết quả dạng JSON (một dòng, ở cuối stdout)

Mã thoát: 0 = OK, 1 = lỗi.

Ví dụ:
  ... rpgf.gd -- version --json
"""


func _initialize() -> void:
	# Chạy sau khi SceneTree khởi tạo xong, để `await process_frame` dùng được.
	_main.call_deferred()


func _main() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var as_json := args.has("--json")
	args = args.filter(func(a): return a != "--json")
	var command: String = args[0] if not args.is_empty() else "--help"
	var rest := args.slice(1)
	var code: int = await _dispatch(command, rest, as_json)
	quit(code)


func _dispatch(command: String, _rest: Array, as_json: bool) -> int:
	match command:
		"--help", "-h", "help":
			print(HELP % RpgInfo.VERSION)
			return EXIT_OK
		"version":
			return _cmd_version(as_json)
		"spike-autoload":
			return await _cmd_spike_autoload(as_json)
		_:
			return _fail(as_json, "unknown_command", "Không có lệnh \"%s\". Xem: rpgf --help" % command)


func _cmd_version(as_json: bool) -> int:
	var info := {
		"ok": true,
		"name": RpgInfo.NAME,
		"version": RpgInfo.VERSION,
		"godot": Engine.get_version_info().string,
	}
	if as_json:
		print(JSON.stringify(info))
	else:
		print("%s %s (Godot %s)" % [info.name, info.version, info.godot])
	return EXIT_OK


## Lệnh ẩn cho spike P0-06 (a): autoload có được nạp khi chạy `-s` không, và từ lúc nào.
func _cmd_spike_autoload(as_json: bool) -> int:
	var before := root.get_node_or_null("Rpg") != null
	await process_frame
	var after := root.get_node_or_null("Rpg") != null
	var result := {"ok": true, "autoload_before_frame": before, "autoload_after_frame": after}
	if as_json:
		print(JSON.stringify(result))
	else:
		print("Autoload Rpg trước frame đầu: %s, sau frame đầu: %s" % [before, after])
	return EXIT_OK


func _fail(as_json: bool, code: String, message: String) -> int:
	if as_json:
		print(JSON.stringify({
			"ok": false,
			"errors": [{"code": code, "severity": "error", "message": message}],
		}))
	else:
		printerr(message)
	return EXIT_ERROR
