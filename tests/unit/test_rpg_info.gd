extends GutTest
## P0-04: test mẫu. Phiên bản trong rpg_info.gd phải khớp plugin.cfg.

const RpgInfo := preload("res://addons/rpg_core/rpg_info.gd")


func test_version_matches_plugin_cfg() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(RpgInfo.PLUGIN_CFG_PATH), OK, "đọc được plugin.cfg")
	assert_eq(cfg.get_value("plugin", "version", ""), RpgInfo.VERSION)
