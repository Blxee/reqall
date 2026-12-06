extends SceneTree
## Headless verification test for inspector-editable component scenes, digits, Gruvbox themes, and memorization mode.

const GruvboxTheme := preload("res://scripts/gruvbox_theme.gd")

func _init() -> void:
	call_deferred("_run_tests")


func _fail(msg: String) -> void:
	push_error(msg)
	quit(1)


func _run_tests() -> void:
	var repo := root.get_node_or_null("QuranRepo")
	if repo == null:
		_fail("QuranRepo autoload not found")
		return

	var reader_scene: PackedScene = load("res://scenes/quran_reader.tscn")
	if reader_scene == null:
		_fail("Failed to load quran_reader.tscn")
		return

	var reader := reader_scene.instantiate()
	root.add_child(reader)
	await process_frame

	var page: Control = reader.get_node("%PageView")
	var footer: Label = page.get_node("%FooterPageLabel")
	if footer.text != "2":
		_fail("Expected ASCII page number '2', got '%s'" % footer.text)
		return

	# Verify component scenes instantiated on page 2
	var lines_box: VBoxContainer = page.get_node("%LinesBox")
	var found_banner := false
	var found_word := false
	var found_ayah := false
	var found_hizb := false
	for line in lines_box.get_children():
		if line is SurahBanner:
			found_banner = true
		for child in line.get_children():
			if child is WordLabel:
				found_word = true
			elif child is AyahSymbol:
				found_ayah = true
			elif child is HizbSymbol:
				found_hizb = true

	if not (found_banner and found_word and found_ayah and found_hizb):
		_fail("Missing component scene instances on page 2 (banner=%s word=%s ayah=%s hizb=%s)" % [
			found_banner, found_word, found_ayah, found_hizb
		])
		return

	var sajda_scene: PackedScene = page.get("sajda_symbol_scene")
	var sajda_inst := sajda_scene.instantiate()
	if not (sajda_inst is Label):
		_fail("SajdaSymbol scene did not instantiate as Label")
		return
	sajda_inst.queue_free()

	# Check memorization toggle and zero layout jitter on page 2
	var word_positions_before: Array[Vector2] = []
	var word_sizes_before: Array[Vector2] = []
	for line in lines_box.get_children():
		for child in line.get_children():
			if child is WordLabel:
				word_positions_before.append(child.position)
				word_sizes_before.append(child.size)

	reader.set_memorize_mode(true)
	await process_frame
	if page.is_verse_visible(1, 1) or page.is_verse_visible(1, 2):
		_fail("Verses should be hidden when memorize_mode is ON")
		return

	var idx := 0
	for line in lines_box.get_children():
		for child in line.get_children():
			if child is WordLabel:
				if child.position != word_positions_before[idx] or child.size != word_sizes_before[idx]:
					_fail("Word layout jitter detected at index %d: pos %s->%s size %s->%s" % [
						idx, word_positions_before[idx], child.position, word_sizes_before[idx], child.size
					])
					return
				idx += 1

	page.toggle_verse_visibility(1, 1)
	if not page.is_verse_visible(1, 1) or page.is_verse_visible(1, 2):
		_fail("Expected 1:1 visible and 1:2 hidden after toggle")
		return

	page.toggle_verse_visibility(1, 1)
	if page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should hide again on second toggle")
		return

	reader.set_memorize_mode(false)
	if not page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should be visible when memorize_mode is OFF")
		return

	# Check Gruvbox Dark default and subtle ayah gradient color-coding on page 2
	var backdrop: ColorRect = reader.get_node("BlackBackdrop")
	var page_bg: ColorRect = page.get_node("BlackBg")
	var theme_btn: OptionButton = reader.get_node("%ThemeBtn")
	if not backdrop.color.is_equal_approx(GruvboxTheme.DARK_PALETTE["bg0"]):
		_fail("Expected Gruvbox Dark bg0 on BlackBackdrop")
		return
	if not page_bg.color.is_equal_approx(GruvboxTheme.DARK_PALETTE["bg0"]):
		_fail("Expected Gruvbox Dark bg0 on PageBg")
		return
	if theme_btn.get_item_text(theme_btn.selected) != "Gruvbox Dark":
		_fail("Expected ThemeBtn selection 'Gruvbox Dark', got '%s'" % theme_btn.get_item_text(theme_btn.selected))
		return

	var verse_colors_dark: Dictionary = {}
	for line in lines_box.get_children():
		for child in line.get_children():
			if child is WordLabel:
				var c: Color = child.get_theme_color("font_color")
				if c.get_luminance() < 0.45:
					_fail("Dark mode word color luminance too low (not subtle/readable): %s" % c)
					return
				var v := int(child.verse_number)
				if verse_colors_dark.has(v):
					if not verse_colors_dark[v].is_equal_approx(c):
						_fail("Words in same verse 1:%d should share color" % v)
						return
				else:
					verse_colors_dark[v] = c

	for v in range(1, 7):
		if verse_colors_dark[v].is_equal_approx(verse_colors_dark[v + 1]):
			_fail("Adjacent verses 1:%d and 1:%d should have distinct gradient colors" % [v, v + 1])
			return

	# Switch to Gruvbox Light while preserving memorization reveal state
	reader.set_memorize_mode(true)
	page.toggle_verse_visibility(1, 1)
	reader.set_theme_mode(GruvboxTheme.Mode.LIGHT)
	await process_frame

	if theme_btn.get_item_text(theme_btn.selected) != "Gruvbox Light":
		_fail("Expected ThemeBtn selection 'Gruvbox Light', got '%s'" % theme_btn.get_item_text(theme_btn.selected))
		return
	if not backdrop.color.is_equal_approx(GruvboxTheme.LIGHT_PALETTE["bg0"]):
		_fail("Expected Gruvbox Light bg0 on BlackBackdrop")
		return
	if not page_bg.color.is_equal_approx(GruvboxTheme.LIGHT_PALETTE["bg0"]):
		_fail("Expected Gruvbox Light bg0 on PageBg")
		return
	if not page.is_verse_visible(1, 1) or page.is_verse_visible(1, 2):
		_fail("Theme switch should preserve revealed/hidden verse state")
		return

	var light_idx := 0
	for line in lines_box.get_children():
		for child in line.get_children():
			if child is WordLabel:
				if child.position != word_positions_before[light_idx] or child.size != word_sizes_before[light_idx]:
					_fail("Word layout jitter after theme toggle at index %d" % light_idx)
					return
				if child.verse_number == 1:
					var lc: Color = child.get_theme_color("font_color")
					if lc.get_luminance() > 0.40:
						_fail("Light mode revealed word should use dark ink, got %s (lum=%.3f)" % [lc, lc.get_luminance()])
						return
				light_idx += 1

	# Verify Gruvbox Dark Hard, Gruvbox Light Hard, and Tokyo Night schemes
	reader.set_memorize_mode(false)
	for scheme_id: GruvboxTheme.Scheme in [
		GruvboxTheme.Scheme.GRUVBOX_DARK_HARD,
		GruvboxTheme.Scheme.GRUVBOX_LIGHT_HARD,
		GruvboxTheme.Scheme.TOKYO_NIGHT,
	]:
		reader.set_color_scheme(scheme_id)
		await process_frame
		var expected_p := GruvboxTheme.get_palette(scheme_id)
		var expected_name := GruvboxTheme.get_scheme_name(scheme_id)
		if theme_btn.get_item_text(theme_btn.selected) != expected_name:
			_fail("Expected selector text '%s', got '%s'" % [expected_name, theme_btn.get_item_text(theme_btn.selected)])
			return
		if not backdrop.color.is_equal_approx(expected_p["bg0"]) or not page_bg.color.is_equal_approx(expected_p["bg0"]):
			_fail("Background mismatch for scheme %s" % expected_name)
			return

	# Check Tokyo Night subtle ayah gradient distinctness
	var tn_colors: Dictionary = {}
	for line in lines_box.get_children():
		for child in line.get_children():
			if child is WordLabel:
				var tc: Color = child.get_theme_color("font_color")
				if tc.get_luminance() < 0.55:
					_fail("Tokyo Night word luminance too low: %s" % tc)
					return
				tn_colors[int(child.verse_number)] = tc
	for v in range(1, 7):
		if tn_colors[v].is_equal_approx(tn_colors[v + 1]):
			_fail("Tokyo Night adjacent verses 1:%d and 1:%d should have distinct gradient colors" % [v, v + 1])
			return

	reader.set_color_scheme(GruvboxTheme.Scheme.GRUVBOX_DARK)
	reader.set_memorize_mode(false)

	# Check wrapped verse page 3 and multi-surah continuity
	reader.go_to_page(3)
	await process_frame
	if footer.text != "3":
		_fail("Expected ASCII page number '3', got '%s'" % footer.text)
		return

	reader.set_memorize_mode(true)
	page.toggle_verse_visibility(2, 1)
	if not page.is_verse_visible(2, 1):
		_fail("Wrapped verse 2:1 on page 3 should reveal")
		return

	var idx_s1_last: int = repo.get_global_ayah_index(1, 7)
	var idx_s2_first: int = repo.get_global_ayah_index(2, 1)
	if idx_s2_first != idx_s1_last + 1:
		_fail("Expected continuous global ayah index across surah boundary (%d -> %d)" % [idx_s1_last, idx_s2_first])
		return

	# Check consistent page widths/bounds at 720x1280 across normal and dense pages
	root.size = Vector2i(720, 1280)
	await process_frame
	reader.set_memorize_mode(false)
	var cm: Control = page.get_node("ContentMargin")
	for check_p in [2, 3, 16, 39, 638]:
		reader.go_to_page(check_p)
		await process_frame
		if not page.size.is_equal_approx(Vector2(720, 1000)) or not cm.size.is_equal_approx(Vector2(720, 1000)) or not cm.position.is_equal_approx(Vector2.ZERO):
			_fail("Page %d size/margin mismatch: page=%s cm.pos=%s cm.size=%s" % [check_p, page.size, cm.position, cm.size])
			return

	# Check AyahSymbol square rosette proportions and ink-centered digit origin
	var sym: AyahSymbol = load("res://scenes/ayah_symbol.tscn").instantiate()
	sym.setup("285", 2, 285)
	root.add_child(sym)
	await process_frame
	if not is_equal_approx(sym.size.x, sym.size.y):
		_fail("Expected square AyahSymbol rosette, got %s" % sym.size)
		return
	var origin: Vector2 = sym._compute_centered_text_origin(sym.size * 0.5, 11)
	if origin.x <= 0.0 or origin.x >= sym.size.x * 0.5 or origin.y <= sym.size.y * 0.5 or origin.y >= sym.size.y:
		_fail("Unexpected centered text origin for '285': %s in size %s" % [origin, sym.size])
		return
	sym.queue_free()

	# Check WordLabel exported font_size & font_embolden and SurahBanner ornamental setup
	var w_inst: WordLabel = load("res://scenes/word_label.tscn").instantiate()
	if w_inst.font_size != 36 or not is_equal_approx(w_inst.font_embolden, 0.2):
		_fail("Expected WordLabel default font_size=36, font_embolden=0.2, got %d, %.2f" % [w_inst.font_size, w_inst.font_embolden])
		return
	w_inst.font_size = 42
	if w_inst.get_theme_font_size("font_size") != 42:
		_fail("WordLabel exported font_size setter did not update theme font_size")
		return
	w_inst.queue_free()

	var b_inst: SurahBanner = load("res://scenes/surah_banner.tscn").instantiate()
	b_inst.set_surah("", "الفاتحة", 4)
	b_inst.set_theme_colors(GruvboxTheme.DARK_PALETTE["bg1"], GruvboxTheme.DARK_PALETTE["yellow0"], GruvboxTheme.DARK_PALETTE["fg0"], GruvboxTheme.DARK_PALETTE["yellow1"])
	if not b_inst.accent_color.is_equal_approx(GruvboxTheme.DARK_PALETTE["yellow1"]):
		_fail("SurahBanner accent_color mismatch")
		return
	b_inst.queue_free()

	print("VERIFY_OK: component scenes, normal digits, Gruvbox Dark/Light themes, ayah gradients, consistent widths, AyahSymbol rosette, SurahBanner cartouche, and memorization mode passed.")
	quit(0)
