extends Polygon2D
## Overhead human operative artwork. The root faces movement; the weapon pivot
## independently faces the aim direction. Limbs animate while the actor moves.

var tint := Color(0.2, 0.8, 0.65)
var accent := Color(0.75, 1.0, 0.9)
var armed := true
var moving := false
var weapon_pivot: Node2D

var _walk_phase: float = 0.0
var _left_leg: Line2D
var _right_leg: Line2D
var _left_foot: Polygon2D
var _right_foot: Polygon2D

func _ready() -> void:
	polygon = PackedVector2Array([
		Vector2(11, 0), Vector2(7, -7), Vector2(-2, -11), Vector2(-11, -8),
		Vector2(-14, 0), Vector2(-11, 8), Vector2(-2, 11), Vector2(7, 7)
	])
	color = tint
	var outline_points := polygon
	outline_points.append(outline_points[0])
	var outline := Line2D.new()
	outline.points = outline_points
	outline.width = 1.5
	outline.default_color = accent.darkened(0.45)
	add_child(outline)
	_build_legs()
	_build_head()
	_build_arms_and_weapon()
	set_process(true)

func _build_legs() -> void:
	_left_leg = _make_limb(5.0, tint.darkened(0.35))
	_right_leg = _make_limb(5.0, tint.darkened(0.35))
	_left_foot = _make_foot(tint.darkened(0.5))
	_right_foot = _make_foot(tint.darkened(0.5))
	_left_leg.points = PackedVector2Array([Vector2(-8, -5), Vector2(-18, -7)])
	_right_leg.points = PackedVector2Array([Vector2(-8, 5), Vector2(-18, 7)])
	_left_foot.position = Vector2(-18, -7)
	_right_foot.position = Vector2(-18, 7)
	for part in [_left_leg, _right_leg, _left_foot, _right_foot]:
		part.show_behind_parent = true
		add_child(part)

func _build_head() -> void:
	var head := Polygon2D.new()
	head.polygon = _circle_points(Vector2(10, 0), 6.5, 12)
	head.color = accent
	add_child(head)
	var visor := Line2D.new()
	visor.points = PackedVector2Array([Vector2(13, -4), Vector2(16, 0), Vector2(13, 4)])
	visor.width = 2.0
	visor.default_color = Color(0.04, 0.16, 0.22)
	add_child(visor)
	var backpack := Polygon2D.new()
	backpack.polygon = PackedVector2Array([
		Vector2(-13, -6), Vector2(-7, -6), Vector2(-7, 6), Vector2(-13, 6)
	])
	backpack.color = tint.darkened(0.25)
	backpack.show_behind_parent = true
	add_child(backpack)

func _build_arms_and_weapon() -> void:
	weapon_pivot = Node2D.new()
	weapon_pivot.position = Vector2(8, 0)
	add_child(weapon_pivot)
	for side in [-1.0, 1.0]:
		var arm := Line2D.new()
		arm.points = PackedVector2Array([Vector2(-10, side * 8), Vector2(2, side * 4)])
		arm.width = 4.0
		arm.antialiased = true
		arm.default_color = tint.lightened(0.12)
		weapon_pivot.add_child(arm)
		var hand := Polygon2D.new()
		hand.polygon = _circle_points(Vector2(3, side * 4), 2.8, 8)
		hand.color = accent
		weapon_pivot.add_child(hand)
	if armed:
		var gun := Polygon2D.new()
		gun.polygon = PackedVector2Array([
			Vector2(0, -3), Vector2(22, -2), Vector2(22, 2), Vector2(0, 3)
		])
		gun.color = Color(0.12, 0.18, 0.22)
		weapon_pivot.add_child(gun)
		var sight := Line2D.new()
		sight.points = PackedVector2Array([Vector2(7, 0), Vector2(18, 0)])
		sight.width = 1.5
		sight.default_color = accent.lightened(0.25)
		weapon_pivot.add_child(sight)

func _process(delta: float) -> void:
	_walk_phase += delta * (11.0 if moving else 2.0)
	var stride := sin(_walk_phase) * 5.0 if moving else 0.0
	var left_foot := Vector2(-18.0 + stride, -7.0)
	var right_foot := Vector2(-18.0 - stride, 7.0)
	_left_leg.points = PackedVector2Array([Vector2(-8, -5), left_foot])
	_right_leg.points = PackedVector2Array([Vector2(-8, 5), right_foot])
	_left_foot.position = left_foot
	_right_foot.position = right_foot

func set_move_direction(direction: Vector2) -> void:
	moving = direction.length() > 0.05
	if moving:
		rotation = lerp_angle(rotation, direction.angle(), 0.35)

func set_aim_direction(direction: Vector2) -> void:
	if weapon_pivot and direction.length() > 0.001:
		weapon_pivot.rotation = direction.angle() - rotation

func get_weapon_pivot() -> Node2D:
	return weapon_pivot

func _make_limb(width: float, limb_color: Color) -> Line2D:
	var limb := Line2D.new()
	limb.width = width
	limb.antialiased = true
	limb.default_color = limb_color
	return limb

func _make_foot(foot_color: Color) -> Polygon2D:
	var foot := Polygon2D.new()
	foot.polygon = _circle_points(Vector2.ZERO, 3.5, 8)
	foot.color = foot_color
	return foot

func _circle_points(center: Vector2, radius: float, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
