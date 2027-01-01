extends Node2D
const Rules = preload("res://rules.gd")
var rules: GameRules = Rules.new()
const Progression = preload("res://progression.gd")
var progression: Progression = Progression.new()
const Combat = preload("res://player_combat.gd")
var combat: Combat = Combat.new()
var attack_edge := false
const Enemy = preload("res://enemy_controller.gd")
var enemy: Enemy = Enemy.new()
const Motor = preload("res://player_motor.gd")
var motor: Motor = Motor.new()
var player: Vector2:
	get: return motor.position
	set(value): motor.position = value
var velocity: Vector2:
	get: return motor.velocity
	set(value): motor.velocity = value
const Art = preload("res://character_art.gd")
const LimbSolver = preload("res://limb_solver.gd")
const CombatPose = preload("res://combat_pose.gd")
const AudioEvents = preload("res://audio_events.gd")
const SoundBank = preload("res://sound_bank.gd")
var audio_events: AudioEvents = AudioEvents.new()
var sound_bank: SoundBank = SoundBank.new()
const Feedback = preload("res://combat_feedback.gd")
var feedback: Feedback = Feedback.new()
const Pose = preload("res://character_pose.gd")
var pose: Pose = Pose.new()
const Facility = preload("res://facility_visual.gd")
var facility: Facility
const SectorView = preload("res://sector_view.gd")
var sector_view: SectorView = SectorView.new()
const Layout = preload("res://sector_layout.gd")
var sector := 1
var sector_elapsed := 0.0
const MOUSE_POINTER := -100
const VIEW_BUTTON := Rect2(708,14,112,38)
var hazard_lock := false
var touch := {}
# Preserve brief action taps until the next physics sample. Keyed by pointer so cancellation is isolated.
var pending_actions := {}
const TAP_ACTIONS := ["jump", "dash", "attack"]
var paused := false
const Settings = preload("res://player_settings.gd")
var settings: Settings = Settings.new()
var settings_path := Settings.DEFAULT_PATH
var settings_open := false
var settings_message := ""
const SETTINGS_BUTTON := Rect2(350,224,260,34)
const VOLUME_DOWN := Rect2(350,232,62,42)
const VOLUME_UP := Rect2(548,232,62,42)
const MUTE_BUTTON := Rect2(350,282,260,38)
const SETTINGS_BACK := Rect2(350,328,260,38)
const PAUSE_BUTTON := Rect2(830, 14, 110, 38)
const RESUME_BUTTON := Rect2(350, 265, 260, 46)
const NEXT_BUTTON := Rect2(350,265,260,46)
const RESTART_BUTTON := Rect2(350, 320, 260, 46)
const CONTROL_BOXES := {
	"left": Rect2(20,465,90,55),
	"right": Rect2(120,465,90,55),
	"attack": Rect2(610,465,90,55),
	"jump": Rect2(730,465,90,55),
	"dash": Rect2(850,465,90,55)
}
func set_paused(value: bool) -> void:
	if progression.completed:
		return
	paused = value
	settings_open = false
	_clear_controls()
	for voice in sound_bank.players:
		voice.stream_paused = value
	queue_redraw()
func restart_run() -> void:
	_start_sector(1)
func next_sector() -> void:
	if sector == 1 and progression.completed:
		_start_sector(2)
func _start_sector(value: int) -> void:
	sector = value
	sector_elapsed = 0.0
	spikes = Layout.hazard(sector)
	if is_instance_valid(facility):
		facility.configure_sector(sector)
	progression = Progression.new()
	motor.geometry.configure_sector(sector)
	rules = Rules.new()
	motor.reset(progression.spawn())
	sector_view.reset(player.x)
	_sync_view()
	pose.reset()
	enemy.reset()
	attack_edge = false
	combat.reset()
	feedback.reset()
	audio_events.reset()
	hazard_lock = false
	_clear_controls()
	paused = false
	settings_open = false
	for voice in sound_bank.players:
		voice.stop()
		voice.stream_paused = false
	queue_redraw()
func _clear_controls() -> void:
	touch.clear()
	pending_actions.clear()
func _cancel_pointer(index: int) -> void:
	touch.erase(index)
	pending_actions.erase(index)
func _move_pointer(at: Vector2, index: int) -> void:
	var action := touch_action(at)
	var previous := touch_action(touch[index]) if touch.has(index) else ""
	touch[index] = at
	if action in TAP_ACTIONS and action != previous:
		if not pending_actions.has(index):
			pending_actions[index] = []
		if not action in pending_actions[index]:
			pending_actions[index].append(action)
func touch_action(at: Vector2) -> String:
	for action in CONTROL_BOXES:
		if CONTROL_BOXES[action].has_point(at):
			return action
	return ""
var spikes := Facility.HAZARD
func _ready() -> void:
	facility = Facility.new()
	facility.name = "StaticFacility"
	facility.z_index = -1
	add_child(facility)
	var load_status := settings.load_from(settings_path)
	if load_status != OK:
		settings_message = "Preferences unavailable; defaults loaded."
	sound_bank.setup(self)
	sound_bank.set_preferences(settings.volume,settings.muted)
func _apply_settings() -> void:
	sound_bank.set_preferences(settings.volume,settings.muted)
	var result := settings.save_to(settings_path)
	settings_message = "Preferences saved" if result == OK else "Save unavailable; applied for this session"
	queue_redraw()
func adjust_volume(amount: int) -> void:
	settings.set_volume(settings.volume+amount)
	_apply_settings()
func toggle_mute() -> void:
	settings.muted = not settings.muted
	_apply_settings()
func show_settings(value: bool) -> void:
	if not paused or progression.completed:
		return
	settings_open = value
	_clear_controls()
	queue_redraw()
func _sync_view() -> void:
	if is_instance_valid(facility):
		facility.position = sector_view.offset()
		facility.scale = Vector2.ONE*sector_view.zoom()
func toggle_view() -> void:
	if paused or progression.completed:
		return
	sector_view.toggle(player.x)
	_sync_view()
	queue_redraw()
func _pointer(at: Vector2, index: int, pressed: bool) -> void:
	if not pressed:
		touch.erase(index)
	elif progression.completed:
		if sector == 1 and NEXT_BUTTON.has_point(at):
			next_sector()
		elif RESTART_BUTTON.has_point(at):
			restart_run()
	elif paused and settings_open:
		if VOLUME_DOWN.has_point(at):
			adjust_volume(-10)
		elif VOLUME_UP.has_point(at):
			adjust_volume(10)
		elif MUTE_BUTTON.has_point(at):
			toggle_mute()
		elif SETTINGS_BACK.has_point(at):
			show_settings(false)
	elif paused:
		if SETTINGS_BUTTON.has_point(at):
			show_settings(true)
		elif RESUME_BUTTON.has_point(at):
			set_paused(false)
		elif RESTART_BUTTON.has_point(at):
			restart_run()
	elif PAUSE_BUTTON.has_point(at):
		set_paused(true)
	elif VIEW_BUTTON.has_point(at):
		toggle_view()
	elif touch_action(at) != "":
		_move_pointer(at,index)
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if settings_open:
			match key:
				KEY_ESCAPE, KEY_S: show_settings(false)
				KEY_LEFT: adjust_volume(-10)
				KEY_RIGHT: adjust_volume(10)
				KEY_M: toggle_mute()
			return
		if key == KEY_S and paused and not progression.completed:
			show_settings(true)
		elif event.physical_keycode == KEY_ESCAPE or event.keycode == KEY_ESCAPE:
			set_paused(not paused)
		elif key == KEY_N and progression.completed:
			next_sector()
		elif (event.physical_keycode == KEY_R or event.keycode == KEY_R) and (paused or progression.completed):
			restart_run()
		elif event.physical_keycode == KEY_C or event.keycode == KEY_C:
			toggle_view()
	elif event is InputEventScreenTouch:
		if event.canceled:
			_cancel_pointer(event.index)
		else:
			_pointer(event.position,event.index,event.pressed)
	elif event is InputEventScreenDrag and touch.has(event.index):
		_move_pointer(event.position,event.index)
	elif event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer(event.position,MOUSE_POINTER,event.pressed)
	elif event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION and touch.has(MOUSE_POINTER):
		_move_pointer(event.position,MOUSE_POINTER)
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_cancel_pointer(MOUSE_POINTER)
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and is_node_ready():
		_clear_controls()
		if not paused and not progression.completed:
			set_paused(true)
func _physics_process(dt: float) -> void:
	if paused or progression.completed:
		return
	feedback.tick(dt)
	rules.tick(dt)
	progression.tick(dt)
	sector_elapsed += dt
	var axis := Input.get_axis("ui_left", "ui_right")
	var jump := Input.is_action_pressed("ui_up")
	var dash := Input.is_physical_key_pressed(KEY_SHIFT)
	var attack := Input.is_physical_key_pressed(KEY_X)
	var left_pressed := false
	var right_pressed := false
	for p in touch.values():
		match touch_action(p):
			"left": left_pressed = true
			"right": right_pressed = true
			"dash": dash = true
			"jump": jump = true
			"attack": attack = true
	for actions in pending_actions.values():
		jump = jump or "jump" in actions
		dash = dash or "dash" in actions
		attack = attack or "attack" in actions
	pending_actions.clear()
	if left_pressed or right_pressed:
		axis = float(int(right_pressed) - int(left_pressed))
	var previous_state := motor.state
	var checkpoint_before := progression.checkpoint_active
	motor.step(dt, axis, jump, dash, rules)
	var surface := "floor" if motor.position.y >= 410.0 else "platform"
	for cue in audio_events.motion(dt, previous_state, motor.state, motor.velocity.x, motor.geometry.supported(player), surface):
		sound_bank.play(cue)
	pose.update(dt, motor.state, motor.velocity.x)
	var hit := Layout.phase(sector,sector_elapsed) == "live" and Rect2(player - Vector2(12, 20), Vector2(24, 40)).intersects(spikes)
	if hit and not hazard_lock:
		hazard_lock = rules.damage()
		if hazard_lock:
			combat.reset()
			feedback.emit_hit(player, false)
			sound_bank.play("hurt")
	if not hit: hazard_lock = false
	if attack and not attack_edge and rules.health > 0:
		if combat.begin(motor.facing):
			sound_bank.play("windup")
	attack_edge = attack
	var attack_before := combat.state
	var strike_hit := combat.step(dt, player, enemy.position)
	if attack_before != "active" and combat.state == "active":
		sound_bank.play("swing")
	if strike_hit and rules.health > 0:
		if progression.attack(player.distance_to(enemy.position)):
			enemy.react_to_hit(progression.enemy_health)
			feedback.emit_hit(enemy.position, true)
			sound_bank.play("impact")
	if rules.health > 0 and enemy.step(dt, player, progression.enemy_health > 0):
		if rules.damage():
			combat.reset()
			feedback.emit_hit(player, false)
			sound_bank.play("hurt")
	if rules.health > 0:
		progression.visit(player.x)
		if not checkpoint_before and progression.checkpoint_active:
			sound_bank.play("checkpoint")
		if progression.completed:
			_clear_controls()
			sound_bank.play("complete")
	if rules.health <= 0:
		_clear_controls()
		motor.reset(progression.spawn())
		pose.reset()
		rules = Rules.new()
		hazard_lock = false
		enemy.reset_attack()
		combat.reset()
		feedback.reset()
		audio_events.reset()
		sound_bank.play("respawn")
		sector_view.reset(player.x)
	sector_view.step(dt,player.x)
	_sync_view()
	queue_redraw()
func _draw() -> void:
	draw_set_transform(sector_view.offset(),0.0,Vector2.ONE*sector_view.zoom())
	motor.geometry.paint(self)
	var phase := Layout.phase(sector,sector_elapsed)
	var hazard_tint := Color("ff5874") if phase == "live" else Color("fbbf24") if phase == "warning" else Color("52bda5")
	var tooth_width := spikes.size.x/5.0
	for i in range(5):
		var x := spikes.position.x + i*tooth_width
		draw_colored_polygon(PackedVector2Array([Vector2(x,spikes.end.y),Vector2(x+tooth_width*0.5,spikes.position.y if phase == "live" else spikes.end.y-5.0),Vector2(x+tooth_width,spikes.end.y)]),hazard_tint)
	Facility.paint_checkpoint(self, progression.checkpoint_active)
	Facility.paint_exit(self, Facility.gate_open(progression.checkpoint_active, progression.enemy_health))
	Facility.paint_shadow(self, player, motor.geometry.all_surfaces())
	_draw_character()
	if combat.state == "windup" or combat.state == "active":
		var angle := 0.0 if combat.direction > 0.0 else PI
		var tint := Color("fbbf24") if combat.state == "active" else Color("597b91")
		draw_arc(player, 58.0, angle-0.6, angle+0.6, 20, tint, 3.0)
	if progression.enemy_health > 0:
		Facility.paint_shadow(self, enemy.position, motor.geometry.all_surfaces())
		Art.paint_drone(self, enemy.position, enemy.direction, enemy.tint(), progression.enemy_health)
		if enemy.state == "windup":
			draw_arc(enemy.position, 42.0, 0.0, TAU, 32, Color("fbbf24"), 2.0)
	feedback.paint(self)
	draw_set_transform(Vector2.ZERO)
	_draw_hud()

func _draw_hud() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(0,0,960,94),Color("101c2b"))
	draw_rect(Rect2(0,458,960,82),Color("0c1722"))
	draw_string(font,Vector2(24,30),"NEON RIFT" if sector == 1 else "NEON RIFT / 02",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e7f7ff"))
	draw_string(font,Vector2(24,54),"VITALS",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("98c7dd"))
	for i in range(3):
		draw_rect(Rect2(24+i*31,64,26,10),Color("52ffae") if i<rules.health else Color("354650"))
	draw_string(font,Vector2(144,54),"DASH",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("98c7dd"))
	draw_rect(Rect2(144,64,95,10),Color("354650"))
	draw_rect(Rect2(144,64,95*(1.0-clampf(rules.cooldown,0.0,1.0)),10),Color("38d9ff"))
	var objective := "Reach checkpoint" if sector == 1 else "Cross pulse field"
	if not progression.checkpoint_active and player.x >= 280.0:
		if sector == 2:
			objective = "Pulse: "+Layout.phase(sector,sector_elapsed).to_upper()
		elif player.x < spikes.position.x:
			objective = "Jump over live field"
	if progression.checkpoint_active:
		objective = "Neutralize drone" if progression.enemy_health > 0 else "Proceed to exit"
	draw_string(font,Vector2(275,34),objective,HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
	draw_string(font,Vector2(275,64),"CHECKPOINT: "+("LINKED" if progression.checkpoint_active else "OFFLINE")+"   |   DRONE: %d/2" % progression.enemy_health,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("98c7dd"))
	_draw_button(VIEW_BUTTON,"WIDE / C" if sector_view.close_view else "CLOSE / C",sector_view.close_view)
	_draw_button(PAUSE_BUTTON,"PAUSE / ESC",false)
	for action in CONTROL_BOXES:
		var active := false
		for p in touch.values():
			if touch_action(p) == action:
				active = true
		_draw_button(CONTROL_BOXES[action],action.to_upper(),active)
	if paused or progression.completed:
		draw_rect(Rect2(0,0,960,540),Color(0.03,0.06,0.10,0.85))
		draw_rect(Rect2(310,165,340,225),Color("172b3c"))
		draw_rect(Rect2(310,165,340,225),Color("527c92"),false,2)
		if settings_open:
			draw_string(font,Vector2(330,198),"AUDIO SETTINGS",HORIZONTAL_ALIGNMENT_CENTER,300,24,Color.WHITE)
			draw_string(font,Vector2(330,220),"Effects volume / left and right",HORIZONTAL_ALIGNMENT_CENTER,300,13,Color("98c7dd"))
			_draw_button(VOLUME_DOWN,"−",false)
			_draw_button(VOLUME_UP,"+",false)
			draw_string(font,Vector2(412,253),"%d%%" % settings.volume,HORIZONTAL_ALIGNMENT_CENTER,136,22,Color.WHITE)
			draw_rect(Rect2(422,262,116,5),Color("354650"))
			draw_rect(Rect2(422,262,116*float(settings.volume)/100.0,5),Color("38d9ff"))
			_draw_button(MUTE_BUTTON,"UNMUTE / M" if settings.muted else "MUTE / M",settings.muted)
			_draw_button(SETTINGS_BACK,"BACK / ESC",false)
			if not settings_message.is_empty():
				draw_string(font,Vector2(325,383),settings_message,HORIZONTAL_ALIGNMENT_CENTER,310,11,Color("98c7dd"))
		else:
			draw_string(font,Vector2(330,214),("SECTOR 01 COMPLETE" if sector == 1 else "MISSION COMPLETE") if progression.completed else "GAME PAUSED",HORIZONTAL_ALIGNMENT_CENTER,300,26,Color.WHITE)
			if progression.completed and sector == 1:
				_draw_button(NEXT_BUTTON,"NEXT SECTOR / N",false)
			if paused:
				_draw_button(SETTINGS_BUTTON,"SETTINGS / S",false)
				_draw_button(RESUME_BUTTON,"RESUME / ESC",false)
			_draw_button(RESTART_BUTTON,"RESTART / R",false)
func _draw_button(rect: Rect2, label: String, active: bool) -> void:
	draw_rect(rect,Color("31566c") if active else Color("20394c"))
	draw_rect(rect,Color("38d9ff") if active else Color("527c92"),false,1)
	draw_string(ThemeDB.fallback_font,rect.position+Vector2(0,rect.size.y*0.5+5),label,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,15,Color.WHITE)

func _draw_character() -> void:
	var points: Dictionary = LimbSolver.constrain(CombatPose.apply(pose.joints(), combat.state, combat.remaining))
	var origin := player + Vector2(0, 20)
	var side: float = motor.facing if combat.state == "idle" else combat.direction
	var tint := Color("fbbf24") if rules.dash_remaining > 0 else Color("38d9ff")
	Art.paint_player(self, points, origin, side, tint)
