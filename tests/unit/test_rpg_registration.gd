extends GutTest
## P0-03, P0-05: ensure_registered() thêm đủ autoload và input action, và idempotent.
## Gọi với save = false để không ghi project.godot khi chạy test.

const RpgRegistration := preload("res://addons/rpg_core/settings/rpg_registration.gd")


func test_registers_all_autoloads() -> void:
	RpgRegistration.ensure_registered(null, false)
	for entry in RpgRegistration.AUTOLOADS:
		assert_true(ProjectSettings.has_setting("autoload/" + entry[0]), "có autoload " + entry[0])


func test_registers_default_inputs() -> void:
	RpgRegistration.ensure_registered(null, false)
	for action in RpgRegistration.default_input_actions():
		assert_true(ProjectSettings.has_setting("input/" + String(action)), "có input " + String(action))


func test_second_call_changes_nothing() -> void:
	RpgRegistration.ensure_registered(null, false)
	var changes := RpgRegistration.ensure_registered(null, false)
	assert_eq(changes.size(), 0, "lần gọi thứ hai không đổi gì: %s" % [changes])


func test_does_not_override_customized_input() -> void:
	var key := "input/rpg_debug"
	var old = ProjectSettings.get_setting(key)
	var custom := {"deadzone": 0.2, "events": []}
	ProjectSettings.set_setting(key, custom)
	RpgRegistration.ensure_registered(null, false)
	assert_eq(ProjectSettings.get_setting(key), custom, "giữ nguyên action đã tùy chỉnh")
	ProjectSettings.set_setting(key, old)


func test_all_names_have_prefix() -> void:
	for entry in RpgRegistration.AUTOLOADS:
		assert_true(String(entry[0]).begins_with("Rpg"), "autoload có tiền tố Rpg: " + entry[0])
	for action in RpgRegistration.default_input_actions():
		assert_true(String(action).begins_with("rpg_"), "input có tiền tố rpg_: " + String(action))


func test_runtime_input_fallback() -> void:
	RpgRegistration.ensure_runtime_input()
	assert_true(InputMap.has_action(&"rpg_confirm"))
