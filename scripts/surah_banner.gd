@tool
extends PanelContainer
class_name SurahBanner
## Inspector-editable ornamental Mushaf Surah header banner.

@export var bg_color: Color = Color(0.235294, 0.219608, 0.211765, 1):
	set(value):
		bg_color = value
		queue_redraw()

@export var border_color: Color = Color(0.556863, 0.447059, 0.258824, 1):
	set(value):
		border_color = value
		queue_redraw()

@export var accent_color: Color = Color(0.870588, 0.752941, 0.360784, 1):
	set(value):
		accent_color = value
		queue_redraw()

@export var title_color: Color = Color(0.984314, 0.945098, 0.780392, 1):
	set(value):
		title_color = value
		_apply_title_color()

@export_range(16, 72, 1) var title_font_size: int = 34:
	set(value):
		title_font_size = maxi(16, value)
		_base_font_size = maxi(16, title_font_size + _font_size_boost)
		_apply_title_size()

var _font_size_boost: int = 0
var _base_font_size: int = 34
var _font_scale: float = 1.0


func _ready() -> void:
	_apply_title_color()
	_apply_title_size()


func set_surah(custom_title: String, arabic_title: String, font_size_boost: int = 0) -> void:
	var title_label: Label = get_node("TitleLabel")
	var cleaned := custom_title.strip_edges()
	if not cleaned.is_empty():
		title_label.text = cleaned
	else:
		title_label.text = arabic_title.strip_edges()
		title_label.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_font_size_boost = font_size_boost
	_base_font_size = maxi(16, title_font_size + font_size_boost)
	_apply_title_size()


func set_font_scale(scale_factor: float) -> void:
	_font_scale = clampf(scale_factor, 0.45, 2.0)
	_apply_title_size()
	queue_redraw()


func set_theme_colors(p_bg_color: Color, p_border_color: Color, p_title_color: Color, p_accent_color: Color = Color(-1, 0, 0)) -> void:
	bg_color = p_bg_color
	border_color = p_border_color
	title_color = p_title_color
	if p_accent_color.r >= 0.0:
		accent_color = p_accent_color
	else:
		accent_color = p_border_color.lerp(p_title_color, 0.35)
	_apply_title_color()
	queue_redraw()


func _apply_title_color() -> void:
	var title_label: Label = get_node_or_null("TitleLabel")
	if title_label != null:
		title_label.add_theme_color_override("font_color", title_color)


func _apply_title_size() -> void:
	var title_label: Label = get_node_or_null("TitleLabel")
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", maxi(14, roundi(float(_base_font_size) * _font_scale)))


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 12.0 or h <= 12.0:
		return

	var outer_rect := Rect2(Vector2(0.5, 0.5), Vector2(w - 1.0, h - 1.0))
	var outer_sb := StyleBoxFlat.new()
	outer_sb.bg_color = bg_color
	outer_sb.border_color = border_color
	outer_sb.set_border_width_all(1)
	outer_sb.set_corner_radius_all(8)
	draw_style_box(outer_sb, outer_rect)

	# Delicate inset inner Mushaf cartouche frame
	var inset := 4.5
	var inner_rect := Rect2(Vector2(inset, inset), Vector2(w - inset * 2.0, h - inset * 2.0))
	if inner_rect.size.x > 8.0 and inner_rect.size.y > 8.0:
		var inner_sb := StyleBoxFlat.new()
		inner_sb.bg_color = Color(accent_color.r, accent_color.g, accent_color.b, 0.04)
		inner_sb.border_color = Color(accent_color, 0.48)
		inner_sb.set_border_width_all(1)
		inner_sb.set_corner_radius_all(5)
		draw_style_box(inner_sb, inner_rect)

	var mid_y := h * 0.5
	var side_w := clampf(h * 0.85, 36.0, 54.0)
	if w < side_w * 2.6:
		return

	var divider_color := Color(accent_color, 0.42)
	var rosette_stroke := Color(accent_color, 0.86)
	var rosette_fill := Color(accent_color, 0.14)
	var rosette_r := clampf(h * 0.24, 7.5, 11.5)

	# Symmetrical left & right ornamental medallions + cartouche divider wings
	for is_right in [false, true]:
		var dir := -1.0 if is_right else 1.0
		var edge_x := w - inset if is_right else inset
		var div_x := w - side_w if is_right else side_w
		var ros_center := Vector2((edge_x + div_x) * 0.5, mid_y)

		# Pointed divider bracket separating rosette compartment from title area
		var top_y := inset + 4.0
		var bot_y := h - inset - 4.0
		var bow := 5.0 * dir
		var div_pts := PackedVector2Array([
			Vector2(div_x, top_y),
			Vector2(div_x + bow, mid_y),
			Vector2(div_x, bot_y),
		])
		draw_polyline(div_pts, divider_color, 1.1, true)
		_draw_diamond(Vector2(div_x + bow, mid_y), 2.3, Color(accent_color, 0.72))

		# Subtle horizontal hairline wings framing the title inside the cartouche
		var wing_len := clampf((w - side_w * 2.0) * 0.08, 8.0, 22.0)
		var wing_start := Vector2(div_x + bow + 4.0 * dir, mid_y)
		var wing_end := wing_start + Vector2(wing_len * dir, 0.0)
		draw_line(wing_start, wing_end, Color(accent_color, 0.30), 1.0, true)
		_draw_diamond(wing_end, 1.8, Color(accent_color, 0.55))

		# 8-lobed Mushaf rosette medallion matching AyahSymbol
		_draw_rosette(ros_center, rosette_r, rosette_fill, rosette_stroke)
		_draw_diamond(ros_center, maxf(1.8, rosette_r * 0.22), rosette_stroke)

	# Subtle center top & bottom diamond finials
	_draw_diamond(Vector2(w * 0.5, inset), 2.2, Color(accent_color, 0.65))
	_draw_diamond(Vector2(w * 0.5, h - inset), 2.2, Color(accent_color, 0.65))


func _draw_rosette(center: Vector2, radius: float, fill: Color, stroke: Color) -> void:
	const SEGMENTS := 48
	var pts := PackedVector2Array()
	pts.resize(SEGMENTS)
	for i in SEGMENTS:
		var angle := float(i) * TAU / float(SEGMENTS)
		var petal := 0.5 + 0.5 * cos(8.0 * angle)
		var rad := radius * (0.84 + 0.16 * petal)
		pts[i] = center + Vector2(cos(angle), sin(angle)) * rad
	draw_colored_polygon(pts, fill)
	var closed := pts
	closed.append(pts[0])
	draw_polyline(closed, stroke, 1.1, true)
	draw_arc(center, radius * 0.64, 0.0, TAU, 28, Color(stroke, 0.42), 0.85, true)


func _draw_diamond(center: Vector2, half: float, color: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0.0, -half),
		center + Vector2(half, 0.0),
		center + Vector2(0.0, half),
		center + Vector2(-half, 0.0),
	])
	draw_colored_polygon(pts, color)
