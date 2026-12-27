extends Node
## Autoload: progression, score and save data shared by every stage.
## Stage order: 1 fists platformer -> 2 sword platformer -> 3 operative twin-stick
## -> 4 tank twin-stick -> 5 space battle.

signal progress_changed
signal settings_changed

const SAVE_PATH := "user://nio_cyber_combat_save.cfg"
const STAGE_COUNT := 5

var unlocked_stage: int = 1
var completed: Array[bool] = [false, false, false, false, false]
var total_score: int = 0
var best_scores: Array[int] = [0, 0, 0, 0, 0]
var double_jump_enabled: bool = true

func _ready() -> void:
	load_game()

func is_unlocked(stage_index: int) -> bool:
	return stage_index <= unlocked_stage

func complete_stage(stage_index: int, score: int) -> void:
	if stage_index >= 1 and stage_index <= STAGE_COUNT:
		completed[stage_index - 1] = true
		if score > best_scores[stage_index - 1]:
			best_scores[stage_index - 1] = score
		total_score += score
		unlocked_stage = mini(STAGE_COUNT, maxi(unlocked_stage, stage_index + 1))
		save_game()
		progress_changed.emit()

func save_game() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_stage", unlocked_stage)
	cfg.set_value("progress", "total_score", total_score)
	cfg.set_value("settings", "double_jump", double_jump_enabled)
	for i in range(STAGE_COUNT):
		cfg.set_value("progress", "completed_%d" % (i + 1), completed[i])
		cfg.set_value("progress", "best_%d" % (i + 1), best_scores[i])
	cfg.save(SAVE_PATH)

func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	unlocked_stage = int(cfg.get_value("progress", "unlocked_stage", 1))
	total_score = int(cfg.get_value("progress", "total_score", 0))
	double_jump_enabled = bool(cfg.get_value("settings", "double_jump", true))
	for i in range(STAGE_COUNT):
		completed[i] = bool(cfg.get_value("progress", "completed_%d" % (i + 1), false))
		best_scores[i] = int(cfg.get_value("progress", "best_%d" % (i + 1), 0))
	unlocked_stage = clampi(unlocked_stage, 1, STAGE_COUNT)

func set_double_jump_enabled(enabled: bool) -> void:
	if double_jump_enabled == enabled:
		return
	double_jump_enabled = enabled
	save_game()
	settings_changed.emit()

func reset_progress() -> void:
	unlocked_stage = 1
	total_score = 0
	for i in range(STAGE_COUNT):
		completed[i] = false
		best_scores[i] = 0
	save_game()
	progress_changed.emit()
