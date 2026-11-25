class_name LexifoldTurnState
extends RefCounted

# Global, zero-based turn index across stages.
var index: int = 0
var scheduled_plane: LexifoldGrid.PlacementPlane = LexifoldGrid.PlacementPlane.XY
var has_plane_override: bool = false
var override_plane: LexifoldGrid.PlacementPlane = LexifoldGrid.PlacementPlane.XY
var last_anchor: Vector3i = Vector3i.ZERO


func active_plane() -> LexifoldGrid.PlacementPlane:
	if has_plane_override:
		return override_plane
	return scheduled_plane


func next_plane(rules: LexifoldRulesContent) -> LexifoldGrid.PlacementPlane:
	return rules.plane_for_turn(index + 1)


func default_slice() -> int:
	return last_anchor[LexifoldGrid.SLICE_NORMALS[active_plane()]]


func advance(rules: LexifoldRulesContent) -> void:
	scheduled_plane = next_plane(rules)
	index += 1
	has_plane_override = false
	override_plane = scheduled_plane
