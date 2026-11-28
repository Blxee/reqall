extends SceneTree
## Headless verification test for normal digits and togglable ayah memorization mode.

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

	# Check normal digits and memorization toggle on page 2
	if not page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should be visible when memorize_mode is OFF")
		return

	reader.set_memorize_mode(true)
	if page.is_verse_visible(1, 1) or page.is_verse_visible(1, 2):
		_fail("Verses should be hidden when memorize_mode is ON")
		return

	page.toggle_verse_visibility(1, 1)
	if not page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should reveal after toggle")
		return
	if page.is_verse_visible(1, 2):
		_fail("Verse 1:2 should remain hidden")
		return

	page.toggle_verse_visibility(1, 1)
	if page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should hide again on second toggle")
		return

	reader.set_memorize_mode(false)
	if not page.is_verse_visible(1, 1):
		_fail("Verse 1:1 should be visible when memorize_mode is turned OFF")
		return

	# Verify multi-line/wrapped verse page 3 (starts_with_verse_number == "1")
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

	print("VERIFY_OK: normal digits and memorization mode passed.")
	quit(0)
