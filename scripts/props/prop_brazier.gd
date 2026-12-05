class_name PropBrazier
extends StaticBody2D

signal brazier_ignited(brazier_node: Node)

const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")

@export var order: int = 0
@export var label: String = ""
@export var start_lit: bool = false

var lit: bool = false
var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hurtbox: Area2D = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()
	if start_lit:
		ignite_silent()
	else:
		_play_anim(&"unlit")


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite == null:
		_sprite = AnimatedSprite2D.new()
		_sprite.name = "AnimatedSprite2D"
		add_child(_sprite)
	if _sprite.sprite_frames == null:
		var frames_path := "res://resources/animations/PRP_BRAZIER.tres"
		if ResourceLoader.exists(frames_path):
			_sprite.sprite_frames = load(frames_path) as SpriteFrames

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14.0, 14.0)
		_body_collider.shape = shape
		add_child(_body_collider)

	_hurtbox = get_node_or_null("Hurtbox") as Area2D
	if _hurtbox == null:
		_hurtbox = Area2D.new()
		_hurtbox.name = "Hurtbox"
		_hurtbox.collision_layer = 64
		_hurtbox.collision_mask = 8
		_hurtbox.monitoring = true
		_hurtbox.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var hshape := RectangleShape2D.new()
		hshape.size = Vector2(16.0, 16.0)
		col.shape = hshape
		_hurtbox.add_child(col)
		add_child(_hurtbox)


func take_damage(_amount: int = 1, _source_pos: Vector2 = Vector2.ZERO, damage_type: StringName = &"physical") -> bool:
	if damage_type != &"fire" or lit:
		return false
	return ignite()


func ignite() -> bool:
	if lit:
		return false
	lit = true
	_play_anim(&"lit")
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_LANTERN_IGNITE")
	brazier_ignited.emit(self)
	return true


func ignite_silent() -> void:
	lit = true
	_play_anim(&"lit")


func snuff(spawn_vfx: bool = true) -> void:
	var was_lit := lit
	lit = false
	_play_anim(&"unlit")
	if spawn_vfx and was_lit:
		var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
		if vfx_script != null and vfx_script.has_method(&"spawn"):
			vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position)


func _play_anim(anim_name: StringName) -> void:
	if _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(anim_name):
		_sprite.play(anim_name)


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
