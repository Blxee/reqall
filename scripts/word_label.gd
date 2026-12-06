extends Label
class_name WordLabel
## Inspector-editable word label with memorization hide/reveal state.

signal aya_pressed(surah_num: int, verse_num: int)

@export var hidden_font_color: Color = Color(0.0, 0.0, 0.0, 0.0)
@export var hidden_style: StyleBox

var surah_number: int = 0
var verse_number: int = 0

var _shown_color: Color = Color.WHITE
var _shown_style: StyleBox
var _has_shown_color: bool = false
var _is_hidden: bool = false
var _base_font_size: int = 34


func _ready() -> void:
	_capture_inspector_defaults()
	_apply_visibility()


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
	_base_font_size = maxi(12, get_theme_font_size("font_size") + font_size_boost)
	if font_size_boost != 0:
		add_theme_font_size_override("font_size", _base_font_size)


func set_font_scale(scale_factor: float) -> void:
	var target := maxi(12, roundi(float(_base_font_size) * scale_factor))
	add_theme_font_size_override("font_size", target)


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
