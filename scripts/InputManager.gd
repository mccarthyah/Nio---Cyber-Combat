extends Node
## Centralizes optional gamepad support without changing the existing keyboard,
## mouse, or touch input maps. The autoload binds face/shoulder buttons once;
## analog sticks are polled so movement and aiming remain smooth.

const DEADZONE := 0.22

func _ready() -> void:
	_bind_gamepad_buttons()

func _bind_gamepad_buttons() -> void:
	_add_button("jump", JOY_BUTTON_A)
	_add_button("punch", JOY_BUTTON_X)
	_add_button("kick", JOY_BUTTON_Y)
	_add_button("dash", JOY_BUTTON_LEFT_SHOULDER)
	_add_button("shoot", JOY_BUTTON_RIGHT_SHOULDER)
	_add_button("pause_game", JOY_BUTTON_START)

func _add_button(action: String, button: JoyButton) -> void:
	if not InputMap.has_action(action):
		return
	var event := InputEventJoypadButton.new()
	event.device = -1
	event.button_index = button
	event.pressed = false
	InputMap.action_add_event(action, event)

func _pad_id() -> int:
	var pads: Array = Input.get_connected_joypads()
	return int(pads[0]) if not pads.is_empty() else -1

func _axis(axis: JoyAxis) -> float:
	var id := _pad_id()
	return Input.get_joy_axis(id, axis) if id >= 0 else 0.0

func _apply_deadzone(value: Vector2) -> Vector2:
	var clamped := value.limit_length(1.0)
	var strength := clamped.length()
	if strength < DEADZONE:
		return Vector2.ZERO
	# Rescale the remaining range so small, intentional stick movements still
	# reach full speed instead of feeling like a delayed or weak input.
	var scaled := clampf((strength - DEADZONE) / (1.0 - DEADZONE), 0.0, 1.0)
	return clamped.normalized() * scaled

func move_vector() -> Vector2:
	var id := _pad_id()
	if id < 0:
		return Vector2.ZERO
	var value := Vector2(_axis(JOY_AXIS_LEFT_X), _axis(JOY_AXIS_LEFT_Y))
	# D-pad is a useful alternative when an analog stick is unavailable.
	if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_LEFT):
		value.x = -1.0
	if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_RIGHT):
		value.x = 1.0
	if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_UP):
		value.y = -1.0
	if Input.is_joy_button_pressed(id, JOY_BUTTON_DPAD_DOWN):
		value.y = 1.0
	return _apply_deadzone(value)

func aim_vector() -> Vector2:
	return _apply_deadzone(Vector2(_axis(JOY_AXIS_RIGHT_X), _axis(JOY_AXIS_RIGHT_Y)))

func fire_pressed() -> bool:
	var id := _pad_id()
	if id < 0:
		return false
	return Input.is_joy_button_pressed(id, JOY_BUTTON_RIGHT_SHOULDER) or _axis(JOY_AXIS_TRIGGER_RIGHT) > 0.25

func boost_pressed() -> bool:
	var id := _pad_id()
	return id >= 0 and Input.is_joy_button_pressed(id, JOY_BUTTON_LEFT_SHOULDER)
