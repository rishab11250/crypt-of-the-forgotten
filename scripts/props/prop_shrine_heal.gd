class_name PropShrineHeal
extends StaticBody2D

signal shrine_activated(shrine_node: Node)

@export var shrine_id: StringName = &"R03_shrine"

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _interact_zone: Area2D = null


class ShrineInteractZone extends Area2D:
	var owner_shrine: Node = null

	func interact(player: Node = null) -> void:
		if owner_shrine != null and owner_shrine.has_method(&"interact"):
			owner_shrine.interact(player)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite == null:
		_sprite = AnimatedSprite2D.new()
		_sprite.name = "AnimatedSprite2D"
		add_child(_sprite)
	if _sprite.sprite_frames == null:
		var frames_path := "res://resources/animations/PRP_SHRINE_HEAL.tres"
		if ResourceLoader.exists(frames_path):
			_sprite.sprite_frames = load(frames_path) as SpriteFrames
	if _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"idle"):
		_sprite.play(&"idle")

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28.0, 28.0)
		_body_collider.shape = shape
		add_child(_body_collider)

	_interact_zone = get_node_or_null("InteractZone") as Area2D
	if _interact_zone == null:
		var zone := ShrineInteractZone.new()
		zone.name = "InteractZone"
		zone.owner_shrine = self
		zone.collision_layer = 128
		zone.collision_mask = 2
		zone.monitoring = true
		zone.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var zshape := RectangleShape2D.new()
		zshape.size = Vector2(36.0, 36.0)
		col.shape = zshape
		zone.add_child(col)
		add_child(zone)
		_interact_zone = zone


func interact(_player: Node = null) -> void:
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_UI_SELECT")
	shrine_activated.emit(self)
