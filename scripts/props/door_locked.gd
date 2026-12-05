class_name DoorLocked
extends StaticBody2D

signal door_unlocked(door_node: Node)
signal room_transition_requested(target_room: StringName, spawn_marker: StringName)

@export var door_id: StringName = &"DOR_IRON_LOCKED"
@export var side: StringName = &"N"
@export var target_room: StringName = &""
@export var spawn_marker: StringName = &""
@export var required_key: StringName = &""
@export var flag_name: StringName = &""

var is_open: bool = false
var is_boss_locked: bool = false

var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _interact_zone: Area2D = null
var _transition_trigger: Area2D = null
var _transition_cooldown: float = 0.0


class DoorInteractZone extends Area2D:
	var owner_door: Node = null

	func interact(player: Node = null) -> void:
		if owner_door != null and owner_door.has_method(&"interact"):
			owner_door.interact(player)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()
	_apply_state_immediate()


func _physics_process(delta: float) -> void:
	if _transition_cooldown > 0.0:
		_transition_cooldown = maxf(0.0, _transition_cooldown - delta)


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		var tex_path := "res://assets/props/%s.png" % String(door_id)
		if ResourceLoader.exists(tex_path):
			_sprite.texture = load(tex_path) as Texture2D

	var is_ns := (side == &"N" or side == &"S")
	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		_body_collider.position = Vector2(0.0, 8.0) if is_ns else Vector2.ZERO
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(32.0, 16.0) if is_ns else Vector2(16.0, 32.0)
		_body_collider.shape = bshape
		add_child(_body_collider)

	_interact_zone = get_node_or_null("InteractZone") as Area2D
	if _interact_zone == null:
		var zone := DoorInteractZone.new()
		zone.name = "InteractZone"
		zone.owner_door = self
		zone.position = Vector2(0.0, 8.0) if is_ns else Vector2.ZERO
		zone.collision_layer = 128
		zone.collision_mask = 2
		zone.monitoring = true
		zone.monitorable = true
		var zcol := CollisionShape2D.new()
		zcol.name = "CollisionShape2D"
		var zshape := RectangleShape2D.new()
		zshape.size = Vector2(36.0, 28.0) if is_ns else Vector2(28.0, 36.0)
		zcol.shape = zshape
		zone.add_child(zcol)
		add_child(zone)
		_interact_zone = zone

	_transition_trigger = get_node_or_null("TransitionTrigger") as Area2D
	if _transition_trigger == null:
		var trig := Area2D.new()
		trig.name = "TransitionTrigger"
		if side == &"N":
			trig.position = Vector2(0.0, 4.0)
		elif side == &"S":
			trig.position = Vector2(0.0, 8.0)
		else:
			trig.position = Vector2.ZERO
		trig.collision_layer = 128
		trig.collision_mask = 2
		var tcol := CollisionShape2D.new()
		tcol.name = "CollisionShape2D"
		var tshape := RectangleShape2D.new()
		tshape.size = Vector2(32.0, 16.0) if is_ns else Vector2(16.0, 32.0)
		tcol.shape = tshape
		trig.add_child(tcol)
		add_child(trig)
		_transition_trigger = trig
	if not _transition_trigger.body_entered.is_connected(_on_transition_body_entered):
		_transition_trigger.body_entered.connect(_on_transition_body_entered)


func _apply_state_immediate() -> void:
	if _sprite != null:
		var row_y: int = 0 if (side == &"N" or side == &"S") else 32
		var col_x: int = 32 if is_open else 0
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(col_x, row_y, 32, 32)
	if _body_collider != null:
		_body_collider.disabled = is_open
	if _interact_zone != null:
		_interact_zone.monitoring = not is_open
		_interact_zone.monitorable = not is_open
	if _transition_trigger != null:
		_transition_trigger.monitoring = is_open
		_transition_trigger.monitorable = is_open


func _refresh_state() -> void:
	if _sprite != null:
		var row_y: int = 0 if (side == &"N" or side == &"S") else 32
		var col_x: int = 32 if is_open else 0
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(col_x, row_y, 32, 32)
	if _body_collider != null:
		_body_collider.set_deferred("disabled", is_open)
	if _interact_zone != null:
		_interact_zone.set_deferred("monitoring", not is_open)
		_interact_zone.set_deferred("monitorable", not is_open)
	if _transition_trigger != null:
		_transition_trigger.set_deferred("monitoring", is_open)
		_transition_trigger.set_deferred("monitorable", is_open)


func interact(_player: Node = null) -> void:
	if is_open:
		return
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if is_boss_locked:
		_play_sfx(&"SFX_DOOR_LOCKED")
		if gs != null and gs.has_method(&"emit_status"):
			gs.emit_status("SEALED BY THE FORGOTTEN KING")
		return

	if door_id == &"DOR_PUZZLE_GATE":
		_play_sfx(&"SFX_DOOR_LOCKED")
		if gs != null and gs.has_method(&"emit_status"):
			gs.emit_status("SEALED BY ANCIENT MECHANISM")
		return

	if required_key != &"":
		var has_key: bool = gs != null and gs.has_method(&"has_item") and bool(gs.has_item(required_key))
		if has_key:
			if gs.has_method(&"consume_item"):
				gs.consume_item(required_key, 1)
			if flag_name != &"" and gs.has_method(&"set_flag"):
				gs.set_flag(flag_name, true)
			unlock(false)
			if gs.has_method(&"emit_status"):
				gs.emit_status("UNLOCKED WITH %s" % _pretty_key_name(required_key))
		else:
			_play_sfx(&"SFX_DOOR_LOCKED")
			if gs != null and gs.has_method(&"emit_status"):
				gs.emit_status("LOCKED - NEEDS %s" % _pretty_key_name(required_key))


func unlock(silent: bool = false) -> void:
	is_open = true
	is_boss_locked = false
	_refresh_state()
	if not silent:
		_play_sfx(&"SFX_DOOR_OPEN")
		door_unlocked.emit(self)


func unlock_silent() -> void:
	is_open = true
	is_boss_locked = false
	_ensure_nodes()
	_apply_state_immediate()


func lock_for_boss() -> void:
	is_open = false
	is_boss_locked = true
	_ensure_nodes()
	_refresh_state()
	_play_sfx(&"SFX_DOOR_LOCKED")


func _on_transition_body_entered(body: Node2D) -> void:
	if not is_open or _transition_cooldown > 0.0 or body == null:
		return
	if body.name != &"PLR_HERO" and (body.collision_layer & 2) == 0:
		return
	_transition_cooldown = 0.4
	room_transition_requested.emit(target_room, spawn_marker)


func _play_sfx(sfx_id: StringName) -> void:
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(sfx_id)


func _pretty_key_name(key_id: StringName) -> String:
	match key_id:
		&"KEY_IRON_CRYPT":
			return "IRON CRYPT KEY"
		&"KEY_SILVER_RELIQUARY":
			return "SILVER RELIQUARY KEY"
		&"KEY_SANCTUM_SEAL":
			return "SANCTUM SEAL KEY"
		&"KEY_BOSS_CROWN":
			return "CROWN KEY"
	return String(key_id)
