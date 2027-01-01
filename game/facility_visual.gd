extends Node2D
# Original vector environment. Set dressing is non-colliding; physical surfaces remain in platform_geometry.gd.
const FLOOR_Y := 430.0
const Layout = preload("res://sector_layout.gd")
const HAZARD := Layout.FIRST
var sector := 1
func configure_sector(value: int) -> void:
	sector = value
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("0b131e"))
	# Recessed wall and continuous ceiling, lit from above.
	for row in range(14):
		draw_rect(Rect2(0,94+row*24,960,24),Color("172a38").lerp(Color("0c1621"),float(row)/13.0))
	draw_rect(Rect2(0,94,960,14),Color("22384a"))
	draw_rect(Rect2(0,108,960,6),Color("0b1722"))
	for x in range(16,960,160):
		_draw_bay(x)
	# Long service conduits tie the bays together.
	for y in [132,148]:
		draw_line(Vector2(0,y+4),Vector2(960,y+4),Color("080f19"),10)
		draw_line(Vector2(0,y),Vector2(960,y),Color("3a5263"),6)
		draw_line(Vector2(0,y-1),Vector2(960,y-1),Color("71878e"),1)
		for x in range(48,960,96):
			draw_rect(Rect2(x,y-5,8,10),Color("182b39"))
	_draw_reactor(Vector2(155,180))
	_draw_reactor(Vector2(780,180))
	# Background access panels and recessed machinery.
	_draw_access_panel(Rect2(40,258,88,160))
	_draw_access_panel(Rect2(570,264,88,154))
	draw_rect(Rect2(298,188,228,82),Color("0b1822"))
	draw_rect(Rect2(302,192,220,74),Color("8e7848") if sector == 2 else Color("344f5f"),false,2)
	for y in range(204,258,9):
		draw_line(Vector2(310,y),Vector2(514,y),Color("243a47"),3)
	draw_rect(Rect2(0,350,960,11),Color("354a58"))
	draw_rect(Rect2(0,361,960,4),Color("07121c"))
	# The floor remains one continuous support, including the hazard strip.
	draw_rect(Rect2(0,FLOOR_Y,960,28),Color("233646"))
	draw_rect(Rect2(0,FLOOR_Y,960,4),Color("7d969c"))
	for x in range(0,960,64):
		draw_rect(Rect2(x+2,436,60,18),Color("192c3c"))
		draw_line(Vector2(x+4,454),Vector2(x+60,454),Color("4a606e"),1)
		draw_circle(Vector2(x+9,445),1.6,Color("7d969c"))
	draw_rect(Rect2(0,458,960,82),Color("0c1722"))
	var hazard := Layout.hazard(sector)
	draw_rect(Rect2(hazard.position.x-8,FLOOR_Y,hazard.size.x+16,12),Color("16202a"))
	for x in range(int(hazard.position.x)-4,int(hazard.end.x)+8,14):
		draw_line(Vector2(x,431),Vector2(x+7,440),Color("d4a450"),3)
	draw_string(ThemeDB.fallback_font,Vector2(hazard.position.x,446),"PULSE FIELD" if sector == 2 else "LIVE FIELD",HORIZONTAL_ALIGNMENT_CENTER,hazard.size.x,10,Color("e5bb65"))

func _draw_bay(x: int) -> void:
	draw_rect(Rect2(x,153,148,195),Color("111e2a"))
	draw_rect(Rect2(x+4,157,140,187),Color("344a58"),false,1)
	draw_rect(Rect2(x+10,163,128,12),Color("203647"))
	draw_rect(Rect2(x-8,114,12,316),Color("172a37"))
	draw_rect(Rect2(x-8,114,3,316),Color("526975"))
	draw_rect(Rect2(x+4,114,8,316),Color("09141e"))
	for y in range(187,340,30):
		draw_line(Vector2(x+12,y),Vector2(x+135,y),Color("203442"),1)
	# Layered translucent triangles suggest overhead light, not physical geometry.
	draw_colored_polygon(PackedVector2Array([Vector2(x+42,174),Vector2(x+102,174),Vector2(x+146,340),Vector2(x+2,340)]),Color(0.36,0.65,0.72,0.055))
	draw_rect(Rect2(x+42,170,60,5),Color("a2d1cf"))
	draw_rect(Rect2(x+42,175,60,2),Color("477b83"))

func _draw_reactor(at: Vector2) -> void:
	draw_rect(Rect2(at+Vector2(-24,0),Vector2(104,158)),Color("0b1720"))
	draw_rect(Rect2(at+Vector2(-18,5),Vector2(92,148)),Color("344b5a"))
	draw_rect(Rect2(at+Vector2(-9,21),Vector2(74,105)),Color("122c3b"))
	for x in range(0,60,12):
		draw_rect(Rect2(at+Vector2(x,28),Vector2(5,91)),Color("285b68"))
		draw_rect(Rect2(at+Vector2(x+1,30),Vector2(2,87)),Color("4b8590"))
	draw_rect(Rect2(at+Vector2(-18,5),Vector2(92,18)),Color("59707a"))
	draw_rect(Rect2(at+Vector2(-18,126),Vector2(92,27)),Color("263a47"))
	draw_rect(Rect2(at+Vector2(47,135),Vector2(14,4)),Color("86a99f"))

func _draw_access_panel(bounds: Rect2) -> void:
	draw_rect(bounds.grow(3),Color("0a151f"))
	draw_rect(bounds,Color("233645"))
	draw_rect(bounds.grow(-5),Color("415563"),false,1)
	draw_line(bounds.position+Vector2(14,18),bounds.position+Vector2(14,bounds.size.y-18),Color("11222e"),3)
	draw_rect(Rect2(bounds.end-Vector2(21,76),Vector2(8,24)),Color("72818a"))
	draw_line(bounds.position+Vector2(25,13),bounds.position+Vector2(64,13),Color("7e918c"),2)

static func gate_open(checkpoint: bool, enemy_health: int) -> bool:
	return checkpoint and enemy_health <= 0

static func checkpoint_tint(active: bool) -> Color:
	return Color("52ffae") if active else Color("b5a36a")

static func support_y(actor: Vector2, surfaces: Array[Rect2]) -> float:
	var surface_y := FLOOR_Y
	for surface in surfaces:
		if actor.x+12.0 > surface.position.x and actor.x-12.0 < surface.end.x and actor.y+20.0 <= surface.position.y+0.01:
			surface_y = minf(surface_y,surface.position.y)
	return surface_y

static func paint_shadow(canvas: Node2D, actor: Vector2, surfaces: Array[Rect2]) -> void:
	var y := support_y(actor,surfaces)
	var gap := maxf(0.0,y-actor.y-20.0)
	var width := lerpf(15.0,8.0,clampf(gap/130.0,0.0,1.0))
	var opacity := lerpf(0.42,0.10,clampf(gap/130.0,0.0,1.0))
	var points := PackedVector2Array()
	for i in range(20):
		var angle := TAU*float(i)/20.0
		points.append(Vector2(actor.x+cos(angle)*width,y+sin(angle)*2.4))
	canvas.draw_colored_polygon(points,Color(0.02,0.04,0.06,opacity))

static func paint_checkpoint(canvas: Node2D, active: bool) -> void:
	var tint := checkpoint_tint(active)
	canvas.draw_rect(Rect2(668,418,24,12),Color("394f60"))
	canvas.draw_rect(Rect2(673,365,14,53),Color("1d3442"))
	canvas.draw_rect(Rect2(675,369,10,25),Color("0a1a24"))
	canvas.draw_rect(Rect2(677,372,6,19),tint)
	canvas.draw_line(Vector2(680,394),Vector2(680,418),Color("6c858f"),2)
	canvas.draw_arc(Vector2(680,365),11,PI,TAU,20,tint,2,true)

static func paint_exit(canvas: Node2D, opened: bool) -> void:
	var tint := Color("52ffae") if opened else Color("ff7b85")
	canvas.draw_rect(Rect2(902,324,52,106),Color("101e2a"))
	canvas.draw_rect(Rect2(902,324,52,106),Color("526a78"),false,3)
	canvas.draw_rect(Rect2(909,334,38,96),Color("08151e"))
	if not opened:
		canvas.draw_rect(Rect2(911,336,34,94),Color("344858"))
		for y in range(350,430,14):
			canvas.draw_line(Vector2(912,y),Vector2(944,y),Color("617784"),2)
	canvas.draw_rect(Rect2(909,327,38,4),tint)
	canvas.draw_string(ThemeDB.fallback_font,Vector2(900,315),"EXIT",HORIZONTAL_ALIGNMENT_CENTER,56,12,tint)
