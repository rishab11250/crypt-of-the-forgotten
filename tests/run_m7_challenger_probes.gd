extends SceneTree

const DUNGEON_DATA := preload("res://scripts/data/dungeon_data.gd")
const ENEMY_SKELETON_SCRIPT := preload("res://scripts/enemies/enemy_skeleton.gd")
const TITLE_SCENE_PATH := "res://scenes/ui/TitleScreen.tscn"
const DUNGEON_SCENE_PATH := "res://scenes/game/DungeonGame.tscn"
const VICTORY_SCENE_PATH := "res://scenes/ui/VictoryScreen.tscn"

var passes: int = 0
var failures: Array[String] = []
var _prior_save_exists: bool = false
var _prior_save_text: String = ""


func _init() -> void:
	call_deferred(&"_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		passes += 1
		print("[PASS] ", label)
	else:
		failures.append(label)
		printerr("[FAIL] ", label)


func _step_physics(frames: int = 2) -> void:
	for _i in range(frames):
		await physics_frame


func _step_process(frames: int = 2) -> void:
	for _i in range(frames):
		await process_frame


func _wait_seconds(sec: float) -> void:
	await create_timer(sec).timeout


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


func _disable_room_enemies(dc: Node) -> void:
	var ysort := dc.get_node_or_null("WorldRoot/ActiveRoom/YSortEntities")
	if ysort == null:
		return
	for child in ysort.get_children():
		if child.is_in_group(&"enemies") and is_instance_valid(child):
			child.process_mode = Node.PROCESS_MODE_DISABLED


func _backup_save(save_path: String) -> void:
	if FileAccess.file_exists(save_path):
		_prior_save_exists = true
		var f := FileAccess.open(save_path, FileAccess.READ)
		if f != null:
			_prior_save_text = f.get_as_text()
			f.close()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))


func _cleanup_save(save_path: String) -> void:
	var save_abs := ProjectSettings.globalize_path(save_path)
	if _prior_save_exists:
		var f := FileAccess.open(save_path, FileAccess.WRITE)
		if f != null:
			f.store_string(_prior_save_text)
			f.close()
	elif FileAccess.file_exists(save_abs):
		DirAccess.remove_absolute(save_abs)


func _run() -> void:
	var gs := root.get_node_or_null("GameState")
	var audio := root.get_node_or_null("AudioManager")
	_check(gs != null and audio != null, "Autoloads GameState & AudioManager present")
	if gs == null:
		_finish()
		return

	var save_path: String = String(gs.save_file_path)
	_backup_save(save_path)

	# 1. R04/R05 Bone-Gate persistence & DoorLocked collider/trigger regression
	gs.reset_new_game()
	var err := change_scene_to_file(DUNGEON_SCENE_PATH)
	_check(err == OK, "Load DungeonGame.tscn")
	await _step_process(4)
	var dc := current_scene

	dc.load_room(&"R04", &"R02")
	await _step_physics(4)
	var refs: Dictionary = dc.get_room_refs()
	var blocks: Array = refs.get("push_blocks", [])
	blocks[0].snap_to_tile(Vector2i(5, 2))
	blocks[1].snap_to_tile(Vector2i(14, 2))
	await _step_physics(4)
	_check(bool(gs.get_flag(&"puzzle_PZL_R04_BONE_GATE")), "R04 puzzle solved")

	dc.load_room(&"R05", &"R04")
	await _step_physics(4)
	var r05_gate: Node = dc.get_room_refs().get("puzzle_gates", [])[0]
	var r05_col := r05_gate.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var r05_trig := r05_gate.get_node_or_null("TransitionTrigger") as Area2D
	_check(bool(r05_gate.get(&"is_open")), "R05 DOR_PUZZLE_GATE is_open == true")
	_check(r05_col != null and r05_col.disabled, "R05 DOR_PUZZLE_GATE CollisionShape2D disabled after _ready")
	_check(r05_trig != null and r05_trig.monitoring, "R05 DOR_PUZZLE_GATE TransitionTrigger monitoring after _ready")

	dc.load_room(&"R04", &"R05")
	await _step_physics(4)
	var r04_gate: Node = dc.get_room_refs().get("puzzle_gates", [])[0]
	var r04_col := r04_gate.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var r04_trig := r04_gate.get_node_or_null("TransitionTrigger") as Area2D
	_check(r04_col != null and r04_col.disabled, "R04 DOR_PUZZLE_GATE CollisionShape2D disabled on return from R05")
	_check(r04_trig != null and r04_trig.monitoring, "R04 DOR_PUZZLE_GATE TransitionTrigger monitoring on return from R05")

	gs.set_flag(&"door_iron_R05_R07", true)
	dc.load_room(&"R07", &"R05")
	await _step_physics(4)
	var r07_door: Node = dc.get_room_refs().get("doors", [])[0]
	_check((r07_door.get_node_or_null("CollisionShape2D") as CollisionShape2D).disabled, "R07 DOR_IRON_LOCKED collider disabled when flag true")
	_check((r07_door.get_node_or_null("TransitionTrigger") as Area2D).monitoring, "R07 DOR_IRON_LOCKED TransitionTrigger monitoring when flag true")

	# 2. R12 Warden Knight defeat + leave before key pickup -> key respawn at (9,6)
	gs.reset_new_game()
	gs.set_flag(&"puzzle_PZL_R10_FOUR_BRAZIERS", true)
	dc.load_room(&"R12", &"R10")
	await _step_physics(4)
	var hero: CharacterBody2D = dc.get_hero()
	hero.global_position = Vector2(32.0, 120.0)
	var warden: Node = dc.get_room_refs().get("enemies", [])[0]
	warden.take_damage(30, hero.global_position, &"fire")
	await _step_physics(4)
	dc.load_room(&"R10", &"R12")
	await _step_physics(3)
	dc.load_room(&"R12", &"R10")
	await _step_physics(4)
	var respawned_key := dc.ysort_entities.get_node_or_null("Pickup_KEY_SILVER_RELIQUARY") as Area2D
	_check(respawned_key != null, "R12 KEY_SILVER_RELIQUARY respawns on re-entry if uncollected")

	# 3. R20 Boss death -> UI_BOSS_BAR hides, R18 gate passable, Boss resets cleanly
	gs.reset_new_game()
	gs.grant_item(&"KEY_BOSS_CROWN", 1)
	dc.load_room(&"R18", &"R15")
	await _step_physics(3)
	dc.shrine_menu.open_shrine(&"R18_shrine")
	await _step_process(2)
	dc.shrine_menu.close_shrine()
	await _step_process(2)
	dc.get_room_refs().get("boss_gate").interact(hero)
	await _step_physics(2)

	dc.load_room(&"R20", &"R18")
	await _step_physics(4)
	var hud: CanvasLayer = dc.hud_layer
	var boss: Node = dc.get_room_refs().get("boss")
	boss.take_damage(25, hero.global_position, &"physical")
	await _wait_seconds(0.90)
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	hero.state = 0
	hero.take_damage(999, boss.global_position, false, boss, false)
	await _wait_seconds(0.80)
	_check(not hud.is_boss_bar_visible(), "UI_BOSS_BAR hides on R20 death")
	dc.game_over_overlay.trigger_respawn()
	await _step_physics(4)
	var r18_gate: Node = dc.get_room_refs().get("boss_gate")
	_check((r18_gate.get_node_or_null("CollisionShape2D") as CollisionShape2D).disabled, "R18 DOR_BOSS_GATE collider disabled after respawn")
	_check((r18_gate.get_node_or_null("TransitionTrigger") as Area2D).monitoring, "R18 DOR_BOSS_GATE TransitionTrigger monitoring after respawn")
	dc.load_room(&"R20", &"R18")
	await _step_physics(4)
	var boss2: Node = dc.get_room_refs().get("boss")
	_check(boss2 != null and int(boss2.get(&"hp")) == 60 and int(boss2.get(&"phase")) == 1, "Boss resets to 60 HP Phase 1 on R20 re-entry")
	_check(dc.ysort_entities.get_node_or_null("ENM_SKELETON_SUMMON_0") == null, "No leftover Phase-2 skeletons on R20 re-entry")

	# 4. SHD_IRON_BUCKLER frontal guard vs BOSS_FORGOTTEN_KING Leaping Crown Slam & rear slam
	await _probe_buckler_vs_boss_slam(gs, dc)

	# 5. REL_SHADOW_CLOAK during DODGE_ROLL vs TRP_FLOOR_SPIKES & TRP_POISON_VENT (and without cloak)
	await _probe_shadow_cloak_vs_traps(gs, dc)

	# 6. REL_EMBER_RING piercing Ember Bolt multi-target + brazier without duplicate hits
	await _probe_ember_bolt_piercing(gs, dc)

	# 7. R10 wrong-order brazier snuff reset & R16 wrong-order 3-lever reset
	await _probe_r10_and_r16_wrong_order_resets(gs, dc)

	# 8. ENM_WRAITH teleport strictly lands on walkable '.' tiles in R15 (never chasm/wall)
	await _probe_r15_wraith_teleport_bounds(gs, dc)

	# 9. user://savegame.json roundtrip persistence & Appraisal Rank S / A / B boundaries
	await _probe_save_roundtrip_and_appraisal_ranks(gs)

	# 10. Rapid room cycling across F1/F2/F3/Boss AudioManager transitions + cleanup
	await _probe_rapid_room_cycling_audio_and_cleanup(gs, audio)

	_release_all_inputs()
	_cleanup_save(save_path)
	_finish()


func _probe_buckler_vs_boss_slam(gs: Node, dc: Node) -> void:
	gs.reset_new_game()
	gs.grant_item(&"REL_HEART_VESSEL", 1)
	gs.grant_item(&"SHD_IRON_BUCKLER", 1)
	gs.set_flag(&"door_boss_R18_R20", true)
	dc.load_room(&"R20", &"R18")
	await _step_physics(4)

	var hero: CharacterBody2D = dc.get_hero()
	var boss: CharacterBody2D = dc.get_room_refs().get("boss") as CharacterBody2D
	boss.set_physics_process(false)

	# Case 4A: Frontal active block (past 0.18s parry window) WITHOUT ARM_WARDEN_PLATE: 4 -> 2 HP, 15 STA
	hero.global_position = Vector2(224.0, 176.0)
	hero.set_facing(Vector2.RIGHT)
	_press_action(&"guard")
	await _step_physics(2)
	hero._parry_timer = 0.25
	hero.stamina = 100.0
	hero.hp = 16
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	boss.global_position = hero.global_position + Vector2(20.0, 0.0)
	boss.state = boss.State.CROWN_SLAM
	boss._state_timer = 0.16
	boss._attack_hit_applied = false
	boss._contact_cooldown = 0.0
	boss.is_boss_slam = true
	boss.contact_damage = 4
	boss.set_physics_process(true)
	await _step_physics(2)
	boss.set_physics_process(false)
	_check(hero.hp == 14, "SHD_IRON_BUCKLER frontal guard halves Boss Crown Slam 4 -> 2 dmg (hp=%d)" % hero.hp)
	_check(is_equal_approx(hero.stamina, 85.0), "Frontal Boss Slam block spent 15 STA (sta=%.1f)" % hero.stamina)
	_check(hero.state == hero.State.GUARD, "Frontal Boss Slam block does not guard-break hero")

	# Case 4B: Frontal active block WITH ARM_WARDEN_PLATE: 4 -> 2 blocked -> 1 HP
	gs.grant_item(&"ARM_WARDEN_PLATE", 1)
	hero.hp = 16
	hero.stamina = 100.0
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	hero._parry_timer = 0.25
	hero._block_cooldown = 0.0
	boss.global_position = hero.global_position + Vector2(20.0, 0.0)
	boss.state = boss.State.CROWN_SLAM
	boss._state_timer = 0.16
	boss._attack_hit_applied = false
	boss._contact_cooldown = 0.0
	boss.is_boss_slam = true
	boss.contact_damage = 4
	boss.set_physics_process(true)
	await _step_physics(2)
	boss.set_physics_process(false)
	_check(hero.hp == 15, "SHD_IRON_BUCKLER + ARM_WARDEN_PLATE reduces Boss Crown Slam 4 -> 2 -> 1 dmg (hp=%d)" % hero.hp)

	# Case 4C: Rear Boss Slam (dot < 0) WITHOUT ARM_WARDEN_PLATE -> NOT halved (4 full dmg)
	gs.inventory.erase(&"ARM_WARDEN_PLATE")
	gs.equipped["armor"] = &"ARM_LEATHER_MAIL"
	hero.hp = 16
	hero.stamina = 100.0
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	hero.set_facing(Vector2.RIGHT)
	hero.state = hero.State.GUARD
	hero._parry_timer = 0.25
	hero._block_cooldown = 0.0
	boss.global_position = hero.global_position + Vector2(-20.0, 0.0)
	boss.state = boss.State.CROWN_SLAM
	boss._state_timer = 0.16
	boss._attack_hit_applied = false
	boss._contact_cooldown = 0.0
	boss.is_boss_slam = true
	boss.contact_damage = 4
	boss.set_physics_process(true)
	await _step_physics(2)
	boss.set_physics_process(false)
	_check(hero.hp == 12, "Rear Boss Slam (dot < 0) NOT halved by SHD_IRON_BUCKLER (16 -> 12, hp=%d)" % hero.hp)
	_check(is_equal_approx(hero.stamina, 100.0), "Rear Boss Slam spent 0 guard stamina (sta=%.1f)" % hero.stamina)

	# Case 4D: Rear Boss Slam WITH ARM_WARDEN_PLATE -> NOT halved (4 - 1 = 3 dmg)
	gs.grant_item(&"ARM_WARDEN_PLATE", 1)
	hero.hp = 16
	hero.stamina = 100.0
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	hero.set_facing(Vector2.RIGHT)
	hero.state = hero.State.GUARD
	hero._parry_timer = 0.25
	hero._block_cooldown = 0.0
	boss.global_position = hero.global_position + Vector2(-20.0, 0.0)
	boss.state = boss.State.CROWN_SLAM
	boss._state_timer = 0.16
	boss._attack_hit_applied = false
	boss._contact_cooldown = 0.0
	boss.is_boss_slam = true
	boss.contact_damage = 4
	boss.set_physics_process(true)
	await _step_physics(2)
	boss.set_physics_process(false)
	_check(hero.hp == 13, "Rear Boss Slam + ARM_WARDEN_PLATE deals 4-1=3 dmg, not halved (hp=%d)" % hero.hp)

	# Case 4E: Frontal normal cleave (is_boss_slam=false) still blocks for 0 dmg
	boss.is_boss_slam = false
	boss.state = boss.State.CLEAVE
	hero.hp = 16
	hero.stamina = 100.0
	hero.hurt_grace_timer = 0.0
	hero.invuln_timer = 0.0
	hero.set_facing(Vector2.RIGHT)
	hero.state = hero.State.GUARD
	hero._parry_timer = 0.25
	hero._block_cooldown = 0.0
	var blocked_cleave: bool = hero.take_damage(3, hero.global_position + Vector2(20.0, 0.0), false, boss, false)
	_check(not blocked_cleave and hero.hp == 16 and is_equal_approx(hero.stamina, 85.0), "Frontal non-slam cleave blocks for 0 dmg and spends 15 STA")

	_release_action(&"guard")
	await _step_physics(2)


func _probe_shadow_cloak_vs_traps(gs: Node, dc: Node) -> void:
	# Case 5A: R05 TRP_FLOOR_SPIKES without cloak vs with REL_SHADOW_CLOAK during DODGE_ROLL
	gs.reset_new_game()
	gs.set_flag(&"puzzle_PZL_R04_BONE_GATE", true)
	dc.load_room(&"R05", &"R04")
	await _step_physics(4)
	_disable_room_enemies(dc)

	var hero: CharacterBody2D = dc.get_hero()
	var spike: Node2D = null
	for child in dc.ysort_entities.get_children():
		if String(child.name).begins_with("TRP_FLOOR_SPIKES"):
			spike = child as Node2D
			break
	_check(spike != null, "R05 TRP_FLOOR_SPIKES located for cloak probe")
	if spike != null:
		# Without cloak, late DODGE_ROLL (past 0.18s standard i-frames) -> takes 2 spike dmg
		hero.hp = 12
		hero.hurt_grace_timer = 0.0
		hero.invuln_timer = 0.0
		hero.state = hero.State.DODGE_ROLL
		hero._state_timer = 0.08
		hero._roll_dir = Vector2.ZERO
		hero.global_position = spike.global_position
		spike.set(&"_cycle_time", 2.05)
		spike.set(&"_hit_cooldown", 0.0)
		await _step_physics(3)
		_check(hero.hp == 10, "Without REL_SHADOW_CLOAK, late DODGE_ROLL on active TRP_FLOOR_SPIKES takes 2 dmg (hp=%d)" % hero.hp)

		# With REL_SHADOW_CLOAK, even at tail of DODGE_ROLL (invuln_timer=0.0) -> 0 dmg
		gs.grant_item(&"REL_SHADOW_CLOAK", 1)
		hero.hp = 12
		hero.hurt_grace_timer = 0.0
		hero.invuln_timer = 0.0
		hero.state = hero.State.DODGE_ROLL
		hero._state_timer = 0.08
		hero._roll_dir = Vector2.ZERO
		hero.global_position = spike.global_position
		spike.set(&"_cycle_time", 2.05)
		spike.set(&"_hit_cooldown", 0.0)
		await _step_physics(3)
		_check(hero.hp == 12, "With REL_SHADOW_CLOAK, DODGE_ROLL over active TRP_FLOOR_SPIKES takes 0 dmg (hp=%d)" % hero.hp)

	# Case 5B: R17 TRP_POISON_VENT without cloak vs with REL_SHADOW_CLOAK during DODGE_ROLL
	gs.reset_new_game()
	dc.load_room(&"R17", &"R15")
	await _step_physics(4)
	_disable_room_enemies(dc)

	var vent: Node2D = null
	for child in dc.ysort_entities.get_children():
		if String(child.name).begins_with("TRP_POISON_VENT"):
			vent = child as Node2D
			break
	_check(vent != null, "R17 TRP_POISON_VENT located for cloak probe")
	if vent != null:
		# Without cloak, late DODGE_ROLL (invuln_timer=0.0) -> takes 1 dmg + toxin_active = true
		hero.hp = 12
		hero.hurt_grace_timer = 0.0
		hero.invuln_timer = 0.0
		hero.toxin_active = false
		hero._toxin_ticks_remaining = 0
		hero.state = hero.State.DODGE_ROLL
		hero._state_timer = 0.08
		hero._roll_dir = Vector2.ZERO
		hero.global_position = vent.global_position
		vent.set(&"_cycle_time", 2.45)
		vent.set(&"_hit_cooldown", 0.0)
		await _step_physics(3)
		_check(hero.hp == 11 and hero.toxin_active, "Without REL_SHADOW_CLOAK, late DODGE_ROLL on TRP_POISON_VENT deals 1 dmg + poison (hp=%d, tox=%s)" % [hero.hp, str(hero.toxin_active)])

		# With REL_SHADOW_CLOAK during DODGE_ROLL (invuln_timer=0.0) -> 0 dmg, 0 poison
		gs.grant_item(&"REL_SHADOW_CLOAK", 1)
		hero.hp = 12
		hero.hurt_grace_timer = 0.0
		hero.invuln_timer = 0.0
		hero.toxin_active = false
		hero._toxin_ticks_remaining = 0
		hero.state = hero.State.DODGE_ROLL
		hero._state_timer = 0.08
		hero._roll_dir = Vector2.ZERO
		hero.global_position = vent.global_position
		vent.set(&"_cycle_time", 2.45)
		vent.set(&"_hit_cooldown", 0.0)
		await _step_physics(3)
		_check(hero.hp == 12 and not hero.toxin_active, "With REL_SHADOW_CLOAK, DODGE_ROLL over TRP_POISON_VENT takes 0 dmg & 0 poison (hp=%d, tox=%s)" % [hero.hp, str(hero.toxin_active)])


func _probe_ember_bolt_piercing(gs: Node, dc: Node) -> void:
	gs.reset_new_game()
	gs.grant_item(&"WPN_CRYPT_LANTERN", 1)
	gs.grant_item(&"REL_EMBER_RING", 1)
	gs.active_slot1_skill = &"REL_EMBER_RING"
	gs.restore_full_stats()

	dc.load_room(&"R10", &"R08")
	await _step_physics(4)

	var hero: CharacterBody2D = dc.get_hero()
	hero.sync_from_gamestate()
	hero.state = hero.State.IDLE
	hero.global_position = Vector2(28.0, 40.0)
	hero.set_facing(Vector2.RIGHT)

	var skel_a := ENEMY_SKELETON_SCRIPT.new() as CharacterBody2D
	skel_a.name = &"Probe_SkelA"
	skel_a.position = Vector2(56.0, 40.0)
	dc.ysort_entities.add_child(skel_a)
	skel_a.set_physics_process(false)

	var skel_b := ENEMY_SKELETON_SCRIPT.new() as CharacterBody2D
	skel_b.name = &"Probe_SkelB"
	skel_b.position = Vector2(160.0, 40.0)
	dc.ysort_entities.add_child(skel_b)
	skel_b.set_physics_process(false)

	var braz_nw: Node = dc.ysort_entities.get_node_or_null("PRP_BRAZIER_5_2")
	var braz_ne: Node = dc.ysort_entities.get_node_or_null("PRP_BRAZIER_14_2")
	await _step_physics(2)

	var mp_before: int = hero.mp
	_press_action(&"lantern_flare")
	await _step_physics(2)
	_release_action(&"lantern_flare")

	# Step enough frames for 160 px/s bolt from x=38 to pass x=232 (~1.25s = 75 frames)
	await _step_physics(85)

	_check(hero.mp == mp_before - 20, "Ember Bolt cast deducted 20 MP once")
	_check(is_instance_valid(skel_a) and int(skel_a.get(&"hp")) == 1, "Piercing Ember Bolt hit SkelA once for 5 Fire dmg (6 -> %d)" % (int(skel_a.get(&"hp")) if is_instance_valid(skel_a) else -1))
	_check(is_instance_valid(skel_b) and int(skel_b.get(&"hp")) == 1, "Piercing Ember Bolt hit SkelB once for 5 Fire dmg (6 -> %d)" % (int(skel_b.get(&"hp")) if is_instance_valid(skel_b) else -1))
	_check(braz_nw != null and bool(braz_nw.get(&"lit")), "Piercing Ember Bolt ignited NW brazier (5,2) in same cast")
	_check(braz_ne != null and bool(braz_ne.get(&"lit")), "Piercing Ember Bolt continued past targets & ignited NE brazier (14,2)")

	if is_instance_valid(skel_a):
		skel_a.queue_free()
	if is_instance_valid(skel_b):
		skel_b.queue_free()
	await _step_process(2)


func _probe_r10_and_r16_wrong_order_resets(gs: Node, dc: Node) -> void:
	# R10 wrong-order multi-step snuff reset & recovery
	gs.reset_new_game()
	dc.load_room(&"R10", &"R08")
	await _step_physics(3)
	var refs_r10: Dictionary = dc.get_room_refs()
	var braziers: Array = refs_r10.get("braziers", [])
	var b_map: Dictionary = {}
	for b in braziers:
		b_map[int(b.get(&"order"))] = b

	b_map[1].ignite()
	b_map[2].ignite()
	_check(bool(b_map[1].get(&"lit")) and bool(b_map[2].get(&"lit")), "R10 braziers 1 & 2 lit in partial valid sequence")
	b_map[4].ignite()
	var all_snuffed: bool = true
	for ord_i in [1, 2, 3, 4]:
		if bool(b_map[ord_i].get(&"lit")):
			all_snuffed = false
	_check(all_snuffed, "R10 wrong order (1->2->4) snuffs all 4 braziers")
	_check(not bool(gs.get_flag(&"puzzle_PZL_R10_FOUR_BRAZIERS")), "R10 puzzle flag remains false after wrong order")
	_check(not bool(refs_r10["puzzle_gates"][0].get(&"is_open")) and not bool(refs_r10["puzzle_gates"][1].get(&"is_open")), "R10 puzzle gates remain locked after reset")

	b_map[1].ignite()
	b_map[3].ignite()
	_check(not bool(b_map[1].get(&"lit")) and not bool(b_map[3].get(&"lit")), "R10 second wrong order (1->3) resets cleanly")

	for ord_i in [1, 2, 3, 4]:
		b_map[ord_i].ignite()
	_check(bool(gs.get_flag(&"puzzle_PZL_R10_FOUR_BRAZIERS")), "R10 clockwise 1->2->3->4 solves puzzle after resets")

	# R16 wrong-order 3-lever reset & recovery
	gs.reset_new_game()
	dc.load_room(&"R16", &"R15")
	await _step_physics(3)
	var refs_r16: Dictionary = dc.get_room_refs()
	var l_map: Dictionary = {}
	for lev in refs_r16.get("levers", []):
		l_map[int(lev.get(&"order"))] = lev
	var chest_r16: Node = refs_r16.get("ornate_chests", [])[0]
	var hero: CharacterBody2D = dc.get_hero()

	l_map[1].interact(hero)
	_check(bool(l_map[1].get(&"pulled")), "R16 Lever 1 (Ash) pulled")
	l_map[3].interact(hero)
	var all_levers_reset: bool = true
	for ord_i in [1, 2, 3]:
		if bool(l_map[ord_i].get(&"pulled")) or bool(l_map[ord_i].get(&"disabled_lock")):
			all_levers_reset = false
	_check(all_levers_reset, "R16 wrong order (1->3) resets all 3 levers to unpulled & enabled")
	_check(bool(chest_r16.get(&"locked")), "R16 ornate chest remains locked after wrong lever order")

	for ord_i in [1, 2, 3]:
		l_map[ord_i].interact(hero)
	_check(bool(gs.get_flag(&"puzzle_PZL_R16_THREE_SEALS")), "R16 1->2->3 solves Three Seals after reset")
	_check(not bool(chest_r16.get(&"locked")), "R16 ornate chest unlocked on 1->2->3")
	var all_disabled: bool = true
	for ord_i in [1, 2, 3]:
		if not bool(l_map[ord_i].get(&"disabled_lock")):
			all_disabled = false
	_check(all_disabled, "R16 all 3 levers disabled once solved")


func _probe_r15_wraith_teleport_bounds(gs: Node, dc: Node) -> void:
	gs.reset_new_game()
	dc.load_room(&"R15", &"R14")
	await _step_physics(4)

	var enemies: Array = dc.get_room_refs().get("enemies", [])
	_check(enemies.size() == 2, "R15 spawned 2 ENM_WRAITHs")
	var wraith: CharacterBody2D = enemies[0] as CharacterBody2D
	wraith.set_physics_process(false)
	var grid: Array = DUNGEON_DATA.get_room_grid(&"R15")

	var bad_walkable := 0
	for tile_pos in wraith.walkable_tiles:
		var tx: int = int(floorf(tile_pos.x / 16.0))
		var ty: int = int(floorf(tile_pos.y / 16.0))
		if ty < 0 or ty >= grid.size() or tx < 0 or tx >= String(grid[ty]).length():
			bad_walkable += 1
		elif String(grid[ty])[tx] != ".":
			bad_walkable += 1
	_check(not wraith.walkable_tiles.is_empty() and bad_walkable == 0, "R15 Wraith walkable_tiles strictly contains '.' tiles only (bad=%d)" % bad_walkable)

	# Stress-test 200 teleport picks from positions adjacent to chasms [4..5,5..6] / [12..13,5..6] and corners
	var sample_positions: Array[Vector2] = [
		Vector2(48.0, 88.0),
		Vector2(104.0, 96.0),
		Vector2(184.0, 88.0),
		Vector2(24.0, 24.0),
		Vector2(264.0, 184.0),
	]
	var bad_teleports := 0
	for i in range(200):
		wraith.position = sample_positions[i % sample_positions.size()]
		var tgt: Vector2 = wraith._pick_teleport_target()
		var tx: int = int(floorf(tgt.x / 16.0))
		var ty: int = int(floorf(tgt.y / 16.0))
		var ch: String = String(grid[ty])[tx] if (ty >= 0 and ty < grid.size() and tx >= 0 and tx < String(grid[ty]).length()) else "?"
		var in_chasm: bool = (ty == 5 or ty == 6) and ((tx == 4 or tx == 5) or (tx == 12 or tx == 13))
		if ch != "." or in_chasm:
			bad_teleports += 1
	_check(bad_teleports == 0, "200 R15 Wraith teleport selections all landed on walkable '.' tiles (bad=%d)" % bad_teleports)

	# Trigger real 2-cast teleport cycle & verify final landed tile
	var hero: CharacterBody2D = dc.get_hero()
	hero.global_position = Vector2(144.0, 56.0)
	wraith.position = Vector2(88.0, 56.0)
	wraith._casts_since_teleport = 1
	wraith.state = wraith.State.CAST
	wraith._state_timer = 0.02
	wraith.set_physics_process(true)
	await _step_physics(40)
	var final_tx: int = int(floorf(wraith.position.x / 16.0))
	var final_ty: int = int(floorf(wraith.position.y / 16.0))
	_check(String(grid[final_ty])[final_tx] == ".", "Live Wraith 2-cast teleport landed on '.' tile (%d,%d)" % [final_tx, final_ty])


func _probe_save_roundtrip_and_appraisal_ranks(gs: Node) -> void:
	# Rank boundaries (S vs A vs B)
	gs.reset_new_game()
	for r_num in range(1, 21):
		gs.mark_room_visited(StringName("R%02d" % r_num))
	gs.grant_item(&"CON_ANCIENT_SHARD", 3)
	gs.apply_shard_tempering(&"sword")
	gs.grant_item(&"CON_ANCIENT_SHARD", 2)
	gs.death_count = 2
	_check(gs.get_total_shards_found() == 5, "3 spent + 2 held shards counts as 5 total shards")
	_check(gs.compute_appraisal_rank() == "S", "Appraisal Rank S at 20/20 rooms, 5 shards, 2 deaths")

	gs.death_count = 3
	_check(gs.compute_appraisal_rank() == "A", "Appraisal Rank drops to A when death_count == 3")

	gs.death_count = 0
	gs.visited_rooms.erase(&"R07")
	_check(gs.compute_appraisal_rank() == "A", "Appraisal Rank drops to A at 19/20 rooms")

	gs.visited_rooms.erase(&"R19")
	gs.consume_item(&"CON_ANCIENT_SHARD", 2)
	# Now only R13 visited and shard_tempering_used=true (3 spent shards -> total=5), test exact 3 shards vs 2 shards
	gs.shard_tempering_used = false
	gs.shards_found = 3
	gs.inventory[&"CON_ANCIENT_SHARD"] = 3
	_check(gs.compute_appraisal_rank() == "A", "Appraisal Rank A with R13 + 3 shards")

	gs.shards_found = 2
	gs.inventory[&"CON_ANCIENT_SHARD"] = 2
	_check(gs.compute_appraisal_rank() == "B", "Appraisal Rank drops to B with R13 + 2 shards")

	gs.shards_found = 5
	gs.inventory[&"CON_ANCIENT_SHARD"] = 5
	gs.visited_rooms.erase(&"R13")
	_check(gs.compute_appraisal_rank() == "B", "Appraisal Rank B when neither secret room R13/R19 visited")

	# Full savegame.json roundtrip with S-rank setup + puzzles + tempering + stats reset
	gs.reset_new_game()
	for r_num in range(1, 21):
		gs.mark_room_visited(StringName("R%02d" % r_num))
	gs.mark_room_cleared(&"R12")
	gs.set_flag(&"puzzle_PZL_R04_BONE_GATE", true)
	gs.set_flag(&"puzzle_PZL_R10_FOUR_BRAZIERS", true)
	gs.set_flag(&"puzzle_PZL_R16_THREE_SEALS", true)
	gs.set_flag(&"R09_secret_wall_open", true)
	gs.grant_item(&"REL_HEART_VESSEL", 1)
	gs.grant_item(&"WPN_RUNED_LONGSWORD", 1)
	gs.grant_item(&"CON_ANCIENT_SHARD", 3)
	gs.apply_shard_tempering(&"hp")
	gs.grant_item(&"CON_ANCIENT_SHARD", 2)
	gs.death_count = 2
	gs.elapsed_time = 123.5
	gs.hp = 3
	gs.mp = 5
	gs.sta = 10.0
	gs.toxin_active = true
	var saved_ok: bool = bool(gs.save_checkpoint(&"R18"))
	_check(saved_ok and gs.has_save_file(), "save_checkpoint('R18') wrote user://savegame.json")

	gs.reset_new_game()
	_check(gs.max_hp == 12 and gs.get_total_shards_found() == 0, "GameState reset cleanly before load_checkpoint()")

	var loaded_ok: bool = bool(gs.load_checkpoint())
	_check(loaded_ok, "load_checkpoint() succeeded")
	_check(gs.checkpoint_room == &"R18" and gs.current_room == &"R18", "Checkpoint & current room restored to R18")
	_check(gs.max_hp == 18 and gs.hp == 18 and gs.mp == 60 and is_equal_approx(gs.sta, 100.0) and not gs.toxin_active, "Tempered HP (12+4+2=18) & full clean stats restored on load")
	_check(gs.shard_tempering_used and gs.get_item_count(&"CON_ANCIENT_SHARD") == 2 and gs.get_total_shards_found() == 5, "Shards (2 held + 3 tempered = 5 total) restored across save roundtrip")
	_check(gs.get_flag(&"puzzle_PZL_R04_BONE_GATE") and gs.get_flag(&"puzzle_PZL_R10_FOUR_BRAZIERS") and gs.get_flag(&"puzzle_PZL_R16_THREE_SEALS"), "All 3 puzzle flags survived save roundtrip")
	_check(gs.visited_rooms.size() == 20 and gs.death_count == 2 and gs.compute_appraisal_rank() == "S", "Rank S criteria survived save roundtrip")

	# Verify VictoryScreen reads Rank S from loaded GameState
	var v_err := change_scene_to_file(VICTORY_SCENE_PATH)
	await _step_process(4)
	_check(v_err == OK and current_scene != null, "VictoryScreen.tscn loaded after save roundtrip")
	var app_data: Dictionary = current_scene.call(&"get_appraisal_data")
	_check(str(app_data.get("rank", "")) == "S" and int(app_data.get("rooms_visited", 0)) == 20 and int(app_data.get("shards_found", 0)) == 5, "VictoryScreen displays Rank S (20/20, 5 shards) from roundtrip")


func _probe_rapid_room_cycling_audio_and_cleanup(gs: Node, audio: Node) -> void:
	gs.reset_new_game()
	var err := change_scene_to_file(DUNGEON_SCENE_PATH)
	_check(err == OK, "Reload DungeonGame.tscn for rapid cycling probe")
	await _step_process(4)
	var dc := current_scene

	var cycle_rooms: Array[Dictionary] = [
		{"id": &"R01", "bgm": &"BGM_FLOOR1_VESTIBULE", "amb": &"AMB_WIND_HOLLOW"},
		{"id": &"R08", "bgm": &"BGM_FLOOR2_RELIQUARY", "amb": &"AMB_CRYPT_DRIP"},
		{"id": &"R15", "bgm": &"BGM_FLOOR3_SANCTUM", "amb": &"AMB_SANCTUM_HUM"},
		{"id": &"R20", "bgm": &"BGM_BOSS_KING", "amb": &"AMB_SANCTUM_HUM"},
		{"id": &"R03", "bgm": &"BGM_FLOOR1_VESTIBULE", "amb": &"AMB_CRYPT_DRIP"},
		{"id": &"R09", "bgm": &"BGM_FLOOR2_RELIQUARY", "amb": &"AMB_CRYPT_DRIP"},
		{"id": &"R18", "bgm": &"BGM_FLOOR3_SANCTUM", "amb": &"AMB_SANCTUM_HUM"},
		{"id": &"R20", "bgm": &"BGM_BOSS_KING", "amb": &"AMB_SANCTUM_HUM"},
	]

	var audio_mismatch := 0
	for _round in range(3):
		for spec in cycle_rooms:
			var rid: StringName = spec["id"]
			dc.load_room(rid, &"")
			await _step_process(1)
			_disable_room_enemies(dc)
			if audio.get_current_bgm_id() != spec["bgm"] or audio.get_current_amb_id() != spec["amb"]:
				audio_mismatch += 1
	await _step_process(4)
	_check(audio_mismatch == 0, "24 rapid F1/F2/F3/Boss room cycles matched AudioManager BGM & AMB tracks (mismatch=%d)" % audio_mismatch)
	_check(bool(audio.is_bgm_playing()) and bool(audio.is_amb_playing()), "AudioManager BGM & AMB remain playing after rapid cycling")

	# Transition to TitleScreen and verify BGM_TITLE switches cleanly
	var t_err := change_scene_to_file(TITLE_SCENE_PATH)
	await _step_process(4)
	_check(t_err == OK and audio.get_current_bgm_id() == &"BGM_TITLE", "TitleScreen transition switched AudioManager to BGM_TITLE")


func _finish() -> void:
	print("=== CHALLENGER REGRESSION SUMMARY: %d passed, %d failed ===" % [passes, failures.size()])
	for f in failures:
		printerr("FAILURE: ", f)
	quit(0 if failures.is_empty() else 1)
