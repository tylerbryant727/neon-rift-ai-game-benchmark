extends SceneTree
var failures := 0
func check(value: bool, label: String) -> void:
	if value:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func tap(arena: Node, at: Vector2, index: int = 0) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.index = index
	event.pressed = true
	arena._input(event)
func _run() -> void:
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	check(arena.touch_action(Vector2(65,490)) == "left", "visible left button matches input")
	check(arena.touch_action(Vector2(115,490)) == "", "gap between buttons does not activate input")
	check(arena.touch_action(Vector2(900,530)) == "", "outside button does not activate input")
	tap(arena,Vector2(65,490))
	check(arena.touch.size()==1,"touch captured")
	tap(arena,Vector2(880,30),1)
	check(arena.paused and arena.touch.is_empty(),"pause clears held touch")
	arena.rules.cooldown = 0.8
	var before: Vector2 = arena.player
	var lift_before: Vector2 = arena.motor.geometry.lift.position
	Input.action_press("ui_right")
	arena._physics_process(0.1)
	Input.action_release("ui_right")
	check(arena.player == before and arena.motor.geometry.lift.position == lift_before,"pause freezes player and machinery")
	check(is_equal_approx(arena.rules.cooldown,0.8),"pause freezes dash cooldown")
	tap(arena,Vector2(100,200))
	check(arena.paused,"unrelated tap does not resume")
	tap(arena,Vector2(480,285))
	check(not arena.paused,"resume button resumes")
	arena.progression.completed = true
	tap(arena,Vector2(65,490))
	check(arena.progression.completed,"unrelated tap does not restart completed run")
	tap(arena,Vector2(480,340))
	check(not arena.progression.completed and arena.player == Vector2(80,410) and arena.rules.health == 3,"restart restores initial run")
	arena.set_paused(true)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_ESCAPE
	key.pressed = true
	arena._input(key)
	check(not arena.paused,"escape resumes")
	key.echo = true
	arena._input(key)
	check(not arena.paused,"key repeat does not toggle pause")
	arena.free()
	await process_frame
	print("SESSION_SUITE_COMPLETE")
	quit(1 if failures else 0)
