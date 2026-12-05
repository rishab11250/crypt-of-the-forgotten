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
	&"SFX_WRAITH_CAST": preload("res://assets/audio/sfx/SFX_WRAITH_CAST.wav"),
	&"SFX_BOSS_ROAR": preload("res://assets/audio/sfx/SFX_BOSS_ROAR.wav"),
	&"SFX_DOOR_OPEN": preload("res://assets/audio/sfx/SFX_DOOR_OPEN.wav"),
	&"SFX_DOOR_LOCKED": preload("res://assets/audio/sfx/SFX_DOOR_LOCKED.wav"),
	&"SFX_CHEST_OPEN": preload("res://assets/audio/sfx/SFX_CHEST_OPEN.wav"),
	&"SFX_ITEM_PICKUP": preload("res://assets/audio/sfx/SFX_ITEM_PICKUP.wav"),
	&"SFX_PUZZLE_SOLVED": preload("res://assets/audio/sfx/SFX_PUZZLE_SOLVED.wav"),
	&"SFX_TRAP_TRIGGER": preload("res://assets/audio/sfx/SFX_TRAP_TRIGGER.wav"),
	&"SFX_UI_SELECT": preload("res://assets/audio/sfx/SFX_UI_SELECT.wav"),
}

const BGM_STREAMS: Dictionary = {
	&"BGM_TITLE": preload("res://assets/audio/bgm/BGM_TITLE.ogg"),
	&"BGM_FLOOR1_VESTIBULE": preload("res://assets/audio/bgm/BGM_FLOOR1_VESTIBULE.ogg"),
	&"BGM_FLOOR2_RELIQUARY": preload("res://assets/audio/bgm/BGM_FLOOR2_RELIQUARY.ogg"),
	&"BGM_FLOOR3_SANCTUM": preload("res://assets/audio/bgm/BGM_FLOOR3_SANCTUM.ogg"),
	&"BGM_BOSS_KING": preload("res://assets/audio/bgm/BGM_BOSS_KING.ogg"),
}

const AMB_STREAMS: Dictionary = {
	&"AMB_WIND_HOLLOW": preload("res://assets/audio/ambience/AMB_WIND_HOLLOW.ogg"),
	&"AMB_CRYPT_DRIP": preload("res://assets/audio/ambience/AMB_CRYPT_DRIP.ogg"),
	&"AMB_SANCTUM_HUM": preload("res://assets/audio/ambience/AMB_SANCTUM_HUM.ogg"),
}

var _sfx_players: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0
var _bgm_player: AudioStreamPlayer = null
var _amb_player: AudioStreamPlayer = null
var _global_bgm_player: AudioStreamPlayer = null
var _global_amb_player: AudioStreamPlayer = null
var _current_bgm_id: StringName = &""
var _current_amb_id: StringName = &""
var _is_ducked: bool = false
var _needs_audio_flush: bool = false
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

	_global_bgm_player = AudioStreamPlayer.new()
	_global_bgm_player.name = "GlobalBGMPlayer"
	_global_bgm_player.bus = &"BGM"
	_global_bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_global_bgm_player)

	_global_amb_player = AudioStreamPlayer.new()
	_global_amb_player.name = "GlobalAMBPlayer"
	_global_amb_player.bus = &"Ambience"
	_global_amb_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_global_amb_player)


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
	_needs_audio_flush = true
	chosen.play()


func set_music_track(bgm_id: StringName, amb_id: StringName = &"") -> void:
	var target_bgm: StringName = StringName(bgm_id)
	var target_amb: StringName = StringName(amb_id)

	if is_instance_valid(_global_bgm_player):
		if target_bgm != _current_bgm_id:
			_current_bgm_id = target_bgm
			_global_bgm_player.stop()
			if target_bgm != &"" and BGM_STREAMS.has(target_bgm):
				_global_bgm_player.stream = BGM_STREAMS[target_bgm]
				_global_bgm_player.bus = &"BGM"
				_needs_audio_flush = true
				_global_bgm_player.play()
			else:
				_global_bgm_player.stream = null
		elif target_bgm != &"" and _global_bgm_player.stream != null and not _global_bgm_player.playing:
			_needs_audio_flush = true
			_global_bgm_player.play()

	if is_instance_valid(_global_amb_player):
		if target_amb != _current_amb_id:
			_current_amb_id = target_amb
			_global_amb_player.stop()
			if target_amb != &"" and AMB_STREAMS.has(target_amb):
				_global_amb_player.stream = AMB_STREAMS[target_amb]
				_global_amb_player.bus = &"Ambience"
				_needs_audio_flush = true
				_global_amb_player.play()
			else:
				_global_amb_player.stream = null
		elif target_amb != &"" and _global_amb_player.stream != null and not _global_amb_player.playing:
			_needs_audio_flush = true
			_global_amb_player.play()


func get_current_bgm_id() -> StringName:
	return _current_bgm_id


func get_current_amb_id() -> StringName:
	return _current_amb_id


func is_bgm_playing() -> bool:
	if is_instance_valid(_global_bgm_player) and _global_bgm_player.playing:
		return true
	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		return true
	return false


func is_amb_playing() -> bool:
	if is_instance_valid(_global_amb_player) and _global_amb_player.playing:
		return true
	if is_instance_valid(_amb_player) and _amb_player.playing:
		return true
	return false


func register_room_players(bgm: AudioStreamPlayer, amb: AudioStreamPlayer) -> void:
	_bgm_player = bgm
	_amb_player = amb
	_needs_audio_flush = true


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
		_bgm_player.stream = null
	if is_instance_valid(_amb_player):
		_amb_player.stop()
		_amb_player.stream = null
	if is_instance_valid(_global_bgm_player):
		_global_bgm_player.stop()
		_global_bgm_player.stream = null
	if is_instance_valid(_global_amb_player):
		_global_amb_player.stop()
		_global_amb_player.stream = null
	_current_bgm_id = &""
	_current_amb_id = &""


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_all()
		set_ducked(false)


func _free_player_immediately(player: AudioStreamPlayer) -> void:
	if not is_instance_valid(player):
		return
	player.stop()
	player.stream = null
	if player.get_parent() == self:
		remove_child(player)
	player.free()


func _flush_audio_server() -> void:
	if not _needs_audio_flush:
		return
	_needs_audio_flush = false
	var prev_mix: float = AudioServer.get_time_since_last_mix()
	var mixes: int = 0
	var waited_ms: int = 0
	while waited_ms < 250 and mixes < 2:
		OS.delay_msec(5)
		waited_ms += 5
		var cur_mix: float = AudioServer.get_time_since_last_mix()
		if cur_mix < prev_mix:
			mixes += 1
		prev_mix = cur_mix


func _exit_tree() -> void:
	stop_all()
	set_ducked(false)
	unregister_room_players()
	for player in _sfx_players:
		_free_player_immediately(player)
	_sfx_players.clear()
	_free_player_immediately(_global_bgm_player)
	_global_bgm_player = null
	_free_player_immediately(_global_amb_player)
	_global_amb_player = null
	_flush_audio_server()
