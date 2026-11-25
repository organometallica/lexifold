class_name LexifoldRack
extends RefCounted

var tiles: Array[LexifoldTile] = []


func tile_by_id(instance_id: int) -> LexifoldTile:
	for tile in tiles:
		if tile.instance_id == instance_id:
			return tile
	return null
