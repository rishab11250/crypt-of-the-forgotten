class_name PlayerHero
extends CharacterBody2D

signal health_changed(current_hp: int, max_hp: int)
signal stamina_changed(current_sta: float, max_sta: float)
signal mana_changed(current_mp: int, max_mp: int)
signal toxin_state_changed(active: bool, immune_remaining: float)
signal guard_broken()
signal player_died()
signal push_block_contact(block: Node, dir: Vector2)

enum State {
	IDLE,
	MOVE,
	ATTACK,
	CHARGE_HOLD,
	SPIN_ATTACK,
	LANTERN_FLARE,
	DODGE_ROLL,
	GUARD,
	HURT,
	DEAD,
}

const MOVE_SPEED := 96.0
const GUARD_MOVE_SPEED := 48.0
const CHARGE_MOVE_SPEED := 48.0
const ROLL_DISTANCE := 44.0
const ROLL_DURATION := 0.28
const ROLL_SPEED := ROLL_DISTANCE / ROLL_DURATION
const ROLL_IFRAMES := 0.18
const ROLL_IFRAMES_CLOAK := 0.26
const ROLL_COST := 25.0

const ATTACK_DURATION := 0.28
const LONGSWORD_ATTACK_DURATION := 0.26
const ATTACK_ACTIVE_WINDOW := 0.14
const CHARGE_THRESHOLD := 0.45
const SPIN_DURATION := 0.28
const SPIN_ACTIVE_WINDOW := 0.16
const SPIN_COST := 30.0

const FLARE_DURATION := 0.24
const FLARE_ACTIVE_WINDOW := 0.14
const FLARE_COST := 15
const FLARE_DISCOUNT_COST := 10
const FLARE_RADIUS := 48.0
const EMBER_BOLT_COST := 20
const EMBER_BOLT_SPEED := 160.0
const EMBER_BOLT_DAMAGE := 5
const HEAL_VIAL_AMOUNT := 6
const MANA_FLASK_AMOUNT := 40
const PUSH_BLOCK_CONTACT_TIME := 0.20

const PARRY_WINDOW := 0.18
const BLOCK_COST := 15.0
const GUARD_BREAK_DURATION := 0.50

const STAMINA_REGEN_RATE := 35.0
const STAMINA_REGEN_DELAY := 0.40

const HURT_DURATION := 0.22
const HURT_GRACE_DURATION := 0.75
const KNOCKBACK_DIST := 12.0
const HITSTOP_DURATION := 0.04
const DEATH_RESPAWN_DELAY := 0.65

const TOXIN_TICK_INTERVAL := 2.5
const TOXIN_MAX_TICKS := 3
const POISON_IMMUNE_DURATION := 15.0
const STEP_SFX_INTERVAL := 0.28
const CHECKPOINT_POS := Vector2(296.0, 112.0)

const LAYER_PLAYER_HITBOX := 8
const LAYER_PLAYER_HURTBOX := 16
const LAYER_ENEMY_HITBOX := 32
const LAYER_ENEMY_HURTBOX := 64
const LAYER_INTERACTABLE := 128

const VFX_SLASH_ARC_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_SLASH_ARC.tres")
const VFX_HIT_SPARK_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_HIT_SPARK.tres")
const VFX_DUST_PUFF_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_DUST_PUFF.tres")
const VFX_TORCH_FLAME_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_TORCH_FLAME.tres")
const VFX_DEATH_POOF_FRAMES: SpriteFrames = preload("res://resources/animations/VFX_DEATH_POOF.tres")
const VFX_ONESHOT := preload("res://scripts/vfx/vfx_oneshot.gd")
const PROJECTILE_SCRIPT := preload("res://scripts/combat/projectile.gd")

var state: State = State.IDLE
var hp: int = 16
var max_hp: int = 16
var mp: int = 60
var max_mp: int = 60
var stamina: float = 100.0
var max_stamina: float = 100.0

var toxin_active: bool = false
var poison_immune_timer: float = 0.0
var hitstop_timer: float = 0.0
var invuln_timer: float = 0.0
var hurt_grace_timer: float = 0.0
var facing_dir: Vector2 = Vector2.LEFT

var _facing_suffix: StringName = &"side"
var _state_timer: float = 0.0
var _active_hitbox_timer: float = 0.0
var _stamina_regen_delay: float = 0.0
var _attack_hold_time: float = 0.0
var _attack_holding: bool = false
var _charge_ready: bool = false
var _parry_timer: float = 0.0
var _block_cooldown: float = 0.0
var _step_sfx_timer: float = 0.0
var _toxin_ticks_remaining: int = 0
var _toxin_tick_timer: float = 0.0
var _roll_dir: Vector2 = Vector2.LEFT
var _knockback_vel: Vector2 = Vector2.ZERO
var _current_attack_damage: int = 2
var _current_attack_mp_gain: int = 2
var _hit_targets_this_attack: Array[Node] = []
var _hit_targets_this_flare: Array[Node] = []
var _was_in_hitstop: bool = false
var _syncing_gamestate: bool = false
var _death_handled: bool = false
var _push_target: Node = null
var _push_dir: Vector2 = Vector2.ZERO
var _push_timer: float = 0.0

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
var _attack_hitbox: Area2D = null
var _attack_shape: CollisionShape2D = null
var _flare_hitbox: Area2D = null
var _hurtbox: Area2D = null
var _hurtbox_shape: CollisionShape2D = null
var _guard_arc: Area2D = null
var _guard_shape: CollisionShape2D = null
var _interact_sensor: Area2D = null


func _ready() -> void:
	add_to_group(&"player")
	collision_layer = 2
	collision_mask = 1

	_ensure_helper_areas()
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_signal(&"stats_changed"):
		if not gs.is_connected(&"stats_changed", _on_gamestate_stats_changed):
			gs.connect(&"stats_changed", _on_gamestate_stats_changed)
	sync_from_gamestate()

	facing_dir = Vector2.LEFT
	_facing_suffix = &"side"
	if _sprite != null:
		_sprite.flip_h = true
		_play_anim(&"idle_side")

	_emit_all_hud_signals()


func sync_from_gamestate() -> void:
	if _syncing_gamestate:
		return
	_sync_from_gamestate()
	_emit_all_hud_signals()


func _on_gamestate_stats_changed(_hp: int, _max_hp: int, _mp: int, _max_mp: int, _sta: float, _max_sta: float) -> void:
	if _syncing_gamestate:
		return
	sync_from_gamestate()


func _physics_process(delta: float) -> void:
	if hitstop_timer > 0.0:
		hitstop_timer = maxf(0.0, hitstop_timer - delta)
		_was_in_hitstop = true
		if _sprite != null and _sprite.is_playing():
			_sprite.pause()
		return
	elif _was_in_hitstop:
		_was_in_hitstop = false
		if _sprite != null and state != State.DEAD:
			_sprite.play()

	_update_timers(delta)

	match state:
		State.IDLE, State.MOVE:
			_process_idle_move(delta)
		State.ATTACK, State.SPIN_ATTACK:
			_process_melee_attack(delta)
		State.CHARGE_HOLD:
			_process_charge_hold(delta)
		State.LANTERN_FLARE:
			_process_lantern_flare(delta)
		State.DODGE_ROLL:
			_process_dodge_roll(delta)
		State.GUARD:
			_process_guard(delta)
		State.HURT:
			_process_hurt(delta)
		State.DEAD:
			_process_dead(delta)


func _update_timers(delta: float) -> void:
	if invuln_timer > 0.0:
		invuln_timer = maxf(0.0, invuln_timer - delta)

	if hurt_grace_timer > 0.0:
		hurt_grace_timer = maxf(0.0, hurt_grace_timer - delta)
		if _sprite != null:
			_sprite.visible = int(hurt_grace_timer * 16.0) % 2 == 0
		if hurt_grace_timer <= 0.0 and _sprite != null:
			_sprite.visible = true

	var should_disable_hurtbox := (invuln_timer > 0.0) or (hurt_grace_timer > 0.0) or (state == State.DEAD)
	_set_hurtbox_enabled(not should_disable_hurtbox)

	if _block_cooldown > 0.0:
		_block_cooldown = maxf(0.0, _block_cooldown - delta)

	if _stamina_regen_delay > 0.0:
		_stamina_regen_delay = maxf(0.0, _stamina_regen_delay - delta)
	elif state in [State.IDLE, State.MOVE, State.CHARGE_HOLD, State.GUARD] and stamina < max_stamina:
		stamina = minf(max_stamina, stamina + STAMINA_REGEN_RATE * delta)
		_sync_gamestate_stats()
		stamina_changed.emit(stamina, max_stamina)

	if poison_immune_timer > 0.0:
		poison_immune_timer = maxf(0.0, poison_immune_timer - delta)
		_sync_gamestate_stats()
		if poison_immune_timer <= 0.0:
			toxin_state_changed.emit(toxin_active, 0.0)

	if toxin_active and state != State.DEAD:
		_toxin_tick_timer -= delta
		if _toxin_tick_timer <= 0.0:
			_toxin_tick_timer += TOXIN_TICK_INTERVAL
			_toxin_ticks_remaining -= 1
			var new_hp := maxi(1, hp - 1)
			if new_hp != hp:
				hp = new_hp
				_sync_gamestate_stats()
				health_changed.emit(hp, max_hp)
				_play_sfx(&"SFX_PLAYER_HURT")
			if _toxin_ticks_remaining <= 0:
				toxin_active = false
				_sync_gamestate_stats()
				toxin_state_changed.emit(false, poison_immune_timer)


func _process_idle_move(delta: float) -> void:
	if Input.is_action_just_pressed(&"use_heal_vial"):
		use_heal_vial()

	if Input.is_action_just_pressed(&"use_mana_flask"):
		use_mana_flask()

	if Input.is_action_just_pressed(&"use_herb"):
		use_antidote_herb()

	if Input.is_action_just_pressed(&"toggle_skill"):
		_toggle_slot1_skill()

	if Input.is_action_just_pressed(&"interact"):
		_try_interact()

	if Input.is_action_just_pressed(&"dodge") and stamina >= ROLL_COST:
		_reset_push_contact()
		_start_dodge_roll()
		return

	if Input.is_action_just_pressed(&"attack"):
		_reset_push_contact()
		_attack_holding = true
		_attack_hold_time = 0.0
		_charge_ready = false
		_start_normal_attack()
		return

	if Input.is_action_just_pressed(&"lantern_flare"):
		if _start_lantern_flare():
			_reset_push_contact()
			return

	if Input.is_action_pressed(&"guard") and _has_item(&"SHD_IRON_BUCKLER"):
		_reset_push_contact()
		_start_guard()
		return

	var input_vec := _get_move_vector()
	if input_vec.length_squared() > 0.001:
		state = State.MOVE
		_update_facing(input_vec)
		velocity = input_vec * MOVE_SPEED
		move_and_slide()
		_check_push_block_contact(delta, input_vec)
		_play_anim(StringName("walk_" + String(_facing_suffix)))
		_step_sfx_timer -= delta
		if _step_sfx_timer <= 0.0:
			_step_sfx_timer = STEP_SFX_INTERVAL
			_play_sfx(&"SFX_PLAYER_STEP", 0.05)
	else:
		state = State.IDLE
		velocity = Vector2.ZERO
		_step_sfx_timer = 0.0
		_reset_push_contact()
		_play_anim(StringName("idle_" + String(_facing_suffix)))


func _process_melee_attack(delta: float) -> void:
	_state_timer -= delta
	if _active_hitbox_timer > 0.0:
		_active_hitbox_timer -= delta
		_scan_attack_overlaps()
		if _active_hitbox_timer <= 0.0:
			_attack_hitbox.monitoring = false

	if _attack_holding:
		if Input.is_action_pressed(&"attack"):
			_attack_hold_time += delta
		else:
			_attack_holding = false

	velocity = Vector2.ZERO

	if _state_timer <= 0.0:
		_attack_hitbox.monitoring = false
		if state == State.ATTACK and _attack_holding and Input.is_action_pressed(&"attack"):
			_start_charge_hold()
		else:
			_attack_holding = false
			_charge_ready = false
			state = State.IDLE


func _process_charge_hold(delta: float) -> void:
	if Input.is_action_just_pressed(&"dodge") and stamina >= ROLL_COST:
		_attack_holding = false
		_charge_ready = false
		_sprite.modulate = Color.WHITE
		_start_dodge_roll()
		return

	if Input.is_action_pressed(&"attack"):
		_attack_hold_time += delta
		if not _charge_ready and _attack_hold_time >= CHARGE_THRESHOLD:
			_charge_ready = true

		if _charge_ready and _sprite != null:
			var pulse := 0.5 + 0.5 * sin(_attack_hold_time * 20.0)
			_sprite.modulate = Color(1.0, 1.0, 0.7 + 0.3 * pulse, 1.0)

		var input_vec := _get_move_vector()
		velocity = input_vec * CHARGE_MOVE_SPEED
		if input_vec.length_squared() > 0.001:
			move_and_slide()
		_play_anim(&"spin_charge")
	else:
		_attack_holding = false
		if _sprite != null:
			_sprite.modulate = Color.WHITE
		if _charge_ready:
			_charge_ready = false
			if stamina >= SPIN_COST:
				_start_spin_attack()
			else:
				_start_normal_attack()
		else:
			state = State.IDLE


func _process_lantern_flare(delta: float) -> void:
	_state_timer -= delta
	if _active_hitbox_timer > 0.0:
		_active_hitbox_timer -= delta
		_scan_flare_overlaps()
		if _active_hitbox_timer <= 0.0:
			_flare_hitbox.monitoring = false

	velocity = Vector2.ZERO
	if _state_timer <= 0.0:
		_flare_hitbox.monitoring = false
		state = State.IDLE


func _process_dodge_roll(delta: float) -> void:
	_state_timer -= delta
	velocity = _roll_dir * ROLL_SPEED
	move_and_slide()
	if _state_timer <= 0.0:
		velocity = Vector2.ZERO
		state = State.IDLE


func _process_guard(delta: float) -> void:
	if not Input.is_action_pressed(&"guard") or not _has_item(&"SHD_IRON_BUCKLER"):
		_guard_arc.monitoring = false
		_guard_arc.monitorable = false
		state = State.IDLE
		return

	_parry_timer += delta
	_position_guard_arc()

	var input_vec := _get_move_vector()
	if input_vec.length_squared() > 0.001:
		velocity = input_vec * GUARD_MOVE_SPEED
		move_and_slide()
		_step_sfx_timer -= delta
		if _step_sfx_timer <= 0.0:
			_step_sfx_timer = STEP_SFX_INTERVAL * 1.4
			_play_sfx(&"SFX_PLAYER_STEP", 0.05)
	else:
		velocity = Vector2.ZERO

	_play_anim(&"guard")


func _process_hurt(delta: float) -> void:
	_state_timer -= delta
	if _knockback_vel.length_squared() > 0.01:
		velocity = _knockback_vel
		move_and_slide()
	else:
		velocity = Vector2.ZERO
	if _state_timer <= 0.0:
		_knockback_vel = Vector2.ZERO
		velocity = Vector2.ZERO
		state = State.IDLE


func _process_dead(delta: float) -> void:
	_state_timer -= delta
	velocity = Vector2.ZERO
	if _state_timer <= 0.0 and not _death_handled:
		_death_handled = true
		var gs := get_node_or_null("/root/GameState")
		if gs != null and "vertical_slice_mode" in gs and bool(gs.vertical_slice_mode):
			respawn_at_checkpoint()
		else:
			player_died.emit()


func _start_normal_attack() -> void:
	var is_longsword := _get_equipped_weapon() == &"WPN_RUNED_LONGSWORD"
	var bonus_dmg := _get_bonus_sword_damage()
	state = State.ATTACK
	_state_timer = LONGSWORD_ATTACK_DURATION if is_longsword else ATTACK_DURATION
	_active_hitbox_timer = ATTACK_ACTIVE_WINDOW
	_current_attack_damage = (4 if is_longsword else 2) + bonus_dmg
	_current_attack_mp_gain = 2
	_hit_targets_this_attack.clear()

	var card := _cardinal_dir(facing_dir)
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26.0, 26.0) if is_longsword else Vector2(20.0, 20.0)
	_attack_shape.shape = rect
	_attack_hitbox.position = card * (14.0 if is_longsword else 12.0)
	_attack_hitbox.monitoring = true

	_play_anim(StringName("attack_" + String(_facing_suffix)))
	_play_sfx(&"SFX_SWORD_SWING", 0.04)

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		VFX_ONESHOT.spawn(vfx_parent, VFX_SLASH_ARC_FRAMES, global_position + card * (14.0 if is_longsword else 12.0), &"play", card.angle(), false)


func _start_charge_hold() -> void:
	state = State.CHARGE_HOLD
	velocity = Vector2.ZERO
	_play_anim(&"spin_charge")


func _start_spin_attack() -> void:
	var is_longsword := _get_equipped_weapon() == &"WPN_RUNED_LONGSWORD"
	var bonus_dmg := _get_bonus_sword_damage()
	stamina = maxf(0.0, stamina - SPIN_COST)
	_stamina_regen_delay = STAMINA_REGEN_DELAY
	_sync_gamestate_stats()
	stamina_changed.emit(stamina, max_stamina)

	state = State.SPIN_ATTACK
	_state_timer = SPIN_DURATION
	_active_hitbox_timer = SPIN_ACTIVE_WINDOW
	_current_attack_damage = (6 if is_longsword else 3) + bonus_dmg
	_current_attack_mp_gain = 4
	_hit_targets_this_attack.clear()

	var circle := CircleShape2D.new()
	circle.radius = 26.0 if is_longsword else 24.0
	_attack_shape.shape = circle
	_attack_hitbox.position = Vector2.ZERO
	_attack_hitbox.monitoring = true

	if _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"spin_attack"):
		_play_anim(&"spin_attack")
	else:
		_play_anim(StringName("attack_" + String(_facing_suffix)))
	_play_sfx(&"SFX_SWORD_SWING", -0.05)

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		for angle in [0.0, PI * 0.5, PI, -PI * 0.5]:
			var offset := Vector2.from_angle(angle) * 14.0
			VFX_ONESHOT.spawn(vfx_parent, VFX_SLASH_ARC_FRAMES, global_position + offset, &"play", angle, false)


func _start_lantern_flare() -> bool:
	var gs := get_node_or_null("/root/GameState")
	var active_skill: StringName = StringName(gs.active_slot1_skill) if (gs != null and "active_slot1_skill" in gs) else &"WPN_CRYPT_LANTERN"

	if active_skill == &"REL_EMBER_RING" and _has_item(&"REL_EMBER_RING"):
		if mp < EMBER_BOLT_COST:
			return false
		mp -= EMBER_BOLT_COST
		_sync_gamestate_stats()
		mana_changed.emit(mp, max_mp)

		state = State.LANTERN_FLARE
		_state_timer = FLARE_DURATION
		_active_hitbox_timer = 0.0
		_hit_targets_this_flare.clear()

		var dir := facing_dir.normalized() if facing_dir.length_squared() > 0.0001 else Vector2.LEFT
		var proj := PROJECTILE_SCRIPT.new() as Area2D
		var parent_node := get_parent()
		if parent_node != null:
			parent_node.add_child(proj)
		else:
			add_sibling(proj)
		proj.global_position = global_position + dir * 10.0
		proj.setup(dir, EMBER_BOLT_SPEED, EMBER_BOLT_DAMAGE, VFX_TORCH_FLAME_FRAMES, &"play", self, true, true, &"fire")
		_play_sfx(&"SFX_LANTERN_IGNITE")
		return true

	if not _has_item(&"WPN_CRYPT_LANTERN"):
		return false
	var flare_cost := FLARE_DISCOUNT_COST if _has_item(&"REL_EMBER_RING") else FLARE_COST
	if mp < flare_cost:
		return false

	mp -= flare_cost
	_sync_gamestate_stats()
	mana_changed.emit(mp, max_mp)

	state = State.LANTERN_FLARE
	_state_timer = FLARE_DURATION
	_active_hitbox_timer = FLARE_ACTIVE_WINDOW
	_hit_targets_this_flare.clear()

	_flare_hitbox.monitoring = true
	_play_sfx(&"SFX_LANTERN_IGNITE")

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		VFX_ONESHOT.spawn(vfx_parent, VFX_TORCH_FLAME_FRAMES, global_position, &"play")

	return true


func _start_dodge_roll() -> void:
	stamina = maxf(0.0, stamina - ROLL_COST)
	_stamina_regen_delay = STAMINA_REGEN_DELAY
	_sync_gamestate_stats()
	stamina_changed.emit(stamina, max_stamina)

	var input_vec := _get_move_vector()
	_roll_dir = input_vec if input_vec.length_squared() > 0.001 else facing_dir.normalized()
	_update_facing(_roll_dir)

	state = State.DODGE_ROLL
	_state_timer = ROLL_DURATION
	invuln_timer = ROLL_IFRAMES_CLOAK if _has_item(&"REL_SHADOW_CLOAK") else ROLL_IFRAMES
	_set_hurtbox_enabled(false)

	_play_anim(StringName("roll_" + String(_facing_suffix)))

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		VFX_ONESHOT.spawn(vfx_parent, VFX_DUST_PUFF_FRAMES, global_position + Vector2(0.0, 4.0), &"play")


func _start_guard() -> void:
	state = State.GUARD
	_parry_timer = 0.0
	_position_guard_arc()
	_guard_arc.monitoring = true
	_guard_arc.monitorable = true
	_play_anim(&"guard")


func _position_guard_arc() -> void:
	if _guard_arc != null:
		_guard_arc.position = _cardinal_dir(facing_dir) * 8.0


func try_parry_or_block(source_pos: Vector2, proj: Area2D = null) -> StringName:
	if state != State.GUARD or not _has_item(&"SHD_IRON_BUCKLER"):
		return &"none"

	var to_src := source_pos - global_position
	if to_src.length_squared() > 0.0001:
		if facing_dir.normalized().dot(to_src.normalized()) < 0.0:
			return &"none"

	if proj == null and _block_cooldown > 0.0:
		return &"block"

	if _parry_timer <= PARRY_WINDOW:
		if proj != null and proj.has_method(&"reflect"):
			var reflect_dir := -to_src.normalized()
			if "direction" in proj and proj.direction is Vector2 and proj.direction.length_squared() > 0.0001:
				reflect_dir = -proj.direction
			proj.reflect(reflect_dir, 4)
		elif proj == null:
			_block_cooldown = 0.25
		_play_sfx(&"SFX_SHIELD_BLOCK")
		var vfx_parent := _get_vfx_parent()
		if vfx_parent != null:
			VFX_ONESHOT.spawn(vfx_parent, VFX_HIT_SPARK_FRAMES, global_position + _cardinal_dir(facing_dir) * 8.0, &"play")
		return &"parry"

	if stamina >= BLOCK_COST:
		stamina -= BLOCK_COST
		_stamina_regen_delay = STAMINA_REGEN_DELAY
		_sync_gamestate_stats()
		stamina_changed.emit(stamina, max_stamina)
		_play_sfx(&"SFX_SHIELD_BLOCK")
		var vfx_parent := _get_vfx_parent()
		if vfx_parent != null:
			VFX_ONESHOT.spawn(vfx_parent, VFX_HIT_SPARK_FRAMES, global_position + _cardinal_dir(facing_dir) * 8.0, &"play")
		_block_cooldown = 0.25
		return &"block"

	stamina = 0.0
	_stamina_regen_delay = STAMINA_REGEN_DELAY
	_sync_gamestate_stats()
	stamina_changed.emit(stamina, max_stamina)
	guard_broken.emit()
	_guard_arc.set_deferred(&"monitoring", false)
	_guard_arc.set_deferred(&"monitorable", false)
	return &"guard_break"


func apply_guard_break_damage(amount: int, source_pos: Vector2) -> void:
	if state == State.DEAD:
		return
	var dmg := maxi(1, amount / 2)
	if _has_item(&"ARM_WARDEN_PLATE"):
		dmg = maxi(1, dmg - 1)
	hp = maxi(0, hp - dmg)
	_sync_gamestate_stats()
	health_changed.emit(hp, max_hp)
	_play_sfx(&"SFX_PLAYER_HURT")

	if hp <= 0:
		_enter_dead()
		return

	state = State.HURT
	_state_timer = GUARD_BREAK_DURATION
	hurt_grace_timer = HURT_GRACE_DURATION
	_set_hurtbox_enabled(false)
	_knockback_vel = _compute_knockback(source_pos, HURT_DURATION)
	_play_anim(&"hurt")


func is_shadow_dodging() -> bool:
	return state == State.DODGE_ROLL and _has_item(&"REL_SHADOW_CLOAK")


func take_damage(amount: int, source_pos: Vector2, apply_toxin_flag: bool = false, source_node: Node = null, is_boss_slam: bool = false) -> bool:
	if state == State.DEAD or invuln_timer > 0.0 or hurt_grace_timer > 0.0:
		return false
	if is_shadow_dodging() and _is_trap_source(source_node):
		return false

	var slam_flag := is_boss_slam or (source_node != null and source_node.get(&"is_boss_slam") != null and bool(source_node.get(&"is_boss_slam")))

	if state == State.GUARD:
		var is_proj := _is_projectile(source_node)
		var proj_arg: Area2D = source_node as Area2D if is_proj else null
		var guard_res := try_parry_or_block(source_pos, proj_arg)
		if guard_res == &"parry":
			return false
		if guard_res == &"block":
			if slam_flag:
				var slam_dmg := maxi(1, amount / 2)
				if _has_item(&"ARM_WARDEN_PLATE"):
					slam_dmg = maxi(1, slam_dmg - 1)
				hp = maxi(0, hp - slam_dmg)
				_sync_gamestate_stats()
				health_changed.emit(hp, max_hp)
				_play_sfx(&"SFX_PLAYER_HURT")
				if hp <= 0:
					_enter_dead()
					return true
				hurt_grace_timer = HURT_GRACE_DURATION
				return true
			return false
		if guard_res == &"guard_break":
			apply_guard_break_damage(amount, source_pos)
			return true

	var final_amount := maxi(1, amount - 1) if _has_item(&"ARM_WARDEN_PLATE") else amount
	hp = maxi(0, hp - final_amount)
	_sync_gamestate_stats()
	health_changed.emit(hp, max_hp)
	_play_sfx(&"SFX_PLAYER_HURT")

	if apply_toxin_flag:
		apply_toxin()

	if hp <= 0:
		_enter_dead()
		return true

	_disable_combat_areas()
	_attack_holding = false
	_charge_ready = false
	if _sprite != null:
		_sprite.modulate = Color.WHITE

	state = State.HURT
	_state_timer = HURT_DURATION
	hurt_grace_timer = HURT_GRACE_DURATION
	_set_hurtbox_enabled(false)
	var no_kb := _has_item(&"ARM_WARDEN_PLATE") and _is_graze_source(source_node)
	_knockback_vel = Vector2.ZERO if no_kb else _compute_knockback(source_pos, HURT_DURATION)
	_play_anim(&"hurt")
	return true


func apply_toxin() -> void:
	if poison_immune_timer > 0.0:
		return
	var ticks := 1 if _has_item(&"ARM_WARDEN_PLATE") else TOXIN_MAX_TICKS
	toxin_active = true
	_toxin_ticks_remaining = ticks
	_toxin_tick_timer = TOXIN_TICK_INTERVAL
	_sync_gamestate_stats()
	toxin_state_changed.emit(true, poison_immune_timer)


func use_antidote_herb() -> bool:
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method(&"consume_item"):
		return false
	if not gs.consume_item(&"CON_ANTIDOTE_HERB", 1):
		return false

	toxin_active = false
	_toxin_ticks_remaining = 0
	_toxin_tick_timer = 0.0
	poison_immune_timer = POISON_IMMUNE_DURATION
	_sync_gamestate_stats()

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		var glow_frames: SpriteFrames = VFX_ONESHOT.get_heal_glow_frames()
		if glow_frames != null:
			VFX_ONESHOT.spawn(vfx_parent, glow_frames, global_position, &"play")

	_play_sfx(&"SFX_ITEM_PICKUP")
	toxin_state_changed.emit(false, poison_immune_timer)
	return true


func use_heal_vial() -> bool:
	if hp >= max_hp:
		return false
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method(&"consume_item"):
		return false
	if not gs.consume_item(&"CON_HEAL_VIAL", 1):
		return false

	hp = mini(max_hp, hp + HEAL_VIAL_AMOUNT)
	_sync_gamestate_stats()
	health_changed.emit(hp, max_hp)

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		var glow_frames: SpriteFrames = VFX_ONESHOT.get_heal_glow_frames()
		if glow_frames != null:
			VFX_ONESHOT.spawn(vfx_parent, glow_frames, global_position, &"play")

	_play_sfx(&"SFX_ITEM_PICKUP")
	return true


func use_mana_flask() -> bool:
	if mp >= max_mp:
		return false
	var gs := get_node_or_null("/root/GameState")
	if gs == null or not gs.has_method(&"consume_item"):
		return false
	if not gs.consume_item(&"CON_MANA_FLASK", 1):
		return false

	mp = mini(max_mp, mp + MANA_FLASK_AMOUNT)
	_sync_gamestate_stats()
	mana_changed.emit(mp, max_mp)

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		var glow_frames: SpriteFrames = VFX_ONESHOT.get_heal_glow_frames()
		if glow_frames != null:
			VFX_ONESHOT.spawn(vfx_parent, glow_frames, global_position, &"play")

	_play_sfx(&"SFX_ITEM_PICKUP")
	return true


func _toggle_slot1_skill() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"toggle_slot1_skill"):
		gs.toggle_slot1_skill()
	_play_sfx(&"SFX_UI_SELECT")


func respawn_at_checkpoint() -> void:
	global_position = CHECKPOINT_POS
	velocity = Vector2.ZERO
	_knockback_vel = Vector2.ZERO
	facing_dir = Vector2.LEFT
	_facing_suffix = &"side"
	if _sprite != null:
		_sprite.flip_h = true
		_sprite.visible = true
		_sprite.modulate = Color.WHITE

	hp = max_hp
	mp = max_mp
	stamina = max_stamina
	toxin_active = false
	_toxin_ticks_remaining = 0
	_toxin_tick_timer = 0.0
	poison_immune_timer = 0.0
	invuln_timer = 0.0
	hurt_grace_timer = HURT_GRACE_DURATION
	_stamina_regen_delay = 0.0
	_attack_holding = false
	_charge_ready = false
	hitstop_timer = 0.0

	_disable_combat_areas()
	_set_hurtbox_enabled(false)
	_death_handled = false
	_reset_push_contact()

	state = State.IDLE
	_play_anim(&"idle_side")
	_sync_gamestate_stats()
	_emit_all_hud_signals()


func set_facing(dir: Vector2) -> void:
	_update_facing(dir)
	if state == State.IDLE:
		_play_anim(StringName("idle_" + String(_facing_suffix)))


func _enter_dead() -> void:
	_disable_combat_areas()
	_set_hurtbox_enabled(false)
	_attack_holding = false
	_charge_ready = false
	if _sprite != null:
		_sprite.modulate = Color.WHITE
		_sprite.visible = true

	state = State.DEAD
	_death_handled = false
	_state_timer = DEATH_RESPAWN_DELAY
	velocity = Vector2.ZERO
	_knockback_vel = Vector2.ZERO
	_reset_push_contact()
	_play_anim(&"death")

	var vfx_parent := _get_vfx_parent()
	if vfx_parent != null:
		VFX_ONESHOT.spawn(vfx_parent, VFX_DEATH_POOF_FRAMES, global_position, &"play")


func _on_attack_hitbox_area_entered(area: Area2D) -> void:
	_resolve_melee_area(area)


func _on_flare_hitbox_area_entered(area: Area2D) -> void:
	_resolve_flare_area(area)


func _scan_attack_overlaps() -> void:
	if _attack_hitbox == null or not _attack_hitbox.monitoring:
		return
	for area in _attack_hitbox.get_overlapping_areas():
		_resolve_melee_area(area)


func _scan_flare_overlaps() -> void:
	if _flare_hitbox == null or not _flare_hitbox.monitoring:
		return
	for area in _flare_hitbox.get_overlapping_areas():
		_resolve_flare_area(area)


func _resolve_melee_area(area: Area2D) -> void:
	if area == null or (area.collision_layer & LAYER_ENEMY_HURTBOX) == 0:
		return
	var target: Node = _resolve_hurtbox_target(area)
	if target == null or target in _hit_targets_this_attack:
		return
	_hit_targets_this_attack.append(target)

	if target.has_method(&"shatter"):
		target.shatter()
		return

	if target.has_method(&"take_damage"):
		var dmg := _current_attack_damage
		if state == State.SPIN_ATTACK and _get_equipped_weapon() == &"WPN_RUNED_LONGSWORD" and target.is_in_group(&"undead"):
			dmg += 1
		target.take_damage(dmg, global_position, &"physical")
		hitstop_timer = HITSTOP_DURATION
		_play_sfx(&"SFX_SWORD_HIT")

		var vfx_parent := _get_vfx_parent()
		if vfx_parent != null:
			VFX_ONESHOT.spawn(vfx_parent, VFX_HIT_SPARK_FRAMES, area.global_position, &"play")

		if target is CharacterBody2D or target.is_in_group(&"enemies"):
			_gain_mana(_current_attack_mp_gain)


func _resolve_flare_area(area: Area2D) -> void:
	if area == null or (area.collision_layer & LAYER_ENEMY_HURTBOX) == 0:
		return
	var target: Node = _resolve_hurtbox_target(area)
	if target == null or target in _hit_targets_this_flare:
		return
	_hit_targets_this_flare.append(target)

	if target.has_method(&"shatter"):
		target.shatter()
		return

	if target.has_method(&"take_damage"):
		target.take_damage(2, global_position, &"fire")


func _resolve_hurtbox_target(area: Area2D) -> Node:
	if area.has_method(&"take_damage") or area.has_method(&"shatter"):
		return area
	var parent := area.get_parent()
	if parent != null and (parent.has_method(&"take_damage") or parent.has_method(&"shatter")):
		return parent
	return null


func _on_hurtbox_area_entered(area: Area2D) -> void:
	if area == null or state == State.DEAD or invuln_timer > 0.0 or hurt_grace_timer > 0.0:
		return

	if _is_projectile(area):
		if area.get(&"consumed") or area.get(&"reflected") or area.get(&"is_player_projectile"):
			return
		var guard_res := try_parry_or_block(area.global_position, area)
		if guard_res == &"parry":
			return
		if guard_res == &"block":
			area.set(&"consumed", true)
			area.queue_free()
			return
		if guard_res == &"guard_break":
			area.set(&"consumed", true)
			apply_guard_break_damage(int(area.get(&"damage")), area.global_position)
			area.queue_free()
			return
		area.set(&"consumed", true)
		var slam_proj: bool = bool(area.get(&"is_boss_slam")) if area.get(&"is_boss_slam") != null else false
		take_damage(int(area.get(&"damage")), area.global_position, false, area, slam_proj)
		area.queue_free()
		return

	var source_parent := area.get_parent()
	if source_parent != null and source_parent != self:
		var dmg: int = source_parent.get(&"contact_damage") if source_parent.get(&"contact_damage") != null else 2
		var applies_tox: bool = bool(source_parent.get(&"applies_toxin")) if source_parent.get(&"applies_toxin") != null else false
		var slam: bool = bool(source_parent.get(&"is_boss_slam")) if source_parent.get(&"is_boss_slam") != null else false
		take_damage(dmg, area.global_position, applies_tox, source_parent, slam)


func _try_interact() -> void:
	if _interact_sensor == null:
		return
	var areas := _interact_sensor.get_overlapping_areas()
	var best_target: Node = null
	var best_dist_sq := INF

	for area in areas:
		if area == null:
			continue
		var candidate: Node = null
		if area.has_method(&"interact"):
			candidate = area
		elif area.get_parent() != null and area.get_parent().has_method(&"interact"):
			candidate = area.get_parent()
		if candidate == null:
			continue
		var dist_sq := global_position.distance_squared_to(area.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best_target = candidate

	if best_target != null:
		best_target.interact(self)


func _gain_mana(amount: int) -> void:
	if amount <= 0 or mp >= max_mp:
		return
	mp = mini(max_mp, mp + amount)
	_sync_gamestate_stats()
	mana_changed.emit(mp, max_mp)


func _ensure_helper_areas() -> void:
	_attack_hitbox = get_node_or_null("AttackHitbox") as Area2D
	if _attack_hitbox == null:
		_attack_hitbox = Area2D.new()
		_attack_hitbox.name = "AttackHitbox"
		_attack_hitbox.collision_layer = LAYER_PLAYER_HITBOX
		_attack_hitbox.collision_mask = LAYER_ENEMY_HURTBOX
		_attack_hitbox.monitoring = false
		_attack_hitbox.monitorable = true
		_attack_shape = CollisionShape2D.new()
		_attack_shape.name = "CollisionShape2D"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(20.0, 20.0)
		_attack_shape.shape = rect
		_attack_hitbox.add_child(_attack_shape)
		add_child(_attack_hitbox)
	else:
		_attack_shape = _attack_hitbox.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not _attack_hitbox.area_entered.is_connected(_on_attack_hitbox_area_entered):
		_attack_hitbox.area_entered.connect(_on_attack_hitbox_area_entered)

	_flare_hitbox = get_node_or_null("FlareHitbox") as Area2D
	if _flare_hitbox == null:
		_flare_hitbox = Area2D.new()
		_flare_hitbox.name = "FlareHitbox"
		_flare_hitbox.collision_layer = LAYER_PLAYER_HITBOX
		_flare_hitbox.collision_mask = LAYER_ENEMY_HURTBOX
		_flare_hitbox.monitoring = false
		_flare_hitbox.monitorable = true
		var flare_shape := CollisionShape2D.new()
		flare_shape.name = "CollisionShape2D"
		var circle := CircleShape2D.new()
		circle.radius = FLARE_RADIUS
		flare_shape.shape = circle
		_flare_hitbox.add_child(flare_shape)
		add_child(_flare_hitbox)
	if not _flare_hitbox.area_entered.is_connected(_on_flare_hitbox_area_entered):
		_flare_hitbox.area_entered.connect(_on_flare_hitbox_area_entered)

	_hurtbox = get_node_or_null("Hurtbox") as Area2D
	if _hurtbox == null:
		_hurtbox = Area2D.new()
		_hurtbox.name = "Hurtbox"
		_hurtbox.collision_layer = LAYER_PLAYER_HURTBOX
		_hurtbox.collision_mask = LAYER_ENEMY_HITBOX
		_hurtbox.monitoring = true
		_hurtbox.monitorable = true
		_hurtbox_shape = CollisionShape2D.new()
		_hurtbox_shape.name = "CollisionShape2D"
		var hrect := RectangleShape2D.new()
		hrect.size = Vector2(12.0, 12.0)
		_hurtbox_shape.shape = hrect
		_hurtbox.add_child(_hurtbox_shape)
		add_child(_hurtbox)
	else:
		_hurtbox_shape = _hurtbox.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if not _hurtbox.area_entered.is_connected(_on_hurtbox_area_entered):
		_hurtbox.area_entered.connect(_on_hurtbox_area_entered)

	_guard_arc = get_node_or_null("GuardArc") as Area2D
	if _guard_arc == null:
		_guard_arc = Area2D.new()
		_guard_arc.name = "GuardArc"
		_guard_arc.collision_layer = LAYER_INTERACTABLE
		_guard_arc.collision_mask = LAYER_ENEMY_HITBOX
		_guard_arc.monitoring = false
		_guard_arc.monitorable = false
		_guard_shape = CollisionShape2D.new()
		_guard_shape.name = "CollisionShape2D"
		var grect := RectangleShape2D.new()
		grect.size = Vector2(20.0, 20.0)
		_guard_shape.shape = grect
		_guard_arc.add_child(_guard_shape)
		add_child(_guard_arc)
	else:
		_guard_shape = _guard_arc.get_node_or_null("CollisionShape2D") as CollisionShape2D

	_interact_sensor = get_node_or_null("InteractSensor") as Area2D
	if _interact_sensor == null:
		_interact_sensor = Area2D.new()
		_interact_sensor.name = "InteractSensor"
		_interact_sensor.collision_layer = 0
		_interact_sensor.collision_mask = LAYER_INTERACTABLE
		_interact_sensor.monitoring = true
		_interact_sensor.monitorable = false
		var isense_shape := CollisionShape2D.new()
		isense_shape.name = "CollisionShape2D"
		var icircle := CircleShape2D.new()
		icircle.radius = 18.0
		isense_shape.shape = icircle
		_interact_sensor.add_child(isense_shape)
		add_child(_interact_sensor)


func _disable_combat_areas() -> void:
	if _attack_hitbox != null:
		_attack_hitbox.set_deferred(&"monitoring", false)
	if _flare_hitbox != null:
		_flare_hitbox.set_deferred(&"monitoring", false)
	if _guard_arc != null:
		_guard_arc.set_deferred(&"monitoring", false)
		_guard_arc.set_deferred(&"monitorable", false)


func _set_hurtbox_enabled(enabled: bool) -> void:
	if _hurtbox == null:
		return
	if _hurtbox.monitoring != enabled:
		_hurtbox.set_deferred(&"monitoring", enabled)
	if _hurtbox.monitorable != enabled:
		_hurtbox.set_deferred(&"monitorable", enabled)
	if _hurtbox_shape != null and _hurtbox_shape.disabled == enabled:
		_hurtbox_shape.set_deferred(&"disabled", not enabled)


func _get_move_vector() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func _update_facing(dir: Vector2) -> void:
	if dir.length_squared() < 0.0001:
		return
	facing_dir = dir.normalized()
	if absf(facing_dir.x) >= absf(facing_dir.y):
		_facing_suffix = &"side"
		if _sprite != null:
			_sprite.flip_h = facing_dir.x < 0.0
	elif facing_dir.y < 0.0:
		_facing_suffix = &"up"
		if _sprite != null:
			_sprite.flip_h = false
	else:
		_facing_suffix = &"down"
		if _sprite != null:
			_sprite.flip_h = false


func _cardinal_dir(dir: Vector2) -> Vector2:
	if absf(dir.x) >= absf(dir.y):
		return Vector2.LEFT if dir.x < 0.0 else Vector2.RIGHT
	return Vector2.UP if dir.y < 0.0 else Vector2.DOWN


func _compute_knockback(source_pos: Vector2, duration: float) -> Vector2:
	var away := global_position - source_pos
	if away.length_squared() < 0.0001:
		away = -facing_dir
	return away.normalized() * (KNOCKBACK_DIST / maxf(0.01, duration))


func _play_anim(anim_name: StringName) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	if _sprite.sprite_frames.has_animation(anim_name):
		if _sprite.animation != anim_name or not _sprite.is_playing():
			_sprite.play(anim_name)


func _play_sfx(sfx_id: StringName, pitch_jitter: float = 0.0) -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method(&"play_sfx"):
		am.play_sfx(sfx_id, pitch_jitter)


func _has_item(item_id: StringName) -> bool:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method(&"has_item"):
		return gs.has_item(item_id)
	return item_id == &"WPN_RUSTED_BLADE" or item_id == &"WPN_CRYPT_LANTERN"


func _sync_from_gamestate() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return
	if "max_hp" in gs and int(gs.max_hp) > 0:
		max_hp = int(gs.max_hp)
	if "hp" in gs:
		hp = clampi(int(gs.hp), 0, max_hp)
	if "max_mp" in gs and int(gs.max_mp) > 0:
		max_mp = int(gs.max_mp)
	if "mp" in gs:
		mp = clampi(int(gs.mp), 0, max_mp)
	if "max_sta" in gs and float(gs.max_sta) > 0.0:
		max_stamina = float(gs.max_sta)
	if "sta" in gs:
		stamina = clampf(float(gs.sta), 0.0, max_stamina)
	if "toxin_active" in gs:
		toxin_active = bool(gs.toxin_active)
		if not toxin_active:
			_toxin_ticks_remaining = 0
	if "poison_immune_timer" in gs:
		poison_immune_timer = maxf(0.0, float(gs.poison_immune_timer))


func _sync_gamestate_stats() -> void:
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return
	_syncing_gamestate = true
	if "hp" in gs:
		gs.hp = hp
	if "max_hp" in gs:
		gs.max_hp = max_hp
	if "mp" in gs:
		gs.mp = mp
	if "max_mp" in gs:
		gs.max_mp = max_mp
	if "sta" in gs:
		gs.sta = stamina
	if "max_sta" in gs:
		gs.max_sta = max_stamina
	if "toxin_active" in gs:
		gs.toxin_active = toxin_active
	if "poison_immune_timer" in gs:
		gs.poison_immune_timer = poison_immune_timer
	_syncing_gamestate = false


func _get_equipped_weapon() -> StringName:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and "equipped" in gs and gs.equipped is Dictionary:
		var w := StringName(gs.equipped.get("weapon", &""))
		if w != &"":
			return w
	if _has_item(&"WPN_RUNED_LONGSWORD"):
		return &"WPN_RUNED_LONGSWORD"
	return &"WPN_RUSTED_BLADE"


func _get_bonus_sword_damage() -> int:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and "bonus_sword_damage" in gs:
		return int(gs.bonus_sword_damage)
	return 0


func _is_graze_source(source_node: Node) -> bool:
	if source_node == null:
		return false
	if source_node.get(&"enemy_id") != null:
		var eid := StringName(source_node.get(&"enemy_id"))
		if eid == &"ENM_SKELETON" or eid == &"ENM_SLIME_OOZE":
			return true
	var sname := String(source_node.name)
	return sname.begins_with("ENM_SKELETON") or sname.begins_with("ENM_SLIME_OOZE")


func _is_trap_source(source_node: Node) -> bool:
	if source_node == null:
		return false
	if source_node.is_in_group(&"traps"):
		return true
	var sname := String(source_node.name)
	return sname.begins_with("TRP_")


func _reset_push_contact() -> void:
	_push_target = null
	_push_dir = Vector2.ZERO
	_push_timer = 0.0


func _check_push_block_contact(delta: float, input_vec: Vector2) -> void:
	var card := _cardinal_dir(input_vec)
	var hit_block: Node = null
	for i in range(get_slide_collision_count()):
		var col := get_slide_collision(i)
		if col == null:
			continue
		var collider := col.get_collider() as Node
		if collider == null:
			continue
		if collider.has_method(&"try_push") or collider.is_in_group(&"push_blocks") or String(collider.name).begins_with("PRP_PUSH_BLOCK"):
			if col.get_normal().dot(card) < -0.5:
				hit_block = collider
				break

	if hit_block == null:
		_reset_push_contact()
		return

	if _push_target == hit_block and _push_dir == card:
		_push_timer += delta
	else:
		_push_target = hit_block
		_push_dir = card
		_push_timer = delta

	if _push_timer >= PUSH_BLOCK_CONTACT_TIME:
		_push_timer = 0.0
		push_block_contact.emit(hit_block, card)
		if hit_block.has_method(&"try_push"):
			hit_block.try_push(card)


func _emit_all_hud_signals() -> void:
	health_changed.emit(hp, max_hp)
	stamina_changed.emit(stamina, max_stamina)
	mana_changed.emit(mp, max_mp)
	toxin_state_changed.emit(toxin_active, poison_immune_timer)


func _is_projectile(node: Node) -> bool:
	return node != null and node is Area2D and node.has_method(&"reflect") and "consumed" in node and "reflected" in node


func _get_vfx_parent() -> Node:
	var parent := get_parent()
	if parent != null and parent.get_parent() != null:
		var layer := parent.get_parent().get_node_or_null("LightingVFXLayer")
		if layer != null:
			return layer
	return parent
