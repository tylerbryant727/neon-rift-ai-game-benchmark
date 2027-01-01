extends SceneTree
const Layout = preload("res://sector_layout.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	check(Layout.phase(1,2.0)=="live","original hazard remains continuously live")
	check(Layout.phase(2,0.0)=="live" and Layout.phase(2,1.34)=="live","pulse starts live")
	check(Layout.phase(2,1.35)=="safe","safe phase begins at boundary")
	check(Layout.phase(2,2.65)=="warning","warning begins before activation")
	check(Layout.phase(2,3.0)=="live","pulse cycle repeats")
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	arena.sound_bank.set_preferences(0,true)
	arena.next_sector()
	check(arena.sector==1,"next sector locked until completion")
	arena.progression.completed=true
	arena.next_sector()
	check(arena.sector==2 and arena.sector_elapsed==0.0 and arena.spikes==Layout.RELAY,"relay loads correct hazard and clock")
	check(arena.facility.sector==2 and arena.motor.geometry.surfaces[0]==Rect2(242,377,100,12),"relay art and platforms share sector configuration")
	arena.player=Vector2(460,410)
	arena.sector_elapsed=1.5
	arena._physics_process(0.01)
	check(arena.rules.health==3,"safe field does not damage")
	arena.sector_elapsed=2.7
	arena._physics_process(0.01)
	check(arena.rules.health==3,"warning field is non-damaging")
	arena.sector_elapsed=3.0
	arena._physics_process(0.01)
	check(arena.rules.health==2,"live field damages occupant")
	arena._physics_process(0.01)
	check(arena.rules.health==2,"continuous contact does not repeat damage")
	arena.set_paused(true)
	var clock: float=arena.sector_elapsed
	arena._physics_process(0.5)
	check(arena.sector_elapsed==clock,"pause freezes pulse clock")
	arena.set_paused(false)
	arena.progression.checkpoint_active=true
	arena.rules.health=0
	arena._physics_process(0.01)
	check(arena.sector==2 and arena.player==Vector2(680,410) and arena.progression.checkpoint_active,"relay death respawns at local checkpoint")
	arena.restart_run()
	check(arena.sector==1 and arena.spikes==Layout.FIRST and arena.motor.geometry.surfaces[0]==Rect2(270,365,108,12),"restart restores original geometry and hazard")
	check(arena.facility.sector==1 and arena.sector_elapsed==0.0 and not arena.progression.checkpoint_active,"restart clears relay progress")
	arena.free()
	await process_frame
	print("SECTOR_SUITE_COMPLETE")
	quit(1 if failures else 0)
