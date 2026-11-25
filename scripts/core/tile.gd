class_name LexifoldTile
extends RefCounted

enum Milestone { JUNCTION = 1, NEXUS = 2 }

var instance_id: int
var letter: String
var printed_value: int
var is_blank: bool
var enchantment_id: StringName = &""
var growth_count: int = 0
var milestone_mask: int = 0


func _init(id: int, face: String, value: int, blank: bool = false) -> void:
	instance_id = id
	letter = face
	printed_value = value
	is_blank = blank


func snapshot() -> Dictionary:
	return {"id": instance_id, "letter": letter, "value": printed_value, "blank": is_blank,
		"enchantment": enchantment_id, "growth": growth_count, "milestones": milestone_mask}


static func restore(data: Dictionary) -> LexifoldTile:
	if not data.get("id") is int or data.id <= 0 or not data.get("letter") is String or \
			not data.get("value") is int or data.value < 0 or not data.get("blank") is bool or \
			not data.get("enchantment") is StringName or not data.get("growth") is int or \
			data.growth < 0 or not data.get("milestones") is int or \
			data.milestones < 0 or data.milestones > 3:
		return null
	var face: String = data.letter
	if (not data.blank or not face.is_empty()) and \
			(face.length() != 1 or not LexifoldLexicon.ascii_letters(face) or face != face.to_upper()):
		return null
	if data.blank and data.value != 0:
		return null
	var tile := LexifoldTile.new(data.id, face, data.value, data.blank)
	tile.enchantment_id = data.enchantment
	tile.growth_count = data.growth
	tile.milestone_mask = data.milestones
	return tile
