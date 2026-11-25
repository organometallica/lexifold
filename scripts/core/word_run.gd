class_name LexifoldWordRun
extends RefCounted

var axis: LexifoldGrid.Axis
var start_cell: Vector3i
var end_cell: Vector3i
var spelling: String
var accepted_readings: Array[String] = []
var reading_sign: int = 1


func resolve_reading(lexicon: LexifoldLexicon, minimum: int, preferred: int = 0) -> bool:
	var forward := spelling if reading_sign > 0 else spelling.reverse()
	var reverse := forward.reverse()
	var forward_valid := lexicon.contains(forward, minimum)
	var reverse_valid := lexicon.contains(reverse, minimum)
	accepted_readings.clear()
	if forward_valid:
		accepted_readings.append(forward)
	if reverse_valid and reverse != forward:
		accepted_readings.append(reverse)
	var use_reverse := (reverse_valid and not forward_valid) or (preferred < 0 and forward_valid == reverse_valid)
	spelling = reverse if use_reverse else forward
	reading_sign = -1 if use_reverse else 1
	return forward_valid or reverse_valid


func _init(word_axis: LexifoldGrid.Axis, first_cell: Vector3i, last_cell: Vector3i,
		word: String) -> void:
	axis = word_axis
	start_cell = first_cell
	end_cell = last_cell
	spelling = word


func canonical_key() -> Array:
	return [axis, start_cell, end_cell]


func cells() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var current := start_cell
	var step := LexifoldGrid.POSITIVE_STEPS[axis]
	for index in spelling.length():
		result.append(current)
		if current != end_cell:
			current += step
	return result
