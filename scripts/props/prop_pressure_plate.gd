class_name PropPressurePlate
extends Node2D

signal plate_state_changed(plate_node: Node, is_pressed: bool)

const PLATE_TEXTURE := preload("res://assets/props/PRP_PRESSURE_PLATE.png")
const SNAP_RADIUS_PX := 4.0

var pressed: bool = false
var _sprite: Sprite2D = null
var _silent_init: bool = true


func _ready() -> void:
	z_index = -1
	_ensure_nodes()
	if not pressed:
		_check_blocks(true)
	_silent_init = false


func set_pressed_silent(val: bool = true) -> void:
	pressed = val
	_ensure_nodes()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = PLATE_TEXTURE
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(16, 0, 16, 16) if pressed else Rect2(0, 0, 16, 16)


func _physics_process(_delta: float) -> void:
	_check_blocks(_silent_init)


func _check_blocks(silent: bool) -> void:
	var any_over := false
	if is_inside_tree():
		for block in get_tree().get_nodes_in_group(&"push_blocks"):
			if block == null or not is_instance_valid(block):
				continue
			if bool(block.get(&"is_sliding")):
				continue
			if block is Node2D and block.global_position.distance_to(global_position) <= SNAP_RADIUS_PX:
				any_over = true
				break
	if any_over != pressed:
		pressed = any_over
		if _sprite != null:
			_sprite.region_enabled = true
			_sprite.region_rect = Rect2(16, 0, 16, 16) if pressed else Rect2(0, 0, 16, 16)
		if pressed and not silent and is_inside_tree():
			var audio := get_node_or_null("/root/AudioManager")
			if audio != null and audio.has_method(&"play_sfx"):
				audio.play_sfx(&"SFX_UI_SELECT")
		plate_state_changed.emit(self, pressed)
