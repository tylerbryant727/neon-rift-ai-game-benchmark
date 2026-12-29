extends SceneTree
const Enemy = preload("res://enemy_controller.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var e = Enemy.new()
	e.step(0.1,Vector2(80,410),true)
	check(e.state=="patrol" and e.position.x<790,"patrol outside detection range")
	e.step(0.1,Vector2(850,410),true)
	check(e.state=="chase" and e.direction==1,"pursues detected target")
	var near: Vector2 = e.position + Vector2(10,0)
	check(not e.step(0.01,near,true) and e.state=="windup","attack telegraphs before damage")
	check(not e.step(0.1,near,true),"no premature strike")
	check(e.step(0.3,near,true) and e.state=="recover","single strike after windup")
	check(not e.step(0.1,near,true),"recovery prevents repeated strike")
	e.reset_attack()
	e.step(0.01,near,true)
	check(not e.step(0.4,Vector2(80,410),true),"out of range target evades strike")
	e.reset_attack()
	e.step(0.01,near,true)
	e.react_to_hit(1)
	check(e.state=="stagger" and not e.step(0.1,near,true),"hit interrupts windup")
	e.react_to_hit(0)
	check(not e.step(1.0,near,false) and e.state=="defeated","defeated enemy cannot attack")
	e.reset()
	check(e.position==Vector2(790,410) and e.state=="patrol","restart restores enemy")
	print("ENEMY_SUITE_COMPLETE")
	quit(1 if failures else 0)
