extends SceneTree
const Pose = preload("res://character_pose.gd")
const Overlay = preload("res://combat_pose.gd")
const Solver = preload("res://limb_solver.gd")
const Feedback = preload("res://combat_feedback.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var p = Pose.new()
	var base: Dictionary = p.joints()
	var idle := Overlay.apply(base,"idle",0)
	check(idle==base,"idle preserves locomotion")
	var windup := Overlay.apply(base,"windup",0)
	var active := Overlay.apply(base,"active",0.1)
	check(windup["hand_r"].x<base["hand_r"].x,"windup retracts arm")
	check(active["hand_r"].x>base["hand_r"].x,"strike extends arm")
	check(active["foot_l"]==base["foot_l"] and active["foot_r"]==base["foot_r"],"combat overlay preserves legs")
	check(Overlay.apply(base,"recover",0)==base,"recovery returns to locomotion")
	check(base==p.joints(),"overlay does not mutate source pose")
	var constrained := Solver.constrain(active)
	var shoulder: Vector2 = constrained["shoulder"]
	var elbow: Vector2 = constrained["elbow_r"]
	var hand: Vector2 = constrained["hand_r"]
	check(absf(shoulder.distance_to(elbow)-8)<0.001 and absf(elbow.distance_to(hand)-8)<0.001,"combat respects limb constraints")
	var f = Feedback.new()
	check(f.events.is_empty(),"no effects without event")
	f.emit_hit(Vector2(100,200),true)
	f.emit_hit(Vector2(200,300),false)
	check(f.events.size()==2 and f.events[0]["dealt"] and not f.events[1]["dealt"],"hit effects distinguish source")
	f.tick(0.1)
	check(f.events.size()==2,"effects persist for duration")
	f.tick(0.2)
	check(f.events.is_empty(),"effects expire")
	f.emit_hit(Vector2.ZERO,true)
	f.reset()
	check(f.events.is_empty(),"reset clears effects")
	print("COMBAT_PRESENTATION_SUITE_COMPLETE")
	quit(1 if failures else 0)
