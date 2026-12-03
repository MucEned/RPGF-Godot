@tool
extends RefCounted
## Đăng ký những gì addon cần vào project: autoload, input action mặc định, file settings.
##
## Hàm chính `ensure_registered()` là **idempotent**: chỉ thêm phần còn thiếu, không ghi đè
## phần project đã có hoặc đã tùy chỉnh. Gọi bao nhiêu lần cũng cho cùng kết quả.
##
## File này không dùng API editor (ADR-16 mục 5): khi có plugin thì gọi qua `plugin`
## (kiểu Object để không phụ thuộc class EditorPlugin), khi không có thì ghi thẳng ProjectSettings.
## Nhờ vậy test và smoke test gọi được nó mà không cần editor.

const RpgSettingsScript := preload("res://addons/rpg_core/settings/rpg_settings.gd")

## Thứ tự autoload quan trọng: Rpg (settings, registry) phải có trước các autoload khác.
const AUTOLOADS: Array[Array] = [
	["Rpg", "res://addons/rpg_core/autoload/rpg.gd"],
	["RpgEvents", "res://addons/rpg_core/autoload/event_bus.gd"],
	["RpgState", "res://addons/rpg_core/autoload/game_state.gd"],
	["RpgInput", "res://addons/rpg_core/autoload/input_router.gd"],
	["RpgMaps", "res://addons/rpg_core/autoload/map_manager.gd"],
	["RpgRunner", "res://addons/rpg_core/autoload/interpreter_hub.gd"],
	["RpgQuests", "res://addons/rpg_core/autoload/quest_manager.gd"],
	["RpgSave", "res://addons/rpg_core/autoload/save_manager.gd"],
]

const INPUT_DEADZONE := 0.5


## Đăng ký phần còn thiếu. Trả về danh sách khóa đã thêm (rỗng nếu không đổi gì).
## `plugin`: EditorPlugin đang chạy, hoặc null khi gọi từ test/CLI.
## `save`: ghi project.godot và tạo rpg_settings.tres; test truyền false để không đụng file.
static func ensure_registered(plugin: Object = null, save := true) -> PackedStringArray:
	var changes := PackedStringArray()

	for entry in AUTOLOADS:
		var autoload_name: String = entry[0]
		var path: String = entry[1]
		if ProjectSettings.has_setting("autoload/" + autoload_name):
			continue
		if plugin != null:
			plugin.call("add_autoload_singleton", autoload_name, path)
		else:
			ProjectSettings.set_setting("autoload/" + autoload_name, "*" + path)
		changes.append("autoload/" + autoload_name)

	var inputs := default_input_actions()
	for action in inputs:
		var key := "input/" + String(action)
		if ProjectSettings.has_setting(key):
			continue
		ProjectSettings.set_setting(key, {"deadzone": INPUT_DEADZONE, "events": inputs[action]})
		changes.append(key)

	if not ProjectSettings.has_setting(RpgSettingsScript.SETTING_PATH_KEY):
		ProjectSettings.set_setting(RpgSettingsScript.SETTING_PATH_KEY, RpgSettingsScript.DEFAULT_PATH)
		changes.append(RpgSettingsScript.SETTING_PATH_KEY)

	if save:
		var settings_path := RpgSettingsScript.settings_path()
		if not FileAccess.file_exists(settings_path):
			var err := ResourceSaver.save(RpgSettingsScript.new(), settings_path)
			if err == OK:
				changes.append(settings_path)
			else:
				push_error("[rpg_core] Không tạo được %s (lỗi %d)" % [settings_path, err])
		if not changes.is_empty():
			ProjectSettings.save()

	return changes


## Gỡ autoload của addon (gọi khi tắt plugin).
static func unregister(plugin: Object = null) -> void:
	for entry in AUTOLOADS:
		var autoload_name: String = entry[0]
		if not ProjectSettings.has_setting("autoload/" + autoload_name):
			continue
		if plugin != null:
			plugin.call("remove_autoload_singleton", autoload_name)
		else:
			ProjectSettings.set_setting("autoload/" + autoload_name, null)


## Thêm vào InputMap lúc chạy những action còn thiếu.
## Lưới an toàn cho trường hợp project.godot chưa được plugin cập nhật.
static func ensure_runtime_input() -> void:
	var inputs := default_input_actions()
	for action in inputs:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, INPUT_DEADZONE)
		for event in inputs[action]:
			InputMap.action_add_event(action, event)


## Input action mặc định: bàn phím + gamepad. Chuột cho UI dùng action `ui_*` sẵn có của Godot.
static func default_input_actions() -> Dictionary:
	return {
		&"rpg_move_up": [_key(KEY_UP), _key(KEY_W), _joy_button(JOY_BUTTON_DPAD_UP), _joy_axis(JOY_AXIS_LEFT_Y, -1.0)],
		&"rpg_move_down": [_key(KEY_DOWN), _key(KEY_S), _joy_button(JOY_BUTTON_DPAD_DOWN), _joy_axis(JOY_AXIS_LEFT_Y, 1.0)],
		&"rpg_move_left": [_key(KEY_LEFT), _key(KEY_A), _joy_button(JOY_BUTTON_DPAD_LEFT), _joy_axis(JOY_AXIS_LEFT_X, -1.0)],
		&"rpg_move_right": [_key(KEY_RIGHT), _key(KEY_D), _joy_button(JOY_BUTTON_DPAD_RIGHT), _joy_axis(JOY_AXIS_LEFT_X, 1.0)],
		&"rpg_confirm": [_key(KEY_Z), _key(KEY_ENTER), _key(KEY_SPACE), _joy_button(JOY_BUTTON_A)],
		&"rpg_cancel": [_key(KEY_X), _key(KEY_BACKSPACE), _joy_button(JOY_BUTTON_B)],
		&"rpg_menu": [_key(KEY_ESCAPE), _joy_button(JOY_BUTTON_START)],
		&"rpg_skip": [_key(KEY_TAB), _joy_button(JOY_BUTTON_Y)],
		&"rpg_debug": [_key(KEY_F9)],
	}


# device = -1: nhận từ mọi thiết bị, giống action tạo bằng Input Map của editor.
const ALL_DEVICES := -1


static func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.device = ALL_DEVICES
	event.physical_keycode = keycode
	return event


static func _joy_button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = ALL_DEVICES
	event.button_index = button
	return event


static func _joy_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.device = ALL_DEVICES
	event.axis = axis
	event.axis_value = value
	return event
