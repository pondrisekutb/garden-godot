extends Node

signal xp_changed(new_xp: float)

var xp = 0.0

func update_xp(amount: float):
	xp += amount
	xp_changed.emit()
	
