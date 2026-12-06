extends Control
class_name QuranReader
## Multi-scheme (Gruvbox / Tokyo Night) Mushaf page viewer with subtle ayah gradient color-coding and memorization mode.

const GruvboxTheme := preload("res://scripts/gruvbox_theme.gd")

@export var min_swipe_distance: float = 80.0
@export var default_scheme: GruvboxTheme.Scheme = GruvboxTheme.Scheme.GRUVBOX_DARK

var current_page: int = QuranRepo.PAGE_MIN
var memorize_mode: bool = false
var color_scheme: GruvboxTheme.Scheme = GruvboxTheme.Scheme.GRUVBOX_DARK

var _touch_start: Vector2 = Vector2.ZERO
var _is_touching: bool = false

@onready var _backdrop: ColorRect = $BlackBackdrop
@onready var _page: QuranPage = %PageView
@onready var _memorize_btn: Button = %MemorizeBtn
@onready var _theme_btn: OptionButton = %ThemeBtn


func _ready() -> void:
	color_scheme = default_scheme
	_populate_scheme_selector()
	_memorize_btn.toggled.connect(_on_memorize_toggled)
	_theme_btn.item_selected.connect(_on_scheme_selected)
	_sync_scheme_selector()
	_update_memorize_label()
	_apply_theme()
	go_to_page(current_page)


func _populate_scheme_selector() -> void:
	_theme_btn.clear()
	for scheme_id: GruvboxTheme.Scheme in GruvboxTheme.SCHEME_ORDER:
		_theme_btn.add_item(GruvboxTheme.get_scheme_name(scheme_id), int(scheme_id))


func _sync_scheme_selector() -> void:
	var idx := _theme_btn.get_item_index(int(color_scheme))
	if idx >= 0:
		_theme_btn.select(idx)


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


func set_color_scheme(scheme: GruvboxTheme.Scheme) -> void:
	color_scheme = scheme
	_sync_scheme_selector()
	_apply_theme()


func set_theme_mode(mode: GruvboxTheme.Mode) -> void:
	set_color_scheme(GruvboxTheme.scheme_from_mode(mode))


func next_color_scheme() -> void:
	var order := GruvboxTheme.SCHEME_ORDER
	var idx := order.find(color_scheme)
	var next_idx := (idx + 1) % order.size()
	set_color_scheme(order[next_idx])


func _on_memorize_toggled(toggled_on: bool) -> void:
	memorize_mode = toggled_on
	_update_memorize_label()
	_page.set_memorize_mode(toggled_on)


func _on_scheme_selected(index: int) -> void:
	var scheme_id := _theme_btn.get_item_id(index) as GruvboxTheme.Scheme
	color_scheme = scheme_id
	_apply_theme()


func _update_memorize_label() -> void:
	_memorize_btn.text = "Hide Ayas: ON" if memorize_mode else "Hide Ayas: OFF"


func _apply_theme() -> void:
	var p := GruvboxTheme.get_palette(color_scheme)
	_backdrop.color = p["bg0"]
	_style_top_button(_memorize_btn, p, true)
	_style_top_button(_theme_btn, p, false)
	_style_scheme_popup(_theme_btn.get_popup(), p)
	_page.set_color_scheme(color_scheme)


func _style_top_button(btn: Button, p: Dictionary, highlight_when_pressed: bool) -> void:
	var normal_sb := _make_pill_style(p["bg1"], p["bg2"])
	var hover_sb := _make_pill_style(p["bg2"], p["bg3"])
	var pressed_bg: Color = p.get("ui_accent", p["yellow0"]) if highlight_when_pressed else p["bg2"]
	var pressed_border: Color = p.get("ui_accent_bright", p["yellow1"]) if highlight_when_pressed else p["bg3"]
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


func _style_scheme_popup(popup: PopupMenu, p: Dictionary) -> void:
	if popup == null:
		return
	var panel_sb := _make_pill_style(p["bg0_s"], p["bg3"])
	panel_sb.content_margin_left = 6.0
	panel_sb.content_margin_top = 6.0
	panel_sb.content_margin_right = 6.0
	panel_sb.content_margin_bottom = 6.0
	var hover_sb := _make_pill_style(p["bg1"], p["bg2"])
	hover_sb.content_margin_left = 8.0
	hover_sb.content_margin_top = 4.0
	hover_sb.content_margin_right = 8.0
	hover_sb.content_margin_bottom = 4.0

	popup.add_theme_stylebox_override("panel", panel_sb)
	popup.add_theme_stylebox_override("hover", hover_sb)
	popup.add_theme_color_override("font_color", p["fg1"])
	popup.add_theme_color_override("font_hover_color", p["fg0"])
	popup.add_theme_color_override("font_accelerator_color", p["fg4"])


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
	_page.color_scheme = color_scheme
	_page.load_page(current_page)


func next_page() -> void:
	if current_page < QuranRepo.PAGE_MAX:
		go_to_page(current_page + 1)


func prev_page() -> void:
	if current_page > QuranRepo.PAGE_MIN:
		go_to_page(current_page - 1)
