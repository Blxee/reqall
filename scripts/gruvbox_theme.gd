extends RefCounted
## Colorscheme palettes (Gruvbox Dark/Hard/Light/Light Hard, Tokyo Night) and subtle ayah gradient color-coding.

enum Mode { DARK, LIGHT }

enum Scheme {
	GRUVBOX_DARK,
	GRUVBOX_DARK_HARD,
	GRUVBOX_LIGHT,
	GRUVBOX_LIGHT_HARD,
	TOKYO_NIGHT,
}

const SCHEME_ORDER: Array[Scheme] = [
	Scheme.GRUVBOX_DARK,
	Scheme.GRUVBOX_DARK_HARD,
	Scheme.GRUVBOX_LIGHT,
	Scheme.GRUVBOX_LIGHT_HARD,
	Scheme.TOKYO_NIGHT,
]

const SCHEME_LABELS := {
	Scheme.GRUVBOX_DARK: "Gruvbox Dark",
	Scheme.GRUVBOX_DARK_HARD: "Gruvbox Hard",
	Scheme.GRUVBOX_LIGHT: "Gruvbox Light",
	Scheme.GRUVBOX_LIGHT_HARD: "Gruvbox Light Hard",
	Scheme.TOKYO_NIGHT: "Tokyo Night",
}

const DARK_PALETTE := {
	"bg0": Color("#282828"),
	"bg0_s": Color("#32302f"),
	"bg1": Color("#3c3836"),
	"bg2": Color("#504945"),
	"bg3": Color("#665c54"),
	"bg4": Color("#7c6f64"),
	"fg0": Color("#fbf1c7"),
	"fg1": Color("#ebdbb2"),
	"fg2": Color("#d5c4a1"),
	"fg3": Color("#bdae93"),
	"fg4": Color("#a89984"),
	"gray": Color("#928374"),
	"red0": Color("#cc241d"),
	"red1": Color("#fb4934"),
	"green0": Color("#98971a"),
	"green1": Color("#b8bb26"),
	"yellow0": Color("#d79921"),
	"yellow1": Color("#fabd2f"),
	"blue0": Color("#458588"),
	"blue1": Color("#83a598"),
	"purple0": Color("#b16286"),
	"purple1": Color("#d3869b"),
	"aqua0": Color("#689d6a"),
	"aqua1": Color("#8ec07c"),
	"orange0": Color("#d65d0e"),
	"orange1": Color("#fe8019"),
	"ui_accent": Color("#d79921"),
	"ui_accent_bright": Color("#fabd2f"),
	"banner_accent": Color("#fabd2f"),
	"hizb_accent": Color("#d79921"),
	"is_light": false,
	"family": "gruvbox_dark",
}

const DARK_HARD_PALETTE := {
	"bg0": Color("#1d2021"),
	"bg0_s": Color("#282828"),
	"bg1": Color("#3c3836"),
	"bg2": Color("#504945"),
	"bg3": Color("#665c54"),
	"bg4": Color("#7c6f64"),
	"fg0": Color("#fbf1c7"),
	"fg1": Color("#ebdbb2"),
	"fg2": Color("#d5c4a1"),
	"fg3": Color("#bdae93"),
	"fg4": Color("#a89984"),
	"gray": Color("#928374"),
	"red0": Color("#cc241d"),
	"red1": Color("#fb4934"),
	"green0": Color("#98971a"),
	"green1": Color("#b8bb26"),
	"yellow0": Color("#d79921"),
	"yellow1": Color("#fabd2f"),
	"blue0": Color("#458588"),
	"blue1": Color("#83a598"),
	"purple0": Color("#b16286"),
	"purple1": Color("#d3869b"),
	"aqua0": Color("#689d6a"),
	"aqua1": Color("#8ec07c"),
	"orange0": Color("#d65d0e"),
	"orange1": Color("#fe8019"),
	"ui_accent": Color("#d79921"),
	"ui_accent_bright": Color("#fabd2f"),
	"banner_accent": Color("#fabd2f"),
	"hizb_accent": Color("#d79921"),
	"is_light": false,
	"family": "gruvbox_dark",
}

const LIGHT_PALETTE := {
	"bg0": Color("#fbf1c7"),
	"bg0_s": Color("#f2e5bc"),
	"bg1": Color("#ebdbb2"),
	"bg2": Color("#d5c4a1"),
	"bg3": Color("#bdae93"),
	"bg4": Color("#a89984"),
	"fg0": Color("#282828"),
	"fg1": Color("#3c3836"),
	"fg2": Color("#504945"),
	"fg3": Color("#665c54"),
	"fg4": Color("#7c6f64"),
	"gray": Color("#928374"),
	"red0": Color("#cc241d"),
	"red1": Color("#9d0006"),
	"green0": Color("#98971a"),
	"green1": Color("#79740e"),
	"yellow0": Color("#d79921"),
	"yellow1": Color("#b57614"),
	"blue0": Color("#458588"),
	"blue1": Color("#076678"),
	"purple0": Color("#b16286"),
	"purple1": Color("#8f3f71"),
	"aqua0": Color("#689d6a"),
	"aqua1": Color("#427b58"),
	"orange0": Color("#d65d0e"),
	"orange1": Color("#af3a03"),
	"ui_accent": Color("#d79921"),
	"ui_accent_bright": Color("#b57614"),
	"banner_accent": Color("#b57614"),
	"hizb_accent": Color("#d79921"),
	"is_light": true,
	"family": "gruvbox_light",
}

const LIGHT_HARD_PALETTE := {
	"bg0": Color("#f9f5d7"),
	"bg0_s": Color("#fbf1c7"),
	"bg1": Color("#ebdbb2"),
	"bg2": Color("#d5c4a1"),
	"bg3": Color("#bdae93"),
	"bg4": Color("#a89984"),
	"fg0": Color("#282828"),
	"fg1": Color("#3c3836"),
	"fg2": Color("#504945"),
	"fg3": Color("#665c54"),
	"fg4": Color("#7c6f64"),
	"gray": Color("#928374"),
	"red0": Color("#cc241d"),
	"red1": Color("#9d0006"),
	"green0": Color("#98971a"),
	"green1": Color("#79740e"),
	"yellow0": Color("#d79921"),
	"yellow1": Color("#b57614"),
	"blue0": Color("#458588"),
	"blue1": Color("#076678"),
	"purple0": Color("#b16286"),
	"purple1": Color("#8f3f71"),
	"aqua0": Color("#689d6a"),
	"aqua1": Color("#427b58"),
	"orange0": Color("#d65d0e"),
	"orange1": Color("#af3a03"),
	"ui_accent": Color("#d79921"),
	"ui_accent_bright": Color("#b57614"),
	"banner_accent": Color("#b57614"),
	"hizb_accent": Color("#d79921"),
	"is_light": true,
	"family": "gruvbox_light",
}

const TOKYO_NIGHT_PALETTE := {
	"bg0": Color("#1a1b26"),
	"bg0_s": Color("#16161e"),
	"bg1": Color("#292e42"),
	"bg2": Color("#343a55"),
	"bg3": Color("#3b4261"),
	"bg4": Color("#414868"),
	"fg0": Color("#d5dcf8"),
	"fg1": Color("#c0caf5"),
	"fg2": Color("#a9b1d6"),
	"fg3": Color("#737aa2"),
	"fg4": Color("#565f89"),
	"gray": Color("#565f89"),
	"red0": Color("#db4b4b"),
	"red1": Color("#f7768e"),
	"green0": Color("#449dab"),
	"green1": Color("#9ece6a"),
	"yellow0": Color("#e0af68"),
	"yellow1": Color("#e0af68"),
	"blue0": Color("#27a1b9"),
	"blue1": Color("#7aa2f7"),
	"purple0": Color("#9d7cd8"),
	"purple1": Color("#bb9af7"),
	"aqua0": Color("#1abc9c"),
	"aqua1": Color("#73daca"),
	"orange0": Color("#ff9e64"),
	"orange1": Color("#ff9e64"),
	"cyan": Color("#7dcfff"),
	"ui_accent": Color("#7aa2f7"),
	"ui_accent_bright": Color("#7dcfff"),
	"banner_accent": Color("#7aa2f7"),
	"hizb_accent": Color("#7dcfff"),
	"is_light": false,
	"family": "tokyo_night",
}

const STOP_COUNT := 7


static func get_scheme_name(scheme: Scheme) -> String:
	return str(SCHEME_LABELS.get(scheme, "Gruvbox Dark"))


static func scheme_from_mode(mode: Mode) -> Scheme:
	return Scheme.GRUVBOX_LIGHT if mode == Mode.LIGHT else Scheme.GRUVBOX_DARK


static func get_palette(scheme: Scheme) -> Dictionary:
	match scheme:
		Scheme.GRUVBOX_DARK_HARD:
			return DARK_HARD_PALETTE
		Scheme.GRUVBOX_LIGHT:
			return LIGHT_PALETTE
		Scheme.GRUVBOX_LIGHT_HARD:
			return LIGHT_HARD_PALETTE
		Scheme.TOKYO_NIGHT:
			return TOKYO_NIGHT_PALETTE
		_:
			return DARK_PALETTE


static func get_stop_count() -> int:
	return STOP_COUNT


static func get_ayah_stop_index(global_ayah_index: int) -> int:
	return posmod(global_ayah_index, STOP_COUNT)


static func get_ayah_style(scheme: Scheme, global_ayah_index: int) -> Dictionary:
	var p := get_palette(scheme)
	var stop_idx := get_ayah_stop_index(global_ayah_index)
	var family := str(p.get("family", "gruvbox_dark"))
	var raw_accent := _get_stop_accent(p, stop_idx, family)

	var text_color: Color
	var medallion_color: Color
	var medallion_bg: Color
	var hidden_bg: Color
	var hidden_border: Color

	if family == "gruvbox_light":
		var text_blend := _get_light_text_blend(stop_idx)
		text_color = p["fg1"].lerp(raw_accent, text_blend)
		medallion_color = p["fg2"].lerp(raw_accent, 0.78)
		medallion_bg = Color(raw_accent.r, raw_accent.g, raw_accent.b, 0.09)
		hidden_bg = p["bg1"].lerp(raw_accent, 0.12)
		hidden_border = p["bg2"].lerp(raw_accent, 0.36)
	elif family == "tokyo_night":
		var text_blend := _get_tokyo_text_blend(stop_idx)
		text_color = p["fg1"].lerp(raw_accent, text_blend)
		medallion_color = p["fg2"].lerp(raw_accent, 0.72)
		medallion_bg = Color(raw_accent.r, raw_accent.g, raw_accent.b, 0.09)
		hidden_bg = p["bg0_s"].lerp(raw_accent, 0.16)
		hidden_border = p["bg2"].lerp(raw_accent, 0.38)
	else:
		var text_blend := _get_dark_text_blend(stop_idx)
		var base_fg: Color = p["fg0"] if stop_idx == 4 else p["fg1"]
		text_color = base_fg.lerp(raw_accent, text_blend)
		medallion_color = p["fg2"].lerp(raw_accent, 0.72)
		medallion_bg = Color(raw_accent.r, raw_accent.g, raw_accent.b, 0.08)
		hidden_bg = p["bg0_s"].lerp(raw_accent, 0.14)
		hidden_border = p["bg2"].lerp(raw_accent, 0.34)

	return {
		"stop_index": stop_idx,
		"accent": raw_accent,
		"text_color": text_color,
		"medallion_color": medallion_color,
		"medallion_bg": medallion_bg,
		"hidden_bg": hidden_bg,
		"hidden_border": hidden_border,
	}


static func _get_stop_accent(p: Dictionary, stop_idx: int, family: String) -> Color:
	if family == "tokyo_night":
		# Amber -> Peach -> Rose -> Lavender -> Sky Blue -> Ice Mint -> Moss
		match stop_idx:
			0:
				return p["yellow1"]
			1:
				return p["orange1"].lerp(p["red1"], 0.35)
			2:
				return p["red1"].lerp(p["purple1"], 0.48)
			3:
				return p["purple1"].lerp(p["blue1"], 0.25)
			4:
				return p["blue1"]
			5:
				return p["aqua1"]
			_:
				return p["green1"]

	# Gruvbox closed earthy-to-mist gradient:
	# Amber Gold -> Warm Peach -> Dusty Rose -> Soft Mauve -> Mist Blue -> Sage Aqua -> Warm Olive
	match stop_idx:
		0:
			return p["yellow1"]
		1:
			return p["orange1"]
		2:
			return p["red1"].lerp(p["purple1"], 0.50)
		3:
			return p["purple1"].lerp(p["blue1"], 0.25)
		4:
			return p["blue1"]
		5:
			return p["aqua1"]
		_:
			return p["green1"]


static func _get_dark_text_blend(stop_idx: int) -> float:
	match stop_idx:
		0:
			return 0.38
		1:
			return 0.38
		2:
			return 0.38
		3:
			return 0.48
		4:
			return 0.68
		5:
			return 0.52
		_:
			return 0.38


static func _get_light_text_blend(stop_idx: int) -> float:
	match stop_idx:
		0:
			return 0.46
		1:
			return 0.44
		2:
			return 0.42
		3:
			return 0.50
		4:
			return 0.56
		5:
			return 0.54
		_:
			return 0.46


static func _get_tokyo_text_blend(stop_idx: int) -> float:
	match stop_idx:
		0:
			return 0.52
		1:
			return 0.45
		2:
			return 0.42
		3:
			return 0.46
		4:
			return 0.50
		5:
			return 0.48
		_:
			return 0.48
