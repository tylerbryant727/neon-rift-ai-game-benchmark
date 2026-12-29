extends RefCounted
const PATROL_SPEED := 35.0
const CHASE_SPEED := 65.0
const DETECT_RANGE := 140.0
const STRIKE_RANGE := 42.0
const WINDUP := 0.35
const RECOVERY := 0.65
var position := Vector2(790,410)
var direction := -1.0
var state := "patrol"
var remaining := 0.0
func reset() -> void:
	position = Vector2(790,410)
	direction = -1.0
	reset_attack()
func reset_attack() -> void:
	state = "patrol"
	remaining = 0.0
func react_to_hit(health: int) -> void:
	state = "defeated" if health <= 0 else "stagger"
	remaining = 0.0 if health <= 0 else 0.2
func step(dt: float, target: Vector2, alive: bool) -> bool:
	if not alive:
		state = "defeated"
		return false
	var distance := position.distance_to(target)
	if state == "windup":
		remaining -= dt
		if remaining <= 0.0:
			state = "recover"
			remaining = RECOVERY
			return distance <= STRIKE_RANGE
		return false
	if state == "recover" or state == "stagger":
		remaining -= dt
		if remaining > 0.0:
			return false
		state = "patrol"
	if distance <= STRIKE_RANGE:
		state = "windup"
		remaining = WINDUP
	elif distance <= DETECT_RANGE:
		state = "chase"
		direction = signf(target.x - position.x)
		position.x = clampf(position.x + direction * CHASE_SPEED * dt,735,865)
	else:
		state = "patrol"
		if position.x <= 740:
			direction = 1.0
		elif position.x >= 860:
			direction = -1.0
		position.x = clampf(position.x + direction * PATROL_SPEED * dt,735,865)
	return false
func tint() -> Color:
	match state:
		"windup": return Color("fbbf24")
		"stagger": return Color("ffffff")
		"recover": return Color("a96c62")
		_: return Color("e07a5f")
