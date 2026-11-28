extends SceneTree
## Headless verification test for inspector-editable component scenes, digits, and memorization mode.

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

	# Check wrapped verse page 3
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

	print("VERIFY_OK: component scenes, normal digits, and memorization mode passed.")
	quit(0)
