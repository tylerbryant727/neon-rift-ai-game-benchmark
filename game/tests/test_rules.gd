extends SceneTree
const Rules = preload("res://rules.gd")
var failures := 0
func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: " + label)
	else:
		print("PASS: " + label)
func _initialize() -> void:
	var r = Rules.new()
	check(r.damage() and r.health == 2, "normal damage")
	check(r.dash(), "dash starts")
	check(not r.damage() and r.health == 2, "dash immunity")
	check(not r.dash(), "cooldown blocks repeat")
	r.tick(0.2)
	check(r.damage() and r.health == 1, "damage resumes")
	r.tick(0.81)
	check(r.dash(), "cooldown expires")
	print("RULES_SUITE_COMPLETE")
	quit(1 if failures else 0)
