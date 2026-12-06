extends Control
class_name QuranReader
## Gruvbox-themed Mushaf page viewer with subtle ayah gradient color-coding and memorization mode.

const GruvboxTheme := preload("res://scripts/gruvbox_theme.gd")

@export var min_swipe_distance: float = 80.0
@export var default_theme_mode: GruvboxTheme.Mode = GruvboxTheme.Mode.DARK

var current_page: int = QuranRepo.PAGE_MIN
var memorize_mode: bool = false
var theme_mode: GruvboxTheme.Mode = GruvboxTheme.Mode.DARK

var _touch_start: Vector2 = Vector2.ZERO
var _is_touching: bool = false

@onready var _backdrop: ColorRect = $BlackBackdrop
@onready var _page: QuranPage = %PageView
@onready var _memorize_btn: Button = %MemorizeBtn
@onready var _theme_btn: Button = %ThemeBtn


func _ready() -> void:
	theme_mode = default_theme_mode
	_memorize_btn.toggled.connect(_on_memorize_toggled)
	_theme_btn.toggled.connect(_on_theme_toggled)
	_theme_btn.set_pressed_no_signal(theme_mode == GruvboxTheme.Mode.LIGHT)
	_update_memorize_label()
	_update_theme_label()
	_apply_theme()
	go_to_page(current_page)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.index == 0:
			_touch_start = event.position
			_is_touching = true
		elif not event.pressed and event.index == 0 and _is_touching:
			_is_touching = false
			var delta: Vector2 = event.position - _touch_start
			if delta.length() >= min_swipe_distance:
				if abs(delta.x) > abs(delta.y):
					if delta.x > 0:
						next_page()
					else:
						prev_page()


func set_memorize_mode(enabled: bool) -> void:
	memorize_mode = enabled
	_memorize_btn.set_pressed_no_signal(enabled)
	_update_memorize_label()
	_page.set_memorize_mode(enabled)


func set_theme_mode(mode: GruvboxTheme.Mode) -> void:
	theme_mode = mode
	_theme_btn.set_pressed_no_signal(mode == GruvboxTheme.Mode.LIGHT)
	_update_theme_label()
	_apply_theme()


func _on_memorize_toggled(toggled_on: bool) -> void:
	memorize_mode = toggled_on
	_update_memorize_label()
	_page.set_memorize_mode(toggled_on)


func _on_theme_toggled(toggled_on: bool) -> void:
	theme_mode = GruvboxTheme.Mode.LIGHT if toggled_on else GruvboxTheme.Mode.DARK
	_update_theme_label()
	_apply_theme()


func _update_memorize_label() -> void:
	_memorize_btn.text = "Hide Ayas: ON" if memorize_mode else "Hide Ayas: OFF"


func _update_theme_label() -> void:
	_theme_btn.text = "Theme: Light" if theme_mode == GruvboxTheme.Mode.LIGHT else "Theme: Dark"


func _apply_theme() -> void:
	var p := GruvboxTheme.get_palette(theme_mode)
	_backdrop.color = p["bg0"]
	_style_top_button(_memorize_btn, p, true)
	_style_top_button(_theme_btn, p, false)
	_page.set_theme_mode(theme_mode)


func _style_top_button(btn: Button, p: Dictionary, highlight_when_pressed: bool) -> void:
	var normal_sb := _make_pill_style(p["bg1"], p["bg2"])
	var hover_sb := _make_pill_style(p["bg2"], p["bg3"])
	var pressed_bg: Color = p["yellow0"] if highlight_when_pressed else p["bg2"]
	var pressed_border: Color = p["yellow1"] if highlight_when_pressed else p["bg3"]
	var pressed_sb := _make_pill_style(pressed_bg, pressed_border)

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("hover_pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)

	btn.add_theme_color_override("font_color", p["fg2"])
	btn.add_theme_color_override("font_hover_color", p["fg0"])
	var pressed_fg: Color = p["bg0"] if highlight_when_pressed else p["fg0"]
	btn.add_theme_color_override("font_pressed_color", pressed_fg)
	btn.add_theme_color_override("font_hover_pressed_color", pressed_fg)


func _make_pill_style(bg_color: Color, border_color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_right = 6
	sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 12.0
	sb.content_margin_top = 5.0
	sb.content_margin_right = 12.0
	sb.content_margin_bottom = 5.0
	return sb


func go_to_page(page_number: int) -> void:
	current_page = clampi(page_number, QuranRepo.PAGE_MIN, QuranRepo.PAGE_MAX)
	_page.memorize_mode = memorize_mode
	_page.theme_mode = theme_mode
	_page.load_page(current_page)


func next_page() -> void:
	if current_page < QuranRepo.PAGE_MAX:
		go_to_page(current_page + 1)


func prev_page() -> void:
	if current_page > QuranRepo.PAGE_MIN:
		go_to_page(current_page - 1)
