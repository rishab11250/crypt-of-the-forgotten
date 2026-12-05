class_name Projectile
extends Area2D

const LAYER_WORLD_SOLID := 1
const LAYER_PLAYER_HITBOX := 8
const LAYER_ENEMY_HITBOX := 32
const LAYER_ENEMY_HURTBOX := 64
const MASK_UNREFLECTED := 145 # 1 (world_solid) | 16 (player_hurtbox) | 128 (interactable / GuardArc)
const MASK_REFLECTED := 65   # 1 (world_solid) | 64 (enemy_hurtbox)

const VFX_HIT_SPARK_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_HIT_SPARK.tres")
const VFX_ONESHOT := preload("res://scripts/vfx/vfx_oneshot.gd")
const PLAYER_HERO_SCRIPT := preload("res://scripts/player/player_hero.gd")

var direction: Vector2 = Vector2.RIGHT
var speed: float = 140.0
var damage: int = 2
var owner_node: Node = null
var consumed: bool = false
var reflected: bool = false

var bounds_rect: Rect2 = Rect2(-64.0, -64.0, 576.0, 480.0)
var is_piercing: bool = false
var damage_type: StringName = &"physical"
var is_player_projectile: bool = false
var is_boss_slam: bool = false

var _sprite: AnimatedSprite2D = null
var _collision_shape: CollisionShape2D = null
var _anim_name: StringName = &"arrow_projectile"
var _loop_anim: bool = false
var _hit_targets: Array[Node] = []


func _init() -> void:
	collision_layer = LAYER_ENEMY_HITBOX
	collision_mask = MASK_UNREFLECTED
	monitoring = true
	monitorable = true


func _ready() -> void:
	_ensure_children()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)


func setup(
	dir: Vector2,
	spd: float,
	dmg: int,
	anim_frames: SpriteFrames,
	anim_name: StringName,
	p_owner_node: Node = null,
	p_is_player_proj: bool = false,
	p_is_piercing: bool = false,
	p_damage_type: StringName = &"physical"
) -> void:
	direction = dir.normalized() if dir.length_squared() > 0.0001 else Vector2.RIGHT
	speed = spd
	damage = dmg
	owner_node = p_owner_node
	_anim_name = anim_name
	consumed = false
	reflected = false
	is_player_projectile = p_is_player_proj
	is_piercing = p_is_piercing
	damage_type = p_damage_type
	_hit_targets.clear()

	if is_player_projectile:
		collision_layer = LAYER_PLAYER_HITBOX
		collision_mask = MASK_REFLECTED
	else:
		collision_layer = LAYER_ENEMY_HITBOX
		collision_mask = MASK_UNREFLECTED

	_ensure_children()
	_sprite.sprite_frames = anim_frames
	var frames_path: String = anim_frames.resource_path if anim_frames != null else ""
	_loop_anim = is_player_projectile and damage_type == &"fire"
	if not _sprite.animation_finished.is_connected(_on_sprite_animation_finished):
		_sprite.animation_finished.connect(_on_sprite_animation_finished)

	if anim_frames != null and anim_frames.has_animation(anim_name):
		_sprite.play(anim_name)
	elif anim_frames != null:
		var names := anim_frames.get_animation_names()
		if names.size() > 0:
			_anim_name = names[0]
			_sprite.play(_anim_name)

	var shape := RectangleShape2D.new()
	if anim_name == &"dart_projectile":
		shape.size = Vector2(8.0, 5.0)
	elif frames_path.ends_with("VFX_DARK_BOLT.tres"):
		shape.size = Vector2(10.0, 10.0)
	elif frames_path.ends_with("VFX_TORCH_FLAME.tres"):
		shape.size = Vector2(12.0, 12.0)
	else:
		shape.size = Vector2(8.0, 6.0)
	_collision_shape.shape = shape

	_update_visual_orientation()


func reflect(new_dir: Vector2, new_dmg: int = 4) -> void:
	if reflected or is_player_projectile:
		return
	reflected = true
	consumed = false
	direction = new_dir.normalized() if new_dir.length_squared() > 0.0001 else -direction
	speed = 140.0
	damage = new_dmg
	owner_node = null
	_hit_targets.clear()
	set_deferred(&"collision_layer", LAYER_PLAYER_HITBOX)
	set_deferred(&"collision_mask", MASK_REFLECTED)
	_update_visual_orientation()


func _physics_process(delta: float) -> void:
	if consumed:
		return
	global_position += direction * speed * delta
	if not bounds_rect.has_point(global_position):
		consumed = true
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if consumed or body == null:
		return
	if owner_node != null and body == owner_node:
		return
	if body is TileMapLayer and body.name == &"GroundLayer":
		return
	if is_piercing and (body.is_in_group(&"braziers") or body.name.begins_with("PRP_BRAZIER")):
		return

	consumed = true
	_spawn_hit_spark()
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if consumed or area == null:
		return

	if not reflected and not is_player_projectile:
		if area.name == &"GuardArc" or area.name == &"Hurtbox":
			var player := area.get_parent()
			if player == null or not is_instance_of(player, PLAYER_HERO_SCRIPT):
				return
			var guard_res: StringName = &"none"
			if player.has_method(&"try_parry_or_block"):
				guard_res = player.try_parry_or_block(global_position, self)

			if guard_res == &"parry":
				if not reflected:
					reflect(-direction, 4)
				return
			if guard_res == &"block":
				consumed = true
				queue_free()
				return
			if guard_res == &"guard_break":
				consumed = true
				if player.has_method(&"apply_guard_break_damage"):
					player.apply_guard_break_damage(damage, global_position)
				queue_free()
				return
			if area.name == &"Hurtbox":
				consumed = true
				if player.has_method(&"take_damage"):
					player.take_damage(damage, global_position, false, self, is_boss_slam)
				queue_free()
				return
	else:
		if (area.collision_layer & LAYER_ENEMY_HURTBOX) != 0:
			var target: Node = area if (area.has_method(&"take_damage") or area.has_method(&"shatter")) else area.get_parent()
			if target == null or target == self or target == owner_node:
				return
			if target.has_method(&"try_parry_or_block"):
				return
			if target in _hit_targets:
				return
			_hit_targets.append(target)

			if target.has_method(&"shatter"):
				target.shatter()
			elif target.has_method(&"take_damage"):
				target.take_damage(damage, global_position, damage_type)
			_spawn_hit_spark()
			if not is_piercing:
				consumed = true
				queue_free()


func _on_sprite_animation_finished() -> void:
	if not consumed and _loop_anim and _sprite != null and _sprite.sprite_frames != null:
		if _sprite.sprite_frames.has_animation(_anim_name):
			_sprite.play(_anim_name)


func _ensure_children() -> void:
	if _sprite == null:
		_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if _sprite == null:
			_sprite = AnimatedSprite2D.new()
			_sprite.name = "AnimatedSprite2D"
			add_child(_sprite)
	if _collision_shape == null:
		_collision_shape = get_node_or_null("CollisionShape2D") as CollisionShape2D
		if _collision_shape == null:
			_collision_shape = CollisionShape2D.new()
			_collision_shape.name = "CollisionShape2D"
			add_child(_collision_shape)


func _update_visual_orientation() -> void:
	if _sprite == null:
		return
	if absf(direction.y) < 0.05:
		_sprite.rotation = 0.0
		_sprite.flip_h = direction.x < 0.0
	else:
		_sprite.flip_h = false
		_sprite.rotation = direction.angle()


func _spawn_hit_spark() -> void:
	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		VFX_ONESHOT.spawn(vfx_parent, VFX_HIT_SPARK_FRAMES, global_position, &"play")


func _get_vfx_parent() -> Node:
	var parent := get_parent()
	if parent != null and parent.get_parent() != null:
		var layer := parent.get_parent().get_node_or_null("LightingVFXLayer")
		if layer != null:
			return layer
	return parent
