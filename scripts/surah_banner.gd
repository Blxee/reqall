extends PanelContainer
class_name SurahBanner
## Inspector-editable Surah header banner.


var _panel_style: StyleBoxFlat
var _base_font_size: int = 38


func set_surah(custom_title: String, arabic_title: String, font_size_boost: int = 0) -> void:
	var title_label: Label = get_node("TitleLabel")
	var cleaned := custom_title.strip_edges()
	if not cleaned.is_empty():
		title_label.text = cleaned
	else:
		title_label.text = arabic_title.strip_edges()
		title_label.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	_base_font_size = maxi(16, title_label.get_theme_font_size("font_size") + font_size_boost)
	if font_size_boost != 0:
		title_label.add_theme_font_size_override("font_size", _base_font_size)


func set_font_scale(scale_factor: float) -> void:
	var title_label: Label = get_node("TitleLabel")
	title_label.add_theme_font_size_override("font_size", maxi(14, roundi(float(_base_font_size) * scale_factor)))


func set_theme_colors(bg_color: Color, border_color: Color, title_color: Color) -> void:
	if _panel_style == null:
		var base := get_theme_stylebox("panel")
		if base is StyleBoxFlat:
			_panel_style = base.duplicate() as StyleBoxFlat
		else:
			_panel_style = StyleBoxFlat.new()
	_panel_style.bg_color = bg_color
	_panel_style.border_color = border_color
	add_theme_stylebox_override("panel", _panel_style)

	var title_label: Label = get_node("TitleLabel")
	title_label.add_theme_color_override("font_color", title_color)
