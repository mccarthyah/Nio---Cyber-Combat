extends RefCounted
## Procedural top-down tank artwork shared by the player and enemy tanks.
## Forward is +X; tracks run along the hull sides and the turret rotates separately.

static func make_hull(tint: Color) -> Polygon2D:
	var hull := Polygon2D.new()
	hull.polygon = PackedVector2Array([
		Vector2(-30, -17), Vector2(23, -17), Vector2(32, -10),
		Vector2(32, 10), Vector2(23, 17), Vector2(-30, 17),
		Vector2(-36, 10), Vector2(-36, -10)
	])
	hull.color = tint
	_add_track(hull, -1.0)
	_add_track(hull, 1.0)
	var armor := Polygon2D.new()
	armor.polygon = PackedVector2Array([
		Vector2(-25, -12), Vector2(19, -12), Vector2(27, -7),
		Vector2(27, 7), Vector2(19, 12), Vector2(-25, 12),
		Vector2(-30, 7), Vector2(-30, -7)
	])
	armor.color = tint.lightened(0.16)
	hull.add_child(armor)
	var front := Line2D.new()
	front.points = PackedVector2Array([Vector2(28, -9), Vector2(28, 9)])
	front.width = 2.0
	front.default_color = tint.lightened(0.48)
	hull.add_child(front)
	var rear := Line2D.new()
	rear.points = PackedVector2Array([Vector2(-29, -8), Vector2(-29, 8)])
	rear.width = 2.0
	rear.default_color = tint.darkened(0.35)
	hull.add_child(rear)
	return hull

static func make_turret(tint: Color) -> Node2D:
	var turret := Node2D.new()
	# A broad angular armored housing replaces the old locking/round reticle look.
	var housing := Polygon2D.new()
	housing.polygon = PackedVector2Array([
		Vector2(-16, -10), Vector2(-6, -18), Vector2(14, -18),
		Vector2(23, -10), Vector2(23, 10), Vector2(14, 18),
		Vector2(-6, 18), Vector2(-16, 10)
	])
	housing.color = tint.darkened(0.28)
	turret.add_child(housing)
	var armor := Polygon2D.new()
	armor.polygon = PackedVector2Array([
		Vector2(-10, -10), Vector2(-3, -13), Vector2(13, -13),
		Vector2(18, -8), Vector2(18, 8), Vector2(13, 13),
		Vector2(-3, 13), Vector2(-10, 10)
	])
	armor.color = tint.lightened(0.12)
	turret.add_child(armor)
	var sight := Polygon2D.new()
	sight.polygon = PackedVector2Array([
		Vector2(-8, -5), Vector2(9, -5), Vector2(9, 5), Vector2(-8, 5)
	])
	sight.color = tint.lightened(0.45)
	turret.add_child(sight)
	# Two separate cannons make the armored tank silhouette unmistakable.
	for side in [-1.0, 1.0]:
		var cannon := Polygon2D.new()
		cannon.polygon = PackedVector2Array([
			Vector2(12, 7.0 * side - 3.5), Vector2(45, 7.0 * side - 3.0),
			Vector2(45, 7.0 * side + 3.0), Vector2(12, 7.0 * side + 3.5)
		])
		cannon.color = Color(0.16, 0.20, 0.23)
		turret.add_child(cannon)
		var muzzle := Polygon2D.new()
		muzzle.polygon = PackedVector2Array([
			Vector2(43, 7.0 * side - 5), Vector2(48, 7.0 * side - 5),
			Vector2(48, 7.0 * side + 5), Vector2(43, 7.0 * side + 5)
		])
		muzzle.color = tint.darkened(0.45)
		turret.add_child(muzzle)
	return turret

static func _add_track(hull: Polygon2D, side: float) -> void:
	var track := Polygon2D.new()
	var points := PackedVector2Array([
		Vector2(-34, 17), Vector2(-38, 22), Vector2(-34, 27),
		Vector2(30, 27), Vector2(36, 22), Vector2(30, 17)
	])
	var track_points := PackedVector2Array()
	for point in points:
		track_points.append(Vector2(point.x, point.y * side))
	track.polygon = track_points
	track.color = Color(0.07, 0.09, 0.11)
	hull.add_child(track)
	for x in [-24.0, -8.0, 8.0, 24.0]:
		var wheel := Polygon2D.new()
		wheel.polygon = _circle_points(Vector2(x, 22.0 * side), 4.5, 8)
		wheel.color = Color(0.34, 0.39, 0.40)
		hull.add_child(wheel)
	var tread := Line2D.new()
	tread.points = PackedVector2Array([Vector2(-29, 22.0 * side), Vector2(29, 22.0 * side)])
	tread.width = 1.0
	tread.default_color = Color(0.48, 0.52, 0.50, 0.65)
	hull.add_child(tread)

static func _circle_points(center: Vector2, radius: float, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points
