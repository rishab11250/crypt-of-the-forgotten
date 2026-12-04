class_name PropLeverSwitch
extends Area2D

signal lever_pulled(lever_id: StringName)

@export var lever_id: StringName = &"R09_bridge_lever"

var pulled: bool = false
var _sprite: Sprite2D = null


func _ready() -> void:
	collision_layer = 128
	collision_mask = 2
	_sprite = get_node_or_null("Sprite2D") as Sprite2D


func interact(_player: Node = null) -> void:
	if pulled:
		return
	pulled = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
	lever_pulled.emit(lever_id)


func set_pulled_silent() -> void:
	pulled = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
