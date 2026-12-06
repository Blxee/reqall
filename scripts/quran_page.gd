extends Control
class_name QuranPage
## Renders a single Mushaf page by instantiating inspector-editable component scenes.

const GruvboxTheme := preload("res://scripts/gruvbox_theme.gd")

@export var word_scene: PackedScene = preload("res://scenes/word_label.tscn")
@export var surah_banner_scene: PackedScene = preload("res://scenes/surah_banner.tscn")
@export var ayah_symbol_scene: PackedScene = preload("res://scenes/ayah_symbol.tscn")
@export var hizb_symbol_scene: PackedScene = preload("res://scenes/hizb_symbol.tscn")
@export var sajda_symbol_scene: PackedScene = preload("res://scenes/sajda_symbol.tscn")
@export var intro_font_size_boost: int = 4
@export var color_code_ayahs: bool = true

var page_number: int = 2
var memorize_mode: bool = false
var color_scheme: GruvboxTheme.Scheme = GruvboxTheme.Scheme.GRUVBOX_DARK

var _page_data: Dictionary = {}
var _revealed_verses: Dictionary = {} # "surah:verse" -> true
var _verse_word_nodes: Dictionary = {} # "surah:verse" -> Array[WordLabel]
var _verse_medallions: Dictionary = {} # "surah:verse" -> Array[AyahSymbol]
var _surah_banners: Array[SurahBanner] = []
var _hizb_symbols: Array[HizbSymbol] = []
var _sajda_symbols: Array[Dictionary] = [] # {"node": Label, "surah": int, "verse": int, "base_size": int}
var _line_rows: Array[HBoxContainer] = []
var _hidden_styles_by_stop: Dictionary = {} # stop_idx -> StyleBoxFlat
var _current_scale: float = 1.0

@onready var _page_bg: ColorRect = $BlackBg
@onready var _content_margin: MarginContainer = $ContentMargin
@onready var _page_column: VBoxContainer = $ContentMargin/PageColumn
@onready var _lines_box: VBoxContainer = %LinesBox
@onready var _footer_page: Label = %FooterPageLabel


func _ready() -> void:
	if not _page_data.is_empty():
		_rebuild()
	else:
		_apply_theme()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready() and not _page_data.is_empty():
		_fit_page_to_bounds()


func set_color_scheme(scheme: GruvboxTheme.Scheme) -> void:
	color_scheme = scheme
	if is_node_ready():
		_apply_theme()


func set_theme_mode(mode: GruvboxTheme.Mode) -> void:
	set_color_scheme(GruvboxTheme.scheme_from_mode(mode))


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
	for key: String in _verse_word_nodes.keys():
		_apply_verse_visibility(key)


func _apply_verse_visibility(key: String) -> void:
	if not _verse_word_nodes.has(key):
		return
	var hidden := memorize_mode and not _revealed_verses.has(key)
	for word_lbl: WordLabel in _verse_word_nodes[key]:
		if is_instance_valid(word_lbl):
			word_lbl.set_word_hidden(hidden)


func _rebuild() -> void:
	_verse_word_nodes.clear()
	_verse_medallions.clear()
	_surah_banners.clear()
	_hizb_symbols.clear()
	_sajda_symbols.clear()
	_line_rows.clear()
	_current_scale = 1.0
	for child in _lines_box.get_children():
		_lines_box.remove_child(child)
		child.queue_free()

	if _page_data.is_empty():
		_apply_theme()
		return

	_footer_page.text = str(int(_page_data.get("page_number", page_number)))

	var is_intro := str(_page_data.get("is_intro", "")) == "1"
	var boost := intro_font_size_boost if is_intro else 0
	_lines_box.add_theme_constant_override("separation", 12 if is_intro else 2)

	var last_surah_num := 0
	var last_verse_num := 0
	for line_variant in _page_data.get("lines", []):
		if typeof(line_variant) != TYPE_DICTIONARY:
			continue
		var line_data: Dictionary = line_variant
		if str(line_data.get("is_surah_title", "")) == "1":
			_lines_box.add_child(_build_surah_banner(line_data, boost))
		else:
			var built := _build_text_line(line_data, is_intro, boost, last_surah_num, last_verse_num)
			var row: HBoxContainer = built["row"]
			_line_rows.append(row)
			_lines_box.add_child(row)
			last_surah_num = built["last_surah"]
			last_verse_num = built["last_verse"]

	_apply_theme()
	_fit_page_to_bounds()
	_refresh_all_verses_visibility()


func _build_surah_banner(line_data: Dictionary, font_size_boost: int) -> Control:
	var banner: SurahBanner = surah_banner_scene.instantiate()
	banner.set_surah(
		str(line_data.get("surah_title", "")),
		str(line_data.get("surah_title_ar", "")),
		font_size_boost
	)
	_surah_banners.append(banner)
	return banner


func _build_text_line(
	line_data: Dictionary,
	is_intro: bool,
	font_size_boost: int,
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
		tokens.append(_make_verse_medallion(swvn, wrap_surah, int(swvn)))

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
			var hizb: HizbSymbol = hizb_symbol_scene.instantiate()
			_hizb_symbols.append(hizb)
			tokens.append(hizb)

		tokens.append(_make_word_label(str(w.get("text", "")), cur_surah, cur_verse, font_size_boost))

		if is_last_word and has_sajda:
			var sajda: Label = sajda_symbol_scene.instantiate()
			_sajda_symbols.append({
				"node": sajda,
				"surah": cur_surah,
				"verse": cur_verse,
				"base_size": sajda.get_theme_font_size("font_size"),
			})
			tokens.append(sajda)

		if is_last_word and not is_num_break:
			tokens.append(_make_verse_medallion(str(cur_verse), cur_surah, cur_verse))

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


func _make_word_label(word_text: String, surah_num: int, verse_num: int, font_size_boost: int) -> WordLabel:
	var lbl: WordLabel = word_scene.instantiate()
	lbl.setup(word_text, surah_num, verse_num, font_size_boost)

	var vkey := _verse_key(surah_num, verse_num)
	if not _verse_word_nodes.has(vkey):
		_verse_word_nodes[vkey] = []
	_verse_word_nodes[vkey].append(lbl)

	lbl.aya_pressed.connect(toggle_verse_visibility)
	return lbl


func _make_verse_medallion(verse_number_str: String, surah_num: int, verse_num: int) -> AyahSymbol:
	var symbol: AyahSymbol = ayah_symbol_scene.instantiate()
	symbol.setup(verse_number_str, surah_num, verse_num)
	var vkey := _verse_key(surah_num, verse_num)
	if not _verse_medallions.has(vkey):
		_verse_medallions[vkey] = []
	_verse_medallions[vkey].append(symbol)
	if surah_num > 0 and verse_num > 0:
		symbol.aya_pressed.connect(toggle_verse_visibility)
	return symbol


func _get_verse_colors(surah_num: int, verse_num: int) -> Dictionary:
	var p := GruvboxTheme.get_palette(color_scheme)
	if not color_code_ayahs or surah_num <= 0 or verse_num <= 0:
		return {
			"stop_index": -1,
			"text_color": p["fg1"],
			"medallion_color": p["fg3"],
			"medallion_bg": Color(0, 0, 0, 0),
			"hidden_bg": p["bg0_s"],
			"hidden_border": p["bg2"],
		}
	var global_idx := QuranRepo.get_global_ayah_index(surah_num, verse_num)
	return GruvboxTheme.get_ayah_style(color_scheme, global_idx)


func _get_hidden_style_for_verse(colors: Dictionary) -> StyleBoxFlat:
	var stop_key := int(colors.get("stop_index", -1))
	if _hidden_styles_by_stop.has(stop_key):
		return _hidden_styles_by_stop[stop_key]
	var sb := StyleBoxFlat.new()
	sb.bg_color = colors["hidden_bg"]
	sb.border_color = colors["hidden_border"]
	sb.border_width_bottom = 1
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_right = 4
	sb.corner_radius_bottom_left = 4
	_hidden_styles_by_stop[stop_key] = sb
	return sb


func _apply_theme() -> void:
	var p := GruvboxTheme.get_palette(color_scheme)
	_hidden_styles_by_stop.clear()

	if is_instance_valid(_page_bg):
		_page_bg.color = p["bg0"]
	if is_instance_valid(_footer_page):
		_footer_page.add_theme_color_override("font_color", p["fg4"])

	var b_acc: Color = p.get("banner_accent", p["yellow1"])
	var banner_border: Color = p["bg3"].lerp(b_acc, 0.35)
	var banner_accent: Color = p["fg3"].lerp(b_acc, 0.55)
	for banner: SurahBanner in _surah_banners:
		if is_instance_valid(banner):
			banner.set_theme_colors(p["bg1"], banner_border, p["fg0"], banner_accent)

	var h_acc: Color = p.get("hizb_accent", p["yellow0"])
	var hizb_color: Color = p["fg3"].lerp(h_acc, 0.55)
	for hizb: HizbSymbol in _hizb_symbols:
		if is_instance_valid(hizb):
			hizb.star_color = hizb_color

	for sajda_info: Dictionary in _sajda_symbols:
		var sajda: Label = sajda_info.get("node")
		if is_instance_valid(sajda):
			var sc := _get_verse_colors(int(sajda_info.get("surah", 0)), int(sajda_info.get("verse", 0)))
			sajda.add_theme_color_override("font_color", sc["medallion_color"])

	for key: String in _verse_word_nodes.keys():
		var words: Array = _verse_word_nodes[key]
		if words.is_empty():
			continue
		var first_lbl: WordLabel = words[0]
		var vc := _get_verse_colors(first_lbl.surah_number, first_lbl.verse_number)
		var hidden_sb := _get_hidden_style_for_verse(vc)
		for lbl: WordLabel in words:
			if is_instance_valid(lbl):
				lbl.set_ayah_palette(vc["text_color"], hidden_sb)

	for key: String in _verse_medallions.keys():
		var meds: Array = _verse_medallions[key]
		if meds.is_empty():
			continue
		var first_med: AyahSymbol = meds[0]
		var vc := _get_verse_colors(first_med.surah_number, first_med.verse_number)
		for sym: AyahSymbol in meds:
			if is_instance_valid(sym):
				sym.set_theme_colors(vc["medallion_color"], vc["medallion_bg"], vc["medallion_color"])


func _fit_page_to_bounds() -> void:
	if not is_instance_valid(_lines_box) or not is_instance_valid(_content_margin):
		return
	var target_size := size if (size.x > 10.0 and size.y > 10.0) else Vector2(720.0, 1000.0)
	var margin_h := float(_content_margin.get_theme_constant("margin_left") + _content_margin.get_theme_constant("margin_right"))
	var margin_v := float(_content_margin.get_theme_constant("margin_top") + _content_margin.get_theme_constant("margin_bottom"))
	var col_sep := float(_page_column.get_theme_constant("separation"))
	var footer_h := _footer_page.get_combined_minimum_size().y
	var avail_w := maxf(160.0, target_size.x - margin_h)
	var avail_h := maxf(160.0, target_size.y - margin_v - col_sep - footer_h)

	if not is_equal_approx(_current_scale, 1.0):
		_apply_content_scale(1.0)

	var needed := _lines_box.get_combined_minimum_size()
	if needed.x <= avail_w and needed.y <= avail_h:
		return

	var scale_factor := clampf(minf(avail_w / maxf(1.0, needed.x), avail_h / maxf(1.0, needed.y)) * 0.985, 0.45, 1.0)
	_apply_content_scale(scale_factor)

	needed = _lines_box.get_combined_minimum_size()
	if needed.x > avail_w or needed.y > avail_h:
		var refine := clampf(minf(avail_w / maxf(1.0, needed.x), avail_h / maxf(1.0, needed.y)) * 0.985, 0.45, 1.0)
		_apply_content_scale(clampf(scale_factor * refine, 0.45, 1.0))


func _apply_content_scale(scale_factor: float) -> void:
	_current_scale = scale_factor
	var is_intro := str(_page_data.get("is_intro", "")) == "1"
	var base_vsep := 12.0 if is_intro else 2.0
	_lines_box.add_theme_constant_override("separation", maxi(1, roundi(base_vsep * scale_factor)))
	var hsep := maxi(1, roundi(4.0 * scale_factor))
	for row: HBoxContainer in _line_rows:
		if is_instance_valid(row):
			row.add_theme_constant_override("separation", hsep)

	for banner: SurahBanner in _surah_banners:
		if is_instance_valid(banner):
			banner.set_font_scale(scale_factor)

	for hizb: HizbSymbol in _hizb_symbols:
		if is_instance_valid(hizb):
			hizb.set_display_scale(scale_factor)

	for sajda_info: Dictionary in _sajda_symbols:
		var sajda: Label = sajda_info.get("node")
		if is_instance_valid(sajda):
			var base_sz := int(sajda_info.get("base_size", 34))
			sajda.add_theme_font_size_override("font_size", maxi(12, roundi(float(base_sz) * scale_factor)))

	for words: Array in _verse_word_nodes.values():
		for lbl: WordLabel in words:
			if is_instance_valid(lbl):
				lbl.set_font_scale(scale_factor)

	for meds: Array in _verse_medallions.values():
		for sym: AyahSymbol in meds:
			if is_instance_valid(sym):
				sym.set_display_scale(scale_factor)
