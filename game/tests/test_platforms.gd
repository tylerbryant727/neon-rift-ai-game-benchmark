extends SceneTree
const Motor = preload("res://player_motor.gd")
const Rules = preload("res://rules.gd")
const Geometry = preload("res://platform_geometry.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var g = Geometry.new()
	check(g.resolve(Vector2(310,340),Vector2(310,355),120).y == 345,"descending player lands on platform")
	check(g.resolve(Vector2(310,355),Vector2(310,340),-120).y == 340,"ascending player passes through one-way surface")
	check(g.resolve(Vector2(310,370),Vector2(310,390),120).y == 390,"falling below surface does not teleport upward")
	check(g.resolve(Vector2(200,340),Vector2(200,355),120).y == 355,"outside platform does not collide")
	check(g.supported(Vector2(310,345)) and not g.supported(Vector2(250,345)),"support depends on horizontal overlap")
	var m = Motor.new()
	var r = Rules.new()
	m.reset(Vector2(310,345))
	m.step(1.0/60.0,0,true,false,r)
	check(m.position.y < 345 and m.state == "rise","jump from elevated surface")
	m.reset(Vector2(310,345))
	for i in range(90):
		m.step(1.0/60.0,1,false,false,r)
	check(m.position.y == Motor.GROUND,"walking off platform returns to ground")
	print("PLATFORMS_SUITE_COMPLETE")
	quit(1 if failures else 0)
