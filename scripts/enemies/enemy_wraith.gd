class_name EnemyWraith
extends CharacterBody2D

signal enemy_defeated(enemy_id: StringName, drop_pos: Vector2)

enum State {
	IDLE,
	REPOSITION,
	TELEGRAPH,
	CAST,
	RECOVER,
	TELEPORT,
	HURT,
	DEAD,
}

const SPRITE_FRAMES_PATH := "res://resources/animations/ENM_WRAITH.tres"
const DARK_BOLT_FRAMES_PATH := "res://resources/animations/VFX_DARK_BOLT.tres"
const DEATH_POOF_FRAMES := preload("res://resources/animations/VFX_DEATH_POOF.tres")
const MOVE_SPEED := 44.0
const BOLT_SPEED := 120.0
const BOLT_DAMAGE := 3
const PREFERRED_MIN_RANGE := 56.0
const PREFERRED_MAX_RANGE := 128.0
const TELEGRAPH_DURATION := 0.60
const CAST_DURATION := 0.18
const RECOVER_DURATION := 0.55
const TELEPORT_DURATION := 0.50
const TELEPORT_MIN_DIST := 48.0
const TELEPORT_MAX_DIST := 64.0
const HURT_DURATION := 0.18
const BASE_AGGRO_RANGE := 160.0
const SHADOW_CLOAK_AGGRO_RANGE := 120.0
const HITSTOP_DURATION := 0.04

@export var enemy_id: StringName = &"ENM_WRAITH"
@export var room_bounds: Rect2 = Rect2(16.0, 16.0, 288.0, 208.0)

var max_hp: int = 10
var hp: int = 10
var state: State = State.IDLE
var hitstop_timer: float = 0.0
var walkable_tiles: Array[Vector2] = []

var _sprite: AnimatedSprite2D = null
var _body_collider: CollisionShape2D = null
var _hurtbox: Area2D = null
var _state_timer: float = 0.0
var _aim_dir: Vector2 = Vector2.LEFT
var _knockback_vel: Vector2 = Vector2.ZERO
var _casts_since_teleport: int = 0
var _melee_hits_since_teleport: int = 0
var _teleport_target: Vector2 = Vector2.ZERO
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group(&"enemies")
	add_to_group(&"undead")
	collision_layer = 4
	collision_mask = 0
	_rng.randomize()
	hp = max_hp
	_ensure_nodes()
	_play_anim(&"idle")


func set_walkable_tiles(tiles: Array[Vector2], bounds: Rect2 = Rect2()) -> void:
	walkable_tiles = tiles.duplicate()
	if bounds.size != Vector2.ZERO:
		room_bounds = bounds


func set_room_grid(grid: Array, tile_size: int = 16) -> void:
	walkable_tiles.clear()
	var h := grid.size()
	var w := 0
	for y in range(h):
		var row := String(grid[y])
		w = maxi(w, row.length())
		for x in range(row.length()):
			if row[x] == ".":
				walkable_tiles.append(Vector2((x + 0.5) * tile_size, (y + 0.5) * tile_size))
	if w > 2 and h > 2:
		room_bounds = Rect2(
			float(tile_size),
			float(tile_size),
			float((w - 2) * tile_size),
			float((h - 2) * tile_size)
		)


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
		_body_collider.position = Vector2(0.0, 1.0)
		var bshape := RectangleShape2D.new()
		bshape.size = Vector2(12.0, 14.0)
		_body_collider.shape = bshape
		add_child(_body_collider)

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
		shape.size = Vector2(16.0, 16.0)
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
			velocity = Vector2.ZERO
			_play_anim(&"idle")
			if player != null and global_position.distance_to(player.global_position) <= aggro_range:
				state = State.REPOSITION

		State.REPOSITION:
			if player == null or global_position.distance_to(player.global_position) > aggro_range * 1.35:
				state = State.IDLE
				_play_anim(&"idle")
			else:
				var to_player := player.global_position - global_position
				var dist := to_player.length()
				if dist < PREFERRED_MIN_RANGE:
					var away := -to_player.normalized() if dist > 0.01 else Vector2.RIGHT
					velocity = away * MOVE_SPEED
					position += velocity * delta
					_clamp_to_room()
					_update_facing(to_player.x)
					_play_anim(&"move")
					if dist >= 36.0 and _is_near_wall_edge():
						_enter_telegraph(to_player)
				elif dist > PREFERRED_MAX_RANGE:
					velocity = to_player.normalized() * MOVE_SPEED
					position += velocity * delta
					_clamp_to_room()
					_update_facing(to_player.x)
					_play_anim(&"move")
				else:
					_enter_telegraph(to_player)

		State.TELEGRAPH:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if player != null:
				var aim := player.global_position - global_position
				if aim.length_squared() > 0.01:
					_aim_dir = aim.normalized()
					_update_facing(_aim_dir.x)
			if _sprite != null:
				var pulse := 0.5 + 0.5 * sin((TELEGRAPH_DURATION - _state_timer) * 22.0)
				_sprite.modulate = Color.WHITE.lerp(Color(1.25, 0.85, 1.55, 1.0), pulse)
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				_fire_dark_bolt()
				state = State.CAST
				_state_timer = CAST_DURATION
				_play_anim(&"cast")

		State.CAST:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				_casts_since_teleport += 1
				if _casts_since_teleport >= 2:
					_enter_teleport()
				else:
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

		State.TELEPORT:
			velocity = Vector2.ZERO
			_state_timer -= delta
			if _sprite != null:
				var shimmer := 0.35 + 0.45 * absf(sin((TELEPORT_DURATION - _state_timer) * 18.0))
				_sprite.modulate = Color(0.85, 0.55, 1.4, shimmer)
			if _state_timer <= 0.0:
				position = _teleport_target
				_clamp_to_room()
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				if _hurtbox != null:
					_hurtbox.monitoring = true
					_hurtbox.monitorable = true
				_casts_since_teleport = 0
				_melee_hits_since_teleport = 0
				state = State.RECOVER
				_state_timer = 0.25
				_play_anim(&"idle")

		State.HURT:
			position += _knockback_vel * delta
			_clamp_to_room()
			_knockback_vel = _knockback_vel.move_toward(Vector2.ZERO, 320.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				if _sprite != null:
					_sprite.modulate = Color.WHITE
				if player != null and global_position.distance_to(player.global_position) <= aggro_range:
					state = State.REPOSITION
				else:
					state = State.IDLE
					_play_anim(&"idle")


func _enter_telegraph(to_player: Vector2) -> void:
	state = State.TELEGRAPH
	_state_timer = TELEGRAPH_DURATION
	velocity = Vector2.ZERO
	_aim_dir = to_player.normalized() if to_player.length() > 0.01 else Vector2.LEFT
	_update_facing(_aim_dir.x)
	_play_anim(&"telegraph")


func _enter_teleport() -> void:
	state = State.TELEPORT
	_state_timer = TELEPORT_DURATION
	velocity = Vector2.ZERO
	_teleport_target = _pick_teleport_target()
	_casts_since_teleport = 0
	_melee_hits_since_teleport = 0
	if _hurtbox != null:
		_hurtbox.set_deferred("monitoring", false)
		_hurtbox.set_deferred("monitorable", false)
	_play_anim(&"teleport")


func _pick_teleport_target() -> Vector2:
	if not walkable_tiles.is_empty():
		var in_band: Array[Vector2] = []
		var near_fallback: Array[Vector2] = []
		for tile_pos in walkable_tiles:
			var dist := position.distance_to(tile_pos)
			if dist >= TELEPORT_MIN_DIST and dist <= TELEPORT_MAX_DIST:
				in_band.append(tile_pos)
			elif dist >= 32.0 and dist <= 96.0:
				near_fallback.append(tile_pos)
		if not in_band.is_empty():
			return in_band[_rng.randi_range(0, in_band.size() - 1)]
		if not near_fallback.is_empty():
			return near_fallback[_rng.randi_range(0, near_fallback.size() - 1)]
		return walkable_tiles[_rng.randi_range(0, walkable_tiles.size() - 1)]

	var min_x := room_bounds.position.x + 8.0
	var max_x := maxf(min_x, room_bounds.end.x - 8.0)
	var min_y := room_bounds.position.y + 8.0
	var max_y := maxf(min_y, room_bounds.end.y - 8.0)
	var space_state := get_world_2d().direct_space_state if is_inside_tree() else null
	for _attempt in range(16):
		var angle := _rng.randf_range(0.0, TAU)
		var dist := _rng.randf_range(TELEPORT_MIN_DIST, TELEPORT_MAX_DIST)
		var cand := Vector2(
			clampf(position.x + cos(angle) * dist, min_x, max_x),
			clampf(position.y + sin(angle) * dist, min_y, max_y)
		)
		if space_state == null:
			return cand
		var query := PhysicsPointQueryParameters2D.new()
		query.position = get_parent().to_global(cand) if get_parent() is Node2D else cand
		query.collision_mask = 1
		if space_state.intersect_point(query, 1).is_empty():
			return cand
	return Vector2(clampf(position.x, min_x, max_x), clampf(position.y, min_y, max_y))


func _clamp_to_room() -> void:
	if room_bounds.size == Vector2.ZERO:
		return
	var min_x := room_bounds.position.x + 8.0
	var max_x := maxf(min_x, room_bounds.end.x - 8.0)
	var min_y := room_bounds.position.y + 8.0
	var max_y := maxf(min_y, room_bounds.end.y - 8.0)
	position.x = clampf(position.x, min_x, max_x)
	position.y = clampf(position.y, min_y, max_y)


func _is_near_wall_edge() -> bool:
	return (
		position.x <= room_bounds.position.x + 12.0
		or position.x >= room_bounds.end.x - 12.0
		or position.y <= room_bounds.position.y + 12.0
		or position.y >= room_bounds.end.y - 12.0
	)


func _fire_dark_bolt() -> void:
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
	var bolt_frames: SpriteFrames = load(DARK_BOLT_FRAMES_PATH) as SpriteFrames
	proj.setup(_aim_dir, BOLT_SPEED, BOLT_DAMAGE, bolt_frames, &"play", self)
	if "bounds_rect" in proj and room_bounds.size != Vector2.ZERO:
		proj.set(&"bounds_rect", Rect2(room_bounds.position - Vector2(64.0, 64.0), room_bounds.size + Vector2(128.0, 128.0)))
	var col := proj.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col != null and col.shape is RectangleShape2D:
		(col.shape as RectangleShape2D).size = Vector2(10.0, 10.0)
	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_WRAITH_CAST")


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


func _update_facing(dir_x: float) -> void:
	if _sprite != null and absf(dir_x) > 0.1:
		_sprite.flip_h = dir_x < 0.0


func _find_player() -> Node2D:
	var parent_node := get_parent()
	if parent_node != null:
		var hero := parent_node.get_node_or_null("PLR_HERO") as Node2D
		if hero != null:
			return hero
	return get_tree().get_first_node_in_group(&"player") as Node2D if is_inside_tree() else null


func take_damage(amount: int, source_pos: Vector2 = Vector2.ZERO, damage_type: StringName = &"physical") -> bool:
	if state == State.DEAD or state == State.TELEPORT:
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

	if damage_type == &"physical":
		_melee_hits_since_teleport += 1
		if _melee_hits_since_teleport >= 2:
			_enter_teleport()
			return true

	state = State.HURT
	_state_timer = HURT_DURATION
	var kb_dir := (global_position - source_pos).normalized() if source_pos != Vector2.ZERO else Vector2.LEFT
	if kb_dir == Vector2.ZERO:
		kb_dir = Vector2.LEFT
	_knockback_vel = kb_dir * 75.0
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
	gold_pickup.setup(&"CON_GOLD_COIN", randi_range(5, 8))
	parent_node.add_child.call_deferred(gold_pickup)

	if randf() < 0.30:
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
