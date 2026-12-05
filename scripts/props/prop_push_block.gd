class_name PropPushBlock
extends StaticBody2D

signal push_started(block_node: Node)
signal push_finished(block_node: Node)

const BLOCK_TEXTURE := preload("res://assets/props/PRP_PUSH_BLOCK.png")
const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const SLIDE_DURATION := 0.25

@export var start_tile: Vector2i = Vector2i.ZERO

var is_sliding: bool = false
var locked: bool = false
var walkable_tiles: Dictionary = {} # Vector2i -> true (optional grid whitelist)

var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _slide_from: Vector2 = Vector2.ZERO
var _slide_to: Vector2 = Vector2.ZERO
var _slide_timer: float = 0.0


func _ready() -> void:
	add_to_group(&"push_blocks")
	collision_layer = 1
	collision_mask = 1
	_ensure_nodes()
	if start_tile == Vector2i.ZERO and position != Vector2.ZERO:
		start_tile = Vector2i(int(floorf(position.x / 16.0)), int(floorf(position.y / 16.0)))


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = BLOCK_TEXTURE

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(15.0, 15.0)
		_body_collider.shape = shape
		add_child(_body_collider)


func _physics_process(delta: float) -> void:
	if not is_sliding:
		return
	_slide_timer += delta
	var t := clampf(_slide_timer / SLIDE_DURATION, 0.0, 1.0)
	position = _slide_from.lerp(_slide_to, t)
	if t >= 1.0:
		position = _slide_to
		is_sliding = false
		push_finished.emit(self)


func set_walkable_tiles(tiles: Array[Vector2i]) -> void:
	walkable_tiles.clear()
	for t in tiles:
		walkable_tiles[t] = true


func try_push(cardinal_dir: Vector2) -> bool:
	if is_sliding or locked:
		return false
	var step := _to_cardinal(cardinal_dir)
	if step == Vector2i.ZERO:
		return false

	var cur_tile := Vector2i(int(floorf(position.x / 16.0)), int(floorf(position.y / 16.0)))
	var target_tile := cur_tile + step
	var target_pos := Vector2(float(target_tile.x) * 16.0 + 8.0, float(target_tile.y) * 16.0 + 8.0)

	if not _is_tile_open(target_tile, target_pos, Vector2(step) * 16.0):
		return false

	_slide_from = Vector2(float(cur_tile.x) * 16.0 + 8.0, float(cur_tile.y) * 16.0 + 8.0)
	position = _slide_from
	_slide_to = target_pos
	_slide_timer = 0.0
	is_sliding = true

	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_PLAYER_STEP")
	push_started.emit(self)
	return true


func reset_to_start() -> void:
	if locked:
		return
	var old_pos := global_position
	is_sliding = false
	_slide_timer = 0.0
	position = Vector2(float(start_tile.x) * 16.0 + 8.0, float(start_tile.y) * 16.0 + 8.0)
	_spawn_dust_puff(old_pos)
	_spawn_dust_puff(global_position)


func snap_to_tile(tile_pos: Vector2i) -> void:
	is_sliding = false
	_slide_timer = 0.0
	position = Vector2(float(tile_pos.x) * 16.0 + 8.0, float(tile_pos.y) * 16.0 + 8.0)


func lock_in_place() -> void:
	locked = true
	is_sliding = false


func _is_tile_open(target_tile: Vector2i, target_pos: Vector2, motion: Vector2) -> bool:
	if not walkable_tiles.is_empty() and not walkable_tiles.has(target_tile):
		return false
	if is_inside_tree():
		for other in get_tree().get_nodes_in_group(&"push_blocks"):
			if other == self or not is_instance_valid(other):
				continue
			if other is Node2D:
				if other.position.distance_to(target_pos) < 8.0:
					return false
				var other_to: Variant = other.get(&"_slide_to")
				if bool(other.get(&"is_sliding")) and other_to is Vector2 and other_to.distance_to(target_pos) < 8.0:
					return false
	if test_move(global_transform, motion):
		return false
	return true


func _to_cardinal(dir: Vector2) -> Vector2i:
	if dir.length_squared() < 0.001:
		return Vector2i.ZERO
	if absf(dir.x) >= absf(dir.y):
		return Vector2i(-1, 0) if dir.x < 0.0 else Vector2i(1, 0)
	return Vector2i(0, -1) if dir.y < 0.0 else Vector2i(0, 1)


func _spawn_dust_puff(world_pos: Vector2) -> void:
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script != null and vfx_script.has_method(&"spawn"):
		vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, world_pos)


func _get_vfx_parent() -> Node:
	var parent_node := get_parent()
	if parent_node != null:
		var room_node := parent_node.get_parent()
		if room_node != null:
			var vfx_layer := room_node.get_node_or_null("LightingVFXLayer")
			if vfx_layer != null:
				return vfx_layer
		return parent_node
	return self
