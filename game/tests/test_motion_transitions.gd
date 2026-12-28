extends SceneTree
const Motor = preload("res://player_motor.gd")
const Rules = preload("res://rules.gd")
const Pose = preload("res://character_pose.gd")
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
	var dt := 1.0/60.0
	m.step(dt,0,true,false,r)
	var frames := 0
	for i in range(90):
		m.step(dt,0,false,false,r)
		if m.state == "land":
			frames += 1
	check(frames >= 6 and frames <= 9,"landing persists for recovery interval")
	check(m.state == "idle","landing eventually resolves")
	m.reset(Vector2(80,410))
	check(m.landing_remaining == 0.0,"reset clears recovery")
	var p = Pose.new()
	p.reset()
	var before: Vector2 = p.joints()["foot_r"]
	p.update(dt,"rise",0)
	var actual: Vector2 = p.joints()["foot_r"]
	var target: Vector2 = p.target_joints()["foot_r"]
	check(actual.distance_to(target) < before.distance_to(target) and actual != target,"displayed pose blends without snapping")
	for i in range(60):
		p.update(dt,"rise",0)
	var settled: Vector2 = p.joints()["foot_r"]
	check(settled.distance_to(target) < 0.01,"pose converges")
	p.reset()
	check(p.joints() == p.target_joints(),"respawn clears animation history")
	print("TRANSITIONS_SUITE_COMPLETE")
	quit(1 if failures else 0)
