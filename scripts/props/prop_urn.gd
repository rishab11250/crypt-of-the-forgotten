class_name PropUrn
extends StaticBody2D

const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")

@export var drop_item_id: StringName = &""
@export var drop_amount: int = 1

var broken: bool = false
var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _hurtbox: Area2D = null
var _hurtbox_collider: CollisionShape2D = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	_ensure_hurtbox()


func _ensure_hurtbox() -> void:
	_hurtbox = get_node_or_null("Hurtbox") as Area2D
	if _hurtbox == null:
		var hb := Area2D.new()
		hb.name = "Hurtbox"
		hb.collision_layer = 64
		hb.collision_mask = 8
		hb.monitoring = true
		hb.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(16, 16)
		col.shape = shape
		hb.add_child(col)
		add_child(hb)
		_hurtbox = hb
		_hurtbox_collider = col
	else:
		_hurtbox_collider = _hurtbox.get_node_or_null("CollisionShape2D") as CollisionShape2D


func take_damage(_amount: int = 1, _source_pos: Vector2 = Vector2.ZERO, _damage_type: StringName = &"physical") -> bool:
	if broken:
		return false
	broken = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
	if _body_collider != null:
		_body_collider.set_deferred("disabled", true)
	if _hurtbox != null:
		_hurtbox.set_deferred("monitoring", false)
		_hurtbox.set_deferred("monitorable", false)
	if _hurtbox_collider != null:
		_hurtbox_collider.set_deferred("disabled", true)

	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_SWORD_HIT")
	_spawn_dust_puff()
	_spawn_drop()
	return true


func _spawn_dust_puff() -> void:
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script != null and vfx_script.has_method(&"spawn"):
		vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position)


func _spawn_drop() -> void:
	if drop_item_id == &"" or drop_amount <= 0:
		return
	var pickup_script := load("res://scripts/props/pickup_item.gd")
	if pickup_script == null:
		return
	var pickup: Area2D = pickup_script.new()
	pickup.position = position
	pickup.setup(drop_item_id, drop_amount)
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child.call_deferred(pickup)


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
