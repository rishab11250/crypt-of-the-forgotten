class_name R09SunkenCistern
extends Node2D

const SUBMERGED_NO_COLLISION_COORDS: Vector2i = Vector2i(0, 4)
const BRIDGE_CELL_WEST: Vector2i = Vector2i(5, 11)
const BRIDGE_CELL_EAST: Vector2i = Vector2i(6, 11)
const CAMERA_LERP_SPEED: float = 10.0
const VFX_DUST_PUFF_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_DUST_PUFF.tres")

@onready var world_root: Node2D = $WorldRoot
@onready var active_room: Node2D = $WorldRoot/ActiveRoom
@onready var ground_layer: TileMapLayer = $WorldRoot/ActiveRoom/GroundLayer
@onready var bridge_layer: TileMapLayer = $WorldRoot/ActiveRoom/BridgeLayer
@onready var ysort_entities: Node2D = $WorldRoot/ActiveRoom/YSortEntities
@onready var lighting_vfx_layer: Node2D = $WorldRoot/ActiveRoom/LightingVFXLayer
@onready var camera_2d: Camera2D = $Camera2D
@onready var hud_layer: CanvasLayer = $HUDLayer

@onready var hero: CharacterBody2D = $WorldRoot/ActiveRoom/YSortEntities/PLR_HERO
@onready var slime_a: CharacterBody2D = $WorldRoot/ActiveRoom/YSortEntities/ENM_SLIME_OOZE_A
@onready var slime_b: CharacterBody2D = $WorldRoot/ActiveRoom/YSortEntities/ENM_SLIME_OOZE_B
@onready var archer: CharacterBody2D = $WorldRoot/ActiveRoom/YSortEntities/ENM_BONE_ARCHER
@onready var door_east: Area2D = $WorldRoot/ActiveRoom/YSortEntities/DOR_WOOD_OPEN_E
@onready var secret_wall: StaticBody2D = $WorldRoot/ActiveRoom/YSortEntities/DOR_SECRET_WALL_N
@onready var lever_switch: Area2D = $WorldRoot/ActiveRoom/YSortEntities/PRP_LEVER_SWITCH
@onready var chest_wood: StaticBody2D = $WorldRoot/ActiveRoom/YSortEntities/PRP_CHEST_WOOD

var _transition_cooldown: float = 0.0
var _defeated_enemies: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if is_instance_valid(world_root):
		world_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	if is_instance_valid(hud_layer):
		hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS

	_wire_signals()
	_restore_room_flags()
	_snap_camera_to_hero()


func _process(delta: float) -> void:
	if Input.is_action_just_pressed(&"restart"):
		_handle_restart()
		return

	if Input.is_action_just_pressed(&"pause"):
		_handle_pause_toggle()

	if _transition_cooldown > 0.0 and not get_tree().paused:
		_transition_cooldown = maxf(0.0, _transition_cooldown - delta)

	if not get_tree().paused and is_instance_valid(hero) and is_instance_valid(camera_2d):
		var target_y: float = clampf(hero.global_position.y - 136.0, -24.0, 0.0)
		camera_2d.position.x = 0.0
		camera_2d.position.y = lerpf(camera_2d.position.y, target_y, clampf(delta * CAMERA_LERP_SPEED, 0.0, 1.0))


func _wire_signals() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and is_instance_valid(hud_layer):
		if gs.has_signal(&"inventory_changed") and hud_layer.has_method(&"update_inventory"):
			if not gs.is_connected(&"inventory_changed", Callable(hud_layer, &"update_inventory")):
				gs.connect(&"inventory_changed", Callable(hud_layer, &"update_inventory"))
		if gs.has_signal(&"status_message") and hud_layer.has_method(&"show_status_banner"):
			if not gs.is_connected(&"status_message", Callable(hud_layer, &"show_status_banner")):
				gs.connect(&"status_message", Callable(hud_layer, &"show_status_banner"))

	if is_instance_valid(hero) and is_instance_valid(hud_layer):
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

	if is_instance_valid(lever_switch) and lever_switch.has_signal(&"lever_pulled"):
		lever_switch.connect(&"lever_pulled", _on_lever_pulled)

	if is_instance_valid(chest_wood) and chest_wood.has_signal(&"chest_opened"):
		chest_wood.connect(&"chest_opened", _on_chest_opened)

	if is_instance_valid(door_east) and door_east.has_signal(&"room_transition_requested"):
		door_east.connect(&"room_transition_requested", _on_room_transition_requested)

	if is_instance_valid(secret_wall):
		if secret_wall.has_signal(&"secret_wall_shattered"):
			secret_wall.connect(&"secret_wall_shattered", _on_secret_wall_shattered)
		if secret_wall.has_signal(&"room_transition_requested"):
			secret_wall.connect(&"room_transition_requested", _on_room_transition_requested)

	for enemy in [slime_a, slime_b, archer]:
		if is_instance_valid(enemy) and enemy.has_signal(&"enemy_defeated"):
			enemy.connect(&"enemy_defeated", _on_enemy_defeated)


func _restore_room_flags() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method(&"get_flag"):
		return

	if bool(gs.call(&"get_flag", &"R09_bridge_extended")):
		_apply_bridge_extended(true)

	if bool(gs.call(&"get_flag", &"R09_secret_wall_open")):
		if is_instance_valid(secret_wall) and secret_wall.has_method(&"set_shattered_silent"):
			secret_wall.call(&"set_shattered_silent")


func _snap_camera_to_hero() -> void:
	if is_instance_valid(hero) and is_instance_valid(camera_2d):
		camera_2d.position = Vector2(0.0, clampf(hero.global_position.y - 136.0, -24.0, 0.0))


func _handle_pause_toggle() -> void:
	var next_paused: bool = not get_tree().paused
	get_tree().paused = next_paused
	if is_instance_valid(hud_layer) and hud_layer.has_method(&"set_paused_visible"):
		hud_layer.call(&"set_paused_visible", next_paused)
	var audio_autoload: Node = get_node_or_null("/root/AudioManager")
	if audio_autoload != null and audio_autoload.has_method(&"set_ducked"):
		audio_autoload.call(&"set_ducked", next_paused)


func _handle_restart() -> void:
	get_tree().paused = false
	var audio_autoload: Node = get_node_or_null("/root/AudioManager")
	if audio_autoload != null and audio_autoload.has_method(&"set_ducked"):
		audio_autoload.call(&"set_ducked", false)
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"reset_vertical_slice"):
		gs.call(&"reset_vertical_slice")
	get_tree().reload_current_scene()


func _on_lever_pulled(_lever_id: StringName) -> void:
	_apply_bridge_extended(false)


func _apply_bridge_extended(silent: bool) -> void:
	if is_instance_valid(bridge_layer):
		bridge_layer.visible = true
	if is_instance_valid(ground_layer):
		ground_layer.set_cell(BRIDGE_CELL_WEST, 0, SUBMERGED_NO_COLLISION_COORDS)
		ground_layer.set_cell(BRIDGE_CELL_EAST, 0, SUBMERGED_NO_COLLISION_COORDS)
	if is_instance_valid(lever_switch) and lever_switch.has_method(&"set_pulled_silent"):
		lever_switch.call(&"set_pulled_silent")

	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"set_flag"):
		gs.call(&"set_flag", &"R09_bridge_extended", true)

	if not silent:
		_spawn_dust_puff(Vector2(88.0, 184.0))
		_spawn_dust_puff(Vector2(104.0, 184.0))
		_play_sfx(&"SFX_PUZZLE_SOLVED")
		if gs != null and gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "BRIDGE EXTENDED!")


func _on_chest_opened(_chest_id: StringName, _contents: Array) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"emit_status"):
		gs.call(&"emit_status", "FOUND ANCIENT SHARD #3 + 20 GOLD!")


func _on_secret_wall_shattered(_target_room: StringName) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		if gs.has_method(&"set_flag"):
			gs.call(&"set_flag", &"R09_secret_wall_open", true)
		if gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "SECRET PASSAGE REVEALED!")


func _on_enemy_defeated(enemy_id: StringName, drop_pos: Vector2) -> void:
	_defeated_enemies[StringName(enemy_id)] = drop_pos


func _on_room_transition_requested(target_room: StringName, _spawn_marker: StringName) -> void:
	if _transition_cooldown > 0.0:
		return
	var target: StringName = StringName(target_room)
	var gs: Node = get_node_or_null("/root/GameState")

	if target == &"R08":
		_transition_cooldown = 0.3
		_play_sfx(&"SFX_DOOR_OPEN")
		if gs != null and gs.has_method(&"emit_status"):
			gs.call(&"emit_status", "R08 RELIQUARY LANDING (SLICE BOUNDARY)")
		_place_hero(Vector2(296.0, 112.0), Vector2.LEFT)
	elif target == &"R13":
		_transition_cooldown = 0.4
		_play_sfx(&"SFX_DOOR_OPEN")
		if gs != null:
			var has_buckler: bool = bool(gs.call(&"has_item", &"SHD_IRON_BUCKLER")) if gs.has_method(&"has_item") else false
			if not has_buckler:
				if gs.has_method(&"grant_item"):
					gs.call(&"grant_item", &"SHD_IRON_BUCKLER", 1)
				_play_sfx(&"SFX_ITEM_PICKUP")
				if gs.has_method(&"emit_status"):
					gs.call(&"emit_status", "R13 VAULT: SHD_IRON_BUCKLER CLAIMED!")
			else:
				if gs.has_method(&"emit_status"):
					gs.call(&"emit_status", "R13 SECRET SHADOW VAULT (VISITED)")
		_place_hero(Vector2(160.0, 24.0), Vector2.DOWN)


func _place_hero(world_pos: Vector2, facing_dir: Vector2) -> void:
	if not is_instance_valid(hero):
		return
	hero.global_position = world_pos
	hero.velocity = Vector2.ZERO
	if hero.has_method(&"set_facing"):
		hero.call(&"set_facing", facing_dir)
	else:
		var sprite: AnimatedSprite2D = hero.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if sprite != null:
			if absf(facing_dir.x) >= absf(facing_dir.y):
				sprite.animation = &"idle_side"
				sprite.flip_h = facing_dir.x < 0.0
			elif facing_dir.y < 0.0:
				sprite.animation = &"idle_up"
				sprite.flip_h = false
			else:
				sprite.animation = &"idle_down"
				sprite.flip_h = false
			sprite.play()


func _spawn_dust_puff(world_pos: Vector2) -> void:
	if not is_instance_valid(lighting_vfx_layer):
		return
	var vfx := AnimatedSprite2D.new()
	vfx.sprite_frames = VFX_DUST_PUFF_FRAMES
	vfx.position = world_pos
	vfx.animation = &"play"
	lighting_vfx_layer.add_child(vfx)
	vfx.animation_finished.connect(vfx.queue_free)
	vfx.play(&"play")


func _play_sfx(sfx_id: StringName) -> void:
	var audio_autoload: Node = get_node_or_null("/root/AudioManager")
	if audio_autoload != null and audio_autoload.has_method(&"play_sfx"):
		audio_autoload.call(&"play_sfx", sfx_id)
