extends "res://scripts/StageBase.gd"
## Stage 3: top-down twin-stick shooter with overhead human operatives.
## Move in any direction, aim with the mouse/right stick, and clear every hostile.

const PLAYER_SCENE := preload("res://scenes/PlayerTwinStick.tscn")

func _ready() -> void:
	setup(3, "STAGE 3 - OPERATIVES", "TOP-DOWN: WASD move, mouse/right stick aim + fire, L dash. Destroy all hostile operatives!")
	super._ready()
	make_background(Color(0.03, 0.10, 0.08))
	# Top-down arena boundaries. There is no floor or gravity in this stage.
	make_platform(Vector2(576, 20), Vector2(1200, 40))
	make_platform(Vector2(576, 628), Vector2(1200, 40))
	make_platform(Vector2(20, 324), Vector2(40, 648))
	make_platform(Vector2(1132, 324), Vector2(40, 648))
	# Solid cover pillars, designed for top-down movement rather than ledges.
	make_platform(Vector2(350, 250), Vector2(72, 72))
	make_platform(Vector2(800, 400), Vector2(72, 72))
	make_platform(Vector2(576, 324), Vector2(72, 72))
	var player = PLAYER_SCENE.instantiate()
	player.vehicle = "mech"
	add_child(player)
	player.global_position = Vector2(576, 520)
	register_player(player)
	spawn_enemy("chaser", Vector2(250, 180), 4, 110.0)
	spawn_enemy("chaser", Vector2(900, 180), 4, 110.0)
	spawn_enemy("shooter", Vector2(576, 140), 5, 60.0)
	spawn_enemy("chaser", Vector2(200, 450), 5, 120.0)
	spawn_enemy("chaser", Vector2(950, 450), 5, 120.0)
	spawn_enemy("shooter", Vector2(850, 300), 6, 60.0)

func check_win() -> void:
	if enemies_remaining <= 0:
		win_stage()
