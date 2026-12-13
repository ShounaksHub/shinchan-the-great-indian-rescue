extends RefCounted
## Stable explicit priority; list order breaks ties deterministically.
static func choose(origin: Vector2, candidates: Array[Dictionary]) -> String:
	for candidate in candidates:
		if candidate.enabled and origin.distance_to(candidate.position) < candidate.radius:
			return candidate.id
	return ""

static func can_close(body: StaticBody2D, shape: CollisionShape2D) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape.shape
	query.transform = shape.global_transform
	query.collision_mask = 2 | 4 | 8 | 256
	query.exclude = [body.get_rid()]
	return body.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

static func surface_at(point: Vector2, surfaces: Array[Dictionary]) -> Array:
	for surface in surfaces:
		if surface.bounds.has_point(point):
			return surface.modifiers
	return [1.0, 1.0]
