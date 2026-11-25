class_name LexifoldGrid
extends RefCounted

enum Axis { X, Y, Z }
enum PlacementPlane { XY, XZ, YZ }

const POSITIVE_STEPS: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, 0, 1)]
const SLICE_NORMALS: Array[int] = [Axis.Z, Axis.Y, Axis.X]
const CELL_MIN := -2147483648
const CELL_MAX := 2147483647


static func coordinate_less(left: Vector3i, right: Vector3i) -> bool:
	if left.x != right.x:
		return left.x < right.x
	if left.y != right.y:
		return left.y < right.y
	return left.z < right.z


static func legal_axes(plane: PlacementPlane) -> Array[int]:
	var axes: Array[int] = [Axis.X, Axis.Y, Axis.Z]
	axes.erase(SLICE_NORMALS[plane])
	return axes


static func can_step(cell: Vector3i, axis: int, direction: int) -> bool:
	var next: int = cell[axis] + direction
	return next >= CELL_MIN and next <= CELL_MAX
