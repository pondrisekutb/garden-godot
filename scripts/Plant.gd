class_name Plant extends Node3D

signal finished(marker: Marker3D, data: Dictionary, rotten: bool)
signal error(message: String)

const SCALE_MIN = Vector3(0.01, 0.01, 0.01)
const SCALE_MAX = Vector3.ONE

var _is_ready := false
var _data: Dictionary
var _marker: Marker3D
var _contract_manager: ContractManager

func setup(plant_data: Dictionary, marker_instance: Marker3D, cm: ContractManager) -> void:
	_data = plant_data
	_marker = marker_instance
	_contract_manager = cm
	
	global_position = marker_instance.global_position
	
	_apply_visuals(plant_data)
	_start_growth_animation(plant_data["growth_time"])
	
	$Timer.start(plant_data["growth_time"])
	$RotTimer.start(plant_data["growth_time"] + 12.0)
	
	$Timer.timeout.connect(_on_ready_timeout)
	$RotTimer.timeout.connect(_on_rot_timeout)

func _start_growth_animation(time: float) -> void:
	scale = SCALE_MIN
	var tween = create_tween()
	tween.tween_property(self, "scale", SCALE_MAX, time + 1).set_trans(Tween.TRANS_ELASTIC)
	tween.parallel().tween_property(self, "rotation_degrees:y", 360, time + 1)

func _start_idle_animation() -> void:
	var tween = create_tween().set_loops()
	tween.tween_property(self, "position:y", position.y + 0.5, 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "position:y", position.y, 0.4).set_trans(Tween.TRANS_BOUNCE)

func _on_input_event(_camera, event: InputEvent, _pos, _normal, _shape) -> void:
	if not event.is_action_pressed("click") or not _is_ready: 
		return
	
	get_viewport().set_input_as_handled()	
	
	if not _contract_manager.check_harvest(_data["name"]):
		error.emit("O tuhle plodinu není zájem!")
		return
	
	_harvest()

func _harvest() -> void:
	MoneyManager.add_funds(_data["profit"])
	finished.emit(_marker, _data, false)
	queue_free()

func _on_ready_timeout() -> void:
	_is_ready = true
	_start_idle_animation()

func _on_rot_timeout() -> void:
	error.emit("Plodina shnila!")
	finished.emit(_marker, _data, true)
	queue_free()

func _apply_visuals(data: Dictionary) -> void:
	var sprite = get_node_or_null("Sprite3D")
	if sprite and data.has("icon"):
		sprite.texture = load(data["icon"])
