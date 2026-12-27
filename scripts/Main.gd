extends Control
## Main menu: stage select with unlock progression, controls help,
## reset progress. UI is built in code so the scene file stays tiny.

const BACKGROUND_SCRIPT := preload("res://scripts/Background.gd")

const STAGES: Array = [
	{"name": "Stage 1 - Fists Platformer", "scene": "res://scenes/Stage1.tscn", "desc": "Punch (J) and kick (K). Move, jump or double jump, and brawl."},
	{"name": "Stage 2 - Sword Platformer", "scene": "res://scenes/Stage2.tscn", "desc": "Sword slash (J), heavy slash (K), dash (L). Melee-only guards."},
	{"name": "Stage 3 - Operatives Twin-Stick", "scene": "res://scenes/Stage3.tscn", "desc": "Top-down arena. WASD + mouse/right stick. Run with your operative and clear hostiles."},
	{"name": "Stage 4 - Tank Twin-Stick", "scene": "res://scenes/Stage4.tscn", "desc": "Top-down tank combat. Heavy hull, heavy shells, break the armour column."},
	{"name": "Stage 5 - Space Battle", "scene": "res://scenes/Stage5.tscn", "desc": "Thrust, aim, twin blasters. Clear the fleet. Final mission."},
]

var _list: VBoxContainer
var _status: Label
var _double_jump_toggle: CheckButton

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var backdrop = BACKGROUND_SCRIPT.new()
	backdrop.stage_index = 5
	backdrop.base_color = Color(0.01, 0.02, 0.08)
	add_child(backdrop)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.08, 0.72)
	bg.z_index = -50
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.custom_minimum_size = Vector2(640, 0)
	center.add_child(v)
	var title := Label.new()
	title.text = "NIO: CYBER COMBAT"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
	v.add_child(title)
	var sub := Label.new()
	sub.text = "One cyber soldier. Five evolutions. Fists -> Sword -> Operatives -> Tank -> Starship."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color(0.8, 0.9, 1.0))
	v.add_child(sub)
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 15)
	_status.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	v.add_child(_status)
	_double_jump_toggle = CheckButton.new()
	_double_jump_toggle.text = "Double jump (platform stages)"
	_double_jump_toggle.button_pressed = GameState.double_jump_enabled
	_double_jump_toggle.tooltip_text = "Press Space again in midair, or tap JUMP again on touch."
	_double_jump_toggle.toggled.connect(_on_double_jump_toggled)
	v.add_child(_double_jump_toggle)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	v.add_child(_list)
	var help := Label.new()
	help.text = "Keyboard: A/D or arrows move | Space jump, press again for double jump | J punch/slash/fire | K kick/heavy | L dash | Mouse aim | P pause\nGamepad: left stick move | A jump | X/Y attacks | right stick aim + fire | bumpers dash/boost | Start pause\nTouch: left stick moves; tap JUMP again for double jump. Stages 3-5 use a right aim+fire stick. Collect repair/data drops."
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.add_theme_font_size_override("font_size", 14)
	help.add_theme_color_override("font_color", Color(0.65, 0.75, 0.9))
	v.add_child(help)
	var reset := Button.new()
	reset.text = "Reset progress"
	reset.pressed.connect(func() -> void:
		GameState.reset_progress()
		_refresh())
	v.add_child(reset)
	GameState.progress_changed.connect(_refresh)
	_refresh()

func _on_double_jump_toggled(enabled: bool) -> void:
	GameState.set_double_jump_enabled(enabled)

func _refresh() -> void:
	for c in _list.get_children():
		c.queue_free()
	_status.text = "Total score: %d   |   Unlocked: Stage %d of 5" % [GameState.total_score, GameState.unlocked_stage]
	for i in range(STAGES.size()):
		var info: Dictionary = STAGES[i]
		var unlocked: bool = GameState.is_unlocked(i + 1)
		var done: bool = GameState.completed[i]
		var btn := Button.new()
		var label: String = "%s   %s" % [info["name"], "[CLEAR] Best %d" % GameState.best_scores[i] if done else ("[LOCKED - clear previous stage]" if not unlocked else "")]
		btn.text = label
		btn.disabled = not unlocked
		btn.custom_minimum_size = Vector2(640, 44)
		btn.tooltip_text = str(info["desc"])
		var scene_path: String = str(info["scene"])
		btn.pressed.connect(func() -> void: get_tree().change_scene_to_file(scene_path))
		_list.add_child(btn)
		var desc := Label.new()
		desc.text = "   " + str(info["desc"])
		desc.add_theme_font_size_override("font_size", 13)
		desc.add_theme_color_override("font_color", Color(0.6, 0.7, 0.85))
		_list.add_child(desc)
