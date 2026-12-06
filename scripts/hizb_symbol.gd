@tool
extends Control
class_name HizbSymbol
## Inspector-editable Hizb/Thumun symbol (draws a Rub el Hizb star unless IconTexture has a texture).

@export var star_color: Color = Color(0.85, 0.85, 0.85, 1.0):
	set(value):
		star_color = value
		queue_redraw()

@export_range(0.5, 5.0, 0.1) var stroke_width: float = 1.6:
	set(value):
		stroke_width = value
		queue_redraw()

@export var show_center_dot: bool = true:
	set(value):
		show_center_dot = value
		queue_redraw()

@onready var _icon_texture: TextureRect = get_node_or_null("%IconTexture")
var _base_min_size: Vector2 = Vector2(26, 26)


func _ready() -> void:
	_base_min_size = custom_minimum_size


func set_display_scale(scale_factor: float) -> void:
	custom_minimum_size = _base_min_size * clampf(scale_factor, 0.5, 2.0)
	queue_redraw()


func _draw() -> void:
	if _icon_texture != null and _icon_texture.texture != null:
		return
	var center := size * 0.5
	var half := minf(size.x, size.y) * 0.34
	var pts_a := PackedVector2Array([
		center + Vector2(-half, -half),
		center + Vector2(half, -half),
		center + Vector2(half, half),
		center + Vector2(-half, half),
	])
	var diag := half * 1.4142135
	var pts_b := PackedVector2Array([
		center + Vector2(0, -diag),
		center + Vector2(diag, 0),
		center + Vector2(0, diag),
		center + Vector2(-diag, 0),
	])
	draw_polyline(pts_a + PackedVector2Array([pts_a[0]]), star_color, stroke_width, true)
	draw_polyline(pts_b + PackedVector2Array([pts_b[0]]), star_color, stroke_width, true)
	if show_center_dot:
		draw_circle(center, maxf(1.5, stroke_width + 0.4), star_color)
