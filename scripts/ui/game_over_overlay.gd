class_name GameOverOverlay
extends CanvasLayer

signal respawn_requested()
signal quit_to_title_requested()

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")

const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const PALE_LIMESTONE: Color = Color(0.588235, 0.580392, 0.639216, 1.0)
const CRIMSON_RED: Color = Color(0.921569, 0.294118, 0.337255, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)

const OPTION_IDS: Array[StringName] = [&"respawn", &"quit"]
const OPTION_LABELS: Array[String] = ["RESPAWN AT SHRINE", "QUIT TO TITLE"]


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

	func _draw() -> void:
		if font_tex == null or text.is_empty():
			return
		var lines: PackedStringArray = text.split("\n")
		for row in range(lines.size()):
			var line: String = lines[row]
			var start_x: float = 0.0
			if centered_x:
				start_x = floorf((size.x - float(line.length() * 8)) * 0.5)
			var y: float = float(row * 10)
			for col in range(line.length()):
				var code: int = clampi(line.unicode_at(col) - 0x20, 0, 95)
				var src := Rect2((code % 16) * 8, (code / 16) * 8, 8, 8)
				var dst := Rect2(start_x + float(col * 8), y, 8, 8)
				draw_texture_rect_region(font_tex, dst, src, text_color)


var _info_label: BitmapText = null
var _option_labels: Array[BitmapText] = []
var _selected_idx: int = 0
var _opened_frame: int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 23
	visible = false
	_build_ui()


func _exit_tree() -> void:
	_option_labels.clear()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Engine.get_process_frames() == _opened_frame:
		return

	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		if not event.is_echo():
			_selected_idx = (_selected_idx - 1 + OPTION_IDS.size()) % OPTION_IDS.size()
			_play_select_sfx()
			_update_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		if not event.is_echo():
			_selected_idx = (_selected_idx + 1) % OPTION_IDS.size()
			_play_select_sfx()
			_update_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		if not event.is_echo():
			get_viewport().set_input_as_handled()
			_activate_option(_selected_idx)


func show_game_over() -> void:
	_opened_frame = Engine.get_process_frames()
	_selected_idx = 0
	var gs: Node = get_node_or_null("/root/GameState")
	var cp: String = "R01"
	var deaths: int = 1
	if gs != null:
		if gs.get(&"checkpoint_room") != null:
			cp = String(gs.get(&"checkpoint_room"))
		if gs.get(&"death_count") != null:
			deaths = int(gs.get(&"death_count"))
	if is_instance_valid(_info_label):
		_info_label.text = "SHRINE: %s   DEATHS: %d" % [cp, deaths]

	_update_visuals()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_ducked"):
		audio.call(&"set_ducked", true)


func close_overlay() -> void:
	visible = false
	if get_tree() != null:
		get_tree().paused = false
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_ducked"):
		audio.call(&"set_ducked", false)


func trigger_respawn() -> void:
	_play_select_sfx()
	close_overlay()
	respawn_requested.emit()


func trigger_quit_to_title() -> void:
	_play_select_sfx()
	close_overlay()
	quit_to_title_requested.emit()


func _build_ui() -> void:
	var root := Control.new()
	root.name = &"GameOverRoot"
	root.size = Vector2(320.0, 240.0)
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.offset_right = 320.0
	backdrop.offset_bottom = 240.0
	backdrop.color = Color(0.0705882, 0.054902, 0.0941176, 0.86)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(backdrop)

	var panel := NinePatchRect.new()
	panel.name = &"GameOverPanel"
	panel.position = Vector2(44.0, 56.0)
	panel.size = Vector2(232.0, 128.0)
	panel.texture = PANEL_TEX
	panel.patch_margin_left = 16
	panel.patch_margin_top = 16
	panel.patch_margin_right = 16
	panel.patch_margin_bottom = 16
	root.add_child(panel)

	var title := BitmapText.new()
	title.position = Vector2(16.0, 18.0)
	title.size = Vector2(200.0, 12.0)
	title.centered_x = true
	title.text_color = CRIMSON_RED
	title.text = "THE WARDEN FELL"
	panel.add_child(title)

	_info_label = BitmapText.new()
	_info_label.position = Vector2(16.0, 38.0)
	_info_label.size = Vector2(200.0, 10.0)
	_info_label.centered_x = true
	_info_label.text_color = PALE_LIMESTONE
	panel.add_child(_info_label)

	_option_labels.clear()
	for i in range(OPTION_IDS.size()):
		var row := Control.new()
		row.name = StringName("Option_%s" % String(OPTION_IDS[i]))
		row.position = Vector2(28.0, 64.0 + float(i) * 20.0)
		row.size = Vector2(176.0, 16.0)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_entered.connect(_on_hover.bind(i))
		row.gui_input.connect(_on_click.bind(i))

		var lbl := BitmapText.new()
		lbl.position = Vector2(4.0, 3.0)
		lbl.size = Vector2(168.0, 10.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		panel.add_child(row)
		_option_labels.append(lbl)


func _update_visuals() -> void:
	for i in range(_option_labels.size()):
		var lbl: BitmapText = _option_labels[i]
		if i == _selected_idx:
			lbl.text = "> " + OPTION_LABELS[i]
			lbl.text_color = SUN_SPARK
		else:
			lbl.text = "  " + OPTION_LABELS[i]
			lbl.text_color = PURE_PARCHMENT


func _activate_option(idx: int) -> void:
	if idx == 0:
		trigger_respawn()
	else:
		trigger_quit_to_title()


func _on_hover(idx: int) -> void:
	if _selected_idx != idx:
		_selected_idx = idx
		_play_select_sfx()
		_update_visuals()


func _on_click(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_selected_idx = idx
			_activate_option(idx)


func _play_select_sfx() -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", &"SFX_UI_SELECT")
