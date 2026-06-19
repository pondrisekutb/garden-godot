class_name ContractManager extends Node

signal resize_farm(new_size: int)

const OFFER_TIMEOUT = 10.0
const EXPANSION_STEP_MIN = 1
const EXPANSION_STEP_MAX = 3
const GENERATION_INTERVAL = 30.0

@onready var grid_manager = get_parent().get_node("GridManager")
@onready var plant_manager = get_parent().get_node("PlantManager")
@onready var hud_manager = get_parent().get_node("HUDManager")
@onready var contract_panel = get_parent().get_node("HUD/ContractPanel")
@onready var contract_label = contract_panel.get_node("HBoxContainer/ContractLabel")
@onready var accept_btn = contract_panel.get_node("HBoxContainer/AcceptButton")
@onready var contract_timer = contract_panel.get_node("ContractTimer")
@onready var offer_timer = contract_panel.get_node("OfferTimer")

var active_challenge = null
var is_challenge_active = false
var generation_timer = 0.0

func _ready() -> void:
	contract_panel.hide()
	_connect_signals()

func _process(delta: float) -> void:
	if is_challenge_active:
		_update_active_challenge_ui()
	else:
		_handle_generation_timer(delta)

func _connect_signals() -> void:
	accept_btn.pressed.connect(_on_accept_pressed)
	contract_timer.timeout.connect(_on_challenge_failed)
	offer_timer.timeout.connect(_on_offer_expired)

func _on_accept_pressed() -> void:
	offer_timer.stop()
	
	match active_challenge.type:
		"expansion": _handle_expansion_acceptance()
		"reduction": _handle_reduction_acceptance()
		"harvest":   _handle_harvest_acceptance()
	
	if active_challenge.type != "harvest":
		contract_panel.hide()
	accept_btn.hide()

func _handle_generation_timer(delta: float) -> void:
	generation_timer += delta
	if generation_timer > GENERATION_INTERVAL:
		generation_timer = 0.0
		if randf() < 0.4:
			generate_challenge()

func generate_challenge() -> void:
	var type = _pick_random_challenge_type()
	
	match type:
		"expansion": _prepare_expansion_challenge()
		"reduction": _prepare_reduction_challenge()
		"harvest":   _prepare_harvest_challenge()
		
	_show_offer()

func _pick_random_challenge_type() -> String:
	var roll = randf()
	if roll < 0.3: return "expansion"
	if roll < 0.6 and grid_manager.size > 2: return "reduction"
	return "harvest"

func _prepare_harvest_challenge() -> void:
	var types = plant_manager.get_types()
	active_challenge = {
		"type": "harvest",
		"target": types.pick_random(),
		"amount": randi_range(3, grid_manager.size ** 2),
		"reward": randi_range(100, 600),
		"penalty": randf_range(0.10, 0.30),
		"time": randf_range(15.0, 60.0)
	}
	var penalty = MoneyManager.money * active_challenge.penalty
	_set_label("Vypěstuj %d x %s! (Odměna: $%d, Čas: %ds, Pokuta za nesplnění: $%d)" % [
		active_challenge.amount, active_challenge.target.capitalize(), active_challenge.reward, int(active_challenge.time), penalty
	])

func _prepare_expansion_challenge() -> void:
	var growth = randi_range(EXPANSION_STEP_MIN, EXPANSION_STEP_MAX)
	var new_size = grid_manager.size + growth
	var price = int((new_size * 2500) * grid_manager.size)
	
	active_challenge = {
		"type": "expansion",
		"new_size": new_size,
		"price": price,
		"xp": 2000 * growth,
		"time": 60.0
	}
	_set_label("ROZŠÍŘENÍ: Chceš pole rozšířit o %d řady? Cena: $%d" % [growth, price])

func _prepare_reduction_challenge() -> void:
	var reduction_amount = randi_range(1, 4)
	var size = _get_safe_reduction_size(reduction_amount)
	if size == 0:
		hud_manager.error.emit("Nemáte pole větší jak 2x2. Operace zamítnuta.")
		return
		
	var new_size = grid_manager.size - size
	active_challenge = {
		"type": "reduction",
		"new_size": new_size,
		"refund": int(500 * grid_manager.size),
		"time": 60.0
	}
	_set_label("ODKUP: Odkoupíme část pole - %d řady. Dostaneš: %d$" % [size, active_challenge.refund])

func _get_safe_reduction_size(reduction_amount: int) -> int:
	var new_size = grid_manager.size - reduction_amount
	return 0 if new_size < 2 else new_size

func _handle_expansion_acceptance() -> void:
	if not _is_farm_clear_for_reduction():
		hud_manager.error.emit("Pole nejsou prázdné! Máte nedopěstované plodiny")
		return
		
	if MoneyManager.money >= active_challenge.price and XpManager.xp >= active_challenge.xp:
		MoneyManager.money -= active_challenge.price
		XpManager.update_xp(-active_challenge.xp)
		_execute_resize(active_challenge.new_size)
	else:
		hud_manager.error.emit("Nedostatek peněz nebo XP!")

func _handle_reduction_acceptance() -> void:
	if _is_farm_clear_for_reduction():
		MoneyManager.money += active_challenge.refund
		_execute_resize(active_challenge.new_size)
	else:
		hud_manager.error.emit("Pole nejsou prázdné! Máte nedopěstované plodiny")

func _handle_harvest_acceptance() -> void:
	is_challenge_active = true
	contract_timer.start(active_challenge.time)
	_set_label("PŘIJATO: Čekám na %s..." % active_challenge.target.capitalize())

func _execute_resize(new_size: int) -> void:
	resize_farm.emit(new_size)
	hud_manager.error.emit("Pole upraveno na %dx%d!" % [new_size, new_size])

func _is_farm_clear_for_reduction() -> bool:
	var plants = get_tree().get_nodes_in_group("plants")
	return plants.is_empty()
	
func _show_offer() -> void:
	contract_panel.show()
	accept_btn.show()
	offer_timer.start(OFFER_TIMEOUT)

func _set_label(text: String) -> void:
	contract_label.text = text

func _update_active_challenge_ui() -> void:
	if not contract_timer.is_stopped():
		contract_label.text = "PŘIJATO: %d x %s! Zbývá: %ds" % [
			active_challenge.amount, active_challenge.target.capitalize(), int(contract_timer.time_left)
		]

func check_harvest(plant_name: String) -> bool:
	if not is_challenge_active: return true
	if plant_name == active_challenge.target:
		active_challenge.amount -= 1
		if active_challenge.amount <= 0:
			_complete_harvest()
			return true
		return true
	return false

func _complete_harvest() -> void:
	is_challenge_active = false
	contract_panel.hide()
	MoneyManager.money += active_challenge.reward
	hud_manager.error.emit("Splněno! +$%d" % active_challenge.reward)

func _on_challenge_failed() -> void:
	if is_challenge_active:
		MoneyManager.money *= (1.0 - active_challenge.penalty)
		hud_manager.error.emit("Nestihl jsi to!")
	is_challenge_active = false
	contract_panel.hide()

func _on_offer_expired() -> void:
	if contract_panel.visible and not is_challenge_active:
		contract_panel.hide()
