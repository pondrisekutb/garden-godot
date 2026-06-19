class_name Main extends Node3D

@onready var farm_manager: FarmManager = $FarmManager
@onready var contract_manager: ContractManager = $ContractManager
@onready var plant_manager: PlantManager = $PlantManager
@onready var hud: HUDManager = $HUDManager

func _ready() -> void:
	_setup_connections()
	farm_manager.update_size(farm_manager.grid_manager.size)

func _setup_connections() -> void:
	farm_manager.tile_selected.connect(_on_tile_clicked)
	contract_manager.resize_farm.connect(farm_manager.update_size)
	plant_manager.plant_error.connect(hud.error.emit)
	plant_manager.plant_harvested.connect(_on_plant_harvested)
	XpManager.xp_changed.emit()

func _on_tile_clicked(marker: Marker3D) -> void:
	var data = plant_manager.get_current_plant_type()	
	
	if not MoneyManager.try_spend(data["cost"]):
		hud.error.emit("Nedostatek peněz!")
		return
	
	plant_manager.try_spawn_plant(
		marker, 
		data, 
		farm_manager.grid_manager, 
		contract_manager
	)

func _on_plant_harvested(_marker: Marker3D, _data: Dictionary, rotten: bool) -> void:
	if rotten: return
	
	var xp = randi_range(1, 10)
	XpManager.update_xp(xp)
