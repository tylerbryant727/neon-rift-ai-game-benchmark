extends RefCounted
class_name GameRules
var health: int = 3
var cooldown: float = 0.0
var dash_remaining: float = 0.0
func tick(dt: float) -> void:
	cooldown = maxf(0.0, cooldown - dt)
	dash_remaining = maxf(0.0, dash_remaining - dt)
func dash() -> bool:
	if cooldown > 0.0:
		return false
	cooldown = 1.0
	dash_remaining = 0.18
	return true
func damage() -> bool:
	if dash_remaining > 0.0 or health <= 0:
		return false
	health -= 1
	return true
