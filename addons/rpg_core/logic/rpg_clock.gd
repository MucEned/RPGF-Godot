class_name RpgClock
extends RefCounted
## Đồng hồ ảo của interpreter (ADR-13). **Nguyên mẫu của spike P0-06 (g)**; bản đầy đủ làm ở P2-08.
##
## Mọi lệnh chờ theo thời gian (`wait`, typewriter, fade, tween, di chuyển) phải gọi
## `await clock.wait(giây)` thay vì tự tạo timer. Nhờ vậy:
## - Khi chơi thật: chờ đúng thời gian thực.
## - Khi chạy story test / CLI (`fast_forward = true`): thời gian nhảy tức thì,
##   nhưng các lệnh vẫn xong theo đúng thứ tự, nên test vừa nhanh vừa tất định (AI-08).
##
## Giới hạn của nguyên mẫu: chưa có bộ lập lịch cho nhiều interpreter song song
## (cần để parallel event giữ thứ tự khi fast-forward). Việc này thuộc P2-08.

## Phát ra mỗi khi thời gian ảo tăng.
signal advanced(now: float)

## true: không chờ thời gian thật.
var fast_forward: bool = false
## Thời gian ảo đã trôi, tính bằng giây.
var now: float = 0.0

var _tree: SceneTree


func _init(tree: SceneTree = null, fast := false) -> void:
	_tree = tree
	fast_forward = fast


## Chờ `seconds` giây (thật hoặc ảo). Luôn dùng với `await`.
func wait(seconds: float) -> void:
	if seconds <= 0.0:
		return
	if not fast_forward:
		if _tree == null:
			push_error("[rpg_core] RpgClock cần SceneTree khi không ở chế độ fast-forward.")
			return
		await _tree.create_timer(seconds).timeout
	now += seconds
	advanced.emit(now)
