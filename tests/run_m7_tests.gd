extends SceneTree

const TITLE_SCENE_PATH := "res://scenes/ui/TitleScreen.tscn"
const DUNGEON_SCENE_PATH := "res://scenes/game/DungeonGame.tscn"
const VICTORY_SCENE_PATH := "res://scenes/ui/VictoryScreen.tscn"
const DUNGEON_DATA := preload("res://scripts/data/dungeon_data.gd")
const SAVE_PATH := "user://savegame.json"

var _failures: PackedStringArray = PackedStringArray()
var _passes: PackedStringArray = PackedStringArray()

var _game_state: Node = null
var _audio_mgr: Node = null
var _prior_save_exists: bool = false
var _prior_save_text: String = ""


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("[M7_TEST] Starting Milestone 7 headless SceneTree test suite...")
	_backup_and_clear_save()

	_game_state = root.get_node_or_null("GameState")
	_audio_mgr = root.get_node_or_null("AudioManager")
	var ok_autoload := _assert(_game_state != null, "Autoload /root/GameState exists")
	ok_autoload = _assert(_audio_mgr != null, "Autoload /root/AudioManager exists") and ok_autoload

	if ok_autoload:
		var ok_g1 := await _test_group_1_title_and_new_descent()
		if ok_g1:
			await _test_group_2_all_20_rooms_cameras_and_connections()
			await _test_group_3_floor1_progression()
			await _test_group_4_floor2_progression()
			await _test_group_5_floor3_and_boss()
			await _test_group_6_ui_saveload_and_gameover()

	await _teardown_and_restore_save()

	print("[M7_TEST] Passed assertions: %d | Failed assertions: %d" % [_passes.size(), _failures.size()])
	if _failures.is_empty():
		print("[PASS] All 6 Milestone 7 test groups passed cleanly.")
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
		&"interact", &"use_herb", &"pause", &"restart",
		&"inventory", &"use_heal_vial", &"use_mana_flask", &"toggle_skill",
	]:
		if Input.is_action_pressed(act):
			_release_action(act)


func _tap_action(action: StringName, hold_frames: int = 2) -> void:
	_press_action(action)
	await _step_frames(hold_frames)
	_release_action(action)
	await _step_frames(2)


func _tap_process_action(action: StringName, hold_frames: int = 2) -> void:
	_press_action(action)
	await _step_process_frames(hold_frames)
	_release_action(action)
	await _step_process_frames(2)


func _face_dir(action: StringName) -> void:
	_press_action(action)
	await _step_frames(2)
	_release_action(action)
	await _step_frames(1)


func _backup_and_clear_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		_prior_save_exists = true
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f != null:
			_prior_save_text = f.get_as_text()
			f.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func _restore_or_clean_save() -> void:
	var abs_path := ProjectSettings.globalize_path(SAVE_PATH)
	if _prior_save_exists:
		var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if f != null:
			f.store_string(_prior_save_text)
			f.close()
	elif FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(abs_path)


func _load_dungeon_fresh(room_id: StringName = &"R01") -> Node:
	_release_all_inputs()
	paused = false
	_game_state.call(&"reset_new_game")
	if current_scene == null or current_scene.name != &"DungeonGame":
		change_scene_to_file(DUNGEON_SCENE_PATH)
		await _step_process_frames(6)
		await _step_frames(3)
	var dungeon := current_scene
	if dungeon != null and dungeon.has_method(&"load_room") and StringName(dungeon.call(&"get_current_room_id")) != room_id:
		dungeon.call(&"load_room", room_id, &"")
		await _step_process_frames(4)
		await _step_frames(3)
	return current_scene


func _disable_room_enemies(dungeon: Node) -> void:
	var ysort := dungeon.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities")
	if ysort == null:
		return
	for child in ysort.get_children():
		if child.is_in_group(&"enemies") and is_instance_valid(child):
			child.process_mode = Node.PROCESS_MODE_DISABLED


# ------------------------------------------------------------------------------
# Group 1: TitleScreen Boot, Continue Disabled, Controls Toggle, New Descent -> R01
# ------------------------------------------------------------------------------
func _test_group_1_title_and_new_descent() -> bool:
	print("[M7_TEST] Group 1: TitleScreen boot, Controls toggle, New Descent -> R01...")
	var err := change_scene_to_file(TITLE_SCENE_PATH)
	var ok := _assert(err == OK, "change_scene_to_file(TitleScreen.tscn) returns OK")
	await _step_process_frames(6)
	await _step_frames(2)

	var title := current_scene
	ok = _assert(title != null and title.name == &"TitleScreen", "Current scene is TitleScreen") and ok
	if not ok:
		return false

	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_TITLE", "TitleScreen plays BGM_TITLE")
	_assert(bool(_audio_mgr.call(&"is_bgm_playing")), "AudioManager.is_bgm_playing() == true on TitleScreen")
	_assert(not bool(title.call(&"is_continue_enabled")), "Continue disabled when no save exists")
	_assert(title.call(&"get_selected_option") == &"new_descent", "Initial selected option is new_descent")
	_assert(not bool(title.call(&"is_controls_visible")), "Controls overlay initially hidden")

	# Navigate down -> skips disabled Continue -> lands on Controls
	await _tap_process_action(&"move_down", 2)
	_assert(title.call(&"get_selected_option") == &"controls", "move_down skips disabled Continue to Controls")
	await _tap_process_action(&"interact", 2)
	_assert(bool(title.call(&"is_controls_visible")), "Controls overlay opens on interact")
	await _tap_process_action(&"pause", 2)
	_assert(not bool(title.call(&"is_controls_visible")), "Controls overlay closes on pause")

	# Move up -> new_descent -> activate -> DungeonGame at R01
	await _tap_process_action(&"move_up", 2)
	_assert(title.call(&"get_selected_option") == &"new_descent", "move_up returns selection to new_descent")
	await _tap_process_action(&"interact", 2)
	await _step_process_frames(8)
	await _step_frames(3)

	var dungeon := current_scene
	ok = _assert(dungeon != null and dungeon.name == &"DungeonGame", "New Descent loaded DungeonGame.tscn") and ok
	if not ok:
		return false

	var hero := dungeon.call(&"get_hero") as CharacterBody2D
	_assert(dungeon.call(&"get_current_room_id") == &"R01", "New Descent starts in R01")
	_assert(hero != null and int(hero.get(&"hp")) == 12 and int(hero.get(&"max_hp")) == 12, "R01 arrival HP is 12/12")
	_assert(int(_game_state.get(&"gold")) == 0 and int(_game_state.get(&"keys")) == 0, "R01 arrival Gold=0, Keys=0")
	_assert(bool(_game_state.call(&"has_item", &"WPN_RUSTED_BLADE")), "Starts with WPN_RUSTED_BLADE")
	_assert(bool(_game_state.call(&"has_item", &"ARM_LEATHER_MAIL")), "Starts with ARM_LEATHER_MAIL")
	_assert(not bool(_game_state.call(&"has_item", &"WPN_CRYPT_LANTERN")), "Starts without WPN_CRYPT_LANTERN")

	var slot1 := dungeon.get_node_or_null("HUDLayer/ZoneC_Equipment/Slot_1_Icon") as CanvasItem
	_assert(slot1 != null and not slot1.visible, "HUD Slot_1_Icon hidden in R01 before lantern")
	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_FLOOR1_VESTIBULE", "R01 plays BGM_FLOOR1_VESTIBULE")
	_assert(_audio_mgr.call(&"get_current_amb_id") == &"AMB_WIND_HOLLOW", "R01 plays AMB_WIND_HOLLOW")
	return true


# ------------------------------------------------------------------------------
# Group 2: All 20 Rooms Build, Camera2D Clamping & All 19 Bidirectional Transitions
# ------------------------------------------------------------------------------
func _test_group_2_all_20_rooms_cameras_and_connections() -> void:
	print("[M7_TEST] Group 2: All 20 rooms build, Camera2D clamping & 19 bidirectional connections...")
	var dungeon := current_scene
	var all_ids: Array = DUNGEON_DATA.get_all_room_ids()
	_assert(all_ids.size() == 20, "DungeonData returns all 20 room IDs (%d)" % all_ids.size())

	for rid in all_ids:
		_game_state.call(&"set_flag", &"boss_malakor_defeated", false)
		dungeon.call(&"load_room", rid, &"")
		await _step_process_frames(2)
		await _step_frames(2)
		_disable_room_enemies(dungeon)

		var room_meta: Dictionary = DUNGEON_DATA.get_room(rid)
		var w: int = int(room_meta.get("width", 20))
		var h: int = int(room_meta.get("height", 15))
		var mode: String = str(room_meta.get("camera_mode", "centered"))
		var bounds: Dictionary = dungeon.call(&"get_camera_bounds")
		var cam_pos: Vector2 = bounds.get("position", Vector2.ZERO)

		_assert(dungeon.call(&"get_current_room_id") == rid, "Built room %s cleanly" % String(rid))
		if mode == "centered":
			if h == 14:
				_assert(
					int(bounds.get("limit_left", 999)) == -16 and int(bounds.get("limit_top", 999)) == -24
					and int(bounds.get("limit_right", 0)) == 304 and int(bounds.get("limit_bottom", 0)) == 224,
					"%s (18x14 centered) camera limits [-16,-24,304,224]" % String(rid)
				)
				_assert(is_equal_approx(cam_pos.x, -16.0) and cam_pos.y >= -24.0 and cam_pos.y <= -16.0, "%s cam_pos clamped" % String(rid))
			else:
				var exp_x := -floorf((320.0 - float(w * 16)) * 0.5)
				var exp_y := -24.0 - floorf((216.0 - float(h * 16)) * 0.5)
				_assert(
					absf(cam_pos.x - exp_x) <= 0.5 and absf(cam_pos.y - exp_y) <= 0.5
					and int(bounds.get("limit_right", 0)) == int(exp_x) + 320,
					"%s (%dx%d centered) camera at (%.0f, %.0f)" % [String(rid), w, h, cam_pos.x, cam_pos.y]
				)
		elif mode == "single_screen":
			_assert(
				int(bounds.get("limit_left", -1)) == 0 and int(bounds.get("limit_top", 0)) == -24
				and int(bounds.get("limit_right", 0)) == 320 and int(bounds.get("limit_bottom", 0)) == 240
				and is_equal_approx(cam_pos.x, 0.0) and cam_pos.y >= -24.0 and cam_pos.y <= 0.0,
				"%s (20x15 single_screen) camera clamped" % String(rid)
			)
		else:
			_assert(
				int(bounds.get("limit_left", -1)) == 0 and int(bounds.get("limit_top", 0)) == -24
				and int(bounds.get("limit_right", 0)) == 448 and int(bounds.get("limit_bottom", 0)) == 352
				and cam_pos.x >= 0.0 and cam_pos.x <= 128.0 and cam_pos.y >= -24.0 and cam_pos.y <= 112.0,
				"%s (28x22 scrolling_camera) camera clamped" % String(rid)
			)

	# Verify all 19 bidirectional connections + stairs transition cleanly both ways
	_game_state.call(&"set_flag", &"boss_malakor_defeated", true)
	var conns: Array = DUNGEON_DATA.CONNECTIONS
	_assert(conns.size() == 19, "DungeonData has 19 canonical connections")
	for c in conns:
		var a := StringName(str(c.get("from", "")))
		var b := StringName(str(c.get("to", "")))
		var ok_ab := await _verify_one_way_transition(dungeon, a, b)
		var ok_ba := await _verify_one_way_transition(dungeon, b, a)
		_assert(ok_ab and ok_ba, "Bidirectional transition %s <-> %s succeeded" % [String(a), String(b)])


func _verify_one_way_transition(dungeon: Node, src: StringName, dst: StringName) -> bool:
	dungeon.call(&"load_room", src, &"")
	await _step_process_frames(2)
	await _step_frames(2)
	_disable_room_enemies(dungeon)

	var refs: Dictionary = dungeon.call(&"get_room_refs")
	var target_door: Node = null
	for d in refs.get("doors", []):
		if is_instance_valid(d) and StringName(d.get(&"target_room")) == dst:
			target_door = d
			break
	if target_door == null:
		return false

	if target_door.has_method(&"unlock_silent"):
		target_door.call(&"unlock_silent")
	elif target_door.has_method(&"set_shattered_silent"):
		target_door.call(&"set_shattered_silent")

	# Wait for DungeonController (0.25s) and DoorStairs (0.45s) cooldowns to expire
	await _step_frames(32)

	var hero := dungeon.call(&"get_hero") as CharacterBody2D
	var trig: Node2D = target_door.get_node_or_null("TransitionTrigger") as Node2D
	var dest_pos: Vector2 = trig.global_position if trig != null else (target_door as Node2D).global_position
	hero.global_position = dest_pos
	hero.velocity = Vector2.ZERO
	await _step_frames(5)
	await _step_process_frames(4)
	return StringName(dungeon.call(&"get_current_room_id")) == dst


# ------------------------------------------------------------------------------
# Group 3: Floor 1 (R01-R07)
# ------------------------------------------------------------------------------
func _test_group_3_floor1_progression() -> void:
	print("[M7_TEST] Group 3: Floor 1 (R01-R07) crates, Shard #1-#2, Shrine, R04 Push Puzzle, Heart Vessel, Iron Key...")
	var dungeon := await _load_dungeon_fresh(&"R01")
	var hero := dungeon.call(&"get_hero") as CharacterBody2D

	# R02: Crates, Shard #1, ENM_SKELETON combat
	dungeon.call(&"load_room", &"R02", &"R01")
	await _step_process_frames(3)
	await _step_frames(3)
	var ysort := dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var skeletons: Array[Node] = []
	for child in ysort.get_children():
		if child.is_in_group(&"undead") and String(child.name).begins_with("ENM_SKELETON"):
			skeletons.append(child)
	_assert(skeletons.size() == 2, "R02 spawned 2 ENM_SKELETON enemies in group 'undead'")

	# Freeze skeletons while breaking crates & grabbing Shard #1
	for sk in skeletons:
		sk.process_mode = Node.PROCESS_MODE_DISABLED

	# Smash crate at (2,1) -> (40, 24) from right
	hero.global_position = Vector2(56, 24)
	hero.velocity = Vector2.ZERO
	await _face_dir(&"move_left")
	await _tap_action(&"attack", 2)
	await _step_frames(20)
	var crate_2_1 := ysort.get_node_or_null("PRP_CRATE_2_1")
	_assert(crate_2_1 != null and bool(crate_2_1.get(&"broken")), "R02 PRP_CRATE_2_1 smashed by sword")

	# Pick up Shard #1 at (1,1) -> (24, 24)
	hero.global_position = Vector2(24, 24)
	await _step_frames(4)
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANCIENT_SHARD")) == 1, "R02 Shard #1 collected (count=1)")
	_assert(bool(_game_state.call(&"get_flag", &"pickup_R02_shard_1")), "pickup_R02_shard_1 flag set")

	# Combat vs ENM_SKELETON (6 HP)
	var sk0 := skeletons[0] as CharacterBody2D
	sk0.process_mode = Node.PROCESS_MODE_INHERIT
	for _hit in range(3):
		if is_instance_valid(sk0) and int(sk0.get(&"hp")) > 0:
			sk0.set_physics_process(false)
			hero.set(&"state", 0)
			hero.global_position = sk0.global_position + Vector2(20, 0)
			hero.velocity = Vector2.ZERO
			await _face_dir(&"move_left")
			sk0.set_physics_process(true)
			await _tap_action(&"attack", 2)
			await _step_frames(22)
	await _step_frames(42)
	_assert(not is_instance_valid(sk0) or sk0.is_queued_for_deletion(), "ENM_SKELETON defeated in 3 rusted-blade hits (6 HP)")

	# R03: WPN_CRYPT_LANTERN + PRP_SHRINE_HEAL checkpoint/save/shop
	dungeon.call(&"load_room", &"R03", &"R01")
	await _step_process_frames(3)
	await _step_frames(3)
	hero.global_position = Vector2(104, 102) # near ornate chest (6,5) -> (104,88)
	await _face_dir(&"move_up")
	await _tap_action(&"interact", 2)
	await _step_frames(4)
	_assert(bool(_game_state.call(&"has_item", &"WPN_CRYPT_LANTERN")), "R03 Ornate Chest granted WPN_CRYPT_LANTERN")
	var slot1 := dungeon.get_node_or_null("HUDLayer/ZoneC_Equipment/Slot_1_Icon") as CanvasItem
	_assert(slot1 != null and slot1.visible, "HUD Slot_1_Icon visible after claiming WPN_CRYPT_LANTERN")

	# Interact with R03 Shrine at (6,2) -> (112, 48)
	_game_state.call(&"add_gold", 25)
	hero.global_position = Vector2(112, 68)
	await _face_dir(&"move_up")
	await _tap_action(&"interact", 2)
	await _step_process_frames(3)
	var shrine_menu := dungeon.get_node_or_null("ShrineMenu")
	_assert(shrine_menu != null and shrine_menu.visible, "R03 PRP_SHRINE_HEAL opened ShrineMenu")
	_assert(_game_state.get(&"checkpoint_room") == &"R03", "R03 Shrine set checkpoint_room = R03")
	_assert(bool(_game_state.call(&"has_save_file")), "R03 Shrine wrote user://savegame.json")
	var bought: bool = bool(shrine_menu.call(&"buy_item", &"CON_ANTIDOTE_HERB"))
	_assert(bought and int(_game_state.call(&"get_item_count", &"CON_ANTIDOTE_HERB")) == 1, "Shrine Basin purchase granted CON_ANTIDOTE_HERB")
	_assert(int(_game_state.get(&"gold")) == 10, "Shrine Basin deducted 15G (25 -> 10)")
	shrine_menu.call(&"close_shrine")
	await _step_process_frames(2)

	# R04: Push-block sliding, lever reset, dual-plate gate unlock
	dungeon.call(&"load_room", &"R04", &"R02")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var refs_r04: Dictionary = dungeon.call(&"get_room_refs")
	var gate_r04: Node = refs_r04["puzzle_gates"][0]
	var blk_l: Node2D = ysort.get_node("PRP_PUSH_BLOCK_6_7") as Node2D
	var blk_r: Node2D = ysort.get_node("PRP_PUSH_BLOCK_13_7") as Node2D
	_assert(not bool(gate_r04.get(&"is_open")), "R04 DOR_PUZZLE_GATE initially locked")

	# Test steady 0.20s push via PlayerHero walking left into blk_l (6,7 -> 5,7)
	hero.global_position = blk_l.global_position + Vector2(16, 0)
	hero.velocity = Vector2.ZERO
	_press_action(&"move_left")
	await _step_frames(32)
	_release_action(&"move_left")
	await _step_frames(18)
	_assert(absf(blk_l.position.x - (5.0 * 16.0 + 8.0)) <= 1.0, "PlayerHero pushed PRP_PUSH_BLOCK left to (5,7)")

	# Pull reset lever at (3,11) -> (56, 184)
	hero.global_position = Vector2(56, 184)
	await _tap_action(&"interact", 2)
	await _step_frames(4)
	_assert(absf(blk_l.position.x - (6.0 * 16.0 + 8.0)) <= 1.0, "R04 Reset Lever returned block to (6,7)")

	# Slide blocks onto pressure plates at (5,2) and (14,2)
	blk_l.call(&"try_push", Vector2.LEFT)
	await _step_frames(18)
	for _s in range(5):
		blk_l.call(&"try_push", Vector2.UP)
		await _step_frames(18)
	blk_r.call(&"try_push", Vector2.RIGHT)
	await _step_frames(18)
	for _s in range(5):
		blk_r.call(&"try_push", Vector2.UP)
		await _step_frames(18)
	await _step_frames(4)
	_assert(bool(_game_state.call(&"get_flag", &"puzzle_PZL_R04_BONE_GATE")), "PZL_R04_BONE_GATE solved")
	_assert(bool(gate_r04.get(&"is_open")), "R04 DOR_PUZZLE_GATE unlocked after both plates pressed")

	# R05: TRP_FLOOR_SPIKES + Shard #2
	dungeon.call(&"load_room", &"R05", &"R04")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	var refs_r05: Dictionary = dungeon.call(&"get_room_refs")
	_assert(bool(refs_r05["puzzle_gates"][0].get(&"is_open")), "R05 South DOR_PUZZLE_GATE reflects solved PZL_R04_BONE_GATE")

	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var spike: Node = ysort.get_node_or_null("TRP_FLOOR_SPIKES")
	for child in ysort.get_children():
		if String(child.name).begins_with("TRP_FLOOR_SPIKES"):
			spike = child
			break
	_assert(spike != null, "R05 has TRP_FLOOR_SPIKES")
	if spike != null:
		spike.set(&"_cycle_time", 2.05) # enter active window cleanly
		hero.set(&"hurt_grace_timer", 0.0)
		hero.set(&"invuln_timer", 0.0)
		var hp_before_spike: int = int(hero.get(&"hp"))
		hero.global_position = (spike as Node2D).global_position
		await _step_frames(6)
		_assert(int(hero.get(&"hp")) == hp_before_spike - 2, "R05 TRP_FLOOR_SPIKES dealt 2 HP damage")

	# Open R05 chest (16,11) -> Shard #2
	var chest_r05 := ysort.get_node_or_null("PRP_CHEST_WOOD_16_11")
	if chest_r05 != null:
		chest_r05.call(&"interact", hero)
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANCIENT_SHARD")) == 2, "R05 chest granted Shard #2 (count=2)")

	# R06: KEY_IRON_CRYPT + REL_HEART_VESSEL (16 HP)
	dungeon.call(&"load_room", &"R06", &"R05")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_CHEST_ORNATE_6_2").call(&"interact", hero)
	ysort.get_node("PRP_CHEST_ORNATE_9_2").call(&"interact", hero)
	await _step_frames(3)
	_assert(bool(_game_state.call(&"has_item", &"KEY_IRON_CRYPT")) and int(_game_state.get(&"keys")) == 1, "R06 granted KEY_IRON_CRYPT (keys=1)")
	_assert(bool(_game_state.call(&"has_item", &"REL_HEART_VESSEL")), "R06 granted REL_HEART_VESSEL")
	_assert(int(hero.get(&"max_hp")) == 16 and int(hero.get(&"hp")) == 16, "REL_HEART_VESSEL raised hero HP to 16/16")

	# R05 -> unlock DOR_IRON_LOCKED -> R07 -> STAIRS -> R08
	dungeon.call(&"load_room", &"R05", &"R06")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var iron_door := ysort.get_node("DOR_IRON_LOCKED_N_R07")
	iron_door.call(&"interact", hero)
	await _step_frames(3)
	_assert(bool(iron_door.get(&"is_open")) and bool(_game_state.call(&"get_flag", &"door_iron_R05_R07")), "DOR_IRON_LOCKED unlocked")
	_assert(int(_game_state.get(&"keys")) == 0, "KEY_IRON_CRYPT consumed on unlock")

	dungeon.call(&"load_room", &"R07", &"R05")
	await _step_process_frames(3)
	await _step_frames(32)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var stairs_r07 := ysort.get_node("STAIRS_DOWN_R08") as Node2D
	hero.global_position = stairs_r07.global_position
	await _step_frames(5)
	await _step_process_frames(4)
	_assert(dungeon.call(&"get_current_room_id") == &"R08", "R07 STAIRS_DOWN transitioned to R08")


# ------------------------------------------------------------------------------
# Group 4: Floor 2 (R08-R14)
# ------------------------------------------------------------------------------
func _test_group_4_floor2_progression() -> void:
	print("[M7_TEST] Group 4: Floor 2 (R08-R14) autosave, R09->R13, R10 Braziers, R11 Gargoyle, R12 Warden Knight...")
	var dungeon := current_scene
	var hero := dungeon.call(&"get_hero") as CharacterBody2D

	# R08: Floor 2 autosave + slimes + BGM_FLOOR2_RELIQUARY
	_assert(_game_state.get(&"checkpoint_room") == &"R08", "Entering R08 set Floor 2 autosave checkpoint_room=R08")
	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_FLOOR2_RELIQUARY", "Floor 2 plays BGM_FLOOR2_RELIQUARY")
	_assert(_audio_mgr.call(&"get_current_amb_id") == &"AMB_CRYPT_DRIP", "Floor 2 plays AMB_CRYPT_DRIP")

	# R09: Bridge + Shard #3 + Secret Wall -> R13 (Buckler, Shadow Cloak, Shard #4)
	dungeon.call(&"load_room", &"R09", &"R08")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	var ysort := dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_LEVER_SWITCH_9_8").call(&"interact", hero)
	await _step_frames(3)
	_assert(bool(_game_state.call(&"get_flag", &"R09_bridge_extended")), "R09 bridge extended")
	ysort.get_node("PRP_CHEST_WOOD_3_11").call(&"interact", hero)
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANCIENT_SHARD")) == 3, "R09 chest granted Shard #3 (count=3)")

	var secret_r09 := ysort.get_node("DOR_SECRET_WALL_N_R13")
	secret_r09.call(&"shatter")
	await _step_frames(3)
	_assert(bool(_game_state.call(&"get_flag", &"R09_secret_wall_open")), "R09 secret wall shattered")

	dungeon.call(&"load_room", &"R13", &"R09")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_CHEST_ORNATE_4_2").call(&"interact", hero)
	ysort.get_node("PRP_CHEST_ORNATE_9_2").call(&"interact", hero)
	ysort.get_node("PRP_CHEST_WOOD_6_4").call(&"interact", hero)
	_assert(bool(_game_state.call(&"has_item", &"REL_SHADOW_CLOAK")), "R13 granted REL_SHADOW_CLOAK")
	_assert(bool(_game_state.call(&"has_item", &"SHD_IRON_BUCKLER")), "R13 granted SHD_IRON_BUCKLER")
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANCIENT_SHARD")) == 4, "R13 granted Shard #4 (count=4)")

	# R10: 4-brazier clockwise puzzle + wrong-order snuff reset
	dungeon.call(&"load_room", &"R10", &"R08")
	await _step_process_frames(3)
	await _step_frames(3)
	var refs_r10: Dictionary = dungeon.call(&"get_room_refs")
	var braziers: Array = refs_r10["braziers"]
	# Ignite order 1 then wrong order 3 -> should snuff all
	var b_by_ord: Dictionary = {}
	for b in braziers:
		b_by_ord[int(b.get(&"order"))] = b
	b_by_ord[1].call(&"ignite")
	_assert(bool(b_by_ord[1].get(&"lit")), "Brazier 1 ignited")
	b_by_ord[3].call(&"ignite")
	_assert(not bool(b_by_ord[1].get(&"lit")) and not bool(b_by_ord[3].get(&"lit")), "Wrong brazier order snuffed all braziers")
	# Ignite clockwise 1 -> 2 -> 3 -> 4
	for o in [1, 2, 3, 4]:
		b_by_ord[o].call(&"ignite")
	_assert(bool(_game_state.call(&"get_flag", &"puzzle_PZL_R10_FOUR_BRAZIERS")), "PZL_R10_FOUR_BRAZIERS solved clockwise")
	_assert(refs_r10["puzzle_gates"].size() == 2 and bool(refs_r10["puzzle_gates"][0].get(&"is_open")) and bool(refs_r10["puzzle_gates"][1].get(&"is_open")), "Both R10 puzzle gates unlocked")

	# R11: Gargoyle ambush + wall-hit stun + WPN_RUNED_LONGSWORD (4 dmg / 7 spin vs undead)
	dungeon.call(&"load_room", &"R11", &"R10")
	await _step_process_frames(3)
	await _step_frames(3)
	var refs_r11: Dictionary = dungeon.call(&"get_room_refs")
	var garg: CharacterBody2D = refs_r11["gargoyles"][0] as CharacterBody2D
	var garg2: CharacterBody2D = refs_r11["gargoyles"][1] as CharacterBody2D
	garg2.process_mode = Node.PROCESS_MODE_DISABLED
	_assert(bool(garg.call(&"is_dormant")), "R11 ENM_GARGOYLE starts dormant")
	_assert(not bool(garg.call(&"take_damage", 5, Vector2.ZERO, &"physical")), "Dormant ENM_GARGOYLE is invulnerable")

	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_CHEST_ORNATE_5_2").call(&"interact", hero)
	await _step_frames(3)
	_assert(bool(_game_state.call(&"has_item", &"WPN_RUNED_LONGSWORD")), "R11 granted WPN_RUNED_LONGSWORD")
	_assert(not bool(garg.call(&"is_dormant")), "Interacting with R11 chest woke ENM_GARGOYLE ambush")

	# Wait for WAKE (0.60s) to finish so _hitbox.monitoring becomes true, then swoop into west wall -> STUN
	await _step_frames(40)
	garg.set(&"state", 4) # State.SWOOP
	garg.set(&"_state_timer", 0.55)
	garg.set(&"_swoop_dir", Vector2.LEFT)
	garg.global_position = Vector2(26, 64)
	await _step_frames(15)
	_assert(int(garg.get(&"state")) == 5, "ENM_GARGOYLE wall collision entered STUN state")
	garg.process_mode = Node.PROCESS_MODE_DISABLED

	# Verify WPN_RUNED_LONGSWORD 4 dmg normal + 7 dmg spin vs undead
	var test_skel_script := preload("res://scripts/enemies/enemy_skeleton.gd")
	var dummy_skel: CharacterBody2D = test_skel_script.new()
	dummy_skel.set_elite(true) # 8 HP
	hero.global_position = Vector2(128, 128)
	hero.velocity = Vector2.ZERO
	hero.set(&"state", 0)
	hero.set(&"hurt_grace_timer", 0.0)
	dummy_skel.position = hero.position + Vector2(18, 0)
	ysort.add_child(dummy_skel)
	dummy_skel.set_physics_process(false)
	await _step_frames(2)
	await _face_dir(&"move_right")
	await _tap_action(&"attack", 2)
	await _step_frames(18)
	_assert(int(dummy_skel.get(&"hp")) == 4, "WPN_RUNED_LONGSWORD normal slash dealt 4 dmg (8 -> %d)" % int(dummy_skel.get(&"hp")))
	# Charged spin (+1 vs undead -> 7 dmg): keep alive during initial slash then reset HP to 8 during CHARGE_HOLD
	dummy_skel.set(&"hp", 12)
	dummy_skel.set(&"max_hp", 12)
	_press_action(&"attack")
	await _step_frames(24)
	dummy_skel.set(&"hp", 8)
	dummy_skel.set(&"max_hp", 8)
	await _step_frames(12)
	_release_action(&"attack")
	await _step_frames(14)
	_assert(int(dummy_skel.get(&"hp")) == 1, "WPN_RUNED_LONGSWORD spin dealt 7 dmg vs undead (8 -> %d)" % int(dummy_skel.get(&"hp")))
	if is_instance_valid(dummy_skel):
		dummy_skel.queue_free()

	# R12: ENM_WARDEN_KNIGHT frontal clang, fire stagger kill, softlock recovery, R14 -> R15
	dungeon.call(&"load_room", &"R12", &"R10")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var warden: CharacterBody2D = ysort.get_node("ENM_WARDEN_KNIGHT") as CharacterBody2D
	_assert(warden != null and int(warden.get(&"hp")) == 24, "R12 spawned ENM_WARDEN_KNIGHT (24 HP)")
	warden.set(&"_facing_dir", Vector2.LEFT)
	var blocked_front: bool = bool(warden.call(&"take_damage", 4, warden.global_position + Vector2(-16, 0), &"physical"))
	_assert(not blocked_front and int(warden.get(&"hp")) == 24, "ENM_WARDEN_KNIGHT blocked frontal physical hit")

	var fire_hit: bool = bool(warden.call(&"take_damage", 2, warden.global_position + Vector2(-16, 0), &"fire"))
	_assert(fire_hit and int(warden.get(&"hp")) == 22 and int(warden.get(&"state")) == 8, "Fire bypassed shield and triggered FIRE_STAGGER")
	warden.call(&"take_damage", 22, warden.global_position + Vector2(16, 0), &"physical")
	await _step_frames(4)
	_assert(bool(_game_state.call(&"get_flag", &"R12_warden_defeated")), "Defeating Warden Knight set R12_warden_defeated")

	# Verify softlock recovery: leave R12 before picking up KEY_SILVER_RELIQUARY and re-enter
	dungeon.call(&"load_room", &"R10", &"R12")
	await _step_process_frames(3)
	await _step_frames(2)
	dungeon.call(&"load_room", &"R12", &"R10")
	await _step_process_frames(3)
	await _step_frames(2)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var key_recovery := ysort.get_node_or_null("Pickup_KEY_SILVER_RELIQUARY") as Node2D
	_assert(key_recovery != null, "Re-entering R12 recovered uncollected KEY_SILVER_RELIQUARY")
	if key_recovery != null:
		hero.global_position = key_recovery.global_position
		await _step_frames(4)
	_assert(bool(_game_state.call(&"has_item", &"KEY_SILVER_RELIQUARY")), "Collected KEY_SILVER_RELIQUARY")

	ysort.get_node("DOR_SILVER_LOCKED_S_R14").call(&"interact", hero)
	_assert(bool(_game_state.call(&"get_flag", &"door_silver_R12_R14")), "DOR_SILVER_LOCKED unlocked")
	dungeon.call(&"load_room", &"R14", &"R12")
	await _step_process_frames(3)
	await _step_frames(32)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	hero.global_position = (ysort.get_node("STAIRS_DOWN_R15") as Node2D).global_position
	await _step_frames(5)
	await _step_process_frames(4)
	_assert(dungeon.call(&"get_current_room_id") == &"R15", "Descended R14 -> R15")


# ------------------------------------------------------------------------------
# Group 5: Floor 3 (R15-R20) & BOSS_FORGOTTEN_KING Phases 1-3 + Victory Appraisal
# ------------------------------------------------------------------------------
func _test_group_5_floor3_and_boss() -> void:
	print("[M7_TEST] Group 5: Floor 3 (R15-R20), Ember Ring, Warden Plate, Boss Phases 1-3 & Victory Appraisal...")
	var dungeon := current_scene
	var hero := dungeon.call(&"get_hero") as CharacterBody2D

	# R15: Autosave, Wraith chasm float, 2x Fire, Dark Bolt, valid tile teleport
	_assert(_game_state.get(&"checkpoint_room") == &"R15", "Entering R15 set Floor 3 autosave checkpoint_room=R15")
	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_FLOOR3_SANCTUM", "Floor 3 plays BGM_FLOOR3_SANCTUM")
	_assert(_audio_mgr.call(&"get_current_amb_id") == &"AMB_SANCTUM_HUM", "Floor 3 plays AMB_SANCTUM_HUM")

	var ysort := dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var wraiths: Array[Node] = []
	for child in ysort.get_children():
		if String(child.name).begins_with("ENM_WRAITH"):
			wraiths.append(child)
	_assert(wraiths.size() == 2, "R15 spawned 2 ENM_WRAITH enemies")
	var wr0 := wraiths[0] as CharacterBody2D
	_assert(wr0.collision_mask == 0, "ENM_WRAITH collision_mask == 0 (floats over chasms)")
	wr0.call(&"take_damage", 2, hero.global_position, &"fire")
	_assert(int(wr0.get(&"hp")) == 6, "ENM_WRAITH took 2x Fire damage (10 -> 6)")
	wr0.call(&"take_damage", 1, hero.global_position, &"physical")
	wr0.call(&"take_damage", 1, hero.global_position, &"physical")
	_assert(int(wr0.get(&"state")) == 5, "2 melee hits triggered ENM_WRAITH teleport state")
	var tp_target: Vector2 = wr0.get(&"_teleport_target")
	var tp_tile := Vector2i(int(floorf(tp_target.x / 16.0)), int(floorf(tp_target.y / 16.0)))
	var r15_grid: Array = DUNGEON_DATA.get_room_grid(&"R15")
	_assert(String(r15_grid[tp_tile.y])[tp_tile.x] == ".", "ENM_WRAITH teleport target is a valid walkable '.' tile")
	wraiths[1].process_mode = Node.PROCESS_MODE_DISABLED

	# R16: 3-lever sequence + wrong-order reset + KEY_SANCTUM_SEAL
	dungeon.call(&"load_room", &"R16", &"R15")
	await _step_process_frames(3)
	await _step_frames(3)
	var refs_r16: Dictionary = dungeon.call(&"get_room_refs")
	var lev_by_ord: Dictionary = {}
	for l in refs_r16["levers"]:
		lev_by_ord[int(l.get(&"order"))] = l
	lev_by_ord[2].call(&"interact", hero)
	_assert(not bool(lev_by_ord[2].get(&"pulled")), "R16 wrong-order lever reset levers")
	for o in [1, 2, 3]:
		lev_by_ord[o].call(&"interact", hero)
	_assert(bool(_game_state.call(&"get_flag", &"puzzle_PZL_R16_THREE_SEALS")), "PZL_R16_THREE_SEALS solved")
	var seal_chest: Node = refs_r16["ornate_chests"][0]
	seal_chest.call(&"interact", hero)
	_assert(bool(_game_state.call(&"has_item", &"KEY_SANCTUM_SEAL")), "R16 unlocked chest granted KEY_SANCTUM_SEAL")

	# R17: Poison Vent + Shadow Cloak dodge pass-through + Warden Plate + Ember Ring
	dungeon.call(&"load_room", &"R17", &"R15")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_CHEST_ORNATE_6_2").call(&"interact", hero)
	ysort.get_node("PRP_CHEST_ORNATE_13_2").call(&"interact", hero)
	_assert(bool(_game_state.call(&"has_item", &"ARM_WARDEN_PLATE")), "R17 granted ARM_WARDEN_PLATE")
	_assert(bool(_game_state.call(&"has_item", &"REL_EMBER_RING")), "R17 granted REL_EMBER_RING")

	# Verify ARM_WARDEN_PLATE -1 dmg (2 -> 1) and 1 toxin tick
	hero.set(&"hurt_grace_timer", 0.0)
	hero.set(&"invuln_timer", 0.0)
	var hp_pre_plate: int = int(hero.get(&"hp"))
	hero.call(&"take_damage", 2, hero.global_position + Vector2(16, 0), true, null)
	_assert(int(hero.get(&"hp")) == hp_pre_plate - 1, "ARM_WARDEN_PLATE mitigated 2 dmg -> 1 HP")
	_assert(int(hero.get(&"_toxin_ticks_remaining")) == 1, "ARM_WARDEN_PLATE capped Toxin to 1 tick")
	hero.set(&"toxin_active", false)
	hero.set(&"_toxin_ticks_remaining", 0)

	# Verify TRP_POISON_VENT skipped during REL_SHADOW_CLOAK DODGE_ROLL
	var vent: Node2D = null
	for child in ysort.get_children():
		if String(child.name).begins_with("TRP_POISON_VENT"):
			vent = child as Node2D
			break
	_assert(vent != null, "R17 has TRP_POISON_VENT")
	if vent != null:
		hero.set(&"state", 0)
		hero.set(&"hurt_grace_timer", 0.0)
		hero.set(&"invuln_timer", 0.0)
		hero.set(&"stamina", 100.0)
		hero.global_position = vent.global_position
		_press_action(&"dodge")
		await _step_frames(2)
		_release_action(&"dodge")
		var hp_dodge_vent: int = int(hero.get(&"hp"))
		var vent_hit: bool = bool(hero.call(&"take_damage", 1, vent.global_position, true, vent))
		_assert(not vent_hit and int(hero.get(&"hp")) == hp_dodge_vent, "REL_SHADOW_CLOAK dodge roll bypassed TRP_POISON_VENT")
		await _step_frames(20)

	# Verify REL_EMBER_RING toggle (KEY_Q), 20 MP piercing 5 Fire dmg Ember Bolt + 10 MP Flare discount
	_game_state.call(&"restore_full_stats")
	await _step_frames(2)
	await _tap_action(&"toggle_skill", 2)
	_assert(_game_state.get(&"active_slot1_skill") == &"REL_EMBER_RING", "KEY_Q toggled slot1 skill to REL_EMBER_RING")
	var mp_before_bolt: int = int(hero.get(&"mp"))
	await _tap_action(&"lantern_flare", 2)
	await _step_frames(4)
	_assert(int(hero.get(&"mp")) == mp_before_bolt - 20, "Ember Bolt spent 20 MP")
	var found_ember_proj := false
	for child in ysort.get_children():
		if child is Area2D and "is_player_projectile" in child and bool(child.get(&"is_player_projectile")) and bool(child.get(&"is_piercing")):
			if int(child.get(&"damage")) == 5 and child.get(&"damage_type") == &"fire":
				found_ember_proj = true
	_assert(found_ember_proj, "Ember Bolt spawned piercing 5 Fire dmg player projectile")
	await _step_frames(16)
	await _tap_action(&"toggle_skill", 2)
	_assert(_game_state.get(&"active_slot1_skill") == &"WPN_CRYPT_LANTERN", "KEY_Q toggled slot1 back to WPN_CRYPT_LANTERN")
	var mp_before_disc: int = int(hero.get(&"mp"))
	await _tap_action(&"lantern_flare", 2)
	await _step_frames(4)
	_assert(int(hero.get(&"mp")) == mp_before_disc - 10, "REL_EMBER_RING lowered Lantern Flare cost to 10 MP")

	# R15 -> unlock DOR_SEAL_GATE -> R18 -> R19 (Elite Skeletons 8 HP + Shard #5) -> R18 Tempering
	dungeon.call(&"load_room", &"R15", &"R17")
	await _step_process_frames(3)
	await _step_frames(3)
	_disable_room_enemies(dungeon)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("DOR_SEAL_GATE_N_R18").call(&"interact", hero)
	_assert(bool(_game_state.call(&"get_flag", &"door_seal_R15_R18")), "DOR_SEAL_GATE unlocked")

	dungeon.call(&"load_room", &"R18", &"R15")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("DOR_SECRET_WALL_E_R19").call(&"shatter")
	_assert(bool(_game_state.call(&"get_flag", &"R18_secret_wall_open")), "R18 secret wall shattered")

	dungeon.call(&"load_room", &"R19", &"R18")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var elite_sk := ysort.get_node_or_null("ENM_SKELETON_4_4")
	_assert(elite_sk != null and bool(elite_sk.get(&"is_elite")) and int(elite_sk.get(&"max_hp")) == 8, "R19 spawned Elite 8 HP Skeleton")
	ysort.get_node("PRP_CHEST_ORNATE_8_2").call(&"interact", hero)
	_assert(int(_game_state.call(&"get_item_count", &"CON_ANCIENT_SHARD")) == 5, "R19 granted Shard #5 (count=5)")

	dungeon.call(&"load_room", &"R18", &"R19")
	await _step_process_frames(3)
	await _step_frames(3)
	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	ysort.get_node("PRP_CHEST_ORNATE_8_2").call(&"interact", hero)
	_assert(bool(_game_state.call(&"has_item", &"KEY_BOSS_CROWN")), "R18 granted KEY_BOSS_CROWN")

	# R18 Shrine 3-Shard Tempering (+1 Sword DMG)
	ysort.get_node("PRP_SHRINE_HEAL_R18").call(&"interact", hero)
	await _step_process_frames(2)
	var shrine_menu := dungeon.get_node("ShrineMenu")
	_assert(bool(shrine_menu.call(&"temper", &"sword")), "R18 Shrine tempered +1 Sword DMG (spent 3 shards)")
	_assert(int(_game_state.get(&"bonus_sword_damage")) == 1 and int(_game_state.call(&"get_total_shards_found")) == 5, "Shard Tempering preserves total_shards_found=5")
	shrine_menu.call(&"close_shrine")
	await _step_process_frames(2)

	ysort.get_node("DOR_BOSS_GATE_N_R20").call(&"interact", hero)
	_assert(bool(_game_state.call(&"get_flag", &"door_boss_R18_R20")), "DOR_BOSS_GATE unlocked")

	# R20: Boss Gate lock behind hero, Boss Phases 1-3, Crown Slam Shield 50%, Victory Altar -> VictoryScreen
	dungeon.call(&"load_room", &"R20", &"R18")
	await _step_process_frames(4)
	await _step_frames(3)
	var refs_r20: Dictionary = dungeon.call(&"get_room_refs")
	var boss: CharacterBody2D = refs_r20["boss"] as CharacterBody2D
	var boss_gate: Node = refs_r20["boss_gate"]
	var altar: Node = refs_r20["ascension_altar"]
	var hud := dungeon.get_node("HUDLayer")

	_assert(boss != null and int(boss.get(&"hp")) == 60 and int(boss.get(&"phase")) == 1, "R20 spawned BOSS_FORGOTTEN_KING (60 HP, Phase 1)")
	_assert(bool(boss_gate.get(&"is_boss_locked")), "DOR_BOSS_GATE locked behind hero during boss fight")
	_assert(bool(hud.call(&"is_boss_bar_visible")), "UI_BOSS_BAR visible in R20")
	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_BOSS_KING", "R20 plays BGM_BOSS_KING")

	# Altar before boss defeated must NOT trigger victory
	altar.call(&"interact", hero)
	_assert(current_scene.name == &"DungeonGame", "Ascension Altar blocked while King Malakor lives")

	# Test Buckler blocking Crown Slam (4 dmg -> 50% = 2 -> Warden Plate -1 = 1 HP)
	boss.process_mode = Node.PROCESS_MODE_DISABLED
	hero.global_position = boss.global_position + Vector2(0, 24)
	await _face_dir(&"move_up")
	_press_action(&"guard")
	await _step_frames(15) # past 0.18s parry window
	hero.set(&"hurt_grace_timer", 0.0)
	var hp_pre_slam: int = int(hero.get(&"hp"))
	hero.call(&"take_damage", 4, boss.global_position, false, boss, true)
	_release_action(&"guard")
	_assert(int(hero.get(&"hp")) == hp_pre_slam - 1, "SHD_IRON_BUCKLER halved 4 dmg Boss Slam to 2 -> Warden Plate 1 HP")

	# Trigger Phase 2 (<= 40 HP) -> Roar, 4 braziers lit, 2 Skeletons summoned
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.call(&"take_damage", 22, hero.global_position, &"physical") # 60 -> 38
	await _step_frames(4)
	_assert(int(boss.get(&"phase")) == 2 and int(boss.get(&"state")) == 2, "Boss entered Phase 2 PHASE_ROAR at 38 HP")
	var lit_cnt := 0
	for b in refs_r20["braziers"]:
		if bool(b.get(&"lit")):
			lit_cnt += 1
	_assert(lit_cnt == 4, "Phase 2 Roar ignited all 4 R20 braziers (%d/4)" % lit_cnt)

	ysort = dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var summoned_cnt := 0
	for child in ysort.get_children():
		if String(child.name).begins_with("ENM_SKELETON_SUMMON"):
			summoned_cnt += 1
	_assert(summoned_cnt == 2, "Phase 2 Roar summoned 2 ENM_SKELETONs (%d)" % summoned_cnt)

	# Skip roar invuln and trigger Phase 3 (<= 20 HP)
	boss.set(&"state", 1) # CHASE
	boss.call(&"take_damage", 20, hero.global_position, &"physical") # 38 -> 18
	await _step_frames(3)
	_assert(int(boss.get(&"phase")) == 3, "Boss entered Phase 3 at 18 HP")

	# Verify Phase 3 Exhaustion after 3 cycles
	boss.set(&"_p3_cycle_count", 2)
	boss.call(&"_finish_p3_cycle_or_recover", 0.45)
	_assert(int(boss.get(&"state")) == 14, "Boss entered EXHAUSTED kneel on 3rd Phase 3 cycle")

	# Kill Boss -> skeletons crumble, gate unlocks, boss bar hides, altar illuminates
	boss.call(&"take_damage", 20, hero.global_position, &"physical")
	await _step_frames(6)
	_assert(bool(_game_state.call(&"get_flag", &"boss_malakor_defeated")), "boss_malakor_defeated flag set")
	_assert(bool(boss_gate.get(&"is_open")) and not bool(boss_gate.get(&"is_boss_locked")), "DOR_BOSS_GATE unlocked on boss defeat")
	_assert(not bool(hud.call(&"is_boss_bar_visible")), "UI_BOSS_BAR hidden on boss defeat")
	_assert(_audio_mgr.call(&"get_current_bgm_id") == &"BGM_FLOOR3_SANCTUM", "BGM switched back to BGM_FLOOR3_SANCTUM after boss defeat")
	_assert(altar.get_node_or_null("AltarGlow") != null, "Ascension Altar illuminated on boss defeat")

	# Visit all 20 rooms? Verify Rank S/A/B calculation + VictoryScreen
	for rid in DUNGEON_DATA.get_all_room_ids():
		_game_state.call(&"mark_room_visited", rid)
	_game_state.set(&"death_count", 0)
	_assert(_game_state.call(&"compute_appraisal_rank") == "S", "compute_appraisal_rank() == 'S' with 20 rooms, 5 shards, 0 deaths")

	altar.call(&"interact", hero)
	await _step_process_frames(6)
	await _step_frames(2)
	var victory := current_scene
	_assert(victory != null and victory.name == &"VictoryScreen", "Ascension Altar transitioned to VictoryScreen.tscn")
	if victory != null:
		var app: Dictionary = victory.call(&"get_appraisal_data")
		_assert(str(app.get("rank", "")) == "S" and int(app.get("rooms_visited", 0)) == 20 and int(app.get("shards_found", 0)) == 5, "VictoryScreen Appraisal displays Rank S, 20/20 rooms, 5/5 shards")

	# Also verify Rank A and Rank B thresholds on GameState
	_game_state.set(&"death_count", 3)
	_assert(_game_state.call(&"compute_appraisal_rank") == "A", "compute_appraisal_rank() == 'A' when death_count > 2 with secret room + >=3 shards")
	var vr := _game_state.get(&"visited_rooms") as Array[StringName]
	vr.clear()
	vr.append(&"R01")
	vr.append(&"R20")
	_assert(_game_state.call(&"compute_appraisal_rank") == "B", "compute_appraisal_rank() == 'B' without secret rooms")


# ------------------------------------------------------------------------------
# Group 6: Pause/Inventory/Minimap, Lore Wrap, Game Over Respawn, Save/Load Roundtrip
# ------------------------------------------------------------------------------
func _test_group_6_ui_saveload_and_gameover() -> void:
	print("[M7_TEST] Group 6: Pause/Minimap fog, Lore wrap, Game Over respawn, Save/Load Continue roundtrip...")
	var dungeon := await _load_dungeon_fresh(&"R01")
	var hero := dungeon.call(&"get_hero") as CharacterBody2D

	# Lore Tablet wrap check on R01 tablet
	var ysort := dungeon.get_node("WorldRoot/ActiveRoom/YSortEntities")
	var tablet := ysort.get_node("PRP_LORE_TABLET_R01")
	tablet.call(&"interact", hero)
	await _step_process_frames(3)
	var lore_popup := dungeon.get_node("LorePopup")
	_assert(lore_popup.visible and paused, "LorePopup opened and paused SceneTree")
	var lines: PackedStringArray = lore_popup.call(&"get_wrapped_lines")
	var all_fit := lines.size() >= 2
	for ln in lines:
		if ln.length() > 28:
			all_fit = false
	_assert(all_fit, "LorePopup wrapped text into %d lines <= 28 chars each" % lines.size())
	lore_popup.call(&"close_popup")
	await _step_process_frames(2)
	_assert(not lore_popup.visible and not paused, "LorePopup closed and unpaused SceneTree")

	# Pause/Inventory/Minimap secret-room fog gating (R08 Floor 2 without visiting R13)
	dungeon.call(&"load_room", &"R08", &"R07")
	await _step_process_frames(3)
	await _step_frames(2)
	_disable_room_enemies(dungeon)
	await _tap_process_action(&"pause", 2)
	var pause_menu := dungeon.get_node("PauseMenu")
	_assert(pause_menu.visible and paused, "PauseMenu opened and paused SceneTree")
	_assert(bool(_audio_mgr.call(&"is_ducked")), "AudioManager ducked during PauseMenu")
	_assert(not bool(pause_menu.call(&"is_minimap_room_visible", &"R13")), "Secret room R13 hidden on minimap before discovery")
	_game_state.call(&"mark_room_visited", &"R13")
	pause_menu.call(&"refresh")
	_assert(bool(pause_menu.call(&"is_minimap_room_visible", &"R13")), "Secret room R13 visible on minimap once visited")
	await _tap_process_action(&"pause", 2)
	_assert(not pause_menu.visible and not paused and not bool(_audio_mgr.call(&"is_ducked")), "PauseMenu closed cleanly and unducked")

	# Game Over respawn preserving keys/gear/puzzle flags
	_game_state.call(&"grant_item", &"KEY_IRON_CRYPT", 1)
	_game_state.call(&"set_flag", &"puzzle_PZL_R04_BONE_GATE", true)
	_game_state.set(&"checkpoint_room", &"R03")
	_game_state.call(&"save_checkpoint", &"R03")
	hero.set(&"hurt_grace_timer", 0.0)
	hero.set(&"invuln_timer", 0.0)
	hero.call(&"take_damage", 99, hero.global_position + Vector2(16, 0), false)
	await _step_frames(46) # > 0.65s DEATH_RESPAWN_DELAY
	await _step_process_frames(3)
	var go_overlay := dungeon.get_node("GameOverOverlay")
	_assert(go_overlay.visible and paused, "GameOverOverlay shown on hero death")
	_assert(int(_game_state.get(&"death_count")) == 1, "death_count incremented to 1")
	go_overlay.call(&"trigger_respawn")
	await _step_process_frames(4)
	await _step_frames(3)
	_assert(dungeon.call(&"get_current_room_id") == &"R03", "Game Over respawn returned hero to checkpoint_room R03")
	_assert(int(hero.get(&"hp")) == int(hero.get(&"max_hp")), "Game Over respawn restored full HP")
	_assert(bool(_game_state.call(&"has_item", &"KEY_IRON_CRYPT")) and bool(_game_state.call(&"get_flag", &"puzzle_PZL_R04_BONE_GATE")), "Game Over respawn preserved keys and puzzle flags")

	# Save/Load roundtrip via TitleScreen Continue
	_game_state.call(&"add_gold", 42)
	_game_state.call(&"save_checkpoint", &"R03")
	change_scene_to_file(TITLE_SCENE_PATH)
	await _step_process_frames(6)
	await _step_frames(2)
	var title := current_scene
	_assert(title != null and title.name == &"TitleScreen", "Returned to TitleScreen for Continue roundtrip")
	_assert(bool(title.call(&"is_continue_enabled")), "TitleScreen Continue enabled when savegame.json exists")
	_assert(title.call(&"get_selected_option") == &"continue", "TitleScreen defaults selection to Continue when save exists")
	title.call(&"activate_selected")
	await _step_process_frames(8)
	await _step_frames(3)
	dungeon = current_scene
	_assert(dungeon != null and dungeon.name == &"DungeonGame", "Continue loaded DungeonGame.tscn")
	_assert(dungeon.call(&"get_current_room_id") == &"R03", "Continue restored checkpoint room R03")
	_assert(int(_game_state.get(&"gold")) == 42, "Continue restored saved gold (42)")
	_assert(bool(_game_state.call(&"has_item", &"KEY_IRON_CRYPT")), "Continue restored saved key")
	_assert(bool(_game_state.call(&"get_flag", &"puzzle_PZL_R04_BONE_GATE")), "Continue restored saved puzzle flag")


func _teardown_and_restore_save() -> void:
	print("[M7_TEST] Clean teardown & save state cleanup...")
	_release_all_inputs()
	paused = false
	if _audio_mgr != null and _audio_mgr.has_method(&"stop_all"):
		_audio_mgr.call(&"stop_all")
	if current_scene != null:
		unload_current_scene()
	await _step_frames(5)
	_restore_or_clean_save()
	_assert(current_scene == null, "Scene unloaded cleanly with 0 active scene references")
