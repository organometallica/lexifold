class_name LexifoldPlacementDraft
extends RefCounted

var axis: LexifoldGrid.Axis
var slice: int
# Zero leaves the presentation preference to the deterministic default.
var reading_sign: int = 0
var placements: Array[TilePlacement] = []


class TilePlacement:
	var cell: Vector3i
	var tile_id: int
	var blank_letter: String

	func _init(coordinate: Vector3i, id: int, assignment: String) -> void:
		cell = coordinate
		tile_id = id
		blank_letter = assignment


func _init(primary_axis: LexifoldGrid.Axis, slice_index: int) -> void:
	axis = primary_axis
	slice = slice_index


func place(cell: Vector3i, tile_id: int, blank_letter: String = "") -> void:
	placements.append(TilePlacement.new(cell, tile_id, blank_letter))
