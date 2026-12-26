class_name OrchestraModal
extends Control

## «Оркестр Попухово · Живой хор полянки»
## Lush 16-bit twilight woodland musical stage with 5 live animated Popushok choir musicians,
## an interactive 8-key woodland keyboard, 4 playable canonical songs, and a persistent
## Custom «Гимн Попухово» Studio!

const PANEL_SIZE := Vector2(1040.0, 610.0)
const STAGE_SIZE := Vector2(940.0, 250.0)
const MAX_ANTHEM_NOTES := 64

# 16-Bit Pixel Art Textures (runtime-loaded safely for newly added PNGs without .import sidecars yet)
const PATH_LYRE_ICON := "res://assets/original/icons/icon_orchestra_lyre.png"
const PATH_MUSIC_STAND := "res://assets/original/ui/prop_orchestra_stand.png"
const PATH_STAGE_BG := "res://assets/original/ui/orchestra_stage_bg.png"
const PATH_LANTERN_ARCH := "res://assets/original/ui/orchestra_lantern_arch.png"
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_MUSICBOX_FALLBACK: Texture2D = preload("res://assets/original/icons/icon_deep_relic_musicbox.png")
const TEX_NOTE_SPRITES: Array[Texture2D] = [
	preload("res://assets/original/ui/puhraoke_note_0.png"),
	preload("res://assets/original/ui/puhraoke_note_1.png"),
	preload("res://assets/original/ui/puhraoke_note_2.png"),
	preload("res://assets/original/ui/puhraoke_note_3.png"),
]

const NOTE_NAMES: Array[String] = ["До", "Ре", "Ми", "Фа", "Соль", "Ля", "Си", "До²"]
const NOTE_KEY_HINTS: Array[String] = ["1 / A", "2 / S", "3 / D", "4 / F", "5 / G", "6 / H", "7 / J", "8 / K"]
const NOTE_COLORS: Array[Color] = [
	Color("#f28b82"),
	Color("#fbbc64"),
	Color("#f7e06e"),
	Color("#8be39c"),
	Color("#79d8f5"),
	Color("#9ab6ff"),
	Color("#cfa0ff"),
	Color("#ff9ed2"),
]

const MUSICIANS: Array[Dictionary] = [
	{
		"idx": 0,
		"species_id": "player_baby",
		"name": "Королевский попушок",
		"short_name": "Король",
		"voice_id": "royal_flute",
		"instrument": "Флейта",
		"pill_label": "Флейта",
		"color": Color("#f6cf65"),
		"x": 112.0,
		"y": 156.0,
		"bubbles": ["Пух!", "Пиии-ля!", "Тра-ля-пух!", "Мух-до!"],
	},
	{
		"idx": 1,
		"species_id": "snezhik",
		"name": "Снежинка",
		"short_name": "Снежинка",
		"voice_id": "snezhik_bells",
		"instrument": "Снежные колокольчики",
		"pill_label": "Колокольчики",
		"color": Color("#8de0ff"),
		"x": 291.0,
		"y": 144.0,
		"bubbles": ["Дзинь-пух!", "Пиии-ля!", "Снег-динь!", "Пух!"],
	},
	{
		"idx": 2,
		"species_id": "mint_popuh",
		"name": "Мятный попух",
		"short_name": "Мятный",
		"voice_id": "mint_ocarina",
		"instrument": "Лесная окарина",
		"pill_label": "Окарина",
		"color": Color("#7ee8a8"),
		"x": 470.0,
		"y": 136.0,
		"bubbles": ["Фьюить!", "Мух!", "Ля-мята!", "Пиии-ля!"],
	},
	{
		"idx": 3,
		"species_id": "strawberry_popuh",
		"name": "Клубничный попух",
		"short_name": "Клубничный",
		"voice_id": "strawberry_harp",
		"instrument": "Ягодная арфа",
		"pill_label": "Арфа",
		"color": Color("#ff94b8"),
		"x": 649.0,
		"y": 144.0,
		"bubbles": ["Трень-пух!", "Пиии-ля!", "Ягод-мух!", "Пух!"],
	},
	{
		"idx": 4,
		"species_id": "gnezdyuh",
		"name": "Гнездюх",
		"short_name": "Гнездюх",
		"voice_id": "gnezdyuh_purr",
		"instrument": "Тёплое мур-сопровождение",
		"pill_label": "Мур-бас",
		"color": Color("#f0a764"),
		"x": 828.0,
		"y": 156.0,
		"bubbles": ["Мурр-мух!", "Бум-пух!", "Уют-соль!", "Мух!"],
	},
]

# ==============================================================================
# SHARED 16-BIT ART, TEXTURE & WALNUT-GOLD PLAQUE HELPERS
# ==============================================================================

class OrchestraArt extends RefCounted:
	static var _cached_lyre_icon: Texture2D
	static var _cached_music_stand: Texture2D
	static var _cached_stage_bg: Texture2D
	static var _cached_lantern_arch: Texture2D

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null) -> Texture2D:
		if not path.is_empty():
			if ResourceLoader.exists(path):
				var loaded: Resource = ResourceLoader.load(path)
				if loaded is Texture2D:
					return loaded as Texture2D
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img: Image = Image.load_from_file(abs_path)
				if img != null and not img.is_empty():
					return ImageTexture.create_from_image(img)
		return fallback_tex

	static func get_lyre_icon_tex() -> Texture2D:
		if _cached_lyre_icon == null:
			_cached_lyre_icon = load_texture_safe(PATH_LYRE_ICON, TEX_MUSICBOX_FALLBACK)
		return _cached_lyre_icon

	static func get_music_stand_tex() -> Texture2D:
		if _cached_music_stand == null:
			_cached_music_stand = load_texture_safe(PATH_MUSIC_STAND, null)
		return _cached_music_stand

	static func get_stage_bg_tex() -> Texture2D:
		if _cached_stage_bg == null:
			_cached_stage_bg = load_texture_safe(PATH_STAGE_BG, null)
		return _cached_stage_bg

	static func get_lantern_arch_tex() -> Texture2D:
		if _cached_lantern_arch == null:
			_cached_lantern_arch = load_texture_safe(PATH_LANTERN_ARCH, null)
		return _cached_lantern_arch

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.129, 0.078, 0.118, 0.88),
		gold_col: Color = Color(0.784, 0.592, 0.227, 0.96),
		alpha_mul: float = 1.0
	) -> void:
		if ci == null or rect.size.x < 8.0 or rect.size.y < 8.0:
			return
		var a: float = clampf(alpha_mul, 0.0, 1.0)
		if a <= 0.01:
			return
		var x: float = floorf(rect.position.x)
		var y: float = floorf(rect.position.y)
		var rw: float = floorf(rect.size.x)
		var rh: float = floorf(rect.size.y)
		var r := Rect2(x, y, rw, rh)
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.04, 0.02, 0.04, 0.42 * a))
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.92, 0.72, 0.14 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.04, 0.02, 0.03, 0.28 * a))
		ci.draw_rect(r, Color(0.231, 0.125, 0.063, 0.98 * a), false, 2.0)
		ci.draw_rect(Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a), false, 1.5)
		var stud_col := Color(minf(1.0, gold_col.r + 0.16), minf(1.0, gold_col.g + 0.16), minf(1.0, gold_col.b + 0.14), 0.98 * a)
		for cp: Vector2 in [
			Vector2(x + 4.0, y + 4.0),
			Vector2(x + rw - 6.0, y + 4.0),
			Vector2(x + 4.0, y + rh - 6.0),
			Vector2(x + rw - 6.0, y + rh - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_inner_bezel(ci: CanvasItem, w: float, h: float) -> void:
		if ci == null or w < 12.0 or h < 12.0:
			return
		ci.draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#3b2010", 0.95), false, 3.0)
		ci.draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("#c8973a", 0.60), false, 1.0)
		var stud_col := Color("#e2b75a", 0.88)
		for cp: Vector2 in [
			Vector2(4.0, 4.0),
			Vector2(w - 7.0, 4.0),
			Vector2(4.0, h - 7.0),
			Vector2(w - 7.0, h - 7.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 3.0, 3.0), stud_col)


static func get_lyre_icon_tex() -> Texture2D:
	return OrchestraArt.get_lyre_icon_tex()


static func get_music_stand_tex() -> Texture2D:
	return OrchestraArt.get_music_stand_tex()


static func get_stage_bg_tex() -> Texture2D:
	return OrchestraArt.get_stage_bg_tex()


static func get_lantern_arch_tex() -> Texture2D:
	return OrchestraArt.get_lantern_arch_tex()


# ==============================================================================
# MINI ANTHEM NOTE-RIBBON PREVIEW
# ==============================================================================

class AnthemRibbonPreview extends Control:
	var note_indices: Array[int] = []
	var active_play_idx: int = -1
	var is_recording: bool = false

	func _init() -> void:
		custom_minimum_size = Vector2(200.0, 20.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.08, 0.05, 0.08, 0.90))
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#c8973a", 0.72) if not is_recording else Color("#eb5b5b", 0.95), false, 1.0)
		# Tiny 3-line musical staff
		for sl in range(3):
			var sy: float = 5.0 + float(sl) * 5.0
			draw_line(Vector2(4.0, sy), Vector2(w - 4.0, sy), Color(0.88, 0.78, 0.58, 0.22), 1.0)

		if note_indices.is_empty():
			return
		var count: int = note_indices.size()
		var max_shown: int = mini(count, 44)
		var start_idx: int = maxi(0, count - max_shown)
		var slot_w: float = minf(12.0, (w - 12.0) / float(maxi(1, max_shown)))
		for i in range(max_shown):
			var real_idx: int = start_idx + i
			var n_idx: int = clampi(note_indices[real_idx], 0, 7)
			var nx: float = 7.0 + float(i) * slot_w
			var ny: float = h - 4.0 - (float(n_idx) / 7.0) * (h - 8.0)
			var col: Color = NOTE_COLORS[n_idx]
			if real_idx == active_play_idx:
				draw_circle(Vector2(nx, ny), 4.5, Color("#ffffff", 0.95))
				draw_circle(Vector2(nx, ny), 3.0, col)
			else:
				draw_rect(Rect2(nx - 2.0, ny - 2.0, 4.0, 4.0), col)


# ==============================================================================
# FOREGROUND PIXEL-ART LAYER (MUSIC STANDS, FLOATING PIXEL NOTES, SPARKLES, BEZEL)
# ==============================================================================

class OrchestraStageFgLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as OrchestraGladeStageCanvas
		if st == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return

		# Mossy music stands nestled right in front of each choir musician
		for i in range(MUSICIANS.size()):
			var m: Dictionary = MUSICIANS[i]
			var mx: float = float(m.get("x", 100.0))
			var my: float = float(m.get("y", 140.0))
			var glow_t: float = st.musician_glow[i]
			var is_sel: bool = st.choir_mode or (st.selected_musician_idx == i)
			var stand_rect := Rect2(mx - 27.0, my + 24.0, 54.0, 45.0)
			if glow_t > 0.01:
				var col: Color = m.get("color", Color("#ffe082")) as Color
				draw_circle(Vector2(mx, my + 46.0), 26.0 + glow_t * 10.0, Color(col.r, col.g, col.b, 0.28 * glow_t))
			var stand_tint := Color(1.0, 1.0, 1.0, 1.0) if (is_sel or glow_t > 0.05) else Color(0.84, 0.82, 0.88, 0.94)
			var stand_tex: Texture2D = OrchestraArt.get_music_stand_tex()
			if stand_tex != null:
				draw_texture_rect(stand_tex, stand_rect, false, stand_tint)

		# Musical sparkles & floating pixel note sprites
		for sp: Dictionary in st.sparkles:
			var age: float = float(sp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(sp.get("max_age", 0.7)))
			var alpha: float = 1.0 - (age / max_age)
			var col: Color = sp.get("col", Color.WHITE) as Color
			var sz: float = float(sp.get("sz", 4.0))
			var px: float = floorf(float(sp.get("x", 0.0)))
			var py: float = floorf(float(sp.get("y", 0.0)))
			draw_rect(Rect2(px - sz * 0.5, py - sz * 0.5, sz, sz), Color(col.r, col.g, col.b, alpha))

		for fn: Dictionary in st.floating_notes:
			var age: float = float(fn.get("age", 0.0))
			var max_age: float = maxf(0.01, float(fn.get("max_age", 1.5)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var alpha: float = sin(minf(t * 5.0, 1.0) * PI * 0.5) * (1.0 - pow(t, 1.8))
			var nx: float = floorf(float(fn.get("x", 0.0)) + sin(age * 4.5 + float(fn.get("phase", 0.0))) * 9.0)
			var ny: float = floorf(float(fn.get("y", 0.0)))
			var spr_idx: int = int(fn.get("sprite_idx", 0)) % TEX_NOTE_SPRITES.size()
			var col: Color = fn.get("col", Color.WHITE) as Color
			draw_texture_rect(TEX_NOTE_SPRITES[spr_idx], Rect2(nx - 12.0, ny - 12.0, 24.0, 24.0), false, Color(col.r, col.g, col.b, alpha))

		OrchestraArt.draw_inner_bezel(self, w, h)


# ==============================================================================
# CRISP LINEAR CYRILLIC TEXT LAYER (SINGING BUBBLES, GLYPH NOTES, NAMEPLATES)
# ==============================================================================

class OrchestraStageTextLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as OrchestraGladeStageCanvas
		if st == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 16.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return

		# Floating crisp ♪ / ♫ glyphs drifting above the choir
		for fn: Dictionary in st.floating_notes:
			var age: float = float(fn.get("age", 0.0))
			var max_age: float = maxf(0.01, float(fn.get("max_age", 1.5)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var alpha: float = (1.0 - pow(t, 1.7)) * 0.92
			var nx: float = float(fn.get("x", 0.0)) + sin(age * 4.5 + float(fn.get("phase", 0.0))) * 9.0 + 13.0
			var ny: float = float(fn.get("y", 0.0)) - 2.0
			var glyph: String = str(fn.get("glyph", "♪"))
			var col: Color = fn.get("col", Color("#ffe885")) as Color
			draw_string(bold_font, Vector2(nx + 1.0, ny + 1.0), glyph, HORIZONTAL_ALIGNMENT_LEFT, 30.0, 16, Color(0.06, 0.03, 0.08, 0.80 * alpha))
			draw_string(bold_font, Vector2(nx, ny), glyph, HORIZONTAL_ALIGNMENT_LEFT, 30.0, 16, Color(col.r, col.g, col.b, alpha))

		# Timed singing speech bubbles over active choir musicians!
		for i in range(MUSICIANS.size()):
			var b_timer: float = st.musician_bubble_timers[i]
			var b_txt: String = st.musician_bubbles[i]
			if b_timer > 0.0 and not b_txt.is_empty():
				var m: Dictionary = MUSICIANS[i]
				var mx: float = float(m.get("x", 100.0))
				var my: float = float(m.get("y", 140.0))
				var col: Color = m.get("color", Color("#ffe082")) as Color
				var alpha: float = clampf(minf(b_timer * 3.0, 1.0), 0.0, 1.0)
				var bw: float = clampf(float(b_txt.length()) * 8.2 + 24.0, 82.0, 152.0)
				var bh: float = 26.0
				var bx: float = clampf(mx - bw * 0.5, 10.0, w - bw - 10.0)
				var by: float = clampf(my - 86.0 - (1.0 - alpha) * 8.0, 12.0, h - bh - 40.0)
				OrchestraArt.draw_walnut_plaque(
					self,
					Rect2(bx, by, bw, bh),
					Color(0.99, 0.96, 0.87, 0.96),
					col,
					alpha
				)
				draw_string(bold_font, Vector2(bx + 6.0, by + 18.0), b_txt, HORIZONTAL_ALIGNMENT_CENTER, bw - 12.0, 13, Color(0.15, 0.07, 0.03, alpha))

		# Clean bottom nameplates below each of the 5 choir musicians
		var sub_font: Font = body_font if body_font != null else bold_font
		for i in range(MUSICIANS.size()):
			var m: Dictionary = MUSICIANS[i]
			var mx: float = float(m.get("x", 100.0))
			var col: Color = m.get("color", Color("#f6cf65")) as Color
			var is_sel: bool = st.choir_mode or (st.selected_musician_idx == i)
			var is_active: bool = st.musician_glow[i] > 0.05
			var pw: float = 158.0
			var ph: float = 28.0
			var px: float = clampf(mx - pw * 0.5, 10.0, w - pw - 10.0)
			var py: float = h - ph - 8.0
			var bg: Color = Color(0.16, 0.10, 0.16, 0.94) if (is_sel or is_active) else Color(0.10, 0.06, 0.11, 0.82)
			var rim: Color = col if (is_sel or is_active) else Color("#7d6238", 0.72)
			OrchestraArt.draw_walnut_plaque(self, Rect2(px, py, pw, ph), bg, rim, 1.0)
			var short_n: String = str(m.get("short_name", ""))
			var pill_i: String = str(m.get("pill_label", ""))
			var line_txt: String = "%s · %s" % [short_n, pill_i]
			var txt_col: Color = Color(1.0, 0.96, 0.84, 1.0) if (is_sel or is_active) else Color(0.84, 0.78, 0.68, 0.88)
			draw_string(bold_font, Vector2(px + 6.0, py + 19.0), line_txt, HORIZONTAL_ALIGNMENT_CENTER, pw - 12.0, 12, txt_col)

		# Active song/concert banner floating softly under the top lantern arch
		if not st.banner_text.is_empty():
			var bw2: float = 380.0
			var bh2: float = 26.0
			var br := Rect2((w - bw2) * 0.5, 12.0, bw2, bh2)
			OrchestraArt.draw_walnut_plaque(self, br, Color(0.14, 0.08, 0.16, 0.90), Color("#f0c456"), 1.0)
			draw_string(sub_font, Vector2(br.position.x + 8.0, br.position.y + 18.0), st.banner_text, HORIZONTAL_ALIGNMENT_CENTER, bw2 - 16.0, 13, Color("#fff3bd"))


# ==============================================================================
# LUSH 16-BIT TWILIGHT MUSICAL GLADE STAGE CANVAS
# ==============================================================================

class OrchestraGladeStageCanvas extends Control:
	signal musician_clicked(musician_idx: int)

	# Exact glass centers of the 7 painted fairy lanterns in orchestra_lantern_arch.png (2x -> 940x112)
	const ARCH_LANTERN_CENTERS: Array[Vector2] = [
		Vector2(96.0, 36.0),
		Vector2(220.0, 46.0),
		Vector2(346.0, 50.0),
		Vector2(470.0, 55.0),
		Vector2(594.0, 50.0),
		Vector2(720.0, 46.0),
		Vector2(844.0, 36.0),
	]
	# Cozy tree-hollow lanterns nestled in the left/right framing birches of orchestra_stage_bg.png
	const TREE_HOLLOW_LANTERNS: Array[Vector2] = [
		Vector2(54.0, 126.0),
		Vector2(884.0, 122.0),
	]

	const BASE_CONDUCTOR_YAWS: Array[float] = [0.44, 0.22, 0.0, -0.22, -0.44]

	var clock: float = 0.0
	var selected_musician_idx: int = 0
	var choir_mode: bool = false
	var is_performing_song: bool = false
	var banner_text: String = ""

	var musician_rigs: Array[Popushok3DAnimator.TurnRig] = []
	var musician_front_tex: Array[Texture2D] = []
	var musician_blink_tex: Array[Texture2D] = []
	var musician_talk_tex: Array[Texture2D] = []
	var musician_glow: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	var musician_talk_timers: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	var musician_react_timers: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	var musician_spin_delays: Array[float] = [-1.0, -1.0, -1.0, -1.0, -1.0]
	var musician_bubbles: Array[String] = ["", "", "", "", ""]
	var musician_bubble_timers: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0]
	var musician_bubble_cursor: Array[int] = [0, 0, 0, 0, 0]
	var _choir_spin_cd: float = 0.0

	var floating_notes: Array[Dictionary] = []  # {x, y, vy, age, max_age, phase, col, sprite_idx, glyph}
	var sparkles: Array[Dictionary] = []        # {x, y, vx, vy, col, sz, age, max_age}
	var stars_bg: Array[Dictionary] = []
	var fireflies: Array[Dictionary] = []

	var _fg_layer: OrchestraStageFgLayer
	var _text_layer: OrchestraStageTextLayer

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_init_atmosphere()
		_build_musician_rigs()
		_fg_layer = OrchestraStageFgLayer.new()
		_fg_layer.owner_stage = self
		add_child(_fg_layer)
		_text_layer = OrchestraStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _init_atmosphere() -> void:
		stars_bg.clear()
		for i in range(34):
			# Keep dynamic twinkling pixel stars strictly within the open twilight amphitheater sky
			var sx: float = 156.0 + fmod(float(i * 67 + 29), STAGE_SIZE.x - 312.0)
			var sy: float = 16.0 + fmod(float(i * 31 + 11), 86.0)
			stars_bg.append({
				"x": floorf(sx * 0.5) * 2.0,
				"y": floorf(sy * 0.5) * 2.0,
				"sz": 2.0 if (i % 5 != 0) else 3.0,
				"ph": float(i) * 0.95,
				"tint": i % 3,
			})
		fireflies.clear()
		for i in range(16):
			fireflies.append({
				"x": fmod(float(i * 79 + 41), STAGE_SIZE.x - 40.0) + 20.0,
				"y": 54.0 + fmod(float(i * 37 + 19), 145.0),
				"ph": float(i) * 1.15,
				"rad": 14.0 + float(i % 4) * 6.0,
			})

	func _resolve_musician_rig_species(idx: int) -> String:
		var m: Dictionary = MUSICIANS[clampi(idx, 0, MUSICIANS.size() - 1)]
		var raw_sp: String = str(m.get("species_id", "player_baby"))
		if idx == 0 and raw_sp == "player_baby":
			return "player_gold" if FluffSystem.is_gold_crown() else "player_baby"
		return raw_sp

	func _load_musician_portraits(idx: int) -> void:
		var m: Dictionary = MUSICIANS[clampi(idx, 0, MUSICIANS.size() - 1)]
		var raw_sp: String = str(m.get("species_id", "player_baby"))
		var acc: String = "crown_gold" if (idx == 0 and FluffSystem.is_gold_crown()) else ""
		var idle_path: String = PopuhovoTheme.get_portrait_path(raw_sp, acc)
		var base_p: String = idle_path.trim_suffix(".png")
		var front_t: Texture2D = OrchestraArt.load_texture_safe(idle_path, null)
		var blink_t: Texture2D = OrchestraArt.load_texture_safe("%s_blink.png" % base_p, front_t)
		var talk_t: Texture2D = OrchestraArt.load_texture_safe("%s_talk.png" % base_p, front_t)
		musician_front_tex[idx] = front_t
		musician_blink_tex[idx] = blink_t
		musician_talk_tex[idx] = talk_t

	func _build_musician_rigs() -> void:
		musician_rigs.clear()
		musician_front_tex.clear()
		musician_blink_tex.clear()
		musician_talk_tex.clear()
		for i in range(MUSICIANS.size()):
			var rig_sp: String = _resolve_musician_rig_species(i)
			var start_dir: float = 1.0 if i <= 2 else -1.0
			var rig := Popushok3DAnimator.TurnRig.new(rig_sp, start_dir)
			rig.auto_face_velocity = false
			rig.set_yaw_direct(BASE_CONDUCTOR_YAWS[i])
			rig.gait_phase = float(i) * 1.25
			rig.wing_phase = float(i) * 0.90
			musician_rigs.append(rig)
			musician_front_tex.append(null)
			musician_blink_tex.append(null)
			musician_talk_tex.append(null)
			_load_musician_portraits(i)

	func refresh_player_crown_portrait() -> void:
		if musician_rigs.is_empty():
			return
		var rig_sp: String = _resolve_musician_rig_species(0)
		musician_rigs[0].apply_species_palette(rig_sp)
		_load_musician_portraits(0)
		queue_redraw()

	func trigger_staggered_choir_spins(dir: float = 1.0) -> void:
		var spin_sign: float = 1.0 if dir >= 0.0 else -1.0
		for i in range(MUSICIANS.size()):
			musician_spin_delays[i] = float(i) * 0.11
			if i < musician_rigs.size():
				musician_rigs[i].spin_dir = spin_sign if (i % 2 == 0) else -spin_sign

	func trigger_musician_note(musician_idx: int, note_idx: int, show_bubble: bool = true, custom_bubble: String = "") -> void:
		var idx: int = clampi(musician_idx, 0, MUSICIANS.size() - 1)
		var m: Dictionary = MUSICIANS[idx]
		var mx: float = float(m.get("x", 100.0))
		var my: float = float(m.get("y", 140.0))
		var m_col: Color = m.get("color", Color("#ffe082")) as Color
		var n_col: Color = NOTE_COLORS[clampi(note_idx, 0, NOTE_COLORS.size() - 1)]

		musician_glow[idx] = 1.0
		musician_talk_timers[idx] = 0.42
		musician_react_timers[idx] = 0.48
		if idx < musician_rigs.size():
			var rig: Popushok3DAnimator.TurnRig = musician_rigs[idx]
			rig.trigger_hop_squash(0.92, 1.08)
			if not rig.is_spinning():
				var audience_dir: float = 1.0 if ((note_idx + idx) % 2 == 0) else -1.0
				rig.set_facing(audience_dir, 0.24)

		# Floating colored pixel notes
		floating_notes.append({
			"x": mx + randf_range(-16.0, 16.0),
			"y": my - 34.0,
			"vy": randf_range(42.0, 58.0),
			"age": 0.0,
			"max_age": 1.45,
			"phase": randf_range(0.0, TAU),
			"col": n_col.lerp(m_col, 0.35),
			"sprite_idx": (note_idx + idx) % TEX_NOTE_SPRITES.size(),
			"glyph": "♪" if (note_idx % 2 == 0) else "♫",
		})

		# Soft musical sparkles
		for k in range(7):
			var ang: float = randf_range(-PI, 0.25)
			var spd: float = randf_range(36.0, 88.0)
			sparkles.append({
				"x": mx + randf_range(-18.0, 18.0),
				"y": my - 10.0 + randf_range(-16.0, 16.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd - 14.0,
				"col": n_col if (k % 2 == 0) else m_col,
				"sz": 3.0 if (k % 2 == 0) else 4.0,
				"age": 0.0,
				"max_age": randf_range(0.45, 0.78),
			})

		# Cute timed singing speech bubble!
		if show_bubble:
			if not custom_bubble.is_empty():
				musician_bubbles[idx] = custom_bubble
			else:
				var blist_raw: Variant = m.get("bubbles", ["Пух!"])
				var blist: Array = blist_raw as Array if typeof(blist_raw) == TYPE_ARRAY else ["Пух!"]
				var c_i: int = musician_bubble_cursor[idx]
				musician_bubble_cursor[idx] = c_i + 1
				musician_bubbles[idx] = str(blist[c_i % maxi(1, blist.size())])
			musician_bubble_timers[idx] = 0.95

	func trigger_celebration_bow() -> void:
		var cheers: Array[String] = ["Браво! Пух!", "Дзинь-ура!", "Мух-бис!", "Красота!", "Мурр-браво!"]
		for i in range(MUSICIANS.size()):
			trigger_musician_note(i, (i * 2) % 8, true, cheers[i % cheers.size()])
			musician_bubble_timers[i] = 1.8
		trigger_staggered_choir_spins(1.0)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				var best_i: int = -1
				var best_d: float = 86.0
				for i in range(MUSICIANS.size()):
					var m: Dictionary = MUSICIANS[i]
					var mpos := Vector2(float(m.get("x", 0.0)), float(m.get("y", 0.0)) + 6.0)
					var d: float = mb.position.distance_to(mpos)
					if d < best_d:
						best_d = d
						best_i = i
				if best_i >= 0:
					musician_clicked.emit(best_i)
					accept_event()

	func step(delta: float) -> void:
		clock += delta
		if _choir_spin_cd > 0.0:
			_choir_spin_cd = maxf(0.0, _choir_spin_cd - delta)
		for i in range(MUSICIANS.size()):
			if musician_glow[i] > 0.0:
				musician_glow[i] = maxf(0.0, musician_glow[i] - delta * 1.9)
			if musician_talk_timers[i] > 0.0:
				musician_talk_timers[i] = maxf(0.0, musician_talk_timers[i] - delta)
			if musician_react_timers[i] > 0.0:
				musician_react_timers[i] = maxf(0.0, musician_react_timers[i] - delta)
			if musician_bubble_timers[i] > 0.0:
				musician_bubble_timers[i] = maxf(0.0, musician_bubble_timers[i] - delta)

			if i < musician_rigs.size():
				var rig: Popushok3DAnimator.TurnRig = musician_rigs[i]
				if musician_spin_delays[i] >= 0.0:
					musician_spin_delays[i] -= delta
					if musician_spin_delays[i] <= 0.0:
						musician_spin_delays[i] = -1.0
						rig.trigger_spin(1.0, 1.0 if (i % 2 == 0) else -1.0, 8.6)
				var is_active: bool = choir_mode or is_performing_song or (selected_musician_idx == i) or (musician_glow[i] > 0.04)
				if not rig.is_spinning() and musician_react_timers[i] <= 0.0:
					# Smooth 3D turns looking gently toward conductor & neighbors across Front & Front-3/4!
					var sway_freq: float = 1.85 if is_active else 1.05
					var sway_amp: float = 0.42 if is_active else 0.30
					var desired_yaw: float = clampf(BASE_CONDUCTOR_YAWS[i] + sin(clock * sway_freq + float(i) * 1.24) * sway_amp, -0.78, 0.78)
					rig.target_yaw = desired_yaw
					if absf(desired_yaw) > 0.10:
						rig.facing_sign = 1.0 if desired_yaw >= 0.0 else -1.0
				var m_mode: String = "sing" if (is_active or musician_react_timers[i] > 0.0) else "idle"
				rig.step(delta, Vector2.INF, m_mode, -1.0)

		for i in range(floating_notes.size() - 1, -1, -1):
			var fn: Dictionary = floating_notes[i]
			var age: float = float(fn.get("age", 0.0)) + delta
			if age >= float(fn.get("max_age", 1.4)):
				floating_notes.remove_at(i)
			else:
				fn["age"] = age
				fn["y"] = float(fn.get("y", 0.0)) - float(fn.get("vy", 48.0)) * delta

		for i in range(sparkles.size() - 1, -1, -1):
			var sp: Dictionary = sparkles[i]
			var age: float = float(sp.get("age", 0.0)) + delta
			if age >= float(sp.get("max_age", 0.6)):
				sparkles.remove_at(i)
			else:
				sp["age"] = age
				sp["x"] = float(sp.get("x", 0.0)) + float(sp.get("vx", 0.0)) * delta
				sp["y"] = float(sp.get("y", 0.0)) + float(sp.get("vy", 0.0)) * delta

		queue_redraw()
		if _fg_layer != null:
			_fg_layer.queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _draw_fallback_stage_bg(w: float, h: float) -> void:
		# Fallback procedural backdrop used ONLY if orchestra_stage_bg.png fails to load
		var sky_cols: Array[Color] = [
			Color("#15142d"),
			Color("#1f1b3f"),
			Color("#2c2552"),
			Color("#3c3061"),
			Color("#4e3e69"),
		]
		var band_h: float = ceilf(152.0 / float(sky_cols.size()))
		for i in range(sky_cols.size()):
			draw_rect(Rect2(0.0, float(i) * band_h, w, band_h + 1.0), sky_cols[i])

		var moon_c := Vector2(w - 92.0, 52.0)
		draw_circle(moon_c, 26.0, Color("#ffe8a3", 0.14))
		draw_circle(moon_c, 15.0, Color("#fff2bd", 0.94))
		draw_circle(moon_c + Vector2(6.0, -3.0), 13.0, Color("#201c40", 1.0))

		var tree_xs: Array[float] = [24.0, 74.0, 158.0, 245.0, 365.0, 575.0, 695.0, 795.0, 868.0, 916.0]
		for ti in range(tree_xs.size()):
			var tx: float = tree_xs[ti]
			var th: float = 78.0 + float((ti * 19) % 36)
			var base_y: float = 158.0
			draw_rect(Rect2(tx - 4.0, base_y - 26.0, 8.0, 30.0), Color("#1e1a2e"))
			var pts := PackedVector2Array([
				Vector2(tx, base_y - th),
				Vector2(tx - 26.0, base_y - 16.0),
				Vector2(tx + 26.0, base_y - 16.0),
			])
			draw_colored_polygon(pts, Color("#1b2a36") if (ti % 2 == 0) else Color("#22363c"))

		draw_rect(Rect2(0.0, 148.0, w, h - 148.0), Color("#254534"))
		draw_rect(Rect2(0.0, 148.0, w, 6.0), Color("#366146"))
		draw_set_transform(Vector2(w * 0.5, 198.0), 0.0, Vector2(1.0, 0.34))
		draw_circle(Vector2.ZERO, 435.0, Color("#345d3f"))
		draw_circle(Vector2.ZERO, 412.0, Color("#3f6e49"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_fallback_lantern_arch(w: float) -> void:
		# Fallback procedural arch used ONLY if orchestra_lantern_arch.png fails to load
		var arch_pts := PackedVector2Array()
		var steps: int = 24
		for s in range(steps + 1):
			var u: float = float(s) / float(steps)
			var ax: float = lerpf(24.0, w - 24.0, u)
			var sag: float = sin(u * PI) * 26.0
			var ay: float = 20.0 + sag * 0.55
			arch_pts.append(Vector2(ax, ay))
		draw_polyline(arch_pts, Color("#4a2d18"), 5.0)
		draw_polyline(arch_pts, Color("#734928"), 2.5)
		for li in range(7):
			var u: float = lerpf(0.08, 0.92, float(li) / 6.0)
			var lx: float = lerpf(24.0, w - 24.0, u)
			var ly: float = 20.0 + sin(u * PI) * 26.0 * 0.55
			var sway: float = sin(clock * 2.0 + float(li) * 0.9) * 2.5
			var lpos := Vector2(lx + sway, ly + 12.0)
			draw_line(Vector2(lx, ly), lpos + Vector2(0.0, -5.0), Color("#3b2010"), 1.5)
			var pulse: float = 0.85 + 0.15 * sin(clock * 3.4 + float(li) * 1.1)
			draw_circle(lpos, 22.0 * pulse, Color("#ffcf66", 0.16))
			draw_circle(lpos, 12.0 * pulse, Color("#ffe388", 0.28))
			draw_rect(Rect2(lpos.x - 5.0, lpos.y - 6.0, 10.0, 12.0), Color("#4a2912"))
			draw_rect(Rect2(lpos.x - 3.5, lpos.y - 4.0, 7.0, 8.0), Color("#fff1a8"))

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return

		var sx_scale: float = w / STAGE_SIZE.x
		var sy_scale: float = h / STAGE_SIZE.y

		# 1. Handcrafted 16-bit twilight woodland amphitheater stage background (exact 2x of 470x125)
		var bg_tex: Texture2D = OrchestraArt.get_stage_bg_tex()
		var has_painted_bg: bool = bg_tex != null
		if has_painted_bg:
			draw_texture_rect(bg_tex, Rect2(0.0, 0.0, w, h), false)
		else:
			_draw_fallback_stage_bg(w, h)

		# 2. Softly twinkling pixel stars across the open twilight amphitheater sky
		for sb: Dictionary in stars_bg:
			var ph: float = float(sb.get("ph", 0.0))
			var tw: float = 0.30 + 0.70 * (0.5 + 0.5 * sin(clock * 2.3 + ph))
			var sz: float = float(sb.get("sz", 2.0))
			var sx: float = float(sb.get("x", 0.0)) * sx_scale
			var sy: float = float(sb.get("y", 0.0)) * sy_scale
			var tint_i: int = int(sb.get("tint", 0))
			var star_col: Color = Color("#fff5c9") if tint_i == 0 else (Color("#e2ecff") if tint_i == 1 else Color("#ffe2f2"))
			draw_rect(Rect2(sx, sy, sz, sz), Color(star_col.r, star_col.g, star_col.b, tw * 0.82))
			if tw > 0.86 and sz >= 3.0:
				var gl_col := Color(star_col.r, star_col.g, star_col.b, (tw - 0.86) * 2.8)
				draw_rect(Rect2(sx - 2.0, sy, 2.0, 2.0), gl_col)
				draw_rect(Rect2(sx + sz, sy, 2.0, 2.0), gl_col)
				draw_rect(Rect2(sx, sy - 2.0, 2.0, 2.0), gl_col)
				draw_rect(Rect2(sx, sy + sz, 2.0, 2.0), gl_col)

		# 3. Warm gentle candle-breath glow inside the left & right birch tree-hollow lanterns
		if has_painted_bg:
			for hi in range(TREE_HOLLOW_LANTERNS.size()):
				var hpos := Vector2(TREE_HOLLOW_LANTERNS[hi].x * sx_scale, TREE_HOLLOW_LANTERNS[hi].y * sy_scale)
				var hpulse: float = 0.88 + 0.12 * sin(clock * 2.9 + float(hi) * 2.1)
				draw_circle(hpos, 24.0 * hpulse, Color("#ffbf52", 0.09 * hpulse))
				draw_circle(hpos, 12.0 * hpulse, Color("#ffe388", 0.14 * hpulse))

		# 4. Dynamic golden & pastel spotlight cones + subtle glowing cushion rim highlights
		var choir_energy: float = 0.0
		for i in range(MUSICIANS.size()):
			var m: Dictionary = MUSICIANS[i]
			var mx: float = float(m.get("x", 100.0))
			var my: float = float(m.get("y", 140.0))
			var col: Color = m.get("color", Color("#ffe082")) as Color
			var is_sel: bool = choir_mode or (selected_musician_idx == i)
			var g: float = musician_glow[i]
			choir_energy = maxf(choir_energy, g)

			# Soft layered stage spotlight beam from overhead arch down to the mossy pedestal
			var cone_a: float = (0.10 if is_sel else 0.015) + g * 0.19
			if cone_a > 0.02:
				var outer_pts := PackedVector2Array([
					Vector2(mx - 24.0, 26.0),
					Vector2(mx + 24.0, 26.0),
					Vector2(mx + 72.0, my + 60.0),
					Vector2(mx - 72.0, my + 60.0),
				])
				draw_colored_polygon(outer_pts, Color(col.r, col.g, col.b, cone_a * 0.55))
				var inner_pts := PackedVector2Array([
					Vector2(mx - 14.0, 28.0),
					Vector2(mx + 14.0, 28.0),
					Vector2(mx + 48.0, my + 58.0),
					Vector2(mx - 48.0, my + 58.0),
				])
				draw_colored_polygon(inner_pts, Color(col.r, col.g, col.b, cone_a * 0.65))

			# Cushion highlight aligned cleanly over the handcrafted mossy pedestal at (mx, my + 48)
			if has_painted_bg:
				if is_sel or g > 0.02:
					var rim_pulse: float = 0.85 + 0.15 * sin(clock * 3.6 + float(i) * 1.1)
					var rim_a: float = clampf((0.36 if is_sel else 0.0) + g * 0.58, 0.0, 0.92) * rim_pulse
					var fill_a: float = clampf((0.10 if is_sel else 0.0) + g * 0.22, 0.0, 0.34)
					draw_set_transform(Vector2(mx, my + 45.0), 0.0, Vector2(1.0, 0.33))
					draw_circle(Vector2.ZERO, 42.0, Color(col.r, col.g, col.b, fill_a))
					draw_arc(Vector2.ZERO, 43.0, 0.0, TAU, 36, Color(col.r, col.g, col.b, rim_a), 2.5)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_set_transform(Vector2(mx, my + 48.0), 0.0, Vector2(1.0, 0.42))
				draw_circle(Vector2.ZERO, 46.0, Color("#1c3424", 0.72))
				draw_circle(Vector2.ZERO, 40.0, Color("#4c804e") if not is_sel else col.lerp(Color("#4c804e"), 0.55))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 5. Warm pulsing amber glow halos + foreground carved birch-vine & 7 fairy lantern arch
		var arch_tex: Texture2D = OrchestraArt.get_lantern_arch_tex()
		if arch_tex != null:
			var arch_h: float = 112.0 * sy_scale
			# Soft multi-ring amber lantern halos pulsing warmly BEHIND the crisp painted lanterns
			for li in range(ARCH_LANTERN_CENTERS.size()):
				var lc: Vector2 = ARCH_LANTERN_CENTERS[li]
				var lpos := Vector2(lc.x * sx_scale, lc.y * sy_scale)
				var pulse: float = 0.86 + 0.14 * sin(clock * 3.2 + float(li) * 1.15) + choir_energy * 0.08
				draw_circle(lpos, 32.0 * pulse, Color("#ffc354", 0.075))
				draw_circle(lpos, 21.0 * pulse, Color("#ffd36e", 0.14))
				draw_circle(lpos, 13.0 * pulse, Color("#ffe894", 0.22))
			# Crisp 2x pixel-perfect foreground birch-vine & fairy lantern arch (470x56 -> 940x112)
			draw_texture_rect(arch_tex, Rect2(0.0, 0.0, w, arch_h), false)
			# Subtle luminous warm core shimmer right over each lantern glass pane
			for li in range(ARCH_LANTERN_CENTERS.size()):
				var lc2: Vector2 = ARCH_LANTERN_CENTERS[li]
				var lpos2 := Vector2(lc2.x * sx_scale, lc2.y * sy_scale)
				var shimmer: float = 0.75 + 0.25 * sin(clock * 4.4 + float(li) * 1.4)
				draw_circle(lpos2, 6.0 * shimmer, Color("#fff7cc", 0.16 * shimmer))
		else:
			_draw_fallback_lantern_arch(w)

		# 6. 5 Live 3D Animated Popushok Choir Musicians (native wing-beat, singing bounce & 360 spins!)
		var eq_player: Dictionary = FluffSystem.equipped_wardrobe
		var player_aura: String = str(eq_player.get("aura", ""))
		for i in range(MUSICIANS.size()):
			if i >= musician_rigs.size():
				continue
			var m: Dictionary = MUSICIANS[i]
			var mx: float = float(m.get("x", 100.0))
			var my: float = float(m.get("y", 140.0))
			var rig: Popushok3DAnimator.TurnRig = musician_rigs[i]
			var react_t: float = musician_react_timers[i]
			var react_hop: float = sin(clampf(react_t / 0.48, 0.0, 1.0) * PI) * 11.0 if react_t > 0.0 else 0.0
			var center_pos := Vector2(roundf(mx), roundf(my - 4.0 - react_hop))
			var draw_sz := Vector2(114.0, 104.0)
			var is_active: bool = choir_mode or is_performing_song or (selected_musician_idx == i) or (musician_glow[i] > 0.04)
			var m_mode: String = "sing" if (is_active or react_t > 0.0) else "idle"

			if i == 0 and not player_aura.is_empty():
				var px_s: float = draw_sz.y / WardrobeArt.PORTRAIT_BASE_H
				var a_ox: float = center_pos.x - (WardrobeArt.PORTRAIT_BASE_W * 0.5) * px_s
				var a_oy: float = center_pos.y - rig.hop_px - (WardrobeArt.PORTRAIT_BASE_H * 0.5) * px_s
				WardrobeArt.draw_portrait_overlay(self, {"aura": player_aura}, px_s, a_ox / px_s, a_oy, clock)

			var m_opts: Dictionary = {
				"draw_wings": true,
				"draw_paws": false,
				"draw_shadow": true,
				"shadow_y_offset": draw_sz.y * 0.45 + react_hop,
				"shadow_color": Color(0.06, 0.04, 0.10, 0.34),
				"is_talking": musician_talk_timers[i] > 0.0,
				"slices": 10,
			}
			if i < musician_blink_tex.size() and musician_blink_tex[i] != null:
				m_opts["blink_tex"] = musician_blink_tex[i]
			if i < musician_talk_tex.size() and musician_talk_tex[i] != null:
				m_opts["talk_tex"] = musician_talk_tex[i]
			var front_t: Texture2D = musician_front_tex[i] if i < musician_front_tex.size() else null
			Popushok3DAnimator.draw_popushok_3d(self, front_t, center_pos, draw_sz, rig, m_mode, m_opts)

			# Sync player's equipped wardrobe onto Musician 0 (gating front-only face pieces cleanly on 360 spins!)
			if i == 0:
				var y_ang: float = wrapf(rig.yaw, -PI, PI)
				var c_yaw: float = cos(y_ang)
				var s_yaw: float = sin(y_ang)
				var eq_render: Dictionary = {
					"head": str(eq_player.get("head", "")),
					"neck": str(eq_player.get("neck", "")),
					"face": "" if c_yaw < -0.15 else str(eq_player.get("face", "")),
					"paws": str(eq_player.get("paws", "")),
					"aura": "",
				}
				var has_wear: bool = (
					not str(eq_render["head"]).is_empty()
					or not str(eq_render["neck"]).is_empty()
					or not str(eq_render["face"]).is_empty()
					or not str(eq_render["paws"]).is_empty()
				)
				if has_wear:
					var px_s2: float = draw_sz.y / WardrobeArt.PORTRAIT_BASE_H
					var breath: float = 1.0 + 0.014 * sin(rig.idle_clock * 2.8)
					var sx_b: float = clampf(rig.squash.x, 0.90, 1.12) * breath
					var sy_b: float = clampf(rig.squash.y, 0.90, 1.10) * (2.0 - breath)
					var flip_s: float = -1.0 if s_yaw < -0.35 else 1.0
					var fsh_x: float = lerpf(0.86, 1.0, absf(c_yaw))
					var w_pivot := Vector2(roundf(center_pos.x + s_yaw * 4.0), roundf(center_pos.y - rig.hop_px))
					var hw: float = (WardrobeArt.PORTRAIT_BASE_W * 0.5) * px_s2
					var hh: float = (WardrobeArt.PORTRAIT_BASE_H * 0.5) * px_s2
					draw_set_transform(w_pivot, rig.tilt_rad, Vector2(flip_s * sx_b * fsh_x, sy_b))
					WardrobeArt.draw_portrait_overlay(self, eq_render, px_s2, -hw / px_s2, -hh, clock)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 7. Drifting twilight woodland fireflies
		for ff: Dictionary in fireflies:
			var ph: float = float(ff.get("ph", 0.0))
			var rad: float = float(ff.get("rad", 16.0))
			var fx: float = float(ff.get("x", 100.0)) * sx_scale + cos(clock * 0.85 + ph) * rad
			var fy: float = float(ff.get("y", 100.0)) * sy_scale + sin(clock * 1.15 + ph * 1.3) * (rad * 0.55)
			var fa: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * 3.2 + ph))
			draw_circle(Vector2(fx, fy), 6.0, Color("#ffe985", 0.18 * fa))
			draw_rect(Rect2(floorf(fx) - 1.0, floorf(fy) - 1.0, 3.0, 3.0), Color("#fff8bf", fa))


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _book: PanelContainer
var _status_lbl: Label
var _stage: OrchestraGladeStageCanvas

# Voice selector & choir controls
var _voice_btns: Array[Button] = []
var _choir_btn: Button
var _chirp_btn: Button
var _selected_voice_idx: int = 0
var _choir_mode: bool = false
var _chirp_harmony: bool = true

# 8-Key Woodland Musical Keyboard
var _key_btns: Array[Button] = []
var _key_flash_timers: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

# Songbook playback state
var _song_btns: Dictionary = {}  # song_id -> Button
var _song_desc_lbl: Label
var _songs_list: Array[Dictionary] = []
var _is_playing_song: bool = false
var _playing_song_id: String = ""
var _playing_song_title: String = ""
var _playing_is_custom: bool = false
var _play_events: Array[Dictionary] = []  # [{time: float, note: int, voice: String, dur: float, orig_idx: int}]
var _play_cursor: int = 0
var _play_elapsed: float = 0.0
var _play_total_dur: float = 0.0

# Custom Anthem Studio state
var _is_recording: bool = false
var _recorded_notes: Array[Dictionary] = []
var _last_record_clock: float = 0.0
var _record_clock: float = 0.0
var _rec_btn: Button
var _play_anthem_btn: Button
var _anthem_info_lbl: Label
var _anthem_ribbon: AnthemRibbonPreview


func _init() -> void:
	name = "OrchestraModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_songs_list = DataRegistry.get_orchestra_songs()
	_build_ui()

	if not EventBus.orchestra_requested.is_connected(open_modal):
		EventBus.orchestra_requested.connect(open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.connect(_on_game_state_reset)
	if not EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.connect(_on_game_state_reset)


func _exit_tree() -> void:
	if EventBus.orchestra_requested.is_connected(open_modal):
		EventBus.orchestra_requested.disconnect(open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.disconnect(_on_game_state_reset)
	if EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.disconnect(_on_game_state_reset)


func _on_game_state_reset() -> void:
	_stop_playback()
	_cancel_recording()
	if _stage != null:
		_stage.refresh_player_crown_portrait()
	_refresh_all_ui()


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	_stop_playback()
	_cancel_recording()
	if _songs_list.is_empty():
		_songs_list = DataRegistry.get_orchestra_songs()
	if _stage != null:
		_stage.refresh_player_crown_portrait()
		_stage.selected_musician_idx = _selected_voice_idx
		_stage.choir_mode = _choir_mode
		_stage.banner_text = ""
	_refresh_all_ui()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	_stop_playback()
	_cancel_recording()
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible:
		return
	if _is_recording:
		_record_clock += delta
	if _stage != null:
		_stage.step(delta)
	_step_key_flashes(delta)
	if _is_playing_song:
		_step_playback(delta)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.meta_pressed or kev.ctrl_pressed or kev.alt_pressed:
			return
		if kev.pressed and not kev.echo:
			var phys: Key = kev.physical_keycode
			var logk: Key = kev.keycode
			if event.is_action_pressed("toggle_pause") or phys == KEY_ESCAPE or logk == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if event.is_action_pressed("toggle_mute"):
				return
			var note_idx: int = _keycode_to_note(phys, logk)
			if note_idx >= 0:
				_play_user_note(note_idx)
				get_viewport().set_input_as_handled()
				return
			if phys == KEY_SPACE or logk == KEY_SPACE:
				if _is_playing_song:
					_stop_playback()
				else:
					_toggle_choir_mode()
				get_viewport().set_input_as_handled()
				return
		# Swallow other gameplay keys so player/modals underneath never trigger
		get_viewport().set_input_as_handled()


func _keycode_to_note(phys: Key, logk: Key) -> int:
	var pairs: Array = [
		[KEY_1, KEY_A],
		[KEY_2, KEY_S],
		[KEY_3, KEY_D],
		[KEY_4, KEY_F],
		[KEY_5, KEY_G],
		[KEY_6, KEY_H],
		[KEY_7, KEY_J],
		[KEY_8, KEY_K],
	]
	for i in range(pairs.size()):
		var p: Array = pairs[i]
		var k1: Key = p[0] as Key
		var k2: Key = p[1] as Key
		if phys == k1 or phys == k2 or logk == k1 or logk == k2:
			return i
	return -1


# ==============================================================================
# VOICE MAPPING & NOTE PERFORMANCE
# ==============================================================================

func _normalize_voice_id(raw_voice: String) -> String:
	match raw_voice.to_lower().strip_edges():
		"choir", "all":
			return "choir"
		"bell", "bells", "snezhik_bells":
			return "snezhik_bells"
		"ocarina", "mint_ocarina":
			return "mint_ocarina"
		"harp", "strawberry_harp":
			return "strawberry_harp"
		"drum", "purr", "bass", "gnezdyuh_purr":
			return "gnezdyuh_purr"
		_:
			return "royal_flute"


func _voice_to_musician_idx(voice_id: String) -> int:
	match voice_id:
		"snezhik_bells":
			return 1
		"mint_ocarina":
			return 2
		"strawberry_harp":
			return 3
		"gnezdyuh_purr":
			return 4
		_:
			return 0


func _get_active_voice_id() -> String:
	if _choir_mode:
		return "choir"
	var m: Dictionary = MUSICIANS[clampi(_selected_voice_idx, 0, MUSICIANS.size() - 1)]
	return str(m.get("voice_id", "royal_flute"))


func _play_user_note(note_idx: int) -> void:
	var safe_idx: int = clampi(note_idx, 0, 7)
	var voice_id: String = _get_active_voice_id()
	_trigger_orchestra_note(safe_idx, voice_id, 0.44, _chirp_harmony)

	if _is_recording:
		if _recorded_notes.size() < MAX_ANTHEM_NOTES:
			var dly: float = 0.0 if _recorded_notes.is_empty() else clampf(_record_clock - _last_record_clock, 0.08, 2.2)
			_last_record_clock = _record_clock
			_recorded_notes.append({
				"note": safe_idx,
				"voice": voice_id,
				"delay": dly,
			})
			_refresh_anthem_studio_ui()
			_refresh_status_pill()
		if _recorded_notes.size() >= MAX_ANTHEM_NOTES:
			_stop_and_save_recording()


func _trigger_orchestra_note(note_idx: int, raw_voice: String, duration: float = 0.42, with_chirp: bool = false, song_step_i: int = -1) -> void:
	var safe_idx: int = clampi(note_idx, 0, 7)
	var voice_id: String = _normalize_voice_id(raw_voice)
	_flash_key(safe_idx)

	if voice_id == "choir":
		# Lush woodland choir harmony across all 5 voices!
		AudioSystem.play_orchestra_note(safe_idx, "royal_flute", duration)
		AudioSystem.play_orchestra_note(safe_idx, "snezhik_bells", duration * 0.92)
		AudioSystem.play_orchestra_note(clampi(safe_idx + 2, 0, 7) if safe_idx <= 5 else safe_idx, "strawberry_harp", duration * 0.95)
		AudioSystem.play_orchestra_note(safe_idx, "mint_ocarina", duration * 0.80)
		AudioSystem.play_orchestra_note(safe_idx, "gnezdyuh_purr", duration * 0.90)
		if with_chirp and safe_idx < AudioSystem.ORCHESTRA_NOTES.size():
			AudioSystem.play_popushok_chirp_pitch(AudioSystem.ORCHESTRA_NOTES[safe_idx])
		if _stage != null:
			var lead_bubble_i: int = safe_idx % MUSICIANS.size()
			for i in range(MUSICIANS.size()):
				_stage.trigger_musician_note(i, safe_idx, i == lead_bubble_i)
			if _stage._choir_spin_cd <= 0.0:
				_stage.trigger_staggered_choir_spins(1.0 if (safe_idx % 2 == 0) else -1.0)
				_stage._choir_spin_cd = 2.6
		return

	# During canonical songs, let Mятный попух occasionally duet on flute phrases so all 5 shine!
	var actual_voice: String = voice_id
	if song_step_i >= 0 and voice_id == "royal_flute" and (song_step_i % 3 == 1):
		actual_voice = "mint_ocarina"

	AudioSystem.play_orchestra_note(safe_idx, actual_voice, duration)
	if with_chirp and safe_idx < AudioSystem.ORCHESTRA_NOTES.size():
		AudioSystem.play_popushok_chirp_pitch(AudioSystem.ORCHESTRA_NOTES[safe_idx])

	if _stage != null:
		var m_idx: int = _voice_to_musician_idx(actual_voice)
		_stage.trigger_musician_note(m_idx, safe_idx, true)


# ==============================================================================
# SONGBOOK & CUSTOM ANTHEM PLAYBACK
# ==============================================================================

func _start_canonical_song(song_id: String) -> void:
	if _is_playing_song and not _playing_is_custom and _playing_song_id == song_id:
		_stop_playback()
		return
	_cancel_recording()
	_stop_playback()

	var song: Dictionary = DataRegistry.get_orchestra_song(song_id)
	if song.is_empty():
		return
	var tempo_bpm: float = maxf(40.0, float(song.get("tempo_bpm", 96)))
	var sec_per_beat: float = 60.0 / tempo_bpm
	var notes_raw: Variant = song.get("notes", [])
	if typeof(notes_raw) != TYPE_ARRAY:
		return

	_play_events.clear()
	var max_end: float = 0.8
	var arr: Array = notes_raw as Array
	for i in range(arr.size()):
		var ev_v: Variant = arr[i]
		if typeof(ev_v) != TYPE_DICTIONARY:
			continue
		var nd: Dictionary = ev_v as Dictionary
		var t_sec: float = maxf(0.0, float(nd.get("beat", 0.0)) * sec_per_beat)
		var dur_sec: float = clampf(float(nd.get("dur", 1.0)) * sec_per_beat * 0.92, 0.18, 1.4)
		_play_events.append({
			"time": t_sec,
			"note": clampi(int(nd.get("note", 0)), 0, 7),
			"voice": str(nd.get("voice", "flute")),
			"dur": dur_sec,
			"orig_idx": i,
		})
		max_end = maxf(max_end, t_sec + dur_sec + 0.35)

	_play_events.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("time", 0.0)) < float(b.get("time", 0.0))
	)
	if _play_events.is_empty():
		return

	_is_playing_song = true
	_playing_is_custom = false
	_playing_song_id = song_id
	_playing_song_title = str(song.get("title", song_id))
	_play_cursor = 0
	_play_elapsed = 0.0
	_play_total_dur = max_end
	if _song_desc_lbl != null:
		_song_desc_lbl.text = str(song.get("desc", ""))
	if _stage != null:
		_stage.is_performing_song = true
		_stage.banner_text = "♪ Исполняется: %s" % _playing_song_title
		_stage.trigger_staggered_choir_spins(1.0)
	_refresh_all_ui()


func _start_custom_anthem_playback() -> void:
	if _is_playing_song and _playing_is_custom:
		_stop_playback()
		return
	if FluffSystem.orchestra_custom_anthem.is_empty():
		return
	_cancel_recording()
	_stop_playback()

	_play_events.clear()
	var cur_t: float = 0.0
	for i in range(FluffSystem.orchestra_custom_anthem.size()):
		var ev_v: Variant = FluffSystem.orchestra_custom_anthem[i]
		if typeof(ev_v) != TYPE_DICTIONARY:
			continue
		var nd: Dictionary = ev_v as Dictionary
		if i > 0:
			cur_t += clampf(float(nd.get("delay", 0.28)), 0.06, 2.2)
		_play_events.append({
			"time": cur_t,
			"note": clampi(int(nd.get("note", 0)), 0, 7),
			"voice": str(nd.get("voice", "royal_flute")),
			"dur": 0.44,
			"orig_idx": i,
		})
	if _play_events.is_empty():
		return

	_is_playing_song = true
	_playing_is_custom = true
	_playing_song_id = "custom_anthem"
	_playing_song_title = "Авторский гимн Попухово"
	_play_cursor = 0
	_play_elapsed = 0.0
	_play_total_dur = cur_t + 0.85
	if _stage != null:
		_stage.is_performing_song = true
		_stage.banner_text = "♪ Звучит ваш Гимн Попухово!"
		_stage.trigger_staggered_choir_spins(1.0)
	_refresh_all_ui()


func _stop_playback() -> void:
	_is_playing_song = false
	_playing_song_id = ""
	_playing_song_title = ""
	_playing_is_custom = false
	_play_events.clear()
	_play_cursor = 0
	_play_elapsed = 0.0
	_play_total_dur = 0.0
	if _anthem_ribbon != null:
		_anthem_ribbon.active_play_idx = -1
		_anthem_ribbon.queue_redraw()
	if _stage != null:
		_stage.is_performing_song = false
		_stage.banner_text = ""
	_refresh_all_ui()


func _step_playback(delta: float) -> void:
	_play_elapsed += delta
	while _play_cursor < _play_events.size():
		var ev: Dictionary = _play_events[_play_cursor]
		if float(ev.get("time", 0.0)) > _play_elapsed:
			break
		var n_idx: int = int(ev.get("note", 0))
		var v_id: String = str(ev.get("voice", "royal_flute"))
		var dur: float = float(ev.get("dur", 0.42))
		var orig_i: int = int(ev.get("orig_idx", _play_cursor))
		_trigger_orchestra_note(n_idx, v_id, dur, false, -1 if _playing_is_custom else orig_i)
		if _stage != null and orig_i > 0 and (orig_i % 10 == 0) and _stage._choir_spin_cd <= 0.0:
			_stage.trigger_staggered_choir_spins(1.0 if (orig_i % 20 == 0) else -1.0)
			_stage._choir_spin_cd = 2.8
		if _playing_is_custom and _anthem_ribbon != null:
			_anthem_ribbon.active_play_idx = orig_i
			_anthem_ribbon.queue_redraw()
		_play_cursor += 1

	_refresh_status_pill()
	if _play_elapsed >= _play_total_dur:
		var finished_id: String = _playing_song_id
		var finished_title: String = _playing_song_title
		_stop_playback()
		FluffSystem.record_orchestra_performance(finished_id)
		AudioSystem.play_celebrate_chord()
		if _stage != null:
			_stage.trigger_celebration_bow()
			_stage.banner_text = "★ Браво! Исполнено: «%s» ★" % finished_title
		_refresh_all_ui()


# ==============================================================================
# CUSTOM ANTHEM RECORDER
# ==============================================================================

func _toggle_recording() -> void:
	if _is_recording:
		_stop_and_save_recording()
	else:
		_start_recording()


func _start_recording() -> void:
	_stop_playback()
	_is_recording = true
	_recorded_notes.clear()
	_record_clock = 0.0
	_last_record_clock = 0.0
	if _stage != null:
		_stage.banner_text = "● Идёт запись Гимна Попухово! Нажимай 1–8 / A–K"
	_refresh_all_ui()


func _stop_and_save_recording() -> void:
	_is_recording = false
	if not _recorded_notes.is_empty():
		FluffSystem.save_custom_anthem(_recorded_notes)
		AudioSystem.play_celebrate_chord()
		if _stage != null:
			_stage.trigger_celebration_bow()
			_stage.banner_text = "✓ Гимн Попухово сохранён (%d нот)!" % _recorded_notes.size()
	else:
		if _stage != null:
			_stage.banner_text = ""
	_recorded_notes.clear()
	_refresh_all_ui()


func _cancel_recording() -> void:
	_is_recording = false
	_recorded_notes.clear()
	_record_clock = 0.0
	_last_record_clock = 0.0


# ==============================================================================
# UI BUILDER
# ==============================================================================

func _build_ui() -> void:
	# Warm twilight woodland backdrop
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.04, 0.10, 0.66)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 6)
	_book.add_child(root_vbox)

	# ── Header Row ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var lyre_ico := TextureRect.new()
	lyre_ico.texture = get_lyre_icon_tex()
	lyre_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lyre_ico.custom_minimum_size = Vector2(34, 34)
	lyre_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lyre_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lyre_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(lyre_ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Оркестр Попухово · Живой хор полянки",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Song Status Pill
	var status_pill := PanelContainer.new()
	status_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	status_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 6))
	status_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(status_pill)

	_status_lbl = PopuhovoTheme.make_label("♪ Свободная игра · Флейта", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	status_pill.add_child(_status_lbl)

	var close_btn := _make_compact_btn("✕ [Esc]", Vector2(82, 36), 13)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# ── 940×250 Twilight Musical Glade Stage inside Carved Walnut Bezel ──
	var stage_center := CenterContainer.new()
	stage_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(stage_center)

	var stage_bezel := PanelContainer.new()
	stage_bezel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_bezel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 8))
	stage_center.add_child(stage_bezel)

	_stage = OrchestraGladeStageCanvas.new()
	_stage.musician_clicked.connect(_on_stage_musician_clicked)
	stage_bezel.add_child(_stage)

	# ── Voice Selector Row (5 Popushok Voices + Full Choir Toggle + Chirp Toggle) ──
	var voice_row := HBoxContainer.new()
	voice_row.add_theme_constant_override("separation", 6)
	voice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(voice_row)

	_voice_btns.clear()
	for i in range(MUSICIANS.size()):
		var m: Dictionary = MUSICIANS[i]
		var lbl: String = "%s · %s" % [str(m.get("short_name", "")), str(m.get("pill_label", ""))]
		var vbtn: Button = _make_compact_btn(lbl, Vector2(126, 34), 12)
		vbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_i: int = i
		vbtn.pressed.connect(func() -> void: _select_voice(cap_i, true))
		voice_row.add_child(vbtn)
		_voice_btns.append(vbtn)

	_choir_btn = _make_compact_btn("★ Весь хор вместе!", Vector2(158, 34), 12)
	_choir_btn.pressed.connect(_toggle_choir_mode)
	voice_row.add_child(_choir_btn)

	_chirp_btn = _make_compact_btn("♪ Подпевка: Вкл", Vector2(126, 34), 12)
	_chirp_btn.pressed.connect(_toggle_chirp_harmony)
	voice_row.add_child(_chirp_btn)

	# ── Interactive 8-Key Woodland Musical Keyboard ──
	var kb_bezel := PanelContainer.new()
	kb_bezel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kb_bezel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 8))
	root_vbox.add_child(kb_bezel)

	var kb_row := HBoxContainer.new()
	kb_row.add_theme_constant_override("separation", 6)
	kb_bezel.add_child(kb_row)

	_key_btns.clear()
	for k_i in range(NOTE_NAMES.size()):
		var kbtn := _make_piano_key_button(k_i)
		var cap_k: int = k_i
		kbtn.pressed.connect(func() -> void: _play_user_note(cap_k))
		kb_row.add_child(kbtn)
		_key_btns.append(kbtn)

	# ── Bottom Deck: Canonical Songbook (Left) + Custom Anthem Studio (Right) ──
	var deck := HBoxContainer.new()
	deck.add_theme_constant_override("separation", 10)
	deck.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(deck)

	# Left Card: Canonical Songbook (4 songs)
	var song_card := PanelContainer.new()
	song_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	song_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	song_card.size_flags_stretch_ratio = 1.38
	song_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	deck.add_child(song_card)

	var song_vb := VBoxContainer.new()
	song_vb.add_theme_constant_override("separation", 5)
	song_card.add_child(song_vb)

	var song_hdr := HBoxContainer.new()
	song_hdr.add_theme_constant_override("separation", 8)
	song_vb.add_child(song_hdr)

	var sb_title := PopuhovoTheme.make_label("♪ Нотная книга Попухово", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	song_hdr.add_child(sb_title)

	_song_desc_lbl = PopuhovoTheme.make_label(
		"Выбери любимую мелодию Попухово для живого выступления хора!",
		11,
		Color("#dfd2b8"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		false
	)
	_song_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_song_desc_lbl.clip_text = true
	_song_desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	song_hdr.add_child(_song_desc_lbl)

	var song_grid := GridContainer.new()
	song_grid.columns = 2
	song_grid.add_theme_constant_override("h_separation", 6)
	song_grid.add_theme_constant_override("v_separation", 5)
	song_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	song_vb.add_child(song_grid)

	_song_btns.clear()
	for s_d: Dictionary in _songs_list:
		var sid: String = str(s_d.get("id", ""))
		var stitle: String = str(s_d.get("title", sid))
		var sdesc: String = str(s_d.get("desc", ""))
		var sbtn: Button = _make_compact_btn("▶ %s" % stitle, Vector2(220, 32), 12)
		sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sbtn.tooltip_text = sdesc
		var cap_sid: String = sid
		var cap_desc: String = sdesc
		sbtn.pressed.connect(func() -> void: _start_canonical_song(cap_sid))
		sbtn.mouse_entered.connect(func() -> void:
			if not _is_playing_song and _song_desc_lbl != null:
				_song_desc_lbl.text = cap_desc
		)
		song_grid.add_child(sbtn)
		_song_btns[sid] = sbtn

	# Right Card: Custom «Гимн Попухово» Studio
	var anthem_card := PanelContainer.new()
	anthem_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anthem_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	anthem_card.size_flags_stretch_ratio = 1.0
	anthem_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	deck.add_child(anthem_card)

	var anthem_vb := VBoxContainer.new()
	anthem_vb.add_theme_constant_override("separation", 5)
	anthem_card.add_child(anthem_vb)

	var ant_hdr := HBoxContainer.new()
	ant_hdr.add_theme_constant_override("separation", 6)
	anthem_vb.add_child(ant_hdr)

	var ant_title := PopuhovoTheme.make_label("★ Студия: Гимн Попухово", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	ant_hdr.add_child(ant_title)

	_anthem_info_lbl = PopuhovoTheme.make_label("Пока не записан", 11, Color("#e8dcc4"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_anthem_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ant_hdr.add_child(_anthem_info_lbl)

	_anthem_ribbon = AnthemRibbonPreview.new()
	_anthem_ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	anthem_vb.add_child(_anthem_ribbon)

	var ant_btns := HBoxContainer.new()
	ant_btns.add_theme_constant_override("separation", 6)
	anthem_vb.add_child(ant_btns)

	_rec_btn = _make_compact_btn("● Записать гимн", Vector2(168, 34), 12)
	_rec_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rec_btn.pressed.connect(_toggle_recording)
	ant_btns.add_child(_rec_btn)

	_play_anthem_btn = _make_compact_btn("▶ Сыграть мой гимн", Vector2(168, 34), 12)
	_play_anthem_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_play_anthem_btn.pressed.connect(_start_custom_anthem_playback)
	ant_btns.add_child(_play_anthem_btn)


func _make_compact_btn(text: String, min_size: Vector2 = Vector2(110, 34), font_size: int = 12) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.36, 0.25, 0.16, 0.72))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 10, 6, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 10, 6, true))
	var p_st := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 10, 6, true)
	p_st.content_margin_top += 1
	p_st.content_margin_bottom = maxf(6.0, p_st.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_st)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 10, 6, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_piano_key_button(note_idx: int) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(96, 60)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 6, 6, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 6, 6, true))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 6, 6, true))

	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 7)
	mc.add_theme_constant_override("margin_right", 7)
	mc.add_theme_constant_override("margin_top", 6)
	mc.add_theme_constant_override("margin_bottom", 6)
	btn.add_child(mc)

	var vb := VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	mc.add_child(vb)

	var strip := ColorRect.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.custom_minimum_size = Vector2(0, 6)
	strip.color = NOTE_COLORS[note_idx]
	vb.add_child(strip)

	var note_lbl := PopuhovoTheme.make_label(NOTE_NAMES[note_idx], 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	note_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(note_lbl)

	var hint_lbl := PopuhovoTheme.make_label(NOTE_KEY_HINTS[note_idx], 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(hint_lbl)

	btn.set_meta("key_strip", strip)
	return btn


# ==============================================================================
# INTERACTIVE CONTROLS & UI REFRESH
# ==============================================================================

func _on_stage_musician_clicked(musician_idx: int) -> void:
	_select_voice(musician_idx, true)


func _select_voice(musician_idx: int, preview_note: bool = false) -> void:
	_selected_voice_idx = clampi(musician_idx, 0, MUSICIANS.size() - 1)
	_choir_mode = false
	if _stage != null:
		_stage.selected_musician_idx = _selected_voice_idx
		_stage.choir_mode = false
	if preview_note:
		var preview_notes: Array[int] = [0, 4, 2, 5, 0]
		var m: Dictionary = MUSICIANS[_selected_voice_idx]
		_trigger_orchestra_note(preview_notes[_selected_voice_idx], str(m.get("voice_id", "royal_flute")), 0.34, false)
	_refresh_all_ui()


func _toggle_choir_mode() -> void:
	_choir_mode = not _choir_mode
	if _stage != null:
		_stage.choir_mode = _choir_mode
	if _choir_mode:
		_trigger_orchestra_note(0, "choir", 0.38, false)
	_refresh_all_ui()


func _toggle_chirp_harmony() -> void:
	_chirp_harmony = not _chirp_harmony
	_refresh_all_ui()


func _flash_key(note_idx: int) -> void:
	var idx: int = clampi(note_idx, 0, _key_flash_timers.size() - 1)
	_key_flash_timers[idx] = 0.28
	if idx < _key_btns.size() and _key_btns[idx] != null:
		var col: Color = NOTE_COLORS[idx]
		_key_btns[idx].modulate = col.lerp(Color.WHITE, 0.38)


func _step_key_flashes(delta: float) -> void:
	for i in range(_key_flash_timers.size()):
		if _key_flash_timers[i] > 0.0:
			_key_flash_timers[i] = maxf(0.0, _key_flash_timers[i] - delta)
			if i < _key_btns.size() and _key_btns[i] != null:
				if _key_flash_timers[i] <= 0.0:
					_key_btns[i].modulate = Color.WHITE
				else:
					var t: float = _key_flash_timers[i] / 0.28
					_key_btns[i].modulate = Color.WHITE.lerp(NOTE_COLORS[i].lerp(Color.WHITE, 0.35), t)


func _refresh_all_ui() -> void:
	_refresh_voice_row()
	_refresh_songbook_ui()
	_refresh_anthem_studio_ui()
	_refresh_status_pill()


func _refresh_voice_row() -> void:
	for i in range(_voice_btns.size()):
		var btn: Button = _voice_btns[i]
		if btn == null:
			continue
		var m: Dictionary = MUSICIANS[i]
		var col: Color = m.get("color", Color("#f6cf65")) as Color
		var is_sel: bool = (not _choir_mode) and (_selected_voice_idx == i)
		btn.modulate = col.lerp(Color.WHITE, 0.35) if is_sel else Color(0.90, 0.87, 0.84, 0.92)
	if _choir_btn != null:
		_choir_btn.text = "★ Весь хор: ВКЛ!" if _choir_mode else "★ Весь хор вместе!"
		_choir_btn.modulate = Color("#ffe88a") if _choir_mode else Color(0.92, 0.89, 0.85, 0.95)
	if _chirp_btn != null:
		_chirp_btn.text = "♪ Подпевка: Вкл" if _chirp_harmony else "♪ Подпевка: Выкл"
		_chirp_btn.modulate = Color("#d7f5cc") if _chirp_harmony else Color(0.86, 0.82, 0.80, 0.88)


func _refresh_songbook_ui() -> void:
	for s_d: Dictionary in _songs_list:
		var sid: String = str(s_d.get("id", ""))
		var stitle: String = str(s_d.get("title", sid))
		var sbtn: Button = _song_btns.get(sid, null) as Button
		if sbtn == null:
			continue
		var playing_this: bool = _is_playing_song and not _playing_is_custom and _playing_song_id == sid
		sbtn.text = ("■ Стоп · %s" % stitle) if playing_this else ("▶ %s" % stitle)
		sbtn.modulate = Color("#ffe88a") if playing_this else Color.WHITE


func _refresh_anthem_studio_ui() -> void:
	var saved_cnt: int = FluffSystem.orchestra_custom_anthem.size()
	if _rec_btn != null:
		if _is_recording:
			_rec_btn.text = "■ Остановить и сохранить"
			_rec_btn.modulate = Color("#ffb3a8")
		else:
			_rec_btn.text = "● Записать гимн"
			_rec_btn.modulate = Color.WHITE

	if _play_anthem_btn != null:
		var playing_mine: bool = _is_playing_song and _playing_is_custom
		_play_anthem_btn.disabled = _is_recording or (saved_cnt == 0 and not playing_mine)
		_play_anthem_btn.text = "■ Остановить гимн" if playing_mine else "▶ Сыграть мой гимн"
		_play_anthem_btn.modulate = Color("#ffe88a") if playing_mine else Color.WHITE

	if _anthem_info_lbl != null:
		if _is_recording:
			_anthem_info_lbl.text = "● Запись: %d / %d нот" % [_recorded_notes.size(), MAX_ANTHEM_NOTES]
			_anthem_info_lbl.add_theme_color_override("font_color", Color("#ff9c92"))
		elif saved_cnt > 0:
			_anthem_info_lbl.text = "✓ Сохранён: %d нот" % saved_cnt
			_anthem_info_lbl.add_theme_color_override("font_color", Color("#c6f2b6"))
		else:
			_anthem_info_lbl.text = "Пока не записан (до 64 нот)"
			_anthem_info_lbl.add_theme_color_override("font_color", Color("#d8ccb4"))

	if _anthem_ribbon != null:
		_anthem_ribbon.is_recording = _is_recording
		_anthem_ribbon.note_indices.clear()
		var src: Array = _recorded_notes if _is_recording else FluffSystem.orchestra_custom_anthem
		for entry_v in src:
			if typeof(entry_v) == TYPE_DICTIONARY:
				_anthem_ribbon.note_indices.append(clampi(int((entry_v as Dictionary).get("note", 0)), 0, 7))
		if not (_is_playing_song and _playing_is_custom):
			_anthem_ribbon.active_play_idx = -1
		_anthem_ribbon.queue_redraw()


func _refresh_status_pill() -> void:
	if _status_lbl == null:
		return
	if _is_recording:
		_status_lbl.text = "● Запись гимна: %d/%d нот" % [_recorded_notes.size(), MAX_ANTHEM_NOTES]
		_status_lbl.add_theme_color_override("font_color", Color("#ff9c92"))
	elif _is_playing_song:
		var pct: int = clampi(int(round((_play_elapsed / maxf(0.1, _play_total_dur)) * 100.0)), 0, 100)
		_status_lbl.text = "▶ %s (%d%%)" % [_playing_song_title, pct]
		_status_lbl.add_theme_color_override("font_color", Color("#ffe885"))
	else:
		var m: Dictionary = MUSICIANS[clampi(_selected_voice_idx, 0, MUSICIANS.size() - 1)]
		var voice_label: String = "Весь хор (5 голосов)" if _choir_mode else str(m.get("instrument", "Флейта"))
		var concerts: int = FluffSystem.orchestra_performances
		var tail: String = " · ★ Концертов: %d" % concerts if concerts > 0 else ""
		_status_lbl.text = "♪ %s%s" % [voice_label, tail]
		_status_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
