extends SceneTree
# End-to-end run through public game input handlers; no position, health or progression overrides.
const DT := 1.0/60.0
const RIGHT := Vector2(165,490)
const JUMP := Vector2(775,490)
const ATTACK := Vector2(655,490)
const PAUSE := Vector2(880,30)
const RESUME := Vector2(480,285)
const RESTART := Vector2(480,340)
var failures := 0
var arena: Node
var steps := 0
func check(value: bool, label: String) -> void:
	if value:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func touch(at: Vector2, index: int, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.index = index
	event.pressed = pressed
	arena._input(event)
func tick() -> void:
	arena._physics_process(DT)
	steps += 1
	await process_frame
func tick_many(count: int) -> void:
	for i in range(count):
		await tick()
func walk_to(x: float, limit: int) -> void:
	touch(RIGHT,0,true)
	for i in range(limit):
		if arena.player.x >= x:
			break
		await tick()
	touch(RIGHT,0,false)
	await tick_many(12)
func strike() -> void:
	touch(ATTACK,2,true)
	await tick()
	touch(ATTACK,2,false)
	await tick_many(34)
func _run() -> void:
	arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	check(arena.player.x==80.0 and arena.rules.health==3,"new game spawns normally")
	# Move to the approach, jump across the hazard without changing any state directly.
	await walk_to(375.0,130)
	check(arena.player.x>=375.0 and arena.player.x<408.0,"walk to hazard approach using touch")
	touch(RIGHT,0,true)
	touch(JUMP,1,true)
	await tick()
	touch(JUMP,1,false)
	check(arena.player.y<410.0,"jump starts through touch input")
	for i in range(100):
		if arena.player.x>=555.0:
			break
		await tick()
	touch(RIGHT,0,false)
	await tick_many(12)
	check(arena.player.x>=555.0 and arena.rules.health==3,"hazard crossed without damage")
	# Pause and resume midway through the same run.
	touch(PAUSE,3,true)
	var previous: Vector2 = arena.player
	await tick_many(10)
	check(arena.paused and arena.player==previous,"pause freezes actual run")
	touch(RESUME,3,true)
	check(not arena.paused,"resume continues same run")
	await walk_to(680.0,100)
	check(arena.progression.checkpoint_active,"checkpoint reached by walking")
	# Wait until the live enemy approaches into attack range.
	for i in range(120):
		if arena.player.distance_to(arena.enemy.position)<=62.0:
			break
		await tick()
	check(arena.player.distance_to(arena.enemy.position)<=62.0,"live enemy approached")
	await strike()
	check(arena.progression.enemy_health==1,"first player attack connects")
	await strike()
	check(arena.progression.enemy_health==0,"second player attack defeats drone")
	await walk_to(925.0,130)
	check(arena.progression.completed and arena.rules.health>0,"complete sector through player input")
	touch(RESUME,4,true)
	check(arena.sector==2 and arena.player.x==80.0 and arena.rules.health==3 and not arena.progression.checkpoint_active,"next sector enters fresh relay arena")
	await walk_to(350.0,130)
	check(arena.player.x>=350.0 and arena.player.x<378.0,"relay approach reached")
	# Wait for the safe phase using only simulation frames; do not modify clock.
	for i in range(240):
		if arena.sector_elapsed >= 0.0 and arena.Layout.phase(2,arena.sector_elapsed)=="safe":
			if fposmod(arena.sector_elapsed,3.0)<1.55:
				break
		await tick()
	await walk_to(560.0,100)
	check(arena.player.x>=560.0 and arena.rules.health==3,"pulse field crossed in safe window")
	await walk_to(680.0,100)
	check(arena.progression.checkpoint_active,"relay checkpoint reached")
	for i in range(120):
		if arena.player.distance_to(arena.enemy.position)<=62.0:
			break
		await tick()
	await strike()
	await strike()
	check(arena.progression.enemy_health==0,"relay guardian defeated through combat")
	await walk_to(925.0,130)
	check(arena.sector==2 and arena.progression.completed and arena.rules.health>0,"both sectors completed through player input")
	touch(RESUME,4,true)
	check(arena.sector==2 and arena.progression.completed,"final completion cannot advance")
	touch(RESTART,4,true)
	check(arena.sector==1 and not arena.progression.completed and arena.player.x==80.0 and not arena.progression.checkpoint_active and arena.progression.enemy_health==2,"restart restores whole sector")
	print("PLAYTHROUGH_STEPS: %d" % steps)
	await create_timer(0.6).timeout
	arena.free()
	await process_frame
	print("PLAYTHROUGH_SUITE_COMPLETE")
	quit(1 if failures else 0)
