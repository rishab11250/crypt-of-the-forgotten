class_name RoomAudioController
extends Node

const STARTUP_DELAY_PROCESS_FRAMES: int = 4

@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var amb_player: AudioStreamPlayer = $AMBPlayer

var _process_frames: int = 0
var _started: bool = false


func _ready() -> void:
	var audio_autoload: Node = get_node_or_null("/root/AudioManager")
	if audio_autoload != null and audio_autoload.has_method(&"register_room_players"):
		audio_autoload.call(&"register_room_players", bgm_player, amb_player)


func _process(_delta: float) -> void:
	if _started:
		set_process(false)
		return
	_process_frames += 1
	if _process_frames >= STARTUP_DELAY_PROCESS_FRAMES:
		_start_playback()
		set_process(false)


func _start_playback() -> void:
	if _started:
		return
	_started = true
	if is_instance_valid(bgm_player) and bgm_player.stream != null and not bgm_player.playing:
		bgm_player.play()
	if is_instance_valid(amb_player) and amb_player.stream != null and not amb_player.playing:
		amb_player.play()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_stop_playback()


func _stop_playback() -> void:
	if is_instance_valid(bgm_player):
		bgm_player.stop()
		bgm_player.stream = null
	if is_instance_valid(amb_player):
		amb_player.stop()
		amb_player.stream = null


func _exit_tree() -> void:
	_stop_playback()
	var audio_autoload: Node = get_node_or_null("/root/AudioManager")
	if audio_autoload != null and audio_autoload.has_method(&"unregister_room_players"):
		audio_autoload.call(&"unregister_room_players")
