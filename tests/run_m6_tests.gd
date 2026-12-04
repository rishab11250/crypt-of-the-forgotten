extends SceneTree

const SCENE_PATH := "res://scenes/vertical_slice/R09_SunkenCistern.tscn"
const PROJECTILE_SCRIPT_PATH := "res://scripts/combat/projectile.gd"
const ARCHER_FRAMES_PATH := "res://resources/animations/ENM_BONE_ARCHER.tres"

var _failures: PackedStringArray = PackedStringArray()
var _passes: PackedStringArray = PackedStringArray()

var _scene: Node = null
var _game_state: Node = null
var _audio_mgr: Node = null
var _hero: CharacterBody2D = null
var _hud: CanvasLayer = null
var _camera: Camera2D = null
var _ground_layer: TileMapLayer = null
var _bridge_layer: TileMapLayer = null
var _ysort: Node2D = null

var _tracked_hp: int = 16
var _tracked_max_hp: int = 16
var _tracked_mp: int = 60
var _tracked_max_mp: int = 60
var _tracked_sta: float = 100.0
var _tracked_max_sta: float = 100.0
var _tracked_toxin: bool = false
var _tracked_immune: float = 0.0
var _tracked_gold: int = 79
var _tracked_keys: int = 0


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("[M6_TEST] Starting Milestone 6 headless SceneTree test suite...")

	var ok_boot := await _test_group_1_boot_and_audio()
	if ok_boot:
		await _test_group_2_moat_and_bridge()
		await _test_group_3_chest_and_urns()
		await _test_group_4_secret_wall_and_parry()
		await _test_group_5_combat_toxin_and_antidote()
		await _test_group_6_dart_trap_cadence()
		await _test_group_7_hud_and_camera()
	await _test_group_8_teardown()

	print("[M6_TEST] Passed assertions: %d | Failed assertions: %d" % [_passes.size(), _failures.size()])
	if _failures.is_empty():
		print("[PASS] All 8 Milestone 6 test groups passed cleanly.")
		quit(0)
	else:
		for f in _failures:
			printerr("[FAIL] %s" % f)
		quit(1)


func _assert(cond: bool, msg: String) -> bool:
	if cond:
		_passes.append(msg)
		return true
	_failures.append(msg)
	printerr("[ASSERT_FAIL] %s" % msg)
	return false


func _step_frames(count: int) -> void:
	for _i in range(count):
		await physics_frame


func _step_process_frames(count: int) -> void:
	for _i in range(count):
		await process_frame


func _press_action(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = 1.0
	Input.parse_input_event(ev)


func _release_action(action: StringName) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	ev.strength = 0.0
	Input.parse_input_event(ev)


func _release_all_inputs() -> void:
	for act in [
		&"move_up", &"move_down", &"move_left", &"move_right",
		&"attack", &"lantern_flare", &"dodge", &"guard",
		&"interact", &"use_herb", &"pause", &"restart"
	]:
		if Input.is_action_pressed(act):
			_release_action(act)


func _tap_action(action: StringName, hold_frames: int = 2) -> void:
	_press_action(action)
	await _step_frames(hold_frames)
	_release_action(action)
	await _step_frames(2)


func _face_dir(action: StringName) -> void:
	_press_action(action)
	await _step_frames(2)
	_release_action(action)
	await _step_frames(1)


func _get_prop(obj: Object, candidates: Array[String], fallback: Variant) -> Variant:
	if obj == null or not is_instance_valid(obj):
		return fallback
	for prop_name in candidates:
		var val: Variant = obj.get(prop_name)
		if val != null:
			return val
	return fallback


func _get_gold() -> int:
	if _game_state != null and _game_state.has_method(&"get_item_count"):
		var count: int = int(_game_state.call(&"get_item_count", &"CON_GOLD_COIN"))
		if count > 0 or _tracked_gold == 0:
			return count
	var prop_gold: Variant = _get_prop(_game_state, ["gold", "gold_count"], null)
	if prop_gold != null:
		return int(prop_gold)
	return _tracked_gold


func _get_keys() -> int:
	if _game_state != null and _game_state.has_method(&"get_item_count"):
		var count: int = int(_game_state.call(&"get_item_count", &"KEY_IRON_CRYPT"))
		if count > 0:
			return count
	var prop_keys: Variant = _get_prop(_game_state, ["keys", "key_count"], null)
	if prop_keys != null:
		return int(prop_keys)
	return _tracked_keys


func _set_enemies_active(active: bool) -> void:
	if _ysort == null:
		return
	var mode := Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	for n in _ysort.get_children():
		if n.name.begins_with("ENM_") and is_instance_valid(n):
			n.process_mode = mode


func _expected_glyph_rect(ch: String) -> Rect2:
	var code := clampi(ch.unicode_at(0) - 0x20, 0, 95)
	return Rect2((code % 16) * 8, (code / 16) * 8, 8, 8)


func _on_health_changed(cur: int, mx: int) -> void:
	_tracked_hp = cur
	_tracked_max_hp = mx


func _on_mana_changed(cur: int, mx: int) -> void:
	_tracked_mp = cur
	_tracked_max_mp = mx


func _on_stamina_changed(cur: float, mx: float) -> void:
	_tracked_sta = cur
	_tracked_max_sta = mx


func _on_toxin_state_changed(active: bool, immune_rem: float) -> void:
	_tracked_toxin = active
	_tracked_immune = immune_rem


func _on_inventory_changed(keys: int, gold: int, _equipped: Dictionary) -> void:
	_tracked_keys = keys
	_tracked_gold = gold


# ------------------------------------------------------------------------------
# Group 1: Initial Boot, Node Tree, GameState Baseline & Audio
# ------------------------------------------------------------------------------
func _test_group_1_boot_and_audio() -> bool:
	print("[M6_TEST] Group 1: Boot, GameState baseline & Audio...")
	_game_state = root.get_node_or_null("GameState")
	_audio_mgr = root.get_node_or_null("AudioManager")
	var ok := true
	ok = _assert(_game_state != null, "Autoload /root/GameState exists") and ok
	ok = _assert(_audio_mgr != null, "Autoload /root/AudioManager exists") and ok
	if not ok:
		return false

	_game_state.call(&"reset_vertical_slice")
	if not _game_state.is_connected(&"inventory_changed", _on_inventory_changed):
		_game_state.connect(&"inventory_changed", _on_inventory_changed)

	var err := change_scene_to_file(SCENE_PATH)
	ok = _assert(err == OK, "change_scene_to_file(R09_SunkenCistern.tscn) returns OK") and ok
	await _step_process_frames(6)
	await _step_frames(2)

	_scene = current_scene
	ok = _assert(_scene != null and _scene.name == &"R09_SunkenCistern", "Current scene is R09_SunkenCistern") and ok
	if not ok:
		return false

	_hero = _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/PLR_HERO") as CharacterBody2D
	_hud = _scene.get_node_or_null("HUDLayer") as CanvasLayer
	_camera = _scene.get_node_or_null("Camera2D") as Camera2D
	_ground_layer = _scene.get_node_or_null("WorldRoot/ActiveRoom/GroundLayer") as TileMapLayer
	_bridge_layer = _scene.get_node_or_null("WorldRoot/ActiveRoom/BridgeLayer") as TileMapLayer
	_ysort = _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities") as Node2D

	ok = _assert(_hero != null, "PLR_HERO exists") and ok
	ok = _assert(_hud != null, "HUDLayer exists") and ok
	ok = _assert(_camera != null, "Camera2D exists") and ok
	ok = _assert(_ground_layer != null and _bridge_layer != null and _ysort != null, "Room layers exist") and ok
	if not ok:
		return false

	_hero.connect(&"health_changed", _on_health_changed)
	_hero.connect(&"mana_changed", _on_mana_changed)
	_hero.connect(&"stamina_changed", _on_stamina_changed)
	_hero.connect(&"toxin_state_changed", _on_toxin_state_changed)

	_tracked_hp = int(_get_prop(_hero, ["hp", "current_hp"], 16))
	_tracked_max_hp = int(_get_prop(_hero, ["max_hp"], 16))
	_tracked_mp = int(_get_prop(_hero, ["mp", "current_mp"], 60))
	_tracked_max_mp = int(_get_prop(_hero, ["max_mp"], 60))
	_tracked_sta = float(_get_prop(_hero, ["stamina", "current_stamina"], 100.0))
	_tracked_max_sta = float(_get_prop(_hero, ["max_stamina"], 100.0))

	_assert(_hero.global_position.distance_to(Vector2(296, 112)) <= 1.0, "PLR_HERO spawns at (296, 112)")
	_assert(_tracked_hp == 16 and _tracked_max_hp == 16, "Baseline HP is 16/16")
	_assert(_tracked_mp == 60 and _tracked_max_mp == 60, "Baseline MP is 60/60")
	_assert(is_equal_approx(_tracked_sta, 100.0), "Baseline STA is 100")
	_assert(_get_gold() == 79, "Baseline Gold is 79")
	_assert(_get_keys() == 0, "Baseline Keys is 0")
	_assert(bool(_game_state.call(&"has_item", &"WPN_RUSTED_BLADE")), "Baseline owns WPN_RUSTED_BLADE")
	_assert(bool(_game_state.call(&"has_item", &"WPN_CRYPT_LANTERN")), "Baseline owns WPN_CRYPT_LANTERN")
	_assert(not bool(_game_state.call(&"has_item", &"SHD_IRON_BUCKLER")), "Baseline does NOT own SHD_IRON_BUCKLER")

	var bgm := _scene.get_node_or_null("AudioManager/BGMPlayer") as AudioStreamPlayer
	var amb := _scene.get_node_or_null("AudioManager/AMBPlayer") as AudioStreamPlayer
	_assert(bgm != null and bgm.playing, "BGMPlayer.playing == true on entry")
	_assert(amb != null and amb.playing, "AMBPlayer.playing == true on entry")
	return true


# ------------------------------------------------------------------------------
# Group 2: SW Moat Isolation & Lever Bridge Swap
# ------------------------------------------------------------------------------
func _test_group_2_moat_and_bridge() -> void:
	print("[M6_TEST] Group 2: SW moat isolation & lever bridge swap...")
	_set_enemies_active(false)
	_release_all_inputs()

	_assert(not _bridge_layer.visible, "BridgeLayer initially hidden")
	_assert(not bool(_game_state.call(&"get_flag", &"R09_bridge_extended")), "R09_bridge_extended initially false")

	# Attempt to cross (6,11) before lever pull (tile (7,11) center = (120, 184))
	_hero.global_position = Vector2(120, 184)
	_hero.velocity = Vector2.ZERO
	_press_action(&"move_left")
	await _step_frames(35)
	_release_action(&"move_left")
	await _step_frames(2)
	_assert(_hero.global_position.x > 110.0, "PLR_HERO blocked by SW moat at (6,11) before lever (x=%.1f)" % _hero.global_position.x)

	# Pull PRP_LEVER_SWITCH at (152, 136)
	_hero.global_position = Vector2(152, 148)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_up")
	await _tap_action(&"interact", 2)
	await _step_frames(4)

	var lever_spr := _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/PRP_LEVER_SWITCH/Sprite2D") as Sprite2D
	_assert(_bridge_layer.visible, "BridgeLayer.visible == true after lever pull")
	_assert(bool(_game_state.call(&"get_flag", &"R09_bridge_extended")), "R09_bridge_extended flag true")
	_assert(lever_spr != null and lever_spr.region_rect == Rect2(16, 0, 16, 16), "Lever Sprite2D swapped to pulled frame")
	_assert(_ground_layer.get_cell_atlas_coords(Vector2i(5, 11)) == Vector2i(0, 4), "GroundLayer (5,11) swapped to Vector2i(0,4)")
	_assert(_ground_layer.get_cell_atlas_coords(Vector2i(6, 11)) == Vector2i(0, 4), "GroundLayer (6,11) swapped to Vector2i(0,4)")

	# Traverse bridge from (7,11) -> (3,11)
	_hero.global_position = Vector2(120, 184)
	_hero.velocity = Vector2.ZERO
	_press_action(&"move_left")
	await _step_frames(55)
	_release_action(&"move_left")
	await _step_frames(2)
	_assert(_hero.global_position.x < 80.0, "PLR_HERO crosses bridge to SW island (x=%.1f < 80.0)" % _hero.global_position.x)

	# Confirm row 13 moat ((5,13) & (6,13)) stays solid
	_hero.global_position = Vector2(120, 216)
	_hero.velocity = Vector2.ZERO
	_press_action(&"move_left")
	await _step_frames(35)
	_release_action(&"move_left")
	await _step_frames(2)
	_assert(_hero.global_position.x > 110.0, "Row 13 moat (5..6,13) remains solid (x=%.1f > 110.0)" % _hero.global_position.x)


# ------------------------------------------------------------------------------
# Group 3: Chest & Urns
# ------------------------------------------------------------------------------
func _test_group_3_chest_and_urns() -> void:
	print("[M6_TEST] Group 3: PRP_CHEST_WOOD & PRP_URN_Herb/Gold...")
	_release_all_inputs()

	# PRP_CHEST_WOOD at (56, 184)
	_hero.global_position = Vector2(56, 198)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_up")
	await _tap_action(&"interact", 2)
	await _step_frames(4)

	var chest_spr := _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/PRP_CHEST_WOOD/Sprite2D") as Sprite2D
	_assert(chest_spr != null and chest_spr.region_rect == Rect2(16, 0, 16, 16), "PRP_CHEST_WOOD opened frame")
	_assert(bool(_game_state.call(&"has_item", &"CON_ANCIENT_SHARD")), "CON_ANCIENT_SHARD granted by chest")
	_assert(_get_gold() == 99, "Gold updated 79 -> 99 after chest (%d)" % _get_gold())

	# PRP_URN_Herb at (264, 184)
	_hero.global_position = Vector2(248, 184)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_right")
	await _tap_action(&"attack", 2)
	await _step_frames(20)
	_press_action(&"move_right")
	await _step_frames(18)
	_release_action(&"move_right")
	await _step_frames(4)

	var urn_herb_col := _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/PRP_URN_Herb/CollisionShape2D") as CollisionShape2D
	_assert(urn_herb_col != null and urn_herb_col.disabled, "PRP_URN_Herb collider disabled after slash")
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANTIDOTE_HERB")) >= 1, "CON_ANTIDOTE_HERB collected from PRP_URN_Herb")

	# PRP_URN_Gold at (56, 216)
	_hero.global_position = Vector2(72, 216)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_left")
	await _tap_action(&"attack", 2)
	await _step_frames(20)
	_press_action(&"move_left")
	await _step_frames(18)
	_release_action(&"move_left")
	await _step_frames(4)

	var urn_gold_col := _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/PRP_URN_Gold/CollisionShape2D") as CollisionShape2D
	_assert(urn_gold_col != null and urn_gold_col.disabled, "PRP_URN_Gold collider disabled after slash")
	_assert(_get_gold() == 104, "Gold updated 99 -> 104 after PRP_URN_Gold (%d)" % _get_gold())


# ------------------------------------------------------------------------------
# Group 4: Secret Wall Shimmer & Shatter + SHD_IRON_BUCKLER Parry
# ------------------------------------------------------------------------------
func _test_group_4_secret_wall_and_parry() -> void:
	print("[M6_TEST] Group 4: DOR_SECRET_WALL_N shimmer/shatter + SHD_IRON_BUCKLER parry...")
	_release_all_inputs()

	var secret_wall := _scene.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities/DOR_SECRET_WALL_N")
	var wall_col := secret_wall.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var wall_spr := secret_wall.get_node_or_null("Sprite2D") as Sprite2D
	var shimmer := secret_wall.get_node_or_null("ShimmerOverlay") as CanvasItem
	var trans_trig := secret_wall.get_node_or_null("TransitionTrigger") as Area2D

	_assert(shimmer != null, "DOR_SECRET_WALL_N/ShimmerOverlay exists")
	_assert(trans_trig != null and not trans_trig.monitoring, "TransitionTrigger initially monitoring == false")

	# Move within 36 px of (160, 8)
	_hero.global_position = Vector2(160, 26)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_up")
	await _step_frames(4)
	_assert(shimmer != null and shimmer.visible, "Lantern shimmer active within 36 px of DOR_SECRET_WALL_N")

	# Shatter via Sword Slash
	await _tap_action(&"attack", 2)
	await _step_frames(20)
	_assert(bool(_game_state.call(&"get_flag", &"R09_secret_wall_open")), "R09_secret_wall_open flag true")
	_assert(wall_col != null and wall_col.disabled, "DOR_SECRET_WALL_N collider disabled")
	_assert(wall_spr != null and wall_spr.region_rect == Rect2(32, 0, 32, 32), "DOR_SECRET_WALL_N shattered region")
	_assert(trans_trig != null and trans_trig.monitoring, "TransitionTrigger monitoring == true after shatter")

	# Enter TransitionTrigger to claim SHD_IRON_BUCKLER
	_press_action(&"move_up")
	await _step_frames(28)
	_release_action(&"move_up")
	await _step_frames(4)
	_assert(bool(_game_state.call(&"has_item", &"SHD_IRON_BUCKLER")), "SHD_IRON_BUCKLER claimed via R13 TransitionTrigger")
	var slot2_icon := _hud.get_node_or_null("ZoneC_Equipment/Slot_2_Icon") as CanvasItem
	_assert(slot2_icon != null and slot2_icon.visible, "HUD Slot_2_Icon visible after claiming SHD_IRON_BUCKLER")

	# Parry reflection (0.18s window, 140 px/s, 4 dmg)
	var proj_script := load(PROJECTILE_SCRIPT_PATH) as GDScript
	var archer_frames := load(ARCHER_FRAMES_PATH) as SpriteFrames
	var archer := _ysort.get_node_or_null("ENM_BONE_ARCHER")
	_assert(proj_script != null and archer_frames != null, "Projectile script and ENM_BONE_ARCHER frames loaded")
	if proj_script != null and archer_frames != null:
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		var hp_before_parry := _tracked_hp

		var proj: Area2D = proj_script.new()
		_ysort.add_child(proj)
		proj.global_position = Vector2(144, 112)
		proj.call(&"setup", Vector2.RIGHT, 140.0, 2, archer_frames, &"arrow_projectile", archer)

		_press_action(&"guard")
		await _step_frames(12)
		_release_action(&"guard")
		await _step_frames(2)

		_assert(_tracked_hp == hp_before_parry, "Parry prevented HP loss")
		_assert(is_instance_valid(proj) and bool(_get_prop(proj, ["reflected"], false)), "Projectile marked reflected == true")
		if is_instance_valid(proj):
			var pdir: Vector2 = _get_prop(proj, ["direction", "dir"], Vector2.ZERO)
			var pdmg: int = int(_get_prop(proj, ["damage", "dmg"], 0))
			_assert(pdir.x < 0.0, "Reflected projectile travels opposite direction (dir.x=%.2f)" % pdir.x)
			_assert(pdmg == 4, "Reflected projectile deals 4 dmg (got %d)" % pdmg)
			_assert(proj.collision_layer == 8, "Reflected projectile layer == 8 player_hitbox (got %d)" % proj.collision_layer)
			proj.queue_free()
			await _step_frames(2)


# ------------------------------------------------------------------------------
# Group 5: Combat, Toxin & Antidote
# ------------------------------------------------------------------------------
func _test_group_5_combat_toxin_and_antidote() -> void:
	print("[M6_TEST] Group 5: Slime 2x fire, Toxin, Antidote & Bone Archer...")
	_release_all_inputs()
	_hero.call(&"respawn_at_checkpoint")
	await _step_frames(50) # clear respawn hurt grace (0.75s)
	_set_enemies_active(true)

	# 5A: ENM_SLIME_OOZE_A -> Lantern Flare (4 fire dmg) + Sword (2 dmg, +2 MP)
	var slime_a := _ysort.get_node_or_null("ENM_SLIME_OOZE_A") as CharacterBody2D
	var slime_b := _ysort.get_node_or_null("ENM_SLIME_OOZE_B") as CharacterBody2D
	var archer := _ysort.get_node_or_null("ENM_BONE_ARCHER") as CharacterBody2D
	if is_instance_valid(slime_b):
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
	if is_instance_valid(archer):
		archer.process_mode = Node.PROCESS_MODE_DISABLED

	_assert(is_instance_valid(slime_a), "ENM_SLIME_OOZE_A alive before combat test")
	if is_instance_valid(slime_a):
		var mp_before_flare := _tracked_mp
		_hero.global_position = slime_a.global_position + Vector2(26, 0)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		await _tap_action(&"lantern_flare", 2)
		await _step_frames(24)

		var slime_hp := int(_get_prop(slime_a, ["hp", "current_hp"], -1))
		_assert(_tracked_mp == mp_before_flare - 15, "Lantern Flare spent 15 MP (%d -> %d)" % [mp_before_flare, _tracked_mp])
		_assert(slime_hp == 2, "ENM_SLIME_OOZE_A took 4 Fire dmg (6 -> %d)" % slime_hp)

		var mp_before_slash := _tracked_mp
		_hero.global_position = slime_a.global_position + Vector2(16, 0)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		await _tap_action(&"attack", 2)
		await _step_frames(45)

		_assert(not is_instance_valid(slime_a) or slime_a.is_queued_for_deletion(), "ENM_SLIME_OOZE_A defeated after Flare + Sword")
		_assert(_tracked_mp == mp_before_slash + 2, "Sword kill granted +2 MP (%d -> %d)" % [mp_before_slash, _tracked_mp])

	# 5B: ENM_SLIME_OOZE_B unblocked hit = 2 HP + Toxin (1 HP / 2.5s, non-lethal at 1 HP) + Antidote
	if is_instance_valid(slime_b):
		slime_b.process_mode = Node.PROCESS_MODE_INHERIT
		var hp_before_slime := _tracked_hp
		_hero.global_position = slime_b.global_position + Vector2(12, 0)
		_hero.velocity = Vector2.ZERO
		for _i in range(120):
			await _step_frames(1)
			if _tracked_hp < hp_before_slime and _tracked_toxin:
				break
		_assert(_tracked_hp == hp_before_slime - 2, "Unblocked slime hit dealt 2 HP (%d -> %d)" % [hp_before_slime, _tracked_hp])
		_assert(_tracked_toxin, "Unblocked slime hit applied Toxin")

		# Isolate hero safely to observe Toxin tick (2.5s)
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		_assert(bool(_game_state.get(&"toxin_active")), "GameState.toxin_active synced true when Toxin applied")
		_hero.global_position = Vector2(160, 112)
		var hp_before_tick := _tracked_hp
		await _step_frames(160)
		_assert(_tracked_hp == hp_before_tick - 1, "Toxin ticked 1 HP after 2.5s (%d -> %d)" % [hp_before_tick, _tracked_hp])

		# Verify non-lethal Toxin at 1 HP
		await _step_frames(50) # clear any hurt grace
		if _tracked_hp > 1:
			_hero.call(&"take_damage", _tracked_hp - 1, _hero.global_position + Vector2(16, 0), false)
		await _step_frames(5)
		_assert(_tracked_hp == 1, "Hero lowered to 1 HP to test non-lethal Toxin")
		_hero.call(&"apply_toxin")
		await _step_frames(165)
		_assert(_tracked_hp == 1, "Toxin is non-lethal at 1 HP (HP stayed %d)" % _tracked_hp)

		# Use CON_ANTIDOTE_HERB (3 key)
		var herbs_before := int(_game_state.call(&"get_item_count", &"CON_ANTIDOTE_HERB"))
		if herbs_before < 1:
			_game_state.call(&"grant_item", &"CON_ANTIDOTE_HERB", 1)
			herbs_before = 1
		await _tap_action(&"use_herb", 2)
		await _step_frames(4)
		var herbs_after := int(_game_state.call(&"get_item_count", &"CON_ANTIDOTE_HERB"))
		_assert(not _tracked_toxin, "CON_ANTIDOTE_HERB cleared Toxin")
		_assert(_tracked_immune > 14.0, "CON_ANTIDOTE_HERB granted 15.0s immunity (%.2fs)" % _tracked_immune)
		_assert(not bool(_game_state.get(&"toxin_active")), "GameState.toxin_active synced false after antidote")
		_assert(float(_game_state.get(&"poison_immune_timer")) > 14.0, "GameState.poison_immune_timer synced (> 14.0s)")
		_assert(herbs_after == herbs_before - 1, "CON_ANTIDOTE_HERB count decremented (%d -> %d)" % [herbs_before, herbs_after])

		# 5B2: DODGE_ROLL (25 STA, 0.18s i-frames) + GameState.sta live sync
		_hero.call(&"respawn_at_checkpoint")
		await _step_frames(50)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		_press_action(&"dodge")
		await _step_frames(2)
		_release_action(&"dodge")
		_assert(is_equal_approx(_tracked_sta, 75.0), "DODGE_ROLL spent 25 STA (100 -> %.1f)" % _tracked_sta)
		_assert(is_equal_approx(float(_game_state.get(&"sta")), 75.0), "GameState.sta synced to 75.0 on dodge")
		await _step_frames(2) # ~0.067s inside 0.18s i-frames
		var hp_dodge := _tracked_hp
		var dodge_hit: bool = bool(_hero.call(&"take_damage", 2, _hero.global_position + Vector2(16, 0), false))
		_assert(not dodge_hit and _tracked_hp == hp_dodge, "DODGE_ROLL 0.18s i-frames blocked damage")
		await _step_frames(90) # regen back to 100 STA

		# 5B3: CHARGE_HOLD -> SPIN_ATTACK (30 STA, 3 dmg, +4 MP) & < 30 STA slash fallback (2 dmg, 0 STA)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _tap_action(&"lantern_flare", 2) # MP 60 -> 45 so +4 MP is observable
		await _step_frames(25)
		slime_b.global_position = Vector2(142, 112)
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		await _face_dir(&"move_left")
		var mp_before_spin := _tracked_mp
		var sta_before_spin := _tracked_sta
		_press_action(&"attack")
		await _step_frames(30)
		slime_b.process_mode = Node.PROCESS_MODE_INHERIT
		await _step_frames(5) # > 0.28s attack + 0.17s charge = 0.45s CHARGE_HOLD
		_release_action(&"attack")
		await _step_frames(12)
		var slime_b_hp := int(_get_prop(slime_b, ["hp", "current_hp"], -1))
		_assert(is_equal_approx(_tracked_sta, sta_before_spin - 30.0), "SPIN_ATTACK spent 30 STA (%.1f -> %.1f)" % [sta_before_spin, _tracked_sta])
		_assert(is_equal_approx(float(_game_state.get(&"sta")), _tracked_sta), "GameState.sta synced after SPIN_ATTACK")
		_assert(slime_b_hp == 3, "SPIN_ATTACK dealt 3 dmg to slime_b (6 -> %d)" % slime_b_hp)
		_assert(_tracked_mp == mp_before_spin + 4, "SPIN_ATTACK granted +4 MP (%d -> %d)" % [mp_before_spin, _tracked_mp])

		# Drain stamina < 10.0 so CHARGE_HOLD regen never reaches 30.0 (fallback to 2 dmg slash, 0 STA)
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		await _step_frames(30) # regen 70 -> >= 75 so 3 dodges reach ~0..5 STA
		for _d in range(3):
			if _tracked_sta >= 25.0:
				await _tap_action(&"dodge", 2)
				await _step_frames(18)
		slime_b.global_position = Vector2(144, 112)
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		_press_action(&"attack")
		await _step_frames(30)
		slime_b.process_mode = Node.PROCESS_MODE_INHERIT
		await _step_frames(5)
		var sta_before_fallback := _tracked_sta
		var mp_before_fallback := _tracked_mp
		_release_action(&"attack")
		await _step_frames(12)
		var slime_b_hp_after := int(_get_prop(slime_b, ["hp", "current_hp"], -1))
		_assert(slime_b_hp_after == 1, "< 30 STA charge release fell back to 2 dmg slash (3 -> %d)" % slime_b_hp_after)
		_assert(_tracked_mp == mp_before_fallback + 2, "Fallback slash granted +2 MP (%d -> %d)" % [mp_before_fallback, _tracked_mp])
		_assert(_tracked_sta >= sta_before_fallback, "Fallback slash spent 0 STA (%.1f -> %.1f)" % [sta_before_fallback, _tracked_sta])

		# 5B4: GUARD block (15 STA, 0 HP, no Toxin) + melee single-trigger (_block_cooldown)
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		_hero.call(&"respawn_at_checkpoint")
		await _step_frames(95)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		slime_b.global_position = Vector2(138, 112) # outside contact while parry window expires
		await _face_dir(&"move_left")
		_press_action(&"guard")
		await _step_frames(15) # > 0.18s parry window so GUARD blocks
		var hp_before_block := _tracked_hp
		var sta_before_block := _tracked_sta
		slime_b.set(&"_contact_cooldown", 0.0)
		slime_b.global_position = Vector2(154, 112)
		slime_b.process_mode = Node.PROCESS_MODE_INHERIT
		await _step_frames(10) # 10 consecutive overlap frames < 0.25s _block_cooldown
		_release_action(&"guard")
		slime_b.process_mode = Node.PROCESS_MODE_DISABLED
		_assert(_tracked_hp == hp_before_block, "GUARD block prevented HP loss on slime contact")
		_assert(not _tracked_toxin, "GUARD block prevented Toxin on slime contact")
		_assert(is_equal_approx(_tracked_sta, sta_before_block - 15.0), "GUARD block spent 15 STA once across 10 overlap frames (%.1f -> %.1f)" % [sta_before_block, _tracked_sta])

		# 5B5: GUARD_BREAK (< 15 STA -> 0 STA, 1 HP, #EB4B56 stamina flash)
		while _tracked_sta < 99.9:
			await _step_frames(2)
		for _d in range(4):
			if _tracked_sta >= 25.0:
				await _tap_action(&"dodge", 2)
				await _step_frames(18)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		var hp_before_gb := _tracked_hp
		_press_action(&"guard")
		await _step_frames(13) # > 0.18s parry window while STA remains 0.0 (< 15.0)
		var gb_proj_script := load(PROJECTILE_SCRIPT_PATH) as GDScript
		var gb_frames := load(ARCHER_FRAMES_PATH) as SpriteFrames
		var gb_proj: Area2D = gb_proj_script.new()
		_ysort.add_child(gb_proj)
		gb_proj.global_position = Vector2(144, 112)
		gb_proj.call(&"setup", Vector2.RIGHT, 140.0, 2, gb_frames, &"arrow_projectile", null)
		await _step_frames(15)
		_release_action(&"guard")
		var sta_fill_gb := _hud.get_node_or_null("ZoneA_HealthStamina/Stamina_Fill") as ColorRect
		var expected_gb_color := Color(0.921569, 0.294118, 0.337255, 1.0)
		_assert(_tracked_hp == hp_before_gb - 1, "GUARD_BREAK applied half damage 1 HP (%d -> %d)" % [hp_before_gb, _tracked_hp])
		_assert(is_equal_approx(_tracked_sta, 0.0), "GUARD_BREAK drained remaining STA to 0.0 (%.1f)" % _tracked_sta)
		_assert(sta_fill_gb != null and Vector4(sta_fill_gb.color.r, sta_fill_gb.color.g, sta_fill_gb.color.b, 1.0).distance_to(Vector4(expected_gb_color.r, expected_gb_color.g, expected_gb_color.b, 1.0)) < 0.03, "GUARD_BREAK flashed #EB4B56 on Stamina_Fill")
		if is_instance_valid(gb_proj):
			gb_proj.queue_free()
			await _step_frames(2)

		# 5B6: Regression — rear melee hit (dot < 0) during frontal _block_cooldown must NOT be blocked
		_hero.call(&"respawn_at_checkpoint")
		await _step_frames(50)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_left")
		_press_action(&"guard")
		await _step_frames(15) # > 0.18s parry window
		var front_blk: bool = bool(_hero.call(&"take_damage", 2, _hero.global_position + Vector2(-14, 0), true, slime_b))
		var hp_after_front := _tracked_hp
		var rear_blk: bool = bool(_hero.call(&"take_damage", 2, _hero.global_position + Vector2(14, 0), true, null))
		_release_action(&"guard")
		_assert(not front_blk and hp_after_front == 16, "Frontal melee hit blocked during guard")
		_assert(rear_blk and _tracked_hp == 14 and _tracked_toxin, "Rear melee hit (dot < 0) during front _block_cooldown must NOT be blocked")

	# 5C: ENM_BONE_ARCHER retreat (< 40 px), arrow shot (140 px/s) & 2-hit death (+2 MP/hit)
	_hero.call(&"respawn_at_checkpoint")
	await _step_frames(50)
	if is_instance_valid(archer):
		archer.process_mode = Node.PROCESS_MODE_INHERIT
		archer.global_position = Vector2(232, 88)
		var archer_start_x := archer.global_position.x
		_hero.global_position = Vector2(204, 88) # 28 px away (< 40 px)
		_hero.velocity = Vector2.ZERO

		var saw_arrow := false
		var max_x := archer_start_x
		for _i in range(150):
			await _step_frames(1)
			if is_instance_valid(archer):
				max_x = maxf(max_x, archer.global_position.x)
			for child in _ysort.get_children():
				if child is Area2D and _get_prop(child, ["speed"], null) != null:
					var spd := float(_get_prop(child, ["speed"], 0.0))
					if is_equal_approx(spd, 140.0):
						saw_arrow = true
		_assert(max_x > archer_start_x + 4.0, "ENM_BONE_ARCHER retreated when < 40 px (start=%.1f, max=%.1f)" % [archer_start_x, max_x])
		_assert(saw_arrow, "ENM_BONE_ARCHER fired 140 px/s arrow projectile")

		# Spend 15 MP on Lantern Flare safely away from archer so +2 MP per hit is observable (45 -> 49)
		_hero.global_position = Vector2(160, 112)
		_hero.velocity = Vector2.ZERO
		await _tap_action(&"lantern_flare", 2)
		await _step_frames(25)

		# Kill archer in 2 sword hits (+2 MP each)
		var mp_start := _tracked_mp
		_hero.global_position = archer.global_position + Vector2(-16, 0)
		_hero.velocity = Vector2.ZERO
		await _face_dir(&"move_right")
		await _tap_action(&"attack", 2)
		await _step_frames(25)

		if is_instance_valid(archer):
			_hero.global_position = archer.global_position + Vector2(-16, 0)
			_hero.velocity = Vector2.ZERO
			await _face_dir(&"move_right")
			await _tap_action(&"attack", 2)
			await _step_frames(45)

		_assert(not is_instance_valid(archer) or archer.is_queued_for_deletion(), "ENM_BONE_ARCHER died in 2 sword hits")
		_assert(_tracked_mp == mp_start + 4, "2 sword hits on archer granted +4 MP (%d -> %d)" % [mp_start, _tracked_mp])


# ------------------------------------------------------------------------------
# Group 6: TRP_DART_WALL 2.20s Fixed Cadence
# ------------------------------------------------------------------------------
func _test_group_6_dart_trap_cadence() -> void:
	print("[M6_TEST] Group 6: TRP_DART_WALL 2.20s cycle...")
	_release_all_inputs()
	_hero.global_position = Vector2(160, 112)
	_hero.velocity = Vector2.ZERO

	var trap_w := _ysort.get_node_or_null("TRP_DART_WALL_W")
	var trap_spr := trap_w.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_assert(trap_w != null and trap_spr != null, "TRP_DART_WALL_W and AnimatedSprite2D exist")
	if trap_spr == null:
		return

	var seen_anims: Dictionary = {}
	var saw_dart := false
	for _i in range(150): # 2.50s > 2.20s cycle
		await _step_frames(1)
		seen_anims[trap_spr.animation] = true
		for child in _ysort.get_children():
			if child is Area2D and _get_prop(child, ["speed"], null) != null:
				var spd := float(_get_prop(child, ["speed"], 0.0))
				var dmg := int(_get_prop(child, ["damage", "dmg"], 0))
				if is_equal_approx(spd, 140.0) and dmg == 2:
					saw_dart = true

	_assert(seen_anims.has(&"idle"), "TRP_DART_WALL_W cycled through 'idle'")
	_assert(seen_anims.has(&"warning"), "TRP_DART_WALL_W cycled through 'warning'")
	_assert(seen_anims.has(&"fire"), "TRP_DART_WALL_W cycled through 'fire'")
	_assert(saw_dart, "TRP_DART_WALL_W spawned 140 px/s 2 HP dart projectile")

	# GuardArc reach parry on live TRP_DART_WALL_W dart projectile (isolate from TRP_DART_WALL_E behind hero)
	var trap_e := _ysort.get_node_or_null("TRP_DART_WALL_E")
	if trap_e != null:
		trap_e.process_mode = Node.PROCESS_MODE_DISABLED
	_hero.call(&"respawn_at_checkpoint")
	await _step_frames(50)
	_hero.global_position = Vector2(128, 72)
	_hero.velocity = Vector2.ZERO
	await _face_dir(&"move_left")
	var hp_live_parry := _tracked_hp
	var live_dart_reflected := false
	var guard_active := false
	for _i in range(160):
		await _step_frames(1)
		for child in _ysort.get_children():
			if child is Area2D and _get_prop(child, ["speed"], null) != null:
				if bool(_get_prop(child, ["reflected"], false)) and int(_get_prop(child, ["damage", "dmg"], 0)) == 4:
					live_dart_reflected = true
					break
				var pdir: Vector2 = _get_prop(child, ["direction"], Vector2.ZERO)
				if not guard_active and pdir.x > 0.0 and child.global_position.y > 64.0 and child.global_position.y < 80.0 and child.global_position.x >= 96.0 and child.global_position.x <= 116.0:
					_press_action(&"guard")
					guard_active = true
		if live_dart_reflected:
			break
	if guard_active:
		_release_action(&"guard")
	if trap_e != null:
		trap_e.process_mode = Node.PROCESS_MODE_INHERIT
	_assert(live_dart_reflected, "GuardArc intercepted & reflected live TRP_DART_WALL_W dart (4 dmg)")
	_assert(_tracked_hp == hp_live_parry, "Live GuardArc dart parry prevented HP loss")


# ------------------------------------------------------------------------------
# Group 7: HUD Sync & Camera2D Clamp
# ------------------------------------------------------------------------------
func _test_group_7_hud_and_camera() -> void:
	print("[M6_TEST] Group 7: HUD sync & Camera2D clamp...")
	_release_all_inputs()
	_hero.call(&"respawn_at_checkpoint")
	await _step_frames(50)

	# Lower HP from 16 -> 13 to verify full/half/empty hearts
	_hero.call(&"take_damage", 3, _hero.global_position + Vector2(16, 0), false)
	await _step_frames(3)
	_assert(_tracked_hp == 13, "HP lowered to 13 for HUD heart sync check (got %d)" % _tracked_hp)

	var h0 := _hud.get_node_or_null("ZoneA_HealthStamina/Heart_0") as Sprite2D
	var h6 := _hud.get_node_or_null("ZoneA_HealthStamina/Heart_6") as Sprite2D
	var h7 := _hud.get_node_or_null("ZoneA_HealthStamina/Heart_7") as Sprite2D
	_assert(h0 != null and is_equal_approx(h0.region_rect.position.x, 0.0), "Heart_0 shows Full (x=0)")
	_assert(h6 != null and is_equal_approx(h6.region_rect.position.x, 16.0), "Heart_6 shows Half (x=16)")
	_assert(h7 != null and is_equal_approx(h7.region_rect.position.x, 32.0), "Heart_7 shows Empty (x=32)")

	# Mana crystals (60/60 -> all 6 Full)
	var m0 := _hud.get_node_or_null("ZoneB_Mana/Mana_0") as Sprite2D
	var m5 := _hud.get_node_or_null("ZoneB_Mana/Mana_5") as Sprite2D
	_assert(m0 != null and is_equal_approx(m0.region_rect.position.x, 0.0), "Mana_0 shows Full")
	_assert(m5 != null and is_equal_approx(m5.region_rect.position.x, 0.0), "Mana_5 shows Full at 60 MP")

	# Stamina bar fill
	var sta_fill := _hud.get_node_or_null("ZoneA_HealthStamina/Stamina_Fill") as ColorRect
	var expected_right := 5.0 + 98.0 * (_tracked_sta / _tracked_max_sta)
	_assert(sta_fill != null and absf(sta_fill.offset_right - expected_right) <= 1.5, "Stamina_Fill offset_right synced (%.1f vs %.1f)" % [sta_fill.offset_right if sta_fill else -1.0, expected_right])

	# Gold & Key glyphs (104 gold -> "G:104", 0 keys -> "K:0")
	var g2 := _hud.get_node_or_null("ZoneD_KeysGold/GoldGlyph_2") as Sprite2D
	var g3 := _hud.get_node_or_null("ZoneD_KeysGold/GoldGlyph_3") as Sprite2D
	var g4 := _hud.get_node_or_null("ZoneD_KeysGold/GoldGlyph_4") as Sprite2D
	var k2 := _hud.get_node_or_null("ZoneD_KeysGold/KeyGlyph_2") as Sprite2D
	var gold_str := "%03d" % _get_gold()
	_assert(g2 != null and g2.region_rect == _expected_glyph_rect(gold_str[0]), "GoldGlyph_2 matches '%s'" % gold_str[0])
	_assert(g3 != null and g3.region_rect == _expected_glyph_rect(gold_str[1]), "GoldGlyph_3 matches '%s'" % gold_str[1])
	_assert(g4 != null and g4.region_rect == _expected_glyph_rect(gold_str[2]), "GoldGlyph_4 matches '%s'" % gold_str[2])
	_assert(k2 != null and k2.region_rect == _expected_glyph_rect(str(_get_keys())), "KeyGlyph_2 matches '%d'" % _get_keys())

	# Camera2D vertical follow clamped to [-24.0, 0.0]
	_hero.global_position = Vector2(296, 112)
	await _step_frames(45)
	_assert(is_equal_approx(_camera.position.x, 0.0), "Camera2D.position.x == 0.0")
	_assert(absf(_camera.position.y - (-24.0)) <= 0.5, "Camera2D.position.y clamps to -24.0 at spawn (got %.2f)" % _camera.position.y)

	_hero.global_position = Vector2(200, 216)
	await _step_frames(45)
	_assert(_camera.position.y >= -24.0 and _camera.position.y <= 0.0, "Camera2D.position.y within [-24, 0] (got %.2f)" % _camera.position.y)
	_assert(absf(_camera.position.y - 0.0) <= 0.5, "Camera2D.position.y clamps to 0.0 at south y=216 (got %.2f)" % _camera.position.y)

	# 7B: DOR_WOOD_OPEN_E R08 boundary return
	_hero.global_position = Vector2(308, 112)
	_hero.velocity = Vector2.ZERO
	await _step_frames(4)
	_assert(_hero.global_position.distance_to(Vector2(296, 112)) <= 2.0, "DOR_WOOD_OPEN_E returned hero cleanly to (296, 112)")

	# 7C: DEAD -> respawn_at_checkpoint() preserving room_flags & gold
	_hero.call(&"respawn_at_checkpoint")
	await _step_frames(50) # clear hurt grace
	_hero.call(&"take_damage", 16, _hero.global_position + Vector2(16, 0), false)
	await _step_frames(4)
	_assert(int(_hero.get(&"state")) == 9, "PLR_HERO entered DEAD state at 0 HP")
	await _step_frames(45) # > 0.65s DEATH_RESPAWN_DELAY
	_assert(_tracked_hp == 16 and _tracked_mp == 60 and is_equal_approx(_tracked_sta, 100.0), "DEAD respawn restored 16/60/100 stats")
	_assert(bool(_game_state.call(&"get_flag", &"R09_bridge_extended")) and bool(_game_state.call(&"get_flag", &"R09_secret_wall_open")), "DEAD respawn preserved room_flags")
	_assert(_get_gold() == 104, "DEAD respawn preserved collected gold (104)")

	# 7D: KEY_ESCAPE pause toggle ("PAUSED")
	_press_action(&"pause")
	await _step_process_frames(2)
	_release_action(&"pause")
	await _step_process_frames(1)
	_assert(paused, "KEY_ESCAPE paused SceneTree")
	_assert(str(_hud.call(&"get_banner_text")) == "PAUSED", "Pause showed PAUSED HUD banner")
	_press_action(&"pause")
	await _step_process_frames(2)
	_release_action(&"pause")
	await _step_process_frames(1)
	_assert(not paused, "Second KEY_ESCAPE unpaused SceneTree")

	# 7E: KEY_R restart resetting room_flags & inventory
	_press_action(&"restart")
	await _step_process_frames(6)
	_release_action(&"restart")
	await _step_frames(2)
	_scene = current_scene
	_assert(_scene != null and _scene.name == &"R09_SunkenCistern", "KEY_R reloaded R09_SunkenCistern")
	_assert(not bool(_game_state.call(&"get_flag", &"R09_bridge_extended")), "KEY_R reset R09_bridge_extended to false")
	_assert(not bool(_game_state.call(&"get_flag", &"R09_secret_wall_open")), "KEY_R reset R09_secret_wall_open to false")
	_assert(_get_gold() == 79, "KEY_R reset gold to 79 (%d)" % _get_gold())
	_assert(not bool(_game_state.call(&"has_item", &"SHD_IRON_BUCKLER")), "KEY_R reset SHD_IRON_BUCKLER ownership")


# ------------------------------------------------------------------------------
# Group 8: Clean Leak-Free Teardown
# ------------------------------------------------------------------------------
func _test_group_8_teardown() -> void:
	print("[M6_TEST] Group 8: Clean leak-free teardown...")
	_release_all_inputs()
	if _audio_mgr != null and _audio_mgr.has_method(&"stop_all"):
		_audio_mgr.call(&"stop_all")
	if _scene != null and is_instance_valid(_scene):
		var bgm := _scene.get_node_or_null("AudioManager/BGMPlayer") as AudioStreamPlayer
		var amb := _scene.get_node_or_null("AudioManager/AMBPlayer") as AudioStreamPlayer
		if bgm != null:
			bgm.stop()
		if amb != null:
			amb.stop()
		unload_current_scene()
		_scene = null
	await _step_frames(5)
	_assert(current_scene == null, "Scene unloaded cleanly with 0 active scene references")
