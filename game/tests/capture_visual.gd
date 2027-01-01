extends SceneTree
# Staged in-engine frames for visual inspection, not a recorded playthrough.
var destination := ""
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or DisplayServer.get_name()=="headless":
		printerr("Capture requires a real render surface and output folder")
		quit(1)
		return
	destination = args[0]
	if DirAccess.make_dir_recursive_absolute(destination)!=OK:
		printerr("Cannot create capture folder")
		quit(1)
		return
	root.size = Vector2i(960,540)
	var arena = load("res://main.tscn").instantiate()
	root.add_child(arena)
	arena.set_physics_process(false)
	var ok := await capture(arena,"01-spawn")
	arena.player = Vector2(478,305)
	arena.pose.update(0.2,"fall",170.0)
	ok = (await capture(arena,"02-hazard-platforms")) and ok
	arena.player = Vector2(720,410)
	arena.progression.checkpoint_active = true
	arena.enemy.position = Vector2(775,410)
	arena.enemy.state = "windup"
	ok = (await capture(arena,"03-drone-encounter")) and ok
	arena.progression.enemy_health = 0
	arena.player = Vector2(892,410)
	ok = (await capture(arena,"04-exit-unlocked")) and ok
	arena.set_paused(true)
	ok = (await capture(arena,"05-paused")) and ok
	arena.set_paused(false)
	arena.toggle_view()
	ok = (await capture(arena,"06-close-exit")) and ok
	arena.player = Vector2(720,410)
	arena.progression.enemy_health = 2
	arena.sector_view.reset(arena.player.x)
	arena._sync_view()
	ok = (await capture(arena,"07-close-encounter")) and ok
	arena.set_paused(true)
	arena.show_settings(true)
	ok = (await capture(arena,"08-audio-settings")) and ok
	arena.restart_run()
	if arena.sector_view.close_view:
		arena.toggle_view()
	arena.player = Vector2(925,410)
	arena.progression.checkpoint_active = true
	arena.progression.enemy_health = 0
	arena.progression.visit(arena.player.x)
	arena.sector_view.reset(arena.player.x)
	arena._sync_view()
	ok = (await capture(arena,"09-sector-transition")) and ok
	arena.next_sector()
	arena.player = Vector2(350,410)
	ok = (await capture(arena,"10-relay-live")) and ok
	arena.sector_elapsed = 1.8
	ok = (await capture(arena,"11-relay-safe")) and ok
	arena.sector_elapsed = 2.8
	ok = (await capture(arena,"12-relay-warning")) and ok
	arena.free()
	await process_frame
	print("VISUAL_CAPTURE_COMPLETE" if ok else "VISUAL_CAPTURE_FAILED")
	quit(0 if ok else 1)

func capture(arena: Node2D, name: String) -> bool:
	arena.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.is_empty() or frame.get_size()!=Vector2i(960,540):
		printerr("Missing or incorrect-size frame: "+name)
		return false
	var colors := {}
	for y in range(0,540,12):
		for x in range(0,960,12):
			colors[frame.get_pixel(x,y).to_rgba32()] = true
	if colors.size()<15:
		printerr("Frame has insufficient color variation: "+name)
		return false
	var status := frame.save_png(destination.path_join(name+".png"))
	if status!=OK:
		printerr("Cannot save frame: "+name)
		return false
	print("CAPTURED: "+name+" 960x540")
	return true
