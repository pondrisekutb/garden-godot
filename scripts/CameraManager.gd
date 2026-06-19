class_name CameraManager extends Camera3D

const DRAG_SENSITIVITY = 0.25

var _is_dragging := false

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
		
	if event is InputEventMouseMotion and _is_dragging:
		_handle_mouse_drag(event.relative)

func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_RIGHT:
		_is_dragging = event.pressed

func _handle_mouse_drag(motion: Vector2) -> void:
	var move_vector := _calculate_move_vector(motion)
	global_position += move_vector

func _calculate_move_vector(motion: Vector2) -> Vector3:
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	
	forward.y = 0
	right.y = 0
	
	var movement = (right * -motion.x + forward * motion.y).normalized()
	return movement * DRAG_SENSITIVITY
