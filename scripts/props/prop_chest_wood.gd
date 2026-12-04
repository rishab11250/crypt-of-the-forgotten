class_name PropChestWood
extends StaticBody2D

signal chest_opened(chest_id: StringName, contents: Array)

@export var chest_id: StringName = &"R09_chest"

var opened: bool = false
var _sprite: Sprite2D = null
var _interact_zone: Area2D = null


class ChestInteractZone extends Area2D:
	var owner_chest: Node = null

	func interact(player: Node = null) -> void:
		if owner_chest != null and owner_chest.has_method(&"interact"):
			owner_chest.interact(player)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	_ensure_interact_zone()


func _ensure_interact_zone() -> void:
	_interact_zone = get_node_or_null("InteractZone") as Area2D
	if _interact_zone == null:
		var zone := ChestInteractZone.new()
		zone.name = "InteractZone"
		zone.owner_chest = self
		zone.collision_layer = 128
		zone.collision_mask = 2
		zone.monitoring = true
		zone.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(20, 20)
		col.shape = shape
		zone.add_child(col)
		add_child(zone)
		_interact_zone = zone


func interact(_player: Node = null) -> void:
	if opened:
		return
	opened = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			gs.grant_item(&"CON_ANCIENT_SHARD", 1)
			gs.add_gold(20)
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_CHEST_OPEN")
			audio.play_sfx(&"SFX_ITEM_PICKUP")
	chest_opened.emit(chest_id, [&"CON_ANCIENT_SHARD", &"CON_GOLD_COIN"])


func set_opened_silent() -> void:
	opened = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(16, 0, 16, 16)
