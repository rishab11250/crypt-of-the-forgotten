class_name HUDController
extends CanvasLayer

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const HEART_TEX: Texture2D = preload("res://assets/ui/UI_HUD_HEART.png")
const MANA_TEX: Texture2D = preload("res://assets/ui/UI_HUD_MANA.png")
const SLOT_TEX: Texture2D = preload("res://assets/ui/UI_INVENTORY_SLOT.png")
const BOSS_BAR_TEX: Texture2D = preload("res://assets/ui/UI_BOSS_BAR.png")

const SHIELD_ICON_TEX: Texture2D = preload("res://assets/items/SHD_IRON_BUCKLER.png")
const RUSTED_BLADE_TEX: Texture2D = preload("res://assets/items/WPN_RUSTED_BLADE.png")
const RUNED_LONGSWORD_TEX: Texture2D = preload("res://assets/items/WPN_RUNED_LONGSWORD.png")
const CRYPT_LANTERN_TEX: Texture2D = preload("res://assets/items/WPN_CRYPT_LANTERN.png")
const EMBER_RING_TEX: Texture2D = preload("res://assets/items/REL_EMBER_RING.png")

const MAX_HEARTS: int = 9
const MAX_MANAS: int = 8
const BOSS_TITLE_TEXT: String = "MALAKOR, THE FORGOTTEN KING"

const STAMINA_COLOR_NORMAL: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const STAMINA_COLOR_BREAK: Color = Color(0.921569, 0.294118, 0.337255, 1.0)
const TOXIN_HEART_MODULATE: Color = Color(0.65, 1.0, 0.65, 1.0)
const TOXIN_COLOR_ACTIVE: Color = Color(0.419608, 0.878431, 0.388235, 1.0)
const TOXIN_COLOR_IMMUNE: Color = Color(0.576471, 0.862745, 0.815686, 1.0)
const BANNER_TEXT_COLOR: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const BANNER_PAUSED_COLOR: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const OBSIDIAN_INK: Color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
const BURNISHED_BRONZE: Color = Color(0.639216, 0.388235, 0.172549, 1.0)
const ROYAL_GOLD: Color = Color(0.85098, 0.576471, 0.168627, 1.0)

var zone_a: Node2D = null
var zone_b: Node2D = null
var zone_c: Node2D = null
var zone_d: Node2D = null

var stamina_fill: ColorRect = null
var stamina_edge: ColorRect = null
var slot_0_icon: Sprite2D = null
var slot_1_icon: Sprite2D = null

var _hearts: Array[Sprite2D] = []
var _manas: Array[Sprite2D] = []
var _key_glyphs: Array[Sprite2D] = []
var _gold_glyphs: Array[Sprite2D] = []
var _slot_2_icon: Sprite2D = null

var _toxin_badge: Node2D = null
var _toxin_border: ColorRect = null
var _toxin_glyphs: Array[Sprite2D] = []

var _status_banner: Node2D = null
var _banner_border: ColorRect = null
var _banner_bg: ColorRect = null
var _banner_glyph_root: Node2D = null

var _boss_bar: Node2D = null
var _boss_bar_frame: Sprite2D = null
var _boss_bar_fill: Sprite2D = null
var _boss_title_root: Node2D = null
var _bound_boss: Node = null
var _boss_phase: int = 1

var _guard_break_flash_timer: float = 0.0
var _banner_timer: float = 0.0
var _banner_text: String = ""
var _paused_visible: bool = false
var _saved_toast_text: String = ""
var _saved_toast_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_ensure_hud_structure()
	_cache_scene_nodes()
	_build_slot_2_icon()
	_build_toxin_badge()
	_build_status_banner()
	_build_boss_bar()
	_connect_gamestate_signals()
	_sync_initial_from_game_state()


func _exit_tree() -> void:
	_disconnect_gamestate_signals()
	_unbind_boss()


func _process(delta: float) -> void:
	if _guard_break_flash_timer > 0.0:
		_guard_break_flash_timer = maxf(0.0, _guard_break_flash_timer - delta)
		if is_instance_valid(stamina_fill):
			stamina_fill.color = STAMINA_COLOR_BREAK if _guard_break_flash_timer > 0.0 else STAMINA_COLOR_NORMAL

	if not _paused_visible and _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if _banner_timer <= 0.0:
			_hide_banner_visual()


static func glyph_rect(ch: String) -> Rect2:
	if ch.is_empty():
		return Rect2(0, 0, 8, 8)
	var code: int = clampi(ch.unicode_at(0) - 0x20, 0, 95)
	return Rect2((code % 16) * 8, (code / 16) * 8, 8, 8)


func _ensure_hud_structure() -> void:
	if get_node_or_null("ZoneA_HealthStamina") == null:
		_build_full_hud_bar()
		return

	var za: Node2D = get_node_or_null("ZoneA_HealthStamina") as Node2D
	if za != null and za.get_node_or_null("Heart_8") == null:
		var h8 := Sprite2D.new()
		h8.name = &"Heart_8"
		h8.position = Vector2(92.0, 1.0)
		h8.texture = HEART_TEX
		h8.centered = false
		h8.region_enabled = true
		h8.region_rect = Rect2(0, 0, 16, 16)
		h8.visible = false
		za.add_child(h8)

	var zb: Node2D = get_node_or_null("ZoneB_Mana") as Node2D
	if zb != null:
		for i in range(6, MAX_MANAS):
			var node_name := "Mana_%d" % i
			if zb.get_node_or_null(node_name) == null:
				var m := Sprite2D.new()
				m.name = StringName(node_name)
				m.position = Vector2(114.0 + float(i) * 9.0, 3.0)
				m.texture = MANA_TEX
				m.centered = false
				m.region_enabled = true
				m.region_rect = Rect2(0, 0, 16, 16)
				m.visible = false
				zb.add_child(m)


func _build_full_hud_bar() -> void:
	var backdrop := ColorRect.new()
	backdrop.name = &"HUD_Backdrop"
	backdrop.offset_right = 320.0
	backdrop.offset_bottom = 23.0
	backdrop.color = OBSIDIAN_INK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var divider := ColorRect.new()
	divider.name = &"HUD_Divider"
	divider.offset_top = 23.0
	divider.offset_right = 320.0
	divider.offset_bottom = 24.0
	divider.color = BURNISHED_BRONZE
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(divider)

	var za := Node2D.new()
	za.name = &"ZoneA_HealthStamina"
	add_child(za)
	for i in range(MAX_HEARTS):
		var h := Sprite2D.new()
		h.name = StringName("Heart_%d" % i)
		h.position = Vector2(4.0 + float(i) * 11.0, 1.0)
		h.texture = HEART_TEX
		h.centered = false
		h.region_enabled = true
		h.region_rect = Rect2(0, 0, 16, 16)
		za.add_child(h)

	var sta_border := ColorRect.new()
	sta_border.name = &"Stamina_Border"
	sta_border.offset_left = 4.0
	sta_border.offset_top = 18.0
	sta_border.offset_right = 104.0
	sta_border.offset_bottom = 22.0
	sta_border.color = Color(0.290196, 0.27451, 0.360784, 1.0)
	sta_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	za.add_child(sta_border)

	var sta_track := ColorRect.new()
	sta_track.name = &"Stamina_Track"
	sta_track.offset_left = 5.0
	sta_track.offset_top = 19.0
	sta_track.offset_right = 103.0
	sta_track.offset_bottom = 21.0
	sta_track.color = Color(0.117647, 0.101961, 0.168627, 1.0)
	sta_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	za.add_child(sta_track)

	var sta_fill := ColorRect.new()
	sta_fill.name = &"Stamina_Fill"
	sta_fill.offset_left = 5.0
	sta_fill.offset_top = 19.0
	sta_fill.offset_right = 103.0
	sta_fill.offset_bottom = 21.0
	sta_fill.color = STAMINA_COLOR_NORMAL
	sta_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	za.add_child(sta_fill)

	var sta_edge := ColorRect.new()
	sta_edge.name = &"Stamina_Edge"
	sta_edge.offset_left = 102.0
	sta_edge.offset_top = 19.0
	sta_edge.offset_right = 103.0
	sta_edge.offset_bottom = 21.0
	sta_edge.color = Color(1.0, 0.941176, 0.541176, 1.0)
	sta_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	za.add_child(sta_edge)

	var zb := Node2D.new()
	zb.name = &"ZoneB_Mana"
	add_child(zb)
	for i in range(MAX_MANAS):
		var m := Sprite2D.new()
		m.name = StringName("Mana_%d" % i)
		m.position = Vector2(114.0 + float(i) * 9.0, 3.0)
		m.texture = MANA_TEX
		m.centered = false
		m.region_enabled = true
		m.region_rect = Rect2(0, 0, 16, 16)
		zb.add_child(m)

	var zc := Node2D.new()
	zc.name = &"ZoneC_Equipment"
	add_child(zc)
	for i in range(3):
		var slot := Sprite2D.new()
		slot.name = StringName("Slot_%d" % i)
		slot.position = Vector2(194.0 + float(i) * 25.0, 0.0)
		slot.texture = SLOT_TEX
		slot.centered = false
		slot.region_enabled = true
		slot.region_rect = Rect2(0, 0, 24, 24)
		zc.add_child(slot)

		var icon := Sprite2D.new()
		icon.name = StringName("Slot_%d_Icon" % i)
		icon.position = Vector2(198.0 + float(i) * 25.0, 4.0)
		icon.centered = false
		if i == 0:
			icon.texture = RUSTED_BLADE_TEX
		elif i == 1:
			icon.texture = CRYPT_LANTERN_TEX
			icon.visible = false
		else:
			icon.texture = SHIELD_ICON_TEX
			icon.visible = false
		zc.add_child(icon)

	var zd := Node2D.new()
	zd.name = &"ZoneD_KeysGold"
	add_child(zd)
	for i in range(3):
		var kg := Sprite2D.new()
		kg.name = StringName("KeyGlyph_%d" % i)
		kg.position = Vector2(274.0 + float(i) * 8.0, 2.0)
		kg.texture = FONT_BITMAP
		kg.centered = false
		kg.region_enabled = true
		kg.region_rect = glyph_rect("K:0".substr(i, 1))
		zd.add_child(kg)

	for i in range(5):
		var gg := Sprite2D.new()
		gg.name = StringName("GoldGlyph_%d" % i)
		gg.position = Vector2(274.0 + float(i) * 8.0, 12.0)
		gg.texture = FONT_BITMAP
		gg.centered = false
		gg.region_enabled = true
		gg.region_rect = glyph_rect("G:000".substr(i, 1))
		gg.modulate = STAMINA_COLOR_NORMAL
		zd.add_child(gg)


func _cache_scene_nodes() -> void:
	zone_a = get_node_or_null("ZoneA_HealthStamina") as Node2D
	zone_b = get_node_or_null("ZoneB_Mana") as Node2D
	zone_c = get_node_or_null("ZoneC_Equipment") as Node2D
	zone_d = get_node_or_null("ZoneD_KeysGold") as Node2D

	if zone_a != null:
		stamina_fill = zone_a.get_node_or_null("Stamina_Fill") as ColorRect
		stamina_edge = zone_a.get_node_or_null("Stamina_Edge") as ColorRect
	if zone_c != null:
		slot_0_icon = zone_c.get_node_or_null("Slot_0_Icon") as Sprite2D
		slot_1_icon = zone_c.get_node_or_null("Slot_1_Icon") as Sprite2D

	_hearts.clear()
	if zone_a != null:
		for i in range(MAX_HEARTS):
			var h: Sprite2D = zone_a.get_node_or_null("Heart_%d" % i) as Sprite2D
			if h != null:
				_hearts.append(h)

	_manas.clear()
	if zone_b != null:
		for i in range(MAX_MANAS):
			var m: Sprite2D = zone_b.get_node_or_null("Mana_%d" % i) as Sprite2D
			if m != null:
				_manas.append(m)

	_key_glyphs.clear()
	_gold_glyphs.clear()
	if zone_d != null:
		for i in range(3):
			var kg: Sprite2D = zone_d.get_node_or_null("KeyGlyph_%d" % i) as Sprite2D
			if kg != null:
				_key_glyphs.append(kg)
		for i in range(5):
			var gg: Sprite2D = zone_d.get_node_or_null("GoldGlyph_%d" % i) as Sprite2D
			if gg != null:
				_gold_glyphs.append(gg)


func _build_slot_2_icon() -> void:
	if zone_c == null:
		return
	var existing: Sprite2D = zone_c.get_node_or_null("Slot_2_Icon") as Sprite2D
	if existing != null:
		_slot_2_icon = existing
		return
	_slot_2_icon = Sprite2D.new()
	_slot_2_icon.name = &"Slot_2_Icon"
	_slot_2_icon.position = Vector2(248.0, 4.0)
	_slot_2_icon.centered = false
	_slot_2_icon.texture = SHIELD_ICON_TEX
	_slot_2_icon.visible = false
	zone_c.add_child(_slot_2_icon)


func _build_toxin_badge() -> void:
	var existing: Node2D = get_node_or_null("ToxinBadge") as Node2D
	if existing != null:
		_toxin_badge = existing
		return
	_toxin_badge = Node2D.new()
	_toxin_badge.name = &"ToxinBadge"
	_toxin_badge.position = Vector2(4.0, 26.0)
	_toxin_badge.z_index = 20
	_toxin_badge.visible = false

	_toxin_border = ColorRect.new()
	_toxin_border.offset_right = 28.0
	_toxin_border.offset_bottom = 12.0
	_toxin_border.color = TOXIN_COLOR_ACTIVE
	_toxin_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toxin_badge.add_child(_toxin_border)

	var bg := ColorRect.new()
	bg.offset_left = 1.0
	bg.offset_top = 1.0
	bg.offset_right = 27.0
	bg.offset_bottom = 11.0
	bg.color = OBSIDIAN_INK
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toxin_badge.add_child(bg)

	_toxin_glyphs.clear()
	for i in range(3):
		var sp := Sprite2D.new()
		sp.name = "ToxinGlyph_%d" % i
		sp.position = Vector2(2.0 + float(i) * 8.0, 2.0)
		sp.texture = FONT_BITMAP
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = glyph_rect(" ")
		_toxin_badge.add_child(sp)
		_toxin_glyphs.append(sp)

	add_child(_toxin_badge)


func _build_status_banner() -> void:
	var existing: Node2D = get_node_or_null("StatusBanner") as Node2D
	if existing != null:
		_status_banner = existing
		return
	_status_banner = Node2D.new()
	_status_banner.name = &"StatusBanner"
	_status_banner.z_index = 25
	_status_banner.visible = false

	_banner_border = ColorRect.new()
	_banner_border.color = BURNISHED_BRONZE
	_banner_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_banner.add_child(_banner_border)

	_banner_bg = ColorRect.new()
	_banner_bg.color = Color(0.0705882, 0.054902, 0.0941176, 0.94)
	_banner_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_banner.add_child(_banner_bg)

	_banner_glyph_root = Node2D.new()
	_banner_glyph_root.name = &"Glyphs"
	_status_banner.add_child(_banner_glyph_root)

	add_child(_status_banner)


func _build_boss_bar() -> void:
	var existing: Node2D = get_node_or_null("BossBar") as Node2D
	if existing != null:
		_boss_bar = existing
		_boss_bar_frame = existing.get_node_or_null("BossBarFrame") as Sprite2D
		_boss_bar_fill = existing.get_node_or_null("BossBarFill") as Sprite2D
		_boss_title_root = existing.get_node_or_null("BossTitle") as Node2D
		return

	_boss_bar = Node2D.new()
	_boss_bar.name = &"BossBar"
	_boss_bar.position = Vector2(64.0, 216.0)
	_boss_bar.z_index = 22
	_boss_bar.visible = false

	_boss_title_root = Node2D.new()
	_boss_title_root.name = &"BossTitle"
	var title_w: float = float(BOSS_TITLE_TEXT.length() * 8)
	_boss_title_root.position = Vector2(floorf((192.0 - title_w) * 0.5), -9.0)
	for i in range(BOSS_TITLE_TEXT.length()):
		var sp := Sprite2D.new()
		sp.position = Vector2(float(i) * 8.0, 0.0)
		sp.texture = FONT_BITMAP
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = glyph_rect(BOSS_TITLE_TEXT.substr(i, 1))
		sp.modulate = BANNER_TEXT_COLOR
		_boss_title_root.add_child(sp)
	_boss_bar.add_child(_boss_title_root)

	_boss_bar_frame = Sprite2D.new()
	_boss_bar_frame.name = &"BossBarFrame"
	_boss_bar_frame.texture = BOSS_BAR_TEX
	_boss_bar_frame.centered = false
	_boss_bar_frame.region_enabled = true
	_boss_bar_frame.region_rect = Rect2(0, 0, 192, 16)
	_boss_bar.add_child(_boss_bar_frame)

	_boss_bar_fill = Sprite2D.new()
	_boss_bar_fill.name = &"BossBarFill"
	_boss_bar_fill.position = Vector2(5.0, 0.0)
	_boss_bar_fill.texture = BOSS_BAR_TEX
	_boss_bar_fill.centered = false
	_boss_bar_fill.region_enabled = true
	_boss_bar_fill.region_rect = Rect2(5, 16, 182, 16)
	_boss_bar.add_child(_boss_bar_fill)

	for notch_x in [64.0, 128.0]:
		var tick := ColorRect.new()
		tick.offset_left = notch_x
		tick.offset_top = 3.0
		tick.offset_right = notch_x + 1.0
		tick.offset_bottom = 13.0
		tick.color = ROYAL_GOLD
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_boss_bar.add_child(tick)

	add_child(_boss_bar)


func _connect_gamestate_signals() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	if gs.has_signal(&"inventory_changed") and not gs.is_connected(&"inventory_changed", update_inventory):
		gs.connect(&"inventory_changed", update_inventory)
	if gs.has_signal(&"status_message") and not gs.is_connected(&"status_message", show_status_banner):
		gs.connect(&"status_message", show_status_banner)
	if gs.has_signal(&"stats_changed") and not gs.is_connected(&"stats_changed", _on_gamestate_stats_changed):
		gs.connect(&"stats_changed", _on_gamestate_stats_changed)


func _disconnect_gamestate_signals() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	if gs.has_signal(&"inventory_changed") and gs.is_connected(&"inventory_changed", update_inventory):
		gs.disconnect(&"inventory_changed", update_inventory)
	if gs.has_signal(&"status_message") and gs.is_connected(&"status_message", show_status_banner):
		gs.disconnect(&"status_message", show_status_banner)
	if gs.has_signal(&"stats_changed") and gs.is_connected(&"stats_changed", _on_gamestate_stats_changed):
		gs.disconnect(&"stats_changed", _on_gamestate_stats_changed)


func _on_gamestate_stats_changed(cur_hp: int, max_hp_val: int, cur_mp: int, max_mp_val: int, cur_sta: float, max_sta_val: float) -> void:
	update_health(cur_hp, max_hp_val)
	update_mana(cur_mp, max_mp_val)
	update_stamina(cur_sta, max_sta_val)


func _sync_initial_from_game_state() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		update_health(16, 16)
		update_stamina(100.0, 100.0)
		update_mana(60, 60)
		update_inventory(0, 79, {})
		return
	update_health(int(gs.get(&"hp")), int(gs.get(&"max_hp")))
	update_stamina(float(gs.get(&"sta")), float(gs.get(&"max_sta")))
	update_mana(int(gs.get(&"mp")), int(gs.get(&"max_mp")))
	var eq: Dictionary = gs.call(&"get_equipped_dict") if gs.has_method(&"get_equipped_dict") else {}
	update_inventory(int(gs.get(&"keys")), int(gs.get(&"gold")), eq)
	update_toxin(bool(gs.get(&"toxin_active")), float(gs.get(&"poison_immune_timer")))


func update_health(current_hp: int, max_hp: int) -> void:
	for i in range(_hearts.size()):
		var heart: Sprite2D = _hearts[i]
		heart.visible = (i * 2) < max_hp
		var heart_hp: int = clampi(current_hp - i * 2, 0, 2)
		if heart_hp == 2:
			heart.region_rect = Rect2(0, 0, 16, 16)
		elif heart_hp == 1:
			heart.region_rect = Rect2(16, 0, 16, 16)
		else:
			heart.region_rect = Rect2(32, 0, 16, 16)


func update_stamina(current_sta: float, max_sta: float) -> void:
	if not is_instance_valid(stamina_fill) or not is_instance_valid(stamina_edge):
		return
	var ratio: float = clampf(current_sta / maxf(1.0, max_sta), 0.0, 1.0)
	stamina_fill.offset_left = 5.0
	stamina_fill.offset_right = 5.0 + 98.0 * ratio
	stamina_edge.offset_left = maxf(5.0, stamina_fill.offset_right - 1.0)
	stamina_edge.offset_right = stamina_fill.offset_right
	stamina_edge.visible = ratio > 0.01


func flash_guard_break() -> void:
	_guard_break_flash_timer = 0.50
	if is_instance_valid(stamina_fill):
		stamina_fill.color = STAMINA_COLOR_BREAK


func update_mana(current_mp: int, max_mp: int) -> void:
	for i in range(_manas.size()):
		var crystal: Sprite2D = _manas[i]
		crystal.visible = (i * 10) < max_mp
		var crystal_mp: int = clampi(current_mp - i * 10, 0, 10)
		if crystal_mp >= 10:
			crystal.region_rect = Rect2(0, 0, 16, 16)
		elif crystal_mp >= 1:
			crystal.region_rect = Rect2(16, 0, 16, 16)
		else:
			crystal.region_rect = Rect2(32, 0, 16, 16)


func update_toxin(active: bool, immune_remaining: float) -> void:
	var heart_tint: Color = TOXIN_HEART_MODULATE if active else Color.WHITE
	for heart in _hearts:
		heart.modulate = heart_tint

	if not is_instance_valid(_toxin_badge):
		return

	if active:
		_toxin_badge.visible = true
		_toxin_border.color = TOXIN_COLOR_ACTIVE
		_set_toxin_text("TOX", TOXIN_COLOR_ACTIVE)
	elif immune_remaining > 0.0:
		_toxin_badge.visible = true
		_toxin_border.color = TOXIN_COLOR_IMMUNE
		_set_toxin_text("IMM", TOXIN_COLOR_IMMUNE)
	else:
		_toxin_badge.visible = false


func _set_toxin_text(txt: String, tint: Color) -> void:
	for i in range(mini(txt.length(), _toxin_glyphs.size())):
		var sp: Sprite2D = _toxin_glyphs[i]
		sp.region_rect = glyph_rect(txt.substr(i, 1))
		sp.modulate = tint


func update_inventory(keys_count: int, gold_count: int, equipped: Dictionary) -> void:
	var k_str: String = "K:%d" % clampi(keys_count, 0, 9)
	for i in range(mini(k_str.length(), _key_glyphs.size())):
		_key_glyphs[i].region_rect = glyph_rect(k_str.substr(i, 1))

	var g_str: String = "G:%03d" % clampi(gold_count, 0, 999)
	for i in range(mini(g_str.length(), _gold_glyphs.size())):
		_gold_glyphs[i].region_rect = glyph_rect(g_str.substr(i, 1))

	if is_instance_valid(slot_0_icon):
		var wpn_id: StringName = StringName(equipped.get("weapon", &"WPN_RUSTED_BLADE"))
		slot_0_icon.texture = RUNED_LONGSWORD_TEX if wpn_id == &"WPN_RUNED_LONGSWORD" else RUSTED_BLADE_TEX

	var gs: Node = get_node_or_null("/root/GameState")
	if is_instance_valid(slot_1_icon):
		var has_lantern: bool = StringName(equipped.get("lantern", &"")) == &"WPN_CRYPT_LANTERN"
		var has_ring: bool = false
		if gs != null and gs.has_method(&"has_item"):
			has_lantern = has_lantern or bool(gs.call(&"has_item", &"WPN_CRYPT_LANTERN"))
			has_ring = bool(gs.call(&"has_item", &"REL_EMBER_RING"))

		if not has_lantern and not has_ring:
			slot_1_icon.visible = false
		else:
			slot_1_icon.visible = true
			var active_skill: StringName = &"WPN_CRYPT_LANTERN"
			if gs != null:
				var skill_val: Variant = gs.get(&"active_slot1_skill")
				if skill_val != null and StringName(skill_val) != &"":
					active_skill = StringName(skill_val)
			if active_skill == &"REL_EMBER_RING" and has_ring:
				slot_1_icon.texture = EMBER_RING_TEX
			elif has_lantern:
				slot_1_icon.texture = CRYPT_LANTERN_TEX
			else:
				slot_1_icon.texture = EMBER_RING_TEX

	if is_instance_valid(_slot_2_icon):
		var has_buckler: bool = StringName(equipped.get("shield", &"")) == &"SHD_IRON_BUCKLER"
		if not has_buckler and gs != null and gs.has_method(&"has_item"):
			has_buckler = bool(gs.call(&"has_item", &"SHD_IRON_BUCKLER"))
		_slot_2_icon.visible = has_buckler


func bind_boss(boss: Node) -> void:
	_unbind_boss()
	if boss == null or not is_instance_valid(boss):
		hide_boss_bar()
		return
	_bound_boss = boss
	if boss.has_signal(&"boss_hp_changed") and not boss.is_connected(&"boss_hp_changed", update_boss_hp):
		boss.connect(&"boss_hp_changed", update_boss_hp)
	if boss.has_signal(&"phase_changed") and not boss.is_connected(&"phase_changed", _on_boss_phase_changed):
		boss.connect(&"phase_changed", _on_boss_phase_changed)
	if boss.has_signal(&"boss_defeated") and not boss.is_connected(&"boss_defeated", hide_boss_bar):
		boss.connect(&"boss_defeated", hide_boss_bar)
	if not boss.is_connected(&"tree_exited", hide_boss_bar):
		boss.connect(&"tree_exited", hide_boss_bar)

	var b_hp: int = 60
	var b_max_hp: int = 60
	var b_phase: int = 1
	var v_hp: Variant = boss.get(&"hp")
	if v_hp != null:
		b_hp = int(v_hp)
	var v_max: Variant = boss.get(&"max_hp")
	if v_max != null:
		b_max_hp = int(v_max)
	var v_phase: Variant = boss.get(&"phase")
	if v_phase != null:
		b_phase = int(v_phase)

	if is_instance_valid(_boss_bar):
		_boss_bar.visible = true
	update_boss_hp(b_hp, b_max_hp, b_phase)


func hide_boss_bar() -> void:
	_unbind_boss()
	if is_instance_valid(_boss_bar):
		_boss_bar.visible = false


func update_boss_hp(boss_hp: int, boss_max_hp: int, phase: int = 1) -> void:
	_boss_phase = phase
	if not is_instance_valid(_boss_bar_fill):
		return
	var ratio: float = clampf(float(boss_hp) / maxf(1.0, float(boss_max_hp)), 0.0, 1.0)
	if ratio <= 0.0:
		_boss_bar_fill.visible = false
		return
	_boss_bar_fill.visible = true
	var fill_px: int = clampi(int(round(182.0 * ratio)), 1, 182)
	_boss_bar_fill.region_rect = Rect2(5, 16, fill_px, 16)


func is_boss_bar_visible() -> bool:
	return is_instance_valid(_boss_bar) and _boss_bar.visible


func get_boss_phase() -> int:
	return _boss_phase


func _on_boss_phase_changed(phase: int) -> void:
	_boss_phase = phase


func _unbind_boss() -> void:
	if _bound_boss != null and is_instance_valid(_bound_boss):
		if _bound_boss.has_signal(&"boss_hp_changed") and _bound_boss.is_connected(&"boss_hp_changed", update_boss_hp):
			_bound_boss.disconnect(&"boss_hp_changed", update_boss_hp)
		if _bound_boss.has_signal(&"phase_changed") and _bound_boss.is_connected(&"phase_changed", _on_boss_phase_changed):
			_bound_boss.disconnect(&"phase_changed", _on_boss_phase_changed)
		if _bound_boss.has_signal(&"boss_defeated") and _bound_boss.is_connected(&"boss_defeated", hide_boss_bar):
			_bound_boss.disconnect(&"boss_defeated", hide_boss_bar)
		if _bound_boss.is_connected(&"tree_exited", hide_boss_bar):
			_bound_boss.disconnect(&"tree_exited", hide_boss_bar)
	_bound_boss = null


func show_status_banner(msg: String, duration: float = 2.5) -> void:
	if _paused_visible:
		_saved_toast_text = msg
		_saved_toast_timer = duration
		return
	_banner_timer = duration
	_render_banner(msg, 28.0, BANNER_TEXT_COLOR)


func set_paused_visible(paused: bool) -> void:
	_paused_visible = paused
	if paused:
		if _banner_timer > 0.0 and not _banner_text.is_empty():
			_saved_toast_text = _banner_text
			_saved_toast_timer = _banner_timer
		_render_banner("PAUSED", 108.0, BANNER_PAUSED_COLOR)
	else:
		if _saved_toast_timer > 0.0 and not _saved_toast_text.is_empty():
			var msg: String = _saved_toast_text
			var dur: float = _saved_toast_timer
			_saved_toast_text = ""
			_saved_toast_timer = 0.0
			show_status_banner(msg, dur)
		else:
			_hide_banner_visual()


func get_banner_text() -> String:
	return _banner_text


func is_toxin_badge_visible() -> bool:
	return is_instance_valid(_toxin_badge) and _toxin_badge.visible


func _render_banner(msg: String, y_pos: float, text_tint: Color) -> void:
	if not is_instance_valid(_status_banner):
		return
	_banner_text = msg
	var display: String = msg.left(37)
	var text_w: float = float(maxi(1, display.length()) * 8)
	var box_w: float = text_w + 10.0
	var box_h: float = 14.0
	var box_x: float = floorf((320.0 - box_w) * 0.5)

	_status_banner.position = Vector2(box_x, y_pos)
	_banner_border.offset_left = 0.0
	_banner_border.offset_top = 0.0
	_banner_border.offset_right = box_w
	_banner_border.offset_bottom = box_h

	_banner_bg.offset_left = 1.0
	_banner_bg.offset_top = 1.0
	_banner_bg.offset_right = box_w - 1.0
	_banner_bg.offset_bottom = box_h - 1.0

	for child in _banner_glyph_root.get_children():
		child.queue_free()

	for i in range(display.length()):
		var ch: String = display.substr(i, 1)
		var sp := Sprite2D.new()
		sp.position = Vector2(5.0 + float(i) * 8.0, 3.0)
		sp.texture = FONT_BITMAP
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = glyph_rect(ch)
		sp.modulate = text_tint
		_banner_glyph_root.add_child(sp)

	_status_banner.visible = true


func _hide_banner_visual() -> void:
	_banner_text = ""
	_banner_timer = 0.0
	if is_instance_valid(_status_banner):
		_status_banner.visible = false
