class_name LorePopup
extends CanvasLayer

signal closed()

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")

const MAX_CHARS_PER_LINE: int = 28

const OBSIDIAN_INK: Color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
const WEATHERED_ASH: Color = Color(0.290196, 0.27451, 0.360784, 1.0)
const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const LANTERN_AMBER: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)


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
			var y: float = float(row * 10) if is_equal_approx(line_spacing, 10.0) else float(row) * line_spacing
			for col in range(line.length()):
				var code: int = clampi(line.unicode_at(col) - 0x20, 0, 95)
				var src := Rect2((code % 16) * 8, (code / 16) * 8, 8, 8)
				var dst := Rect2(start_x + float(col * 8), y, 8, 8)
				draw_texture_rect_region(font_tex, dst, src, text_color)


var _panel: NinePatchRect = null
var _title_label: BitmapText = null
var _divider: ColorRect = null
var _body_label: BitmapText = null
var _prompt_label: BitmapText = null
var _wrapped_lines: PackedStringArray = PackedStringArray()
var _title_text: String = ""
var _opened_frame: int = -1
var _pending_close: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 22
	visible = false
	_build_ui()


func _process(_delta: float) -> void:
	if visible and _pending_close:
		_pending_close = false
		close_popup()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Engine.get_process_frames() == _opened_frame:
		return

	if event.is_action_pressed(&"interact") or event.is_action_pressed(&"pause") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_cancel"):
		if not event.is_echo():
			_pending_close = true
			get_viewport().set_input_as_handled()


func show_lore(title: String, body: String) -> void:
	_opened_frame = Engine.get_process_frames()
	_pending_close = false
	_title_text = _normalize_ascii(title).to_upper()
	var clean_body: String = _normalize_ascii(body)
	_wrapped_lines = _wrap_text(clean_body, MAX_CHARS_PER_LINE)

	var line_count: int = maxi(2, _wrapped_lines.size())
	var panel_h: float = clampf(54.0 + float(line_count) * 10.0, 88.0, 180.0)
	var panel_y: float = floorf((240.0 - panel_h) * 0.5)

	if is_instance_valid(_panel):
		_panel.position = Vector2(28.0, panel_y)
		_panel.size = Vector2(264.0, panel_h)
	if is_instance_valid(_title_label):
		_title_label.text = _title_text.left(29)
	if is_instance_valid(_body_label):
		_body_label.text = "\n".join(_wrapped_lines)
		_body_label.size = Vector2(232.0, float(line_count) * 10.0 + 4.0)
	if is_instance_valid(_prompt_label):
		_prompt_label.position = Vector2(16.0, panel_h - 20.0)

	visible = true
	if get_tree() != null:
		get_tree().paused = true
	_play_select_sfx()


func close_popup() -> void:
	if not visible:
		return
	visible = false
	if get_tree() != null:
		get_tree().paused = false
	_play_select_sfx()
	closed.emit()


func get_wrapped_lines() -> PackedStringArray:
	return _wrapped_lines


func get_title_text() -> String:
	return _title_text


func _build_ui() -> void:
	var root := Control.new()
	root.name = &"LoreRoot"
	root.size = Vector2(320.0, 240.0)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.gui_input.connect(_on_gui_input)
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.offset_right = 320.0
	backdrop.offset_bottom = 240.0
	backdrop.color = Color(0.0705882, 0.054902, 0.0941176, 0.65)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(backdrop)

	_panel = NinePatchRect.new()
	_panel.name = &"LorePanel"
	_panel.position = Vector2(28.0, 62.0)
	_panel.size = Vector2(264.0, 116.0)
	_panel.texture = PANEL_TEX
	_panel.patch_margin_left = 16
	_panel.patch_margin_top = 16
	_panel.patch_margin_right = 16
	_panel.patch_margin_bottom = 16
	root.add_child(_panel)

	_title_label = BitmapText.new()
	_title_label.position = Vector2(16.0, 14.0)
	_title_label.size = Vector2(232.0, 10.0)
	_title_label.centered_x = true
	_title_label.text_color = LANTERN_AMBER
	_panel.add_child(_title_label)

	_divider = ColorRect.new()
	_divider.position = Vector2(18.0, 27.0)
	_divider.size = Vector2(228.0, 1.0)
	_divider.color = WEATHERED_ASH
	_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_divider)

	_body_label = BitmapText.new()
	_body_label.position = Vector2(20.0, 34.0)
	_body_label.size = Vector2(224.0, 60.0)
	_body_label.text_color = PURE_PARCHMENT
	_panel.add_child(_body_label)

	_prompt_label = BitmapText.new()
	_prompt_label.position = Vector2(16.0, 96.0)
	_prompt_label.size = Vector2(232.0, 10.0)
	_prompt_label.centered_x = true
	_prompt_label.text_color = SUN_SPARK
	_prompt_label.text = "[E] CONTINUE"
	_panel.add_child(_prompt_label)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close_popup()


static func _normalize_ascii(raw: String) -> String:
	var s: String = raw
	s = s.replace("—", "-")
	s = s.replace("–", "-")
	s = s.replace("’", "'")
	s = s.replace("‘", "'")
	s = s.replace("“", "\"")
	s = s.replace("”", "\"")
	s = s.replace("…", "...")
	return s


static func _wrap_text(text_in: String, max_chars: int) -> PackedStringArray:
	var out := PackedStringArray()
	var paragraphs: PackedStringArray = text_in.split("\n")
	for para in paragraphs:
		var words: PackedStringArray = para.strip_edges().split(" ", false)
		if words.is_empty():
			out.append("")
			continue
		var cur_line: String = ""
		for w in words:
			if cur_line.is_empty():
				if w.length() > max_chars:
					out.append(w.left(max_chars))
				else:
					cur_line = w
			elif cur_line.length() + 1 + w.length() <= max_chars:
				cur_line += " " + w
			else:
				out.append(cur_line)
				cur_line = w.left(max_chars)
		if not cur_line.is_empty():
			out.append(cur_line)
	return out


func _play_select_sfx() -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", &"SFX_UI_SELECT")
