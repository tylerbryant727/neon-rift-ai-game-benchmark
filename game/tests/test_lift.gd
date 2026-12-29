extends SceneTree
const Geometry = preload("res://platform_geometry.gd")
const Motor = preload("res://player_motor.gd")
const Rules = preload("res://rules.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var g = Geometry.new()
	var rider := Vector2(410,305)
	var carried: Vector2 = g.advance(1.0,rider)
	check(is_equal_approx(g.lift.position.x,425),"lift advances with elapsed time")
	check(is_equal_approx(carried.x-rider.x,45),"supported rider follows lift")
	var outside := Vector2(100,410)
	check(g.advance(1.0,outside)==outside,"unrelated player not carried")
	g.advance(1.0,outside)
	check(g.lift.position.x==480 and g.lift_direction==-1,"lift reverses at travel limit")
	g.advance(1.0,outside)
	check(g.lift.position.x==435,"return motion")
	g.reset_lift()
	check(g.lift.position.x==380 and g.lift_direction==1,"restart resets machinery")
	check(g.resolve(Vector2(410,300),Vector2(410,312),100).y==305,"descending player lands on lift")
	var m = Motor.new()
	var r = Rules.new()
	m.reset(Vector2(410,305))
	m.step(1.0/60.0,0,false,false,r)
	check(m.position.x>410 and m.position.y==305 and m.velocity.y==0,"motor carries grounded player")
	m.step(1.0/60.0,0,true,false,r)
	var airborne_x: float = m.position.x
	m.step(1.0/60.0,0,false,false,r)
	check(m.position.y<305 and is_equal_approx(m.position.x,airborne_x),"airborne player detaches from lift")
	print("LIFT_SUITE_COMPLETE")
	quit(1 if failures else 0)
