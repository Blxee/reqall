extends PanelContainer
class_name AyahSymbol
## Inspector-editable ayah number medallion symbol.

signal aya_pressed(surah_num: int, verse_num: int)

var surah_number: int = 0
var verse_number: int = 0


func setup(verse_number_str: String, surah_num: int, verse_num: int) -> void:
	surah_number = surah_num
	verse_number = verse_num
	var number_label: Label = get_node("NumberLabel")
	number_label.text = verse_number_str.strip_edges()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and surah_number > 0 and verse_number > 0:
			aya_pressed.emit(surah_number, verse_number)
