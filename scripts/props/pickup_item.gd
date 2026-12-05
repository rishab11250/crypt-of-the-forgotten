class_name PickupItem
extends Area2D

@export var item_id: StringName = &"CON_GOLD_COIN"
@export var amount: int = 1
@export var flag_name: StringName = &""

var _sprite: Sprite2D = null
var _collision: CollisionShape2D = null
var _collected: bool = false


func _init() -> void:
	collision_layer = 128
	collision_mask = 2
	monitoring = true
	monitorable = true


func _ready() -> void:
	collision_layer = 128
	collision_mask = 2
	monitoring = true
	monitorable = true
	_ensure_nodes()
	_refresh_visual()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func setup(p_item_id: StringName, p_amount: int = 1, p_flag_name: StringName = &"") -> void:
	item_id = p_item_id
	amount = p_amount
	if p_flag_name != &"":
		flag_name = p_flag_name
	_ensure_nodes()
	_refresh_visual()


func _ensure_nodes() -> void:
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
		if _sprite == null:
			_sprite = Sprite2D.new()
			_sprite.name = "Sprite2D"
			add_child(_sprite)
	if _collision == null:
		_collision = get_node_or_null("CollisionShape2D") as CollisionShape2D
		if _collision == null:
			_collision = CollisionShape2D.new()
			_collision.name = "CollisionShape2D"
			var shape := RectangleShape2D.new()
			shape.size = Vector2(12, 12)
			_collision.shape = shape
			add_child(_collision)


func _refresh_visual() -> void:
	if _sprite == null or item_id == &"":
		return
	var tex_path := "res://assets/items/%s.png" % String(item_id)
	if ResourceLoader.exists(tex_path):
		_sprite.texture = load(tex_path) as Texture2D


func _on_body_entered(body: Node2D) -> void:
	if _collected or body == null:
		return
	if body.name != &"PLR_HERO" and (body.collision_layer & 2) == 0:
		return
	_collect()


func _collect() -> void:
	if _collected:
		return
	_collected = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null:
			if item_id == &"CON_GOLD_COIN":
				gs.add_gold(amount)
			else:
				gs.grant_item(item_id, amount)
			if flag_name != &"" and gs.has_method(&"set_flag"):
				gs.set_flag(flag_name, true)
			if item_id == &"KEY_SILVER_RELIQUARY" and gs.has_method(&"set_flag"):
				gs.set_flag(&"R12_silver_key_collected", true)
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_ITEM_PICKUP")
	queue_free()
