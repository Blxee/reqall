extends Node
## Autoload repository for loading Quran page JSONs and shared Mushaf fonts.

const PAGE_MIN := 2
const PAGE_MAX := 639
const CACHE_LIMIT := 9

const MUSHAF_FONT: FontFile = preload("res://assets/fonts/aalmaghrabi.ttf")
const UI_BOLD_FONT: FontFile = preload("res://assets/fonts/arb_font_bold.ttf")

var _page_cache: Dictionary = {}
var _cache_order: Array[int] = []
var _surah_verse_offsets: Dictionary = {}
var _offsets_loaded: bool = false


func get_global_ayah_index(surah_num: int, verse_num: int) -> int:
	_ensure_surah_offsets()
	var base := int(_surah_verse_offsets.get(surah_num, 0))
	return base + maxi(0, verse_num - 1)


func _ensure_surah_offsets() -> void:
	if _offsets_loaded:
		return
	_offsets_loaded = true
	var text := FileAccess.get_file_as_string("res://assets/fahrass/surah.json")
	if text.is_empty():
		return
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		return
	var running := 0
	for entry_variant in parsed:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_variant
		var s_num := int(entry.get("surah_number", 0))
		var v_count := int(entry.get("surah_verses_count", 0))
		if s_num > 0:
			_surah_verse_offsets[s_num] = running
			running += maxi(0, v_count)


func get_page(page_number: int) -> Dictionary:
	var clamped := clampi(page_number, PAGE_MIN, PAGE_MAX)
	if _page_cache.has(clamped):
		return _page_cache[clamped]

	var path := "res://assets/quran/%d.json" % clamped
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("QuranRepo: failed to read %s" % path)
		return {}

	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("QuranRepo: invalid JSON in %s" % path)
		return {}

	_page_cache[clamped] = parsed
	_cache_order.append(clamped)
	if _cache_order.size() > CACHE_LIMIT:
		var oldest: int = _cache_order.pop_front()
		_page_cache.erase(oldest)
	return parsed
