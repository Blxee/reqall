extends Node
## Autoload repository for loading Quran page JSONs and shared Mushaf fonts.

const PAGE_MIN := 2
const PAGE_MAX := 639
const CACHE_LIMIT := 9

const MUSHAF_FONT: FontFile = preload("res://assets/fonts/aalmaghrabi.ttf")
const UI_BOLD_FONT: FontFile = preload("res://assets/fonts/arb_font_bold.ttf")

const ARABIC_INDIC_DIGITS := ["٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩"]

var _page_cache: Dictionary = {}
var _cache_order: Array[int] = []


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


static func to_arabic_indic(value: Variant) -> String:
	var s := str(value)
	var out := ""
	for i in s.length():
		var code := s.unicode_at(i)
		if code >= 48 and code <= 57:
			out += ARABIC_INDIC_DIGITS[code - 48]
		else:
			out += s[i]
	return out
