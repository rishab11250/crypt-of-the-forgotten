class_name EnemyGargoyle
extends CharacterBody2D

signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	DORMANT,
	WAKE,
	CHASE,
	TELEGRAPH,
	SWOOP,
	STUN,
	RECOVER,
	HURT,
	DEAD,
}

const SPRITE_FRAMES_PATH := "res://resources/animations/ENM_GARGOYLE.tres"
const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const HOVER_SPEED := 54.0
const SWOOP_SPEED := 150.0
const SWOOP_DURATION := 0.55
const WAKE_DURATION := 0.60
const TELEGRAPH_DURATION := 0.55
const WALL_STUN_DURATION := 0.65
const RECOVER_DURATION := 0.55
const HURT_DURATION := 0.18
const WAKE_TRIGGER_RANGE := 56.0
const BASE_AGGRO_RANGE := 160.0
const SHADOW_CLOAK_AGGRO_RANGE := 120.0
const SWOOP_TRIGGER_RANGE := 88.0
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"ENM_GARGOYLE"
@export var start_dormant: bool = true

var max_hp: int = 10
var hp: int = 10
var contact_damage: int = 3
var applies_toxin: bool = false
var state: State = State.DORMANT
var hitstop_timer: float = 0.0

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hitbox: Area2D = null
var _hurtbox: Area2D = null
var _state_timer: float = 0.0
var _swoop_dir: Vector2 = Vector2.LEFT
var _knockback_vel: Vector2 = Vector2.ZERO
var _contact_cooldown: float = 0.0


func _ready() -> void:
	add_to_group(&"enemies")
	collision_layer = 4
	collision_mask = 1
	hp = max_hp
	_ensure_nodes()
	if start_dormant:
		state = State.DORMANT
		_set_hitbox_active(false)
		_play_anim(&"dormant")
	else:
		state = State.CHASE
		_set_hitbox_active(true)
		_play_anim(&"idle")


func is_dormant() -> bool:
	return state == State.DORMANT


func wake_ambush() -> void:
	if state != State.DORMANT:
		return
	state = State.WAKE
	_state_timer = WAKE_DURATION
	velocity = Vector2.ZERO
	_play_anim(&"wake")
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script != null and vfx_script.has_method(&"spawn"):
		vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position + Vector2(0.0, 4.0), &"play")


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
		_body_collider.position = Vector2(0.0, 2.0)
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(14.0, 14.0)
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
		col.position = Vector2(0.0, 1.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(16.0, 14.0)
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
		col.position = Vector2(0.0, 1.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(18.0, 16.0)
		col.shape = shape
		hurt.add_child(col)
		add_child(hurt)
		_hurtbox = hurt


func _set_hitbox_active(active: bool) -> void:
	if _hitbox != null:
		_hitbox.monitoring = active
		_hitbox.monitorable = active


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
		State.DORMANT:
			velocity = Vector2.ZERO
			if player != null and global_position.distance_to(player.global_position) <= WAKE_TRIGGER_RANGE:
				wake_ambush()
			return

		State.WAKE:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				_set_hitbox_active(true)
				state = State.CHASE
				_play_anim(&"idle")

		State.CHASE:
			if player == null:
				velocity = Vector2.ZERO
				_play_anim(&"idle")
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist > aggro_range * 1.4:
					velocity = Vector2.ZERO
					_play_anim(&"idle")
				elif dist <= SWOOP_TRIGGER_RANGE:
					_enter_telegraph(to_player)
				else:
					velocity = to_player.normalized() * HOVER_SPEED
					_play_anim(&"move")
					_update_facing(velocity.x)
					move_and_slide()

		State.TELEGRAPH:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null:
				var pulse := 0.5 + 0.5 * sin((TELEGRAPH_DURATION - _state_timer) * 24.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.45, 0.55, 0.55, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.SWOOP
				_state_timer = SWOOP_DURATION
				_contact_cooldown = 0.0
				_play_anim(&"swoop")

		State.SWOOP:
			velocity = _swoop_dir * SWOOP_SPEED
			_update_facing(velocity.x)
			move_and_slide()
			_state_timer -= delta
			if is_on_wall() or get_slide_collision_count() > 0:
				velocity = Vector2.ZERO
				state = State.STUN
				_state_timer = WALL_STUN_DURATION
				_play_anim(&"stun")
				var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
				if vfx_script != null and vfx_script.has_method(&"spawn"):
					vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position, &"play")
				if is_inside_tree():
					var audio := get_node_or_null("/root/AudioManager")
					if audio != null and audio.has_method(&"play_sfx"):
						audio.play_sfx(&"SFX_ENEMY_HIT")
			elif _state_timer <= 0.0:
				velocity = Vector2.ZERO
				state = State.RECOVER
				_state_timer = RECOVER_DURATION
				_play_anim(&"idle")

		State.STUN:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE
				_play_anim(&"idle")

		State.RECOVER:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE
				_play_anim(&"idle")

		State.HURT:
			velocity = _knockback_vel
			_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 340.0 * delta)
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.CHASE
				_play_anim(&"idle")

	_check_overlapping_player()


func _enter_telegraph(to_player: Vector2) -> void:
	state = State.TELEGRAPH
	_state_timer = TELEGRAPH_DURATION
	velocity = Vector2.ZERO
	_swoop_dir = to_player.normalized() if to_player.length() > 0.01 else Vector2.LEFT
	_update_facing(_swoop_dir.x)
	_play_anim(&"telegraph")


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
	if state == State.DEAD or state == State.DORMANT or state == State.WAKE or _contact_cooldown > 0.0 or area == null:
		return
	var target := area.get_parent()
	if target != null and (target.name == &"PLR_HERO" or target.has_method(&"try_parry_or_block")):
		_resolve_player_contact(target)


func _check_overlapping_player() -> void:
	if state == State.DEAD or state == State.DORMANT or state == State.WAKE or _contact_cooldown > 0.0 or _hitbox == null or not _hitbox.monitoring:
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
			var damaged: bool = player.take_damage(contact_damage, global_position, false, self)
			if damaged:
				_contact_cooldown = 0.50
	elif guard_result == &"guard_break":
		if player.has_method(&"apply_guard_break_damage"):
			player.apply_guard_break_damage(contact_damage, global_position)
		_contact_cooldown = 0.45
	else:
		_contact_cooldown = 0.45


func take_damage(amount: int, source_pos: Vector2 = Vector2.ZERO, _damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD or state == State.DORMANT:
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
	if state == State.STUN or state == State.WAKE:
		if _sprite != null:
			_sprite.modulate = Color(1.6, 0.55, 0.55, 1.0)
			var tw := create_tween()
			tw.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
		return true

	state = State.HURT
	_state_timer = HURT_DURATION
	var kb_dir := (global_position - source_pos).normalized() if source_pos != Vector2.ZERO else Vector2.LEFT
	if kb_dir == Vector2.ZERO:
		kb_dir = Vector2.LEFT
	_knockback_vel = kb_dir * 65.0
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

	var gold_pickup: Area2D = pickup_script.new()
	gold_pickup.position = position
	gold_pickup.setup(&"CON_GOLD_COIN", randi_range(6, 8))
	parent_node.add_child.call_deferred(gold_pickup)

	if randf() < 0.25:
		var mana_pickup: Area2D = pickup_script.new()
		mana_pickup.position = position + Vector2(10.0, 0.0)
		mana_pickup.setup(&"CON_MANA_FLASK", 1)
		parent_node.add_child.call_deferred(mana_pickup)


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
