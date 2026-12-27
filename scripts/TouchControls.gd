extends Control
## Multi-touch controls for every stage.
##
## This is a full-rect Control with MOUSE_FILTER_IGNORE: it draws the controls
## and handles screen touches in _input(), while ordinary GUI buttons (menu,
## pause, restart) still receive touches outside the gameplay controls.
##
## Platformers use a left movement stick and action buttons. Stages 3-5 use
## a left movement/thrust stick and a right aim+fire stick. Touch input is
## sent to the player through small methods instead of synthetic key events,
## so quick taps are not lost between physics frames.

const MOVE_RADIUS := 68.0
const AIM_RADIUS := 76.0
const DEADZONE := 0.18

var stage_index: int = 1
var player = null

var _enabled: bool = true
var _move_touch_id: int = -1
var _aim_touch_id: int = -1
var _move_origin := Vector2.ZERO
var _aim_origin := Vector2.ZERO
var _move_vector := Vector2.ZERO
var _aim_vector := Vector2.ZERO
var _last_aim := Vector2.RIGHT
var _button_touches: Dictionary = {}
var _screen_touches: Dictionary = {}
var _was_paused: bool = false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Web builds show the controls by default (they can be hidden with the
	# HUD TOUCH button). Native touch devices and the first screen touch also
	# enable them automatically.
	_enabled = OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	set_process_input(true)
	set_process(true)
	queue_redraw()

func _process(_delta: float) -> void:
	var paused_now: bool = get_tree().paused
	if paused_now:
		if not _was_paused:
			_release_controls()
			queue_redraw()
		_was_paused = true
	else:
		_was_paused = false
		if _enabled:
			queue_redraw()

func toggle() -> void:
	_enabled = not _enabled
	if not _enabled:
		_release_controls()
	queue_redraw()

func _input(event) -> void:
	if event is InputEventScreenTouch:
		# Track every screen touch, including touches on HUD buttons, so
		# browser-emulated mouse events cannot accidentally fire the weapon.
		if event.pressed:
			_screen_touches[event.index] = true
		else:
			_screen_touches.erase(event.index)
		_sync_mouse_suppression()
		if get_tree().paused:
			return
		if event.pressed:
			# Do not auto-enable on the HUD's top bar: in particular, tapping
			# TOUCH while hidden must toggle it on, not immediately toggle it off.
			if not _enabled:
				if event.position.y <= 60.0:
					return
				_enabled = true
				queue_redraw()
			_handle_touch_press(event.index, event.position)
		else:
			_handle_touch_release(event.index)
	elif event is InputEventScreenDrag:
		if not get_tree().paused:
			_handle_touch_drag(event.index, event.position)

func _handle_touch_press(touch_id: int, position: Vector2) -> void:
	var spec: Dictionary = _button_at(position)
	if not spec.is_empty():
		var action: String = str(spec["action"])
		_button_touches[touch_id] = action
		_call_player_action(action, true)
		_accept_touch()
		queue_redraw()
		return
	if stage_index <= 2:
		if _move_touch_id == -1 and position.distance_to(_move_center()) <= MOVE_RADIUS * 1.35:
			_move_touch_id = touch_id
			_move_origin = _move_center()
			_move_vector = Vector2.ZERO
			_set_move(Vector2.ZERO)
			_accept_touch()
		return
	if _aim_touch_id == -1 and position.distance_to(_aim_center()) <= AIM_RADIUS * 1.35:
		_aim_touch_id = touch_id
		_aim_origin = _aim_center()
		_aim_vector = Vector2.ZERO
		_set_aim(_last_aim, true, true)
		_accept_touch()
		return
	if _move_touch_id == -1 and position.distance_to(_move_center()) <= MOVE_RADIUS * 1.35:
		_move_touch_id = touch_id
		_move_origin = _move_center()
		_move_vector = Vector2.ZERO
		_set_move(Vector2.ZERO)
		_accept_touch()

func _handle_touch_drag(touch_id: int, position: Vector2) -> void:
	if _button_touches.has(touch_id):
		_accept_touch()
		return
	if touch_id == _move_touch_id:
		_move_vector = _stick_vector(position, _move_origin, MOVE_RADIUS)
		_set_move(_move_vector)
		_accept_touch()
		queue_redraw()
	elif touch_id == _aim_touch_id:
		_aim_vector = _stick_vector(position, _aim_origin, AIM_RADIUS)
		if _aim_vector.length() > DEADZONE:
			_last_aim = _aim_vector.normalized()
		_set_aim(_last_aim, true, true)
		_accept_touch()
		queue_redraw()

func _handle_touch_release(touch_id: int) -> void:
	if _button_touches.has(touch_id):
		var action: String = str(_button_touches[touch_id])
		_button_touches.erase(touch_id)
		_call_player_action(action, false)
		_accept_touch()
		queue_redraw()
	elif touch_id == _move_touch_id:
		_move_touch_id = -1
		_move_vector = Vector2.ZERO
		_set_move(Vector2.ZERO)
		_accept_touch()
		queue_redraw()
	elif touch_id == _aim_touch_id:
		_aim_touch_id = -1
		_aim_vector = Vector2.ZERO
		_set_aim(Vector2.ZERO, false, false)
		_accept_touch()
		queue_redraw()

func _stick_vector(position: Vector2, origin: Vector2, radius: float) -> Vector2:
	var offset: Vector2 = (position - origin).limit_length(radius)
	if offset.length() / radius < DEADZONE:
		return Vector2.ZERO
	return offset / radius

func _set_move(value: Vector2) -> void:
	if player != null and is_instance_valid(player) and player.has_method("set_touch_move"):
		player.set_touch_move(value)

func _set_aim(direction: Vector2, active: bool, firing: bool) -> void:
	if player != null and is_instance_valid(player) and player.has_method("set_touch_aim"):
		player.set_touch_aim(direction, active, firing)

func _call_player_action(action: String, pressed: bool) -> void:
	if player == null or not is_instance_valid(player):
		return
	if pressed and player.has_method("touch_action_pressed"):
		player.touch_action_pressed(action)
	elif not pressed and player.has_method("touch_action_released"):
		player.touch_action_released(action)

func _sync_mouse_suppression() -> void:
	if player != null and is_instance_valid(player) and player.has_method("set_touch_mouse_suppressed"):
		player.set_touch_mouse_suppressed(not _screen_touches.is_empty())

func _release_controls() -> void:
	for touch_id in _button_touches.keys():
		_call_player_action(str(_button_touches[touch_id]), false)
	_button_touches.clear()
	if _move_touch_id != -1:
		_move_touch_id = -1
		_move_vector = Vector2.ZERO
		_set_move(Vector2.ZERO)
	if _aim_touch_id != -1:
		_aim_touch_id = -1
		_aim_vector = Vector2.ZERO
		_set_aim(Vector2.ZERO, false, false)
	if player != null and is_instance_valid(player) and player.has_method("clear_touch_input"):
		player.clear_touch_input()
	_sync_mouse_suppression()
	queue_redraw()

func _release_all() -> void:
	_release_controls()
	_screen_touches.clear()
	_sync_mouse_suppression()

func _exit_tree() -> void:
	_release_all()

func _accept_touch() -> void:
	if is_inside_tree():
		get_viewport().set_input_as_handled()

func _view_size() -> Vector2:
	if size.x > 1.0 and size.y > 1.0:
		return size
	return get_viewport_rect().size

func _move_center() -> Vector2:
	var view := _view_size()
	return Vector2(110.0, maxf(80.0, view.y - 110.0))

func _aim_center() -> Vector2:
	var view := _view_size()
	return Vector2(view.x - 110.0, maxf(80.0, view.y - 110.0))

func _button_specs() -> Array:
	var specs: Array = []
	var view := _view_size()
	if stage_index <= 2:
		var primary_label: String = "SLASH" if stage_index == 2 else "PUNCH"
		var secondary_label: String = "HEAVY" if stage_index == 2 else "KICK"
		var jump_label: String = "JUMP x2" if GameState.double_jump_enabled else "JUMP"
		specs.append(_make_button("jump", "jump", jump_label, Vector2(view.x - 95.0, view.y - 100.0), 54.0))
		specs.append(_make_button("punch", "punch", primary_label, Vector2(view.x - 215.0, view.y - 175.0), 46.0))
		specs.append(_make_button("kick", "kick", secondary_label, Vector2(view.x - 215.0, view.y - 65.0), 46.0))
		if stage_index == 2:
			specs.append(_make_button("dash", "dash", "DASH", Vector2(view.x - 340.0, view.y - 120.0), 42.0))
	else:
		var action_label: String = "BOOST" if stage_index == 5 else "DASH"
		var action_name: String = "boost" if stage_index == 5 else "dash"
		specs.append(_make_button(action_name, action_name, action_label, Vector2(view.x - 250.0, view.y - 240.0), 42.0))
	return specs

func _make_button(id: String, action: String, label: String, center: Vector2, radius: float) -> Dictionary:
	return {"id": id, "action": action, "label": label, "center": center, "radius": radius}

func _button_at(position: Vector2) -> Dictionary:
	for spec in _button_specs():
		var center: Vector2 = spec["center"]
		var radius: float = float(spec["radius"])
		if position.distance_to(center) <= radius + 14.0:
			return spec
	return {}

func _is_button_active(id: String) -> bool:
	for action in _button_touches.values():
		if str(action) == id:
			return true
	return false

func _draw() -> void:
	if not _enabled or get_tree().paused:
		return
	_draw_stick(_move_center(), MOVE_RADIUS, _move_vector, "MOVE", Color(0.2, 0.95, 1.0))
	if stage_index >= 3:
		_draw_stick(_aim_center(), AIM_RADIUS, _aim_vector, "AIM + FIRE", Color(1.0, 0.55, 0.25))
	for spec in _button_specs():
		_draw_button(spec)

func _draw_stick(center: Vector2, radius: float, vector: Vector2, label: String, color: Color) -> void:
	draw_circle(center, radius + 8.0, Color(0.01, 0.03, 0.08, 0.42))
	draw_arc(center, radius, 0.0, TAU, 64, Color(color.r, color.g, color.b, 0.8), 2.0, true)
	var knob: Vector2 = center + vector * radius * 0.58
	draw_circle(knob, 25.0, Color(color.r, color.g, color.b, 0.78))
	draw_arc(knob, 25.0, 0.0, TAU, 32, Color(0.9, 1.0, 1.0, 0.9), 2.0, true)
	_draw_text(label, center + Vector2(0.0, radius + 23.0), 14, color)

func _draw_button(spec: Dictionary) -> void:
	var center: Vector2 = spec["center"]
	var radius: float = float(spec["radius"])
	var active: bool = _is_button_active(str(spec["id"]))
	var fill := Color(0.12, 0.65, 0.78, 0.9) if active else Color(0.06, 0.16, 0.25, 0.78)
	draw_circle(center, radius + 5.0, Color(0.01, 0.03, 0.08, 0.55))
	draw_circle(center, radius, fill)
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.45, 0.95, 1.0, 0.95), 2.0, true)
	var label: String = str(spec["label"])
	_draw_text(label, center + Vector2(0.0, 5.0), 14 if label.length() > 5 else 16, Color.WHITE)

func _draw_text(text: String, center: Vector2, font_size: int, color: Color) -> void:
	var width := 190.0
	draw_string(ThemeDB.fallback_font, center + Vector2(-width * 0.5, font_size * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, width, font_size, color)
