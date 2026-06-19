class_name GridManager extends Node3D

const MARKER_Y_OFFSET = 0.1
const DETECTION_RADIUS = 0.6
const SPACING = 1.0

@export var size: int = 4

var _grid_points: Array[Marker3D] = []

func rebuild(new_size: int = size) -> void:
	size = new_size
	_clear_grid()
	_generate_grid()

func get_nearest(pos: Vector3) -> Marker3D:
	var nearest: Marker3D = null
	var min_dist = DETECTION_RADIUS
	
	for marker in _grid_points:
		var dist = marker.position.distance_to(pos)
		if dist < min_dist:
			nearest = marker
			min_dist = dist
	return nearest

func is_occupied(marker: Marker3D) -> bool: 
	return marker.get_meta("is_occupied", false)

func set_occupied(marker: Marker3D, state: bool) -> void: 
	marker.set_meta("is_occupied", state)

func _clear_grid() -> void:
	for marker in _grid_points:
		marker.queue_free()
	_grid_points.clear()

func _generate_grid() -> void:
	for x in range(size):
		for z in range(size):
			_create_marker(x, z)

func _create_marker(x: int, z: int) -> void:
	var marker = Marker3D.new()
	marker.position = _calculate_position(x, z)
	
	set_occupied(marker, false)
	add_child(marker)
	_grid_points.append(marker)

func _calculate_position(x: int, z: int) -> Vector3:
	var offset = -((size - 1) * SPACING) / 2.0
	return Vector3(offset + (x * SPACING), MARKER_Y_OFFSET, offset + (z * SPACING))
