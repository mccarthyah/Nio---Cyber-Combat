extends CharacterBody2D
## One enemy script for every stage. `kind` selects behaviour + look:
## walker (platformer patrol), chaser (melee chase), shooter (keeps distance
## and fires), tank (slow, tough), ship (space, keeps range and strafes),
## asteroid (space, no AI, just drifts and spins).

const TANK_ART := preload("res://scripts/TankArt.gd")
const OVERHEAD_ACTOR_SCRIPT := preload("res://scripts/OverheadActor.gd")
const PLATFORM_ACTOR_SCRIPT := preload("res://scripts/PlatformActor.gd")

signal died(enemy, score_value: int)

@export var kind: String = "walker"
@export var max_hp: int = 3
@export var speed: float = 90.0
@export var score_value: int = 100
@export var contact_damage: int = 1
@export var top_down: bool = false

var hp: int = 3
var _flash: float = 0.0
var _shoot_cd: float = 0.0
var _dir: float = 1.0
var _home_x: float = 0.0
var _visual: Polygon2D
var _turret_visual: Node2D
var _bullet_scene: PackedScene

func _ready() -> void:
	add_to_group("enemies")
	if top_down or kind == "ship" or kind == "asteroid":
		motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hp = max_hp
	collision_layer = 4
	# Space enemies use proximity damage too; bullets still detect their layer.
	if kind == "ship" or kind == "asteroid":
		collision_mask = 1
	else:
		collision_mask = 1 | 2
	_home_x = global_position.x
	if kind == "tank":
		_shoot_cd = 1.0
	_bullet_scene = load("res://scenes/Bullet.tscn") as PackedScene
	_build_visual()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(36, 36) if kind != "tank" else Vector2(56, 44)
	if kind == "asteroid":
		rect.size = Vector2(44, 44)
	shape.shape = rect
	add_child(shape)

func _build_visual() -> void:
	if kind == "tank":
		_visual = TANK_ART.make_hull(Color(0.48, 0.25, 0.68))
		_turret_visual = TANK_ART.make_turret(Color(0.72, 0.38, 0.88))
		_visual.add_child(_turret_visual)
	elif top_down and (kind == "walker" or kind == "chaser" or kind == "shooter"):
		var operative = OVERHEAD_ACTOR_SCRIPT.new()
		if kind == "shooter":
			operative.tint = Color(1.0, 0.55, 0.18)
			operative.accent = Color(1.0, 0.85, 0.45)
		else:
			operative.tint = Color(1.0, 0.25, 0.45)
			operative.accent = Color(1.0, 0.70, 0.75)
		operative.armed = kind == "shooter"
		_visual = operative
	elif not top_down and (kind == "walker" or kind == "chaser" or kind == "shooter"):
		var platform_actor = PLATFORM_ACTOR_SCRIPT.new()
		if kind == "shooter":
			platform_actor.tint = Color(1.0, 0.48, 0.16)
			platform_actor.accent = Color(1.0, 0.85, 0.42)
		else:
			platform_actor.tint = Color(0.82, 0.16, 0.34)
			platform_actor.accent = Color(1.0, 0.62, 0.72)
		platform_actor.weapon = "sword" if kind == "chaser" else "fists"
		_visual = platform_actor
	else:
		_visual = Polygon2D.new()
		match kind:
			"walker", "chaser":
				_visual.polygon = PackedVector2Array([Vector2(-14, 18), Vector2(14, 18), Vector2(10, -8), Vector2(0, -20), Vector2(-10, -8)])
				_visual.color = Color(1.0, 0.25, 0.45)
			"shooter":
				_visual.polygon = PackedVector2Array([Vector2(-16, 14), Vector2(16, 14), Vector2(16, -14), Vector2(-16, -14)])
				_visual.color = Color(1.0, 0.65, 0.2)
			"ship":
				_visual.polygon = PackedVector2Array([Vector2(20, 0), Vector2(-14, -14), Vector2(-8, 0), Vector2(-14, 14)])
				_visual.color = Color(1.0, 0.4, 0.2)
			"asteroid":
				_visual.polygon = PackedVector2Array([Vector2(18, 4), Vector2(8, 20), Vector2(-14, 16), Vector2(-20, -6), Vector2(-4, -20), Vector2(14, -12)])
				_visual.color = Color(0.55, 0.5, 0.45)
			_:
				_visual.polygon = PackedVector2Array([Vector2(-14, 14), Vector2(14, 14), Vector2(14, -14), Vector2(-14, -14)])
				_visual.color = Color(1.0, 0.3, 0.3)
	add_child(_visual)
	if _visual.has_method("get_weapon_pivot"):
		_turret_visual = _visual.call("get_weapon_pivot") as Node2D

func _physics_process(delta: float) -> void:
	_flash = maxf(0.0, _flash - delta)
	if _visual:
		_visual.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
	var target = get_tree().get_first_node_in_group("player")
	if _turret_visual and target:
		var aim_direction: Vector2 = target.global_position - global_position
		if _visual.has_method("set_aim_direction"):
			_visual.call("set_aim_direction", aim_direction)
		else:
			_turret_visual.rotation = aim_direction.angle()
	if top_down:
		_top_down_physics(delta, target)
		if _visual.has_method("set_move_direction"):
			_visual.call("set_move_direction", velocity)
		move_and_slide()
		_apply_contact_damage(target, true)
		return
	if kind == "ship" or kind == "asteroid":
		_space_physics(delta, target)
		move_and_slide()
		_constrain_space_position()
		_apply_contact_damage(target, false)
		return
	match kind:
		"walker":
			velocity.x = _dir * speed
			velocity.y += 900.0 * delta
			if absf(global_position.x - _home_x) > 140.0:
				_dir = -_dir
			if is_on_wall():
				_dir = -_dir
		"chaser":
			if target:
				var d: float = signf(target.global_position.x - global_position.x)
				velocity.x = d * speed
			velocity.y += 900.0 * delta
		"shooter":
			if target:
				var dx: float = target.global_position.x - global_position.x
				velocity.x = signf(dx) * speed if absf(dx) > 220.0 else 0.0
				_shoot_cd -= delta
				if _shoot_cd <= 0.0 and absf(dx) < 520.0:
					_shoot_cd = 1.6
					_fire(target.global_position)
			velocity.y += 900.0 * delta
		"tank":
			if target:
				var offset: Vector2 = target.global_position - global_position
				var distance: float = offset.length()
				velocity.x = signf(offset.x) * speed if absf(offset.x) > 220.0 else 0.0
				_shoot_cd -= delta
				if _shoot_cd <= 0.0 and distance < 560.0 and distance > 1.0:
					_shoot_cd = 2.2
					_fire(target.global_position)
			velocity.y += 900.0 * delta
	move_and_slide()
	if _visual and _visual.has_method("set_motion"):
		if absf(velocity.x) > 1.0 and _visual.has_method("set_facing"):
			_visual.call("set_facing", signf(velocity.x))
		_visual.call("set_motion", velocity, is_on_floor())
	_apply_contact_damage(target, false)

func _space_physics(delta: float, target) -> void:
	if kind == "asteroid":
		if _visual:
			_visual.rotation += delta * 0.8
		return
	if target == null:
		velocity = Vector2.ZERO
		return
	var offset: Vector2 = target.global_position - global_position
	var distance := offset.length()
	var direction := offset.normalized() if distance > 0.001 else Vector2.ZERO
	# Keep ships at combat range instead of stacking them on the player.
	if distance > 280.0:
		velocity = direction * speed
	elif distance < 170.0 and distance > 0.001:
		velocity = -direction * speed
	elif distance > 0.001:
		velocity = Vector2(-direction.y, direction.x) * speed * 0.65 * _dir
	else:
		velocity = Vector2.ZERO
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or other.kind != "ship":
			continue
		var separation: Vector2 = global_position - other.global_position
		if separation.length() < 64.0 and separation.length() > 0.001:
			velocity += separation.normalized() * speed
	velocity = velocity.limit_length(speed * 1.4)
	if _visual and distance > 0.001:
		_visual.rotation = direction.angle()

func _constrain_space_position() -> void:
	if kind != "ship" and kind != "asteroid":
		return
	var margin: float = 30.0 if kind == "ship" else 28.0
	var minimum := Vector2(40.0 + margin, 40.0 + margin)
	var maximum := Vector2(1112.0 - margin, 608.0 - margin)
	if kind == "asteroid":
		if global_position.x < minimum.x or global_position.x > maximum.x:
			global_position.x = clampf(global_position.x, minimum.x, maximum.x)
			velocity.x = -velocity.x
		if global_position.y < minimum.y or global_position.y > maximum.y:
			global_position.y = clampf(global_position.y, minimum.y, maximum.y)
			velocity.y = -velocity.y
	else:
		global_position.x = clampf(global_position.x, minimum.x, maximum.x)
		global_position.y = clampf(global_position.y, minimum.y, maximum.y)

func _top_down_physics(delta: float, target) -> void:
	if target == null:
		velocity = Vector2.ZERO
		return
	var to_target: Vector2 = target.global_position - global_position
	var distance: float = to_target.length()
	var direction: Vector2 = to_target.normalized() if distance > 0.001 else Vector2.ZERO
	match kind:
		"chaser":
			# Full 2D pursuit; no gravity or platformer floor logic.
			velocity = direction * speed
		"tank":
			# Tanks keep a firing lane and launch heavy shells at the player.
			if distance > 300.0:
				velocity = direction * speed
			elif distance < 170.0 and distance > 0.001:
				velocity = -direction * speed * 0.65
			elif distance > 0.001:
				velocity = Vector2(-direction.y, direction.x) * speed * 0.25 * _dir
			else:
				velocity = Vector2.ZERO
			_shoot_cd -= delta
			if _shoot_cd <= 0.0 and distance < 560.0 and distance > 1.0:
				_shoot_cd = 2.2
				_fire(target.global_position)
		"shooter":
			# Maintain a combat range in any direction and fire in 2D.
			if distance > 260.0:
				velocity = direction * speed
			elif distance < 160.0 and distance > 0.001:
				velocity = -direction * speed
			else:
				velocity = Vector2.ZERO
			_shoot_cd -= delta
			if _shoot_cd <= 0.0 and distance < 520.0 and distance > 1.0:
				_shoot_cd = 1.6
				_fire(target.global_position)
		"walker":
			velocity = Vector2(_dir * speed, 0.0)
		_:
			velocity = Vector2.ZERO

func _apply_contact_damage(target, is_top_down: bool) -> void:
	if target and global_position.distance_to(target.global_position) < 44.0:
		if target.has_method("take_damage"):
			var direction := Vector2.RIGHT * signf(target.global_position.x - global_position.x)
			if is_top_down:
				direction = (target.global_position - global_position).normalized()
			target.take_damage(contact_damage, direction)

func _fire(at: Vector2) -> void:
	if _bullet_scene == null:
		return
	var direction: Vector2 = (at - global_position).normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	var b = _bullet_scene.instantiate()
	get_parent().add_child(b)
	var muzzle_distance: float = 48.0 if kind == "tank" else 24.0
	b.global_position = global_position + direction * muzzle_distance
	var shot_speed: float = 280.0 if kind == "tank" else 300.0
	var shot_damage: int = 2 if kind == "tank" else 1
	if b.has_method("launch"):
		b.launch(direction, shot_speed, shot_damage, false)

func take_damage(amount: int, _from_dir: Vector2 = Vector2.ZERO) -> void:
	if hp <= 0:
		return
	hp -= amount
	_flash = 0.12
	if get_parent() and get_parent().has_method("spawn_hit_effect"):
		get_parent().spawn_hit_effect(global_position, Color(1.0, 0.55, 0.35), 0.8)
	if hp <= 0:
		died.emit(self, score_value)
		queue_free()
