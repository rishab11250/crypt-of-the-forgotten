class_name TrapDartWall
extends StaticBody2D

const CYCLE_IDLE_END := 1.70
const CYCLE_WARN_END := 2.10
const CYCLE_TOTAL := 2.20
const DART_SPEED := 140.0
const DART_DAMAGE := 2

@export var fire_direction: Vector2 = Vector2.RIGHT
@export var cycle_offset: float = 0.0

var _sprite: AnimatedSprite2D = null
var _cycle_time: float = 0.0
var _fired_this_cycle: bool = false
var _current_anim: StringName = &""


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite != null:
		_sprite.flip_h = fire_direction.x < 0.0
		_play_anim(&"idle")
	_cycle_time = fposmod(cycle_offset, CYCLE_TOTAL)
	_fired_this_cycle = _cycle_time >= CYCLE_WARN_END


func _physics_process(delta: float) -> void:
	_cycle_time += delta
	if _cycle_time >= CYCLE_TOTAL:
		_cycle_time = fmod(_cycle_time, CYCLE_TOTAL)
		_fired_this_cycle = false

	if _cycle_time < CYCLE_IDLE_END:
		_play_anim(&"idle")
	elif _cycle_time < CYCLE_WARN_END:
		_play_anim(&"warning")
	else:
		_play_anim(&"fire")
		if not _fired_this_cycle:
			_fired_this_cycle = true
			_fire_dart()


func _play_anim(anim_name: StringName) -> void:
	if _sprite == null or _current_anim == anim_name:
		return
	_current_anim = anim_name
	_sprite.play(anim_name)


func _fire_dart() -> void:
	var dir := fire_direction.normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	var proj_script := load("res://scripts/combat/projectile.gd")
	if proj_script == null:
		return
	var proj: Area2D = proj_script.new()
	var spawn_pos := global_position + dir * 12.0
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child(proj)
	else:
		add_sibling(proj)
	proj.global_position = spawn_pos
	var frames: SpriteFrames = _sprite.sprite_frames if _sprite != null else load("res://resources/animations/TRP_DART_WALL.tres")
	proj.setup(dir, DART_SPEED, DART_DAMAGE, frames, &"dart_projectile", self)
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_TRAP_TRIGGER")
