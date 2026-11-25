class_name LexifoldBoard
extends RefCounted

var _tiles: Dictionary[Vector3i, LexifoldTile] = {}
var _occupied_ids: Dictionary[int, bool] = {}


func tile_at(cell: Vector3i) -> LexifoldTile:
	return _tiles.get(cell)


func occupied(cell: Vector3i) -> bool:
	return _tiles.has(cell)


func has_tile_id(instance_id: int) -> bool:
	return _occupied_ids.has(instance_id)


func size() -> int:
	return _tiles.size()


# Storage guard. The controller applies only fully evaluated moves.
func add_tile(cell: Vector3i, tile: LexifoldTile) -> bool:
	if tile == null or occupied(cell) or has_tile_id(tile.instance_id):
		return false
	_tiles[cell] = tile
	_occupied_ids[tile.instance_id] = true
	return true


func sorted_cells() -> Array[Vector3i]:
	var cells: Array[Vector3i] = _tiles.keys()
	cells.sort_custom(LexifoldGrid.coordinate_less)
	return cells


# Inclusive integer bounds, empty array for an empty board.
func bounds() -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for cell in _tiles:
		if result.is_empty():
			result.assign([cell, cell])
		else:
			result[0] = result[0].min(cell)
			result[1] = result[1].max(cell)
	return result


func cells_in_slice(plane: LexifoldGrid.PlacementPlane, slice: int) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	var normal := LexifoldGrid.SLICE_NORMALS[plane]
	for cell in sorted_cells():
		if cell[normal] == slice:
			result.append(cell)
	return result


func occupied_slices(plane: LexifoldGrid.PlacementPlane) -> Array[int]:
	var slices: Dictionary[int, bool] = {}
	var normal := LexifoldGrid.SLICE_NORMALS[plane]
	for cell in _tiles:
		slices[cell[normal]] = true
	var result: Array[int] = slices.keys()
	result.sort()
	if result.is_empty():
		result.append(0)
	return result


# Any existing cube in the slice can be reused in a primary run.
func anchors(plane: LexifoldGrid.PlacementPlane, slice: int) -> Array[Vector3i]:
	return cells_in_slice(plane, slice)


func neighbors(cell: Vector3i,
		overlay: Dictionary[Vector3i, LexifoldTile] = {}) -> Array[Vector3i]:
	var result: Array[Vector3i] = []
	for axis in LexifoldGrid.POSITIVE_STEPS.size():
		for direction in [-1, 1]:
			if LexifoldGrid.can_step(cell, axis, direction):
				var next: Vector3i = cell + LexifoldGrid.POSITIVE_STEPS[axis] * direction
				if occupied(next) or overlay.has(next):
					result.append(next)
	return result


func axis_count(cell: Vector3i, overlay: Dictionary[Vector3i, LexifoldTile] = {}) -> int:
	var count := 0
	for axis in LexifoldGrid.POSITIVE_STEPS.size():
		var step := LexifoldGrid.POSITIVE_STEPS[axis]
		if (LexifoldGrid.can_step(cell, axis, -1) and
				(occupied(cell - step) or overlay.has(cell - step))) or (
				LexifoldGrid.can_step(cell, axis, 1) and
				(occupied(cell + step) or overlay.has(cell + step))):
			count += 1
	return count


func run_at(cell: Vector3i, axis: LexifoldGrid.Axis,
		overlay: Dictionary[Vector3i, LexifoldTile] = {}) -> LexifoldWordRun:
	if not occupied(cell) and not overlay.has(cell):
		return null
	var step := LexifoldGrid.POSITIVE_STEPS[axis]
	var start := cell
	while LexifoldGrid.can_step(start, axis, -1) and \
			(occupied(start - step) or overlay.has(start - step)):
		start -= step
	var current := start
	var letters := PackedStringArray()
	while true:
		var tile: LexifoldTile = overlay.get(current, tile_at(current))
		letters.append(tile.letter)
		if not LexifoldGrid.can_step(current, axis, 1) or \
				(not occupied(current + step) and not overlay.has(current + step)):
			return LexifoldWordRun.new(axis, start, current, "".join(letters))
		current += step
	return null


func snapshot() -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	for cell in sorted_cells():
		entries.append({"cell": cell, "tile": tile_at(cell).snapshot()})
	return entries


static func restore(entries: Array) -> LexifoldBoard:
	var board := LexifoldBoard.new()
	for entry in entries:
		if not entry is Dictionary or not entry.get("cell") is Vector3i or \
				not entry.get("tile") is Dictionary:
			return null
		var tile := LexifoldTile.restore(entry.tile)
		if tile == null or tile.letter.is_empty() or not board.add_tile(entry.cell, tile):
			return null
	return board
