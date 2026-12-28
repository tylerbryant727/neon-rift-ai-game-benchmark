extends RefCounted
# Analytic planar two-link IK. Endpoint is clamped to reachable range.
static func solve(root: Vector2, target: Vector2, upper: float, lower: float, bend: float) -> PackedVector2Array:
	var delta := target - root
	var direction := delta.normalized() if delta.length() > 0.0001 else Vector2.DOWN
	var distance := clampf(delta.length(), absf(upper-lower)+0.001, upper+lower-0.001)
	var along := (upper*upper-lower*lower+distance*distance)/(2.0*distance)
	var offset := sqrt(maxf(0.0,upper*upper-along*along))
	var perpendicular := Vector2(direction.y,-direction.x) * bend
	return PackedVector2Array([root + direction*along + perpendicular*offset, root + direction*distance])
static func constrain(points: Dictionary) -> Dictionary:
	var result := points.duplicate()
	for side in ["l","r"]:
		var leg := solve(result["hip"],result["foot_"+side],9.0,9.0,1.0)
		result["knee_"+side] = leg[0]
		result["foot_"+side] = leg[1]
		var arm := solve(result["shoulder"],result["hand_"+side],8.0,8.0,-1.0)
		result["elbow_"+side] = arm[0]
		result["hand_"+side] = arm[1]
	return result
