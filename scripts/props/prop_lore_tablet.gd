class_name PropLoreTablet
extends StaticBody2D

signal lore_requested(tablet_id: StringName, title: String, text: String)
signal altar_activated()

const TABLET_TEXTURE := preload("res://assets/props/PRP_LORE_TABLET.png")
const HEAL_GLOW_TEXTURE := preload("res://assets/effects/VFX_HEAL_GLOW.png")

@export var tablet_id: StringName = &""
@export var title: String = ""
@export var text: String = ""
@export var is_ascension_altar: bool = false

var _sprite: Sprite2D = null
var _body_collider: CollisionShape2D = null
var _interact_zone: Area2D = null
var _altar_glow: AnimatedSprite2D = null


class LoreInteractZone extends Area2D:
	var owner_tablet: Node = null

	func interact(player: Node = null) -> void:
		if owner_tablet != null and owner_tablet.has_method(&"interact"):
			owner_tablet.interact(player)


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	_ensure_nodes()


func _ensure_nodes() -> void:
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		add_child(_sprite)
	if _sprite.texture == null:
		_sprite.texture = TABLET_TEXTURE

	_body_collider = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if _body_collider == null:
		_body_collider = CollisionShape2D.new()
		_body_collider.name = "CollisionShape2D"
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28.0, 14.0)
		_body_collider.shape = shape
		add_child(_body_collider)

	_interact_zone = get_node_or_null("InteractZone") as Area2D
	if _interact_zone == null:
		var zone := LoreInteractZone.new()
		zone.name = "InteractZone"
		zone.owner_tablet = self
		zone.collision_layer = 128
		zone.collision_mask = 2
		zone.monitoring = true
		zone.monitorable = true
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var zshape := RectangleShape2D.new()
		zshape.size = Vector2(36.0, 24.0)
		col.shape = zshape
		zone.add_child(col)
		add_child(zone)
		_interact_zone = zone


func interact(_player: Node = null) -> void:
	if is_ascension_altar:
		var gs := get_node_or_null("/root/GameState") if is_inside_tree() else null
		var defeated: bool = gs != null and gs.has_method(&"get_flag") and bool(gs.get_flag(&"boss_malakor_defeated"))
		if defeated:
			if is_inside_tree():
				var audio := get_node_or_null("/root/AudioManager")
				if audio != null and audio.has_method(&"play_sfx"):
					audio.play_sfx(&"SFX_UI_SELECT")
			altar_activated.emit()
		else:
			if is_inside_tree():
				var audio := get_node_or_null("/root/AudioManager")
				if audio != null and audio.has_method(&"play_sfx"):
					audio.play_sfx(&"SFX_DOOR_LOCKED")
				if gs != null and gs.has_method(&"emit_status"):
					gs.emit_status("THE KING'S CURSE STILL BINDS THE ALTAR")
		return

	if is_inside_tree():
		var audio := get_node_or_null("/root/AudioManager")
		if audio != null and audio.has_method(&"play_sfx"):
			audio.play_sfx(&"SFX_UI_SELECT")
	lore_requested.emit(tablet_id, title, text)


func illuminate() -> void:
	if _altar_glow != null:
		_altar_glow.visible = true
		return
	var glow := AnimatedSprite2D.new()
	glow.name = "AltarGlow"
	var frames_path := "res://resources/animations/VFX_HEAL_GLOW.tres"
	var frames: SpriteFrames = null
	if ResourceLoader.exists(frames_path):
		frames = load(frames_path) as SpriteFrames
	if frames == null:
		frames = SpriteFrames.new()
		if frames.has_animation(&"default"):
			frames.remove_animation(&"default")
		frames.add_animation(&"play")
		frames.set_animation_speed(&"play", 10.0)
		frames.set_animation_loop(&"play", true)
		for i in range(6):
			var atlas := AtlasTexture.new()
			atlas.atlas = HEAL_GLOW_TEXTURE
			atlas.region = Rect2(i * 32, 0, 32, 32)
			frames.add_frame(&"play", atlas)
	else:
		frames = frames.duplicate()
		if frames.has_animation(&"play"):
			frames.set_animation_loop(&"play", true)
	glow.sprite_frames = frames
	glow.modulate = Color(1.0, 0.941176, 0.541176, 0.8)
	glow.z_index = 1
	add_child(glow)
	if frames.has_animation(&"play"):
		glow.play(&"play")
	_altar_glow = glow
