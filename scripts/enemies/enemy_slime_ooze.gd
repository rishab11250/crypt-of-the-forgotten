class_name EnemySlimeOoze
extends CharacterBody2D

signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	PATROL,
	CHASE,
	TELEGRAPH,
	LUNGE,
	RECOVER,
	HURT,
	DEAD,
}

const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const PATROL_SPEED := 32.0
const CHASE_SPEED := 32.0
const LUNGE_SPEED := 110.0
const LUNGE_DISTANCE := 36.0
const LUNGE_DURATION := LUNGE_DISTANCE / LUNGE_SPEED
const TELEGRAPH_DURATION := 0.50
const RECOVER_DURATION := 0.45
const HURT_DURATION := 0.20
const BASE_AGGRO_RANGE := 96.0
const SHADOW_CLOAK_AGGRO_RANGE := 72.0
const LUNGE_TRIGGER_RANGE := 40.0
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"ENM_SLIME_OOZE"
@export var patrol_start: Vector2 = Vector2.ZERO
@export var patrol_end: Vector2 = Vector2.ZERO

var max_hp: int = 6
var hp: int = 6
var contact_damage: int = 2
var applies_toxin: bool = true
var state: State = State.PATROL
var hitstop_timer: float = 0.0

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hitbox: Area2D = null
var _hurtbox: Area2D = null
var _patrol_target: Vector2 = Vector2.ZERO
var _state_timer: float = 0.0
var _lunge_dir: Vector2 = Vector2.RIGHT
var _knockback_vel: Vector2 = Vector2.ZERO
var _contact_cooldown: float = 0.0


func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if patrol_start == Vector2.ZERO and patrol_end == Vector2.ZERO:
		patrol_start = position + Vector2(-16.0, 0.0)
		patrol_end = position + Vector2(32.0, 0.0)
	_patrol_target = patrol_end
	_ensure_combat_areas()
	if _sprite != null:
		_sprite.play(&"idle")


func _ensure_combat_areas() -> void:
	_hitbox = get_node_or_null("Hitbox") as Area2D
	if _hitbox == null:
		var hb := Area2D.new()
		hb.name = "Hitbox"
		hb.collision_layer = 32
		hb.collision_mask = 16
		hb.monitoring = true
		hb.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		col.position = Vector2(0, 2)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 10)
		col.shape = shape
		hb.add_child(col)
		add_child(hb)
		_hitbox = hb
	if not _hitbox.area_entered.is_connected(_on_hitbox_area_entered):
		_hitbox.area_entered.connect(_on_hitbox_area_entered)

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
		shape.size = Vector2(14, 12)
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

	if _contact_cooldown > 0.0:
		_contact_cooldown = maxf(0.0, _contact_cooldown - delta)

	var player := _find_player()
	var aggro_range := _get_aggro_range()

	match state:
		State.PATROL:
			var to_target := _patrol_target - position
			if to_target.length() <= 4.0:
				_patrol_target = patrol_start if _patrol_target.distance_to(patrol_end) < 1.0 else patrol_end
				to_target = _patrol_target - position
			velocity = to_target.normalized() * PATROL_SPEED if to_target.length() > 0.5 else Vector2.ZERO
			_update_facing(velocity.x)
			move_and_slide()
			if is_on_wall() and velocity.length() > 0.0:
				_patrol_target = patrol_start if _patrol_target.distance_to(patrol_end) < 1.0 else patrol_end
			if player != null and global_position.distance_to(player.global_position) <= aggro_range:
				state = State.CHASE

		State.CHASE:
			if player == null:
				state = State.PATROL
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist > aggro_range * 1.35:
					state = State.PATROL
				elif dist <= LUNGE_TRIGGER_RANGE:
					_enter_telegraph(to_player)
				else:
					velocity = to_player.normalized() * CHASE_SPEED
					_update_facing(velocity.x)
					move_and_slide()

		State.TELEGRAPH:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null:
				var pulse := 0.5 + 0.5 * sin((TELEGRAPH_DURATION - _state_timer) * 24.0)
				_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(1.2, 1.5, 0.7, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.LUNGE
				_state_timer = LUNGE_DURATION
				_contact_cooldown = 0.0

		State.LUNGE:
			velocity = _lunge_dir * LUNGE_SPEED
			_update_facing(velocity.x)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				velocity = Vector2.ZERO
				state = State.RECOVER
				_state_timer = RECOVER_DURATION
				if _sprite != null:
					_sprite.play(&"idle")

		State.RECOVER:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				if player != null and global_position.distance_to(player.global_position) <= aggro_range:
					state = State.CHASE
				else:
					state = State.PATROL

		State.HURT:
			velocity = _knockback_vel
			_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 320.0 * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
					_sprite.play(&"idle")
				if player != null and global_position.distance_to(player.global_position) <= aggro_range:
					state = State.CHASE
				else:
					state = State.PATROL

	_check_overlapping_player()


func _enter_telegraph(to_player: Vector2) -> void:
	state = State.TELEGRAPH
	_state_timer = TELEGRAPH_DURATION
	velocity = Vector2.ZERO
	_lunge_dir = to_player.normalized() if to_player.length() > 0.01 else Vector2.LEFT
	_update_facing(_lunge_dir.x)
	if _sprite != null:
		_sprite.play(&"telegraph_lunge")


func _get_aggro_range() -> float:
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null and gs.has_method(&"has_item") and gs.has_item(&"REL_SHADOW_CLOAK"):
		return SHADOW_CLOAK_AGGRO_RANGE
	return BASE_AGGRO_RANGE


func _update_facing(vx: float) -> void:
	if _sprite != null and absf(vx) > 0.1:
		_sprite.flip_h = vx < 0.0


func _find_player() -> Node2D:
	var parent_node := get_parent()
	if parent_node != null:
		var hero := parent_node.get_node_or_null("PLR_HERO") as Node2D
		if hero != null:
			return hero
	return get_tree().get_first_node_in_group(&"player") as Node2D


func _on_hitbox_area_entered(area: Area2D) -> void:
	if state == State.DEAD or _contact_cooldown > 0.0 or area == null:
		return
	var target := area.get_parent()
	if target != null and (target.name == &"PLR_HERO" or target.has_method(&"try_parry_or_block")):
		_resolve_player_contact(target)


func _check_overlapping_player() -> void:
	if state == State.DEAD or _contact_cooldown > 0.0 or _hitbox == null:
		return
	for area in _hitbox.get_overlapping_areas():
		var target := area.get_parent()
		if target != null and (target.name == &"PLR_HERO" or target.has_method(&"try_parry_or_block")):
			_resolve_player_contact(target)
			return


func _resolve_player_contact(player: Node) -> void:
	if "invuln_timer" in player and float(player.get(&"invuln_timer")) > 0.0:
		return
	if "hurt_grace_timer" in player and float(player.get(&"hurt_grace_timer")) > 0.0:
		return
	if "state" in player and int(player.get(&"state")) == 9:
		return
	var guard_result: StringName = &"none"
	if player.has_method(&"try_parry_or_block"):
		guard_result = player.try_parry_or_block(global_position, null)
	if guard_result == &"none":
		if player.has_method(&"take_damage"):
			var damaged: bool = player.take_damage(2, global_position, true, self)
			if damaged:
				_contact_cooldown = 0.50
	elif guard_result == &"guard_break":
		if player.has_method(&"apply_guard_break_damage"):
			player.apply_guard_break_damage(2, global_position)
		_contact_cooldown = 0.45
	else:
		_contact_cooldown = 0.45


func take_damage(amount: int, source_pos: Vector2 = Vector2.ZERO, damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD:
		return false
	var final_damage := amount * 2 if damage_type == &"fire" else amount
	hp = maxi(0, hp - final_damage)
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
	if _hitbox != null:
		_hitbox.set_deferred("monitoring", false)
		_hitbox.set_deferred("monitorable", false)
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
	var pickup_script := load("res://scripts/props/pickup_item.gd")
	if pickup_script == null:
		return
	var pickup: Area2D = pickup_script.new()
	pickup.position = position
	if randf() < 0.35:
		pickup.setup(&"CON_ANTIDOTE_HERB", 1)
	else:
		pickup.setup(&"CON_GOLD_COIN", randi_range(2, 3))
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
