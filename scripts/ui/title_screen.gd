class_name TitleScreen
extends Control

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")
const LOGO_TEX: Texture2D = preload("res://assets/ui/UI_TITLE_LOGO.png")

const DUNGEON_SCENE_PATH: String = "res://scenes/game/DungeonGame.tscn"

const OBSIDIAN_INK: Color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const PALE_LIMESTONE: Color = Color(0.588235, 0.580392, 0.639216, 1.0)
const SLATE_DIM: Color = Color(0.427451, 0.415686, 0.490196, 1.0)
const LANTERN_AMBER: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)

const OPTION_IDS: Array[StringName] = [&"new_descent", &"continue", &"controls", &"quit"]
const OPTION_LABELS: Array[String] = ["NEW DESCENT", "CONTINUE", "CONTROLS", "QUIT"]


class BitmapText extends Control:
	var font_tex: Texture2D = FONT_BITMAP
	var text: String = "":
		set(value):
			if text != value:
				text = value
				queue_redraw()
	var text_color: Color = PURE_PARCHMENT:
		set(value):
			if text_color != value:
				text_color = value
				queue_redraw()
	var centered_x: bool = false:
		set(value):
			if centered_x != value:
				centered_x = value
				queue_redraw()
	var line_spacing: float = 10.0

	func _draw() -> void:
		if font_tex == null or text.is_empty():
			return
		var lines: PackedStringArray = text.split("\n")
		for row in range(lines.size()):
			var line: String = lines[row]
			var start_x: float = 0.0
			if centered_x:
				start_x = floorf((size.x - float(line.length() * 8)) * 0.5)
			var y: float = float(row) * line_spacing
			for col in range(line.length()):
				var code: int = clampi(line.unicode_at(col) - 0x20, 0, 95)
				var src := Rect2((code % 16) * 8, (code / 16) * 8, 8, 8)
				var dst := Rect2(start_x + float(col * 8), y, 8, 8)
				draw_texture_rect_region(font_tex, dst, src, text_color)


var _selected_index: int = 0
var _continue_enabled: bool = false
var _option_rows: Array[Control] = []
var _option_labels: Array[BitmapText] = []
var _controls_overlay: Control = null
var _footer_hint: BitmapText = null
var _transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_tree() != null:
		get_tree().paused = false
	custom_minimum_size = Vector2(320.0, 240.0)
	size = Vector2(320.0, 240.0)

	_ensure_base_nodes()
	_refresh_continue_state()
	_build_menu_rows()
	_build_controls_overlay()
	_update_selection_visuals()
	_start_title_music()


func _exit_tree() -> void:
	_option_rows.clear()
	_option_labels.clear()


func _input(event: InputEvent) -> void:
	if _transitioning:
		return

	if _controls_overlay != null and _controls_overlay.visible:
		if event.is_action_pressed(&"pause") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"ui_accept"):
			if not event.is_echo():
				_play_select_sfx()
				toggle_controls(false)
				get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		if not event.is_echo():
			_move_selection(-1)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		if not event.is_echo():
			_move_selection(1)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		if not event.is_echo():
			get_viewport().set_input_as_handled()
			activate_selected()


func is_continue_enabled() -> bool:
	return _continue_enabled


func is_controls_visible() -> bool:
	return _controls_overlay != null and _controls_overlay.visible


func get_selected_option() -> StringName:
	if _selected_index >= 0 and _selected_index < OPTION_IDS.size():
		return OPTION_IDS[_selected_index]
	return &"new_descent"


func select_index(idx: int) -> void:
	var clamped: int = clampi(idx, 0, OPTION_IDS.size() - 1)
	if clamped == 1 and not _continue_enabled:
		return
	_selected_index = clamped
	_update_selection_visuals()


func toggle_controls(show_overlay: bool = not is_controls_visible()) -> void:
	if _controls_overlay != null:
		_controls_overlay.visible = show_overlay


func activate_selected() -> void:
	activate_option(get_selected_option())


func activate_option(option_id: StringName) -> void:
	if _transitioning:
		return
	match option_id:
		&"new_descent":
			_play_select_sfx()
			_transitioning = true
			var gs: Node = get_node_or_null("/root/GameState")
			if gs != null and gs.has_method(&"reset_new_game"):
				gs.call(&"reset_new_game")
			get_tree().change_scene_to_file(DUNGEON_SCENE_PATH)
		&"continue":
			if not _continue_enabled:
				return
			_play_select_sfx()
			var gs: Node = get_node_or_null("/root/GameState")
			if gs != null and gs.has_method(&"load_checkpoint"):
				if bool(gs.call(&"load_checkpoint")):
					_transitioning = true
					get_tree().change_scene_to_file(DUNGEON_SCENE_PATH)
		&"controls":
			_play_select_sfx()
			toggle_controls(not is_controls_visible())
		&"quit":
			_play_select_sfx()
			var audio: Node = get_node_or_null("/root/AudioManager")
			if audio != null and audio.has_method(&"stop_all"):
				audio.call(&"stop_all")
			get_tree().quit()


func _ensure_base_nodes() -> void:
	if get_node_or_null("Background") == null:
		var bg := ColorRect.new()
		bg.name = &"Background"
		bg.offset_right = 320.0
		bg.offset_bottom = 240.0
		bg.color = OBSIDIAN_INK
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)

	if get_node_or_null("TitleLogo") == null:
		var logo := TextureRect.new()
		logo.name = &"TitleLogo"
		logo.offset_left = 32.0
		logo.offset_top = 24.0
		logo.offset_right = 288.0
		logo.offset_bottom = 88.0
		logo.texture = LOGO_TEX
		logo.stretch_mode = TextureRect.STRETCH_KEEP
		logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(logo)

	if get_node_or_null("MenuPanel") == null:
		var panel := NinePatchRect.new()
		panel.name = &"MenuPanel"
		panel.offset_left = 72.0
		panel.offset_top = 104.0
		panel.offset_right = 248.0
		panel.offset_bottom = 204.0
		panel.texture = PANEL_TEX
		panel.patch_margin_left = 16
		panel.patch_margin_top = 16
		panel.patch_margin_right = 16
		panel.patch_margin_bottom = 16
		add_child(panel)

	if _footer_hint == null:
		_footer_hint = BitmapText.new()
		_footer_hint.name = &"FooterHint"
		_footer_hint.position = Vector2(0.0, 218.0)
		_footer_hint.size = Vector2(320.0, 12.0)
		_footer_hint.centered_x = true
		_footer_hint.text_color = PALE_LIMESTONE
		_footer_hint.text = "W/S MOVE   E/ENTER SELECT"
		_footer_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_footer_hint)


func _refresh_continue_state() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	_continue_enabled = false
	if gs != null and gs.has_method(&"has_save_file"):
		_continue_enabled = bool(gs.call(&"has_save_file"))
	_selected_index = 1 if _continue_enabled else 0


func _build_menu_rows() -> void:
	var panel: NinePatchRect = get_node_or_null("MenuPanel") as NinePatchRect
	if panel == null:
		return
	for child in panel.get_children():
		child.queue_free()
	_option_rows.clear()
	_option_labels.clear()

	for i in range(OPTION_IDS.size()):
		var row := Control.new()
		row.name = StringName("Option_%s" % String(OPTION_IDS[i]))
		row.position = Vector2(20.0, 16.0 + float(i) * 18.0)
		row.size = Vector2(136.0, 16.0)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_entered.connect(_on_row_mouse_entered.bind(i))
		row.gui_input.connect(_on_row_gui_input.bind(i))

		var lbl := BitmapText.new()
		lbl.position = Vector2(4.0, 4.0)
		lbl.size = Vector2(128.0, 10.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		panel.add_child(row)
		_option_rows.append(row)
		_option_labels.append(lbl)


func _build_controls_overlay() -> void:
	if _controls_overlay != null:
		return
	_controls_overlay = Control.new()
	_controls_overlay.name = &"ControlsOverlay"
	_controls_overlay.size = Vector2(320.0, 240.0)
	_controls_overlay.visible = false
	_controls_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_controls_overlay.gui_input.connect(_on_controls_gui_input)

	var dim := ColorRect.new()
	dim.offset_right = 320.0
	dim.offset_bottom = 240.0
	dim.color = Color(0.0705882, 0.054902, 0.0941176, 0.85)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_controls_overlay.add_child(dim)

	var panel := NinePatchRect.new()
	panel.position = Vector2(16.0, 24.0)
	panel.size = Vector2(288.0, 192.0)
	panel.texture = PANEL_TEX
	panel.patch_margin_left = 16
	panel.patch_margin_top = 16
	panel.patch_margin_right = 16
	panel.patch_margin_bottom = 16
	_controls_overlay.add_child(panel)

	var title := BitmapText.new()
	title.position = Vector2(16.0, 16.0)
	title.size = Vector2(256.0, 12.0)
	title.centered_x = true
	title.text_color = LANTERN_AMBER
	title.text = "CONTROLS REFERENCE"
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(title)

	var body := BitmapText.new()
	body.position = Vector2(20.0, 36.0)
	body.size = Vector2(248.0, 124.0)
	body.line_spacing = 12.0
	body.text_color = PURE_PARCHMENT
	body.text = "\n".join([
		"MOVE        WASD / ARROWS",
		"SLASH/SPIN  J / Z / L-CLICK",
		"FLARE/BOLT  K / X / R-CLICK",
		"DODGE ROLL  SPACE / SHIFT",
		"GUARD/PARRY L / C",
		"INTERACT    E / ENTER",
		"VIAL/FLASK  1 / 2   HERB: 3",
		"SWAP SKILL  Q",
		"PAUSE/MAP   ESC / TAB / I",
	])
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(body)

	var close_hint := BitmapText.new()
	close_hint.position = Vector2(16.0, 166.0)
	close_hint.size = Vector2(256.0, 10.0)
	close_hint.centered_x = true
	close_hint.text_color = SUN_SPARK
	close_hint.text = "[E / ESC / CLICK] CLOSE"
	close_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(close_hint)

	add_child(_controls_overlay)


func _move_selection(dir: int) -> void:
	var next_idx: int = _selected_index
	for _step in range(OPTION_IDS.size()):
		next_idx = (next_idx + dir + OPTION_IDS.size()) % OPTION_IDS.size()
		if next_idx == 1 and not _continue_enabled:
			continue
		break
	if next_idx != _selected_index:
		_selected_index = next_idx
		_play_select_sfx()
		_update_selection_visuals()


func _update_selection_visuals() -> void:
	for i in range(_option_labels.size()):
		var lbl: BitmapText = _option_labels[i]
		var enabled: bool = (i != 1) or _continue_enabled
		if not enabled:
			lbl.text = "  " + OPTION_LABELS[i]
			lbl.text_color = SLATE_DIM
		elif i == _selected_index:
			lbl.text = "> " + OPTION_LABELS[i]
			lbl.text_color = SUN_SPARK
		else:
			lbl.text = "  " + OPTION_LABELS[i]
			lbl.text_color = PURE_PARCHMENT


func _on_row_mouse_entered(idx: int) -> void:
	if idx == 1 and not _continue_enabled:
		return
	if _selected_index != idx:
		_selected_index = idx
		_play_select_sfx()
		_update_selection_visuals()


func _on_row_gui_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if idx == 1 and not _continue_enabled:
				return
			_selected_index = idx
			_update_selection_visuals()
			activate_selected()


func _on_controls_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_play_select_sfx()
			toggle_controls(false)


func _start_title_music() -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null:
		if audio.has_method(&"set_ducked"):
			audio.call(&"set_ducked", false)
		if audio.has_method(&"set_music_track"):
			audio.call(&"set_music_track", &"BGM_TITLE", &"")


func _play_select_sfx() -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", &"SFX_UI_SELECT")
