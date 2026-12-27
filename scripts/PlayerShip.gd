extends CharacterBody2D
## Stage 5: space battle. WASD / arrows thrust, mouse aims, LMB fires,
## L / Shift boosts. TouchControls supplies thrust, aim+fire and boost.
## No gravity, no walls except the arena bounds.

signal hp_changed(hp: int, max_hp: int)
signal died

@export var max_hp: int = 12
@export var thrust: float = 420.0
@export var max_speed: float = 340.0

var hp: int = 12
var _fire_cd: float = 0.0
var _invuln: float = 0.0
var _visual: Polygon2D
var _bullet_scene: PackedScene

var touch_move := Vector2.ZERO
var touch_aim := Vector2.RIGHT
var touch_aim_active: bool = false
var touch_fire: bool = false
var touch_boost: bool = false
var touch_mouse_suppressed: bool = false
var _touch_aim_dir := Vector2.RIGHT

func _ready() -> void:
	add_to_group("player")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	collision_layer = 2
	# Space combat uses proximity damage; disabling body collision prevents
	# enemies from pinning the ship against an arena boundary.
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 28)
	shape.shape = rect
	add_child(shape)
	_visual = Polygon2D.new()
	_visual.polygon = PackedVector2Array([Vector2(24, 0), Vector2(-16, -16), Vector2(-10, 0), Vector2(-16, 16)])
	_visual.color = Color(0.3, 0.8, 1.0)
	add_child(_visual)
	var engine := Polygon2D.new()
	engine.polygon = PackedVector2Array([Vector2(-14, -6), Vector2(-32, 0), Vector2(-14, 6)])
	engine.color = Color(0.25, 0.9, 1.0, 0.72)
	_visual.add_child(engine)
	var cockpit := Polygon2D.new()
	cockpit.polygon = PackedVector2Array([Vector2(8, -5), Vector2(17, 0), Vector2(8, 5)])
	cockpit.color = Color(0.85, 1.0, 1.0, 0.8)
	_visual.add_child(cockpit)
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
	if action == "boost" or action == "dash":
		touch_boost = true

func touch_action_released(action: String) -> void:
	if action == "boost" or action == "dash":
		touch_boost = false

func set_touch_mouse_suppressed(value: bool) -> void:
	touch_mouse_suppressed = value

func clear_touch_input() -> void:
	touch_move = Vector2.ZERO
	touch_aim = Vector2.RIGHT
	touch_aim_active = false
	touch_fire = false
	touch_boost = false
	touch_mouse_suppressed = false
	_touch_aim_dir = Vector2.RIGHT

func _physics_process(delta: float) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)
	var input_vec := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down")) + touch_move + InputManager.move_vector()
	input_vec = input_vec.limit_length(1.0)
	var boosting: bool = Input.is_action_pressed("dash") or touch_boost or InputManager.boost_pressed()
	if input_vec != Vector2.ZERO:
		velocity += input_vec.normalized() * thrust * (1.7 if boosting else 1.0) * delta
	velocity = velocity.limit_length(max_speed * (1.35 if boosting else 1.0))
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
	global_position.x = clampf(global_position.x, 40.0, 1112.0)
	global_position.y = clampf(global_position.y, 40.0, 608.0)
	if _visual:
		_visual.modulate = Color(1, 1, 1, 0.5) if _invuln > 0.0 else Color.WHITE

func _aim_and_fire(direction: Vector2, firing: bool) -> void:
	_visual.rotation = direction.angle()
	if firing and _fire_cd <= 0.0:
		_fire_cd = 0.14
		_fire(direction)

func _fire(dir: Vector2) -> void:
	if _bullet_scene == null:
		return
	for spread in [-0.06, 0.06]:
		var b = _bullet_scene.instantiate()
		get_parent().add_child(b)
		b.global_position = global_position + dir.rotated(spread) * 26.0
		if b.has_method("launch"):
			b.launch(dir.rotated(spread), 620.0, 1, true)

func take_damage(amount: int, _from_dir: Vector2 = Vector2.ZERO) -> void:
	if _invuln > 0.0:
		return
	hp -= amount
	_invuln = 0.4
	if get_parent() and get_parent().has_method("spawn_hit_effect"):
		get_parent().spawn_hit_effect(global_position, Color(1.0, 0.3, 0.4), 1.0)
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()
