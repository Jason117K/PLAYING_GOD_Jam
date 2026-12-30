class_name PixelFX
## Shared helpers that keep code-drawn effects on the pixel grid.

## World units per art pixel. Keep 1 if your sprites are drawn at scale 1.
## If your sprites are scaled up in the scene (say 3x), set this to 3.
const PIXEL_SIZE := 1.0

static var _glow_material: CanvasItemMaterial


static func snap(point: Vector2) -> Vector2:
	return (point / PIXEL_SIZE).round() * PIXEL_SIZE


static func glow_material() -> CanvasItemMaterial:
	if _glow_material == null:
		_glow_material = CanvasItemMaterial.new()
		_glow_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _glow_material


## Draws a stair-stepped pixel line. The front sits at the canvas item's origin
## and the line extends backward from dir. Sizes are in art pixels.
## Colors are solid bands, ordered from front to back.
static func draw_pixel_line(
		canvas: CanvasItem, dir: Vector2, length: int, thickness: int, colors: Array[Color]
) -> void:
	var along_x := absf(dir.x) >= absf(dir.y)
	var major := dir.x if along_x else dir.y
	var minor := dir.y if along_x else dir.x
	var count := maxi(roundi(length * absf(major)), 1)
	var slope := minor / absf(major)
	var half := floorf(thickness * 0.5)
	for i in count:
		var a := -i * signf(major)
		var b := roundf(-i * slope) - half
		var rect := Rect2(a, b, 1, thickness) if along_x else Rect2(b, a, thickness, 1)
		var band := int(float(i) / count * colors.size())
		canvas.draw_rect(Rect2(rect.position * PIXEL_SIZE, rect.size * PIXEL_SIZE), colors[band])
