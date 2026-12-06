@tool
extends Control
class_name AyahSymbol
## Inspector-editable Mushaf ayah rosette medallion with exact ink-centered number.

signal aya_pressed(surah_num: int, verse_num: int)

@export var medallion_font: FontFile = preload("res://assets/fonts/arb_font_bold.ttf"):
	set(value):
		medallion_font = value
		queue_redraw()

@export var base_diameter: float = 34.0:
	set(value):
		base_diameter = maxf(16.0, value)
		_update_min_size()
		queue_redraw()

@export var border_color: Color = Color("#d5c4a1"):
	set(value):
		border_color = value
		queue_redraw()

@export var fill_color: Color = Color(0.835294, 0.768627, 0.631373, 0.08):
	set(value):
		fill_color = value
		queue_redraw()

@export var number_color: Color = Color("#d5c4a1"):
	set(value):
		number_color = value
		queue_redraw()

@export var number_text: String = "1":
	set(value):
		number_text = value
		queue_redraw()

var surah_number: int = 0
var verse_number: int = 0
var _display_scale: float = 1.0


func _ready() -> void:
	_update_min_size()


func setup(verse_number_str: String, surah_num: int, verse_num: int) -> void:
	surah_number = surah_num
	verse_number = verse_num
	number_text = verse_number_str.strip_edges()
	_update_min_size()
	queue_redraw()


func set_display_scale(scale_factor: float) -> void:
	_display_scale = clampf(scale_factor, 0.5, 2.0)
	_update_min_size()
	queue_redraw()


func set_theme_colors(p_border_color: Color, p_bg_color: Color, p_number_color: Color) -> void:
	border_color = p_border_color
	fill_color = p_bg_color
	number_color = p_number_color
	queue_redraw()


func _update_min_size() -> void:
	var d := base_diameter * _display_scale
	custom_minimum_size = Vector2(d, d)


func _draw() -> void:
	var d := minf(size.x, size.y)
	if d <= 2.0:
		return
	var center := size * 0.5
	var outer_r := d * 0.47
	var stroke_w := clampf(d * 0.042, 1.0, 2.2)

	# 8-lobed traditional Mushaf rosette polygon
	const SEGMENTS := 64
	var outer_pts := PackedVector2Array()
	outer_pts.resize(SEGMENTS)
	for i in SEGMENTS:
		var angle := float(i) * TAU / float(SEGMENTS)
		var petal := 0.5 + 0.5 * cos(8.0 * angle)
		var rad := outer_r * (0.86 + 0.14 * petal)
		outer_pts[i] = center + Vector2(cos(angle), sin(angle)) * rad

	if fill_color.a > 0.001:
		draw_colored_polygon(outer_pts, fill_color)

	var closed_pts := outer_pts
	closed_pts.append(outer_pts[0])
	draw_polyline(closed_pts, border_color, stroke_w, true)

	# Delicate inner ring framing the verse digit
	var inner_r := outer_r * 0.74
	draw_arc(center, inner_r, 0.0, TAU, 40, Color(border_color, 0.42), maxf(0.8, stroke_w * 0.65), true)

	if medallion_font == null or number_text.is_empty():
		return

	var font_sz := _pick_digit_font_size(d, number_text.length())
	var draw_pos := _compute_centered_text_origin(center, font_sz)
	draw_string(medallion_font, draw_pos, number_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, number_color)


func _pick_digit_font_size(diameter: float, digit_count: int) -> int:
	var ratio := 0.47
	if digit_count == 2:
		ratio = 0.41
	elif digit_count >= 3:
		ratio = 0.34
	return maxi(9, roundi(diameter * ratio))


func _compute_centered_text_origin(center: Vector2, font_sz: int) -> Vector2:
	var ts := TextServerManager.get_primary_interface()
	var rids := medallion_font.get_rids()
	if ts == null or rids.is_empty():
		var fallback_sz := medallion_font.get_string_size(number_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz)
		return Vector2(center.x - fallback_sz.x * 0.5, center.y + float(font_sz) * 0.35)

	var rid: RID = rids[0]
	var size_vec := Vector2i(font_sz, 0)
	var min_x := INF
	var max_x := -INF
	var min_y := INF
	var max_y := -INF
	var pen_x := 0.0

	for i in number_text.length():
		var glyph := ts.font_get_glyph_index(rid, font_sz, number_text.unicode_at(i), 0)
		var off := ts.font_get_glyph_offset(rid, size_vec, glyph)
		var gsz := ts.font_get_glyph_size(rid, size_vec, glyph)
		var adv := ts.font_get_glyph_advance(rid, font_sz, glyph)
		if gsz.x > 0.0 and gsz.y > 0.0:
			min_x = minf(min_x, pen_x + off.x)
			max_x = maxf(max_x, pen_x + off.x + gsz.x)
			min_y = minf(min_y, off.y)
			max_y = maxf(max_y, off.y + gsz.y)
		pen_x += adv.x

	if min_x == INF:
		var fallback_sz := medallion_font.get_string_size(number_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz)
		return Vector2(center.x - fallback_sz.x * 0.5, center.y + float(font_sz) * 0.35)

	var ink_center := Vector2((min_x + max_x) * 0.5, (min_y + max_y) * 0.5)
	return center - ink_center


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and surah_number > 0 and verse_number > 0:
			aya_pressed.emit(surah_number, verse_number)
