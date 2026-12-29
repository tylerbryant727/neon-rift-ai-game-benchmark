extends SceneTree
const Facility = preload("res://facility_visual.gd")
var failures := 0
func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	var surfaces: Array[Rect2] = arena.motor.geometry.all_surfaces()
	check(arena.facility.get_parent() == arena and arena.facility.z_index < 0,"static facility is behind gameplay")
	check(arena.spikes == Facility.HAZARD,"hazard marking shares gameplay bounds")
	check(Facility.support_y(Vector2(100,410),surfaces)==430.0,"floor shadow support")
	check(Facility.support_y(Vector2(300,340),surfaces)==365.0,"platform shadow support")
	check(Facility.support_y(Vector2(300,410),surfaces)==430.0,"overhead platform ignored")
	check(Facility.support_y(Vector2(405,280),surfaces)==325.0,"lift shadow support")
	check(not Facility.gate_open(false,0),"gate locked until checkpoint")
	check(not Facility.gate_open(true,1),"gate locked while enemy survives")
	check(Facility.gate_open(true,0),"gate opens on objective completion")
	check(Facility.checkpoint_tint(false)!=Facility.checkpoint_tint(true),"checkpoint states have distinct indicator")
	arena.free()
	await process_frame
	print("FACILITY_SUITE_COMPLETE")
	quit(1 if failures else 0)
