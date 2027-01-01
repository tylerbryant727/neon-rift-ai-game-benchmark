extends SceneTree
const View = preload("res://sector_view.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func mouse(arena: Node, point: Vector2, pressed: bool, device: int = 0) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.pressed = pressed
	event.button_index = MOUSE_BUTTON_LEFT
	event.device = device
	arena._input(event)
func _run() -> void:
	var view := View.new()
	check(view.project(Vector2(680,430))==Vector2(680,430),"wide view preserves coordinates")
	view.toggle(80)
	check(view.zoom()==1.5 and view.left==0.0,"close camera clamps left edge")
	view.reset(940)
	check(is_equal_approx(view.project(Vector2(960,430)).x,960),"close camera clamps right edge")
	check(is_equal_approx(view.project(Vector2(400,430)).y,430),"ground projection stays aligned")
	view.reset(80)
	view.step(0.1,700)
	check(view.left>0.0 and view.left<view.target_left(700),"tracking smooths motion")
	view.toggle(700)
	check(view.left==0.0 and view.zoom()==1.0,"wide mode resets transform")
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	var original: Vector2 = arena.player
	mouse(arena,Vector2(760,30),true)
	check(arena.sector_view.close_view,"real mouse toggles camera")
	check(arena.facility.scale==Vector2(1.5,1.5) and arena.facility.position==arena.sector_view.offset(),"static layer shares world transform")
	check(arena.player==original and arena.spikes==Rect2(420,408,100,22),"camera leaves collision and player unchanged")
	mouse(arena,Vector2(760,30),true,InputEvent.DEVICE_ID_EMULATION)
	check(arena.sector_view.close_view,"emulated mouse does not duplicate touch")
	mouse(arena,Vector2(165,490),true)
	check(arena.touch.has(arena.MOUSE_POINTER),"mouse uses fixed HUD hit regions")
	mouse(arena,Vector2(165,490),false)
	check(arena.touch.is_empty(),"mouse release clears pointer")
	mouse(arena,Vector2(880,30),true)
	check(arena.paused,"mouse pauses")
	mouse(arena,Vector2(480,285),true)
	check(not arena.paused,"mouse resumes")
	arena._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(arena.paused and arena.touch.is_empty(),"focus loss safely pauses and clears touch")
	arena.free()
	await process_frame
	print("VIEW_SUITE_COMPLETE")
	quit(1 if failures else 0)
