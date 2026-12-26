extends RefCounted

static func assist_direction(origin: Vector3, dir: Vector3, targets: Array, max_angle_deg: float, strength: float) -> Vector3:
	var best: Vector3 = dir
	var best_angle: float = deg_to_rad(max_angle_deg)
	for t in targets:
		if not is_instance_valid(t):
			continue
		var to: Vector3 = ((t.global_position + Vector3(0, 1.0, 0)) - origin).normalized()
		var a: float = dir.angle_to(to)
		if a < best_angle:
			best_angle = a
			best = dir.slerp(to, clampf(strength, 0.0, 1.0))
	return best.normalized()
