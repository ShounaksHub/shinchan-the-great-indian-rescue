extends RefCounted
## Central defaults. Existing actions are preserved for future rebinding.
const DEFAULTS: Dictionary = {
	&"move_left": [KEY_A, KEY_LEFT], &"move_right": [KEY_D, KEY_RIGHT],
	&"move_up": [KEY_W, KEY_UP], &"move_down": [KEY_S, KEY_DOWN],
	&"attack": [KEY_J], &"special": [KEY_K], &"dodge": [KEY_L],
	&"interact": [KEY_E], &"shiro_command": [KEY_Q], &"kamen_assist": [KEY_R],
	&"sprint": [KEY_SHIFT], &"journal": [KEY_TAB], &"chapters": [KEY_M],
	&"pause": [KEY_ESCAPE],
}

static func install() -> void:
	for action: StringName in DEFAULTS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.2)
		for key: int in DEFAULTS[action]:
			var event := InputEventKey.new()
			# Logical keys also work with Windows accessibility / injected key events.
			# Physical-only matching can reject a valid key with a synthetic scan code.
			event.keycode = key
			InputMap.action_add_event(action, event)

static func release_gameplay() -> void:
	for action: StringName in DEFAULTS:
		Input.action_release(action)
