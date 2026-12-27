extends Node2D
## Procedural, layered background renderer. Each stage has a different palette
## and silhouette language, while all layers move at different rates for a
## subtle parallax feel. Everything is drawn behind gameplay (z_index -100).

var stage_index: int = 1
var base_color := Color(0.03, 0.05, 0.12)
var _time: float = 0.0
var _player = null
var _stars: Array = []
var _buildings: Array = []
var _motes: Array = []
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	z_index = -100
	_rng.seed = 7300 + stage_index * 97
	_build_layers()
	set_process(true)

func _build_layers() -> void:
	for i in range(84):
		_stars.append({
			"x": _rng.randf(), "y": _rng.randf_range(0.0, 0.82),
			"r": _rng.randf_range(0.7, 2.1), "phase": _rng.randf_range(0.0, TAU)
		})
	for i in range(18):
		_buildings.append({
			"x": _rng.randf(), "w": _rng.randf_range(0.035, 0.085),
			"h": _rng.randf_range(0.12, 0.42), "tone": _rng.randf()
		})
	for i in range(28):
		_motes.append({
			"x": _rng.randf(), "y": _rng.randf(), "r": _rng.randf_range(1.0, 2.8),
			"speed": _rng.randf_range(0.4, 1.4), "phase": _rng.randf_range(0.0, TAU)
		})

func _process(delta: float) -> void:
	_time += delta
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	queue_redraw()

func _view_size() -> Vector2:
	var view := get_viewport_rect().size
	return view if view.x > 1.0 and view.y > 1.0 else Vector2(1152, 648)

func _focus() -> Vector2:
	if _player != null and is_instance_valid(_player):
		return _player.global_position
	return Vector2(576, 324)

func _draw() -> void:
	var view := _view_size()
	var focus := _focus() - Vector2(576, 324)
	_draw_base(view)
	if stage_index == 5:
		_draw_nebula(view, focus)
	_draw_stars(view, focus)
	if stage_index == 1 or stage_index == 2:
		_draw_city(view, focus)
	elif stage_index == 3 or stage_index == 4:
		_draw_circuit(view, focus)
	else:
		_draw_planet(view, focus)
	_draw_grid(view, focus)
	_draw_motes(view, focus)

func _draw_base(view: Vector2) -> void:
	# Broad gradient bands keep the background readable without textures.
	for i in range(12):
		var t := float(i) / 11.0
		var color := base_color.lerp(base_color.lightened(0.22), t * 0.65)
		draw_rect(Rect2(0.0, view.y * t, view.x, view.y / 11.0 + 1.0), color)

func _draw_stars(view: Vector2, focus: Vector2) -> void:
	for star in _stars:
		var p := Vector2(float(star["x"]) * view.x, float(star["y"]) * view.y)
		p += Vector2(-focus.x * 0.018, -focus.y * 0.012)
		p.x = fposmod(p.x + 20.0, view.x + 40.0) - 20.0
		p.y = fposmod(p.y + 20.0, view.y + 40.0) - 20.0
		var alpha := 0.45 + 0.3 * sin(_time * 1.7 + float(star["phase"]))
		if stage_index != 5:
			alpha *= 0.35
		var color := Color(0.55, 0.8, 1.0, alpha)
		if stage_index == 2:
			color = Color(1.0, 0.65, 0.85, alpha)
		elif stage_index == 4:
			color = Color(1.0, 0.75, 0.4, alpha)
		draw_circle(p, float(star["r"]), color)

func _draw_city(view: Vector2, focus: Vector2) -> void:
	# Distant mountain silhouette.
	var mountains := PackedVector2Array()
	mountains.append(Vector2(-100.0, view.y))
	for i in range(15):
		var x := -100.0 + float(i) * (view.x + 200.0) / 14.0
		var y := view.y * 0.68 - sin(float(i) * 1.7 + stage_index) * view.y * 0.12 - focus.y * 0.02
		mountains.append(Vector2(x, y))
	mountains.append(Vector2(view.x + 100.0, view.y))
	var mountain_color := Color(0.04, 0.08, 0.16, 0.72)
	if stage_index == 2:
		mountain_color = Color(0.12, 0.04, 0.18, 0.78)
	draw_colored_polygon(mountains, mountain_color)
	# Two skyline depths with independent parallax and lit windows.
	for layer in range(2):
		var depth := float(layer)
		var offset := -focus.x * (0.035 + depth * 0.025)
		var color := Color(0.035, 0.07, 0.14, 0.9) if layer == 0 else Color(0.025, 0.045, 0.10, 0.96)
		if stage_index == 2:
			color = Color(0.10, 0.035, 0.16, 0.9) if layer == 0 else Color(0.055, 0.025, 0.11, 0.96)
		for building in _buildings:
			var w := float(building["w"]) * view.x * (1.0 + depth * 0.25)
			var h := float(building["h"]) * view.y * (0.42 + depth * 0.18)
			var x := fposmod(float(building["x"]) * view.x + offset + layer * 37.0, view.x + 160.0) - 80.0
			var y := view.y * 0.84 - h + layer * 22.0
			draw_rect(Rect2(x, y, w, h), color)
			draw_line(Vector2(x + w * 0.5, y), Vector2(x + w * 0.5, y - 16.0 - depth * 8.0), color, 2.0)
			for row in range(3):
				for col in range(2):
					if (row + col + int(float(building["tone"]) * 10.0)) % 3 == 0:
						var window_color := Color(0.2, 0.9, 1.0, 0.42) if stage_index == 1 else Color(1.0, 0.45, 0.8, 0.42)
						draw_rect(Rect2(x + 7.0 + col * maxf(8.0, w * 0.45), y + 12.0 + row * 18.0, 4.0, 6.0), window_color)

func _draw_circuit(view: Vector2, focus: Vector2) -> void:
	# Industrial circuit traces and solid blocks form the middle layer.
	var accent := Color(0.15, 0.85, 0.55, 0.22) if stage_index == 3 else Color(1.0, 0.55, 0.18, 0.22)
	var offset := Vector2(-focus.x * 0.025, -focus.y * 0.025)
	for i in range(11):
		var y := fposmod(float(i) * 73.0 + offset.y, view.y + 80.0) - 40.0
		var x := fposmod(float(i) * 137.0 + offset.x, view.x + 120.0) - 60.0
		draw_line(Vector2(x, y), Vector2(x + 100.0, y), accent, 2.0)
		draw_line(Vector2(x + 100.0, y), Vector2(x + 100.0, y + 46.0), accent, 2.0)
		draw_circle(Vector2(x + 100.0, y + 46.0), 4.0, accent)
	for i in range(7):
		var x := fposmod(float(i) * 193.0 + offset.x, view.x + 100.0) - 50.0
		var y := fposmod(float(i) * 119.0 + offset.y, view.y + 100.0) - 50.0
		var size := 34.0 + float(i % 3) * 14.0
		draw_rect(Rect2(x, y, size, size), Color(accent.r, accent.g, accent.b, 0.10), false, 2.0)
		draw_circle(Vector2(x + size * 0.5, y + size * 0.5), 3.0, accent)

func _draw_nebula(view: Vector2, focus: Vector2) -> void:
	# Large translucent clouds sit behind the star layer.
	for i in range(6):
		var center := Vector2(view.x * (0.12 + float(i) * 0.16), view.y * (0.22 + float(i % 3) * 0.18))
		center += Vector2(-focus.x * 0.012, -focus.y * 0.012) + Vector2(sin(_time * 0.15 + i) * 18.0, 0.0)
		var color := Color(0.3, 0.12, 0.55, 0.055) if i % 2 == 0 else Color(0.05, 0.35, 0.55, 0.05)
		draw_circle(center, view.y * (0.16 + float(i % 3) * 0.035), color)

func _draw_planet(view: Vector2, focus: Vector2) -> void:
	var center := Vector2(view.x * 0.82, view.y * 0.24) + Vector2(-focus.x * 0.01, -focus.y * 0.01)
	draw_circle(center, 74.0, Color(0.12, 0.22, 0.42, 0.8))
	draw_circle(center + Vector2(-18.0, -18.0), 54.0, Color(0.18, 0.35, 0.55, 0.22))
	draw_arc(center, 98.0, 0.15, 5.7, 64, Color(0.4, 0.75, 1.0, 0.32), 3.0, true)

func _draw_grid(view: Vector2, focus: Vector2) -> void:
	if stage_index == 5:
		return
	var alpha := 0.12 if stage_index >= 3 else 0.055
	var offset_x := fposmod(-focus.x * 0.08 + _time * 3.0, 96.0)
	var offset_y := fposmod(-focus.y * 0.05 + _time * 2.0, 96.0)
	for i in range(-1, 15):
		var x := float(i) * 96.0 + offset_x
		draw_line(Vector2(x, 0.0), Vector2(x, view.y), Color(0.15, 0.65, 0.8, alpha), 1.0)
	for i in range(-1, 9):
		var y := float(i) * 96.0 + offset_y
		draw_line(Vector2(0.0, y), Vector2(view.x, y), Color(0.15, 0.65, 0.8, alpha), 1.0)

func _draw_motes(view: Vector2, focus: Vector2) -> void:
	for mote in _motes:
		var p := Vector2(float(mote["x"]) * view.x, float(mote["y"]) * view.y)
		p.x = fposmod(p.x - focus.x * 0.12 + sin(_time * 0.7 + float(mote["phase"])) * 12.0, view.x + 20.0) - 10.0
		p.y = fposmod(p.y - _time * float(mote["speed"]) * 8.0 - focus.y * 0.04, view.y + 20.0) - 10.0
		var color := Color(0.35, 0.85, 1.0, 0.25)
		if stage_index == 2:
			color = Color(1.0, 0.45, 0.8, 0.25)
		elif stage_index == 4:
			color = Color(1.0, 0.65, 0.25, 0.25)
		if stage_index == 5:
			draw_line(p, p + Vector2(18.0 + float(mote["speed"]) * 8.0, 0.0), color, 1.0)
		else:
			draw_circle(p, float(mote["r"]), color)
