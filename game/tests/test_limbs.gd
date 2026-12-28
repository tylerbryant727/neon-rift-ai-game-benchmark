extends SceneTree
const Solver = preload("res://limb_solver.gd")
const Pose = preload("res://character_pose.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var root := Vector2.ZERO
	var reachable := Solver.solve(root,Vector2(4,12),9,9,1)
	check(absf(root.distance_to(reachable[0])-9)<0.001,"upper segment length")
	check(absf(reachable[0].distance_to(reachable[1])-9)<0.001,"lower segment length")
	check(reachable[1].distance_to(Vector2(4,12))<0.001,"reachable endpoint preserved")
	var distant := Solver.solve(root,Vector2(0,100),9,9,1)
	check(distant[1].length()<18 and distant[1].length()>17.99,"unreachable endpoint clamped")
	var folded := Solver.solve(root,root,9,9,1)
	check(folded[0].is_finite() and folded[1].is_finite(),"zero distance finite")
	var p = Pose.new()
	p.reset()
	var valid := true
	for state in ["run","rise","fall","land","dash","idle"]:
		for i in range(20):
			p.update(1.0/60.0,state,230)
			var j: Dictionary = Solver.constrain(p.joints())
			for side in ["l","r"]:
				var hip: Vector2 = j["hip"]
				var knee: Vector2 = j["knee_"+side]
				var foot: Vector2 = j["foot_"+side]
				var shoulder: Vector2 = j["shoulder"]
				var elbow: Vector2 = j["elbow_"+side]
				var hand: Vector2 = j["hand_"+side]
				valid = valid and absf(hip.distance_to(knee)-9)<0.001 and absf(knee.distance_to(foot)-9)<0.001 and absf(shoulder.distance_to(elbow)-8)<0.001 and absf(elbow.distance_to(hand)-8)<0.001
	check(valid,"limb lengths preserved across blended states")
	print("LIMBS_SUITE_COMPLETE")
	quit(1 if failures else 0)
