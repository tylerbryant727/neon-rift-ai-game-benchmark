extends RefCounted
# Presentation-only camera. World coordinates, collision and HUD input stay unchanged.
const WIDTH := 960.0
const FLOOR_Y := 430.0
const CLOSE_ZOOM := 1.5
const TRACK_RATE := 7.0
var close_view := false
var left := 0.0
func zoom() -> float:
	return CLOSE_ZOOM if close_view else 1.0
func target_left(player_x: float) -> float:
	var visible := WIDTH / zoom()
	return clampf(player_x - visible * 0.5, 0.0, WIDTH - visible)
func reset(player_x: float) -> void:
	left = target_left(player_x)
func toggle(player_x: float) -> void:
	close_view = not close_view
	reset(player_x)
func step(dt: float, player_x: float) -> void:
	left = lerpf(left,target_left(player_x),1.0-exp(-TRACK_RATE*maxf(dt,0.0)))
func offset() -> Vector2:
	return Vector2(-left*zoom(),FLOOR_Y*(1.0-zoom()))
func project(world: Vector2) -> Vector2:
	return world*zoom()+offset()
