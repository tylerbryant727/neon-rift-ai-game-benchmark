extends SceneTree
const Progression = preload("res://progression.gd")
var failures := 0
func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: " + label)
	else:
		failures += 1
		printerr("FAIL: " + label)
func _initialize() -> void:
	var p = Progression.new()
	check(p.spawn() == Vector2(80, 410), "initial spawn")
	p.visit(930)
	check(not p.completed, "exit blocked by enemy")
	check(p.spawn() == Vector2(680, 410), "checkpoint persists")
	check(not p.attack(100), "out of range attack rejected")
	check(p.attack(40) and p.enemy_health == 1, "valid attack damages enemy")
	check(not p.attack(40), "attack cooldown enforced")
	p.tick(0.41)
	check(p.attack(40) and p.enemy_health == 0, "enemy defeated")
	p.visit(930)
	check(p.completed, "objective unlocks exit")
	print("PROGRESSION_SUITE_COMPLETE")
	quit(1 if failures else 0)
