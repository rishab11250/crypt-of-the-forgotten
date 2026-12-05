class_name PauseMenu
extends CanvasLayer

signal resumed()
signal restart_requested()
signal quit_to_title_requested()

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const PANEL_TEX: Texture2D = preload("res://assets/ui/UI_FRAME_PANEL.png")
const SLOT_TEX: Texture2D = preload("res://assets/ui/UI_INVENTORY_SLOT.png")
const MINIMAP_TEX: Texture2D = preload("res://assets/ui/UI_MINIMAP_TILES.png")

const TEX_RUSTED_BLADE: Texture2D = preload("res://assets/items/WPN_RUSTED_BLADE.png")
const TEX_RUNED_LONGSWORD: Texture2D = preload("res://assets/items/WPN_RUNED_LONGSWORD.png")
const TEX_CRYPT_LANTERN: Texture2D = preload("res://assets/items/WPN_CRYPT_LANTERN.png")
const TEX_EMBER_RING: Texture2D = preload("res://assets/items/REL_EMBER_RING.png")
const TEX_IRON_BUCKLER: Texture2D = preload("res://assets/items/SHD_IRON_BUCKLER.png")
const TEX_LEATHER_MAIL: Texture2D = preload("res://assets/items/ARM_LEATHER_MAIL.png")
const TEX_WARDEN_PLATE: Texture2D = preload("res://assets/items/ARM_WARDEN_PLATE.png")
const TEX_HEART_VESSEL: Texture2D = preload("res://assets/items/REL_HEART_VESSEL.png")
const TEX_SHADOW_CLOAK: Texture2D = preload("res://assets/items/REL_SHADOW_CLOAK.png")
const TEX_HEAL_VIAL: Texture2D = preload("res://assets/items/CON_HEAL_VIAL.png")
const TEX_MANA_FLASK: Texture2D = preload("res://assets/items/CON_MANA_FLASK.png")
const TEX_ANTIDOTE_HERB: Texture2D = preload("res://assets/items/CON_ANTIDOTE_HERB.png")
const TEX_ANCIENT_SHARD: Texture2D = preload("res://assets/items/CON_ANCIENT_SHARD.png")

const OBSIDIAN_INK: Color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
const PURE_PARCHMENT: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const PALE_LIMESTONE: Color = Color(0.588235, 0.580392, 0.639216, 1.0)
const WEATHERED_ASH: Color = Color(0.290196, 0.27451, 0.360784, 1.0)
const LANTERN_AMBER: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const SUN_SPARK: Color = Color(1.0, 0.941176, 0.541176, 1.0)
const MANA_CYAN: Color = Color(0.576471, 0.862745, 0.815686, 1.0)
const DIM_UNOWNED: Color = Color(0.3, 0.28, 0.35, 0.45)

const FLOOR_ROOMS: Dictionary = {
	1: {
		&"R07": Vector2i(0, 0),
		&"R05": Vector2i(0, 1),
		&"R06": Vector2i(1, 1),
		&"R04": Vector2i(0, 2),
		&"R02": Vector2i(0, 3),
		&"R01": Vector2i(1, 3),
		&"R03": Vector2i(2, 3),
	},
	2: {
		&"R13": Vector2i(0, 0),
		&"R11": Vector2i(2, 0),
		&"R09": Vector2i(0, 1),
		&"R08": Vector2i(1, 1),
		&"R10": Vector2i(2, 1),
		&"R12": Vector2i(3, 1),
		&"R14": Vector2i(3, 2),
	},
	3: {
		&"R20": Vector2i(1, 0),
		&"R18": Vector2i(1, 1),
		&"R19": Vector2i(2, 1),
		&"R16": Vector2i(0, 2),
		&"R15": Vector2i(1, 2),
		&"R17": Vector2i(2, 2),
	},
}

const FLOOR_EDGES: Dictionary = {
	1: [
		[&"R01", &"R02"], [&"R01", &"R03"], [&"R02", &"R04"],
		[&"R04", &"R05"], [&"R05", &"R06"], [&"R05", &"R07"],
	],
	2: [
		[&"R08", &"R09"], [&"R08", &"R10"], [&"R09", &"R13"],
		[&"R10", &"R11"], [&"R10", &"R12"], [&"R12", &"R14"],
	],
	3: [
		[&"R15", &"R16"], [&"R15", &"R17"], [&"R15", &"R18"],
		[&"R18", &"R19"], [&"R18", &"R20"],
	],
}

const SECRET_ROOMS: Array[StringName] = [&"R13", &"R19"]
const SHRINE_ROOMS: Array[StringName] = [&"R03", &"R18"]
const PUZZLE_ROOMS: Array[StringName] = [&"R04", &"R10", &"R16"]
const LOCKED_ROOMS: Array[StringName] = [&"R07", &"R14"]

const BUTTON_IDS: Array[StringName] = [&"resume", &"restart", &"quit"]
const BUTTON_LABELS: Array[String] = ["RESUME", "RESTART", "QUIT TITLE"]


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


var _root_ctrl: Control = null
var _wpn_icon: Sprite2D = null
var _tool_icon: Sprite2D = null
var _shd_icon: Sprite2D = null
var _arm_icon: Sprite2D = null
var _gear_label: BitmapText = null

var _rel_heart_icon: Sprite2D = null
var _rel_cloak_icon: Sprite2D = null
var _rel_ring_icon: Sprite2D = null

var _vial_label: BitmapText = null
var _flask_label: BitmapText = null
var _herb_label: BitmapText = null
var _shard_label: BitmapText = null
var _keys_gold_label: BitmapText = null

var _map_title: BitmapText = null
var _map_room_label: BitmapText = null
var _map_edges_root: Node2D = null
var _map_tiles_root: Node2D = null
var _minimap_sprites: Dictionary = {}

var _selected_button: int = 0
var _button_labels: Array[BitmapText] = []
var _opened_frame: int = -1
var _pending_close: bool = false
var _pending_restart: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	visible = false
	_build_ui()


func _exit_tree() -> void:
	_minimap_sprites.clear()
	_button_labels.clear()


func _process(_delta: float) -> void:
	if not visible:
		_pending_close = false
		_pending_restart = false
		return
	if _pending_restart:
		_pending_restart = false
		_pending_close = false
		_play_select_sfx()
		close_menu()
		restart_requested.emit()
		return
	if _pending_close:
		_pending_close = false
		_play_select_sfx()
		close_menu()
		resumed.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Engine.get_process_frames() == _opened_frame:
		return

	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"inventory") or event.is_action_pressed(&"ui_cancel"):
		if not event.is_echo():
			_pending_close = true
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"restart"):
		if not event.is_echo():
			_pending_restart = true
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed(&"move_up") or event.is_action_pressed(&"ui_up"):
		if not event.is_echo():
			_selected_button = (_selected_button - 1 + BUTTON_IDS.size()) % BUTTON_IDS.size()
			_play_select_sfx()
			_update_button_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"move_down") or event.is_action_pressed(&"ui_down"):
		if not event.is_echo():
			_selected_button = (_selected_button + 1) % BUTTON_IDS.size()
			_play_select_sfx()
			_update_button_visuals()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"interact") or event.is_action_pressed(&"attack") or event.is_action_pressed(&"ui_accept"):
		if not event.is_echo():
			get_viewport().set_input_as_handled()
			_activate_button(_selected_button)


func open_menu() -> void:
	_opened_frame = Engine.get_process_frames()
	_pending_close = false
	_pending_restart = false
	_selected_button = 0
	refresh()
	_update_button_visuals()
	visible = true
	if get_tree() != null:
		get_tree().paused = true
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null:
		if audio.has_method(&"set_ducked"):
			audio.call(&"set_ducked", true)
		if audio.has_method(&"play_sfx"):
			audio.call(&"play_sfx", &"SFX_UI_SELECT")


func close_menu() -> void:
	visible = false
	if get_tree() != null:
		get_tree().paused = false
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_ducked"):
		audio.call(&"set_ducked", false)


func refresh() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var equipped: Dictionary = {}
	if gs != null and gs.has_method(&"get_equipped_dict"):
		equipped = gs.call(&"get_equipped_dict")

	var wpn: StringName = StringName(equipped.get("weapon", &"WPN_RUSTED_BLADE"))
	if is_instance_valid(_wpn_icon):
		_wpn_icon.texture = TEX_RUNED_LONGSWORD if wpn == &"WPN_RUNED_LONGSWORD" else TEX_RUSTED_BLADE

	var has_lantern: bool = _gs_has(gs, &"WPN_CRYPT_LANTERN")
	var has_ring: bool = _gs_has(gs, &"REL_EMBER_RING")
	if is_instance_valid(_tool_icon):
		if not has_lantern and not has_ring:
			_tool_icon.visible = false
		else:
			_tool_icon.visible = true
			var active_skill: StringName = &"WPN_CRYPT_LANTERN"
			if gs != null and gs.get(&"active_slot1_skill") != null:
				active_skill = StringName(gs.get(&"active_slot1_skill"))
			_tool_icon.texture = TEX_EMBER_RING if (active_skill == &"REL_EMBER_RING" and has_ring) or (not has_lantern and has_ring) else TEX_CRYPT_LANTERN

	var has_buckler: bool = _gs_has(gs, &"SHD_IRON_BUCKLER") or StringName(equipped.get("shield", &"")) == &"SHD_IRON_BUCKLER"
	if is_instance_valid(_shd_icon):
		_shd_icon.visible = has_buckler

	var has_plate: bool = _gs_has(gs, &"ARM_WARDEN_PLATE") or StringName(equipped.get("armor", &"")) == &"ARM_WARDEN_PLATE"
	if is_instance_valid(_arm_icon):
		_arm_icon.texture = TEX_WARDEN_PLATE if has_plate else TEX_LEATHER_MAIL

	if is_instance_valid(_gear_label):
		var wpn_str: String = "RUNED SWORD" if wpn == &"WPN_RUNED_LONGSWORD" else "RUSTED BLADE"
		var arm_str: String = "WARDEN PLATE" if has_plate else "LEATHER MAIL"
		_gear_label.text = "%s\n%s" % [wpn_str, arm_str]

	if is_instance_valid(_rel_heart_icon):
		_rel_heart_icon.modulate = Color.WHITE if _gs_has(gs, &"REL_HEART_VESSEL") else DIM_UNOWNED
	if is_instance_valid(_rel_cloak_icon):
		_rel_cloak_icon.modulate = Color.WHITE if _gs_has(gs, &"REL_SHADOW_CLOAK") else DIM_UNOWNED
	if is_instance_valid(_rel_ring_icon):
		_rel_ring_icon.modulate = Color.WHITE if has_ring else DIM_UNOWNED

	var vials: int = _gs_count(gs, &"CON_HEAL_VIAL")
	var flasks: int = _gs_count(gs, &"CON_MANA_FLASK")
	var herbs: int = _gs_count(gs, &"CON_ANTIDOTE_HERB")
	var shards: int = _gs_count(gs, &"CON_ANCIENT_SHARD")
	var key_cnt: int = int(gs.get(&"keys")) if gs != null and gs.get(&"keys") != null else 0
	var gold_cnt: int = int(gs.get(&"gold")) if gs != null and gs.get(&"gold") != null else 0

	if is_instance_valid(_vial_label):
		_vial_label.text = "x%d" % vials
	if is_instance_valid(_flask_label):
		_flask_label.text = "x%d" % flasks
	if is_instance_valid(_herb_label):
		_herb_label.text = "x%d" % herbs
	if is_instance_valid(_shard_label):
		_shard_label.text = "%d/5" % shards
	if is_instance_valid(_keys_gold_label):
		_keys_gold_label.text = "K:%d  G:%03d" % [clampi(key_cnt, 0, 9), clampi(gold_cnt, 0, 999)]

	_refresh_minimap(gs)


func is_minimap_room_visible(room_id: StringName) -> bool:
	var sp: Sprite2D = _minimap_sprites.get(StringName(room_id), null) as Sprite2D
	return sp != null and sp.visible


func get_minimap_tile_coords(room_id: StringName) -> Vector2i:
	var sp: Sprite2D = _minimap_sprites.get(StringName(room_id), null) as Sprite2D
	if sp == null:
		return Vector2i(-1, -1)
	return Vector2i(int(sp.region_rect.position.x) / 8, int(sp.region_rect.position.y) / 8)


func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = &"PauseRoot"
	_root_ctrl.size = Vector2(320.0, 240.0)
	add_child(_root_ctrl)

	var backdrop := ColorRect.new()
	backdrop.offset_right = 320.0
	backdrop.offset_bottom = 240.0
	backdrop.color = Color(0.0705882, 0.054902, 0.0941176, 0.78)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_root_ctrl.add_child(backdrop)

	var panel := NinePatchRect.new()
	panel.name = &"PausePanel"
	panel.position = Vector2(12.0, 12.0)
	panel.size = Vector2(296.0, 216.0)
	panel.texture = PANEL_TEX
	panel.patch_margin_left = 16
	panel.patch_margin_top = 16
	panel.patch_margin_right = 16
	panel.patch_margin_bottom = 16
	_root_ctrl.add_child(panel)

	var inv_title := BitmapText.new()
	inv_title.position = Vector2(16.0, 14.0)
	inv_title.size = Vector2(140.0, 10.0)
	inv_title.text_color = LANTERN_AMBER
	inv_title.text = "EQUIPMENT"
	panel.add_child(inv_title)

	# 3 Equipment Slots + Armor Icon
	for i in range(3):
		var slot := Sprite2D.new()
		slot.position = Vector2(16.0 + float(i) * 26.0, 26.0)
		slot.texture = SLOT_TEX
		slot.centered = false
		slot.region_enabled = true
		slot.region_rect = Rect2(0, 0, 24, 24)
		panel.add_child(slot)

	_wpn_icon = Sprite2D.new()
	_wpn_icon.position = Vector2(20.0, 30.0)
	_wpn_icon.texture = TEX_RUSTED_BLADE
	_wpn_icon.centered = false
	panel.add_child(_wpn_icon)

	_tool_icon = Sprite2D.new()
	_tool_icon.position = Vector2(46.0, 30.0)
	_tool_icon.texture = TEX_CRYPT_LANTERN
	_tool_icon.centered = false
	panel.add_child(_tool_icon)

	_shd_icon = Sprite2D.new()
	_shd_icon.position = Vector2(72.0, 30.0)
	_shd_icon.texture = TEX_IRON_BUCKLER
	_shd_icon.centered = false
	panel.add_child(_shd_icon)

	var arm_slot := Sprite2D.new()
	arm_slot.position = Vector2(100.0, 26.0)
	arm_slot.texture = SLOT_TEX
	arm_slot.centered = false
	arm_slot.region_enabled = true
	arm_slot.region_rect = Rect2(0, 0, 24, 24)
	panel.add_child(arm_slot)

	_arm_icon = Sprite2D.new()
	_arm_icon.position = Vector2(104.0, 30.0)
	_arm_icon.texture = TEX_LEATHER_MAIL
	_arm_icon.centered = false
	panel.add_child(_arm_icon)

	_gear_label = BitmapText.new()
	_gear_label.position = Vector2(16.0, 54.0)
	_gear_label.size = Vector2(140.0, 22.0)
	_gear_label.text_color = PALE_LIMESTONE
	panel.add_child(_gear_label)

	var relic_title := BitmapText.new()
	relic_title.position = Vector2(16.0, 80.0)
	relic_title.size = Vector2(140.0, 10.0)
	relic_title.text_color = LANTERN_AMBER
	relic_title.text = "RELICS"
	panel.add_child(relic_title)

	_rel_heart_icon = Sprite2D.new()
	_rel_heart_icon.position = Vector2(20.0, 94.0)
	_rel_heart_icon.texture = TEX_HEART_VESSEL
	_rel_heart_icon.centered = false
	panel.add_child(_rel_heart_icon)

	_rel_cloak_icon = Sprite2D.new()
	_rel_cloak_icon.position = Vector2(44.0, 94.0)
	_rel_cloak_icon.texture = TEX_SHADOW_CLOAK
	_rel_cloak_icon.centered = false
	panel.add_child(_rel_cloak_icon)

	_rel_ring_icon = Sprite2D.new()
	_rel_ring_icon.position = Vector2(68.0, 94.0)
	_rel_ring_icon.texture = TEX_EMBER_RING
	_rel_ring_icon.centered = false
	panel.add_child(_rel_ring_icon)

	var item_title := BitmapText.new()
	item_title.position = Vector2(16.0, 118.0)
	item_title.size = Vector2(140.0, 10.0)
	item_title.text_color = LANTERN_AMBER
	item_title.text = "SUPPLIES"
	panel.add_child(item_title)

	var icon_data: Array = [
		[TEX_HEAL_VIAL, Vector2(16.0, 132.0), "_vial_label"],
		[TEX_MANA_FLASK, Vector2(76.0, 132.0), "_flask_label"],
		[TEX_ANTIDOTE_HERB, Vector2(16.0, 152.0), "_herb_label"],
		[TEX_ANCIENT_SHARD, Vector2(76.0, 152.0), "_shard_label"],
	]
	for entry in icon_data:
		var sp := Sprite2D.new()
		sp.position = entry[1]
		sp.texture = entry[0]
		sp.centered = false
		panel.add_child(sp)
		var lbl := BitmapText.new()
		lbl.position = entry[1] + Vector2(20.0, 4.0)
		lbl.size = Vector2(40.0, 10.0)
		lbl.text_color = PURE_PARCHMENT
		panel.add_child(lbl)
		set(entry[2], lbl)

	_keys_gold_label = BitmapText.new()
	_keys_gold_label.position = Vector2(16.0, 178.0)
	_keys_gold_label.size = Vector2(140.0, 12.0)
	_keys_gold_label.text_color = SUN_SPARK
	panel.add_child(_keys_gold_label)

	# Vertical Divider
	var div := ColorRect.new()
	div.position = Vector2(158.0, 14.0)
	div.size = Vector2(1.0, 188.0)
	div.color = WEATHERED_ASH
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div)

	# Right Column: Minimap + Buttons
	_map_title = BitmapText.new()
	_map_title.position = Vector2(168.0, 14.0)
	_map_title.size = Vector2(116.0, 10.0)
	_map_title.text_color = LANTERN_AMBER
	_map_title.text = "FLOOR 1 MAP"
	panel.add_child(_map_title)

	var map_bg := ColorRect.new()
	map_bg.position = Vector2(168.0, 26.0)
	map_bg.size = Vector2(112.0, 86.0)
	map_bg.color = OBSIDIAN_INK
	map_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(map_bg)

	_map_edges_root = Node2D.new()
	_map_edges_root.name = &"MinimapEdges"
	_map_edges_root.position = Vector2(182.0, 34.0)
	panel.add_child(_map_edges_root)

	_map_tiles_root = Node2D.new()
	_map_tiles_root.name = &"MinimapRoot"
	_map_tiles_root.position = Vector2(182.0, 34.0)
	panel.add_child(_map_tiles_root)

	_minimap_sprites.clear()
	for r_num in range(1, 21):
		var rid := StringName("R%02d" % r_num)
		var sp := Sprite2D.new()
		sp.name = StringName("Minimap_%s" % String(rid))
		sp.texture = MINIMAP_TEX
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = Rect2(0, 0, 8, 8)
		sp.visible = false
		_map_tiles_root.add_child(sp)
		_minimap_sprites[rid] = sp

	_map_room_label = BitmapText.new()
	_map_room_label.position = Vector2(168.0, 116.0)
	_map_room_label.size = Vector2(116.0, 10.0)
	_map_room_label.text_color = MANA_CYAN
	_map_room_label.text = "ROOM: R01"
	panel.add_child(_map_room_label)

	_button_labels.clear()
	for i in range(BUTTON_IDS.size()):
		var row := Control.new()
		row.name = StringName("Btn_%s" % String(BUTTON_IDS[i]))
		row.position = Vector2(168.0, 138.0 + float(i) * 18.0)
		row.size = Vector2(112.0, 16.0)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_entered.connect(_on_btn_mouse_entered.bind(i))
		row.gui_input.connect(_on_btn_gui_input.bind(i))

		var lbl := BitmapText.new()
		lbl.position = Vector2(2.0, 4.0)
		lbl.size = Vector2(108.0, 10.0)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		panel.add_child(row)
		_button_labels.append(lbl)


func _refresh_minimap(gs: Node) -> void:
	var cur_room: StringName = &"R01"
	var visited_set: Dictionary = {}
	if gs != null:
		if gs.get(&"current_room") != null:
			cur_room = StringName(gs.get(&"current_room"))
		var v_val: Variant = gs.get(&"visited_rooms")
		if v_val is Array:
			for r in v_val:
				visited_set[String(r)] = true

	var cur_floor: int = 1
	for f in [1, 2, 3]:
		var floor_dict: Dictionary = FLOOR_ROOMS[f]
		if floor_dict.has(cur_room):
			cur_floor = f
			break

	if is_instance_valid(_map_title):
		_map_title.text = "FLOOR %d MAP" % cur_floor
	if is_instance_valid(_map_room_label):
		_map_room_label.text = "LOC: %s" % String(cur_room)

	for child in _map_edges_root.get_children():
		child.queue_free()

	for rid in _minimap_sprites.keys():
		var sp: Sprite2D = _minimap_sprites[rid]
		sp.visible = false

	var active_floor_rooms: Dictionary = FLOOR_ROOMS[cur_floor]
	var step_x: float = 20.0
	var step_y: float = 18.0

	for rid in active_floor_rooms.keys():
		var is_visited: bool = visited_set.has(String(rid)) or (rid == cur_room)
		if (rid in SECRET_ROOMS) and not is_visited:
			continue
		var grid_pos: Vector2i = active_floor_rooms[rid]
		var sp: Sprite2D = _minimap_sprites.get(rid, null) as Sprite2D
		if sp == null:
			continue
		sp.position = Vector2(float(grid_pos.x) * step_x, float(grid_pos.y) * step_y)
		var tile_coord: Vector2i = _resolve_minimap_tile(rid, cur_room, is_visited)
		sp.region_rect = Rect2(float(tile_coord.x * 8), float(tile_coord.y * 8), 8.0, 8.0)
		sp.visible = true

	var edges: Array = FLOOR_EDGES[cur_floor]
	for pair in edges:
		var a: StringName = pair[0]
		var b: StringName = pair[1]
		var a_vis: bool = visited_set.has(String(a)) or (a == cur_room)
		var b_vis: bool = visited_set.has(String(b)) or (b == cur_room)
		if ((a in SECRET_ROOMS) and not a_vis) or ((b in SECRET_ROOMS) and not b_vis):
			continue
		if not a_vis and not b_vis:
			continue
		var pa: Vector2i = active_floor_rooms[a]
		var pb: Vector2i = active_floor_rooms[b]
		var va := Vector2(float(pa.x) * step_x + 4.0, float(pa.y) * step_y + 4.0)
		var vb := Vector2(float(pb.x) * step_x + 4.0, float(pb.y) * step_y + 4.0)
		var line := ColorRect.new()
		line.color = WEATHERED_ASH
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_equal_approx(va.x, vb.x):
			line.position = Vector2(va.x - 1.0, minf(va.y, vb.y))
			line.size = Vector2(2.0, absf(vb.y - va.y))
		else:
			line.position = Vector2(minf(va.x, vb.x), va.y - 1.0)
			line.size = Vector2(absf(vb.x - va.x), 2.0)
		_map_edges_root.add_child(line)


func _resolve_minimap_tile(rid: StringName, cur_room: StringName, is_visited: bool) -> Vector2i:
	if rid == cur_room:
		return Vector2i(2, 0)
	if not is_visited:
		return Vector2i(0, 0)
	if rid == &"R20":
		return Vector2i(2, 1)
	if rid in SECRET_ROOMS:
		return Vector2i(3, 1)
	if rid in SHRINE_ROOMS:
		return Vector2i(3, 0)
	if rid in PUZZLE_ROOMS:
		return Vector2i(1, 1)
	if rid in LOCKED_ROOMS:
		return Vector2i(0, 1)
	return Vector2i(1, 0)


func _update_button_visuals() -> void:
	for i in range(_button_labels.size()):
		var lbl: BitmapText = _button_labels[i]
		if i == _selected_button:
			lbl.text = "> " + BUTTON_LABELS[i]
			lbl.text_color = SUN_SPARK
		else:
			lbl.text = "  " + BUTTON_LABELS[i]
			lbl.text_color = PURE_PARCHMENT


func _activate_button(idx: int) -> void:
	var btn_id: StringName = BUTTON_IDS[clampi(idx, 0, BUTTON_IDS.size() - 1)]
	_play_select_sfx()
	close_menu()
	match btn_id:
		&"resume":
			resumed.emit()
		&"restart":
			restart_requested.emit()
		&"quit":
			quit_to_title_requested.emit()


func _on_btn_mouse_entered(idx: int) -> void:
	if _selected_button != idx:
		_selected_button = idx
		_play_select_sfx()
		_update_button_visuals()


func _on_btn_gui_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_activate_button(idx)


func _gs_has(gs: Node, item_id: StringName) -> bool:
	if gs == null or not gs.has_method(&"has_item"):
		return false
	return bool(gs.call(&"has_item", item_id))


func _gs_count(gs: Node, item_id: StringName) -> int:
	if gs == null or not gs.has_method(&"get_item_count"):
		return 0
	return int(gs.call(&"get_item_count", item_id))


func _play_select_sfx() -> void:
	var audio: Node = get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", &"SFX_UI_SELECT")
