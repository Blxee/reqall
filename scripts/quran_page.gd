extends Control
class_name QuranPage
## Renders a single Mushaf page by instantiating inspector-editable component scenes.

@export var word_scene: PackedScene = preload("res://scenes/word_label.tscn")
@export var surah_banner_scene: PackedScene = preload("res://scenes/surah_banner.tscn")
@export var ayah_symbol_scene: PackedScene = preload("res://scenes/ayah_symbol.tscn")
@export var hizb_symbol_scene: PackedScene = preload("res://scenes/hizb_symbol.tscn")
@export var sajda_symbol_scene: PackedScene = preload("res://scenes/sajda_symbol.tscn")
@export var intro_font_size_boost: int = 4

var page_number: int = 2
var memorize_mode: bool = false

var _page_data: Dictionary = {}
var _revealed_verses: Dictionary = {} # "surah:verse" -> true
var _verse_word_nodes: Dictionary = {} # "surah:verse" -> Array[WordLabel]

@onready var _lines_box: VBoxContainer = %LinesBox
@onready var _footer_page: Label = %FooterPageLabel


func _ready() -> void:
	if not _page_data.is_empty():
		_rebuild()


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
	for child in _lines_box.get_children():
		child.queue_free()

	if _page_data.is_empty():
		return

	_footer_page.text = str(int(_page_data.get("page_number", page_number)))

	var is_intro := str(_page_data.get("is_intro", "")) == "1"
	var boost := intro_font_size_boost if is_intro else 0
	_lines_box.add_theme_constant_override("separation", 12 if is_intro else 4)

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
			_lines_box.add_child(built["row"])
			last_surah_num = built["last_surah"]
			last_verse_num = built["last_verse"]

	_refresh_all_verses_visibility()


func _build_surah_banner(line_data: Dictionary, font_size_boost: int) -> Control:
	var banner: SurahBanner = surah_banner_scene.instantiate()
	banner.set_surah(
		str(line_data.get("surah_title", "")),
		str(line_data.get("surah_title_ar", "")),
		font_size_boost
	)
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
			tokens.append(hizb_symbol_scene.instantiate())

		tokens.append(_make_word_label(str(w.get("text", "")), cur_surah, cur_verse, font_size_boost))

		if is_last_word and has_sajda:
			tokens.append(sajda_symbol_scene.instantiate())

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
	if surah_num > 0 and verse_num > 0:
		symbol.aya_pressed.connect(toggle_verse_visibility)
	return symbol
