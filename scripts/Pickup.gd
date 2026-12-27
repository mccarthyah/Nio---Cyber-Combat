extends Area2D
## Collectible dropped by defeated enemies. The stage owns scoring/healing;
## this node only handles its visual, bobbing motion and player collision.

signal collected(kind: String, body: Node)

@export var kind: String = "score"
var _age: float = 0.0
var _base_y: float = 0.0
var _collected: bool = false

func _ready() -> void:
	add_to_group("pickups")
	collision_layer = 32  # Pickup layer (bit 6)
	collision_mask = 2    # Player layer (bit 2)
	monitoring = true
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	_base_y = position.y
	body_entered.connect(_on_body_entered)
	set_process(true)

func _process(delta: float) -> void:
	_age += delta
	position.y = _base_y + sin(_age * 3.4) * 5.0
	queue_redraw()

func _draw() -> void:
	var color := Color(0.25, 1.0, 0.6) if kind == "health" else Color(1.0, 0.82, 0.25)
	var pulse := 1.0 + sin(_age * 5.0) * 0.08
	var glow := Color(color.r, color.g, color.b, 0.13)
	draw_circle(Vector2.ZERO, 20.0 * pulse, glow)
	var points := PackedVector2Array([
		Vector2(0, -12), Vector2(11, 0), Vector2(0, 12), Vector2(-11, 0)
	])
	draw_colored_polygon(points, color)
	var inner := PackedVector2Array([
		Vector2(0, -7), Vector2(6, 0), Vector2(0, 7), Vector2(-6, 0)
	])
	draw_colored_polygon(inner, Color(1, 1, 1, 0.72))
	if kind == "health":
		draw_line(Vector2(-5, 0), Vector2(5, 0), Color(0.05, 0.35, 0.2), 2.0)
		draw_line(Vector2(0, -5), Vector2(0, 5), Color(0.05, 0.35, 0.2), 2.0)
	else:
		draw_circle(Vector2.ZERO, 2.5, Color(0.35, 0.2, 0.05))

func _on_body_entered(body: Node) -> void:
	if _collected or not body.is_in_group("player"):
		return
	_collected = true
	collected.emit(kind, body)
	queue_free()
