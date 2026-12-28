extends SceneTree
const Pose = preload("res://character_pose.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)
func _initialize() -> void:
	var p = Pose.new()
	var idle: Dictionary = p.target_joints()
	check(idle["foot_l"].y == 0 and idle["foot_r"].y == 0, "idle feet grounded")
	p.update(0.02, "run", 230)
	var run: Dictionary = p.target_joints()
	check(run["foot_l"] != run["foot_r"], "run limbs alternate")
	p.update(0.02, "rise", 230)
	var rise: Dictionary = p.target_joints()
	check(rise["foot_l"].y < 0 and rise["foot_r"].y < 0, "rise pose lifts feet")
	p.update(0.02, "fall", 230)
	check(p.target_joints()["foot_r"] != rise["foot_r"], "fall differs from ascent")
	p.update(0.02, "land", 0)
	check(p.target_joints()["hip"].y > idle["hip"].y, "landing crouch")
	p.update(0.02, "dash", 620)
	check(p.target_joints()["shoulder"].x > idle["shoulder"].x, "dash leans forward")
	p.update(0.02, "idle", 0)
	check(p.target_joints() == idle, "idle restores pose")
	print("POSE_SUITE_COMPLETE")
	quit(1 if failures else 0)
