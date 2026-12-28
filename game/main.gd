extends Node2D
const Rules = preload("res://rules.gd")
var rules: GameRules = Rules.new()
const Progression = preload("res://progression.gd")
var progression: Progression = Progression.new()
var attack_edge := false
var enemy_x := 790.0
var enemy_direction := -1.0
var enemy_contact := false
var player := Vector2(80, 410)
var velocity := Vector2.ZERO
var facing := 1.0
var dash_edge := false
var jump_edge := false
var hazard_lock := false
var touch := {}
var spikes := Rect2(420, 408, 100, 22)
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch[event.index] = event.position
		else:
			touch.erase(event.index)
	elif event is InputEventScreenDrag:
		touch[event.index] = event.position
func _physics_process(dt: float) -> void:
	rules.tick(dt)
	progression.tick(dt)
	if progression.completed:
		if Input.is_physical_key_pressed(KEY_R):
			progression = Progression.new()
			rules = Rules.new()
			player = progression.spawn()
			velocity = Vector2.ZERO
			enemy_x = 790.0
			enemy_contact = false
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
	if axis != 0.0 and rules.dash_remaining <= 0.0: facing = signf(axis)
	if dash and not dash_edge: rules.dash()
	dash_edge = dash
	if jump and not jump_edge and player.y >= 410: velocity.y = -480.0
	jump_edge = jump
	velocity.y += 1150.0 * dt
	velocity.x = facing * 620.0 if rules.dash_remaining > 0.0 else axis * 230.0
	player += velocity * dt
	player.x = clampf(player.x, 16, 944)
	if player.y >= 410:
		player.y = 410
		velocity.y = 0
	var hit := Rect2(player - Vector2(12, 20), Vector2(24, 40)).intersects(spikes)
	if hit and not hazard_lock: hazard_lock = rules.damage()
	if not hit: hazard_lock = false
	if progression.enemy_health > 0:
		if absf(player.x - enemy_x) < 140.0:
			enemy_direction = signf(player.x - enemy_x)
		elif enemy_x <= 740.0 or enemy_x >= 860.0:
			enemy_direction = 1.0 if enemy_x <= 740.0 else -1.0
		enemy_x = clampf(enemy_x + enemy_direction * 45.0 * dt, 735.0, 865.0)
	if attack and not attack_edge:
		progression.attack(Vector2(player.x, player.y).distance_to(Vector2(enemy_x, 410)))
	attack_edge = attack
	var contact: bool = progression.enemy_health > 0 and absf(player.x - enemy_x) < 25.0 and absf(player.y - 410.0) < 32.0
	if contact and not enemy_contact:
		enemy_contact = rules.damage()
	if not contact:
		enemy_contact = false
	if rules.health > 0:
		progression.visit(player.x)
	if rules.health <= 0:
		player = progression.spawn()
		velocity = Vector2.ZERO
		rules = Rules.new()
		hazard_lock = false
		enemy_contact = false
	queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(0,0,960,540), Color("10182c"))
	for i in range(0,960,80):
		draw_line(Vector2(i,0),Vector2(i,440),Color("23334e"))
	draw_rect(Rect2(0,430,960,110),Color("263b54"))
	for i in range(5):
		var x := 420.0 + i * 20.0
		draw_colored_polygon(PackedVector2Array([Vector2(x,430),Vector2(x+10,408),Vector2(x+20,430)]),Color("ff5874"))
	draw_rect(Rect2(player-Vector2(12,20),Vector2(24,40)),Color("fbbf24") if rules.dash_remaining > 0 else Color("38d9ff"))
	draw_rect(Rect2(673, 365, 14, 65), Color("52ffae") if progression.checkpoint_active else Color("66758b"))
	if progression.enemy_health > 0:
		draw_rect(Rect2(enemy_x - 15, 390, 30, 40), Color("e07a5f"))
	draw_rect(Rect2(920, 340, 24, 90), Color("52ffae") if progression.enemy_health == 0 else Color("733b53"), false, 3)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 63), "Reach checkpoint, defeat drone (X), then exit. Enemy HP: %d" % progression.enemy_health, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	if progression.completed:
		draw_string(font, Vector2(295, 250), "SECTOR COMPLETE - R to restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color.WHITE)
	draw_string(font,Vector2(24,34),"NEON RIFT  |  HP: %d  |  DASH: %.2f" % [rules.health,rules.cooldown],HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color.WHITE)
	for item in [[20,"LEFT"],[120,"RIGHT"],[610,"ATTACK"],[730,"JUMP"],[850,"DASH"]]:
		draw_rect(Rect2(item[0],465,90,55),Color("344c68"))
		draw_string(font,Vector2(item[0]+10,498),item[1],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.WHITE)
