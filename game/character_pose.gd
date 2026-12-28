extends RefCounted
# Diagnostic articulated silhouette, not final character art or validated biomechanics.
var phase := 0.0
var motion := "idle"
var speed := 0.0
var displayed: Dictionary = {}
const BLEND_RATE := 18.0
func update(dt: float, state: String, horizontal_speed: float) -> void:
	motion = state
	speed = absf(horizontal_speed)
	if state == "run":
		phase = fposmod(phase + speed * dt / 36.0 * TAU, TAU)
	else:
		phase = 0.0
	var target := target_joints()
	if displayed.is_empty():
		displayed = target
	else:
		var weight := 1.0 - exp(-BLEND_RATE * maxf(dt, 0.0))
		for key in target:
			var old: Vector2 = displayed[key]
			var next: Vector2 = target[key]
			displayed[key] = old.lerp(next, weight)
func joints() -> Dictionary:
	return displayed.duplicate() if not displayed.is_empty() else target_joints()
func reset() -> void:
	phase = 0.0
	motion = "idle"
	speed = 0.0
	displayed = target_joints()
func target_joints() -> Dictionary:
	var stride := sin(phase) * minf(speed / 230.0, 1.0) if motion == "run" else 0.0
	var hip := Vector2(0, -17)
	var shoulder := Vector2(0, -30)
	var foot_l := Vector2(5 * stride, 0)
	var foot_r := Vector2(-5 * stride, 0)
	if motion == "run":
		foot_l.y = -maxf(0.0, cos(phase)) * 5.0
		foot_r.y = -maxf(0.0, -cos(phase)) * 5.0
	elif motion == "rise":
		foot_l = Vector2(-5, -6)
		foot_r = Vector2(7, -9)
	elif motion == "fall":
		foot_l = Vector2(-6, -2)
		foot_r = Vector2(6, -2)
	elif motion == "land":
		hip.y = -13
		shoulder.y = -26
		foot_l.x = -5
		foot_r.x = 5
	elif motion == "dash":
		shoulder.x = 7
		foot_l = Vector2(-10, -2)
		foot_r = Vector2(-5, -5)
	var knee_l := (hip + foot_l) * 0.5 + Vector2(3, 0)
	var knee_r := (hip + foot_r) * 0.5 + Vector2(3, 0)
	var hand_l := shoulder + Vector2(-5 * stride - 4, 13)
	var hand_r := shoulder + Vector2(5 * stride + 4, 13)
	if motion == "rise" or motion == "fall":
		hand_l = shoulder + Vector2(-10, 5)
		hand_r = shoulder + Vector2(10, 5)
	return {"hip":hip,"shoulder":shoulder,"head":shoulder + Vector2(0,-6),"knee_l":knee_l,"knee_r":knee_r,"foot_l":foot_l,"foot_r":foot_r,"elbow_l":(shoulder+hand_l)*0.5+Vector2(-2,0),"elbow_r":(shoulder+hand_r)*0.5+Vector2(2,0),"hand_l":hand_l,"hand_r":hand_r}
