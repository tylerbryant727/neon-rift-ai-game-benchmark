extends SceneTree
const Settings = preload("res://player_settings.gd")
var failures := 0
var path := "user://test_settings_%d.cfg" % OS.get_process_id()
func check(ok: bool,label: String) -> void:
	if ok: print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func key(arena: Node, code: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	arena._input(event)
func _run() -> void:
	var prefs := Settings.new()
	check(prefs.load_from(path)==OK and prefs.volume==100 and not prefs.muted,"missing preferences use defaults")
	prefs.set_volume(999)
	check(prefs.volume==100,"volume upper bound")
	prefs.set_volume(-10)
	check(prefs.volume==0,"volume lower bound")
	prefs.set_volume(60)
	prefs.muted = true
	check(prefs.save_to(path)==OK,"preferences saved")
	var restored := Settings.new()
	check(restored.load_from(path)==OK and restored.volume==60 and restored.muted,"preferences round trip")
	var arena = load("res://main.tscn").instantiate()
	arena.settings_path = path
	root.add_child(arena)
	arena.set_physics_process(false)
	check(arena.sound_bank.muted and arena.sound_bank.volume==60,"loaded preferences applied to audio bank")
	check(is_equal_approx(arena.sound_bank.players[0].volume_db,-8.0+linear_to_db(0.6)),"audio gain reflects volume")
	key(arena,KEY_S)
	check(not arena.settings_open,"settings cannot open while moving")
	arena.set_paused(true)
	key(arena,KEY_S)
	check(arena.settings_open and arena.paused,"settings opens inside pause")
	key(arena,KEY_LEFT)
	check(arena.settings.volume==50 and arena.sound_bank.volume==50,"keyboard changes actual volume")
	arena._pointer(Vector2(580,253),1,true)
	check(arena.settings.volume==60,"pointer increases volume")
	key(arena,KEY_M)
	check(not arena.settings.muted and not arena.sound_bank.muted,"mute toggles audio bank")
	var before: Vector2 = arena.player
	key(arena,KEY_R)
	arena._physics_process(0.5)
	check(arena.settings_open and arena.player==before,"settings blocks restart and simulation")
	key(arena,KEY_ESCAPE)
	check(arena.paused and not arena.settings_open,"escape returns to pause menu")
	arena.restart_run()
	check(arena.settings.volume==60 and not arena.settings.muted,"restart preserves preferences")
	arena.sound_bank.set_preferences(0,false)
	var cursor: int = arena.sound_bank.cursor
	arena.sound_bank.play("jump")
	check(arena.sound_bank.cursor==cursor,"zero volume suppresses new cue")
	check(restored.load_from(path)==OK and restored.volume==60 and not restored.muted,"UI changes persisted")
	arena.free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("SETTINGS_SUITE_COMPLETE")
	quit(1 if failures else 0)
