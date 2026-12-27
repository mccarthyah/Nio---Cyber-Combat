extends Node2D
## Shared stage logic: HUD wiring, score, win/lose, pause, restart, menu.
## Each stage script extends this. Stage _ready() order must be:
##   setup(...) -> super._ready() -> build level -> register_player(...)

const HUD_SCENE := preload("res://scenes/HUD.tscn")
const ENEMY_SCENE := preload("res://scenes/Enemy.tscn")
const TOUCH_CONTROLS_SCRIPT := preload("res://scripts/TouchControls.gd")

var stage_index: int = 1
var stage_title: String = "STAGE"
var objective_text: String = "Reach the goal."
var score: int = 0
var enemies_remaining: int = 0
var _finished: bool = false
var _hud
var _player
var _touch_controls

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

func _on_enemy_died(_enemy, value: int) -> void:
	enemies_remaining = maxi(0, enemies_remaining - 1)
	add_score(value)
	check_win()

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
		2: return "Stage 3 - Mech Twin-Stick"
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
	var poly := Polygon2D.new()
	var hw: float = size.x * 0.5
	var hh: float = size.y * 0.5
	poly.polygon = PackedVector2Array([Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)])
	poly.color = color
	body.add_child(poly)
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
	var poly := Polygon2D.new()
	var hw: float = size.x * 0.5
	var hh: float = size.y * 0.5
	poly.polygon = PackedVector2Array([Vector2(-hw, -hh), Vector2(hw, -hh), Vector2(hw, hh), Vector2(-hw, hh)])
	poly.color = Color(0.2, 1.0, 0.55, 0.85)
	area.add_child(poly)
	add_child(area)
	area.global_position = pos
	area.body_entered.connect(func(_b) -> void: win_stage())
	return area

func make_background(color: Color) -> void:
	var rect := ColorRect.new()
	rect.color = color
	rect.size = Vector2(1152, 648)
	rect.position = Vector2.ZERO
	rect.z_index = -100
	add_child(rect)
	for i in range(1, 12):
		var line := ColorRect.new()
		line.color = Color(0.1, 0.5, 0.7, 0.25)
		line.size = Vector2(2, 648)
		line.position = Vector2(i * 96, 0)
		line.z_index = -99
		add_child(line)
	for j in range(1, 7):
		var line2 := ColorRect.new()
		line2.color = Color(0.1, 0.5, 0.7, 0.25)
		line2.size = Vector2(1152, 2)
		line2.position = Vector2(0, j * 96)
		line2.z_index = -99
		add_child(line2)
