extends Control
class_name QuranReader
## Minimal black-and-white Mushaf page viewer with togglable memorization mode.

@export var min_swipe_distance: float = 80.0

var current_page: int = QuranRepo.PAGE_MIN
var memorize_mode: bool = false

var _touch_start: Vector2 = Vector2.ZERO
var _is_touching: bool = false

@onready var _page: QuranPage = %PageView
@onready var _memorize_btn: Button = %MemorizeBtn


func _ready() -> void:
	_memorize_btn.toggled.connect(_on_memorize_toggled)
	_update_memorize_label()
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


func next_page() -> void:
	if current_page < QuranRepo.PAGE_MAX:
		go_to_page(current_page + 1)


func prev_page() -> void:
	if current_page > QuranRepo.PAGE_MIN:
		go_to_page(current_page - 1)
