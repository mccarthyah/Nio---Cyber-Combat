extends "res://scripts/StageBase.gd"
## Stage 2: platformer with sword slash (J), heavy slash (K) and dash (L).
## Tougher melee-only enemies than Stage 1. Reach the gate to unlock the operatives.

const PLAYER_SCENE := preload("res://scenes/PlayerPlatformer.tscn")

func _ready() -> void:
	setup(2, "STAGE 2 - SWORD", "J = Slash   K = Heavy Slash   L = Dash   Space = Jump / double jump. Melee guards only!")
	super._ready()
	make_background(Color(0.08, 0.04, 0.12))
	make_platform(Vector2(576, 620), Vector2(1400, 56))
	make_platform(Vector2(240, 470), Vector2(200, 28))
	make_platform(Vector2(480, 360), Vector2(200, 28))
	make_platform(Vector2(720, 470), Vector2(200, 28))
	make_platform(Vector2(950, 350), Vector2(200, 28))
	make_platform(Vector2(1080, 470), Vector2(160, 28))
	var player = PLAYER_SCENE.instantiate()
	player.weapon = "sword"
	player.max_hp = 8
	add_child(player)
	player.global_position = Vector2(90, 540)
	register_player(player)
	spawn_enemy("chaser", Vector2(380, 540), 4, 120.0)
	spawn_enemy("chaser", Vector2(620, 540), 3, 110.0)
	spawn_enemy("chaser", Vector2(820, 540), 5, 130.0)
	spawn_enemy("walker", Vector2(950, 290), 3, 80.0)
	spawn_enemy("chaser", Vector2(1060, 410), 4, 120.0)
	make_goal(Vector2(1060, 540))
