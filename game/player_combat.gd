extends RefCounted
const WINDUP := 0.12
const ACTIVE := 0.10
const RECOVERY := 0.30
const REACH := 65.0
const HEIGHT := 30.0
var state := "idle"
var direction := 1.0
var remaining := 0.0
var hit_consumed := false
func reset() -> void:
	state = "idle"
	remaining = 0.0
	hit_consumed = false
	direction = 1.0
func begin(facing: float) -> bool:
	if state != "idle":
		return false
	direction = -1.0 if facing < 0.0 else 1.0
	state = "windup"
	remaining = WINDUP
	hit_consumed = false
	return true
func step(dt: float, origin: Vector2, target: Vector2) -> bool:
	# Fixed physics step; a strike can connect only once per attack.
	if state == "idle":
		return false
	remaining -= maxf(dt,0.0)
	if state == "windup" and remaining <= 0.000001:
		state = "active"
		remaining = ACTIVE
	elif state == "active" and remaining <= 0.000001:
		state = "recover"
		remaining = RECOVERY
	elif state == "recover" and remaining <= 0.000001:
		reset()
	if state != "active" or hit_consumed:
		return false
	var offset := target - origin
	if offset.x * direction >= 0.0 and absf(offset.y) <= HEIGHT and offset.length() <= REACH:
		hit_consumed = true
		return true
	return false
