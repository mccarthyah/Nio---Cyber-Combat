extends CharacterBody2D
## Stage 1 (fists: punch + kick) and Stage 2 (sword: slash + dash) share
## this controller. Set `weapon` to "fists" or "sword" from the stage scene.
## J = punch / sword slash, K = kick (fists) or heavy slash (sword),
## L / Shift = dash (sword stage). Press jump again in midair for the
## optional double jump (configured in the main menu). TouchControls feeds
## the touch_* fields; tapping JUMP again uses the same second jump.

const PLATFORM_ACTOR_SCRIPT := preload("res://scripts/PlatformActor.gd")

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
	_visual = PLATFORM_ACTOR_SCRIPT.new()
	_visual.tint = Color(0.08, 0.62, 0.72) if weapon == "fists" else Color(0.45, 0.25, 0.65)
	_visual.accent = Color(0.55, 1.0, 0.95) if weapon == "fists" else Color(1.0, 0.82, 0.48)
	_visual.weapon = weapon
	add_child(_visual)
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
	# PlatformActor owns the weapon, punch, sword and articulated kick poses.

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
	if _visual and _visual.has_method("set_facing"):
		_visual.call("set_facing", _facing)
	_update_attack_visuals()
	move_and_slide()
	if _visual and _visual.has_method("set_motion"):
		_visual.call("set_motion", velocity, is_on_floor())

func _update_attack_visuals() -> void:
	var active := _attack_anim_time > 0.0
	var progress := 0.0
	if active and _attack_anim_duration > 0.0:
		progress = clampf(1.0 - _attack_anim_time / _attack_anim_duration, 0.0, 1.0)
	if _visual and _visual.has_method("set_attack"):
		_visual.call("set_attack", _attack_kind if active else "none", progress)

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
