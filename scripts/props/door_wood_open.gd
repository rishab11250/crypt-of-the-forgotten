class_name DoorWoodOpen
extends Area2D

signal room_transition_requested(target_room: StringName, spawn_marker: StringName)

@export var target_room: StringName = &"R08"
@export var spawn_marker: StringName = &"ReliquaryLanding"

var _cooldown: float = 0.0


func _ready() -> void:
	collision_layer = 128
	collision_mask = 2
	monitoring = true
	monitorable = true
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)


func _on_body_entered(body: Node2D) -> void:
	if _cooldown > 0.0 or body == null:
		return
	if body.name != &"PLR_HERO" and (body.collision_layer & 2) == 0:
		return
	_cooldown = 0.3
	room_transition_requested.emit(target_room, spawn_marker)
