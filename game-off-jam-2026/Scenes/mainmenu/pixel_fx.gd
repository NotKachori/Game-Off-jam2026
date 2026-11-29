class_name PixelFx

# Modulate that turns any flat fill pure white; black outlines stay black.
const FLASH := Color(4.0, 4.0, 4.0)

const MARKER := preload("res://sprites/fx/summonmarker.png")
const MARKER_FRAMES := 4


# Square-wave toggle, so effects flash between flat colors instead of fading.
static func blink(time: float, rate: float) -> bool:
	return int(time * rate) % 2 == 0


# Whole-pixel jitter, so shaking sprites stay on the art's pixel grid.
static func jitter(strength: float) -> Vector2:
	return (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength).round()


# Converts a world point to `canvas` local space, snapped to the world pixel grid.
static func snapped_local(canvas: Node2D, world_point: Vector2) -> Vector2:
	return world_point.round() - canvas.global_position


# Summon marker at a world point; `progress` 0..1 steps through the closing frames.
static func draw_marker(canvas: Node2D, world_point: Vector2, progress: float) -> void:
	var size := MARKER.get_height()
	var frame := mini(int(progress * MARKER_FRAMES), MARKER_FRAMES - 1)
	var top_left := snapped_local(canvas, world_point) - Vector2(size / 2, size / 2)
	canvas.draw_texture_rect_region(MARKER, Rect2(top_left, Vector2(size, size)), Rect2(frame * size, 0, size, size))
