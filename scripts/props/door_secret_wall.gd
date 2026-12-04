class_name DoorSecretWall
extends StaticBody2D

signal secret_wall_shattered(target_room: StringName)
signal room_transition_requested(target_room: StringName, spawn_marker: StringName)

const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const SHIMMER_ORIGIN := Vector2(160.0, 8.0)
const SHIMMER_RADIUS := 36.0
const COLOR_SHIMMER_AMBER := Color(0.960784, 0.780392, 0.258824, 0.35)
const COLOR_SHIMMER_GOLD := Color(1.0, 0.941176, 0.541176, 0.85)

@export var target_room: StringName = &"R13"
@export var spawn_marker: StringName = &"VaultSpawn"

var shattered: bool = false
var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _shatter_detector: Area2D = null
var _shatter_collider: CollisionShape2D = null
var _transition_trigger: Area2D = null
var _shimmer_overlay: Sprite2D = null
var _shimmer_time: float = 0.0
var _transition_cooldown: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	_ensure_child_nodes()


func _ensure_child_nodes() -> void:
	_shatter_detector = get_node_or_null("ShatterDetector") as Area2D
	if _shatter_detector == null:
		var det := Area2D.new()
		det.name = "ShatterDetector"
		det.position = Vector2(0, 8)
		det.collision_layer = 64
		det.collision_mask = 8
		det.monitoring = true
		det.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(32, 18)
		col.shape = shape
		det.add_child(col)
		add_child(det)
		_shatter_detector = det
		_shatter_collider = col
	else:
		_shatter_collider = _shatter_detector.get_node_or_null("CollisionShape2D") as CollisionShape2D

	_transition_trigger = get_node_or_null("TransitionTrigger") as Area2D
	if _transition_trigger == null:
		var trig := Area2D.new()
		trig.name = "TransitionTrigger"
		trig.position = Vector2(0, 4)
		trig.collision_layer = 128
		trig.collision_mask = 2
		trig.monitoring = shattered
		trig.monitorable = shattered
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(32, 16)
		col.shape = shape
		trig.add_child(col)
		add_child(trig)
		_transition_trigger = trig
	if not _transition_trigger.body_entered.is_connected(_on_transition_body_entered):
		_transition_trigger.body_entered.connect(_on_transition_body_entered)

	_shimmer_overlay = get_node_or_null("ShimmerOverlay") as Sprite2D
	if _shimmer_overlay == null:
		var ov := Sprite2D.new()
		ov.name = "ShimmerOverlay"
		if _sprite != null:
			ov.texture = _sprite.texture
		ov.region_enabled = true
		ov.region_rect = Rect2(0, 0, 32, 32)
		ov.modulate = Color(1.0, 0.941176, 0.541176, 0.0)
		ov.visible = false
		ov.z_index = 1
		add_child(ov)
		_shimmer_overlay = ov


func _physics_process(delta: float) -> void:
	if _transition_cooldown > 0.0:
		_transition_cooldown = maxf(0.0, _transition_cooldown - delta)
	_update_shimmer(delta)


func _update_shimmer(delta: float) -> void:
	if _shimmer_overlay == null:
		return
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	var has_lantern: bool = gs != null and gs.has_method(&"has_item") and gs.has_item(&"WPN_CRYPT_LANTERN")
	if shattered or not has_lantern:
		_shimmer_overlay.visible = false
		_shimmer_overlay.modulate.a = 0.0
		return
	var player := _find_player()
	if player != null and player.global_position.distance_to(SHIMMER_ORIGIN) <= SHIMMER_RADIUS:
		_shimmer_time += delta * 6.0
		var pulse := 0.5 + 0.5 * sin(_shimmer_time)
		_shimmer_overlay.visible = true
		_shimmer_overlay.modulate = COLOR_SHIMMER_AMBER.lerp(COLOR_SHIMMER_GOLD, pulse)
	else:
		_shimmer_overlay.visible = false
		_shimmer_overlay.modulate.a = 0.0


func _find_player() -> Node2D:
	var parent_node := get_parent()
	if parent_node != null:
		var hero := parent_node.get_node_or_null("PLR_HERO") as Node2D
		if hero != null:
			return hero
	return get_tree().get_first_node_in_group(&"player") as Node2D


func take_damage(_amount: int = 1, _source_pos: Vector2 = Vector2.ZERO, _damage_type: StringName = &"physical") -> bool:
	return shatter()


func shatter() -> bool:
	if shattered:
		return false
	shattered = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(32, 0, 32, 32)
	if _body_collider != null:
		_body_collider.set_deferred("disabled", true)
	if _shatter_detector != null:
		_shatter_detector.set_deferred("monitoring", false)
		_shatter_detector.set_deferred("monitorable", false)
	if _shatter_collider != null:
		_shatter_collider.set_deferred("disabled", true)
	if _transition_trigger != null:
		_transition_trigger.set_deferred("monitoring", true)
		_transition_trigger.set_deferred("monitorable", true)
	if _shimmer_overlay != null:
		_shimmer_overlay.visible = false
		_shimmer_overlay.modulate.a = 0.0

	_spawn_shatter_vfx()
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_SWORD_HIT")
			audio.play_sfx(&"SFX_PUZZLE_SOLVED")
	secret_wall_shattered.emit(target_room)
	return true


func set_shattered_silent() -> void:
	shattered = true
	if _sprite == null:
		_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite != null:
		_sprite.region_enabled = true
		_sprite.region_rect = Rect2(32, 0, 32, 32)
	if _body_collider == null:
		_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider != null:
		_body_collider.disabled = true
	if _shatter_detector != null:
		_shatter_detector.monitoring = false
		_shatter_detector.monitorable = false
	if _shatter_collider != null:
		_shatter_collider.disabled = true
	if _transition_trigger != null:
		_transition_trigger.monitoring = true
		_transition_trigger.monitorable = true
	if _shimmer_overlay != null:
		_shimmer_overlay.visible = false
		_shimmer_overlay.modulate.a = 0.0


func _spawn_shatter_vfx() -> void:
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script == null or not vfx_script.has_method(&"spawn"):
		return
	var vfx_parent := _get_vfx_parent()
	vfx_script.spawn(vfx_parent, DUST_PUFF_FRAMES, Vector2(152, 8))
	vfx_script.spawn(vfx_parent, DUST_PUFF_FRAMES, Vector2(168, 8))


func _get_vfx_parent() -> Node:
	var parent_node := get_parent()
	if parent_node != null:
		var room_node := parent_node.get_parent()
		if room_node != null:
			var vfx_layer := room_node.get_node_or_null("LightingVFXLayer")
			if vfx_layer != null:
				return vfx_layer
		return parent_node
	return self


func _on_transition_body_entered(body: Node2D) -> void:
	if not shattered or _transition_cooldown > 0.0 or body == null:
		return
	if body.name != &"PLR_HERO" and (body.collision_layer & 2) == 0:
		return
	_transition_cooldown = 0.4
	room_transition_requested.emit(target_room, spawn_marker)
