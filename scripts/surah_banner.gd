extends PanelContainer
class_name SurahBanner
## Inspector-editable Surah header banner.


func set_surah(custom_title: String, arabic_title: String, font_size_boost: int = 0) -> void:
	var title_label: Label = get_node("TitleLabel")
	var cleaned := custom_title.strip_edges()
	if not cleaned.is_empty():
		title_label.text = cleaned
	else:
		title_label.text = arabic_title.strip_edges()
		title_label.add_theme_font_override("font", QuranRepo.UI_BOLD_FONT)
	if font_size_boost != 0:
		var base_size := title_label.get_theme_font_size("font_size")
		title_label.add_theme_font_size_override("font_size", maxi(16, base_size + font_size_boost))
