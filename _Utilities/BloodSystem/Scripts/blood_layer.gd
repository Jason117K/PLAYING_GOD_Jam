class_name BloodLayer
extends Sprite2D

const GROUP := &"blood_layer"

@export var bounds := Rect2i(0, 0, 2048, 2048)
@export var spray_z_index: int = 10
@export var debug := false

var _canvas := DrawableTexture2D.new()


func _ready() -> void:
	add_to_group(GROUP)
	centered = false
	global_position = bounds.position
	_canvas.setup(
			bounds.size.x, bounds.size.y,
			DrawableTexture2D.DRAWABLE_FORMAT_RGBA8, Color.TRANSPARENT
	)
	texture = _canvas


func _draw() -> void:
	if debug:
		var area := Rect2(Vector2.ZERO, bounds.size)
		draw_rect(area, Color(Color.CYAN, 0.25))
		draw_rect(area, Color.CYAN, false, 4.0)


func splatter(hit_position: Vector2, direction: Vector2, profile: BloodProfile) -> void:
	var spray := BloodSpray.new()
	spray.z_as_relative = false
	spray.z_index = spray_z_index
	spray.droplet_landed.connect(_stain_from.bind(profile))
	add_child(spray)
	spray.global_position = hit_position
	spray.burst(direction, profile)


func stain(point: Vector2, stain_texture: Texture2D, color: Color) -> void:
	var size := Vector2i(stain_texture.get_size())
	@warning_ignore("integer_division")
	var corner := Vector2i(to_local(point).round()) - size / 2
	_canvas.blit_rect(Rect2i(corner, size), stain_texture, color)


func _stain_from(point: Vector2, profile: BloodProfile) -> void:
	stain(point, profile.stain_textures.pick_random(), profile.stain_colors.sample(randf()))
