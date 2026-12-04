extends Node

const SFX_POOL_SIZE: int = 8
const BGM_BASE_DB: float = -6.0
const AMB_BASE_DB: float = -12.0
const DUCK_OFFSET_DB: float = -6.0

const SFX_STREAMS: Dictionary = {
	&"SFX_PLAYER_STEP": preload("res://assets/audio/sfx/SFX_PLAYER_STEP.wav"),
	&"SFX_SWORD_SWING": preload("res://assets/audio/sfx/SFX_SWORD_SWING.wav"),
	&"SFX_SWORD_HIT": preload("res://assets/audio/sfx/SFX_SWORD_HIT.wav"),
	&"SFX_PLAYER_HURT": preload("res://assets/audio/sfx/SFX_PLAYER_HURT.wav"),
	&"SFX_SHIELD_BLOCK": preload("res://assets/audio/sfx/SFX_SHIELD_BLOCK.wav"),
	&"SFX_LANTERN_IGNITE": preload("res://assets/audio/sfx/SFX_LANTERN_IGNITE.wav"),
	&"SFX_ENEMY_HIT": preload("res://assets/audio/sfx/SFX_ENEMY_HIT.wav"),
	&"SFX_ENEMY_DIE": preload("res://assets/audio/sfx/SFX_ENEMY_DIE.wav"),
	&"SFX_BONE_ARROW": preload("res://assets/audio/sfx/SFX_BONE_ARROW.wav"),
	&"SFX_DOOR_OPEN": preload("res://assets/audio/sfx/SFX_DOOR_OPEN.wav"),
	&"SFX_CHEST_OPEN": preload("res://assets/audio/sfx/SFX_CHEST_OPEN.wav"),
	&"SFX_ITEM_PICKUP": preload("res://assets/audio/sfx/SFX_ITEM_PICKUP.wav"),
	&"SFX_PUZZLE_SOLVED": preload("res://assets/audio/sfx/SFX_PUZZLE_SOLVED.wav"),
	&"SFX_TRAP_TRIGGER": preload("res://assets/audio/sfx/SFX_TRAP_TRIGGER.wav"),
}

var _sfx_players: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0
var _bgm_player: AudioStreamPlayer = null
var _amb_player: AudioStreamPlayer = null
var _is_ducked: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	for i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		player.name = "SFXPool_%d" % i
		player.bus = &"SFX"
		add_child(player)
		_sfx_players.append(player)


func play_sfx(sfx_id: StringName, pitch_jitter: float = 0.0) -> void:
	var key: StringName = StringName(sfx_id)
	if not SFX_STREAMS.has(key) or _sfx_players.is_empty():
		return
	var stream: AudioStream = SFX_STREAMS[key]
	if stream == null:
		return

	var chosen: AudioStreamPlayer = null
	for player in _sfx_players:
		if is_instance_valid(player) and not player.playing:
			chosen = player
			break

	if chosen == null:
		chosen = _sfx_players[_pool_cursor]
		_pool_cursor = (_pool_cursor + 1) % _sfx_players.size()
		if is_instance_valid(chosen):
			chosen.stop()

	if not is_instance_valid(chosen):
		return

	chosen.stream = stream
	chosen.bus = &"SFX"
	if pitch_jitter > 0.0:
		chosen.pitch_scale = 1.0 + _rng.randf_range(-pitch_jitter, pitch_jitter)
	else:
		chosen.pitch_scale = 1.0
	chosen.play()


func register_room_players(bgm: AudioStreamPlayer, amb: AudioStreamPlayer) -> void:
	_bgm_player = bgm
	_amb_player = amb


func unregister_room_players() -> void:
	_bgm_player = null
	_amb_player = null


func set_ducked(ducked: bool) -> void:
	_is_ducked = ducked
	var offset: float = DUCK_OFFSET_DB if ducked else 0.0
	var bgm_idx: int = AudioServer.get_bus_index(&"BGM")
	if bgm_idx >= 0:
		AudioServer.set_bus_volume_db(bgm_idx, BGM_BASE_DB + offset)
	var amb_idx: int = AudioServer.get_bus_index(&"Ambience")
	if amb_idx >= 0:
		AudioServer.set_bus_volume_db(amb_idx, AMB_BASE_DB + offset)


func is_ducked() -> bool:
	return _is_ducked


func stop_all() -> void:
	for player in _sfx_players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
	if is_instance_valid(_bgm_player):
		_bgm_player.stop()
	if is_instance_valid(_amb_player):
		_amb_player.stop()


func _exit_tree() -> void:
	stop_all()
	set_ducked(false)
	unregister_room_players()
	for player in _sfx_players:
		if is_instance_valid(player):
			player.stop()
			player.stream = null
			if not player.is_queued_for_deletion():
				player.queue_free()
	_sfx_players.clear()
