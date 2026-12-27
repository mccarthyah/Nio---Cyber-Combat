extends "res://scripts/StageBase.gd"
## Stage 5: space battle. WASD thrust, mouse aim, LMB twin blasters.
## Destroy the fleet + asteroids. Final stage of the progression.

const PLAYER_SCENE := preload("res://scenes/PlayerShip.tscn")

func _ready() -> void:
	setup(5, "STAGE 5 - SPACE BATTLE", "WASD thrust, mouse aim, LMB blasters. Destroy every ship and asteroid!")
	super._ready()
	make_background(Color(0.01, 0.02, 0.08))
	var player = PLAYER_SCENE.instantiate()
	add_child(player)
	player.global_position = Vector2(576, 500)
	register_player(player)
	spawn_enemy("ship", Vector2(250, 150), 4, 120.0)
	spawn_enemy("ship", Vector2(576, 120), 5, 130.0)
	spawn_enemy("ship", Vector2(900, 150), 4, 120.0)
	spawn_enemy("ship", Vector2(400, 280), 6, 140.0)
	spawn_enemy("ship", Vector2(750, 280), 6, 140.0)
	# Asteroids drift across the arena.
	for pos in [Vector2(180, 350), Vector2(980, 380), Vector2(576, 220)]:
		var a = spawn_enemy("asteroid", pos, 3, 0.0)
		a.velocity = Vector2(randf_range(-40.0, 40.0), randf_range(30.0, 70.0))

func check_win() -> void:
	if enemies_remaining <= 0:
		win_stage()
