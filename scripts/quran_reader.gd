extends Control
class_name QuranReader
## Minimal black-and-white Mushaf page viewer with togglable memorization mode.

var current_page: int = QuranRepo.PAGE_MIN
var memorize_mode: bool = false

var _drag_start: Vector2 = Vector2.ZERO
var _dragging: bool = false

@onready var _page: QuranPage = %PageView
@onready var _prev_btn: Button = %PrevPageBtn
@onready var _next_btn: Button = %NextPageBtn
@onready var _memorize_btn: Button = %MemorizeBtn


func _ready() -> void:
	_prev_btn.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_next_btn.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_prev_btn.pressed.connect(prev_page)
	_next_btn.pressed.connect(next_page)
	_memorize_btn.toggled.connect(_on_memorize_toggled)
	_update_memorize_label()
	go_to_page(current_page)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_LEFT:
				next_page()
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_RIGHT:
				prev_page()
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_HOME:
				go_to_page(QuranRepo.PAGE_MIN)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_END:
				go_to_page(QuranRepo.PAGE_MAX)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_M:
				set_memorize_mode(not memorize_mode)
				get_viewport().set_input_as_handled()
			elif ke.keycode == KEY_R and memorize_mode:
				_page.reset_hidden_verses()
				get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_drag_start = mb.position
				_dragging = true
			elif _dragging:
				_dragging = false
				var delta := mb.position - _drag_start
				if absf(delta.x) > 90.0 and absf(delta.x) > absf(delta.y) * 1.6:
					if delta.x > 0.0:
						next_page()
					else:
						prev_page()


func set_memorize_mode(enabled: bool) -> void:
	memorize_mode = enabled
	_memorize_btn.set_pressed_no_signal(enabled)
	_update_memorize_label()
	_page.set_memorize_mode(enabled)


func _on_memorize_toggled(toggled_on: bool) -> void:
	memorize_mode = toggled_on
	_update_memorize_label()
	_page.set_memorize_mode(toggled_on)


func _update_memorize_label() -> void:
	_memorize_btn.text = "Hide Ayas: ON" if memorize_mode else "Hide Ayas: OFF"


func go_to_page(page_number: int) -> void:
	current_page = clampi(page_number, QuranRepo.PAGE_MIN, QuranRepo.PAGE_MAX)
	_page.memorize_mode = memorize_mode
	_page.load_page(current_page)
	_prev_btn.disabled = current_page <= QuranRepo.PAGE_MIN
	_next_btn.disabled = current_page >= QuranRepo.PAGE_MAX


func next_page() -> void:
	if current_page < QuranRepo.PAGE_MAX:
		go_to_page(current_page + 1)


func prev_page() -> void:
	if current_page > QuranRepo.PAGE_MIN:
		go_to_page(current_page - 1)
