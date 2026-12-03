extends GutTest
## Spike P0-06 (e): importer chỉ nên lưu source + AST thuần.
## 1. AST lồng nhau (Dictionary/Array/String/số) lưu bằng ResourceSaver rồi nạp lại phải giống hệt.
## 2. Ghi lại hành vi thật của Godot 4.7 với object lệnh (RefCounted có script) nằm trong resource.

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


func test_command_object_round_trips() -> void:
	# KẾT QUẢ SPIKE (CI, Godot 4.7.2): khác với giả định ban đầu của review, định dạng .tres
	# lưu và nạp lại được object RefCounted có script, KÈM giá trị biến script thường.
	# Test này ghi lại hành vi đó; nếu một phiên bản Godot sau đổi hành vi, test sẽ báo.
	# Quyết định "importer chỉ lưu source + AST" vẫn giữ vì lý do khác (ROADMAP §4).
	var cmd := FakeCommand.new()
	cmd.speaker = "mira"
	cmd.text = "Chào!"
	var holder := AstHolder.new()
	holder.ast = {"command": cmd}
	var loaded := _save_and_load(holder)
	assert_not_null(loaded)
	var value = loaded.ast.get("command")
	var survived: bool = value is Object and value.get("text") == "Chào!" and value.get("speaker") == "mira"
	assert_true(survived, "object lệnh sống sót qua lưu/nạp trên Godot 4.7 (giá trị: %s)" % [value])
