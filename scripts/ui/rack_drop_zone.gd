class_name LexifoldRackDropZone
extends PanelContainer

signal tile_returned(cell: Vector3i, id: int)
signal tile_reordered(point: Vector2, id: int)


func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return is_return(data) or is_rack_drag(data)


static func is_return(data: Variant) -> bool:
	return data is Dictionary and data.get("lexifold_tile") is int and data.get("source") is Vector3i


static func is_rack_drag(data: Variant) -> bool:
	return data is Dictionary and data.get("lexifold_tile") is int and not data.has("source")


func _drop_data(point: Vector2, data: Variant) -> void:
	if is_return(data):
		tile_returned.emit(data.source, data.lexifold_tile)
	elif is_rack_drag(data):
		tile_reordered.emit(get_global_transform_with_canvas() * point, data.lexifold_tile)
