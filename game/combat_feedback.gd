extends RefCounted
const DURATION := 0.22
var events: Array[Dictionary] = []
func emit_hit(at: Vector2, dealt: bool) -> void:
	events.append({"position":at,"dealt":dealt,"remaining":DURATION})
func tick(dt: float) -> void:
	for i in range(events.size()-1,-1,-1):
		events[i]["remaining"] = float(events[i]["remaining"]) - maxf(dt,0.0)
		if float(events[i]["remaining"]) <= 0.0:
			events.remove_at(i)
func reset() -> void:
	events.clear()
func paint(canvas: Node2D) -> void:
	for event in events:
		var fraction := clampf(float(event["remaining"])/DURATION,0.0,1.0)
		var tint := Color("ffe1a3") if bool(event["dealt"]) else Color("ff5874")
		tint.a = fraction
		var at: Vector2 = event["position"]
		for i in range(6):
			var direction := Vector2.from_angle(float(i)*TAU/6.0)
			var radius := 6.0 + (1.0-fraction)*20.0
			canvas.draw_line(at+direction*radius,at+direction*(radius+5.0),tint,2.0,true)
