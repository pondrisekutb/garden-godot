class_name FarmManager extends Node3D

signal tile_selected(marker: Marker3D)

@onready var grid_manager: GridManager = get_parent().get_node("GridManager")
@onready var decal: Decal = get_parent().get_node("Decal")
@onready var floor_mesh: MeshInstance3D = get_parent().get_node("StaticBody3D/MeshInstance3D")

func _process(_delta: float) -> void:
	var marker = grid_manager.get_nearest(_get_mouse_position())
	_update_highlight(marker)
	
	if get_viewport().is_input_handled():
		return
	
	if Input.is_action_just_pressed("click") and marker:
		tile_selected.emit(marker)

func update_size(new_size: int) -> void:
	floor_mesh.mesh.size = Vector2(new_size, new_size)
	grid_manager.rebuild(new_size)
	decal.extents = Vector3(0.5, 1.0, 0.5)

func _update_highlight(marker: Marker3D) -> void:
	decal.visible = (marker != null)
	if marker:
		decal.global_position = marker.global_position

func _get_mouse_position() -> Vector3:
	var camera = get_viewport().get_camera_3d()
	var mouse_pos = get_viewport().get_mouse_position()
	var ray_length = 1000
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * ray_length
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)
	var result = space_state.intersect_ray(query)
	return result.position if result else Vector3.INF
