class_name HUDController
extends CanvasLayer

const FONT_BITMAP: Texture2D = preload("res://assets/ui/UI_FONT_BITMAP.png")
const SHIELD_ICON_TEX: Texture2D = preload("res://assets/items/SHD_IRON_BUCKLER.png")
const RUSTED_BLADE_TEX: Texture2D = preload("res://assets/items/WPN_RUSTED_BLADE.png")
const RUNED_LONGSWORD_TEX: Texture2D = preload("res://assets/items/WPN_RUNED_LONGSWORD.png")
const CRYPT_LANTERN_TEX: Texture2D = preload("res://assets/items/WPN_CRYPT_LANTERN.png")

const STAMINA_COLOR_NORMAL: Color = Color(0.960784, 0.780392, 0.258824, 1.0)
const STAMINA_COLOR_BREAK: Color = Color(0.921569, 0.294118, 0.337255, 1.0)
const TOXIN_HEART_MODULATE: Color = Color(0.65, 1.0, 0.65, 1.0)
const TOXIN_COLOR_ACTIVE: Color = Color(0.419608, 0.878431, 0.388235, 1.0)
const TOXIN_COLOR_IMMUNE: Color = Color(0.576471, 0.862745, 0.815686, 1.0)
const BANNER_TEXT_COLOR: Color = Color(0.94902, 0.909804, 0.835294, 1.0)
const BANNER_PAUSED_COLOR: Color = Color(0.960784, 0.780392, 0.258824, 1.0)

@onready var zone_a: Node2D = $ZoneA_HealthStamina
@onready var zone_b: Node2D = $ZoneB_Mana
@onready var zone_c: Node2D = $ZoneC_Equipment
@onready var zone_d: Node2D = $ZoneD_KeysGold

@onready var stamina_fill: ColorRect = $ZoneA_HealthStamina/Stamina_Fill
@onready var stamina_edge: ColorRect = $ZoneA_HealthStamina/Stamina_Edge
@onready var slot_0_icon: Sprite2D = $ZoneC_Equipment/Slot_0_Icon
@onready var slot_1_icon: Sprite2D = $ZoneC_Equipment/Slot_1_Icon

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

var _guard_break_flash_timer: float = 0.0
var _banner_timer: float = 0.0
var _banner_text: String = ""
var _paused_visible: bool = false
var _saved_toast_text: String = ""
var _saved_toast_timer: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cache_scene_nodes()
	_build_slot_2_icon()
	_build_toxin_badge()
	_build_status_banner()
	_sync_initial_from_game_state()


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


func _cache_scene_nodes() -> void:
	_hearts.clear()
	for i in range(8):
		var h: Sprite2D = zone_a.get_node_or_null("Heart_%d" % i) as Sprite2D
		if h != null:
			_hearts.append(h)

	_manas.clear()
	for i in range(6):
		var m: Sprite2D = zone_b.get_node_or_null("Mana_%d" % i) as Sprite2D
		if m != null:
			_manas.append(m)

	_key_glyphs.clear()
	for i in range(3):
		var kg: Sprite2D = zone_d.get_node_or_null("KeyGlyph_%d" % i) as Sprite2D
		if kg != null:
			_key_glyphs.append(kg)

	_gold_glyphs.clear()
	for i in range(5):
		var gg: Sprite2D = zone_d.get_node_or_null("GoldGlyph_%d" % i) as Sprite2D
		if gg != null:
			_gold_glyphs.append(gg)


func _build_slot_2_icon() -> void:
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
	_toxin_badge.add_child(_toxin_border)

	var bg := ColorRect.new()
	bg.offset_left = 1.0
	bg.offset_top = 1.0
	bg.offset_right = 27.0
	bg.offset_bottom = 11.0
	bg.color = Color(0.0705882, 0.054902, 0.0941176, 1.0)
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
	_banner_border.color = Color(0.639216, 0.388235, 0.172549, 1.0)
	_status_banner.add_child(_banner_border)

	_banner_bg = ColorRect.new()
	_banner_bg.color = Color(0.0705882, 0.054902, 0.0941176, 0.94)
	_status_banner.add_child(_banner_bg)

	_banner_glyph_root = Node2D.new()
	_banner_glyph_root.name = &"Glyphs"
	_status_banner.add_child(_banner_glyph_root)

	add_child(_status_banner)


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

	if is_instance_valid(slot_1_icon):
		slot_1_icon.texture = CRYPT_LANTERN_TEX

	if is_instance_valid(_slot_2_icon):
		var has_buckler: bool = StringName(equipped.get("shield", &"")) == &"SHD_IRON_BUCKLER"
		if not has_buckler:
			var gs: Node = get_node_or_null("/root/GameState")
			if gs != null and gs.has_method(&"has_item"):
				has_buckler = bool(gs.call(&"has_item", &"SHD_IRON_BUCKLER"))
		_slot_2_icon.visible = has_buckler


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
