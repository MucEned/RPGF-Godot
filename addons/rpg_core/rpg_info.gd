extends RefCounted
## Thông tin phiên bản của addon rpg_core.
##
## Vì sao là hằng số thay vì đọc plugin.cfg: plugin.cfg không được export cùng game,
## nên runtime cần một nguồn khác. Test `test_rpg_info.gd` đảm bảo hai nơi luôn khớp.

const NAME := "rpg_core"
const VERSION := "0.1.0"
const PLUGIN_CFG_PATH := "res://addons/rpg_core/plugin.cfg"
