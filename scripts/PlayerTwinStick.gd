extends CharacterBody2D
## Stage 3 (operative) and Stage 4 (tank) share this top-down twin-stick controller.
## WASD / arrows move in 2D, mouse aims, LMB (or J) fires, L / Shift dashes.
## TouchControls supplies an analog move stick and an aim+fire stick.
## The internal `vehicle` value "mech" selects the overhead human operative.

const TANK_ART := preload("res://scripts/TankArt.gd")
const OVERHEAD_ACTOR_SCRIPT := preload("res://scripts/OverheadActor.gd")

signal hp_changed(hp: int, max_hp: int)
signal died

@export var vehicle: String = "mech"
@export var max_hp: int = 10
@export var move_speed: float = 240.0
@export var fire_interval: float = 0.16
@export var bullet_speed: float = 560.0
@export var bullet_damage: int = 1

var hp: int = 10
var _fire_cd: float = 0.0
var _dash_cd: float = 0.0
var _dash_time: float = 0.0
var _invuln: float = 0.0
var _body: Polygon2D
var _turret: Node2D
var _bullet_scene: PackedScene

var touch_move := Vector2.ZERO
var touch_aim := Vector2.RIGHT
var touch_aim_active: bool = false
var touch_fire: bool = false
var touch_dash_queued: bool = false
var touch_mouse_suppressed: bool = false
var _touch_aim_dir := Vector2.RIGHT

func _ready() -> void:
	add_to_group("player")
	# Top-down movement uses floating physics, never grounded platform logic.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	if vehicle == "tank":
		max_hp = 18
		hp = max_hp
		move_speed = 150.0
		fire_interval = 0.55
		bullet_speed = 480.0
		bullet_damage = 3
	collision_layer = 2
	collision_mask = 1 | 4
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(44, 36) if vehicle == "mech" else Vector2(64, 48)
	shape.shape = rect
	add_child(shape)
	if vehicle == "mech":
		var operative = OVERHEAD_ACTOR_SCRIPT.new()
		operative.tint = Color(0.16, 0.72, 0.62)
		operative.accent = Color(0.72, 1.0, 0.88)
		operative.armed = true
		_body = operative
	else:
		_body = TANK_ART.make_hull(Color(0.30, 0.52, 0.34))
	add_child(_body)
	var outline := Line2D.new()
	var outline_points := _body.polygon
	outline_points.append(outline_points[0])
	outline.points = outline_points
	outline.width = 2.0
	outline.default_color = Color(0.75, 1.0, 0.85, 0.72) if vehicle == "mech" else Color(0.9, 0.85, 0.55, 0.72)
	_body.add_child(outline)
	if vehicle == "tank":
		_turret = TANK_ART.make_turret(Color(0.48, 0.68, 0.43))
	else:
		_turret = _body.call("get_weapon_pivot") as Node2D
	if vehicle == "tank":
		add_child(_turret)
	_bullet_scene = load("res://scenes/Bullet.tscn") as PackedScene
	hp_changed.emit(hp, max_hp)

func set_touch_move(value: Vector2) -> void:
	touch_move = value.limit_length(1.0)

func set_touch_aim(direction: Vector2, active: bool, firing: bool) -> void:
	touch_aim = direction
	touch_aim_active = active
	touch_fire = firing
	if direction.length() > 0.01:
		_touch_aim_dir = direction.normalized()

func touch_action_pressed(action: String) -> void:
	if action == "dash":
		touch_dash_queued = true

func touch_action_released(_action: String) -> void:
	pass

func set_touch_mouse_suppressed(value: bool) -> void:
	touch_mouse_suppressed = value

func clear_touch_input() -> void:
	touch_move = Vector2.ZERO
	touch_aim = Vector2.RIGHT
	touch_aim_active = false
	touch_fire = false
	touch_dash_queued = false
	touch_mouse_suppressed = false
	_touch_aim_dir = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)
	var move_vec := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down")) + touch_move + InputManager.move_vector()
	move_vec = move_vec.limit_length(1.0)
	if vehicle == "mech" and _body.has_method("set_move_direction"):
		_body.call("set_move_direction", move_vec)
	if _dash_time > 0.0:
		_dash_time -= delta
		velocity = move_vec.normalized() * move_speed * 2.6 if move_vec != Vector2.ZERO else velocity
	else:
		velocity = move_vec * move_speed
	var dash_pressed: bool = Input.is_action_just_pressed("dash") or touch_dash_queued
	touch_dash_queued = false
	if dash_pressed and _dash_cd <= 0.0 and move_vec != Vector2.ZERO:
		_dash_time = 0.15
		_dash_cd = 0.8
	var gamepad_aim := InputManager.aim_vector()
	if touch_aim_active:
		_aim_and_fire(_touch_aim_dir, touch_fire)
	elif gamepad_aim.length() > 0.01:
		_aim_and_fire(gamepad_aim.normalized(), InputManager.fire_pressed())
	elif not touch_mouse_suppressed:
		var mouse_aim: Vector2 = get_global_mouse_position() - global_position
		if mouse_aim.length() > 4.0:
			_aim_and_fire(mouse_aim.normalized(), Input.is_action_pressed("shoot") or InputManager.fire_pressed())
	move_and_slide()
	if _body:
		_body.modulate = Color(1, 1, 1, 0.5) if _invuln > 0.0 else Color.WHITE

func _aim_and_fire(direction: Vector2, firing: bool) -> void:
	if vehicle == "mech" and _body.has_method("set_aim_direction"):
		_body.call("set_aim_direction", direction)
	else:
		_turret.rotation = direction.angle()
	if firing and _fire_cd <= 0.0:
		_fire_cd = fire_interval
		_fire(direction)

func _fire(dir: Vector2) -> void:
	if _bullet_scene == null:
		return
	var b = _bullet_scene.instantiate()
	get_parent().add_child(b)
	var muzzle_distance: float = 48.0 if vehicle == "tank" else 30.0
	b.global_position = global_position + dir * muzzle_distance
	if b.has_method("launch"):
		b.launch(dir, bullet_speed, bullet_damage, true)

func take_damage(amount: int, _from_dir: Vector2 = Vector2.ZERO) -> void:
	if _invuln > 0.0:
		return
	hp -= amount
	_invuln = 0.35
	if get_parent() and get_parent().has_method("spawn_hit_effect"):
		get_parent().spawn_hit_effect(global_position, Color(1.0, 0.3, 0.4), 1.0)
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()
