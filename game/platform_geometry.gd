extends RefCounted
# One-way service platforms: coordinates describe actual top surfaces.
const HALF_HEIGHT := 20.0
const HALF_WIDTH := 12.0
var surfaces: Array[Rect2] = [Rect2(270,365,108,12), Rect2(540,375,100,12)]
const LIFT_MIN := 380.0
const LIFT_MAX := 480.0
const LIFT_SPEED := 45.0
var lift := Rect2(LIFT_MIN, 325, 65, 12)
var lift_direction := 1.0
func configure_sector(sector: int) -> void:
	if sector == 2:
		surfaces = [Rect2(242,377,100,12), Rect2(550,354,114,12)]
	else:
		surfaces = [Rect2(270,365,108,12), Rect2(540,375,100,12)]
	reset_lift()
func reset_lift() -> void:
	lift.position.x = LIFT_MIN
	lift_direction = 1.0
func advance(dt: float, rider: Vector2) -> Vector2:
	var riding := overlaps(rider.x, lift) and absf(rider.y + HALF_HEIGHT - lift.position.y) < 0.01
	var old_x := lift.position.x
	lift.position.x = clampf(old_x + lift_direction * LIFT_SPEED * maxf(dt,0.0), LIFT_MIN, LIFT_MAX)
	if lift.position.x >= LIFT_MAX:
		lift_direction = -1.0
	elif lift.position.x <= LIFT_MIN:
		lift_direction = 1.0
	if riding:
		rider.x += lift.position.x - old_x
	return rider
func all_surfaces() -> Array[Rect2]:
	var combined: Array[Rect2] = surfaces.duplicate()
	combined.append(lift)
	return combined
func supported(at: Vector2) -> bool:
	if at.y >= 410.0:
		return true
	for surface in all_surfaces():
		if overlaps(at.x, surface) and absf(at.y + HALF_HEIGHT - surface.position.y) < 0.01:
			return true
	return false
func overlaps(x: float, surface: Rect2) -> bool:
	return x + HALF_WIDTH > surface.position.x and x - HALF_WIDTH < surface.end.x
func resolve(previous: Vector2, proposed: Vector2, vertical_speed: float) -> Vector2:
	if vertical_speed < 0.0:
		return proposed
	var result := proposed
	for surface in all_surfaces():
		var top := surface.position.y - HALF_HEIGHT
		if previous.y <= top + 0.001 and proposed.y >= top and overlaps(proposed.x, surface):
			result.y = minf(result.y, top)
	result.y = minf(result.y, 410.0)
	return result
func paint(canvas: Node2D) -> void:
	for surface in all_surfaces():
		canvas.draw_rect(surface, Color("465e70"))
		canvas.draw_line(surface.position, Vector2(surface.end.x,surface.position.y), Color("a1c7ce"),2.0)
		for x in range(int(surface.position.x)+8,int(surface.end.x)-4,18):
			canvas.draw_circle(Vector2(x,surface.position.y+7),1.5,Color("182735"))

	canvas.draw_line(Vector2(LIFT_MIN,343),Vector2(LIFT_MAX+65,343),Color("617585"),2.0)
	canvas.draw_rect(Rect2(lift.position.x+4,lift.position.y+3,57,5),Color("d5aa56"))
