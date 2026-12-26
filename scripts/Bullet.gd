extends Area2D
## Shared bullet for twin-stick and space stages. Friendly bullets hit
## enemies, enemy bullets hit the player. Built in code so no textures needed.

@export var speed: float = 520.0
@export var damage: int = 1
@export var friendly: bool = true
@export var lifetime: float = 2.2

var velocity: Vector2 = Vector2.ZERO
var _age: float = 0.0

func _ready() -> void:
	add_to_group("bullets")
	collision_layer = 8 if friendly else 16  # layer 4 / 5
	collision_mask = 4 if friendly else 2    # enemy / player
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 4)
	shape.shape = rect
	add_child(shape)
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([Vector2(7, 0), Vector2(-5, -3), Vector2(-5, 3)])
	poly.color = Color(0.2, 1.0, 1.0) if friendly else Color(1.0, 0.35, 0.35)
	add_child(poly)
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func launch(direction: Vector2, p_speed: float, p_damage: int, p_friendly: bool) -> void:
	velocity = direction.normalized() * p_speed
	speed = p_speed
	damage = p_damage
	friendly = p_friendly
	rotation = direction.angle()
	collision_layer = 8 if friendly else 16
	collision_mask = 4 if friendly else 2

func _physics_process(delta: float) -> void:
	position += velocity * delta
	_age += delta
	if _age >= lifetime:
		queue_free()

func _on_area_entered(area) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage, velocity.normalized())
		queue_free()

func _on_body_entered(body) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, velocity.normalized())
	queue_free()
