class_name EnemyWardenKnight
extends CharacterBody2D

signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	IDLE,
	CHASE,
	TELEGRAPH_SWEEP,
	SWEEP,
	SWEEP_RECOVER,
	TELEGRAPH_SLAM,
	SLAM,
	SLAM_RECOVER,
	FIRE_STAGGER,
	DEAD,
}

const SPRITE_FRAMES_PATH := "res://resources/animations/ENM_WARDEN_KNIGHT.tres"
const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const HIT_SPARK_FRAMES := preload("res://resources/animations/VFX_HIT_SPARK.tres")

const MOVE_SPEED := 52.0
const SWEEP_WINDUP := 0.55
const SWEEP_DURATION := 0.22
const SWEEP_RECOVER_DURATION := 0.40
const SWEEP_REACH := 32.0
const SWEEP_HALF_ANGLE_COS := 0.34202 # cos(70 deg) -> 140 deg cone
const SWEEP_DAMAGE := 3

const SLAM_WINDUP := 0.70
const SLAM_LUNGE_DISTANCE := 28.0
const SLAM_DURATION := 0.20
const SLAM_LUNGE_SPEED := SLAM_LUNGE_DISTANCE / SLAM_DURATION
const SLAM_RECOVER_DURATION := 0.80
const SLAM_DAMAGE := 4
const FIRE_STAGGER_DURATION := 1.00

const BASE_AGGRO_RANGE := 160.0
const SHADOW_CLOAK_AGGRO_RANGE := 120.0
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"ENM_WARDEN_KNIGHT"

var max_hp: int = 24
var hp: int = 24
var contact_damage: int = 2
var applies_toxin: bool = false
var state: State = State.IDLE
var hitstop_timer: float = 0.0

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hitbox: Area2D = null
var _hitbox_shape: CollisionShape2D = null
var _hurtbox: Area2D = null
var _facing_dir: Vector2 = Vector2.LEFT
var _state_timer: float = 0.0
var _contact_cooldown: float = 0.0
var _attack_hit_applied: bool = false
var _use_slam_next: bool = false
var _block_anim_timer: float = 0.0
var _hurt_flash_timer: float = 0.0
var _slam_ring_radius: float = 0.0


func _ready() -> void:
	add_to_group(&"enemies")
	add_to_group(&"undead")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_ensure_nodes()
	_play_anim(&"idle")


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if _sprite == null:
		_sprite = AnimatedSprite2D.new()
		_sprite.name = "AnimatedSprite2D"
		add_child(_sprite)
	if _sprite.sprite_frames == null and ResourceLoader.exists(SPRITE_FRAMES_PATH):
		_sprite.sprite_frames = load(SPRITE_FRAMES_PATH) as SpriteFrames

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		_body_collider.position = Vector2(0.0, 4.0)
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(18.0, 18.0)
		_body_collider.shape = bshape
		add_child(_body_collider)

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
		col.position = Vector2(0.0, 2.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(18.0, 18.0)
		col.shape = shape
		hb.add_child(col)
		add_child(hb)
		_hitbox = hb
	_hitbox_shape = _hitbox.get_node_or_null("CollisionShape2D") as CollisionShape2D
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
		col.position = Vector2(0.0, 2.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(22.0, 22.0)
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
	if _block_anim_timer > 0.0:
		_block_anim_timer = maxf(0.0, _block_anim_timer - delta)
	if _hurt_flash_timer > 0.0:
		_hurt_flash_timer = maxf(0.0, _hurt_flash_timer - delta)
		if _hurt_flash_timer <= 0.0 and _sprite != null:
			_sprite.modulate = Color.WHITE

	var player := _find_player()
	var aggro_range := _get_aggro_range()

	match state:
		State.IDLE:
			velocity = Vector2.ZERO
			contact_damage = 2
			_play_anim(&"block" if _block_anim_timer > 0.0 else &"idle")
			if player != null and global_position.distance_to(player.global_position) <= aggro_range:
				state = State.CHASE

		State.CHASE:
			contact_damage = 2
			if player == null:
				state = State.IDLE
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist > aggro_range * 1.4:
					state = State.IDLE
				else:
					if dist > 0.01:
						_facing_dir = to_player.normalized()
						_update_facing(_facing_dir.x)
					var trigger_range := 46.0 if _use_slam_next else 34.0
					if dist <= trigger_range:
						if _use_slam_next:
							_enter_telegraph_slam()
						else:
							_enter_telegraph_sweep()
						_use_slam_next = not _use_slam_next
					else:
						velocity = _facing_dir * MOVE_SPEED
						_play_anim(&"block" if _block_anim_timer > 0.0 else &"move")
						move_and_slide()

		State.TELEGRAPH_SWEEP:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null and _hurt_flash_timer <= 0.0:
				var pulse := 0.5 + 0.5 * sin((SWEEP_WINDUP - _state_timer) * 22.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.35, 1.35, 1.45, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.SWEEP
				_state_timer = SWEEP_DURATION
				_attack_hit_applied = false
				contact_damage = SWEEP_DAMAGE
				_set_attack_hitbox(true, SWEEP_REACH)
				_play_anim(&"sweep")

		State.SWEEP:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if not _attack_hit_applied and player != null:
				var to_p := player.global_position - global_position
				if to_p.length() <= SWEEP_REACH + 8.0 and (to_p.length() < 1.0 or _facing_dir.dot(to_p.normalized()) >= SWEEP_HALF_ANGLE_COS):
					_deal_attack_damage(player, SWEEP_DAMAGE)
			if _state_timer <= 0.0:
				_set_attack_hitbox(false)
				contact_damage = 2
				state = State.SWEEP_RECOVER
				_state_timer = SWEEP_RECOVER_DURATION
				_play_anim(&"idle")

		State.SWEEP_RECOVER:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE

		State.TELEGRAPH_SLAM:
			velocity = Vector2.ZERO
			_state_timer -= delta
			_slam_ring_radius = lerpf(6.0, 26.0, clampf(1.0 - (_state_timer / SLAM_WINDUP), 0.0, 1.0))
			queue_redraw()
			if _sprite != null and _hurt_flash_timer <= 0.0:
				var pulse := 0.5 + 0.5 * sin((SLAM_WINDUP - _state_timer) * 20.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.4, 1.1, 0.7, 1.0), pulse)
			if _state_timer <= 0.0:
				_slam_ring_radius = 0.0
				queue_redraw()
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.SLAM
				_state_timer = SLAM_DURATION
				_attack_hit_applied = false
				contact_damage = SLAM_DAMAGE
				_set_attack_hitbox(true, 28.0)
				_play_anim(&"slam")

		State.SLAM:
			velocity = _facing_dir * SLAM_LUNGE_SPEED
			move_and_slide()
			_state_timer -= delta
			if not _attack_hit_applied and player != null:
				if global_position.distance_to(player.global_position) <= 32.0:
					_deal_attack_damage(player, SLAM_DAMAGE)
			if _state_timer <= 0.0:
				velocity = Vector2.ZERO
				_set_attack_hitbox(false)
				contact_damage = 2
				var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
				if vfx_script != null and vfx_script.has_method(&"spawn"):
					vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position + _facing_dir * 12.0, &"play")
				state = State.SLAM_RECOVER
				_state_timer = SLAM_RECOVER_DURATION
				_play_anim(&"idle")

		State.SLAM_RECOVER:
			velocity = Vector2.ZERO
			contact_damage = 2
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE

		State.FIRE_STAGGER:
			velocity = Vector2.ZERO
			contact_damage = 2
			_state_timer -= delta
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.CHASE
				_play_anim(&"idle")

	_check_overlapping_player()


func _draw() -> void:
	if state == State.TELEGRAPH_SLAM and _slam_ring_radius > 0.0:
		draw_arc(Vector2(0.0, 4.0), _slam_ring_radius, 0.0, TAU, 24, Color(0.95, 0.65, 0.25, 0.8), 1.5)


func _enter_telegraph_sweep() -> void:
	state = State.TELEGRAPH_SWEEP
	_state_timer = SWEEP_WINDUP
	velocity = Vector2.ZERO
	_play_anim(&"telegraph_sweep")


func _enter_telegraph_slam() -> void:
	state = State.TELEGRAPH_SLAM
	_state_timer = SLAM_WINDUP
	velocity = Vector2.ZERO
	_slam_ring_radius = 6.0
	queue_redraw()
	_play_anim(&"telegraph_slam")


func _set_attack_hitbox(active: bool, reach: float = 24.0) -> void:
	if _hitbox == null:
		return
	if active:
		_hitbox.position = _facing_dir * (reach * 0.45)
		if _hitbox_shape != null and _hitbox_shape.shape is RectangleShape2D:
			(_hitbox_shape.shape as RectangleShape2D).size = Vector2(reach, reach)
	else:
		_hitbox.position = Vector2.ZERO
		if _hitbox_shape != null and _hitbox_shape.shape is RectangleShape2D:
			(_hitbox_shape.shape as RectangleShape2D).size = Vector2(18.0, 18.0)


func _is_shield_up() -> bool:
	return state in [State.IDLE, State.CHASE, State.TELEGRAPH_SWEEP, State.SWEEP_RECOVER, State.TELEGRAPH_SLAM]


func _is_frontal_hit(source_pos: Vector2) -> bool:
	if source_pos == Vector2.ZERO:
		return true
	var to_src := source_pos - global_position
	if to_src.length_squared() < 0.001:
		return true
	return _facing_dir.normalized().dot(to_src.normalized()) > 0.15


func _get_aggro_range() -> float:
	var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
	if gs != null and gs.has_method(&"has_item") and gs.has_item(&"REL_SHADOW_CLOAK"):
		return SHADOW_CLOAK_AGGRO_RANGE
	return BASE_AGGRO_RANGE


func _play_anim(anim_name: StringName) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var target_anim := anim_name
	if not _sprite.sprite_frames.has_animation(target_anim):
		if _sprite.sprite_frames.has_animation(&"idle"):
			target_anim = &"idle"
		else:
			return
	if _sprite.animation != target_anim or not _sprite.is_playing():
		_sprite.play(target_anim)


func _update_facing(vx: float) -> void:
	if _sprite != null and absf(vx) > 0.1:
		_sprite.flip_h = vx < 0.0


func _find_player() -> Node2D:
	var parent_node := get_parent()
	if parent_node != null:
		var hero := parent_node.get_node_or_null("PLR_HERO") as Node2D
		if hero != null:
			return hero
	return get_tree().get_first_node_in_group(&"player") as Node2D if is_inside_tree() else null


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
	var dmg := contact_damage
	if state == State.SWEEP:
		dmg = SWEEP_DAMAGE
	elif state == State.SLAM:
		dmg = SLAM_DAMAGE
	_deal_attack_damage(player, dmg)


func _deal_attack_damage(player: Node, dmg: int) -> void:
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
			var damaged: bool = player.take_damage(dmg, global_position, false, self)
			if damaged:
				_contact_cooldown = 0.50
				_attack_hit_applied = true
	elif guard_result == &"guard_break":
		if player.has_method(&"apply_guard_break_damage"):
			player.apply_guard_break_damage(dmg, global_position)
		_contact_cooldown = 0.45
		_attack_hit_applied = true
	else:
		_contact_cooldown = 0.45
		_attack_hit_applied = true


func take_damage(amount: int, source_pos: Vector2 = Vector2.ZERO, damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD:
		return false

	if damage_type == &"fire":
		hp = maxi(0, hp - amount)
		hitstop_timer = HITSTOP_DURATION
		_slam_ring_radius = 0.0
		queue_redraw()
		_set_attack_hitbox(false)
		if hp <= 0:
			_die()
			return true
		if is_inside_tree():
			var audio := get_node_or_null("/root/AudioManager")
			if audio != null and audio.has_method(&"play_sfx"):
				audio.play_sfx(&"SFX_ENEMY_HIT")
		state = State.FIRE_STAGGER
		_state_timer = FIRE_STAGGER_DURATION
		_hurt_flash_timer = 0.20
		if _sprite != null:
			_sprite.modulate = Color(1.6, 0.85, 0.45, 1.0)
		_play_anim(&"fire_stagger")
		return true

	if _is_shield_up() and _is_frontal_hit(source_pos):
		_block_anim_timer = 0.22
		_play_anim(&"block")
		if is_inside_tree():
			var audio := get_node_or_null("/root/AudioManager")
			if audio != null and audio.has_method(&"play_sfx"):
				audio.play_sfx(&"SFX_SHIELD_BLOCK")
		var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
		if vfx_script != null and vfx_script.has_method(&"spawn"):
			vfx_script.spawn(_get_vfx_parent(), HIT_SPARK_FRAMES, global_position + _facing_dir * 10.0, &"play")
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
	_hurt_flash_timer = 0.14
	if _sprite != null:
		_sprite.modulate = Color(1.6, 0.55, 0.55, 1.0)
	return true


func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	_slam_ring_radius = 0.0
	queue_redraw()
	_set_attack_hitbox(false)
	if _body_collider != null:
		_body_collider.set_deferred("disabled", true)
	if _hitbox != null:
		_hitbox.set_deferred("monitoring", false)
		_hitbox.set_deferred("monitorable", false)
	if _hurtbox != null:
		_hurtbox.set_deferred("monitoring", false)
		_hurtbox.set_deferred("monitorable", false)

	if is_inside_tree():
		var gs := get_node_or_null("/root/GameState")
		if gs != null and gs.has_method(&"set_flag"):
			gs.set_flag(&"R12_warden_defeated", true)
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_ENEMY_DIE")

	_spawn_death_poof()
	_spawn_drop()
	enemy_defeated.emit(enemy_id, global_position)

	if _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"hurt_die"):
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
	var parent_node := get_parent()
	if parent_node == null:
		return

	var key_pickup: Area2D = pickup_script.new()
	key_pickup.position = position
	key_pickup.setup(&"KEY_SILVER_RELIQUARY", 1)
	parent_node.add_child.call_deferred(key_pickup)

	var gold_pickup: Area2D = pickup_script.new()
	gold_pickup.position = position + Vector2(12.0, 0.0)
	gold_pickup.setup(&"CON_GOLD_COIN", 15)
	parent_node.add_child.call_deferred(gold_pickup)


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
