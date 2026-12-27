extends Polygon2D
## Side-view operative artwork for the platformer stages. Local forward is +X;
## the parent flips this node to face left or right. The layered armor, visor,
## joints and boots match the operative language used in the top-down stages.

var tint := Color(0.15, 0.75, 0.85)
var accent := Color(0.65, 1.0, 0.95)
var weapon := "fists"
var moving := false
var grounded := true

var _walk_phase: float = 0.0
var _attack_kind: String = "none"
var _attack_progress: float = 0.0

var _left_thigh: Line2D
var _left_shin: Line2D
var _left_knee: Polygon2D
var _left_boot: Polygon2D
var _right_thigh: Line2D
var _right_shin: Line2D
var _right_knee: Polygon2D
var _right_boot: Polygon2D

var _far_upper_arm: Line2D
var _far_forearm: Line2D
var _far_hand: Polygon2D
var _near_upper_arm: Line2D
var _near_forearm: Line2D
var _near_hand: Polygon2D

var _weapon_pivot: Node2D
var _attack_arc: Line2D
var _punch_visual: Polygon2D

func _ready() -> void:
	polygon = PackedVector2Array([
		Vector2(-10, 10), Vector2(10, 10), Vector2(13, -5),
		Vector2(9, -15), Vector2(-8, -15), Vector2(-13, -5)
	])
	color = tint
	_add_outline()
	_build_legs()
	_build_torso_details()
	_build_head()
	_build_arms()
	_build_weapon()
	set_process(true)
	_update_pose()

func set_facing(value: float) -> void:
	if absf(value) > 0.01:
		scale.x = signf(value)

func set_motion(velocity: Vector2, is_grounded: bool) -> void:
	moving = absf(velocity.x) > 5.0
	grounded = is_grounded
	_update_pose()

func set_attack(kind: String, progress_value: float) -> void:
	_attack_kind = kind
	_attack_progress = clampf(progress_value, 0.0, 1.0)
	_update_pose()

func _process(delta: float) -> void:
	_walk_phase += delta * (12.0 if moving else 2.0)
	_update_pose()

func _add_outline() -> void:
	var points := polygon
	points.append(points[0])
	_add_line(self, points, 1.5, accent.darkened(0.5))

func _build_legs() -> void:
	# Far leg is darker; near leg has a separate knee and boot for articulation.
	_left_thigh = _add_line(self, PackedVector2Array(), 6.0, tint.darkened(0.48), true)
	_left_shin = _add_line(self, PackedVector2Array(), 5.0, tint.darkened(0.30), true)
	_left_knee = _add_circle(self, Vector2.ZERO, 3.2, tint.darkened(0.35), 8, true)
	_left_boot = _add_poly(self, _boot_points(), tint.darkened(0.58), true)
	_right_thigh = _add_line(self, PackedVector2Array(), 7.0, tint.darkened(0.32), true)
	_right_shin = _add_line(self, PackedVector2Array(), 6.0, tint.darkened(0.18), true)
	_right_knee = _add_circle(self, Vector2.ZERO, 3.5, tint.lightened(0.08), 8, true)
	_right_boot = _add_poly(self, _boot_points(), tint.darkened(0.40), true)

func _build_torso_details() -> void:
	# Rear pack and shoulder armor give the silhouette the same layered feel as
	# the overhead operative, while remaining readable in side view.
	_add_poly(self, PackedVector2Array([
		Vector2(-15, -8), Vector2(-10, -10), Vector2(-8, 7), Vector2(-14, 9)
	]), tint.darkened(0.35), true)
	_add_poly(self, PackedVector2Array([
		Vector2(-8, -11), Vector2(7, -11), Vector2(10, -4),
		Vector2(7, 5), Vector2(-7, 5), Vector2(-10, -4)
	]), tint.lightened(0.18))
	_add_poly(self, PackedVector2Array([
		Vector2(-11, 6), Vector2(11, 6), Vector2(10, 10), Vector2(-10, 10)
	]), tint.darkened(0.48))
	_add_line(self, PackedVector2Array([Vector2(-5, -7), Vector2(6, -7)]), 2.0, accent.lightened(0.15))
	_add_circle(self, Vector2(-10, -8), 4.5, tint.darkened(0.22), 8)
	_add_circle(self, Vector2(10, -8), 4.5, tint.lightened(0.10), 8)

func _build_head() -> void:
	_add_circle(self, Vector2(1, -22), 7.5, accent)
	_add_poly(self, PackedVector2Array([
		Vector2(-6, -25), Vector2(-2, -30), Vector2(6, -29),
		Vector2(9, -25), Vector2(7, -19), Vector2(-5, -18)
	]), tint.darkened(0.18))
	# The visor is a narrow forward-facing strip, not a rectangular body.
	_add_line(self, PackedVector2Array([
		Vector2(6, -25), Vector2(12, -23), Vector2(7, -20)
	]), 2.2, Color(0.035, 0.12, 0.18))
	_add_line(self, PackedVector2Array([Vector2(-2, -29), Vector2(-5, -34)]), 1.5, accent.darkened(0.25))

func _build_arms() -> void:
	_far_upper_arm = _add_line(self, PackedVector2Array(), 5.0, tint.darkened(0.42), true)
	_far_forearm = _add_line(self, PackedVector2Array(), 4.0, tint.darkened(0.25), true)
	_far_hand = _add_circle(self, Vector2.ZERO, 3.2, tint.darkened(0.20), 8, true)
	_near_upper_arm = _add_line(self, PackedVector2Array(), 6.0, tint.lightened(0.05))
	_near_forearm = _add_line(self, PackedVector2Array(), 5.0, tint.lightened(0.16))
	_near_hand = _add_circle(self, Vector2.ZERO, 3.8, accent, 8)

func _build_weapon() -> void:
	if weapon == "sword":
		_weapon_pivot = Node2D.new()
		_weapon_pivot.position = Vector2(15, -5)
		add_child(_weapon_pivot)
		_add_poly(_weapon_pivot, PackedVector2Array([
			Vector2(0, -3), Vector2(34, -2), Vector2(42, 0),
			Vector2(34, 2), Vector2(0, 3)
		]), Color(0.82, 0.94, 1.0))
		_add_line(_weapon_pivot, PackedVector2Array([Vector2(2, -8), Vector2(2, 8)]), 3.0, Color(1.0, 0.72, 0.3))
		_add_line(_weapon_pivot, PackedVector2Array([Vector2(-8, 0), Vector2(1, 0)]), 4.0, tint.darkened(0.55))
		_attack_arc = _add_line(self, PackedVector2Array(), 4.0, Color(0.75, 0.95, 1.0, 0.8))
		_attack_arc.antialiased = true
		_attack_arc.visible = false
	else:
		# A blocky armored gauntlet reads as a fist during a punch.
		_punch_visual = _add_poly(self, PackedVector2Array([
			Vector2(-7, -6), Vector2(4, -6), Vector2(9, -3),
			Vector2(9, 3), Vector2(4, 6), Vector2(-7, 6),
			Vector2(-10, 3), Vector2(-10, -3)
		]), accent)
		_add_line(_punch_visual, PackedVector2Array([Vector2(-1, -4), Vector2(5, -4)]), 1.2, tint.darkened(0.45))
		_add_line(_punch_visual, PackedVector2Array([Vector2(-1, 0), Vector2(5, 0)]), 1.2, tint.darkened(0.45))
		_punch_visual.visible = false

func _update_pose() -> void:
	if _left_thigh == null:
		return
	_update_legs()
	_update_arms()
	_update_weapon()

func _update_legs() -> void:
	if _attack_kind == "kick":
		_pose_kick()
		return
	var left_hip := Vector2(-5, 8)
	var right_hip := Vector2(5, 8)
	var left_knee := Vector2(-8, 16)
	var right_knee := Vector2(8, 16)
	var left_foot := Vector2(-8, 25)
	var right_foot := Vector2(8, 25)
	if not grounded:
		left_knee = Vector2(-11, 14)
		left_foot = Vector2(-15, 20)
		right_knee = Vector2(10, 14)
		right_foot = Vector2(14, 21)
	elif moving:
		var left_swing := sin(_walk_phase) * 7.0
		var right_swing := sin(_walk_phase + PI) * 7.0
		var left_lift := maxf(0.0, cos(_walk_phase)) * 4.0
		var right_lift := maxf(0.0, cos(_walk_phase + PI)) * 4.0
		left_knee = Vector2(-6.0 + left_swing * 0.45, 16.0 - left_lift * 0.35)
		left_foot = Vector2(-7.0 + left_swing, 25.0 - left_lift)
		right_knee = Vector2(6.0 + right_swing * 0.45, 16.0 - right_lift * 0.35)
		right_foot = Vector2(7.0 + right_swing, 25.0 - right_lift)
	_set_leg(_left_thigh, _left_shin, _left_knee, _left_boot, left_hip, left_knee, left_foot, 0.0)
	_set_leg(_right_thigh, _right_shin, _right_knee, _right_boot, right_hip, right_knee, right_foot, 0.0)

func _pose_kick() -> void:
	# The support leg stays planted while the near leg folds at the knee and
	# extends forward. The boot is a separate, horizontal foot shape.
	var arc := sin(_attack_progress * PI)
	var support_hip := Vector2(-5, 8)
	var support_knee := Vector2(-8, 17)
	var support_foot := Vector2(-10, 25)
	_set_leg(_left_thigh, _left_shin, _left_knee, _left_boot, support_hip, support_knee, support_foot, 0.0)
	var kick_hip := Vector2(5, 8)
	var kick_foot := Vector2(5.0 + 48.0 * arc, 23.0 - 25.0 * arc)
	var knee_bend := Vector2(-4.0, 10.0) * (0.4 + 0.6 * arc)
	var kick_knee := kick_hip.lerp(kick_foot, 0.46) + knee_bend
	_set_leg(_right_thigh, _right_shin, _right_knee, _right_boot, kick_hip, kick_knee, kick_foot, -0.12 * arc)
	# A short motion streak behind the boot emphasizes the kick while the
	# articulated thigh, shin and boot keep the pose readable.
	if _attack_arc == null:
		_attack_arc = _add_line(self, PackedVector2Array(), 2.0, Color(0.65, 1.0, 1.0, 0.55))
		_attack_arc.antialiased = true
	_attack_arc.visible = arc > 0.15
	_attack_arc.default_color = Color(0.65, 1.0, 1.0, 0.55 * (1.0 - _attack_progress * 0.45))
	_attack_arc.points = PackedVector2Array([
		kick_foot + Vector2(-18, 5), kick_foot + Vector2(-9, 2), kick_foot + Vector2(-4, 0)
	])

func _set_leg(thigh: Line2D, shin: Line2D, knee_joint: Polygon2D, boot: Polygon2D, hip: Vector2, knee: Vector2, foot: Vector2, boot_rotation: float) -> void:
	thigh.points = PackedVector2Array([hip, knee])
	shin.points = PackedVector2Array([knee, foot])
	knee_joint.position = knee
	boot.position = foot
	boot.rotation = boot_rotation

func _update_arms() -> void:
	var far_shoulder := Vector2(-9, -8)
	var near_shoulder := Vector2(9, -8)
	var far_elbow := Vector2(-13, 1)
	var far_hand := Vector2(-9, 9)
	var near_elbow := Vector2(14, 0)
	var near_hand := Vector2(11, 8)
	if weapon == "sword":
		near_elbow = Vector2(15, -2)
		near_hand = Vector2(18, -5)
	if _attack_kind == "kick":
		far_elbow = Vector2(-14, -2)
		far_hand = Vector2(-18, 4)
		near_elbow = Vector2(12, -2)
		near_hand = Vector2(18, -6)
	elif _attack_kind == "light" and weapon == "fists":
		var reach := sin(_attack_progress * PI * 0.5)
		near_elbow = Vector2(13.0 + 8.0 * reach, -4)
		near_hand = Vector2(17.0 + 22.0 * reach, -4)
		far_hand = Vector2(-10, 6)
	_set_arm(_far_upper_arm, _far_forearm, _far_hand, far_shoulder, far_elbow, far_hand)
	_set_arm(_near_upper_arm, _near_forearm, _near_hand, near_shoulder, near_elbow, near_hand)

func _set_arm(upper: Line2D, forearm: Line2D, hand: Polygon2D, shoulder: Vector2, elbow: Vector2, hand_position: Vector2) -> void:
	upper.points = PackedVector2Array([shoulder, elbow])
	forearm.points = PackedVector2Array([elbow, hand_position])
	hand.position = hand_position

func _update_weapon() -> void:
	if _weapon_pivot:
		var swing := -0.18
		var show_arc := false
		if _attack_kind == "light" or _attack_kind == "heavy":
			var eased := _attack_progress * _attack_progress * (3.0 - 2.0 * _attack_progress)
			swing = lerpf(-1.25, 1.05 if _attack_kind == "heavy" else 0.75, eased)
			show_arc = true
			_update_sword_arc(swing)
			_attack_arc.modulate = Color(1, 1, 1, 1.0 - _attack_progress * 0.45)
			_attack_arc.default_color = Color(1.0, 0.72, 0.35, 0.85) if _attack_kind == "heavy" else Color(0.75, 0.95, 1.0, 0.85)
		_weapon_pivot.rotation = swing
		_attack_arc.visible = show_arc
	if _punch_visual:
		var show_punch := _attack_kind == "light" and weapon == "fists"
		_punch_visual.visible = show_punch
		if show_punch:
			_punch_visual.position = _near_hand.position + Vector2(4, 0)
			_punch_visual.modulate = Color(1, 1, 1, 1.0 - _attack_progress * 0.35)
		if _attack_arc and _attack_kind != "kick":
			_attack_arc.visible = false

func _update_sword_arc(current_swing: float) -> void:
	var points := PackedVector2Array()
	var center := _weapon_pivot.position
	for i in range(13):
		var t := float(i) / 12.0
		var angle := lerpf(-1.25, current_swing, t)
		points.append(center + Vector2(cos(angle), sin(angle)) * 46.0)
	_attack_arc.points = points

func _boot_points() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-6, -3), Vector2(3, -4), Vector2(10, -2),
		Vector2(12, 1), Vector2(8, 4), Vector2(-5, 4), Vector2(-7, 1)
	])

func _add_poly(parent: Node, points: PackedVector2Array, shade: Color, behind: bool = false) -> Polygon2D:
	var part := Polygon2D.new()
	part.polygon = points
	part.color = shade
	part.show_behind_parent = behind
	parent.add_child(part)
	return part

func _add_line(parent: Node, points: PackedVector2Array, width_value: float, shade: Color, behind: bool = false) -> Line2D:
	var part := Line2D.new()
	part.points = points
	part.width = width_value
	part.default_color = shade
	part.antialiased = true
	part.show_behind_parent = behind
	parent.add_child(part)
	return part

func _add_circle(parent: Node, center: Vector2, radius: float, shade: Color, count: int = 10, behind: bool = false) -> Polygon2D:
	var points := PackedVector2Array()
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return _add_poly(parent, points, shade, behind)
