extends Control
class_name QuranPage
## Renders a single Mushaf page with white text and symbols on a black background.

const TEXT_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const SYMBOL_COLOR := Color(0.85, 0.85, 0.85, 1.0)
const BORDER_COLOR := Color(0.35, 0.35, 0.35, 1.0)
const BANNER_BG := Color(0.07, 0.07, 0.07, 1.0)

@export var base_font_size: int = 30

var page_number: int = 2
var _page_data: Dictionary = {}

var _medallion_style: StyleBoxFlat
var _banner_style: StyleBoxFlat

@onready var _lines_box: VBoxContainer = %LinesBox
@onready var _footer_page: Label = %FooterPageLabel


func _ready() -> void:
	_init_styles()
	if not _page_data.is_empty():
		_rebuild()


func _init_styles() -> void:
	if _medallion_style != null:
		return
	_medallion_style = StyleBoxFlat.new()
	_medallion_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	_medallion_style.border_color = SYMBOL_COLOR
	_medallion_style.set_border_width_all(1)
	_medallion_style.set_corner_radius_all(999)
	_medallion_style.content_margin_left = 7
	_medallion_style.content_margin_right = 7
	_medallion_style.content_margin_top = 1
	_medallion_style.content_margin_bottom = 1

	_banner_style = StyleBoxFlat.new()
	_banner_style.bg_color = BANNER_BG
	_banner_style.border_color = BORDER_COLOR
	_banner_style.set_border_width_all(1)
	_banner_style.set_corner_radius_all(6)
	_banner_style.content_margin_left = 14
	_banner_style.content_margin_right = 14
	_banner_style.content_margin_top = 4
	_banner_style.content_margin_bottom = 4


func load_page(p_number: int) -> void:
	page_number = clampi(p_number, QuranRepo.PAGE_MIN, QuranRepo.PAGE_MAX)
	_page_data = QuranRepo.get_page(page_number)
	if is_node_ready():
		_rebuild()


func _rebuild() -> void:
	_init_styles()
	for child in _lines_box.get_children():
		child.queue_free()

	if _page_data.is_empty():
		return

	_footer_page.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_footer_page.text = QuranRepo.to_arabic_indic(_page_data.get("page_number", page_number))

	var is_intro := str(_page_data.get("is_intro", "")) == "1"
	var word_font_size := base_font_size + (4 if is_intro else 0)
	_lines_box.add_theme_constant_override("separation", 12 if is_intro else 4)

	for line_variant in _page_data.get("lines", []):
		if typeof(line_variant) != TYPE_DICTIONARY:
			continue
		var line_data: Dictionary = line_variant
		if str(line_data.get("is_surah_title", "")) == "1":
			_lines_box.add_child(_build_surah_banner(line_data, word_font_size))
		else:
			_lines_box.add_child(_build_text_line(line_data, is_intro, word_font_size))


func _build_surah_banner(line_data: Dictionary, word_font_size: int) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _banner_style)

	var lbl := Label.new()
	var custom_title := str(line_data.get("surah_title", "")).strip_edges()
	if not custom_title.is_empty():
		lbl.text = custom_title
		lbl.add_theme_font_override("font", QuranRepo.MUSHAF_FONT)
	else:
		lbl.text = str(line_data.get("surah_title_ar", ""))
		lbl.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)

	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.text_direction = Control.TEXT_DIRECTION_RTL
	lbl.add_theme_font_size_override("font_size", maxi(20, word_font_size - 2))
	lbl.add_theme_color_override("font_color", TEXT_COLOR)

	panel.add_child(lbl)
	return panel


func _build_text_line(line_data: Dictionary, is_intro: bool, word_font_size: int) -> Control:
	var row := HBoxContainer.new()
	row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 4)

	var words: Array = line_data.get("words", [])
	var swvn := str(line_data.get("starts_with_verse_number", "")).strip_edges()
	if words.is_empty() and swvn.is_empty():
		return row

	var justify := _should_justify_line(words, swvn, is_intro)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN if justify else BoxContainer.ALIGNMENT_CENTER

	var tokens: Array[Control] = []
	if not swvn.is_empty():
		tokens.append(_make_verse_medallion(swvn, word_font_size))

	for w_variant in words:
		var w: Dictionary = w_variant
		var verse_dict: Dictionary = w.get("verse", {})
		var is_last_word := str(w.get("is_last_word", "")) == "1"
		var is_first_tomon := str(w.get("is_first_tomon", "")) == "1"
		var has_sajda := str(verse_dict.get("sajda", "")) == "1"
		var is_num_break := str(verse_dict.get("is_number_linebreak", "")) == "1"

		if is_first_tomon:
			tokens.append(_make_tomon_badge(word_font_size))

		tokens.append(_make_word_label(str(w.get("text", "")), word_font_size))

		if is_last_word and has_sajda:
			tokens.append(_make_sajda_marker(word_font_size))

		if is_last_word and not is_num_break:
			tokens.append(_make_verse_medallion(str(verse_dict.get("verse_number", "")), word_font_size))

	for i in tokens.size():
		row.add_child(tokens[i])
		if justify and i < tokens.size() - 1:
			var spacer := Control.new()
			spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(spacer)

	return row


func _should_justify_line(words: Array, swvn: String, is_intro: bool) -> bool:
	if is_intro:
		return false
	if words.size() <= 3 and swvn.is_empty():
		return false
	if words.size() <= 4:
		var last_word: Dictionary = words[words.size() - 1]
		var verse_dict: Dictionary = last_word.get("verse", {})
		if str(verse_dict.get("is_last_verse", "")) == "1":
			return false
	return true


func _make_word_label(word_text: String, word_font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = word_text.strip_edges()
	lbl.text_direction = Control.TEXT_DIRECTION_RTL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.add_theme_font_override("font", QuranRepo.MUSHAF_FONT)
	lbl.add_theme_font_size_override("font_size", word_font_size)
	lbl.add_theme_color_override("font_color", TEXT_COLOR)
	return lbl


func _make_verse_medallion(verse_number_str: String, word_font_size: int) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.add_theme_stylebox_override("panel", _medallion_style)

	var lbl := Label.new()
	lbl.text = QuranRepo.to_arabic_indic(verse_number_str)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	lbl.add_theme_font_size_override("font_size", maxi(13, int(round(word_font_size * 0.56))))
	lbl.add_theme_color_override("font_color", SYMBOL_COLOR)
	panel.add_child(lbl)
	return panel


func _make_sajda_marker(word_font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = "۩"
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.add_theme_font_override("font", QuranRepo.MUSHAF_FONT)
	lbl.add_theme_font_size_override("font_size", word_font_size)
	lbl.add_theme_color_override("font_color", SYMBOL_COLOR)
	return lbl


func _make_tomon_badge(word_font_size: int) -> Control:
	var badge := _RubElHizbControl.new()
	var dim := maxi(16, int(round(word_font_size * 0.65)))
	badge.custom_minimum_size = Vector2(dim, dim)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.star_color = SYMBOL_COLOR
	return badge


class _RubElHizbControl extends Control:
	var star_color: Color = Color(0.85, 0.85, 0.85, 1.0)

	func _draw() -> void:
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
		draw_polyline(pts_a + PackedVector2Array([pts_a[0]]), star_color, 1.5, true)
		draw_polyline(pts_b + PackedVector2Array([pts_b[0]]), star_color, 1.5, true)
		draw_circle(center, 2.0, star_color)
