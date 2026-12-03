@tool
extends EditorPlugin
## Điểm vào của addon trong editor.
##
## Mọi đăng ký (autoload, input action, file settings) đi qua
## `RpgRegistration.ensure_registered()` và được gọi trong `_enter_tree()`.
## Vì sao không dùng `_enable_plugin()`: hàm đó chỉ chạy khi người dùng bật plugin
## trên giao diện editor. Khi plugin được bật bằng cách sửa project.godot (smoke test),
## hoặc khi addon được cập nhật qua git subtree và có thêm autoload mới, `_enable_plugin()`
## không chạy, nhưng `_enter_tree()` thì luôn chạy mỗi lần editor nạp plugin (ADR-16).

const RpgRegistration := preload("res://addons/rpg_core/settings/rpg_registration.gd")


func _enter_tree() -> void:
	var changes := RpgRegistration.ensure_registered(self)
	if not changes.is_empty():
		print("[rpg_core] Đã đăng ký: ", ", ".join(changes))


func _disable_plugin() -> void:
	# Chỉ gỡ autoload. Input action và rpg_settings.tres được giữ lại,
	# vì người dùng có thể đã tùy chỉnh chúng.
	RpgRegistration.unregister(self)
