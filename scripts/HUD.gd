extends CanvasLayer
## In-game HUD built in code: HP, score, stage title, message line,
## pause overlay and win/lose panels. Stages instance this scene.

signal restart_requested
signal menu_requested
signal resume_requested
signal pause_requested
signal touch_toggle_requested

var _hp_label: Label
var _score_label: Label
var _title_label: Label
var _message_label: Label
var _overlay: PanelContainer
var _overlay_title: Label
var _overlay_body: Label
var _paused: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_top = 10
	top.offset_right = -12
	top.offset_bottom = 44
	top.add_theme_constant_override("separation", 24)
	add_child(top)
	_title_label = _make_label("NIO: CYBER COMBAT", 20, Color(0.2, 0.95, 1.0))
	top.add_child(_title_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(spacer)
	var touch_btn := Button.new()
	touch_btn.text = "TOUCH"
	touch_btn.tooltip_text = "Show or hide on-screen touch controls"
	touch_btn.custom_minimum_size = Vector2(76, 36)
	touch_btn.pressed.connect(func() -> void: touch_toggle_requested.emit())
	top.add_child(touch_btn)
	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.tooltip_text = "Pause"
	pause_btn.custom_minimum_size = Vector2(44, 36)
	pause_btn.pressed.connect(func() -> void: pause_requested.emit())
	top.add_child(pause_btn)
	_hp_label = _make_label("HP 6/6", 20, Color.WHITE)
	top.add_child(_hp_label)
	_score_label = _make_label("SCORE 0", 20, Color(1.0, 0.85, 0.3))
	top.add_child(_score_label)
	_message_label = _make_label("", 18, Color(0.85, 0.95, 1.0))
	_message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_message_label.offset_top = 52
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_message_label)
	_build_overlay()

func _make_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

func _build_overlay() -> void:
	_overlay = PanelContainer.new()
	_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_overlay.custom_minimum_size = Vector2(520, 0)
	_overlay.visible = false
	add_child(_overlay)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_overlay.add_child(v)
	_overlay_title = _make_label("PAUSED", 32, Color(0.2, 0.95, 1.0))
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_overlay_title)
	_overlay_body = _make_label("", 18, Color.WHITE)
	_overlay_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_overlay_body)
	var resume_btn := Button.new()
	resume_btn.text = "Resume (P)"
	resume_btn.pressed.connect(func() -> void: resume_requested.emit())
	v.add_child(resume_btn)
	var restart_btn := Button.new()
	restart_btn.text = "Restart stage"
	restart_btn.pressed.connect(func() -> void: restart_requested.emit())
	v.add_child(restart_btn)
	var menu_btn := Button.new()
	menu_btn.text = "Back to menu"
	menu_btn.pressed.connect(func() -> void: menu_requested.emit())
	v.add_child(menu_btn)

func set_stage_title(t: String) -> void:
	_title_label.text = t

func set_hp(hp: int, max_hp: int) -> void:
	_hp_label.text = "HP %d/%d" % [hp, max_hp]

func set_score(s: int) -> void:
	_score_label.text = "SCORE %d" % s

func show_message(t: String, duration: float = 3.0) -> void:
	_message_label.text = t
	if duration > 0.0:
		var tw := create_tween()
		tw.tween_interval(duration)
		tw.tween_callback(func() -> void: _message_label.text = "")

func show_overlay(title: String, body: String, show_resume: bool) -> void:
	_overlay_title.text = title
	_overlay_body.text = body
	_overlay.visible = true
	_paused = true
	get_tree().paused = true
	# Resume button is child 2 of the VBox (index 2 after title+body).
	var v: VBoxContainer = _overlay.get_child(0) as VBoxContainer
	(v.get_child(2) as Button).visible = show_resume

func hide_overlay() -> void:
	_overlay.visible = false
	_paused = false
	get_tree().paused = false

func is_paused() -> bool:
	return _paused

func toggle_pause() -> void:
	if _paused:
		hide_overlay()
		resume_requested.emit()
	else:
		show_overlay("PAUSED", "P / Esc or the pause button to resume. Restart or return to the menu below.", true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		toggle_pause()
