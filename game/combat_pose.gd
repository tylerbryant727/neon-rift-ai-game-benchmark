extends RefCounted
# Diagnostic upper body overlay. Locomotion legs remain controlled by the motor.
static func apply(base: Dictionary, state: String, remaining: float) -> Dictionary:
	var result := base.duplicate()
	var shoulder: Vector2 = result["shoulder"]
	var original: Vector2 = result["hand_r"]
	var target := original
	var weight := 0.0
	match state:
		"windup":
			target = shoulder + Vector2(-9,5)
			weight = clampf(1.0-remaining/0.12,0.0,1.0)
		"active":
			target = shoulder + Vector2(15,2)
			weight = 1.0
		"recover":
			target = shoulder + Vector2(15,2)
			weight = clampf(remaining/0.30,0.0,1.0)
	result["hand_r"] = original.lerp(target,weight)
	return result
