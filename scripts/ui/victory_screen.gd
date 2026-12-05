class_name VictoryScreen
extends Control

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")

const TITLE_SCENE_PATH: String = "res://scenes/ui/TitleScreen.tscn"
const DUNGEON_SCENE_PATH: String = "res://scenes/game/DungeonGame.tscn"

const OBSIDIAN_INK: Color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
const WEATHERED_ASH: Color = Color(0.290196, 0.27451, 0.360784, 1.0)
const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const LANTERN_AMBER: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)
const EMERALD_GREEN: Color = Color(0.419608, 0.878431, 0.388235, 1.0)
const MANA_CYAN: Color = Color(0.576471, 0.862745, 0.815686, 1.0)

const OPTION_IDS: Array[StringName] = [&"title", &"new_descent"]
const OPTION_LABELS: Array[String] = ["RETURN TO TITLE", "NEW DESCENT"]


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
	var line_spacing: float = 11.0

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


var _rank_label: BitmapText = null
var _stats_label: BitmapText = null
var _option_labels: Array[BitmapText] = []
var _selected_idx: int = 0
var _appraisal_data: Dictionary = {}
var _transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_tree() != null:
		get_tree().paused = false
	custom_minimum_size = Vector2(320.0, 240.0)
	size = Vector2(320.0, 240.0)

	_ensure_base_nodes()
	_build_appraisal_content()
	_populate_appraisal()
	_update_selection_visuals()
	_start_victory_music()


func _exit_tree() -> void:
	_option_labels.clear()


func _input(event: InputEvent) -> void:
	if _transitioning:
		return

	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up") or event.is_action_pressed(&"move_left") or event.is_action_pressed(&"ui_left"):
		if not event.is_echo():
			_selected_idx = (_selected_idx - 1 + OPTION_IDS.size()) % OPTION_IDS.size()
			_play_select_sfx()
			_update_selection_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down") or event.is_action_pressed(&"move_right") or event.is_action_pressed(&"ui_right"):
		if not event.is_echo():
			_selected_idx = (_selected_idx + 1) % OPTION_IDS.size()
			_play_select_sfx()
			_update_selection_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		if not event.is_echo():
			get_viewport().set_input_as_handled()
			activate_option(OPTION_IDS[_selected_idx])


func get_appraisal_data() -> Dictionary:
	return _appraisal_data.duplicate()


func refresh() -> void:
	_populate_appraisal()


func activate_option(option_id: StringName) -> void:
	if _transitioning:
		return
	_play_select_sfx()
	_transitioning = true
	if option_id == &"new_descent":
		var gs: Node = get_node_or_null("/root/GameState")
		if gs != null and gs.has_method(&"reset_new_game"):
			gs.call(&"reset_new_game")
		get_tree().change_scene_to_file(DUNGEON_SCENE_PATH)
	else:
		get_tree().change_scene_to_file(TITLE_SCENE_PATH)


func _ensure_base_nodes() -> void:
	if get_node_or_null("Background") == null:
		var bg := ColorRect.new()
		bg.name = &"Background"
		bg.offset_right = 320.0
		bg.offset_bottom = 240.0
		bg.color = OBSIDIAN_INK
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)

	if get_node_or_null("AppraisalPanel") == null:
		var panel := NinePatchRect.new()
		panel.name = &"AppraisalPanel"
		panel.offset_left = 20.0
		panel.offset_top = 14.0
		panel.offset_right = 300.0
		panel.offset_bottom = 226.0
		panel.texture = PANEL_TEX
		panel.patch_margin_left = 16
		panel.patch_margin_top = 16
		panel.patch_margin_right = 16
		panel.patch_margin_bottom = 16
		add_child(panel)


func _build_appraisal_content() -> void:
	var panel: NinePatchRect = get_node_or_null("AppraisalPanel") as NinePatchRect
	if panel == null:
		return
	for child in panel.get_children():
		child.queue_free()

	var header := BitmapText.new()
	header.position = Vector2(16.0, 16.0)
	header.size = Vector2(248.0, 10.0)
	header.centered_x = true
	header.text_color = LANTERN_AMBER
	header.text = "WARDEN'S FINAL APPRAISAL"
	panel.add_child(header)

	var sub := BitmapText.new()
	sub.position = Vector2(16.0, 29.0)
	sub.size = Vector2(248.0, 10.0)
	sub.centered_x = true
	sub.text_color = MANA_CYAN
	sub.text = "KING MALAKOR RESTS"
	panel.add_child(sub)

	var div1 := ColorRect.new()
	div1.position = Vector2(18.0, 42.0)
	div1.size = Vector2(244.0, 1.0)
	div1.color = WEATHERED_ASH
	div1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div1)

	_rank_label = BitmapText.new()
	_rank_label.name = &"RankLabel"
	_rank_label.position = Vector2(16.0, 50.0)
	_rank_label.size = Vector2(248.0, 12.0)
	_rank_label.centered_x = true
	_rank_label.text_color = SUN_SPARK
	panel.add_child(_rank_label)

	_stats_label = BitmapText.new()
	_stats_label.name = &"StatsLabel"
	_stats_label.position = Vector2(36.0, 72.0)
	_stats_label.size = Vector2(208.0, 72.0)
	_stats_label.line_spacing = 13.0
	_stats_label.text_color = PURE_PARCHMENT
	panel.add_child(_stats_label)

	var div2 := ColorRect.new()
	div2.position = Vector2(18.0, 148.0)
	div2.size = Vector2(244.0, 1.0)
	div2.color = WEATHERED_ASH
	div2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div2)

	_option_labels.clear()
	for i in range(OPTION_IDS.size()):
		var row := Control.new()
		row.name = StringName("Option_%s" % String(OPTION_IDS[i]))
		row.position = Vector2(52.0, 158.0 + float(i) * 18.0)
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


func _populate_appraisal() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var rank: String = "B"
	var rooms_count: int = 1
	var shards_count: int = 0
	var deaths: int = 0
	var elapsed: float = 0.0
	var gold_cnt: int = 0

	if gs != null:
		if gs.has_method(&"compute_appraisal_rank"):
			rank = String(gs.call(&"compute_appraisal_rank"))
		var vr: Variant = gs.get(&"visited_rooms")
		if vr is Array:
			rooms_count = (vr as Array).size()
		if gs.has_method(&"get_total_shards_found"):
			shards_count = int(gs.call(&"get_total_shards_found"))
		elif gs.has_method(&"get_item_count"):
			shards_count = int(gs.call(&"get_item_count", &"CON_ANCIENT_SHARD"))
			if bool(gs.get(&"shard_tempering_used")):
				shards_count += 3
		if gs.get(&"death_count") != null:
			deaths = int(gs.get(&"death_count"))
		if gs.get(&"elapsed_time") != null:
			elapsed = float(gs.get(&"elapsed_time"))
		if gs.get(&"gold") != null:
			gold_cnt = int(gs.get(&"gold"))

	var rank_title: String = "CRYPT-BREAKER"
	var rank_color: Color = PURE_PARCHMENT
	if rank == "S":
		rank_title = "GRAND RELIC-WARDEN"
		rank_color = SUN_SPARK
	elif rank == "A":
		rank_title = "OATH-KEEPER"
		rank_color = EMERALD_GREEN

	var total_sec: int = maxi(0, int(round(elapsed)))
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60

	_appraisal_data = {
		"rank": rank,
		"rank_title": rank_title,
		"rooms_visited": rooms_count,
		"shards_found": shards_count,
		"deaths": deaths,
		"elapsed_time": elapsed,
		"gold": gold_cnt,
	}

	if is_instance_valid(_rank_label):
		_rank_label.text = "RANK %s: %s" % [rank, rank_title]
		_rank_label.text_color = rank_color

	if is_instance_valid(_stats_label):
		_stats_label.text = "\n".join([
			"ROOMS VISITED: %2d / 20" % clampi(rooms_count, 0, 20),
			"ANCIENT SHARDS: %d / 5" % clampi(shards_count, 0, 5),
			"DEATHS:         %d" % deaths,
			"TIME:           %02d:%02d" % [mins, secs],
			"GOLD COLLECTED: %03d" % clampi(gold_cnt, 0, 999),
		])


func _update_selection_visuals() -> void:
	for i in range(_option_labels.size()):
		var lbl: BitmapText = _option_labels[i]
		if i == _selected_idx:
			lbl.text = "> " + OPTION_LABELS[i]
			lbl.text_color = SUN_SPARK
		else:
			lbl.text = "  " + OPTION_LABELS[i]
			lbl.text_color = PURE_PARCHMENT


func _on_hover(idx: int) -> void:
	if _selected_idx != idx:
		_selected_idx = idx
		_play_select_sfx()
		_update_selection_visuals()


func _on_click(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_selected_idx = idx
			activate_option(OPTION_IDS[idx])


func _start_victory_music() -> void:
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
