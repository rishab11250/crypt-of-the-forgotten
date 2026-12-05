class_name PropLeverSwitch
extends Area2D

signal lever_pulled(lever_id: StringName)

const LEVER_TEXTURE := preload("res://assets/props/PRP_LEVER_SWITCH.png")

@export var lever_id: StringName = &"R09_bridge_lever"
@export var repeatable: bool = false
@export var order: int = 0
@export var label: String = ""

var pulled: bool = false
var disabled_lock: bool = false
var _sprite: Sprite2D = null
var _collision: CollisionShape2D = null


func _ready() -> void:
	collision_layer = 128
	collision_mask = 2
	_ensure_nodes()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = LEVER_TEXTURE
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(16, 0, 16, 16) if pulled else Rect2(0, 0, 16, 16)

	_collision = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _collision == null:
		_collision = CollisionShape2D.new()
		_collision.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(16.0, 16.0)
		_collision.shape = shape
		add_child(_collision)


func interact(_player: Node = null) -> void:
	if disabled_lock:
		return
	if not repeatable and pulled:
		return
	if repeatable:
		pulled = not pulled
	else:
		pulled = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16) if pulled else Rect2(0, 0, 16, 16)
	lever_pulled.emit(lever_id)


func set_pulled_silent() -> void:
	pulled = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)


func reset_lever() -> void:
	pulled = false
	disabled_lock = false
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(0, 0, 16, 16)


func set_disabled() -> void:
	disabled_lock = true
