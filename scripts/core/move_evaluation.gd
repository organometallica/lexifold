class_name LexifoldMoveEvaluation
extends RefCounted

enum ErrorCode {
	NOT_PLAYING, STALE_REVISION, EMPTY_DRAFT, WRONG_AXIS, INVALID_SLICE,
	OUTSIDE_SLICE, NON_COLLINEAR, OCCUPIED_CELL, DUPLICATE_CELL, DUPLICATE_TILE,
	TILE_NOT_IN_RACK, INVALID_BLANK, GAP, PRIMARY_TOO_SHORT, ORIGIN_REQUIRED,
	ANCHOR_REQUIRED, INVALID_WORD, CHECKPOINT_FAILED, SCORE_OVERFLOW,
}

class Issue:
	var code: ErrorCode
	var cells: Array[Vector3i]
	var word: LexifoldWordRun

	func _init(reason: ErrorCode, locations: Array[Vector3i], run: LexifoldWordRun) -> void:
		code = reason
		cells = locations
		word = run


var revision: int
var errors: Array[Issue] = []
var primary: LexifoldWordRun
var changed_runs: Array[LexifoldWordRun] = []
var score_events: Array[Dictionary] = []
var total: Variant = 0

# Transaction delta. Tiles here are copies of rack instances.
var new_tiles: Dictionary[Vector3i, LexifoldTile] = {}
var boon_updates: Dictionary = {}
var hardened_cells: Dictionary[Vector3i, int] = {}
var growth_cells: Dictionary[Vector3i, int] = {}
var resource_events: Array[Dictionary] = []
var mastery := 0
var milestone_masks: Dictionary[Vector3i, int] = {}


func _init(state_revision: int) -> void:
	revision = state_revision


func valid() -> bool:
	return errors.is_empty()


func reject(code: ErrorCode, cells: Array[Vector3i] = [], word: LexifoldWordRun = null) -> void:
	errors.append(Issue.new(code, cells, word))
