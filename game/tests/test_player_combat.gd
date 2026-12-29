extends SceneTree
const Combat = preload("res://player_combat.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var c = Combat.new()
	var p := Vector2(100,410)
	var front := p + Vector2(40,0)
	check(c.begin(1),"attack starts")
	check(not c.begin(-1) and c.direction==1,"attack direction locked")
	check(not c.step(0.05,p,front),"windup does not damage")
	check(c.step(0.08,p,front) and c.state=="active","active strike connects")
	check(not c.step(0.01,p,front),"single hit per attack")
	c.step(0.11,p,front)
	check(c.state=="recover" and not c.begin(1),"recovery blocks attack")
	c.step(0.31,p,front)
	check(c.state=="idle","recovery completes")
	c.begin(1)
	check(not c.step(0.13,p,p-Vector2(40,0)),"rear target misses")
	check(not c.step(0.01,p,p+Vector2(20,-40)),"vertical miss")
	check(not c.step(0.01,p,p+Vector2(80,0)),"range miss")
	check(c.step(0.01,p,front),"target enters active range")
	c.reset()
	c.begin(-1)
	check(c.step(0.13,p,p-Vector2(40,0)),"left-facing strike connects")
	c.reset()
	check(c.state=="idle" and not c.step(1,p,front),"cancel clears pending strike")
	print("PLAYER_COMBAT_SUITE_COMPLETE")
	quit(1 if failures else 0)
