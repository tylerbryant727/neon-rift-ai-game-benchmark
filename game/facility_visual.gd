extends RefCounted
# Original procedural blockout. Geometry is presentation-only and matches the existing flat floor.
func paint(canvas: Node2D) -> void:
	canvas.draw_rect(Rect2(0,0,960,540),Color("0c1420"))
	for row in range(12):
		var shade := Color("111e2d").lerp(Color("293b4d"), float(row)/11.0)
		canvas.draw_rect(Rect2(0,row*36,960,36),shade)
	for x in range(0,960,160):
		canvas.draw_rect(Rect2(x+10,100,140,248),Color("182635"))
		canvas.draw_rect(Rect2(x+13,103,134,242),Color("526476"),false,1)
		canvas.draw_rect(Rect2(x+20,114,120,18),Color("26394a"))
		for y in range(155,325,28):
			canvas.draw_line(Vector2(x+24,y),Vector2(x+136,y),Color("253849"),2)
		canvas.draw_rect(Rect2(x,78,12,352),Color("394d5c"))
		canvas.draw_rect(Rect2(x+3,80,3,350),Color("637789"))
		canvas.draw_rect(Rect2(x+45,102,64,5),Color("79b7c7"))
	canvas.draw_rect(Rect2(0,350,960,12),Color("354a58"))
	canvas.draw_rect(Rect2(0,362,960,4),Color("172b38"))
	canvas.draw_rect(Rect2(0,430,960,110),Color("202e3e"))
	canvas.draw_rect(Rect2(0,430,960,5),Color("71838b"))
	for x in range(0,960,48):
		canvas.draw_line(Vector2(x,438),Vector2(x+20,457),Color("314657"),2)
	canvas.draw_rect(Rect2(0,458,960,82),Color("111c29"))
	for x in range(0,960,24):
		if x >= 408 and x <= 528:
			canvas.draw_line(Vector2(x,432),Vector2(x+12,444),Color("d3a04b"),4)
