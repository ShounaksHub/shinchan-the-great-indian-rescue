extends RefCounted
## Screen coordinates: positive Y points south. No implicit sprite mirroring.
const NAMES: Array[StringName] = [&"e", &"se", &"s", &"sw", &"w", &"nw", &"n", &"ne"]

static func resolve(direction: Vector2, previous: StringName = &"s") -> StringName:
	if direction.length_squared() < 0.0001:
		return previous
	return NAMES[posmod(roundi(direction.angle() / (PI / 4.0)), 8)]
