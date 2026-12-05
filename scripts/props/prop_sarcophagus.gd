class_name PropSarcophagus
extends StaticBody2D

const SARCOPHAGUS_TEXTURE := preload("res://assets/props/PRP_SARCOPHAGUS.png")

@export var footprint: Vector2i = Vector2i(2, 1)
@export var is_open: bool = false

var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()
	_apply_footprint()


func configure(p_footprint: Vector2i, p_open: bool = false) -> void:
	footprint = p_footprint
	is_open = p_open
	_ensure_nodes()
	_apply_footprint()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = SARCOPHAGUS_TEXTURE
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(32, 0, 32, 32) if is_open else Rect2(0, 0, 32, 32)

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		add_child(_body_collider)


func _apply_footprint() -> void:
	var shape := RectangleShape2D.new()
	if footprint.x == 1 and footprint.y == 2:
		shape.size = Vector2(14.0, 28.0)
		if _sprite != null:
			_sprite.scale = Vector2(0.68, 1.0)
	elif footprint.x == 2 and footprint.y == 2:
		shape.size = Vector2(30.0, 28.0)
		if _sprite != null:
			_sprite.scale = Vector2(1.2, 1.0)
	else:
		shape.size = Vector2(30.0, 14.0)
		if _sprite != null:
			_sprite.scale = Vector2(1.2, 0.55)
	if _body_collider != null:
		_body_collider.shape = shape


func open_silent() -> void:
	is_open = true
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(32, 0, 32, 32)
