extends SubViewportContainer
## Draws trails at your art's native resolution and enlarges them with sharp pixels.
## Follows the main camera, including sub-pixel camera movement.
##
## Expected setup:
##   CanvasLayer
##   └── SubViewportContainer   (this script)
##       └── SubViewport
##           └── Node2D          (in the "trail_root" group)

## How many of your current screen units one art pixel covers
## (your camera zoom, or how much your sprites are scaled up). Whole numbers only.
@export_range(1, 16) var pixel_scale := 1:
	set(value):
		pixel_scale = maxi(value, 1)
		if is_inside_tree():
			stretch_shrink = pixel_scale
			_resize()

@onready var _sub: SubViewport = $SubViewport


func _ready() -> void:
	stretch = true
	stretch_shrink = pixel_scale
	texture_filter = TEXTURE_FILTER_NEAREST  # sharp, blocky enlargement
	mouse_filter = MOUSE_FILTER_IGNORE       # never block clicks
	set_anchors_preset(PRESET_TOP_LEFT)      # size and position are set in code
	_sub.transparent_bg = true

	_resize()
	get_viewport().size_changed.connect(_resize)


func _enter_tree() -> void:
	# Runs after everything (including the Camera2D) has updated this frame,
	# right before drawing, so the trails never lag a frame behind the camera.
	RenderingServer.frame_pre_draw.connect(_sync)


func _exit_tree() -> void:
	RenderingServer.frame_pre_draw.disconnect(_sync)


func _resize() -> void:
	# Whole number of art pixels covering the screen, plus one spare
	# art pixel on every side for the sub-pixel shift.
	var art_size := (get_viewport_rect().size / pixel_scale).ceil() + Vector2.ONE * 2
	size = art_size * pixel_scale


func _sync() -> void:
	if _sub == null:
		return

	# The main camera's view, measured in art pixels
	var xform := get_viewport().canvas_transform.scaled(Vector2.ONE / pixel_scale)

	# Split the camera offset into whole art pixels and the leftover fraction
	var whole := xform.origin.floor()
	var frac := xform.origin - whole

	# Draw the trails using only the whole-pixel offset (+1 for the spare border)...
	xform.origin = whole + Vector2.ONE
	_sub.canvas_transform = xform

	# ...then shift the enlarged layer by the leftover fraction
	position = (frac - Vector2.ONE) * pixel_scale
