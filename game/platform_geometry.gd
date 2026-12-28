extends RefCounted
# One-way service platforms: coordinates describe actual top surfaces.
const HALF_HEIGHT := 20.0
const HALF_WIDTH := 12.0
var surfaces: Array[Rect2] = [Rect2(270,365,108,12), Rect2(540,375,100,12)]
func supported(at: Vector2) -> bool:
	if at.y >= 410.0:
		return true
	for surface in surfaces:
		if overlaps(at.x, surface) and absf(at.y + HALF_HEIGHT - surface.position.y) < 0.01:
			return true
	return false
func overlaps(x: float, surface: Rect2) -> bool:
	return x + HALF_WIDTH > surface.position.x and x - HALF_WIDTH < surface.end.x
func resolve(previous: Vector2, proposed: Vector2, vertical_speed: float) -> Vector2:
	if vertical_speed < 0.0:
		return proposed
	var result := proposed
	for surface in surfaces:
		var top := surface.position.y - HALF_HEIGHT
		if previous.y <= top + 0.001 and proposed.y >= top and overlaps(proposed.x, surface):
			result.y = minf(result.y, top)
	result.y = minf(result.y, 410.0)
	return result
func paint(canvas: Node2D) -> void:
	for surface in surfaces:
		canvas.draw_rect(surface, Color("465e70"))
		canvas.draw_line(surface.position, Vector2(surface.end.x,surface.position.y), Color("a1c7ce"),2.0)
		for x in range(int(surface.position.x)+8,int(surface.end.x)-4,18):
			canvas.draw_circle(Vector2(x,surface.position.y+7),1.5,Color("182735"))
