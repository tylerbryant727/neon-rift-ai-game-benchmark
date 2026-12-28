extends SceneTree
const Motor = preload("res://player_motor.gd")
const Rules = preload("res://rules.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)
func _initialize() -> void:
	var m = Motor.new()
	var r = Rules.new()
	var dt := 1.0 / 60.0
	m.step(dt, 1, false, false, r)
	check(m.velocity.x > 0 and m.velocity.x < Motor.RUN_SPEED, "gradual acceleration")
	for i in range(30):
		m.step(dt, 1, false, false, r)
	check(is_equal_approx(m.velocity.x, Motor.RUN_SPEED), "speed cap")
	m.step(dt, 0, false, false, r)
	check(m.velocity.x > 0 and m.velocity.x < Motor.RUN_SPEED, "gradual braking")
	for i in range(30):
		m.step(dt, 0, false, false, r)
	check(m.state == "idle" and m.velocity.x == 0, "idle after braking")
	m.step(dt, 0, true, false, r)
	check(m.state == "rise" and m.velocity.y < 0, "jump ascent state")
	var saw_fall := false
	var saw_land := false
	for i in range(90):
		m.step(dt, 0, true, false, r)
		saw_fall = saw_fall or m.state == "fall"
		saw_land = saw_land or m.state == "land"
	check(saw_fall and saw_land, "fall and landing states")
	check(m.position.y == Motor.GROUND and m.velocity.y == 0, "held jump does not repeat")
	m.step(dt, -1, false, true, r)
	check(m.state == "dash" and m.velocity.x == -Motor.DASH_SPEED, "directional dash state")
	m.reset(Vector2(680, 410))
	check(m.position == Vector2(680, 410) and m.velocity == Vector2.ZERO, "reset clears momentum")
	print("MOTOR_SUITE_COMPLETE")
	quit(1 if failures else 0)
