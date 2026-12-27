extends Node2D
## Shared stage logic: HUD wiring, score, win/lose, pause, restart, menu.
## Each stage script extends this. Stage _ready() order must be:
##   setup(...) -> super._ready() -> build level -> register_player(...)

const HUD_SCENE := preload("res://scenes/HUD.tscn")
const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const TOUCH_CONTROLS_SCRIPT := preload("res://scripts/TouchControls.gd")
const BACKGROUND_SCRIPT := preload("res://scripts/Background.gd")
const PICKUP_SCRIPT := preload("res://scripts/Pickup.gd")
const HIT_EFFECT_SCRIPT := preload("res://scripts/HitEffect.gd")

var stage_index: int = 1
var stage_title: String = "STAGE"
var objective_text: String = "Reach the goal."
var score: int = 0
var enemies_remaining: int = 0
var _finished: bool = false
var _hud
var _player
var _touch_controls
var _enemies_defeated: int = 0

func setup(p_index: int, p_title: String, p_objective: String) -> void:
	stage_index = p_index
	stage_title = p_title
	objective_text = p_objective

func _ready() -> void:
	_hud = HUD_SCENE.instantiate()
	add_child(_hud)
	_hud.set_stage_title(stage_title)
	_hud.set_score(score)
	_hud.restart_requested.connect(_on_restart)
	_hud.menu_requested.connect(_on_menu)
	_hud.resume_requested.connect(_on_resume)
	_hud.pause_requested.connect(_on_pause_requested)
	_hud.touch_toggle_requested.connect(_on_touch_toggle_requested)
	_hud.show_message(objective_text, 4.0)

func register_player(p) -> void:
	_player = p
	if p.has_signal("hp_changed"):
		p.hp_changed.connect(_hud.set_hp)
		p.hp_changed.emit(p.hp, p.max_hp)
	if p.has_signal("died"):
		p.died.connect(_on_player_died)
	# A separate high CanvasLayer keeps touch controls above the game and HUD.
	# The Control itself ignores mouse filtering, so HUD buttons remain usable.
	var touch_layer := CanvasLayer.new()
	touch_layer.layer = 20
	add_child(touch_layer)
	_touch_controls = TOUCH_CONTROLS_SCRIPT.new()
	_touch_controls.stage_index = stage_index
	_touch_controls.player = p
	touch_layer.add_child(_touch_controls)

func spawn_enemy(kind: String, pos: Vector2, hp: int = 3, spd: float = 90.0):
	var e = ENEMY_SCENE.instantiate()
	e.kind = kind
	e.max_hp = hp
	e.speed = spd
	# Stages 3 and 4 are top-down arenas; platformer and space stages keep
	# their existing gravity/space behaviour.
	e.top_down = stage_index == 3 or stage_index == 4
	add_child(e)
	e.global_position = pos
	enemies_remaining += 1
	if e.has_signal("died"):
		e.died.connect(_on_enemy_died)
	return e

func add_score(points: int) -> void:
	score += points
	_hud.set_score(score)

func _on_enemy_died(enemy, value: int) -> void:
	enemies_remaining = maxi(0, enemies_remaining - 1)
	_enemies_defeated += 1
	var at: Vector2 = enemy.global_position if is_instance_valid(enemy) else Vector2(576, 324)
	spawn_hit_effect(at, Color(1.0, 0.35, 0.55), 1.35)
	add_score(value)
	# Deterministic drops make the reward cadence predictable while keeping
	# the original enemy counts, stage objectives, and stage order unchanged.
	if enemies_remaining > 0:
		if _enemies_defeated % 3 == 0:
			spawn_pickup("health", at)
		elif _enemies_defeated % 2 == 0:
			spawn_pickup("score", at)
	check_win()

func spawn_hit_effect(at: Vector2, tint: Color = Color(0.3, 0.95, 1.0), size: float = 1.0) -> void:
	var effect = HIT_EFFECT_SCRIPT.new()
	effect.tint = tint
	effect.radius = 24.0 * size
	effect.position = at
	add_child(effect)

func spawn_pickup(kind: String, at: Vector2) -> void:
	var pickup = PICKUP_SCRIPT.new()
	pickup.kind = kind
	pickup.position = at
	pickup.collected.connect(_on_pickup_collected)
	# Enemy deaths can happen inside a physics collision callback. Defer the
	# Area2D insertion until the query flush is complete.
	call_deferred("add_child", pickup)

func _on_pickup_collected(kind: String, body) -> void:
	if _finished or not is_instance_valid(body):
		return
	if kind == "health" and body.get("hp") != null and body.get("max_hp") != null:
		var old_hp: int = body.hp
		body.hp = mini(body.max_hp, body.hp + 2)
		if body.hp != old_hp and body.has_signal("hp_changed"):
			body.hp_changed.emit(body.hp, body.max_hp)
		add_score(50 if body.hp == old_hp else 25)
		_hud.show_message("REPAIR PICKUP  +%d HP" % (body.hp - old_hp), 1.4)
	elif kind == "score":
		add_score(150)
		_hud.show_message("DATA PICKUP  +150", 1.4)
	spawn_hit_effect(body.global_position, Color(0.3, 1.0, 0.65) if kind == "health" else Color(1.0, 0.82, 0.25), 0.8)

func check_win() -> void:
	pass  # overridden per stage

func win_stage() -> void:
	if _finished:
		return
	_finished = true
	GameState.complete_stage(stage_index, score)
	var next: String = "All stages complete. You are the Cyber Soldier."
	if stage_index < GameState.STAGE_COUNT:
		next = "Next: %s" % _next_stage_name()
	_hud.show_overlay("STAGE CLEAR!", "Score: %d\n%s\n\nProgress saved. Press Restart to replay or Menu for the next stage." % [score, next], false)

func _next_stage_name() -> String:
	match stage_index:
		1: return "Stage 2 - Sword Platformer"
		2: return "Stage 3 - Operatives Twin-Stick"
		3: return "Stage 4 - Tank Twin-Stick"
		4: return "Stage 5 - Space Battle"
	return "Victory"

func _on_player_died() -> void:
	if _finished:
		return
	_finished = true
	_hud.show_overlay("MISSION FAILED", "The cyber soldier is down.\nScore: %d\n\nRestart the stage or return to the menu." % score, false)

func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_resume() -> void:
	_hud.hide_overlay()

func _on_pause_requested() -> void:
	_hud.toggle_pause()

func _on_touch_toggle_requested() -> void:
	if _touch_controls != null:
		_touch_controls.toggle()

func make_platform(pos: Vector2, size: Vector2, color: Color = Color(0.16, 0.22, 0.38)) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	var hw: float = size.x * 0.5
	var hh: float = size.y * 0.5
	var points := PackedVector2Array([Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)])
	var shadow := Polygon2D.new()
	shadow.polygon = points
	shadow.color = Color(0.0, 0.0, 0.0, 0.28)
	shadow.position = Vector2(0, 5)
	body.add_child(shadow)
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = color
	body.add_child(poly)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-hw, -hh), Vector2(hw, -hh)])
	edge.width = 2.0
	edge.antialiased = true
	match stage_index:
		1: edge.default_color = Color(0.25, 0.9, 1.0, 0.72)
		2: edge.default_color = Color(1.0, 0.4, 0.8, 0.72)
		3: edge.default_color = Color(0.25, 1.0, 0.6, 0.72)
		_: edge.default_color = Color(1.0, 0.65, 0.25, 0.72)
	body.add_child(edge)
	add_child(body)
	body.global_position = pos
	return body

func make_goal(pos: Vector2, size: Vector2 = Vector2(56, 96)) -> Area2D:
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	area.add_child(shape)
	var hw: float = size.x * 0.5
	var hh: float = size.y * 0.5
	var points := PackedVector2Array([Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)])
	var glow := Polygon2D.new()
	glow.polygon = PackedVector2Array([Vector2(-hw - 8, -hh - 8), Vector2(hw + 8, -hh - 8), Vector2(hw + 8, hh + 8), Vector2(-hw - 8, hh + 8)])
	glow.color = Color(0.2, 1.0, 0.55, 0.12)
	area.add_child(glow)
	var poly := Polygon2D.new()
	poly.polygon = points
	poly.color = Color(0.2, 1.0, 0.55, 0.85)
	area.add_child(poly)
	var border := Line2D.new()
	border.points = PackedVector2Array([points[0], points[1], points[2], points[3], points[0]])
	border.width = 3.0
	border.antialiased = true
	border.default_color = Color(0.65, 1.0, 0.8, 0.95)
	area.add_child(border)
	add_child(area)
	area.global_position = pos
	area.body_entered.connect(func(_b) -> void: win_stage())
	return area

func make_background(color: Color) -> void:
	var background = BACKGROUND_SCRIPT.new()
	background.stage_index = stage_index
	background.base_color = color
	add_child(background)
