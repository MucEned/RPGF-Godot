extends GutTest
## Spike P0-06 (e): importer chỉ nên lưu source + AST thuần.
## 1. AST lồng nhau (Dictionary/Array/String/số) lưu bằng ResourceSaver rồi nạp lại phải giống hệt.
## 2. Lệnh (object RefCounted giữ tham số trong biến script) đặt trong resource thì mất
##    dữ liệu khi lưu/nạp: đó là lý do importer không được lưu command.

const AstHolder := preload("res://tests/unit/spike/ast_holder.gd")
const FakeCommand := preload("res://tests/unit/spike/fake_command.gd")
const PATH := "user://spike_ast_roundtrip.tres"


func _sample_ast() -> Dictionary:
	return {
		"format_version": 1,
		"events": {
			"mira": {
				"pages": [
					{
						"when": {"op": "and", "args": [{"var": "self.met"}, {"lit": true}]},
						"trigger": "talk",
						"commands": [
							{"cmd": "say", "line": 3, "speaker": "mira", "text": "Chào!", "line_id": "mira_01"},
							{"cmd": "set", "line": 4, "target": "self.met", "value": {"lit": true}},
						],
					},
				],
			},
		},
	}


func _save_and_load(res: Resource) -> Resource:
	assert_eq(ResourceSaver.save(res, PATH), OK, "lưu được")
	return ResourceLoader.load(PATH, "", ResourceLoader.CACHE_MODE_IGNORE)


func after_all() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


func test_plain_ast_round_trips() -> void:
	var holder := AstHolder.new()
	holder.source = "event mira\n  page\n"
	holder.ast = _sample_ast()
	var loaded := _save_and_load(holder)
	assert_not_null(loaded)
	assert_eq(loaded.source, holder.source)
	assert_eq(JSON.stringify(loaded.ast, "", true), JSON.stringify(holder.ast, "", true), "AST giống hệt sau khi nạp lại")


func test_command_object_loses_its_data() -> void:
	# Kết quả spike (CI, Godot 4.7.2): định dạng .tres CÓ ghi object thường dạng
	# Object(Class, ...), nhưng chỉ ghi thuộc tính có cờ STORAGE. Biến script thường
	# của một lệnh (không @export) không được ghi, nên lệnh nạp lại bị rỗng dữ liệu.
	var cmd := FakeCommand.new()
	cmd.speaker = "mira"
	cmd.text = "Chào!"
	var holder := AstHolder.new()
	holder.ast = {"command": cmd}
	var loaded := _save_and_load(holder)
	assert_not_null(loaded)
	var value = loaded.ast.get("command")
	var survived: bool = value is Object and value.get("text") == "Chào!" and value.get("speaker") == "mira"
	assert_false(survived, "dữ liệu của lệnh không sống sót qua lưu/nạp (giá trị: %s)" % [value])
