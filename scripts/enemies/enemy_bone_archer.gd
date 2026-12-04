class_name EnemyBoneArcher
extends CharacterBody2D

signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	IDLE,
	REPOSITION,
	TELEGRAPH,
	SHOOT,
	RECOVER,
	HURT,
	DEAD,
}

const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const MOVE_SPEED := 40.0
const ARROW_SPEED := 140.0
const ARROW_DAMAGE := 2
const PREFERRED_MIN_RANGE := 64.0
const PREFERRED_MAX_RANGE := 120.0
const RETREAT_RANGE := 40.0
const TELEGRAPH_DURATION := 0.65
const RECOVER_DURATION := 0.60
const HURT_DURATION := 0.20
const BASE_AGGRO_RANGE := 160.0
const SHADOW_CLOAK_AGGRO_RANGE := 120.0
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"ENM_BONE_ARCHER"
@export var patrol_start: Vector2 = Vector2.ZERO
@export var patrol_end: Vector2 = Vector2.ZERO

var max_hp: int = 4
var hp: int = 4
var state: State = State.IDLE
var hitstop_timer: float = 0.0

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hurtbox: Area2D = null
var _patrol_target: Vector2 = Vector2.ZERO
var _state_timer: float = 0.0
var _aim_dir: Vector2 = Vector2.LEFT
var _knockback_vel: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if patrol_start == Vector2.ZERO and patrol_end == Vector2.ZERO:
		patrol_start = position + Vector2(-16.0, 0.0)
		patrol_end = position + Vector2(16.0, 0.0)
	_patrol_target = patrol_end
	_ensure_hurtbox()
	if _sprite != null:
		_sprite.play(&"idle")


func _ensure_hurtbox() -> void:
	_hurtbox = get_node_or_null("Hurtbox") as Area2D
	if _hurtbox == null:
		var hurt := Area2D.new()
		hurt.name = "Hurtbox"
		hurt.collision_layer = 64
		hurt.collision_mask = 8
		hurt.monitoring = true
		hurt.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		col.position = Vector2(0, 1)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 14)
		col.shape = shape
		hurt.add_child(col)
		add_child(hurt)
		_hurtbox = hurt


func _physics_process(delta: float) -> void:
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		return
	if state == State.DEAD:
		return

	var player := _find_player()
	var aggro_range := _get_aggro_range()

	match state:
		State.IDLE:
			if player != null and global_position.distance_to(player.global_position) <= aggro_range:
				state = State.REPOSITION
			else:
				_patrol_step()

		State.REPOSITION:
			if player == null or global_position.distance_to(player.global_position) > aggro_range * 1.25:
				state = State.IDLE
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist < RETREAT_RANGE:
					var away := -to_player.normalized() if dist > 0.01 else Vector2.RIGHT
					velocity = away * MOVE_SPEED
					_play_anim(&"move")
					_update_facing(to_player.x)
					move_and_slide()
				elif dist > PREFERRED_MAX_RANGE:
					velocity = to_player.normalized() * MOVE_SPEED
					_play_anim(&"move")
					_update_facing(to_player.x)
					move_and_slide()
				elif dist < PREFERRED_MIN_RANGE:
					var away_mid := -to_player.normalized()
					velocity = away_mid * MOVE_SPEED
					_play_anim(&"move")
					_update_facing(to_player.x)
					move_and_slide()
					if is_on_wall():
						_enter_telegraph(to_player)
				else:
					_enter_telegraph(to_player)

		State.TELEGRAPH:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null:
				var glint := 0.5 + 0.5 * sin((TELEGRAPH_DURATION - _state_timer) * 20.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.25, 1.18, 0.72, 1.0), glint)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.SHOOT
				_shoot_arrow()
				state = State.RECOVER
				_state_timer = RECOVER_DURATION
				_play_anim(&"idle")

		State.SHOOT:
			_shoot_arrow()
			state = State.RECOVER
			_state_timer = RECOVER_DURATION
			_play_anim(&"idle")

		State.RECOVER:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				if player != null and global_position.distance_to(player.global_position) <= aggro_range:
					state = State.REPOSITION
				else:
					state = State.IDLE

		State.HURT:
			velocity = _knockback_vel
			_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 320.0 * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				_play_anim(&"idle")
				if player != null and global_position.distance_to(player.global_position) <= aggro_range:
					state = State.REPOSITION
				else:
					state = State.IDLE


func _patrol_step() -> void:
	var to_target := _patrol_target - position
	if to_target.length() <= 4.0:
		_patrol_target = patrol_start if _patrol_target.distance_to(patrol_end) < 1.0 else patrol_end
		to_target = _patrol_target - position
	if to_target.length() > 0.5:
		velocity = to_target.normalized() * MOVE_SPEED
		_play_anim(&"move")
		_update_facing(velocity.x)
	else:
		velocity = Vector2.ZERO
		_play_anim(&"idle")
	move_and_slide()
	if is_on_wall() and velocity.length() > 0.0:
		_patrol_target = patrol_start if _patrol_target.distance_to(patrol_end) < 1.0 else patrol_end


func _enter_telegraph(to_player: Vector2) -> void:
	state = State.TELEGRAPH
	_state_timer = TELEGRAPH_DURATION
	velocity = Vector2.ZERO
	_aim_dir = to_player.normalized() if to_player.length() > 0.01 else Vector2.LEFT
	_update_facing(_aim_dir.x)
	_play_anim(&"telegraph_shoot")


func _shoot_arrow() -> void:
	var proj_script := load("res://scripts/combat/projectile.gd")
	if proj_script == null:
		return
	var proj: Area2D = proj_script.new()
	var spawn_pos := global_position + _aim_dir * 10.0
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child(proj)
	else:
		add_sibling(proj)
	proj.global_position = spawn_pos
	var frames: SpriteFrames = _sprite.sprite_frames if _sprite != null else load("res://resources/animations/ENM_BONE_ARCHER.tres")
	proj.setup(_aim_dir, ARROW_SPEED, ARROW_DAMAGE, frames, &"arrow_projectile", self)
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_BONE_ARROW")


func _get_aggro_range() -> float:
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null and gs.has_method(&"has_item") and gs.has_item(&"REL_SHADOW_CLOAK"):
		return SHADOW_CLOAK_AGGRO_RANGE
	return BASE_AGGRO_RANGE


func _play_anim(anim_name: StringName) -> void:
	if _sprite != null and _sprite.animation != anim_name:
		_sprite.play(anim_name)


func _update_facing(dir_x: float) -> void:
	if _sprite != null and absf(dir_x) > 0.1:
		_sprite.flip_h = dir_x < 0.0


func _find_player() -> Node2D:
	var parent_node := get_parent()
	if parent_node != null:
		var hero := parent_node.get_node_or_null("PLR_HERO") as Node2D
		if hero != null:
			return hero
	return get_tree().get_first_node_in_group(&"player") as Node2D


func take_damage(amount: int, source_pos: Vector2 = Vector2.ZERO, _damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD:
		return false
	hp = maxi(0, hp - amount)
	hitstop_timer = HITSTOP_DURATION

	if hp <= 0:
		_die()
		return true

	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_ENEMY_HIT")
	state = State.HURT
	_state_timer = HURT_DURATION
	var kb_dir := (global_position - source_pos).normalized()
	if kb_dir == Vector2.ZERO:
		kb_dir = Vector2.LEFT
	_knockback_vel = kb_dir * 80.0
	if _sprite != null:
		_sprite.modulate = Color(1.6, 0.55, 0.55, 1.0)
	return true


func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	if _body_collider != null:
		_body_collider.set_deferred("disabled", true)
	if _hurtbox != null:
		_hurtbox.set_deferred("monitoring", false)
		_hurtbox.set_deferred("monitorable", false)

	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_ENEMY_DIE")
	_spawn_death_poof()
	_spawn_drop()
	enemy_defeated.emit(enemy_id, global_position)

	if _sprite != null:
		_sprite.modulate = Color.WHITE
		_sprite.play(&"hurt_die")
		if not _sprite.animation_finished.is_connected(_on_death_anim_finished):
			_sprite.animation_finished.connect(_on_death_anim_finished, CONNECT_ONE_SHOT)
	else:
		queue_free()


func _on_death_anim_finished() -> void:
	queue_free()


func _spawn_death_poof() -> void:
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script != null and vfx_script.has_method(&"spawn"):
		vfx_script.spawn(_get_vfx_parent(), DEATH_POOF_FRAMES, global_position)


func _spawn_drop() -> void:
	if randf() >= 0.75:
		return
	var pickup_script := load("res://scripts/props/pickup_item.gd")
	if pickup_script == null:
		return
	var pickup: Area2D = pickup_script.new()
	pickup.position = position
	pickup.setup(&"CON_GOLD_COIN", randi_range(3, 5))
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child.call_deferred(pickup)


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
