extends SceneTree
var failures := 0
const DT := 1.0/60.0
func check(ok: bool, label: String) -> void:
	if ok: print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func finger(arena: Node, point: Vector2, index: int, pressed: bool, canceled: bool = false) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.index = index
	event.pressed = pressed
	event.canceled = canceled
	arena._input(event)
func drag(arena: Node, point: Vector2, index: int) -> void:
	var event := InputEventScreenDrag.new()
	event.position = point
	event.index = index
	arena._input(event)
func _run() -> void:
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	# Input-only suite: avoid queued dummy audio playback at process teardown.
	arena.sound_bank.set_preferences(0,true)
	finger(arena,Vector2(775,490),0,true)
	finger(arena,Vector2(775,490),0,false)
	check(arena.touch.is_empty() and arena.pending_actions.has(0),"brief jump tap survives release until physics")
	arena._physics_process(DT)
	check(arena.velocity.y<0 and arena.pending_actions.is_empty(),"brief jump triggers exactly one physics sample")
	arena.restart_run()
	finger(arena,Vector2(895,490),0,true)
	finger(arena,Vector2(895,490),0,false)
	arena._physics_process(DT)
	check(arena.rules.dash_remaining>0,"brief dash is not lost")
	arena.restart_run()
	finger(arena,Vector2(655,490),0,true)
	finger(arena,Vector2(655,490),0,false)
	arena._physics_process(DT)
	check(arena.combat.state=="windup","brief attack is not lost")
	arena.restart_run()
	finger(arena,Vector2(165,490),0,true)
	finger(arena,Vector2(775,490),1,true)
	arena._physics_process(DT)
	check(arena.velocity.x>0 and arena.velocity.y<0,"simultaneous movement and jump")
	finger(arena,Vector2(775,490),1,false)
	check(arena.touch.has(0) and not arena.touch.has(1),"release is isolated by finger")
	drag(arena,Vector2(65,490),0)
	check(arena.touch_action(arena.touch[0])=="left","drag switches movement direction")
	drag(arena,Vector2(115,490),0)
	check(arena.touch_action(arena.touch[0])=="","drag to gap clears active direction")
	finger(arena,Vector2(65,490),1,true)
	finger(arena,Vector2(165,490),2,true)
	arena.motor.velocity.x = 0
	arena._physics_process(DT)
	check(is_zero_approx(arena.velocity.x),"opposite directions cancel")
	arena.restart_run()
	finger(arena,Vector2(775,490),0,true)
	finger(arena,Vector2(165,490),1,true)
	finger(arena,Vector2(775,490),0,false,true)
	check(not arena.pending_actions.has(0) and arena.touch.has(1),"canceled finger clears only its pending actions")
	arena._physics_process(DT)
	check(arena.velocity.y==0 and arena.velocity.x>0,"canceled jump cannot trigger")
	finger(arena,Vector2(655,490),2,true)
	arena.set_paused(true)
	check(arena.pending_actions.is_empty() and arena.touch.is_empty(),"pause clears held and queued actions")
	arena.set_paused(false)
	arena._physics_process(DT)
	check(arena.combat.state=="idle","resume does not replay queued attack")
	finger(arena,Vector2(895,490),0,true)
	arena._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(arena.paused and arena.pending_actions.is_empty() and arena.touch.is_empty(),"mobile suspend pauses and clears controls")
	arena.restart_run()
	arena._pointer(Vector2(655,490),arena.MOUSE_POINTER,true)
	arena._notification(Node.NOTIFICATION_WM_MOUSE_EXIT)
	check(arena.pending_actions.is_empty() and arena.touch.is_empty(),"mouse exit cancels held and pending action")
	arena.restart_run()
	finger(arena,Vector2(165,490),0,true)
	arena.rules.health=0
	arena._physics_process(DT)
	check(arena.touch.is_empty() and arena.pending_actions.is_empty(),"respawn clears held controls")
	arena.free()
	await process_frame
	print("TOUCH_SUITE_COMPLETE")
	quit(1 if failures else 0)
