extends GutTest
## Spike P0-06 (g): đồng hồ ảo ở chế độ fast-forward xong ngay mà vẫn giữ thứ tự.

const RpgClockScript := preload("res://addons/rpg_core/logic/rpg_clock.gd")


func test_fast_forward_wait_is_instant() -> void:
	var clock := RpgClockScript.new(get_tree(), true)
	var start := Time.get_ticks_msec()
	await clock.wait(2.0)
	assert_lt(Time.get_ticks_msec() - start, 100, "wait 2.0 xong trong < 100 ms")
	assert_almost_eq(clock.now, 2.0, 0.0001)


func test_fast_forward_keeps_order() -> void:
	var clock := RpgClockScript.new(get_tree(), true)
	var events: Array[String] = []
	events.append("thoại 1")
	await clock.wait(1.5)
	events.append("thoại 2")
	await clock.wait(0.5)
	events.append("thoại 3")
	assert_eq(events, ["thoại 1", "thoại 2", "thoại 3"] as Array[String])
	assert_almost_eq(clock.now, 2.0, 0.0001)


func test_real_time_wait_takes_time() -> void:
	var clock := RpgClockScript.new(get_tree(), false)
	var start := Time.get_ticks_msec()
	await clock.wait(0.5)
	# Ngưỡng thấp hơn 500 ms vì SceneTreeTimer đếm theo delta của frame: frame đầu tiên
	# có thể mang delta lớn (thời gian trước khi tạo timer). Mục đích chỉ là: không xong tức thì.
	assert_gte(Time.get_ticks_msec() - start, 100, "chế độ thường chờ thời gian thật")
