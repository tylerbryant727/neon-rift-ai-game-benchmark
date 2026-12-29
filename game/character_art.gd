extends RefCounted
# Original vector armor study; not final production assets.
static func world_point(point: Vector2, origin: Vector2, facing: float) -> Vector2:
	return origin + Vector2(point.x * (-1.0 if facing < 0.0 else 1.0), point.y)
static func armor_segment(canvas: Node2D, a: Vector2, b: Vector2, width: float, accent: Color) -> void:
	canvas.draw_line(a,b,Color("0b1522"),width+2.0,true)
	canvas.draw_line(a,b,Color("536777"),width,true)
	canvas.draw_line(a.lerp(b,0.16),a.lerp(b,0.70),Color("94a6af"),width*0.45,true)
	canvas.draw_circle(a,width*0.35,Color("1d2c3c"))
	canvas.draw_circle(b,width*0.22,accent)
static func paint_player(canvas: Node2D, joints: Dictionary, origin: Vector2, facing: float, accent: Color) -> void:
	var p := {}
	for key in joints:
		p[key] = world_point(joints[key],origin,facing)
	var hip: Vector2 = p["hip"]
	var shoulder: Vector2 = p["shoulder"]
	var head: Vector2 = p["head"]
	var side := -1.0 if facing < 0.0 else 1.0
	armor_segment(canvas,hip,p["knee_l"],5.0,Color("405363"))
	armor_segment(canvas,p["knee_l"],p["foot_l"],4.5,Color("405363"))
	armor_segment(canvas,shoulder,p["elbow_l"],4.0,Color("405363"))
	armor_segment(canvas,p["elbow_l"],p["hand_l"],3.5,Color("405363"))
	canvas.draw_colored_polygon(PackedVector2Array([shoulder+Vector2(-6,-2),shoulder+Vector2(6,-2),hip+Vector2(4,2),hip+Vector2(-4,2)]),Color("26394a"))
	canvas.draw_line(shoulder+Vector2(-4,1),shoulder+Vector2(4,1),Color("a7bbc3"),2.0,true)
	canvas.draw_line(shoulder.lerp(hip,0.3),shoulder.lerp(hip,0.65),accent,2.0,true)
	armor_segment(canvas,hip,p["knee_r"],5.5,accent)
	armor_segment(canvas,p["knee_r"],p["foot_r"],5.0,accent)
	armor_segment(canvas,shoulder,p["elbow_r"],4.5,accent)
	armor_segment(canvas,p["elbow_r"],p["hand_r"],4.0,accent)
	for key in ["foot_l","foot_r"]:
		var foot: Vector2 = p[key]
		canvas.draw_line(foot-Vector2(2*side,1),foot+Vector2(4*side,1),Color("182736"),3.0,true)
	canvas.draw_circle(head,5.0,Color("111e2b"))
	canvas.draw_arc(head,4.2,PI,TAU,12,Color("93a6b2"),2.0,true)
	canvas.draw_line(head+Vector2(side,-1),head+Vector2(side*4,-1),accent,2.0,true)
static func paint_drone(canvas: Node2D, at: Vector2, facing: float, accent: Color, health: int) -> void:
	var side := -1.0 if facing < 0.0 else 1.0
	canvas.draw_rect(Rect2(at+Vector2(-13,-16),Vector2(26,29)),Color("283746"))
	canvas.draw_colored_polygon(PackedVector2Array([at+Vector2(-15,-12),at+Vector2(-9,-20),at+Vector2(9,-20),at+Vector2(15,-12),at+Vector2(10,5),at+Vector2(-10,5)]),Color("677886"))
	canvas.draw_rect(Rect2(at+Vector2(-9,-10),Vector2(18,8)),Color("111d29"))
	canvas.draw_circle(at+Vector2(side*5,-6),3.0,accent)
	for x in [-10,10]:
		canvas.draw_rect(Rect2(at+Vector2(x-4,9),Vector2(8,10)),Color("142230"))
		canvas.draw_line(at+Vector2(x-3,14),at+Vector2(x+3,14),Color("93a6b2"),2.0)
	for i in range(2):
		canvas.draw_rect(Rect2(at+Vector2(-12+i*13,-26),Vector2(11,3)),accent if i<health else Color("384552"))
