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

## Standard Godot joypad button defaults. Per-player rebinding can replace these later.
const GAMEPAD_BUTTON_DEFAULTS: Dictionary = {
	&"move_left": [JOY_BUTTON_DPAD_LEFT], &"move_right": [JOY_BUTTON_DPAD_RIGHT],
	&"move_up": [JOY_BUTTON_DPAD_UP], &"move_down": [JOY_BUTTON_DPAD_DOWN],
	&"attack": [JOY_BUTTON_X], &"special": [JOY_BUTTON_Y], &"dodge": [JOY_BUTTON_B],
	&"interact": [JOY_BUTTON_A], &"shiro_command": [JOY_BUTTON_LEFT_SHOULDER],
	&"kamen_assist": [JOY_BUTTON_RIGHT_SHOULDER], &"sprint": [JOY_BUTTON_LEFT_STICK],
	&"journal": [JOY_BUTTON_BACK], &"chapters": [JOY_BUTTON_RIGHT_STICK],
	&"pause": [JOY_BUTTON_START],
}

## Left-stick axes complement the D-pad for normalized analog movement.
const GAMEPAD_AXIS_DEFAULTS: Dictionary = {
	&"move_left": [{"axis": JOY_AXIS_LEFT_X, "value": -1.0}],
	&"move_right": [{"axis": JOY_AXIS_LEFT_X, "value": 1.0}],
	&"move_up": [{"axis": JOY_AXIS_LEFT_Y, "value": -1.0}],
	&"move_down": [{"axis": JOY_AXIS_LEFT_Y, "value": 1.0}],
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
		for button: int in GAMEPAD_BUTTON_DEFAULTS.get(action, []):
			var pad_button := InputEventJoypadButton.new()
			pad_button.button_index = button
			InputMap.action_add_event(action, pad_button)
		for mapping: Dictionary in GAMEPAD_AXIS_DEFAULTS.get(action, []):
			var pad_axis := InputEventJoypadMotion.new()
			pad_axis.axis = mapping.axis
			pad_axis.axis_value = mapping.value
			InputMap.action_add_event(action, pad_axis)

static func release_gameplay() -> void:
	for action: StringName in DEFAULTS:
		Input.action_release(action)
