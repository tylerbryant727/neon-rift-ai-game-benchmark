extends RefCounted
const START := Vector2(80, 410)
const CHECKPOINT := Vector2(680, 410)
var checkpoint_active := false
var enemy_health := 2
var completed := false
var attack_cooldown := 0.0
func tick(dt: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - dt)
func attack(distance: float) -> bool:
	if completed or enemy_health <= 0 or attack_cooldown > 0.0 or distance > 65.0:
		return false
	enemy_health -= 1
	attack_cooldown = 0.4
	return true
func visit(x: float) -> void:
	if x >= CHECKPOINT.x:
		checkpoint_active = true
	if x >= 920.0 and enemy_health == 0 and checkpoint_active:
		completed = true
func spawn() -> Vector2:
	return CHECKPOINT if checkpoint_active else START
