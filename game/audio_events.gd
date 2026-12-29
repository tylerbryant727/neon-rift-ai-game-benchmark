extends RefCounted
# Travel-based provisional footstep cadence; independent of sound playback.
const STEP_DISTANCE := 24.0
var distance := 0.0
func reset() -> void:
	distance = 0.0
func motion(dt: float, before: String, state: String, horizontal_speed: float, grounded: bool, surface: String) -> Array[String]:
	var cues: Array[String] = []
	if state == "rise" and before != "rise" and before != "dash":
		cues.append("jump")
	if state == "land" and before != "land":
		cues.append("land")
	if state == "dash" and before != "dash":
		cues.append("dash")
	if state == "run" and grounded:
		distance += absf(horizontal_speed) * maxf(dt,0.0)
		while distance >= STEP_DISTANCE:
			distance -= STEP_DISTANCE
			cues.append("step_platform" if surface == "platform" else "step_floor")
	else:
		distance = 0.0
	return cues
