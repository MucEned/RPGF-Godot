extends GutTest
## P0-02: RpgSettings có giá trị mặc định hợp lý và nạp được từ file của project.

const RpgSettingsScript := preload("res://addons/rpg_core/settings/rpg_settings.gd")


func test_defaults() -> void:
	var s := RpgSettingsScript.new()
	assert_eq(s.tile_size, 16)
	assert_eq(s.base_resolution, Vector2i(320, 180))
	assert_true(s.autosave_enabled)
	assert_eq(s.maps_dir, "", "addon không biết trước đường dẫn của project (ADR-16)")


func test_project_settings_file_loads() -> void:
	var s := RpgSettingsScript.load_or_default()
	assert_not_null(s)
	assert_eq(s.maps_dir, "res://game/maps", "đọc từ rpg_settings.tres của repo")


func test_missing_file_falls_back_to_defaults() -> void:
	var key := RpgSettingsScript.SETTING_PATH_KEY
	var old = ProjectSettings.get_setting(key)
	ProjectSettings.set_setting(key, "res://khong_ton_tai/rpg_settings.tres")
	var s := RpgSettingsScript.load_or_default()
	ProjectSettings.set_setting(key, old)
	assert_not_null(s)
	assert_eq(s.tile_size, 16)
