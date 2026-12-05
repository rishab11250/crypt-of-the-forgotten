class_name PropChestOrnate
extends StaticBody2D

signal chest_opened(chest_id: StringName, contents: Array)
signal chest_interacted(chest_node: Node)

const CHEST_TEXTURE := preload("res://assets/props/PRP_CHEST_ORNATE.png")

@export var chest_id: StringName = &""
@export var flag_name: StringName = &""
@export var item_ids: Array[StringName] = []
@export var gold_amount: int = 0
@export var locked: bool = false
@export var locked_message: String = "SEALED BY THE THREE PILLARS"

var opened: bool = false
var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _interact_zone: Area2D = null


class ChestOrnateInteractZone extends Area2D:
	var owner_chest: Node = null

	func interact(player: Node = null) -> void:
		if owner_chest != null and owner_chest.has_method(&"interact"):
			owner_chest.interact(player)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = CHEST_TEXTURE
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(16, 0, 16, 16) if opened else Rect2(0, 0, 16, 16)

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		_body_collider.position = Vector2(0.0, 1.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(16.0, 14.0)
		_body_collider.shape = shape
		add_child(_body_collider)

	_interact_zone = get_node_or_null("InteractZone") as Area2D
	if _interact_zone == null:
		var zone := ChestOrnateInteractZone.new()
		zone.name = "InteractZone"
		zone.owner_chest = self
		zone.collision_layer = 128
		zone.collision_mask = 2
		zone.monitoring = true
		zone.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var zshape := RectangleShape2D.new()
		zshape.size = Vector2(22.0, 22.0)
		col.shape = zshape
		zone.add_child(col)
		add_child(zone)
		_interact_zone = zone


func interact(_player: Node = null) -> void:
	chest_interacted.emit(self)
	if opened:
		return
	if locked:
		if is_inside_tree():
			var audio := get_node_or_null("/root/AudioManager")
			if audio != null and audio.has_method(&"play_sfx"):
				audio.play_sfx(&"SFX_DOOR_LOCKED")
			var gs := get_node_or_null("/root/GameState")
			if gs != null and gs.has_method(&"emit_status"):
				gs.emit_status(locked_message)
		return

	opened = true
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)

	var granted: Array = []
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			for item_id in item_ids:
				if item_id != &"":
					if gs.has_method(&"grant_item"):
						gs.grant_item(item_id, 1)
					granted.append(item_id)
			if gold_amount > 0:
				if gs.has_method(&"add_gold"):
					gs.add_gold(gold_amount)
				granted.append(&"CON_GOLD_COIN")
			if flag_name != &"" and gs.has_method(&"set_flag"):
				gs.set_flag(flag_name, true)
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_CHEST_OPEN")
			audio.play_sfx(&"SFX_ITEM_PICKUP")

	chest_opened.emit(chest_id, granted)


func unlock_chest() -> void:
	locked = false


func set_opened_silent() -> void:
	opened = true
	locked = false
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
