class_name BossForgottenKing
extends CharacterBody2D

signal boss_hp_changed(hp: int, max_hp: int, phase: int)
signal phase_changed(phase: int)
signal boss_defeated()
signal summon_skeletons_requested(positions: Array[Vector2])
signal ignite_braziers_requested()
signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	IDLE,
	CHASE,
	PHASE_ROAR,
	TELEGRAPH_CLEAVE,
	CLEAVE,
	CLEAVE_REVERSE,
	TELEGRAPH_LUNGE,
	LUNGE,
	TELEGRAPH_CAST,
	CAST,
	LEAP_TELEGRAPH,
	CROWN_SLAM,
	BLINK,
	RECOVER,
	EXHAUSTED,
	DEAD,
}

const SPRITE_FRAMES_PATH := "res://resources/animations/BOSS_FORGOTTEN_KING.tres"
const DARK_BOLT_FRAMES_PATH := "res://resources/animations/VFX_DARK_BOLT.tres"
const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const DUST_PUFF_FRAMES := preload("res://resources/animations/VFX_DUST_PUFF.tres")
const HIT_SPARK_FRAMES := preload("res://resources/animations/VFX_HIT_SPARK.tres")

const MOVE_SPEED_P1 := 56.0
const MOVE_SPEED_P2 := 62.0
const MOVE_SPEED_P3 := 76.0

const CLEAVE_WINDUP := 0.55
const CLEAVE_P3_WINDUP := 0.45
const CLEAVE_DURATION := 0.20
const CLEAVE_REACH := 40.0
const CLEAVE_DAMAGE := 3

const LUNGE_WINDUP := 0.60
const LUNGE_DISTANCE := 56.0
const LUNGE_DURATION := 0.28
const LUNGE_SPEED := LUNGE_DISTANCE / LUNGE_DURATION
const LUNGE_PUNISH_DURATION := 0.70
const LUNGE_DAMAGE := 3

const CAST_WINDUP := 0.55
const CAST_DURATION := 0.20
const BOLT_SPEED := 120.0
const BOLT_DAMAGE := 3

const SLAM_TELEGRAPH_DURATION := 0.75
const SLAM_ACTIVE_DURATION := 0.16
const SLAM_RADIUS := 40.0
const SLAM_DAMAGE := 4
const SLAM_RECOVER_DURATION := 0.85

const PHASE_ROAR_DURATION := 0.80
const BLINK_DURATION := 0.50
const EXHAUSTED_DURATION := 1.10
const RECOVER_DEFAULT := 0.45
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"BOSS_FORGOTTEN_KING"
@export var room_bounds: Rect2 = Rect2(16.0, 16.0, 416.0, 320.0)

var max_hp: int = 60
var hp: int = 60
var phase: int = 1
var contact_damage: int = 3
var applies_toxin: bool = false
var is_boss_slam: bool = false
var state: State = State.CHASE
var hitstop_timer: float = 0.0
var walkable_tiles: Array[Vector2] = []

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hitbox: Area2D = null
var _hitbox_shape: CollisionShape2D = null
var _hurtbox: Area2D = null
var _aim_dir: Vector2 = Vector2.DOWN
var _state_timer: float = 0.0
var _contact_cooldown: float = 0.0
var _attack_hit_applied: bool = false
var _attack_index: int = 0
var _p2_summoned: bool = false
var _p3_cycle_count: int = 0
var _slam_target: Vector2 = Vector2.ZERO
var _slam_progress: float = 0.0
var _blink_target: Vector2 = Vector2.ZERO
var _hurt_flash_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(&"enemies")
	add_to_group(&"undead")
	collision_layer = 4
	collision_mask = 1
	_rng.randomize()
	hp = max_hp
	phase = 1
	_ensure_nodes()
	_play_idle()
	boss_hp_changed.emit(hp, max_hp, phase)


func set_walkable_tiles(tiles: Array[Vector2], bounds: Rect2 = Rect2()) -> void:
	walkable_tiles = tiles.duplicate()
	if bounds.size != Vector2.ZERO:
		room_bounds = bounds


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
		_body_collider.position = Vector2(0.0, 6.0)
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(24.0, 22.0)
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
		col.position = Vector2(0.0, 4.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(24.0, 22.0)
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
		col.position = Vector2(0.0, 4.0)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28.0, 28.0)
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
	if _hurt_flash_timer > 0.0:
		_hurt_flash_timer = maxf(0.0, _hurt_flash_timer - delta)
		if _hurt_flash_timer <= 0.0 and _sprite != null:
			_sprite.modulate = Color.WHITE

	var player := _find_player()

	match state:
		State.IDLE:
			velocity = Vector2.ZERO
			is_boss_slam = false
			contact_damage = 3
			_play_idle()
			if player != null:
				state = State.CHASE

		State.CHASE:
			is_boss_slam = false
			contact_damage = 3
			if player == null:
				state = State.IDLE
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist > 0.01:
					_aim_dir = to_player.normalized()
					_update_facing(_aim_dir.x)
				if _try_pick_attack(dist, to_player):
					return
				velocity = _aim_dir * _get_move_speed()
				_play_idle()
				move_and_slide()

		State.PHASE_ROAR:
			velocity = Vector2.ZERO
			is_boss_slam = false
			_state_timer -= delta
			if _sprite != null:
				var pulse := 0.5 + 0.5 * sin((PHASE_ROAR_DURATION - _state_timer) * 20.0)
				var roar_tint := Color(1.5, 0.85, 0.5, 1.0) if phase == 2 else Color(1.4, 0.6, 1.4, 1.0)
				_sprite.modulate = Color.WHITE.lerp(roar_tint, pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.CHASE
				_set_hitbox_active(true)
				_play_idle()

		State.TELEGRAPH_CLEAVE:
			velocity = Vector2.ZERO
			_state_timer -= delta
			var windup := CLEAVE_P3_WINDUP if phase >= 3 else CLEAVE_WINDUP
			if _sprite != null and _hurt_flash_timer <= 0.0:
				var pulse := 0.5 + 0.5 * sin((windup - _state_timer) * 24.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.5, 1.3, 0.65, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				_start_cleave()

		State.CLEAVE:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if not _attack_hit_applied and player != null:
				var to_p := player.global_position - global_position
				if to_p.length() <= CLEAVE_REACH + 8.0 and (to_p.length() < 1.0 or _aim_dir.dot(to_p.normalized()) >= -0.15):
					_deal_attack_damage(player, CLEAVE_DAMAGE, false)
			if _state_timer <= 0.0:
				_set_attack_hitbox(false)
				if phase >= 3:
					_start_reverse_cleave()
				else:
					_enter_recover(RECOVER_DEFAULT)

		State.CLEAVE_REVERSE:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if not _attack_hit_applied and player != null:
				var to_p := player.global_position - global_position
				if to_p.length() <= CLEAVE_REACH + 8.0 and (to_p.length() < 1.0 or _aim_dir.dot(to_p.normalized()) >= -0.25):
					_deal_attack_damage(player, CLEAVE_DAMAGE, false)
			if _state_timer <= 0.0:
				_set_attack_hitbox(false)
				_finish_p3_cycle_or_recover(RECOVER_DEFAULT)

		State.TELEGRAPH_LUNGE:
			_state_timer -= delta
			if _state_timer > LUNGE_WINDUP * 0.65:
				velocity = -_aim_dir * 20.0
				move_and_slide()
			else:
				velocity = Vector2.ZERO
			if _sprite != null and _hurt_flash_timer <= 0.0:
				var pulse := 0.5 + 0.5 * sin((LUNGE_WINDUP - _state_timer) * 22.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.45, 1.25, 0.7, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				state = State.LUNGE
				_state_timer = LUNGE_DURATION
				_attack_hit_applied = false
				contact_damage = LUNGE_DAMAGE
				_set_attack_hitbox(true, 30.0)
				_play_anim(&"lunge")

		State.LUNGE:
			velocity = _aim_dir * LUNGE_SPEED
			move_and_slide()
			_state_timer -= delta
			if _state_timer <= 0.0:
				velocity = Vector2.ZERO
				_set_attack_hitbox(false)
				_enter_recover(LUNGE_PUNISH_DURATION)

		State.TELEGRAPH_CAST:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if player != null:
				var aim := player.global_position - global_position
				if aim.length_squared() > 0.01:
					_aim_dir = aim.normalized()
					_update_facing(_aim_dir.x)
			if _sprite != null and _hurt_flash_timer <= 0.0:
				var pulse := 0.5 + 0.5 * sin((CAST_WINDUP - _state_timer) * 20.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.3, 0.75, 1.5, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				if phase >= 3:
					_fire_crown_burst()
				else:
					_fire_ash_volley()
				state = State.CAST
				_state_timer = CAST_DURATION

		State.CAST:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				if phase >= 3:
					_finish_p3_cycle_or_recover(0.45)
				else:
					_enter_recover(0.50)

		State.LEAP_TELEGRAPH:
			velocity = Vector2.ZERO
			_state_timer -= delta
			_slam_progress = clampf(1.0 - (_state_timer / SLAM_TELEGRAPH_DURATION), 0.0, 1.0)
			if _sprite != null:
				_sprite.position.y = -sin(_slam_progress * PI) * 26.0
			queue_redraw()
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.position = Vector2.ZERO
				_execute_crown_slam()

		State.CROWN_SLAM:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if not _attack_hit_applied and player != null:
				if global_position.distance_to(player.global_position) <= SLAM_RADIUS + 6.0:
					_deal_attack_damage(player, SLAM_DAMAGE, true)
			if _state_timer <= 0.0:
				is_boss_slam = false
				contact_damage = 3
				_set_attack_hitbox(false)
				queue_redraw()
				if phase >= 3:
					_finish_p3_cycle_or_recover(SLAM_RECOVER_DURATION)
				else:
					_enter_recover(SLAM_RECOVER_DURATION)

		State.BLINK:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null:
				var shimmer := 0.35 + 0.45 * absf(sin((BLINK_DURATION - _state_timer) * 18.0))
				_sprite.modulate = Color(1.0, 0.7, 1.45, shimmer)
			if _state_timer <= 0.0:
				global_position = _blink_target
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				if _hurtbox != null:
					_hurtbox.monitoring = true
					_hurtbox.monitorable = true
				_set_hitbox_active(true)
				_enter_recover(0.22)

		State.RECOVER:
			velocity = Vector2.ZERO
			is_boss_slam = false
			contact_damage = 3
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE
				_play_idle()

		State.EXHAUSTED:
			velocity = Vector2.ZERO
			is_boss_slam = false
			contact_damage = 3
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE
				_play_idle()

	if state not in [State.LEAP_TELEGRAPH, State.BLINK, State.PHASE_ROAR]:
		_check_overlapping_player()


func _draw() -> void:
	if state == State.LEAP_TELEGRAPH:
		var local_target := _slam_target - global_position
		var radius := lerpf(10.0, SLAM_RADIUS, _slam_progress)
		draw_circle(local_target, radius, Color(0.15, 0.05, 0.2, 0.35))
		draw_arc(local_target, radius, 0.0, TAU, 32, Color(0.85, 0.35, 0.95, 0.9), 2.0)
	elif state == State.CROWN_SLAM:
		draw_arc(Vector2.ZERO, SLAM_RADIUS, 0.0, TAU, 32, Color(1.0, 0.8, 0.35, 0.9), 2.5)


func _try_pick_attack(dist: float, _to_player: Vector2) -> bool:
	if phase == 1:
		if _attack_index % 2 == 0:
			if dist <= CLEAVE_REACH + 4.0:
				_enter_telegraph_cleave()
				_attack_index += 1
				return true
		else:
			if dist <= 80.0:
				_enter_telegraph_lunge()
				_attack_index += 1
				return true
	elif phase == 2:
		var step := _attack_index % 4
		if step == 0 and dist <= CLEAVE_REACH + 4.0:
			_enter_telegraph_cleave()
			_attack_index += 1
			return true
		elif step == 1:
			_enter_telegraph_cast()
			_attack_index += 1
			return true
		elif step == 2 and dist <= 84.0:
			_enter_telegraph_lunge()
			_attack_index += 1
			return true
		elif step == 3:
			_enter_leap_slam()
			_attack_index += 1
			return true
	else:
		var step := _attack_index % 4
		if step == 0:
			_enter_blink()
			_attack_index += 1
			return true
		elif step == 1:
			if dist <= CLEAVE_REACH + 8.0:
				_enter_telegraph_cleave()
				_attack_index += 1
				return true
		elif step == 2:
			_enter_telegraph_cast()
			_attack_index += 1
			return true
		elif step == 3:
			_enter_leap_slam()
			_attack_index += 1
			return true
	return false


func _enter_telegraph_cleave() -> void:
	state = State.TELEGRAPH_CLEAVE
	_state_timer = CLEAVE_P3_WINDUP if phase >= 3 else CLEAVE_WINDUP
	velocity = Vector2.ZERO
	_play_anim(&"telegraph_cleave")


func _start_cleave() -> void:
	state = State.CLEAVE
	_state_timer = CLEAVE_DURATION
	_attack_hit_applied = false
	contact_damage = CLEAVE_DAMAGE
	_set_attack_hitbox(true, CLEAVE_REACH)
	_play_anim(&"cleave")
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_SWORD_SWING")


func _start_reverse_cleave() -> void:
	state = State.CLEAVE_REVERSE
	_state_timer = CLEAVE_DURATION
	_attack_hit_applied = false
	contact_damage = CLEAVE_DAMAGE
	_set_attack_hitbox(true, CLEAVE_REACH)
	_play_anim(&"cleave_reverse")
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_SWORD_SWING", 0.06)


func _enter_telegraph_lunge() -> void:
	state = State.TELEGRAPH_LUNGE
	_state_timer = LUNGE_WINDUP
	velocity = Vector2.ZERO
	_play_anim(&"telegraph_lunge")


func _enter_telegraph_cast() -> void:
	state = State.TELEGRAPH_CAST
	_state_timer = CAST_WINDUP
	velocity = Vector2.ZERO
	_play_anim(&"cast")


func _enter_leap_slam() -> void:
	state = State.LEAP_TELEGRAPH
	_state_timer = SLAM_TELEGRAPH_DURATION
	_slam_progress = 0.0
	velocity = Vector2.ZERO
	var player := _find_player()
	var target := player.global_position if player != null else global_position
	_slam_target = _clamp_world_pos(target)
	_set_hitbox_active(false)
	_play_anim(&"leap")


func _execute_crown_slam() -> void:
	global_position = _slam_target
	state = State.CROWN_SLAM
	_state_timer = SLAM_ACTIVE_DURATION
	_attack_hit_applied = false
	is_boss_slam = true
	contact_damage = SLAM_DAMAGE
	_set_hitbox_active(true)
	_set_attack_hitbox(true, SLAM_RADIUS * 1.4, true)
	_play_anim(&"slam")
	queue_redraw()
	var vfx_script := load("res://scripts/vfx/vfx_oneshot.gd")
	if vfx_script != null and vfx_script.has_method(&"spawn"):
		vfx_script.spawn(_get_vfx_parent(), DUST_PUFF_FRAMES, global_position, &"play")
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_TRAP_TRIGGER")


func _enter_blink() -> void:
	state = State.BLINK
	_state_timer = BLINK_DURATION
	velocity = Vector2.ZERO
	_blink_target = _pick_blink_target()
	if _hitbox != null:
		_hitbox.set_deferred("monitoring", false)
		_hitbox.set_deferred("monitorable", false)
	if _hurtbox != null:
		_hurtbox.set_deferred("monitoring", false)
		_hurtbox.set_deferred("monitorable", false)
	_play_anim(&"blink")


func _pick_blink_target() -> Vector2:
	if not walkable_tiles.is_empty():
		var far_tiles: Array[Vector2] = []
		var center := Vector2(224.0, 176.0)
		var curr_side_x := global_position.x - center.x
		for tile_pos in walkable_tiles:
			var dist := global_position.distance_to(tile_pos)
			var opposite_half := (tile_pos.x - center.x) * curr_side_x <= 0.0
			if dist >= 80.0 and opposite_half:
				far_tiles.append(tile_pos)
		if not far_tiles.is_empty():
			return far_tiles[_rng.randi_range(0, far_tiles.size() - 1)]
		var fallback: Array[Vector2] = []
		for tile_pos in walkable_tiles:
			if global_position.distance_to(tile_pos) >= 64.0:
				fallback.append(tile_pos)
		if not fallback.is_empty():
			return fallback[_rng.randi_range(0, fallback.size() - 1)]
		return walkable_tiles[_rng.randi_range(0, walkable_tiles.size() - 1)]

	var min_x := room_bounds.position.x + 24.0
	var max_x := maxf(min_x, room_bounds.end.x - 24.0)
	var min_y := room_bounds.position.y + 24.0
	var max_y := maxf(min_y, room_bounds.end.y - 24.0)
	var target_x := max_x - 32.0 if global_position.x < (min_x + max_x) * 0.5 else min_x + 32.0
	var target_y := clampf(global_position.y, min_y + 16.0, max_y - 16.0)
	return Vector2(target_x, target_y)


func _clamp_world_pos(pos: Vector2) -> Vector2:
	var min_x := room_bounds.position.x + 16.0
	var max_x := maxf(min_x, room_bounds.end.x - 16.0)
	var min_y := room_bounds.position.y + 16.0
	var max_y := maxf(min_y, room_bounds.end.y - 16.0)
	return Vector2(clampf(pos.x, min_x, max_x), clampf(pos.y, min_y, max_y))


func _enter_recover(duration: float) -> void:
	state = State.RECOVER
	_state_timer = duration
	is_boss_slam = false
	contact_damage = 3
	_play_idle()


func _finish_p3_cycle_or_recover(default_recover: float) -> void:
	_p3_cycle_count += 1
	if _p3_cycle_count % 3 == 0:
		state = State.EXHAUSTED
		_state_timer = EXHAUSTED_DURATION
		is_boss_slam = false
		contact_damage = 3
		_play_anim(&"exhausted")
	else:
		_enter_recover(default_recover)


func _fire_ash_volley() -> void:
	var base_angle := _aim_dir.angle()
	for offset_deg in [-18.0, 0.0, 18.0]:
		var dir := Vector2.from_angle(base_angle + deg_to_rad(offset_deg))
		_spawn_dark_bolt(dir)
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_WRAITH_CAST")


func _fire_crown_burst() -> void:
	for i in range(6):
		var dir := Vector2.from_angle(float(i) * (TAU / 6.0))
		_spawn_dark_bolt(dir)
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_WRAITH_CAST")


func _spawn_dark_bolt(dir: Vector2) -> void:
	var proj_script := load("res://scripts/combat/projectile.gd")
	if proj_script == null:
		return
	var proj: Area2D = proj_script.new()
	var spawn_pos := global_position + dir * 14.0
	var parent_node := get_parent()
	if parent_node != null:
		parent_node.add_child(proj)
	else:
		add_sibling(proj)
	proj.global_position = spawn_pos
	var bolt_frames: SpriteFrames = load(DARK_BOLT_FRAMES_PATH) as SpriteFrames
	proj.setup(dir, BOLT_SPEED, BOLT_DAMAGE, bolt_frames, &"play", self)
	if "bounds_rect" in proj:
		proj.set(&"bounds_rect", Rect2(-64.0, -64.0, 576.0, 480.0))
	var col := proj.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col != null and col.shape is RectangleShape2D:
		(col.shape as RectangleShape2D).size = Vector2(10.0, 10.0)


func _set_hitbox_active(active: bool) -> void:
	if _hitbox != null:
		_hitbox.monitoring = active
		_hitbox.monitorable = active


func _set_attack_hitbox(active: bool, reach: float = 24.0, centered: bool = false) -> void:
	if _hitbox == null:
		return
	if active:
		_hitbox.position = Vector2.ZERO if centered else _aim_dir * (reach * 0.45)
		if _hitbox_shape != null and _hitbox_shape.shape is RectangleShape2D:
			(_hitbox_shape.shape as RectangleShape2D).size = Vector2(reach, reach)
	else:
		_hitbox.position = Vector2.ZERO
		if _hitbox_shape != null and _hitbox_shape.shape is RectangleShape2D:
			(_hitbox_shape.shape as RectangleShape2D).size = Vector2(24.0, 22.0)


func _get_move_speed() -> float:
	if phase >= 3:
		return MOVE_SPEED_P3
	if phase == 2:
		return MOVE_SPEED_P2
	return MOVE_SPEED_P1


func _play_idle() -> void:
	if phase >= 3 and _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"idle_p3"):
		_play_anim(&"idle_p3")
	else:
		_play_anim(&"idle")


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
	if state == State.DEAD or state in [State.LEAP_TELEGRAPH, State.BLINK, State.PHASE_ROAR] or _contact_cooldown > 0.0 or area == null:
		return
	var target := area.get_parent()
	if target != null and (target.name == &"PLR_HERO" or target.has_method(&"try_parry_or_block")):
		_deal_attack_damage(target, contact_damage, is_boss_slam)


func _check_overlapping_player() -> void:
	if state == State.DEAD or state in [State.LEAP_TELEGRAPH, State.BLINK, State.PHASE_ROAR] or _contact_cooldown > 0.0 or _hitbox == null or not _hitbox.monitoring:
		return
	for area in _hitbox.get_overlapping_areas():
		var target := area.get_parent()
		if target != null and (target.name == &"PLR_HERO" or target.has_method(&"try_parry_or_block")):
			_deal_attack_damage(target, contact_damage, is_boss_slam)
			return


func _deal_attack_damage(player: Node, dmg: int, slam_flag: bool) -> void:
	if "invuln_timer" in player and float(player.get(&"invuln_timer")) > 0.0:
		return
	if "hurt_grace_timer" in player and float(player.get(&"hurt_grace_timer")) > 0.0:
		return
	if "state" in player and int(player.get(&"state")) == 9:
		return

	if slam_flag:
		if player.has_method(&"take_damage"):
			var damaged: bool = player.take_damage(dmg, global_position, false, self, true)
			if damaged:
				_contact_cooldown = 0.50
				_attack_hit_applied = true
		return

	var guard_result: StringName = &"none"
	if player.has_method(&"try_parry_or_block"):
		guard_result = player.try_parry_or_block(global_position, null)
	if guard_result == &"none":
		if player.has_method(&"take_damage"):
			var damaged: bool = player.take_damage(dmg, global_position, false, self, false)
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


func take_damage(amount: int, _source_pos: Vector2 = Vector2.ZERO, _damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD or state == State.PHASE_ROAR or state == State.BLINK:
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

	if hp <= 20 and phase < 3:
		_enter_phase(3)
	elif hp <= 40 and phase < 2:
		_enter_phase(2)
	else:
		boss_hp_changed.emit(hp, max_hp, phase)

	return true


func _enter_phase(new_phase: int) -> void:
	var prev_phase := phase
	phase = new_phase
	is_boss_slam = false
	contact_damage = 3
	_set_attack_hitbox(false)
	if _hitbox != null:
		_hitbox.set_deferred("monitoring", false)
		_hitbox.set_deferred("monitorable", false)
	if _sprite != null:
		_sprite.position = Vector2.ZERO
	queue_redraw()

	if prev_phase < 2 and new_phase >= 2 and not _p2_summoned:
		_p2_summoned = true
		ignite_braziers_requested.emit()
		var summon_positions: Array[Vector2] = [
			Vector2(3.0 * 16.0 + 8.0, 10.0 * 16.0 + 8.0),
			Vector2(24.0 * 16.0 + 8.0, 10.0 * 16.0 + 8.0),
		]
		summon_skeletons_requested.emit(summon_positions)

	state = State.PHASE_ROAR
	_state_timer = PHASE_ROAR_DURATION
	velocity = Vector2.ZERO
	_play_anim(&"roar")
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_BOSS_ROAR")

	phase_changed.emit(phase)
	boss_hp_changed.emit(hp, max_hp, phase)


func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	is_boss_slam = false
	_set_attack_hitbox(false)
	if _sprite != null:
		_sprite.position = Vector2.ZERO
	queue_redraw()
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
			gs.set_flag(&"boss_malakor_defeated", true)
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_ENEMY_DIE")
		for enemy in get_tree().get_nodes_in_group(&"enemies"):
			if enemy != self and is_instance_valid(enemy) and enemy.get(&"enemy_id") == &"ENM_SKELETON":
				if enemy.has_method(&"take_damage"):
					enemy.take_damage(999, global_position, &"fire")

	_spawn_death_poof()
	boss_hp_changed.emit(0, max_hp, phase)
	boss_defeated.emit()
	enemy_defeated.emit(enemy_id, global_position)

	if _sprite != null and _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(&"death"):
		_sprite.modulate = Color.WHITE
		_sprite.play(&"death")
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
