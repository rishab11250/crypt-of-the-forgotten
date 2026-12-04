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

var _sprite: AnimatedSprite2D = null
var _collision_shape: CollisionShape2D = null
var _anim_name: StringName = &"arrow_projectile"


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
	p_owner_node: Node = null
) -> void:
	direction = dir.normalized() if dir.length_squared() > 0.0001 else Vector2.RIGHT
	speed = spd
	damage = dmg
	owner_node = p_owner_node
	_anim_name = anim_name
	consumed = false
	reflected = false
	collision_layer = LAYER_ENEMY_HITBOX
	collision_mask = MASK_UNREFLECTED

	_ensure_children()
	_sprite.sprite_frames = anim_frames
	if anim_frames != null and anim_frames.has_animation(anim_name):
		_sprite.play(anim_name)

	var shape := RectangleShape2D.new()
	if anim_name == &"dart_projectile":
		shape.size = Vector2(8.0, 5.0)
	else:
		shape.size = Vector2(8.0, 6.0)
	_collision_shape.shape = shape

	_update_visual_orientation()


func reflect(new_dir: Vector2, new_dmg: int = 4) -> void:
	if reflected:
		return
	reflected = true
	consumed = false
	direction = new_dir.normalized() if new_dir.length_squared() > 0.0001 else -direction
	speed = 140.0
	damage = new_dmg
	owner_node = null
	set_deferred(&"collision_layer", LAYER_PLAYER_HITBOX)
	set_deferred(&"collision_mask", MASK_REFLECTED)
	_update_visual_orientation()


func _physics_process(delta: float) -> void:
	if consumed:
		return
	global_position += direction * speed * delta
	if (
		global_position.x < -32.0
		or global_position.x > 352.0
		or global_position.y < -32.0
		or global_position.y > 272.0
	):
		consumed = true
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if consumed:
		return
	if owner_node != null and body == owner_node:
		return
	if body is TileMapLayer and body.name == &"GroundLayer":
		return

	consumed = true
	_spawn_hit_spark()
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	if consumed or area == null:
		return

	if not reflected:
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
					player.take_damage(damage, global_position, false, self)
				queue_free()
				return
	else:
		if (area.collision_layer & LAYER_ENEMY_HURTBOX) != 0:
			var target: Node = area if area.has_method(&"take_damage") else area.get_parent()
			if target != null and target != self and target.has_method(&"take_damage") and not target.has_method(&"try_parry_or_block"):
				consumed = true
				target.take_damage(damage, global_position, &"physical")
				_spawn_hit_spark()
				queue_free()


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
