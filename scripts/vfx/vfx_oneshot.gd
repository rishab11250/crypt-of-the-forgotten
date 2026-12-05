class_name VFXOneShot
extends RefCounted

const HEAL_GLOW_TRES_PATH := "res://resources/animations/VFX_HEAL_GLOW.tres"
const HEAL_GLOW_TEXTURE_PATH := "res://assets/effects/VFX_HEAL_GLOW.png"
const HEAL_GLOW_FRAME_COUNT := 6
const HEAL_GLOW_FRAME_SIZE := 32
const HEAL_GLOW_FPS := 10.0

static var _heal_glow_frames: SpriteFrames = null


static func spawn(
	parent: Node,
	frames: SpriteFrames,
	world_pos: Vector2,
	anim: StringName = &"play",
	rot: float = 0.0,
	flip_h: bool = false
) -> AnimatedSprite2D:
	if parent == null or not is_instance_valid(parent) or frames == null:
		return null

	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.z_as_relative = false
	sprite.z_index = 15
	sprite.rotation = rot
	sprite.flip_h = flip_h

	parent.add_child(sprite)
	if parent.is_inside_tree():
		sprite.global_position = world_pos
	else:
		sprite.position = world_pos

	sprite.animation_finished.connect(sprite.queue_free, CONNECT_ONE_SHOT)

	if frames.has_animation(anim):
		sprite.play(anim)
	else:
		var names := frames.get_animation_names()
		if names.size() > 0:
			sprite.play(names[0])
		else:
			sprite.queue_free()
			return null

	return sprite


static func get_heal_glow_frames() -> SpriteFrames:
	if _heal_glow_frames != null:
		return _heal_glow_frames

	if ResourceLoader.exists(HEAL_GLOW_TRES_PATH):
		var loaded := load(HEAL_GLOW_TRES_PATH) as SpriteFrames
		if loaded != null:
			_heal_glow_frames = loaded
			return _heal_glow_frames

	var texture := load(HEAL_GLOW_TEXTURE_PATH) as Texture2D
	if texture == null:
		return null

	var frames := SpriteFrames.new()
	if frames.has_animation(&"default"):
		frames.remove_animation(&"default")
	frames.add_animation(&"play")
	frames.set_animation_speed(&"play", HEAL_GLOW_FPS)
	frames.set_animation_loop(&"play", false)

	for i in range(HEAL_GLOW_FRAME_COUNT):
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(i * HEAL_GLOW_FRAME_SIZE, 0, HEAL_GLOW_FRAME_SIZE, HEAL_GLOW_FRAME_SIZE)
		frames.add_frame(&"play", atlas)

	_heal_glow_frames = frames
	return _heal_glow_frames
