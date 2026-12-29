extends SceneTree
const Art = preload("res://character_art.gd")
var failures := 0
func check(ok: bool,label: String) -> void:
	if ok:
		print("PASS: "+label)
	else:
		failures += 1
		printerr("FAIL: "+label)
func _initialize() -> void:
	var at := Vector2(100,200)
	check(Art.world_point(Vector2(5,-10),at,1)==Vector2(105,190),"right facing transform")
	check(Art.world_point(Vector2(5,-10),at,-1)==Vector2(95,190),"left facing transform")
	check(Art.world_point(Vector2.ZERO,at,-1)==at,"origin preserved")
	check(Art.world_point(Vector2(5,-10),at,0)==Vector2(105,190),"zero facing fallback")
	print("CHARACTER_ART_SUITE_COMPLETE")
	quit(1 if failures else 0)
