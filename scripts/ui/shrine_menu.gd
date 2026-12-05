class_name ShrineMenu
extends CanvasLayer

signal closed()

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")

const COST_HEAL_VIAL: int = 20
const COST_MANA_FLASK: int = 20
const COST_ANTIDOTE_HERB: int = 15
const CONSUMABLE_CAP: int = 5
const SHARD_TEMPER_COST: int = 3

const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const PALE_LIMESTONE: Color = Color(0.588235, 0.580392, 0.639216, 1.0)
const SLATE_DIM: Color = Color(0.427451, 0.415686, 0.490196, 1.0)
const WEATHERED_ASH: Color = Color(0.290196, 0.27451, 0.360784, 1.0)
const LANTERN_AMBER: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)
const EMERALD_GREEN: Color = Color(0.419608, 0.878431, 0.388235, 1.0)
const CRIMSON_RED: Color = Color(0.921569, 0.294118, 0.337255, 1.0)

const ROW_IDS: Array[StringName] = [
	&"buy_vial",
	&"buy_flask",
	&"buy_herb",
	&"temper_sword",
	&"temper_hp",
	&"temper_mp",
	&"leave",
]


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


var _currency_label: BitmapText = null
var _feedback_label: BitmapText = null
var _row_labels: Array[BitmapText] = []
var _selected_idx: int = 0
var _opened_frame: int = -1
var _pending_close: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 21
	visible = false
	_build_ui()


func _exit_tree() -> void:
	_row_labels.clear()


func _process(_delta: float) -> void:
	if visible and _pending_close:
		_pending_close = false
		close_shrine()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Engine.get_process_frames() == _opened_frame:
		return

	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		if not event.is_echo():
			_pending_close = true
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		if not event.is_echo():
			_selected_idx = (_selected_idx - 1 + ROW_IDS.size()) % ROW_IDS.size()
			_play_sfx(&"SFX_UI_SELECT")
			_refresh_rows()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		if not event.is_echo():
			_selected_idx = (_selected_idx + 1) % ROW_IDS.size()
			_play_sfx(&"SFX_UI_SELECT")
			_refresh_rows()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		if not event.is_echo():
			get_viewport().set_input_as_handled()
			_activate_row(_selected_idx)


func open_shrine(shrine_id: StringName = &"") -> void:
	_opened_frame = Engine.get_process_frames()
	_pending_close = false
	_selected_idx = 0
	_rest_and_save(shrine_id)
	if is_instance_valid(_feedback_label):
		_feedback_label.text = "HP/MP/STA RESTORED - SAVED"
		_feedback_label.text_color = EMERALD_GREEN
	refresh()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	_play_sfx(&"SFX_UI_SELECT")


func close_shrine() -> void:
	if not visible:
		return
	visible = false
	if get_tree() != null:
		get_tree().paused = false
	_play_sfx(&"SFX_UI_SELECT")
	closed.emit()


func refresh() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var gold_cnt: int = int(gs.get(&"gold")) if gs != null and gs.get(&"gold") != null else 0
	var shard_cnt: int = int(gs.call(&"get_item_count", &"CON_ANCIENT_SHARD")) if gs != null and gs.has_method(&"get_item_count") else 0
	if is_instance_valid(_currency_label):
		_currency_label.text = "GOLD: %03d    SHARDS: %d/5" % [clampi(gold_cnt, 0, 999), clampi(shard_cnt, 0, 5)]
	_refresh_rows()


func buy_item(item_id: StringName) -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return false

	var price: int = COST_HEAL_VIAL
	match item_id:
		&"CON_HEAL_VIAL":
			price = COST_HEAL_VIAL
		&"CON_MANA_FLASK":
			price = COST_MANA_FLASK
		&"CON_ANTIDOTE_HERB":
			price = COST_ANTIDOTE_HERB
		_:
			return false

	var cur_gold: int = int(gs.get(&"gold"))
	var cur_count: int = int(gs.call(&"get_item_count", item_id)) if gs.has_method(&"get_item_count") else 0
	if cur_count >= CONSUMABLE_CAP:
		_set_feedback("BAG FULL (MAX 5)", CRIMSON_RED)
		_play_sfx(&"SFX_DOOR_LOCKED")
		return false
	if cur_gold < price:
		_set_feedback("NEED %d GOLD" % price, CRIMSON_RED)
		_play_sfx(&"SFX_DOOR_LOCKED")
		return false

	if gs.has_method(&"add_gold"):
		gs.call(&"add_gold", -price)
	if gs.has_method(&"grant_item"):
		gs.call(&"grant_item", item_id, 1)

	_play_sfx(&"SFX_ITEM_PICKUP")
	_set_feedback("PURCHASED!", EMERALD_GREEN)
	refresh()
	return true


func temper(choice: StringName) -> bool:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method(&"apply_shard_tempering"):
		return false

	var ok: bool = bool(gs.call(&"apply_shard_tempering", choice))
	if not ok:
		if bool(gs.get(&"shard_tempering_used")):
			_set_feedback("ALREADY TEMPERED THIS RUN", CRIMSON_RED)
		else:
			_set_feedback("NEED 3 ANCIENT SHARDS", CRIMSON_RED)
		_play_sfx(&"SFX_DOOR_LOCKED")
		return false

	_sync_live_hero()
	_play_sfx(&"SFX_PUZZLE_SOLVED")
	match choice:
		&"sword":
			_set_feedback("TEMPERED: +1 SWORD DMG!", SUN_SPARK)
		&"hp":
			_set_feedback("TEMPERED: +2 MAX HP!", SUN_SPARK)
		&"mp":
			_set_feedback("TEMPERED: +20 MAX MP!", SUN_SPARK)
	refresh()
	return true


func _rest_and_save(shrine_id: StringName) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if gs.has_method(&"restore_full_stats"):
			gs.call(&"restore_full_stats")
		else:
			var max_hp_v: int = int(gs.get(&"max_hp"))
			var max_mp_v: int = int(gs.get(&"max_mp"))
			var max_sta_v: float = float(gs.get(&"max_sta"))
			gs.set(&"hp", max_hp_v)
			gs.set(&"mp", max_mp_v)
			gs.set(&"sta", max_sta_v)
			gs.set(&"toxin_active", false)
			gs.set(&"poison_immune_timer", 0.0)
			if gs.has_signal(&"stats_changed"):
				gs.emit_signal(&"stats_changed", max_hp_v, max_hp_v, max_mp_v, max_mp_v, max_sta_v, max_sta_v)

		var target_cp: StringName = StringName(gs.get(&"current_room")) if gs.get(&"current_room") != null else &"R01"
		var sid_str: String = String(shrine_id)
		if sid_str.begins_with("R") and sid_str.length() >= 3:
			target_cp = StringName(sid_str.left(3))
		gs.set(&"checkpoint_room", target_cp)

		if gs.has_method(&"save_checkpoint"):
			gs.call(&"save_checkpoint", target_cp)

	_sync_live_hero()


func _sync_live_hero() -> void:
	if get_tree() == null:
		return
	var heroes: Array[Node] = get_tree().get_nodes_in_group(&"player")
	if heroes.is_empty():
		var cur := get_tree().current_scene
		if cur != null:
			var h := cur.find_child("PLR_HERO", true, false)
			if h != null:
				heroes.append(h)
	for hero in heroes:
		if is_instance_valid(hero) and hero.has_method(&"sync_from_gamestate"):
			hero.call(&"sync_from_gamestate")


func _build_ui() -> void:
	var root := Control.new()
	root.name = &"ShrineRoot"
	root.size = Vector2(320.0, 240.0)
	add_child(root)

	var backdrop := ColorRect.new()
	backdrop.offset_right = 320.0
	backdrop.offset_bottom = 240.0
	backdrop.color = Color(0.0705882, 0.054902, 0.0941176, 0.72)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(backdrop)

	var panel := NinePatchRect.new()
	panel.name = &"ShrinePanel"
	panel.position = Vector2(18.0, 14.0)
	panel.size = Vector2(284.0, 212.0)
	panel.texture = PANEL_TEX
	panel.patch_margin_left = 16
	panel.patch_margin_top = 16
	panel.patch_margin_right = 16
	panel.patch_margin_bottom = 16
	root.add_child(panel)

	var title := BitmapText.new()
	title.position = Vector2(16.0, 14.0)
	title.size = Vector2(252.0, 10.0)
	title.centered_x = true
	title.text_color = LANTERN_AMBER
	title.text = "WARDEN'S BASIN SHRINE"
	panel.add_child(title)

	_currency_label = BitmapText.new()
	_currency_label.position = Vector2(16.0, 28.0)
	_currency_label.size = Vector2(252.0, 10.0)
	_currency_label.centered_x = true
	_currency_label.text_color = SUN_SPARK
	panel.add_child(_currency_label)

	var div1 := ColorRect.new()
	div1.position = Vector2(16.0, 41.0)
	div1.size = Vector2(252.0, 1.0)
	div1.color = WEATHERED_ASH
	div1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div1)

	_row_labels.clear()
	for i in range(ROW_IDS.size()):
		var y_off: float = 48.0 + float(i) * 16.0
		if i >= 3:
			y_off += 6.0
		if i == 6:
			y_off += 6.0

		var row := Control.new()
		row.name = StringName("Row_%s" % String(ROW_IDS[i]))
		row.position = Vector2(16.0, y_off)
		row.size = Vector2(252.0, 14.0)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_entered.connect(_on_row_hover.bind(i))
		row.gui_input.connect(_on_row_click.bind(i))

		var lbl := BitmapText.new()
		lbl.position = Vector2(2.0, 2.0)
		lbl.size = Vector2(248.0, 10.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		panel.add_child(row)
		_row_labels.append(lbl)

	_feedback_label = BitmapText.new()
	_feedback_label.position = Vector2(16.0, 186.0)
	_feedback_label.size = Vector2(252.0, 10.0)
	_feedback_label.centered_x = true
	_feedback_label.text_color = EMERALD_GREEN
	panel.add_child(_feedback_label)


func _refresh_rows() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var gold_cnt: int = int(gs.get(&"gold")) if gs != null and gs.get(&"gold") != null else 0
	var vials: int = int(gs.call(&"get_item_count", &"CON_HEAL_VIAL")) if gs != null and gs.has_method(&"get_item_count") else 0
	var flasks: int = int(gs.call(&"get_item_count", &"CON_MANA_FLASK")) if gs != null and gs.has_method(&"get_item_count") else 0
	var herbs: int = int(gs.call(&"get_item_count", &"CON_ANTIDOTE_HERB")) if gs != null and gs.has_method(&"get_item_count") else 0
	var shards: int = int(gs.call(&"get_item_count", &"CON_ANCIENT_SHARD")) if gs != null and gs.has_method(&"get_item_count") else 0
	var tempered: bool = bool(gs.get(&"shard_tempering_used")) if gs != null and gs.get(&"shard_tempering_used") != null else false

	var can_temper: bool = (shards >= SHARD_TEMPER_COST) and not tempered

	var labels_text: Array[String] = [
		"HEAL VIAL (%d/5)     20G" % vials,
		"MANA FLASK (%d/5)    20G" % flasks,
		"ANTIDOTE (%d/5)      15G" % herbs,
		"TEMPER +1 SWORD DMG (3S)",
		"TEMPER +2 MAX HP    (3S)",
		"TEMPER +20 MAX MP   (3S)",
		"LEAVE SHRINE",
	]
	var enabled_flags: Array[bool] = [
		gold_cnt >= COST_HEAL_VIAL and vials < CONSUMABLE_CAP,
		gold_cnt >= COST_MANA_FLASK and flasks < CONSUMABLE_CAP,
		gold_cnt >= COST_ANTIDOTE_HERB and herbs < CONSUMABLE_CAP,
		can_temper,
		can_temper,
		can_temper,
		true,
	]

	for i in range(_row_labels.size()):
		var lbl: BitmapText = _row_labels[i]
		var prefix: String = "> " if i == _selected_idx else "  "
		lbl.text = prefix + labels_text[i]
		if i == _selected_idx:
			lbl.text_color = SUN_SPARK if enabled_flags[i] else PALE_LIMESTONE
		else:
			lbl.text_color = PURE_PARCHMENT if enabled_flags[i] else SLATE_DIM


func _activate_row(idx: int) -> void:
	match ROW_IDS[clampi(idx, 0, ROW_IDS.size() - 1)]:
		&"buy_vial":
			buy_item(&"CON_HEAL_VIAL")
		&"buy_flask":
			buy_item(&"CON_MANA_FLASK")
		&"buy_herb":
			buy_item(&"CON_ANTIDOTE_HERB")
		&"temper_sword":
			temper(&"sword")
		&"temper_hp":
			temper(&"hp")
		&"temper_mp":
			temper(&"mp")
		&"leave":
			close_shrine()


func _on_row_hover(idx: int) -> void:
	if _selected_idx != idx:
		_selected_idx = idx
		_play_sfx(&"SFX_UI_SELECT")
		_refresh_rows()


func _on_row_click(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_selected_idx = idx
			_refresh_rows()
			_activate_row(idx)


func _set_feedback(msg: String, tint: Color) -> void:
	if is_instance_valid(_feedback_label):
		_feedback_label.text = msg
		_feedback_label.text_color = tint


func _play_sfx(sfx_id: StringName) -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", sfx_id)
