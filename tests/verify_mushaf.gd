extends SceneTree
## Headless verification test for simplified QuranRepo, QuranPage, and QuranReader.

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

	for p in range(repo.PAGE_MIN, repo.PAGE_MAX + 1):
		var data: Dictionary = repo.get_page(p)
		if data.is_empty():
			_fail("Failed to load page %d" % p)
			return
		if int(data.get("page_number", 0)) != p:
			_fail("Page number mismatch for %d" % p)
			return
		if data.get("lines", []).is_empty():
			_fail("No lines on page %d" % p)
			return

	var reader_scene: PackedScene = load("res://scenes/quran_reader.tscn")
	if reader_scene == null:
		_fail("Failed to load quran_reader.tscn")
		return

	var reader := reader_scene.instantiate()
	root.add_child(reader)
	await process_frame

	for test_p in [2, 3, 257, 639]:
		reader.go_to_page(test_p)
		await process_frame
		if reader.current_page != test_p:
			_fail("Expected current_page=%d, got %d" % [test_p, reader.current_page])
			return

	reader.go_to_page(2)
	reader.next_page()
	if reader.current_page != 3:
		_fail("next_page from 2 expected 3, got %d" % reader.current_page)
		return
	reader.prev_page()
	if reader.current_page != 2:
		_fail("prev_page from 3 expected 2, got %d" % reader.current_page)
		return

	print("VERIFY_OK: all 638 pages, QuranPage, and QuranReader passed.")
	quit(0)
