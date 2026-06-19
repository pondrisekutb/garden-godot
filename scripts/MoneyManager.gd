extends Node3D

@export var money: int = 10

func has_funds(amount: int) -> bool:
	return money >= amount

func try_spend(amount: int) -> bool:
	if not has_funds(amount):
		return false
	
	money -= amount
	return true

func add_funds(amount: int) -> void:
	money += amount
