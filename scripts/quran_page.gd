extends Control
class_name QuranPage
## Renders a single Mushaf page with white text/symbols on black and togglable ayah hiding.

const TEXT_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const HIDDEN_TEXT_COLOR := Color(0.0, 0.0, 0.0, 0.0)
const SYMBOL_COLOR := Color(0.85, 0.85, 0.85, 1.0)
const BORDER_COLOR := Color(0.35, 0.35, 0.35, 1.0)
const BANNER_BG := Color(0.07, 0.07, 0.07, 1.0)
const HIDDEN_WORD_BG := Color(0.11, 0.11, 0.11, 1.0)
const HIDDEN_WORD_BORDER := Color(0.22, 0.22, 0.22, 1.0)

@export var base_font_size: int = 30

var page_number: int = 2
var memorize_mode: bool = false

var _page_data: Dictionary = {}
var _revealed_verses: Dictionary = {} # "surah:verse" -> true
var _verse_word_nodes: Dictionary = {} # "surah:verse" -> Array[Label]

var _medallion_style: StyleBoxFlat
var _banner_style: StyleBoxFlat
var _hidden_word_style: StyleBoxFlat
var _empty_style: StyleBoxEmpty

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

	_hidden_word_style = StyleBoxFlat.new()
	_hidden_word_style.bg_color = HIDDEN_WORD_BG
	_hidden_word_style.border_color = HIDDEN_WORD_BORDER
	_hidden_word_style.border_width_bottom = 1
	_hidden_word_style.set_corner_radius_all(4)
	_hidden_word_style.content_margin_left = 2
	_hidden_word_style.content_margin_right = 2

	_empty_style = StyleBoxEmpty.new()


func load_page(p_number: int) -> void:
	page_number = clampi(p_number, QuranRepo.PAGE_MIN, QuranRepo.PAGE_MAX)
	_page_data = QuranRepo.get_page(page_number)
	_revealed_verses.clear()
	if is_node_ready():
		_rebuild()


func set_memorize_mode(enabled: bool) -> void:
	memorize_mode = enabled
	_revealed_verses.clear()
	_refresh_all_verses_visibility()


func reset_hidden_verses() -> void:
	_revealed_verses.clear()
	_refresh_all_verses_visibility()


func is_verse_visible(surah_num: int, verse_num: int) -> bool:
	if not memorize_mode:
		return true
	return _revealed_verses.has(_verse_key(surah_num, verse_num))


func toggle_verse_visibility(surah_num: int, verse_num: int) -> void:
	if not memorize_mode or surah_num <= 0 or verse_num <= 0:
		return
	var key := _verse_key(surah_num, verse_num)
	if _revealed_verses.has(key):
		_revealed_verses.erase(key)
	else:
		_revealed_verses[key] = true
	_apply_verse_visibility(key)


func _verse_key(surah_num: int, verse_num: int) -> String:
	return "%d:%d" % [surah_num, verse_num]


func _refresh_all_verses_visibility() -> void:
	if _medallion_style == null:
		return
	for key: String in _verse_word_nodes.keys():
		_apply_verse_visibility(key)


func _apply_verse_visibility(key: String) -> void:
	if not _verse_word_nodes.has(key):
		return
	var shown := (not memorize_mode) or _revealed_verses.has(key)
	for lbl: Label in _verse_word_nodes[key]:
		if not is_instance_valid(lbl):
			continue
		lbl.add_theme_color_override("font_color", TEXT_COLOR if shown else HIDDEN_TEXT_COLOR)
		lbl.add_theme_stylebox_override("normal", _empty_style if shown else _hidden_word_style)


func _rebuild() -> void:
	_init_styles()
	_verse_word_nodes.clear()
	for child in _lines_box.get_children():
		child.queue_free()

	if _page_data.is_empty():
		return

	_footer_page.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_footer_page.text = str(int(_page_data.get("page_number", page_number)))

	var is_intro := str(_page_data.get("is_intro", "")) == "1"
	var word_font_size := base_font_size + (4 if is_intro else 0)
	_lines_box.add_theme_constant_override("separation", 12 if is_intro else 4)

	var last_surah_num := 0
	var last_verse_num := 0
	for line_variant in _page_data.get("lines", []):
		if typeof(line_variant) != TYPE_DICTIONARY:
			continue
		var line_data: Dictionary = line_variant
		if str(line_data.get("is_surah_title", "")) == "1":
			_lines_box.add_child(_build_surah_banner(line_data, word_font_size))
		else:
			var built := _build_text_line(line_data, is_intro, word_font_size, last_surah_num, last_verse_num)
			_lines_box.add_child(built["row"])
			last_surah_num = built["last_surah"]
			last_verse_num = built["last_verse"]

	_refresh_all_verses_visibility()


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


func _build_text_line(
	line_data: Dictionary,
	is_intro: bool,
	word_font_size: int,
	prev_surah: int,
	prev_verse: int
) -> Dictionary:
	var row := HBoxContainer.new()
	row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 4)

	var words: Array = line_data.get("words", [])
	var swvn := str(line_data.get("starts_with_verse_number", "")).strip_edges()
	if words.is_empty() and swvn.is_empty():
		return {"row": row, "last_surah": prev_surah, "last_verse": prev_verse}

	var justify := _should_justify_line(words, swvn, is_intro)
	row.alignment = BoxContainer.ALIGNMENT_BEGIN if justify else BoxContainer.ALIGNMENT_CENTER

	var tokens: Array[Control] = []
	if not swvn.is_empty():
		var first_surah := int(words[0].get("surah_number", prev_surah)) if not words.is_empty() else prev_surah
		var wrap_surah := prev_surah if prev_surah > 0 else first_surah
		tokens.append(_make_verse_medallion(swvn, word_font_size, wrap_surah, int(swvn)))

	var cur_surah := prev_surah
	var cur_verse := prev_verse
	for w_variant in words:
		var w: Dictionary = w_variant
		var verse_dict: Dictionary = w.get("verse", {})
		cur_surah = int(w.get("surah_number", 0))
		cur_verse = int(verse_dict.get("verse_number", 0))
		var is_last_word := str(w.get("is_last_word", "")) == "1"
		var is_first_tomon := str(w.get("is_first_tomon", "")) == "1"
		var has_sajda := str(verse_dict.get("sajda", "")) == "1"
		var is_num_break := str(verse_dict.get("is_number_linebreak", "")) == "1"

		if is_first_tomon:
			tokens.append(_make_tomon_badge(word_font_size))

		tokens.append(_make_word_label(str(w.get("text", "")), cur_surah, cur_verse, word_font_size))

		if is_last_word and has_sajda:
			tokens.append(_make_sajda_marker(word_font_size))

		if is_last_word and not is_num_break:
			tokens.append(_make_verse_medallion(str(cur_verse), word_font_size, cur_surah, cur_verse))

	for i in tokens.size():
		row.add_child(tokens[i])
		if justify and i < tokens.size() - 1:
			var spacer := Control.new()
			spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(spacer)

	return {"row": row, "last_surah": cur_surah, "last_verse": cur_verse}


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


func _make_word_label(word_text: String, surah_num: int, verse_num: int, word_font_size: int) -> Label:
	var lbl := Label.new()
	lbl.text = word_text.strip_edges()
	lbl.text_direction = Control.TEXT_DIRECTION_RTL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	lbl.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	lbl.add_theme_font_override("font", QuranRepo.MUSHAF_FONT)
	lbl.add_theme_font_size_override("font_size", word_font_size)
	lbl.add_theme_color_override("font_color", TEXT_COLOR)
	lbl.add_theme_stylebox_override("normal", _empty_style)

	var vkey := _verse_key(surah_num, verse_num)
	if not _verse_word_nodes.has(vkey):
		_verse_word_nodes[vkey] = []
	_verse_word_nodes[vkey].append(lbl)

	lbl.gui_input.connect(_on_aya_gui_input.bind(surah_num, verse_num))
	return lbl


func _make_verse_medallion(verse_number_str: String, word_font_size: int, surah_num: int, verse_num: int) -> Control:
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.add_theme_stylebox_override("panel", _medallion_style)

	var lbl := Label.new()
	lbl.text = verse_number_str.strip_edges()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	lbl.add_theme_font_size_override("font_size", maxi(13, int(round(word_font_size * 0.56))))
	lbl.add_theme_color_override("font_color", SYMBOL_COLOR)
	panel.add_child(lbl)

	if surah_num > 0 and verse_num > 0:
		panel.gui_input.connect(_on_aya_gui_input.bind(surah_num, verse_num))
	return panel


func _on_aya_gui_input(event: InputEvent, surah_num: int, verse_num: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			toggle_verse_visibility(surah_num, verse_num)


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
