extends CharacterBody2D
## Stage 1 (fists: punch + kick) and Stage 2 (sword: slash + dash) share
## this controller. Set `weapon` to "fists" or "sword" from the stage scene.
## J = punch / sword slash, K = kick (fists) or heavy slash (sword),
## L / Shift = dash (sword stage). Press jump again in midair for the
## optional double jump (configured in the main menu). TouchControls feeds
## the touch_* fields; tapping JUMP again uses the same second jump.

signal hp_changed(hp: int, max_hp: int)
signal died

@export var weapon: String = "fists"
@export var max_hp: int = 6
@export var run_speed: float = 280.0
@export var jump_velocity: float = -580.0
@export var double_jump_velocity: float = -680.0
@export var gravity: float = 1400.0
const COYOTE_TIME: float = 0.10
const JUMP_BUFFER_TIME: float = 0.12

var hp: int = 6
var _invuln: float = 0.0
var _attack_cd: float = 0.0
var _dash_cd: float = 0.0
var _dash_time: float = 0.0
var _facing: float = 1.0
var _double_jump_available: bool = false
var _coyote_time: float = 0.0
var _jump_buffer: float = 0.0
var double_jump_enabled: bool = true
var _visual: Polygon2D
var _sword_visual: Polygon2D
var _sword_pivot: Node2D
var _attack_arc: Line2D
var _fist_visual: Polygon2D
var _kick_visual: Line2D
var _kick_foot: Polygon2D
var _hitbox: Area2D
var _attack_anim_time: float = 0.0
var _attack_anim_duration: float = 0.0
var _attack_kind: String = "light"

# Touch input is kept separate from Input's keyboard state. Queued actions
# preserve short taps; held punch/kick actions allow repeated attacks.
var touch_move := Vector2.ZERO
var touch_jump_queued: bool = false
var touch_punch_held: bool = false
var touch_punch_queued: bool = false
var touch_kick_held: bool = false
var touch_kick_queued: bool = false
var touch_dash_queued: bool = false
var touch_mouse_suppressed: bool = false

func _ready() -> void:
	add_to_group("player")
	double_jump_enabled = GameState.double_jump_enabled
	_double_jump_available = false
	hp = max_hp
	collision_layer = 2
	collision_mask = 1 | 4
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 52)
	shape.shape = rect
	add_child(shape)
	_visual = Polygon2D.new()
	_visual.polygon = PackedVector2Array([
		Vector2(-11, 26), Vector2(11, 26), Vector2(9, 6), Vector2(14, -10),
		Vector2(6, -26), Vector2(-6, -26), Vector2(-14, -10), Vector2(-9, 6)])
	_visual.color = Color(0.15, 0.9, 1.0)
	add_child(_visual)
	var outline := Line2D.new()
	var outline_points := _visual.polygon
	outline_points.append(outline_points[0])
	outline.points = outline_points
	outline.width = 2.0
	outline.default_color = Color(0.04, 0.25, 0.38, 0.9)
	_visual.add_child(outline)
	var visor := Polygon2D.new()
	visor.polygon = PackedVector2Array([Vector2(2, -18), Vector2(10, -14), Vector2(8, -7), Vector2(1, -10)])
	visor.color = Color(0.85, 1.0, 1.0, 0.82)
	_visual.add_child(visor)
	# Fist / sword hitbox in front of the soldier.
	_hitbox = Area2D.new()
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = 4
	var hshape := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(52, 40)
	hshape.shape = hrect
	_hitbox.add_child(hshape)
	_hitbox.position = Vector2(34, 0)
	add_child(_hitbox)
	if weapon == "sword":
		_sword_pivot = Node2D.new()
		_sword_pivot.position = Vector2(8, -6)
		add_child(_sword_pivot)
		_sword_visual = Polygon2D.new()
		_sword_visual.polygon = PackedVector2Array([Vector2(0, -4), Vector2(40, -2), Vector2(43, 0), Vector2(40, 2), Vector2(0, 4)])
		_sword_visual.color = Color(0.85, 0.95, 1.0)
		_sword_pivot.add_child(_sword_visual)
		var guard := Line2D.new()
		guard.points = PackedVector2Array([Vector2(2, -8), Vector2(2, 8)])
		guard.width = 3.0
		guard.default_color = Color(1.0, 0.72, 0.3)
		_sword_pivot.add_child(guard)
		_attack_arc = Line2D.new()
		_attack_arc.width = 5.0
		_attack_arc.antialiased = true
		_attack_arc.default_color = Color(0.75, 0.95, 1.0, 0.8)
		_attack_arc.visible = false
		add_child(_attack_arc)
	else:
		_fist_visual = Polygon2D.new()
		_fist_visual.polygon = PackedVector2Array([
			Vector2(-8, -7), Vector2(5, -7), Vector2(12, -3),
			Vector2(12, 3), Vector2(5, 7), Vector2(-8, 7)
		])
		_fist_visual.color = Color(0.75, 1.0, 1.0)
		_fist_visual.visible = false
		add_child(_fist_visual)
		_kick_visual = Line2D.new()
		_kick_visual.width = 8.0
		_kick_visual.antialiased = true
		_kick_visual.default_color = Color(0.25, 0.9, 1.0)
		_kick_visual.visible = false
		add_child(_kick_visual)
		_kick_foot = Polygon2D.new()
		_kick_foot.polygon = PackedVector2Array([
			Vector2(-5, -4), Vector2(7, -4), Vector2(11, 0),
			Vector2(7, 4), Vector2(-5, 4)
		])
		_kick_foot.color = Color(0.75, 1.0, 1.0)
		_kick_foot.visible = false
		add_child(_kick_foot)

func set_touch_move(value: Vector2) -> void:
	touch_move = value.limit_length(1.0)

func touch_action_pressed(action: String) -> void:
	match action:
		"jump":
			touch_jump_queued = true
		"punch":
			touch_punch_held = true
			touch_punch_queued = true
		"kick":
			touch_kick_held = true
			touch_kick_queued = true
		"dash":
			touch_dash_queued = true

func touch_action_released(action: String) -> void:
	match action:
		"punch":
			touch_punch_held = false
		"kick":
			touch_kick_held = false

func set_touch_mouse_suppressed(value: bool) -> void:
	touch_mouse_suppressed = value

func clear_touch_input() -> void:
	touch_move = Vector2.ZERO
	touch_jump_queued = false
	touch_punch_held = false
	touch_punch_queued = false
	touch_kick_held = false
	touch_kick_queued = false
	touch_dash_queued = false
	touch_mouse_suppressed = false

func _physics_process(delta: float) -> void:
	_invuln = maxf(0.0, _invuln - delta)
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_attack_anim_time = maxf(0.0, _attack_anim_time - delta)
	_coyote_time = maxf(0.0, _coyote_time - delta)
	_jump_buffer = maxf(0.0, _jump_buffer - delta)
	if _visual:
		_visual.modulate = Color(1, 1, 1, 0.45) if _invuln > 0.0 else Color.WHITE
	var input_x: float = clampf(Input.get_axis("move_left", "move_right") + touch_move.x + InputManager.move_vector().x, -1.0, 1.0)
	if _dash_time > 0.0:
		_dash_time -= delta
		velocity.x = _facing * 620.0
	else:
		velocity.x = input_x * run_speed
		if input_x != 0.0:
			_facing = signf(input_x)
	var jump_pressed: bool = Input.is_action_just_pressed("jump") or touch_jump_queued
	if jump_pressed:
		_jump_buffer = JUMP_BUFFER_TIME
	touch_jump_queued = false
	var on_floor: bool = is_on_floor()
	if on_floor:
		_coyote_time = COYOTE_TIME
		# Landing restores the optional second jump.
		_double_jump_available = double_jump_enabled
	if not on_floor:
		velocity.y += gravity * delta
	# Buffer a tap for a few frames and allow a short coyote window after
	# leaving a ledge. This makes keyboard, gamepad, and touch jumps feel same.
	if _jump_buffer > 0.0:
		if on_floor or _coyote_time > 0.0:
			velocity.y = jump_velocity
			_jump_buffer = 0.0
			_coyote_time = 0.0
			_double_jump_available = double_jump_enabled
		elif _double_jump_available:
			# A stronger second impulse makes the higher platforms reachable
			# even when the player double-jumps early in the arc.
			velocity.y = double_jump_velocity
			_jump_buffer = 0.0
			_double_jump_available = false
	var dash_pressed: bool = Input.is_action_just_pressed("dash") or touch_dash_queued
	touch_dash_queued = false
	if weapon == "sword" and dash_pressed and _dash_cd <= 0.0:
		_dash_time = 0.16
		_dash_cd = 0.7
	var punch_pressed: bool = Input.is_action_pressed("punch") or touch_punch_queued or touch_punch_held
	var kick_pressed: bool = Input.is_action_pressed("kick") or touch_kick_queued or touch_kick_held
	touch_punch_queued = false
	touch_kick_queued = false
	if punch_pressed and _attack_cd <= 0.0:
		_attack(1, 0.22)
	if kick_pressed and _attack_cd <= 0.0:
		_attack(2 if weapon == "fists" else 3, 0.34)
	_hitbox.position.x = 34.0 * _facing
	if _visual:
		_visual.scale.x = _facing
	_update_attack_visuals()
	move_and_slide()

func _update_attack_visuals() -> void:
	var active := _attack_anim_time > 0.0
	var progress := 0.0
	if active and _attack_anim_duration > 0.0:
		progress = clampf(1.0 - _attack_anim_time / _attack_anim_duration, 0.0, 1.0)
	var fade := clampf(1.0 - progress * 0.65, 0.25, 1.0)
	if _sword_pivot:
		_sword_pivot.position = Vector2(8.0 * _facing, -6.0)
		var swing := -0.18
		if active:
			var eased := progress * progress * (3.0 - 2.0 * progress)
			swing = lerpf(-1.25, 1.05, eased)
			_attack_arc.visible = true
			_attack_arc.modulate = Color(1, 1, 1, fade)
			_attack_arc.default_color = Color(1.0, 0.72, 0.35, 0.85) if _attack_kind == "heavy" else Color(0.75, 0.95, 1.0, 0.85)
			_update_sword_arc(swing)
		else:
			_attack_arc.visible = false
		var base_angle := 0.0 if _facing > 0.0 else PI
		_sword_pivot.rotation = base_angle + _facing * swing
	if _fist_visual:
		var show_fist := active and _attack_kind == "light"
		_fist_visual.visible = show_fist
		if show_fist:
			var reach := 22.0 + 34.0 * sin(progress * PI * 0.5)
			_fist_visual.position = Vector2(_facing * reach, -4.0)
			_fist_visual.scale.x = _facing
			_fist_visual.modulate = Color(1, 1, 1, fade)
	if _kick_visual:
		var show_kick := active and _attack_kind == "kick"
		_kick_visual.visible = show_kick
		_kick_foot.visible = show_kick
		if show_kick:
			var arc := sin(progress * PI)
			var foot := Vector2(_facing * (24.0 + 38.0 * arc), 14.0 - 24.0 * arc)
			_kick_visual.points = PackedVector2Array([Vector2(0, 14), foot])
			_kick_visual.modulate = Color(1, 1, 1, fade)
			_kick_foot.position = foot
			_kick_foot.scale.x = _facing
			_kick_foot.modulate = Color(1, 1, 1, fade)

func _update_sword_arc(current_swing: float) -> void:
	var points := PackedVector2Array()
	var center := Vector2(8.0 * _facing, -6.0)
	var base_angle := 0.0 if _facing > 0.0 else PI
	for i in range(13):
		var t := float(i) / 12.0
		var angle := lerpf(-1.25, current_swing, t)
		var world_angle := base_angle + _facing * angle
		points.append(center + Vector2(cos(world_angle), sin(world_angle)) * 46.0)
	_attack_arc.points = points

func _attack(damage: int, cooldown: float) -> void:
	_attack_cd = cooldown
	_attack_anim_duration = maxf(cooldown, 0.01)
	_attack_anim_time = _attack_anim_duration
	if weapon == "fists" and damage == 2:
		_attack_kind = "kick"
	elif weapon == "sword" and damage >= 3:
		_attack_kind = "heavy"
	else:
		_attack_kind = "light"
	for area in _hitbox.get_overlapping_areas():
		if area.has_method("take_damage"):
			area.take_damage(damage, Vector2(_facing, 0))
	for body in _hitbox.get_overlapping_bodies():
		if body.has_method("take_damage"):
			body.take_damage(damage, Vector2(_facing, 0))
	# Small lunge so hits feel connected.
	velocity.x += _facing * 60.0

func take_damage(amount: int, from_dir: Vector2 = Vector2.ZERO) -> void:
	if _invuln > 0.0:
		return
	hp -= amount
	_invuln = 0.8
	if get_parent() and get_parent().has_method("spawn_hit_effect"):
		get_parent().spawn_hit_effect(global_position, Color(1.0, 0.25, 0.4), 1.0)
	velocity.x += from_dir.x * 180.0
	velocity.y = -180.0
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()
