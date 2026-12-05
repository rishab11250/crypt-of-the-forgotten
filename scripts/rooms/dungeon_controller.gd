class_name DungeonController
extends Node2D

const DUNGEON_DATA := preload("res://scripts/data/dungeon_data.gd")
const ROOM_BUILDER := preload("res://scripts/rooms/room_builder.gd")
const PLAYER_SCRIPT := preload("res://scripts/player/player_hero.gd")
const PLAYER_FRAMES: SpriteFrames = preload("res://resources/animations/PLR_HERO.tres")
const ENEMY_SKELETON_SCRIPT := preload("res://scripts/enemies/enemy_skeleton.gd")
const VFX_DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const VFX_ONESHOT := preload("res://scripts/vfx/vfx_oneshot.gd")
const TITLE_SCENE_PATH: String = "res://scenes/ui/TitleScreen.tscn"
const VICTORY_SCENE_PATH: String = "res://scenes/ui/VictoryScreen.tscn"
const CAMERA_LERP_SPEED: float = 10.0

@onready var world_root: Node2D = $WorldRoot
@onready var active_room: Node2D = $WorldRoot/ActiveRoom
@onready var ground_layer: TileMapLayer = $WorldRoot/ActiveRoom/GroundLayer
@onready var bridge_layer: TileMapLayer = $WorldRoot/ActiveRoom/BridgeLayer
@onready var wall_decal_layer: TileMapLayer = $WorldRoot/ActiveRoom/WallDecalLayer
@onready var ysort_entities: Node2D = $WorldRoot/ActiveRoom/YSortEntities
@onready var wall_cap_layer: TileMapLayer = $WorldRoot/ActiveRoom/WallCapLayer
@onready var lighting_vfx_layer: Node2D = $WorldRoot/ActiveRoom/LightingVFXLayer
@onready var camera_2d: Camera2D = $Camera2D
@onready var hud_layer: CanvasLayer = $HUDLayer
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var lore_popup: CanvasLayer = $LorePopup
@onready var shrine_menu: CanvasLayer = $ShrineMenu
@onready var game_over_overlay: CanvasLayer = $GameOverOverlay

var hero: CharacterBody2D = null
var current_room_id: StringName = &"R01"
var _room_refs: Dictionary = {}
var _active_enemies: Array[Node] = []
var _transition_cooldown: float = 0.0
var _r10_next_order: int = 1
var _r16_next_order: int = 1
var _hero_signals_wired: bool = false
var _transitioning_scene: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(world_root):
		world_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	if is_instance_valid(hud_layer):
		hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS

	if get_tree() != null:
		get_tree().paused = false

	_ensure_hero()
	_wire_persistent_ui()
	if is_instance_valid(ysort_entities) and not ysort_entities.child_entered_tree.is_connected(_on_ysort_child_entered):
		ysort_entities.child_entered_tree.connect(_on_ysort_child_entered)

	var gs := get_node_or_null("/root/GameState")
	var start_room: StringName = &"R01"
	if gs != null:
		gs.set(&"vertical_slice_mode", false)
		gs.set(&"in_full_dungeon", true)
		if gs.get(&"current_room") != null and StringName(gs.get(&"current_room")) != &"":
			start_room = StringName(gs.get(&"current_room"))
		if not DUNGEON_DATA.has_room(start_room):
			start_room = &"R01"

	load_room(start_room, &"")


func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_ducked"):
		audio.call(&"set_ducked", false)
	if is_instance_valid(ysort_entities) and ysort_entities.child_entered_tree.is_connected(_on_ysort_child_entered):
		ysort_entities.child_entered_tree.disconnect(_on_ysort_child_entered)
	_active_enemies.clear()
	_room_refs.clear()


func _process(delta: float) -> void:
	if _transitioning_scene:
		return

	if get_tree() != null and not get_tree().paused:
		if _transition_cooldown > 0.0:
			_transition_cooldown = maxf(0.0, _transition_cooldown - delta)
		var gs := get_node_or_null("/root/GameState")
		if gs != null and not bool(gs.get(&"victory_achieved")):
			gs.set(&"elapsed_time", float(gs.get(&"elapsed_time")) + delta)
		_update_camera(delta, false)


func _unhandled_input(event: InputEvent) -> void:
	if _transitioning_scene:
		return
	if event.is_echo():
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"inventory"):
		if _any_modal_open():
			return
		if is_instance_valid(pause_menu) and pause_menu.has_method(&"open_menu"):
			pause_menu.call(&"open_menu")
			get_viewport().set_input_as_handled()


func get_current_room_id() -> StringName:
	return current_room_id


func get_hero() -> CharacterBody2D:
	return hero


func get_room_refs() -> Dictionary:
	return _room_refs


func get_camera_bounds() -> Dictionary:
	if not is_instance_valid(camera_2d):
		return {}
	return {
		"position": camera_2d.position,
		"limit_left": camera_2d.limit_left,
		"limit_top": camera_2d.limit_top,
		"limit_right": camera_2d.limit_right,
		"limit_bottom": camera_2d.limit_bottom,
	}


func load_room(room_id: StringName, from_room: StringName = &"", spawn_marker: StringName = &"") -> void:
	var target_id := StringName(room_id)
	if not DUNGEON_DATA.has_room(target_id):
		return

	current_room_id = target_id
	_transition_cooldown = 0.25
	_r10_next_order = 1
	_r16_next_order = 1

	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set(&"current_room", target_id)
		gs.set(&"vertical_slice_mode", false)
		gs.set(&"in_full_dungeon", true)
		if gs.has_method(&"mark_room_visited"):
			gs.call(&"mark_room_visited", target_id)
		if (target_id == &"R08" or target_id == &"R15") and from_room != &"":
			gs.set(&"checkpoint_room", target_id)
			if gs.has_method(&"save_checkpoint"):
				gs.call(&"save_checkpoint", target_id)

	_clear_active_room_preserving_hero()

	_room_refs = ROOM_BUILDER.build_room(target_id, active_room, gs)

	_ensure_hero()
	if is_instance_valid(hero):
		if hero.get_parent() != ysort_entities:
			ysort_entities.add_child(hero)
		var spawn_info: Dictionary = ROOM_BUILDER.resolve_entry_spawn(target_id, from_room, spawn_marker)
		hero.global_position = spawn_info.get("position", Vector2(120.0, 136.0))
		hero.velocity = Vector2.ZERO
		if hero.has_method(&"set_facing"):
			hero.call(&"set_facing", spawn_info.get("facing", Vector2.DOWN))
		if hero.has_method(&"sync_from_gamestate"):
			hero.call(&"sync_from_gamestate")

	_update_camera(0.0, true)
	_update_room_audio(target_id, gs)
	_wire_room_interactions(target_id)


func respawn_from_game_over() -> void:
	var gs := get_node_or_null("/root/GameState")
	var cp_room: StringName = &"R01"
	if gs != null:
		if gs.has_method(&"restore_full_stats"):
			gs.call(&"restore_full_stats")
		if gs.get(&"checkpoint_room") != null and StringName(gs.get(&"checkpoint_room")) != &"":
			cp_room = StringName(gs.get(&"checkpoint_room"))
		if not DUNGEON_DATA.has_room(cp_room):
			cp_room = &"R01"

	if is_instance_valid(hero):
		hero.set(&"state", 0)
		hero.set(&"_death_handled", false)
		hero.set(&"hurt_grace_timer", 0.75)
		hero.set(&"invuln_timer", 0.0)
		var spr := hero.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if spr != null:
			spr.visible = true
			spr.modulate = Color.WHITE

	load_room(cp_room, &"")


func _ensure_hero() -> void:
	if is_instance_valid(hero):
		_wire_hero_signals()
		return
	if is_instance_valid(ysort_entities):
		hero = ysort_entities.get_node_or_null("PLR_HERO") as CharacterBody2D
	if hero == null:
		var h := CharacterBody2D.new()
		h.name = &"PLR_HERO"
		h.collision_layer = 2
		h.collision_mask = 1
		h.set_script(PLAYER_SCRIPT)

		var sp := AnimatedSprite2D.new()
		sp.name = &"AnimatedSprite2D"
		sp.sprite_frames = PLAYER_FRAMES
		sp.animation = &"idle_down"
		sp.autoplay = "idle_down"
		h.add_child(sp)

		var col := CollisionShape2D.new()
		col.name = &"CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12.0, 12.0)
		col.shape = shape
		h.add_child(col)

		if is_instance_valid(ysort_entities):
			ysort_entities.add_child(h)
		hero = h

	_wire_hero_signals()


func _wire_hero_signals() -> void:
	if _hero_signals_wired or not is_instance_valid(hero):
		return
	_hero_signals_wired = true

	if is_instance_valid(hud_layer):
		if hero.has_signal(&"health_changed") and hud_layer.has_method(&"update_health"):
			hero.connect(&"health_changed", Callable(hud_layer, &"update_health"))
		if hero.has_signal(&"stamina_changed") and hud_layer.has_method(&"update_stamina"):
			hero.connect(&"stamina_changed", Callable(hud_layer, &"update_stamina"))
		if hero.has_signal(&"mana_changed") and hud_layer.has_method(&"update_mana"):
			hero.connect(&"mana_changed", Callable(hud_layer, &"update_mana"))
		if hero.has_signal(&"toxin_state_changed") and hud_layer.has_method(&"update_toxin"):
			hero.connect(&"toxin_state_changed", Callable(hud_layer, &"update_toxin"))
		if hero.has_signal(&"guard_broken") and hud_layer.has_method(&"flash_guard_break"):
			hero.connect(&"guard_broken", Callable(hud_layer, &"flash_guard_break"))

	if hero.has_signal(&"player_died"):
		hero.connect(&"player_died", _on_player_died)


func _wire_persistent_ui() -> void:
	if is_instance_valid(pause_menu):
		if pause_menu.has_signal(&"restart_requested") and not pause_menu.is_connected(&"restart_requested", _on_pause_restart_requested):
			pause_menu.connect(&"restart_requested", _on_pause_restart_requested)
		if pause_menu.has_signal(&"quit_to_title_requested") and not pause_menu.is_connected(&"quit_to_title_requested", _on_quit_to_title_requested):
			pause_menu.connect(&"quit_to_title_requested", _on_quit_to_title_requested)

	if is_instance_valid(game_over_overlay):
		if game_over_overlay.has_signal(&"respawn_requested") and not game_over_overlay.is_connected(&"respawn_requested", respawn_from_game_over):
			game_over_overlay.connect(&"respawn_requested", respawn_from_game_over)
		if game_over_overlay.has_signal(&"quit_to_title_requested") and not game_over_overlay.is_connected(&"quit_to_title_requested", _on_quit_to_title_requested):
			game_over_overlay.connect(&"quit_to_title_requested", _on_quit_to_title_requested)


func _clear_active_room_preserving_hero() -> void:
	_active_enemies.clear()
	if is_instance_valid(hud_layer) and hud_layer.has_method(&"hide_boss_bar"):
		hud_layer.call(&"hide_boss_bar")

	if is_instance_valid(hero) and hero.get_parent() == ysort_entities:
		ysort_entities.remove_child(hero)

	if is_instance_valid(ysort_entities):
		for child in ysort_entities.get_children():
			ysort_entities.remove_child(child)
			child.queue_free()

	if is_instance_valid(lighting_vfx_layer):
		for child in lighting_vfx_layer.get_children():
			lighting_vfx_layer.remove_child(child)
			child.queue_free()

	for layer in [ground_layer, bridge_layer, wall_decal_layer, wall_cap_layer]:
		if is_instance_valid(layer):
			layer.clear()


func _update_camera(delta: float, snap: bool) -> void:
	if not is_instance_valid(camera_2d) or not is_instance_valid(hero):
		return
	var w: int = int(_room_refs.get("width", 20))
	var h: int = int(_room_refs.get("height", 15))
	var mode: String = str(_room_refs.get("camera_mode", "centered"))

	if mode == "centered":
		if h == 14:
			var cam_x := -16.0
			var target_y := clampf(hero.global_position.y - 136.0, -24.0, -16.0)
			camera_2d.limit_left = -16
			camera_2d.limit_top = -24
			camera_2d.limit_right = 304
			camera_2d.limit_bottom = 224
			camera_2d.position.x = cam_x
			camera_2d.position.y = target_y if snap else lerpf(camera_2d.position.y, target_y, clampf(delta * CAMERA_LERP_SPEED, 0.0, 1.0))
		else:
			var cam_x := -floorf((320.0 - float(w * 16)) * 0.5)
			var cam_y := -24.0 - floorf((216.0 - float(h * 16)) * 0.5)
			camera_2d.limit_left = int(cam_x)
			camera_2d.limit_top = int(cam_y)
			camera_2d.limit_right = int(cam_x) + 320
			camera_2d.limit_bottom = int(cam_y) + 240
			camera_2d.position = Vector2(cam_x, cam_y)
	elif mode == "single_screen":
		camera_2d.limit_left = 0
		camera_2d.limit_top = -24
		camera_2d.limit_right = 320
		camera_2d.limit_bottom = 240
		var target_y := clampf(hero.global_position.y - 136.0, -24.0, 0.0)
		camera_2d.position.x = 0.0
		camera_2d.position.y = target_y if snap else lerpf(camera_2d.position.y, target_y, clampf(delta * CAMERA_LERP_SPEED, 0.0, 1.0))
	else:
		var room_px_w: int = w * 16
		var room_px_h: int = h * 16
		camera_2d.limit_left = 0
		camera_2d.limit_top = -24
		camera_2d.limit_right = room_px_w
		camera_2d.limit_bottom = room_px_h
		var max_x := maxf(0.0, float(room_px_w) - 320.0)
		var max_y := maxf(-24.0, float(room_px_h) - 240.0)
		var target_x := clampf(hero.global_position.x - 160.0, 0.0, max_x)
		var target_y := clampf(hero.global_position.y - 132.0, -24.0, max_y)
		if snap:
			camera_2d.position = Vector2(target_x, target_y)
		else:
			var t := clampf(delta * CAMERA_LERP_SPEED, 0.0, 1.0)
			camera_2d.position.x = lerpf(camera_2d.position.x, target_x, t)
			camera_2d.position.y = lerpf(camera_2d.position.y, target_y, t)


func _update_room_audio(room_id: StringName, gs: Node) -> void:
	var audio_info: Dictionary = DUNGEON_DATA.get_room_audio(room_id)
	var bgm_id: StringName = audio_info.get("bgm", &"BGM_FLOOR1_VESTIBULE")
	var amb_id: StringName = audio_info.get("ambience", &"AMB_WIND_HOLLOW")
	if room_id == &"R20" and gs != null and gs.has_method(&"get_flag") and bool(gs.call(&"get_flag", &"boss_malakor_defeated")):
		bgm_id = &"BGM_FLOOR3_SANCTUM"

	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_music_track"):
		audio.call(&"set_music_track", bgm_id, amb_id)


func _wire_room_interactions(room_id: StringName) -> void:
	for d in _room_refs.get("doors", []):
		if is_instance_valid(d) and d.has_signal(&"room_transition_requested"):
			d.connect(&"room_transition_requested", _on_room_transition_requested)

	for sw in _room_refs.get("secret_walls", []):
		if is_instance_valid(sw) and sw.has_signal(&"secret_wall_shattered"):
			sw.connect(&"secret_wall_shattered", _on_secret_wall_shattered)

	for tab in _room_refs.get("lore_tablets", []):
		if is_instance_valid(tab):
			if tab.has_signal(&"lore_requested"):
				tab.connect(&"lore_requested", _on_lore_requested)
			if tab.has_signal(&"altar_activated"):
				tab.connect(&"altar_activated", _on_altar_activated)

	for shr in _room_refs.get("shrines", []):
		if is_instance_valid(shr) and shr.has_signal(&"shrine_activated"):
			shr.connect(&"shrine_activated", _on_shrine_activated)

	_active_enemies.clear()
	for enm in _room_refs.get("enemies", []):
		if is_instance_valid(enm):
			_active_enemies.append(enm)
			if enm.has_signal(&"enemy_defeated"):
				enm.connect(&"enemy_defeated", _on_enemy_defeated.bind(enm))

	if room_id == &"R04":
		for plate in _room_refs.get("plates", []):
			if is_instance_valid(plate) and plate.has_signal(&"plate_state_changed"):
				plate.connect(&"plate_state_changed", _on_r04_plate_changed)
		for lev in _room_refs.get("levers", []):
			if is_instance_valid(lev) and lev.has_signal(&"lever_pulled"):
				lev.connect(&"lever_pulled", _on_r04_lever_pulled)

	elif room_id == &"R09":
		for lev in _room_refs.get("levers", []):
			if is_instance_valid(lev) and lev.has_signal(&"lever_pulled"):
				lev.connect(&"lever_pulled", _on_r09_lever_pulled)

	elif room_id == &"R10":
		for braz in _room_refs.get("braziers", []):
			if is_instance_valid(braz) and braz.has_signal(&"brazier_ignited"):
				braz.connect(&"brazier_ignited", _on_r10_brazier_ignited)

	elif room_id == &"R11":
		for chest in _room_refs.get("ornate_chests", []):
			if is_instance_valid(chest) and chest.has_signal(&"chest_interacted"):
				chest.connect(&"chest_interacted", _on_r11_chest_interacted)

	elif room_id == &"R16":
		for lev in _room_refs.get("levers", []):
			if is_instance_valid(lev) and lev.has_signal(&"lever_pulled"):
				lev.connect(&"lever_pulled", _on_r16_lever_pulled)

	elif room_id == &"R20":
		var boss: Node = _room_refs.get("boss", null)
		if is_instance_valid(boss):
			var boss_gate: Node = _room_refs.get("boss_gate", null)
			if is_instance_valid(boss_gate) and boss_gate.has_method(&"lock_for_boss"):
				boss_gate.call(&"lock_for_boss")
			if is_instance_valid(hud_layer) and hud_layer.has_method(&"bind_boss"):
				hud_layer.call(&"bind_boss", boss)
			if boss.has_signal(&"ignite_braziers_requested"):
				boss.connect(&"ignite_braziers_requested", _on_r20_ignite_braziers)
			if boss.has_signal(&"summon_skeletons_requested"):
				boss.connect(&"summon_skeletons_requested", _on_r20_summon_skeletons)
			if boss.has_signal(&"boss_defeated"):
				boss.connect(&"boss_defeated", _on_r20_boss_defeated)


func _on_ysort_child_entered(node: Node) -> void:
	if node is Area2D and "bounds_rect" in node:
		var w: int = int(_room_refs.get("width", 20))
		var h: int = int(_room_refs.get("height", 15))
		node.set(&"bounds_rect", Rect2(-64.0, -64.0, float(w * 16) + 128.0, float(h * 16) + 128.0))


func _on_room_transition_requested(target_room: StringName, spawn_marker: StringName) -> void:
	if _transition_cooldown > 0.0 or _transitioning_scene:
		return
	var target := StringName(target_room)
	if not DUNGEON_DATA.has_room(target):
		return
	_play_sfx(&"SFX_DOOR_OPEN")
	var prev_room := current_room_id
	call_deferred(&"load_room", target, prev_room, spawn_marker)


func _on_secret_wall_shattered(_target_room: StringName) -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"emit_status"):
		gs.call(&"emit_status", "SECRET PASSAGE REVEALED!")


func _on_lore_requested(_tablet_id: StringName, title: String, text: String) -> void:
	if is_instance_valid(lore_popup) and lore_popup.has_method(&"show_lore"):
		lore_popup.call(&"show_lore", title, text)


func _on_altar_activated() -> void:
	if _transitioning_scene:
		return
	_transitioning_scene = true
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set(&"victory_achieved", true)
	if get_tree() != null:
		get_tree().paused = false
		get_tree().change_scene_to_file(VICTORY_SCENE_PATH)


func _on_shrine_activated(shrine_node: Node) -> void:
	var sid := &"R03_shrine"
	if is_instance_valid(shrine_node) and "shrine_id" in shrine_node:
		sid = StringName(shrine_node.get(&"shrine_id"))
	if is_instance_valid(shrine_menu) and shrine_menu.has_method(&"open_shrine"):
		shrine_menu.call(&"open_shrine", sid)


func _on_enemy_defeated(_enemy_id: StringName, _drop_pos: Vector2, enemy_node: Node) -> void:
	_active_enemies.erase(enemy_node)
	var remaining := 0
	for e in _active_enemies:
		if is_instance_valid(e) and e.get(&"hp") != null and int(e.get(&"hp")) > 0:
			remaining += 1
	if remaining == 0 and current_room_id != &"R20":
		var gs := get_node_or_null("/root/GameState")
		if gs != null and gs.has_method(&"mark_room_cleared"):
			gs.call(&"mark_room_cleared", current_room_id)


func _on_r04_plate_changed(_plate_node: Node, _is_pressed: bool) -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"get_flag") and bool(gs.call(&"get_flag", &"puzzle_PZL_R04_BONE_GATE")):
		return
	var plates: Array = _room_refs.get("plates", [])
	if plates.size() < 2:
		return
	for p in plates:
		if not is_instance_valid(p) or not bool(p.get(&"pressed")):
			return

	if gs != null and gs.has_method(&"set_flag"):
		gs.call(&"set_flag", &"puzzle_PZL_R04_BONE_GATE", true)
	for gate in _room_refs.get("puzzle_gates", []):
		if is_instance_valid(gate) and gate.has_method(&"unlock"):
			gate.call(&"unlock", false)
	for blk in _room_refs.get("push_blocks", []):
		if is_instance_valid(blk) and blk.has_method(&"lock_in_place"):
			blk.call(&"lock_in_place")
	for lev in _room_refs.get("levers", []):
		if is_instance_valid(lev) and lev.has_method(&"set_disabled"):
			lev.call(&"set_disabled")
	_play_sfx(&"SFX_PUZZLE_SOLVED")
	if gs != null and gs.has_method(&"emit_status"):
		gs.call(&"emit_status", "BONE-GATE UNLOCKED!")


func _on_r04_lever_pulled(_lever_id: StringName) -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"get_flag") and bool(gs.call(&"get_flag", &"puzzle_PZL_R04_BONE_GATE")):
		return
	for blk in _room_refs.get("push_blocks", []):
		if is_instance_valid(blk) and blk.has_method(&"reset_to_start"):
			blk.call(&"reset_to_start")
	_play_sfx(&"SFX_UI_SELECT")
	if gs != null and gs.has_method(&"emit_status"):
		gs.call(&"emit_status", "BLOCKS RESET")


func _on_r09_lever_pulled(_lever_id: StringName) -> void:
	if is_instance_valid(bridge_layer):
		bridge_layer.visible = true
	if is_instance_valid(ground_layer):
		ground_layer.set_cell(Vector2i(5, 11), 0, Vector2i(0, 4))
		ground_layer.set_cell(Vector2i(6, 11), 0, Vector2i(0, 4))
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		if gs.has_method(&"set_flag"):
			gs.call(&"set_flag", &"R09_bridge_extended", true)
		if gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "BRIDGE EXTENDED!")
	if is_instance_valid(lighting_vfx_layer):
		VFX_ONESHOT.spawn(lighting_vfx_layer, VFX_DUST_PUFF_FRAMES, Vector2(88.0, 184.0), &"play")
		VFX_ONESHOT.spawn(lighting_vfx_layer, VFX_DUST_PUFF_FRAMES, Vector2(104.0, 184.0), &"play")
	_play_sfx(&"SFX_PUZZLE_SOLVED")


func _on_r10_brazier_ignited(brazier_node: Node) -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"get_flag") and bool(gs.call(&"get_flag", &"puzzle_PZL_R10_FOUR_BRAZIERS")):
		return
	var ord_val: int = int(brazier_node.get(&"order")) if is_instance_valid(brazier_node) else 0
	if ord_val == _r10_next_order:
		_r10_next_order += 1
		if _r10_next_order > 4:
			if gs != null and gs.has_method(&"set_flag"):
				gs.call(&"set_flag", &"puzzle_PZL_R10_FOUR_BRAZIERS", true)
			for gate in _room_refs.get("puzzle_gates", []):
				if is_instance_valid(gate) and gate.has_method(&"unlock"):
					gate.call(&"unlock", false)
			_play_sfx(&"SFX_PUZZLE_SOLVED")
			if gs != null and gs.has_method(&"emit_status"):
				gs.call(&"emit_status", "HYMN OF FOUR FLAMES SOLVED!")
	else:
		_r10_next_order = 1
		for braz in _room_refs.get("braziers", []):
			if is_instance_valid(braz) and braz.has_method(&"snuff"):
				braz.call(&"snuff", true)
		_play_sfx(&"SFX_DOOR_LOCKED")
		if gs != null and gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "WRONG FLAME ORDER - RESET!")


func _on_r11_chest_interacted(_chest_node: Node) -> void:
	for garg in _room_refs.get("gargoyles", []):
		if is_instance_valid(garg) and garg.has_method(&"wake_ambush"):
			garg.call(&"wake_ambush")


func _on_r16_lever_pulled(lever_id: StringName) -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"get_flag") and bool(gs.call(&"get_flag", &"puzzle_PZL_R16_THREE_SEALS")):
		return
	var pulled_lev: Node = null
	for lev in _room_refs.get("levers", []):
		if is_instance_valid(lev) and StringName(lev.get(&"lever_id")) == lever_id:
			pulled_lev = lev
			break
	if pulled_lev == null:
		return

	var ord_val: int = int(pulled_lev.get(&"order"))
	if ord_val == _r16_next_order:
		_r16_next_order += 1
		_play_sfx(&"SFX_UI_SELECT")
		if _r16_next_order > 3:
			if gs != null and gs.has_method(&"set_flag"):
				gs.call(&"set_flag", &"puzzle_PZL_R16_THREE_SEALS", true)
			for lev in _room_refs.get("levers", []):
				if is_instance_valid(lev) and lev.has_method(&"set_disabled"):
					lev.call(&"set_disabled")
			for chest in _room_refs.get("ornate_chests", []):
				if is_instance_valid(chest) and chest.has_method(&"unlock_chest"):
					chest.call(&"unlock_chest")
			_play_sfx(&"SFX_PUZZLE_SOLVED")
			if gs != null and gs.has_method(&"emit_status"):
				gs.call(&"emit_status", "THREE SEALS ALIGNED!")
	else:
		_r16_next_order = 1
		for lev in _room_refs.get("levers", []):
			if is_instance_valid(lev) and lev.has_method(&"reset_lever"):
				lev.call(&"reset_lever")
		_play_sfx(&"SFX_DOOR_LOCKED")
		if gs != null and gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "WRONG SEAL ORDER - RESET!")


func _on_r20_ignite_braziers() -> void:
	for braz in _room_refs.get("braziers", []):
		if is_instance_valid(braz) and braz.has_method(&"ignite_silent"):
			braz.call(&"ignite_silent")
	_play_sfx(&"SFX_LANTERN_IGNITE")


func _on_r20_summon_skeletons(positions: Array[Vector2]) -> void:
	if not is_instance_valid(ysort_entities):
		return
	for i in range(positions.size()):
		var pos: Vector2 = positions[i]
		var skel: CharacterBody2D = ENEMY_SKELETON_SCRIPT.new()
		skel.name = StringName("ENM_SKELETON_SUMMON_%d" % i)
		skel.position = pos
		skel.patrol_start = pos
		skel.patrol_end = pos
		ysort_entities.add_child(skel)
		if is_instance_valid(lighting_vfx_layer):
			VFX_ONESHOT.spawn(lighting_vfx_layer, VFX_DUST_PUFF_FRAMES, pos, &"play")


func _on_r20_boss_defeated() -> void:
	var boss_gate: Node = _room_refs.get("boss_gate", null)
	if is_instance_valid(boss_gate) and boss_gate.has_method(&"unlock"):
		boss_gate.call(&"unlock", false)
	if is_instance_valid(hud_layer) and hud_layer.has_method(&"hide_boss_bar"):
		hud_layer.call(&"hide_boss_bar")
	var altar: Node = _room_refs.get("ascension_altar", null)
	if is_instance_valid(altar) and altar.has_method(&"illuminate"):
		altar.call(&"illuminate")
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"set_music_track"):
		audio.call(&"set_music_track", &"BGM_FLOOR3_SANCTUM", &"AMB_SANCTUM_HUM")
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"emit_status"):
		gs.call(&"emit_status", "KING MALAKOR VANQUISHED!")


func _on_player_died() -> void:
	if is_instance_valid(hud_layer) and hud_layer.has_method(&"hide_boss_bar"):
		hud_layer.call(&"hide_boss_bar")
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		gs.set(&"death_count", int(gs.get(&"death_count")) + 1)
	if is_instance_valid(game_over_overlay) and game_over_overlay.has_method(&"show_game_over"):
		game_over_overlay.call(&"show_game_over")


func _on_pause_restart_requested() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"reset_new_game"):
		gs.call(&"reset_new_game")
	load_room(&"R01", &"")


func _on_quit_to_title_requested() -> void:
	if _transitioning_scene:
		return
	_transitioning_scene = true
	if get_tree() != null:
		get_tree().paused = false
		get_tree().change_scene_to_file(TITLE_SCENE_PATH)


func _any_modal_open() -> bool:
	for modal in [pause_menu, lore_popup, shrine_menu, game_over_overlay]:
		if is_instance_valid(modal) and modal.visible:
			return true
	return false


func _play_sfx(sfx_id: StringName) -> void:
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", sfx_id)
