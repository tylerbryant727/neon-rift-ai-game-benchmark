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
var facility: Facility = Facility.new()
var hazard_lock := false
var touch := {}
var spikes := Rect2(420, 408, 100, 22)
func _ready() -> void:
	sound_bank.setup(self)
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch[event.index] = event.position
		else:
			touch.erase(event.index)
	elif event is InputEventScreenDrag:
		touch[event.index] = event.position
func _physics_process(dt: float) -> void:
	feedback.tick(dt)
	rules.tick(dt)
	progression.tick(dt)
	if progression.completed:
		if Input.is_physical_key_pressed(KEY_R) or not touch.is_empty():
			progression = Progression.new()
			motor.geometry.reset_lift()
			rules = Rules.new()
			motor.reset(progression.spawn())
			pose.reset()
			enemy.reset()
			attack_edge = false
			combat.reset()
			feedback.reset()
			audio_events.reset()
			hazard_lock = false
			touch.clear()
		queue_redraw()
		return
	var axis := Input.get_axis("ui_left", "ui_right")
	var jump := Input.is_action_pressed("ui_up")
	var dash := Input.is_physical_key_pressed(KEY_SHIFT)
	var attack := Input.is_physical_key_pressed(KEY_X)
	for p in touch.values():
		if p.y > 460:
			if p.x < 110: axis = -1.0
			elif p.x < 220: axis = 1.0
			elif p.x > 840: dash = true
			elif p.x > 720: jump = true
			elif p.x > 600: attack = true
	var previous_state := motor.state
	var checkpoint_before := progression.checkpoint_active
	motor.step(dt, axis, jump, dash, rules)
	var surface := "floor" if motor.position.y >= 410.0 else "platform"
	for cue in audio_events.motion(dt, previous_state, motor.state, motor.velocity.x, motor.geometry.supported(player), surface):
		sound_bank.play(cue)
	pose.update(dt, motor.state, motor.velocity.x)
	var hit := Rect2(player - Vector2(12, 20), Vector2(24, 40)).intersects(spikes)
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
	if rules.health > 0:
		progression.visit(player.x)
		if not checkpoint_before and progression.checkpoint_active:
			sound_bank.play("checkpoint")
		if progression.completed:
			sound_bank.play("complete")
	if rules.health <= 0:
		motor.reset(progression.spawn())
		pose.reset()
		rules = Rules.new()
		hazard_lock = false
		enemy.reset_attack()
		combat.reset()
		feedback.reset()
		audio_events.reset()
		sound_bank.play("respawn")
func _draw() -> void:
	facility.paint(self)
	motor.geometry.paint(self)
	for i in range(5):
		var x := 420.0 + i * 20.0
		draw_colored_polygon(PackedVector2Array([Vector2(x,430),Vector2(x+10,408),Vector2(x+20,430)]),Color("ff5874"))
	_draw_character()
	if combat.state == "windup" or combat.state == "active":
		var angle := 0.0 if combat.direction > 0.0 else PI
		var tint := Color("fbbf24") if combat.state == "active" else Color("597b91")
		draw_arc(player, 58.0, angle-0.6, angle+0.6, 20, tint, 3.0)
	draw_rect(Rect2(673, 365, 14, 65), Color("52ffae") if progression.checkpoint_active else Color("66758b"))
	if progression.enemy_health > 0:
		draw_rect(Rect2(enemy.position - Vector2(15,20), Vector2(30,40)), enemy.tint())
		if enemy.state == "windup":
			draw_arc(enemy.position, 42.0, 0.0, TAU, 32, Color("fbbf24"), 2.0)
	draw_rect(Rect2(920, 340, 24, 90), Color("52ffae") if progression.enemy_health == 0 else Color("733b53"), false, 3)
	feedback.paint(self)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 88), "Motion: " + motor.state + " | Attack: " + combat.state + " | Enemy: " + enemy.state, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("98c7dd"))
	draw_string(font, Vector2(24, 63), "Reach checkpoint, defeat drone (X), then exit. Enemy HP: %d" % progression.enemy_health, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	if progression.completed:
		draw_string(font, Vector2(295, 250), "SECTOR COMPLETE - R / tap to restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color.WHITE)
	draw_string(font,Vector2(24,34),"NEON RIFT  |  HP: %d  |  DASH: %.2f" % [rules.health,rules.cooldown],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.WHITE)
	for item in [[20,"LEFT"],[120,"RIGHT"],[610,"ATTACK"],[730,"JUMP"],[850,"DASH"]]:
		draw_rect(Rect2(item[0],465,90,55),Color("344c68"))
		draw_string(font,Vector2(item[0]+10,498),item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)

func _draw_character() -> void:
	var points: Dictionary = LimbSolver.constrain(CombatPose.apply(pose.joints(), combat.state, combat.remaining))
	var origin := player + Vector2(0, 20)
	var side: float = motor.facing if combat.state == "idle" else combat.direction
	var tint := Color("fbbf24") if rules.dash_remaining > 0 else Color("38d9ff")
	var links := [["hip","knee_l"],["knee_l","foot_l"],["hip","knee_r"],["knee_r","foot_r"],["hip","shoulder"],["shoulder","elbow_l"],["elbow_l","hand_l"],["shoulder","elbow_r"],["elbow_r","hand_r"]]
	for link in links:
		var a: Vector2 = points[link[0]]
		var b: Vector2 = points[link[1]]
		draw_line(origin + Vector2(a.x * side, a.y), origin + Vector2(b.x * side, b.y), Color("243d53"), 5.0, true)
		draw_line(origin + Vector2(a.x * side, a.y), origin + Vector2(b.x * side, b.y), tint, 2.5, true)
	var head: Vector2 = points["head"]
	draw_circle(origin + Vector2(head.x * side, head.y), 4.0, tint)
