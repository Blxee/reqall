@tool
extends Label
class_name WordLabel
## Inspector-editable word label with memorization hide/reveal state.

signal aya_pressed(surah_num: int, verse_num: int)

@export_range(12, 96, 1) var font_size: int = 36:
	set(value):
		font_size = maxi(12, value)
		_base_font_size = maxi(12, font_size + _font_size_boost)
		_apply_font_settings()

@export_range(0.0, 0.8, 0.05) var font_embolden: float = 0.20:
	set(value):
		font_embolden = clampf(value, 0.0, 0.8)
		_apply_font_settings()

@export var word_font: Font = preload("res://assets/fonts/aalmaghrabi.ttf"):
	set(value):
		word_font = value
		_apply_font_settings()

@export var hidden_font_color: Color = Color(0.0, 0.0, 0.0, 0.0)
@export var hidden_style: StyleBox

var surah_number: int = 0
var verse_number: int = 0

var _shown_color: Color = Color.WHITE
var _shown_style: StyleBox
var _has_shown_color: bool = false
var _is_hidden: bool = false
var _font_size_boost: int = 0
var _base_font_size: int = 36
var _font_scale: float = 1.0

static var _emboldened_font_cache: Dictionary = {}


func _ready() -> void:
	_apply_font_settings()
	_capture_inspector_defaults()
	if not Engine.is_editor_hint():
		_apply_visibility()


func _apply_font_settings() -> void:
	var target_size := maxi(12, roundi(float(_base_font_size) * _font_scale))
	add_theme_font_size_override("font_size", target_size)

	if word_font != null:
		if font_embolden <= 0.001:
			add_theme_font_override("font", word_font)
		else:
			var key := "%s:%.2f" % [word_font.resource_path, font_embolden]
			var fv: FontVariation = _emboldened_font_cache.get(key)
			if fv == null:
				fv = FontVariation.new()
				fv.base_font = word_font
				fv.variation_embolden = font_embolden
				_emboldened_font_cache[key] = fv
			add_theme_font_override("font", fv)


func _sync_hidden_style_margins() -> void:
	if hidden_style != null and _shown_style != null:
		# Match content margins between shown and hidden styleboxes to prevent layout jitter.
		hidden_style.content_margin_left = maxf(0.0, _shown_style.get_margin(SIDE_LEFT))
		hidden_style.content_margin_top = maxf(0.0, _shown_style.get_margin(SIDE_TOP))
		hidden_style.content_margin_right = maxf(0.0, _shown_style.get_margin(SIDE_RIGHT))
		hidden_style.content_margin_bottom = maxf(0.0, _shown_style.get_margin(SIDE_BOTTOM))


func _capture_inspector_defaults() -> void:
	if _has_shown_color:
		return
	_shown_color = get_theme_color("font_color")
	if has_theme_stylebox_override("normal"):
		_shown_style = get_theme_stylebox("normal")
	else:
		_shown_style = StyleBoxEmpty.new()
		_shown_style.content_margin_left = 0.0
		_shown_style.content_margin_top = 0.0
		_shown_style.content_margin_right = 0.0
		_shown_style.content_margin_bottom = 0.0
	_sync_hidden_style_margins()
	_has_shown_color = true


func setup(word_text: String, surah_num: int, verse_num: int, font_size_boost: int = 0) -> void:
	text = word_text.strip_edges()
	surah_number = surah_num
	verse_number = verse_num
	_font_size_boost = font_size_boost
	_base_font_size = maxi(12, font_size + font_size_boost)
	_apply_font_settings()


func set_font_scale(scale_factor: float) -> void:
	_font_scale = clampf(scale_factor, 0.45, 2.0)
	_apply_font_settings()


func set_ayah_palette(shown_color: Color, custom_hidden_style: StyleBox = null) -> void:
	_capture_inspector_defaults()
	_shown_color = shown_color
	if custom_hidden_style != null:
		hidden_style = custom_hidden_style
		_sync_hidden_style_margins()
	if is_node_ready():
		_apply_visibility()


func set_word_hidden(hidden: bool) -> void:
	_is_hidden = hidden
	if is_node_ready():
		_apply_visibility()


func _apply_visibility() -> void:
	_capture_inspector_defaults()
	if _is_hidden:
		add_theme_color_override("font_color", hidden_font_color)
		if hidden_style != null:
			add_theme_stylebox_override("normal", hidden_style)
	else:
		add_theme_color_override("font_color", _shown_color)
		add_theme_stylebox_override("normal", _shown_style)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			aya_pressed.emit(surah_number, verse_number)
