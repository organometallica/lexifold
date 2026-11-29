class_name LexifoldLocalRecords
extends RefCounted

const SCHEMA := 1
const MAX_BYTES := 8 * 1024 * 1024
var path := "user://run_records.dat"


func load_state() -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"schema": SCHEMA, "runs": [], "seen": {}}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {}
	var data: Variant = bytes_to_var(file.get_buffer(file.get_length()))
	if not data is Dictionary or data.get("schema") != SCHEMA or not data.get("runs") is Array or not data.get("seen") is Dictionary:
		return {}
	for row in data.runs:
		if not row is Dictionary or not row.get("id") is String or not LexifoldScoreNumber.is_canonical(row.get("score")) or not row.get("category") is String:
			return {}
	return data


func append(row: Dictionary) -> bool:
	var data := load_state()
	if data.is_empty() or data.seen.has(row.id):
		return false
	var personal_best := true
	for old in data.runs:
		if old.category == row.category and _compare_result(old, row) >= 0:
			personal_best = false
			break
	data.runs.append(row.duplicate(true))
	data.seen[row.id] = true
	if LexifoldRunController._write_bytes(path, var_to_bytes(data)) != OK:
		return false
	return personal_best


static func ranks_before(left: Dictionary, right: Dictionary) -> bool:
	var comparison := _compare_result(left, right)
	return comparison > 0 if comparison != 0 else left.id < right.id


static func _compare_result(left: Dictionary, right: Dictionary) -> int:
	if left.get("format") == "infinite" and right.get("format") == "infinite":
		for key in ["stage", "cleared"]:
			var a := int(left.get(key, 0))
			var b := int(right.get(key, 0))
			if a != b:
				return 1 if a > b else -1
	return LexifoldScoreNumber.compare(left.score, right.score)


func clear() -> bool:
	var data := load_state()
	if data.is_empty():
		return false
	data.runs.clear()
	return LexifoldRunController._write_bytes(path, var_to_bytes(data)) == OK
