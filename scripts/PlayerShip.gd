extends CharacterBody2D
## Stage 5: space battle. WASD / arrows thrust, mouse aims, LMB fires,
## L / Shift boosts. No gravity, no walls except the arena bounds.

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

func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	collision_layer = 2
	collision_mask = 4
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(40, 28)
	shape.shape = rect
	add_child(shape)
	_visual = Polygon2D.new()
	_visual.polygon = PackedVector2Array([Vector2(24, 0), Vector2(-16, -16), Vector2(-10, 0), Vector2(-16, 16)])
	_visual.color = Color(0.3, 0.8, 1.0)
	add_child(_visual)
	_bullet_scene = load("res://scenes/Bullet.tscn") as PackedScene
	hp_changed.emit(hp, max_hp)

func _physics_process(delta: float) -> void:
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)
	var input_vec := Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("move_up", "move_down"))
	if input_vec != Vector2.ZERO:
		velocity += input_vec.normalized() * thrust * delta
	velocity = velocity.limit_length(max_speed)
	var aim: Vector2 = get_global_mouse_position() - global_position
	if aim.length() > 4.0:
		_visual.rotation = aim.angle()
		if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
			_fire_cd = 0.14
			_fire(aim.normalized())
	move_and_slide()
	global_position.x = clampf(global_position.x, 40.0, 1112.0)
	global_position.y = clampf(global_position.y, 40.0, 608.0)
	if _visual:
		_visual.modulate = Color(1, 1, 1, 0.5) if _invuln > 0.0 else Color.WHITE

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
	hp_changed.emit(hp, max_hp)
	if hp <= 0:
		died.emit()
