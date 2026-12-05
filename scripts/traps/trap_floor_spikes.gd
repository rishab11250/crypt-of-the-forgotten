class_name TrapFloorSpikes
extends Area2D

const IDLE_END := 1.50
const WARN_END := 2.00
const CYCLE_TOTAL := 3.20
const DAMAGE := 2
const HIT_COOLDOWN := 0.50

@export var cycle_offset: float = 0.0

var _sprite: AnimatedSprite2D = null
var _collision: CollisionShape2D = null
var _cycle_time: float = 0.0
var _current_anim: StringName = &""
var _hit_cooldown: float = 0.0
var _was_active: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	z_index = -1

	_ensure_nodes()
	_cycle_time = fposmod(cycle_offset, CYCLE_TOTAL)
	_was_active = _cycle_time >= WARN_END
	_update_visual_state(true)


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite == null:
		_sprite = AnimatedSprite2D.new()
		_sprite.name = "AnimatedSprite2D"
		add_child(_sprite)
	if _sprite.sprite_frames == null:
		var frames_path := "res://resources/animations/TRP_FLOOR_SPIKES.tres"
		if ResourceLoader.exists(frames_path):
			_sprite.sprite_frames = load(frames_path) as SpriteFrames

	_collision = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _collision == null:
		_collision = CollisionShape2D.new()
		_collision.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14.0, 14.0)
		_collision.shape = shape
		add_child(_collision)


func _physics_process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown = maxf(0.0, _hit_cooldown - delta)

	_cycle_time += delta
	if _cycle_time >= CYCLE_TOTAL:
		_cycle_time = fmod(_cycle_time, CYCLE_TOTAL)
		_was_active = false

	_update_visual_state(false)

	if _cycle_time >= WARN_END and _hit_cooldown <= 0.0:
		_check_player_overlap()


func _update_visual_state(silent: bool) -> void:
	if _cycle_time < IDLE_END:
		_play_anim(&"idle")
		_was_active = false
	elif _cycle_time < WARN_END:
		_play_anim(&"warning")
		_was_active = false
	else:
		_play_anim(&"active")
		if not _was_active:
			_was_active = true
			if not silent and is_inside_tree():
				var audio := get_node_or_null("/root/AudioManager")
				if audio != null and audio.has_method(&"play_sfx"):
					audio.play_sfx(&"SFX_TRAP_TRIGGER")


func _play_anim(anim_name: StringName) -> void:
	if _sprite == null or _current_anim == anim_name:
		return
	_current_anim = anim_name
	if _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(anim_name):
		_sprite.play(anim_name)


func _check_player_overlap() -> void:
	for body in get_overlapping_bodies():
		if body == null:
			continue
		if body.name == &"PLR_HERO" or (body is CollisionObject2D and (body.collision_layer & 2) != 0):
			if _is_shadow_cloak_dodge_active(body):
				return
			if body.has_method(&"take_damage"):
				var dealt: bool = bool(body.take_damage(DAMAGE, global_position, false, self))
				if dealt:
					_hit_cooldown = HIT_COOLDOWN
			return


func _is_shadow_cloak_dodge_active(player: Node) -> bool:
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	var has_cloak: bool = gs != null and gs.has_method(&"has_item") and bool(gs.has_item(&"REL_SHADOW_CLOAK"))
	if not has_cloak:
		return false
	var st: Variant = player.get(&"state")
	return st != null and int(st) == 6
