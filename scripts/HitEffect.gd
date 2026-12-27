extends Node2D
## A tiny procedural impact burst. It deliberately uses draw calls instead of
## textures so the Web build stays small and works in GL Compatibility.

var tint := Color(0.3, 0.95, 1.0)
var duration: float = 0.24
var radius: float = 24.0
var _age: float = 0.0
var _rays: Array = []

func _ready() -> void:
	z_index = 8
	var rng := RandomNumberGenerator.new()
	rng.seed = int(global_position.x * 13.0 + global_position.y * 7.0 + radius * 31.0)
	for i in range(7):
		var angle := TAU * float(i) / 7.0 + rng.randf_range(-0.18, 0.18)
		_rays.append({"dir": Vector2.from_angle(angle), "length": rng.randf_range(0.65, 1.25)})
	set_process(true)

func _process(delta: float) -> void:
	_age += delta
	if _age >= duration:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var t: float = clampf(_age / duration, 0.0, 1.0)
	var fade: float = 1.0 - t
	var color := Color(tint.r, tint.g, tint.b, fade)
	var soft := Color(tint.r, tint.g, tint.b, fade * 0.16)
	draw_circle(Vector2.ZERO, radius * (0.25 + t * 0.85), soft)
	draw_arc(Vector2.ZERO, radius * (0.35 + t * 0.8), 0.0, TAU, 32, color, maxf(1.0, 3.0 * fade), true)
	for ray in _rays:
		var direction: Vector2 = ray["dir"]
		var length: float = radius * float(ray["length"]) * (0.5 + t * 0.75)
		var start := direction * radius * 0.18
		var end := direction * length
		draw_line(start, end, color, maxf(1.0, 2.5 * fade), true)
