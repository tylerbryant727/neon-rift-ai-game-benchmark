extends RefCounted
const RUN_SPEED := 230.0
const ACCELERATION := 1500.0
const DECELERATION := 1900.0
const GRAVITY := 1150.0
const JUMP_SPEED := 480.0
const DASH_SPEED := 620.0
const GROUND := 410.0
const Geometry = preload("res://platform_geometry.gd")
var geometry: Geometry = Geometry.new()
var position := Vector2(80, GROUND)
var velocity := Vector2.ZERO
var facing := 1.0
var state := "idle"
const LAND_DURATION := 0.12
var landing_remaining := 0.0
var jump_edge := false
var dash_edge := false
func reset(at: Vector2) -> void:
	position = at
	velocity = Vector2.ZERO
	facing = 1.0
	state = "idle"
	landing_remaining = 0.0
	jump_edge = false
	dash_edge = false
func step(dt: float, axis: float, jump: bool, dash: bool, rules: GameRules) -> void:
	landing_remaining = maxf(0.0, landing_remaining - dt)
	axis = clampf(axis, -1.0, 1.0)
	var grounded := geometry.supported(position)
	position = geometry.advance(dt, position)
	if axis != 0.0 and rules.dash_remaining <= 0.0:
		facing = signf(axis)
	if dash and not dash_edge:
		rules.dash()
	dash_edge = dash
	if jump and not jump_edge and grounded:
		velocity.y = -JUMP_SPEED
		landing_remaining = 0.0
	jump_edge = jump
	velocity.y += GRAVITY * dt
	if rules.dash_remaining > 0.0:
		velocity.x = facing * DASH_SPEED
	else:
		var rate := ACCELERATION if axis != 0.0 else DECELERATION
		velocity.x = move_toward(velocity.x, axis * RUN_SPEED, rate * dt)
	var previous := position
	var proposed := position + velocity * dt
	proposed.x = clampf(proposed.x, 16.0, 944.0)
	position = geometry.resolve(previous, proposed, velocity.y)
	var now_grounded := geometry.supported(position) and velocity.y >= 0.0
	if now_grounded:
		velocity.y = 0.0
	if not grounded and now_grounded:
		landing_remaining = LAND_DURATION
	if rules.dash_remaining > 0.0:
		state = "dash"
	elif not now_grounded:
		state = "rise" if velocity.y < 0.0 else "fall"
	elif landing_remaining > 0.0:
		state = "land"
	elif absf(velocity.x) > 1.0:
		state = "run"
	else:
		state = "idle"
