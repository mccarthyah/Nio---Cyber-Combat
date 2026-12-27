extends "res://scripts/StageBase.gd"
## Stage 1: platformer with punch (J) and kick (K). Defeat the drones,
## then reach the green goal gate on the right.

const PLAYER_SCENE := preload("res://scenes/PlayerPlatformer.tscn")

func _ready() -> void:
	setup(1, "STAGE 1 - FISTS", "J = Punch   K = Kick   Space = Jump / double jump   A/D = Move. Beat the drones, reach the gate!")
	super._ready()
	make_background(Color(0.03, 0.05, 0.12))
	# Ground + floating platforms.
	make_platform(Vector2(576, 620), Vector2(1400, 56))
	make_platform(Vector2(300, 480), Vector2(220, 28))
	make_platform(Vector2(560, 380), Vector2(220, 28))
	make_platform(Vector2(820, 480), Vector2(220, 28))
	make_platform(Vector2(1020, 340), Vector2(200, 28))
	# Player.
	var player = PLAYER_SCENE.instantiate()
	player.weapon = "fists"
	add_child(player)
	player.global_position = Vector2(90, 540)
	register_player(player)
	# Enemies.
	spawn_enemy("walker", Vector2(420, 540), 2, 80.0)
	spawn_enemy("walker", Vector2(700, 540), 3, 95.0)
	spawn_enemy("chaser", Vector2(880, 540), 3, 110.0)
	spawn_enemy("walker", Vector2(1020, 280), 2, 80.0)
	# Goal gate.
	make_goal(Vector2(1060, 540))
