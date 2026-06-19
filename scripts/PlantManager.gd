class_name PlantManager extends Node

signal plant_error(message: String)
signal plant_harvested(marker: Marker3D, data: Dictionary, rotten: bool)
signal destroy_plants(message: String)

@onready var _grid_manager = get_parent().get_node("GridManager")

const PLANT_LIBRARY = [
	{"name": "Sedmikráska", "cost": 10, "profit": 25, "growth_time": 5.0, "icon": "res://assets/plant/Daisy.png"},
	{"name": "Narcis", "cost": 15, "profit": 40, "growth_time": 8.0, "icon": "res://assets/plant/Daffodil.png"},
	{"name": "Tulipán", "cost": 40, "profit": 120, "growth_time": 20.0, "icon": "res://assets/plant/Tulip.png"},
	{"name": "Sluncovka", "cost": 60, "profit": 200, "growth_time": 30.0, "icon": "res://assets/plant/Poppy.png"},
	{"name": "Lavandule", "cost": 80, "profit": 280, "growth_time": 40.0, "icon": "res://assets/plant/Lavender.png"},
	{"name": "Růže", "cost": 150, "profit": 600, "growth_time": 90.0, "icon": "res://assets/plant/Rose.png"},
	{"name": "Orchidej", "cost": 250, "profit": 1100, "growth_time": 150.0, "icon": "res://assets/plant/Orchid.png"},
	{"name": "Slunečnice", "cost": 400, "profit": 2000, "growth_time": 300.0, "icon": "res://assets/plant/Sunflower.png"}
]

var _current_index := 0
var _ui_components: Dictionary
var _plant_scene = preload("res://scenes/Plant.tscn")

func _ready() -> void:
	var hud_root = get_parent().get_node("HUD/VBoxContainer")
	_ui_components = {
		"image": hud_root.get_node("HBoxContainer/PlantImage"),
		"label": hud_root.get_node("HBoxContainer/Label"),
		"cost": hud_root.get_node("HBoxContainer2/CostLabel"),
		"profit": hud_root.get_node("HBoxContainer2/ProfitLabel")
	}
	_update_ui()
	
	destroy_plants.connect(_on_destroy_plants)

func get_types() -> Array:
	var names = []
	for plant in PLANT_LIBRARY:
		names.append(plant["name"])
		
	return names

func get_current_plant_type() -> Dictionary:
	return PLANT_LIBRARY[_current_index]

func _on_prev_btn_pressed() -> void:
	_change_index(-1)

func _on_next_btn_pressed() -> void:
	_change_index(1)

func _change_index(delta: int) -> void:
	_current_index = posmod(_current_index + delta, PLANT_LIBRARY.size())
	_update_ui()

func _update_ui() -> void:
	var data = get_current_plant_type()
	_ui_components.image.texture = load(data["icon"])
	_ui_components.label.text = data["name"]
	_ui_components.cost.text = "Cena: $%d" % data["cost"]
	_ui_components.profit.text = "Výdělek: $%d" % data["profit"]

func try_spawn_plant(marker: Marker3D, data: Dictionary, grid_manager: GridManager, contract_manager: Node) -> void:
	if grid_manager.is_occupied(marker):
		plant_error.emit("Pole je obsazeno!")
		return
	
	grid_manager.set_occupied(marker, true)
	
	var plant = _plant_scene.instantiate()
	add_child(plant)
	plant.add_to_group("plants")
	plant.setup(data, marker, contract_manager)
	plant.finished.connect(_on_plant_finished)
	plant.finished.connect(plant_harvested.emit)
	plant.error.connect(plant_error.emit)

func _on_plant_finished(marker: Marker3D, _plant_data: Dictionary, _rotten: bool) -> void:
	_grid_manager.set_occupied(marker, false)

func _on_destroy_plants(message: String):
	get_tree().call_group("plants", "queue_free")
	plant_error.emit("Plodiny byly odstraněny (" + message + ")")
