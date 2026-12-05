class_name DoorStairs
extends Area2D

signal room_transition_requested(target_room: StringName, spawn_marker: StringName)

@export var direction: StringName = &"DOWN"
@export var target_room: StringName = &""
@export var spawn_marker: StringName = &""

var _collision: CollisionShape2D = null
var _cooldown: float = 0.45


func _ready() -> void:
	collision_layer = 128
	collision_mask = 2
	monitoring = true
	monitorable = true
	_ensure_nodes()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _ensure_nodes() -> void:
	_collision = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _collision == null:
		_collision = CollisionShape2D.new()
		_collision.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(32.0, 16.0)
		_collision.shape = shape
		add_child(_collision)


func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)


func _on_body_entered(body: Node2D) -> void:
	if _cooldown > 0.0 or body == null:
		return
	if body.name != &"PLR_HERO" and (body.collision_layer & 2) == 0:
		return
	_cooldown = 0.45
	room_transition_requested.emit(target_room, spawn_marker)
