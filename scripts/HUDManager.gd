class_name HUDManager extends CanvasLayer

signal error(message: String)

@onready var hud = get_parent().get_node("HUD")
@onready var money_label: Label = hud.get_node("MoneyLabel")
@onready var error_label: Label = hud.get_node("ErrorLabel")
@onready var error_timer: Timer = hud.get_node("ErrorTimer")
@onready var xp_label: Label = hud.get_node("XPLabel")

func _ready() -> void:
	error_timer.timeout.connect(_on_error_timeout)
	error.connect(_on_error_received)
	error_label.text = ""
	
	XpManager.xp_changed.connect(_on_xp_changed)

func _process(_delta: float) -> void:
	update_money_display(MoneyManager.money)

func update_money_display(amount: int) -> void: 
	money_label.text = "Peníze: $%d" % amount

func _on_error_received(message: String) -> void:
	if not error_label.text.is_empty(): 
		return
	
	error_label.text = message
	error_timer.start(3.0)

func _on_error_timeout() -> void:
	error_label.text = ""
	
func _on_xp_changed():
	xp_label.text = "XP: " + str(XpManager.xp)
