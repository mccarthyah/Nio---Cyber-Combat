extends "res://scripts/StageBase.gd"
## Stage 4: top-down twin-stick shooter with a tank. Slower hull, heavy
## shells, much more HP. Destroy the enemy armour column in the arena.

const PLAYER_SCENE := preload("res://scenes/PlayerTwinStick.tscn")

func _ready() -> void:
	setup(4, "STAGE 4 - TANK", "TOP-DOWN: WASD drive, mouse/right stick turret + fire, L dash. Destroy the armour column!")
	super._ready()
	make_background(Color(0.10, 0.08, 0.03))
	# Top-down arena boundaries; no platforms or gravity.
	make_platform(Vector2(576, 20), Vector2(1200, 40))
	make_platform(Vector2(576, 628), Vector2(1200, 40))
	make_platform(Vector2(20, 324), Vector2(40, 648))
	make_platform(Vector2(1132, 324), Vector2(40, 648))
	# Square cover pillars for top-down combat.
	make_platform(Vector2(300, 280), Vector2(72, 72))
	make_platform(Vector2(850, 450), Vector2(72, 72))
	make_platform(Vector2(576, 260), Vector2(72, 72))
	var player = PLAYER_SCENE.instantiate()
	player.vehicle = "tank"
	add_child(player)
	player.global_position = Vector2(576, 520)
	register_player(player)
	spawn_enemy("tank", Vector2(300, 160), 12, 55.0)
	spawn_enemy("tank", Vector2(850, 160), 12, 55.0)
	spawn_enemy("shooter", Vector2(576, 130), 6, 60.0)
	spawn_enemy("chaser", Vector2(200, 420), 6, 120.0)
	spawn_enemy("chaser", Vector2(950, 420), 6, 120.0)
	spawn_enemy("tank", Vector2(576, 380), 16, 50.0)

func check_win() -> void:
	if enemies_remaining <= 0:
		win_stage()
