class_name GreenhouseGardenModal
extends Control

## Cozy Sunlit Greenhouse Garden modal for planting, watering, fertilizing with Starlight Dust,
## cross-breeding adjacent 2x2 hybrids, growing Giant Champion Pumpkins, and harvesting 4 planter beds.

const CROP_IDS: Array[String] = [
	"strawberry",
	"cloudberry",
	"blueberry",
	"frost_cranberry",
	"mint",
	"pea",
]
const FALLBACK_ICON_PATH := "res://assets/original/ui/icon_berry_pip_full.png"
const STAR_DUST_ICON_PATH := "res://assets/original/icons/treasure_star_dust.png"
const GIANT_PUMPKIN_ICON_PATH := "res://assets/original/icons/crop_giant_pumpkin.png"
const HYBRID_ICONS := {
	"ice_strawberry": "res://assets/original/icons/crop_ice_strawberry.png",
	"moon_clover": "res://assets/original/icons/crop_moon_clover.png",
	"golden_honeyberry": "res://assets/original/icons/crop_golden_honeyberry.png",
	"twilight_berry": "res://assets/original/icons/crop_twilight_berry.png",
}
const HYBRID_GUIDE_RECIPES: Array[Dictionary] = [
	{
		"id": "ice_strawberry",
		"icon": "res://assets/original/icons/crop_ice_strawberry.png",
		"text": "Клубника + Морозная клюква → Ледяная земляника",
	},
	{
		"id": "moon_clover",
		"icon": "res://assets/original/icons/crop_moon_clover.png",
		"text": "Мята + Горошек (или Ночь) → Лунный клевер",
	},
	{
		"id": "golden_honeyberry",
		"icon": "res://assets/original/icons/crop_golden_honeyberry.png",
		"text": "Морошка + Клубника → Золотая медовка",
	},
	{
		"id": "twilight_berry",
		"icon": "res://assets/original/icons/crop_twilight_berry.png",
		"text": "Черника + Мята → Сумеречная ягодка",
	},
]
const STAR_DUST_TOOLTIP := "Звёздная пыльца ускоряет рост (+55%) и гарантирует редкий гибрид! Падает в Звездопад или обменивается у Шустрика-Менялы."


class GardenBedCanvas extends Control:
	var crop_id: String = ""
	var stage: int = 0
	var watered: bool = false
	var fertilized: bool = false
	var hybrid_id: String = ""
	var is_giant: bool = false
	var progress: float = 0.0
	var clock: float = 0.0
	var bed_index: int = 0
	var hybrid_tex: Texture2D = null
	var giant_tex: Texture2D = null

	func _init() -> void:
		custom_minimum_size = Vector2(138, 136)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return

		var sx_mul: float = clampf(s.x / 156.0, 0.78, 1.0)
		var is_hybrid_ripe: bool = (stage >= 3 and not hybrid_id.is_empty())

		# Sunlit glasshouse backdrop (with subtle iridescent tint if hybrid)
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.955, 0.945, 0.99, 1.0) if is_hybrid_ripe else Color(0.97, 0.96, 0.88, 1.0))
		# Soft greenhouse glass panes + diagonal sunbeams
		draw_rect(Rect2(0.0, 0.0, s.x, s.y * 0.42), Color(0.87, 0.93, 0.98, 0.58) if is_hybrid_ripe else Color(0.89, 0.96, 0.92, 0.55))
		var beam_pts := PackedVector2Array([
			Vector2(s.x * 0.10, 0.0),
			Vector2(s.x * 0.36, 0.0),
			Vector2(s.x * 0.68, s.y * 0.78),
			Vector2(s.x * 0.42, s.y * 0.78),
		])
		draw_colored_polygon(beam_pts, Color(1.0, 0.98, 0.80, 0.38))
		var beam2_pts := PackedVector2Array([
			Vector2(s.x * 0.56, 0.0),
			Vector2(s.x * 0.76, 0.0),
			Vector2(s.x * 0.98, s.y * 0.62),
			Vector2(s.x * 0.80, s.y * 0.62),
		])
		draw_colored_polygon(beam2_pts, Color(1.0, 0.98, 0.82, 0.28))

		# Planter box geometry
		var box_x: float = 9.0
		var box_w: float = s.x - 18.0
		var rim_y: float = s.y * 0.57
		var box_h: float = s.y - rim_y - 8.0

		# Soft drop shadow under planter
		draw_rect(Rect2(box_x + 3.0, rim_y + 4.0, box_w, box_h), Color(0.28, 0.18, 0.08, 0.20))

		# Outer warm wood box
		draw_rect(Rect2(box_x, rim_y, box_w, box_h), Color("6d401e"))
		draw_rect(Rect2(box_x + 3.0, rim_y + 3.0, box_w - 6.0, box_h - 6.0), Color("a86b3a"))
		# Front plank highlight & horizontal plank seam
		draw_rect(Rect2(box_x + 3.0, rim_y + 13.0, box_w - 6.0, 3.0), Color("c6864f"))
		draw_rect(Rect2(box_x + 3.0, rim_y + box_h * 0.60, box_w - 6.0, 2.0), Color("7f4c24"))
		# Vertical plank joints & corner pegs
		draw_rect(Rect2(box_x + box_w * 0.34, rim_y + 15.0, 2.0, maxf(4.0, box_h - 18.0)), Color("875229"))
		draw_rect(Rect2(box_x + box_w * 0.67, rim_y + 15.0, 2.0, maxf(4.0, box_h - 18.0)), Color("875229"))
		for px: float in [box_x + 6.0, box_x + box_w - 9.0]:
			draw_rect(Rect2(px, rim_y + 17.0, 3.0, 3.0), Color("5b3315"))
			draw_rect(Rect2(px, rim_y + box_h - 8.0, 3.0, 3.0), Color("5b3315"))

		# Top wooden rim
		draw_rect(Rect2(box_x - 2.0, rim_y - 4.0, box_w + 4.0, 13.0), Color("6d401e"))
		draw_rect(Rect2(box_x, rim_y - 2.0, box_w, 9.0), Color("bd7d47"))

		# Soil bed inside rim
		var soil_rect := Rect2(box_x + 5.0, rim_y, box_w - 10.0, 11.0)
		var soil_base: Color = Color("433742") if fertilized else (Color("543722") if watered else Color("8a6242"))
		var soil_speck: Color = Color("64e6f5") if fertilized else (Color("6b4930") if watered else Color("a17755"))
		var soil_dark: Color = Color("2d222c") if fertilized else (Color("3b2415") if watered else Color("6c4a30"))
		draw_rect(soil_rect, soil_base)
		for i in range(7):
			var sx: float = soil_rect.position.x + 6.0 + float(i) * ((soil_rect.size.x - 12.0) / 6.0)
			var sy: float = soil_rect.position.y + (2.5 if i % 2 == 0 else 6.5)
			draw_rect(Rect2(floorf(sx), floorf(sy), 3.0, 2.0), soil_speck)

		var cx: float = s.x * 0.5
		var base_y: float = rim_y + 5.0
		var phase: float = clock * 2.4 + float(bed_index) * 1.35

		# Stage 0: raked empty soil furrows
		if crop_id.is_empty() or stage <= 0:
			for row in range(3):
				var fy: float = soil_rect.position.y + 2.0 + float(row) * 3.2
				draw_rect(Rect2(soil_rect.position.x + 6.0, fy, soil_rect.size.x - 12.0, 1.5), soil_dark)
		elif stage == 1:
			# Stage 1: tiny green sprouts emerging from soil mounds
			var sway: float = sin(phase) * 1.6
			for offset_x: float in [-24.0 * sx_mul, 0.0, 24.0 * sx_mul]:
				var mx: float = cx + offset_x
				draw_rect(Rect2(mx - 5.0, base_y - 2.0, 10.0, 4.0), soil_dark)
				draw_line(Vector2(mx, base_y), Vector2(mx + sway, base_y - 13.0), Color("3c8c30"), 2.0)
				draw_circle(Vector2(mx + sway - 3.5, base_y - 13.0), 3.6, Color("5eb848"))
				draw_circle(Vector2(mx + sway + 3.5, base_y - 14.0), 3.6, Color("7be05e"))
		elif stage == 2:
			# Stage 2: leafy flowering bush with delicate buds
			var sway: float = sin(phase * 0.85) * 1.4
			var bud_col: Color = _get_bud_color(crop_id)
			var clusters: Array[Vector2] = [
				Vector2(cx - 25.0 * sx_mul, base_y - 13.0),
				Vector2(cx + 25.0 * sx_mul, base_y - 12.0),
				Vector2(cx, base_y - 19.0),
			]
			for c: Vector2 in clusters:
				var p := Vector2(c.x + sway * 0.6, c.y)
				draw_circle(p + Vector2(0.0, 3.5), 13.5, Color("2b6e2e"))
				draw_circle(p + Vector2(-6.0, 0.0), 10.0, Color("449c42"))
				draw_circle(p + Vector2(6.0, 1.0), 10.0, Color("449c42"))
				draw_circle(p + Vector2(0.0, -4.5), 10.0, Color("6bc257"))
			var bud_offsets: Array[Vector2] = [
				Vector2(cx - 26.0 * sx_mul + sway, base_y - 22.0),
				Vector2(cx - 7.0 * sx_mul + sway, base_y - 29.0),
				Vector2(cx + 11.0 * sx_mul + sway, base_y - 25.0),
				Vector2(cx + 26.0 * sx_mul + sway, base_y - 21.0),
			]
			for bp: Vector2 in bud_offsets:
				draw_circle(bp, 3.4, bud_col)
				draw_circle(bp, 1.3, Color(1.0, 0.96, 0.62))
		else:
			# Stage 3: ripe glowing crop + floating sparkles (iridescent aura if hybrid!)
			var aura_a: float = 0.24 + 0.14 * sin(clock * 3.0 + float(bed_index))
			if is_hybrid_ripe:
				draw_circle(Vector2(cx, base_y - 24.0), 44.0, Color(0.68, 0.56, 1.0, aura_a + 0.06))
				draw_circle(Vector2(cx, base_y - 24.0), 30.0, Color(0.55, 0.94, 1.0, aura_a + 0.12))
			else:
				draw_circle(Vector2(cx, base_y - 21.0), 42.0, Color(1.0, 0.88, 0.36, aura_a))
				draw_circle(Vector2(cx, base_y - 21.0), 28.0, Color(1.0, 0.95, 0.68, aura_a + 0.08))

			var sway: float = sin(phase * 0.8) * 1.2
			_draw_ripe_bush(cx + sway, base_y, sx_mul)

			# Prominently render hybrid crop pixel sprite hovering above bush when hybrid_id is set
			if is_hybrid_ripe and hybrid_tex != null:
				var bob_y: float = sin(clock * 3.2 + float(bed_index)) * 2.5
				var h_pos := Vector2(floorf(cx - 17.0), floorf(base_y - 54.0 + bob_y))
				draw_circle(Vector2(cx, base_y - 37.0 + bob_y), 19.0, Color(1.0, 0.98, 0.84, 0.52))
				draw_texture_rect(hybrid_tex, Rect2(h_pos, Vector2(34.0, 34.0)), false)

			# Floating golden / iridescent sparkles
			for i in range(6):
				var fi: float = float(i)
				var lift: float = fmod(clock * 14.0 + fi * 9.0 + float(bed_index) * 5.0, 34.0)
				var sx: float = cx + sin(clock * 1.7 + fi * 1.9) * (22.0 + fi * 3.5) * sx_mul
				var sy: float = (base_y - 16.0) - lift
				var sp_a: float = 0.35 + 0.60 * (0.5 + 0.5 * sin(clock * 4.2 + fi * 2.1))
				var sp_col: Color = Color(0.76, 0.92, 1.0, sp_a) if (is_hybrid_ripe and i % 2 == 0) else Color(1.0, 0.92, 0.38, sp_a)
				draw_rect(Rect2(floorf(sx) - 1.0, floorf(sy) - 3.0, 2.0, 6.0), sp_col)
				draw_rect(Rect2(floorf(sx) - 3.0, floorf(sy) - 1.0, 6.0, 2.0), sp_col)

			# Giant Champion Pumpkin bonus trophy perched beside the planter!
			if is_giant and giant_tex != null:
				var g_pos := Vector2(box_x + 4.0, rim_y + 10.0)
				draw_circle(g_pos + Vector2(12.0, 12.0), 14.0, Color(1.0, 0.85, 0.28, 0.38))
				draw_texture_rect(giant_tex, Rect2(g_pos, Vector2(24.0, 24.0)), false)

		# Twinkling cyan Starlight Dust sparkles when fertilized == true
		if fertilized and stage >= 1:
			for si in range(4):
				var fs: float = float(si)
				var lift: float = fmod(clock * 11.0 + fs * 11.0 + float(bed_index) * 3.0, 28.0)
				var fx: float = cx + cos(clock * 1.6 + fs * 2.1) * 28.0 * sx_mul
				var fy: float = (base_y - 6.0) - lift
				var fa: float = 0.45 + 0.50 * (0.5 + 0.5 * sin(clock * 5.0 + fs * 1.8))
				var fc := Color(0.45, 0.95, 1.0, fa)
				draw_rect(Rect2(floorf(fx) - 1.0, floorf(fy) - 2.5, 2.0, 5.0), fc)
				draw_rect(Rect2(floorf(fx) - 2.5, floorf(fy) - 1.0, 5.0, 2.0), fc)
			# Small cyan star-dust badge top-left
			var stx: float = 16.0
			var sty: float = 16.0 + cos(clock * 3.0 + float(bed_index)) * 1.2
			draw_circle(Vector2(stx, sty), 7.5, Color(0.14, 0.58, 0.72, 0.85))
			draw_rect(Rect2(floorf(stx) - 1.0, floorf(sty) - 4.0, 2.0, 8.0), Color("baf9ff"))
			draw_rect(Rect2(floorf(stx) - 4.0, floorf(sty) - 1.0, 8.0, 2.0), Color("baf9ff"))

		# Blue water droplet indicator when watered == true
		if watered:
			var dx: float = s.x - 18.0
			var dy: float = 16.0 + sin(clock * 3.1 + float(bed_index)) * 1.4
			var drop_pts := PackedVector2Array([
				Vector2(dx, dy - 8.0),
				Vector2(dx + 6.0, dy + 1.0),
				Vector2(dx + 4.5, dy + 6.0),
				Vector2(dx, dy + 8.0),
				Vector2(dx - 4.5, dy + 6.0),
				Vector2(dx - 6.0, dy + 1.0),
			])
			draw_colored_polygon(drop_pts, Color("1d6ca8"))
			var inner_pts := PackedVector2Array([
				Vector2(dx, dy - 5.5),
				Vector2(dx + 4.2, dy + 1.0),
				Vector2(dx + 3.0, dy + 4.8),
				Vector2(dx, dy + 6.0),
				Vector2(dx - 3.0, dy + 4.8),
				Vector2(dx - 4.2, dy + 1.0),
			])
			draw_colored_polygon(inner_pts, Color("48b6ff"))
			draw_rect(Rect2(floorf(dx - 2.0), floorf(dy), 2.0, 2.5), Color(0.92, 0.98, 1.0, 0.92))

	func _get_bud_color(cid: String) -> Color:
		match cid:
			"strawberry":
				return Color(1.0, 0.86, 0.90)
			"cloudberry":
				return Color(1.0, 0.95, 0.78)
			"blueberry":
				return Color(0.84, 0.90, 1.0)
			"frost_cranberry":
				return Color(0.94, 0.88, 0.98)
			"mint":
				return Color(0.82, 1.0, 0.90)
			"pea":
				return Color(0.96, 1.0, 0.84)
		return Color(1.0, 0.96, 0.88)

	func _draw_ripe_bush(cx: float, base_y: float, sx_mul: float) -> void:
		var leaf_dark := Color("246629")
		var leaf_mid := Color("3b913f")
		var leaf_hi := Color("69c458")
		if crop_id == "frost_cranberry" or hybrid_id == "ice_strawberry":
			leaf_dark = Color("285d58")
			leaf_mid = Color("3e877e")
			leaf_hi = Color("74c4b6")
		elif crop_id == "mint" or hybrid_id == "moon_clover":
			leaf_dark = Color("1f7553")
			leaf_mid = Color("34b37d")
			leaf_hi = Color("76ebaf")
		elif hybrid_id == "twilight_berry":
			leaf_dark = Color("2f356e")
			leaf_mid = Color("4f58a6")
			leaf_hi = Color("8694e8")

		var blobs: Array[Vector2] = [
			Vector2(cx - 27.0 * sx_mul, base_y - 14.0),
			Vector2(cx + 27.0 * sx_mul, base_y - 13.0),
			Vector2(cx - 12.0 * sx_mul, base_y - 21.0),
			Vector2(cx + 12.0 * sx_mul, base_y - 20.0),
			Vector2(cx, base_y - 25.0),
		]
		for b: Vector2 in blobs:
			draw_circle(b + Vector2(0.0, 3.5), 13.5, leaf_dark)
			draw_circle(b, 11.8, leaf_mid)
			draw_circle(b + Vector2(-2.0, -3.5), 7.5, leaf_hi)

		var berry_spots: Array[Vector2] = [
			Vector2(cx - 28.0 * sx_mul, base_y - 14.0),
			Vector2(cx - 15.0 * sx_mul, base_y - 23.0),
			Vector2(cx - 3.5 * sx_mul, base_y - 14.0),
			Vector2(cx + 7.5 * sx_mul, base_y - 26.0),
			Vector2(cx + 19.0 * sx_mul, base_y - 16.0),
			Vector2(cx + 29.0 * sx_mul, base_y - 21.0),
		]
		match crop_id:
			"strawberry":
				for p: Vector2 in berry_spots:
					draw_circle(p, 4.8, Color("b81d2c"))
					draw_circle(p + Vector2(-0.5, -0.5), 3.8, Color("ef3b4a"))
					draw_rect(Rect2(floorf(p.x - 1.5), floorf(p.y - 1.5), 1.5, 1.5), Color("ffe680"))
					draw_rect(Rect2(floorf(p.x + 1.0), floorf(p.y + 0.5), 1.5, 1.5), Color("ffe680"))
			"cloudberry":
				for p: Vector2 in berry_spots:
					draw_circle(p, 4.6, Color("d47a14"))
					draw_circle(p + Vector2(-1.3, -0.9), 2.7, Color("f5aa2a"))
					draw_circle(p + Vector2(1.3, -0.9), 2.7, Color("ffd45c"))
					draw_circle(p + Vector2(0.0, 1.3), 2.7, Color("f5aa2a"))
			"blueberry":
				for p: Vector2 in berry_spots:
					draw_circle(p, 4.5, Color("26418f"))
					draw_circle(p + Vector2(-0.5, -0.5), 3.5, Color("446ee0"))
					draw_rect(Rect2(floorf(p.x - 1.5), floorf(p.y - 2.0), 2.0, 2.0), Color("a8c7ff"))
			"frost_cranberry":
				for p: Vector2 in berry_spots:
					draw_circle(p, 4.4, Color("9c1d42"))
					draw_circle(p, 3.4, Color("e03c68"))
					draw_rect(Rect2(floorf(p.x - 2.0), floorf(p.y - 2.8), 2.8, 2.0), Color("def8ff"))
			"mint":
				for p: Vector2 in berry_spots:
					draw_circle(p, 4.5, Color("4ee6a6"))
					draw_circle(p + Vector2(1.8, -1.8), 3.2, Color("a6ffd9"))
			"pea":
				for i in range(4):
					var px: float = cx + (-23.0 + float(i) * 15.5) * sx_mul
					var py: float = base_y - (22.0 if i % 2 == 0 else 16.0)
					draw_line(Vector2(px, py - 5.0), Vector2(px + 2.0, py + 6.5), Color("3c8c26"), 5.0)
					draw_line(Vector2(px, py - 4.0), Vector2(px + 1.5, py + 5.5), Color("8be655"), 3.2)
					draw_circle(Vector2(px + 0.5, py - 1.0), 1.8, Color("c4ff8f"))
					draw_circle(Vector2(px + 1.0, py + 2.5), 1.8, Color("c4ff8f"))


var _book: PanelContainer
var _selected_seed: String = "strawberry"
var _seed_btns: Dictionary = {}
var _counter_lbl: Label
var _dust_strip_lbl: Label
var _bed_views: Array[Dictionary] = []
var _last_bed_states: Array[String] = ["", "", "", ""]
var _clock: float = 0.0
var _hybrid_tex_cache: Dictionary = {}
var _giant_tex: Texture2D = null


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preload_garden_textures()
	_build_ui()
	get_viewport().size_changed.connect(_sync_book_scale)
	call_deferred("_sync_book_scale")
	EventBus.garden_requested.connect(_open_garden)
	EventBus.garden_changed.connect(_on_garden_changed)
	EventBus.item_collected.connect(_on_item_collected)


func _preload_garden_textures() -> void:
	for hid_var in HYBRID_ICONS.keys():
		var hid: String = str(hid_var)
		var p: String = str(HYBRID_ICONS.get(hid, ""))
		if ResourceLoader.exists(p):
			_hybrid_tex_cache[hid] = load(p) as Texture2D
	if ResourceLoader.exists(GIANT_PUMPKIN_ICON_PATH):
		_giant_tex = load(GIANT_PUMPKIN_ICON_PATH) as Texture2D


func _get_hybrid_texture(hybrid_id: String) -> Texture2D:
	if _hybrid_tex_cache.has(hybrid_id):
		return _hybrid_tex_cache[hybrid_id] as Texture2D
	var hdef: Dictionary = DataRegistry.get_item(hybrid_id)
	var ipath: String = str(hdef.get("icon", HYBRID_ICONS.get(hybrid_id, "")))
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		var tex: Texture2D = load(ipath) as Texture2D
		_hybrid_tex_cache[hybrid_id] = tex
		return tex
	return null


func _on_garden_changed() -> void:
	if visible:
		_refresh_beds(false)


func _on_item_collected(_item_id: String, _amount: int) -> void:
	if visible:
		_refresh_beds(false)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = Vector2(1012, 668)
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"🌿 Волшебная оранжерея · Грядки попушочка",
		21,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_counter_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_counter_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_counter_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(118, 38), 24)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_garden)
	hdr.add_child(close_btn)

	# Top Seed Selector Row (6 cozy pill buttons with crisp NEAREST pixel icons + LINEAR labels)
	var seed_row := HBoxContainer.new()
	seed_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(seed_row)

	_seed_btns.clear()
	for cid in CROP_IDS:
		var item_cfg: Dictionary = DataRegistry.get_item(cid)
		var crop_name: String = DataRegistry.loc(str(item_cfg.get("name_key", cid)))
		var icon_path: String = str(item_cfg.get("icon", ""))
		if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
			icon_path = FALLBACK_ICON_PATH

		var pbtn := Button.new()
		pbtn.text = ""
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0, 38)
		pbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		pbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pbtn.focus_mode = Control.FOCUS_NONE
		var captured_cid: String = cid
		pbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_select_seed(captured_cid)
		)
		seed_row.add_child(pbtn)

		var p_mc := MarginContainer.new()
		p_mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		p_mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_mc.add_theme_constant_override("margin_left", 8)
		p_mc.add_theme_constant_override("margin_right", 8)
		p_mc.add_theme_constant_override("margin_top", 4)
		p_mc.add_theme_constant_override("margin_bottom", 4)
		pbtn.add_child(p_mc)

		var p_row := HBoxContainer.new()
		p_row.alignment = BoxContainer.ALIGNMENT_CENTER
		p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_theme_constant_override("separation", 6)
		p_mc.add_child(p_row)

		var p_ico := TextureRect.new()
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.custom_minimum_size = Vector2(20, 20)
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists(icon_path):
			p_ico.texture = load(icon_path) as Texture2D
		p_row.add_child(p_ico)

		var p_lbl := PopuhovoTheme.make_label(crop_name, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(p_lbl)

		_seed_btns[cid] = pbtn

	# Adjacency Clarity & Starlight Dust Strip
	var adj_row := HBoxContainer.new()
	adj_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adj_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(adj_row)

	var adj_lbl := PopuhovoTheme.make_label(
		"🌱 Соседние грядки (по горизонтали и вертикали) скрещиваются!",
		13,
		Color("4e3c24"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	adj_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adj_row.add_child(adj_lbl)

	var dust_box := HBoxContainer.new()
	dust_box.add_theme_constant_override("separation", 5)
	adj_row.add_child(dust_box)

	var dust_ico := TextureRect.new()
	dust_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dust_ico.custom_minimum_size = Vector2(18, 18)
	dust_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dust_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(STAR_DUST_ICON_PATH):
		dust_ico.texture = load(STAR_DUST_ICON_PATH) as Texture2D
	dust_box.add_child(dust_ico)

	_dust_strip_lbl = PopuhovoTheme.make_label(
		"Звёздная пыльца: ×0 · Звездопад / Шустрик-Меняла",
		12,
		Color("1f6a82"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_dust_strip_lbl.tooltip_text = STAR_DUST_TOOLTIP
	dust_box.add_child(_dust_strip_lbl)

	# 2x2 Grid of 4 Sunlit Garden Bed Cards (0-1 top row, 2-3 bottom row)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	root_vbox.add_child(grid)

	_bed_views.clear()
	for idx in range(4):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var canvas_frame := PanelContainer.new()
		canvas_frame.custom_minimum_size = Vector2(142, 140)
		canvas_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var cf_sb := StyleBoxFlat.new()
		cf_sb.bg_color = Color(0.97, 0.96, 0.88, 1.0)
		cf_sb.border_color = Color("cfa968")
		cf_sb.set_border_width_all(2)
		cf_sb.set_corner_radius_all(8)
		cf_sb.content_margin_left = 2
		cf_sb.content_margin_right = 2
		cf_sb.content_margin_top = 2
		cf_sb.content_margin_bottom = 2
		canvas_frame.add_theme_stylebox_override("panel", cf_sb)
		hbox.add_child(canvas_frame)

		var canvas := GardenBedCanvas.new()
		canvas.bed_index = idx
		canvas.giant_tex = _giant_tex
		canvas_frame.add_child(canvas)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 4)
		hbox.add_child(info_col)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 6)
		info_col.add_child(top_row)

		var hybrid_ico := TextureRect.new()
		hybrid_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hybrid_ico.custom_minimum_size = Vector2(22, 22)
		hybrid_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hybrid_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hybrid_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hybrid_ico.visible = false
		top_row.add_child(hybrid_ico)

		var crop_lbl := PopuhovoTheme.make_label("Пустая грядка", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		crop_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crop_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top_row.add_child(crop_lbl)

		var bed_tag := PopuhovoTheme.make_label("Грядка %d" % (idx + 1), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		top_row.add_child(bed_tag)

		# Sandbox Mutation / Fertilizer Badge Strip (✨ ГИБРИД!, 🏆 +Чемпионская тыква!, ✦ Удобрено пыльцой)
		var badge_row := HFlowContainer.new()
		badge_row.add_theme_constant_override("h_separation", 5)
		badge_row.add_theme_constant_override("v_separation", 3)
		badge_row.visible = false
		info_col.add_child(badge_row)

		var hybrid_pill := _make_badge_pill("✨ ГИБРИД!", Color(0.93, 0.88, 1.0, 1.0), Color("8e56d6"), Color("4a1f8c"))
		hybrid_pill.visible = false
		badge_row.add_child(hybrid_pill)

		var giant_pill := _make_badge_pill("🏆 +Чемпионская тыква!", Color(1.0, 0.93, 0.68, 1.0), Color("cf8a18"), Color("784106"))
		giant_pill.visible = false
		badge_row.add_child(giant_pill)

		var fert_pill := _make_badge_pill("✦ Удобрено пыльцой", Color(0.84, 0.97, 0.99, 1.0), Color("2aa2bd"), Color("115d73"))
		fert_pill.visible = false
		badge_row.add_child(fert_pill)

		var status_lbl := PopuhovoTheme.make_label("Пустая грядка", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(status_lbl)

		var hint_lbl := PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED)
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(hint_lbl)

		var pbar := ProgressBar.new()
		pbar.custom_minimum_size = Vector2(0, 14)
		pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbar.max_value = 100.0
		pbar.show_percentage = false
		pbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bar_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
		pbar.add_theme_stylebox_override("background", bar_styles["bg"] as StyleBox)
		pbar.add_theme_stylebox_override("fill", bar_styles["fill"] as StyleBox)
		info_col.add_child(pbar)

		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_child(sp)

		var btn_row := HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 6)
		info_col.add_child(btn_row)

		var captured_idx: int = idx

		var plant_btn := _make_compact_action_btn("🌱 Посадить", 13, Vector2(140, 36))
		plant_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plant_btn.pressed.connect(func() -> void:
			if FluffSystem.plant_garden_crop(captured_idx, _selected_seed):
				_refresh_all()
		)
		btn_row.add_child(plant_btn)

		var water_btn := _make_compact_action_btn("💧 Полить", 13, Vector2(114, 36))
		water_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		water_btn.pressed.connect(func() -> void:
			var plots: Array[Dictionary] = FluffSystem.garden_plots
			var is_watered: bool = captured_idx < plots.size() and bool(plots[captured_idx].get("watered", false))
			if not is_watered and FluffSystem.water_garden_plot(captured_idx):
				_refresh_all()
		)
		btn_row.add_child(water_btn)

		var fert_btn := _make_fertilize_btn("✦ Пыльца (×0)", Vector2(124, 36))
		fert_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fert_btn.tooltip_text = STAR_DUST_TOOLTIP
		fert_btn.pressed.connect(func() -> void:
			if FluffSystem.fertilize_garden_plot(captured_idx):
				var plots: Array[Dictionary] = FluffSystem.garden_plots
				var st_now: int = int(plots[captured_idx].get("stage", 1)) if captured_idx < plots.size() else 1
				if st_now >= 3:
					AudioSystem.play_celebrate_chord()
				else:
					AudioSystem.play_berry_pick()
				_refresh_all()
		)
		btn_row.add_child(fert_btn)

		var harvest_btn := _make_compact_action_btn("★ Собрать урожай", 13, Vector2(168, 36))
		harvest_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		harvest_btn.pressed.connect(func() -> void:
			var res: Dictionary = FluffSystem.harvest_garden_plot(captured_idx)
			if bool(res.get("ok", false)):
				AudioSystem.play_celebrate_chord()
				_refresh_all()
		)
		btn_row.add_child(harvest_btn)

		_bed_views.append({
			"card": card,
			"canvas": canvas,
			"hybrid_ico": hybrid_ico,
			"crop_lbl": crop_lbl,
			"badge_row": badge_row,
			"hybrid_pill": hybrid_pill,
			"giant_pill": giant_pill,
			"fert_pill": fert_pill,
			"status_lbl": status_lbl,
			"hint_lbl": hint_lbl,
			"pbar": pbar,
			"plant_btn": plant_btn,
			"water_btn": water_btn,
			"fert_btn": fert_btn,
			"harvest_btn": harvest_btn,
		})

	# Compact Bottom Hybrid Guide Strip (2x2 mini-grid with crisp pixel icons)
	var guide_panel := PanelContainer.new()
	guide_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gp_sb := StyleBoxFlat.new()
	gp_sb.bg_color = Color(0.955, 0.925, 0.855, 0.96)
	gp_sb.border_color = Color("bfa06e")
	gp_sb.set_border_width_all(2)
	gp_sb.set_corner_radius_all(9)
	gp_sb.content_margin_left = 12
	gp_sb.content_margin_right = 12
	gp_sb.content_margin_top = 6
	gp_sb.content_margin_bottom = 6
	guide_panel.add_theme_stylebox_override("panel", gp_sb)
	root_vbox.add_child(guide_panel)

	var guide_vbox := VBoxContainer.new()
	guide_vbox.add_theme_constant_override("separation", 4)
	guide_panel.add_child(guide_vbox)

	var guide_hdr := PopuhovoTheme.make_label(
		"✨ Памятка гибридов · сажай пары рядом (слева/справа или сверху/снизу)",
		12,
		Color("6c4412"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	guide_vbox.add_child(guide_hdr)

	var guide_grid := GridContainer.new()
	guide_grid.columns = 2
	guide_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_grid.add_theme_constant_override("h_separation", 18)
	guide_grid.add_theme_constant_override("v_separation", 4)
	guide_vbox.add_child(guide_grid)

	for rspec: Dictionary in HYBRID_GUIDE_RECIPES:
		var item_row := HBoxContainer.new()
		item_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_theme_constant_override("separation", 6)
		guide_grid.add_child(item_row)

		var g_ico := TextureRect.new()
		g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g_ico.custom_minimum_size = Vector2(20, 20)
		g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		g_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var g_path: String = str(rspec.get("icon", ""))
		if ResourceLoader.exists(g_path):
			g_ico.texture = load(g_path) as Texture2D
		item_row.add_child(g_ico)

		var g_lbl := PopuhovoTheme.make_label(
			str(rspec.get("text", "")),
			12,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		g_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_child(g_lbl)

	_refresh_all()


func _sync_book_scale() -> void:
	if _book == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var base := Vector2(1012.0, 668.0)
	var sc: float = clampf(minf((vp.x - 24.0) / base.x, (vp.y - 24.0) / base.y), 0.55, 1.0)
	_book.pivot_offset = _book.size * 0.5
	_book.scale = Vector2(sc, sc)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_garden()


func _open_garden() -> void:
	visible = true
	AudioSystem.play_page_turn()
	_refresh_all()
	_sync_book_scale()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_garden() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _select_seed(cid: String) -> void:
	_selected_seed = cid
	_refresh_seed_pills()


func _refresh_all() -> void:
	_refresh_seed_pills()
	_refresh_beds(false)


func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", sb)
	var lbl := PopuhovoTheme.make_label(text, 11, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pill.add_child(lbl)
	return pill


func _make_compact_action_btn(label_text: String, font_size: int, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.35, 0.25, 0.16, 0.80))
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 12, 7, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 12, 7, true))
	var press_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 12, 7, true)
	press_sb.content_margin_top += 1
	press_sb.content_margin_bottom = maxf(4.0, press_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 12, 7, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_fertilize_btn(label_text: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color("0c485c"))
	btn.add_theme_color_override("font_hover_color", Color("073040"))
	btn.add_theme_color_override("font_pressed_color", Color("0c485c"))
	btn.add_theme_color_override("font_disabled_color", Color(0.38, 0.34, 0.30, 0.72))

	var norm := StyleBoxFlat.new()
	norm.bg_color = Color(0.80, 0.96, 0.99, 1.0)
	norm.border_color = Color("2898b5")
	norm.set_border_width_all(2)
	norm.set_corner_radius_all(8)
	norm.content_margin_left = 8
	norm.content_margin_right = 8
	norm.content_margin_top = 5
	norm.content_margin_bottom = 5

	var hov := StyleBoxFlat.new()
	hov.bg_color = Color(0.87, 0.98, 1.0, 1.0)
	hov.border_color = Color("1f7f9a")
	hov.set_border_width_all(2)
	hov.set_corner_radius_all(8)
	hov.content_margin_left = 8
	hov.content_margin_right = 8
	hov.content_margin_top = 5
	hov.content_margin_bottom = 5

	var prs := StyleBoxFlat.new()
	prs.bg_color = Color(0.70, 0.91, 0.96, 1.0)
	prs.border_color = Color("1a6c85")
	prs.set_border_width_all(2)
	prs.set_corner_radius_all(8)
	prs.content_margin_left = 8
	prs.content_margin_right = 8
	prs.content_margin_top = 6
	prs.content_margin_bottom = 4

	var dis := StyleBoxFlat.new()
	dis.bg_color = Color(0.90, 0.88, 0.82, 0.85)
	dis.border_color = Color("bdb098")
	dis.set_border_width_all(2)
	dis.set_corner_radius_all(8)
	dis.content_margin_left = 8
	dis.content_margin_right = 8
	dis.content_margin_top = 5
	dis.content_margin_bottom = 5

	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", prs)
	btn.add_theme_stylebox_override("disabled", dis)
	return btn


func _make_seed_pill_style(selected: bool, hover: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if selected:
		sb.bg_color = Color(1.0, 0.94, 0.72, 1.0)
		sb.border_color = Color("c88a22")
		sb.set_border_width_all(2)
	elif hover:
		sb.bg_color = Color(0.99, 0.96, 0.86, 1.0)
		sb.border_color = Color("b69968")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.96, 0.93, 0.85, 0.96)
		sb.border_color = Color("cbb692")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(18)
	return sb


func _refresh_seed_pills() -> void:
	for cid in CROP_IDS:
		var btn: Button = _seed_btns.get(cid, null) as Button
		if btn == null:
			continue
		var selected: bool = (cid == _selected_seed)
		btn.add_theme_stylebox_override("normal", _make_seed_pill_style(selected, false))
		btn.add_theme_stylebox_override("hover", _make_seed_pill_style(selected, true))
		btn.add_theme_stylebox_override("pressed", _make_seed_pill_style(true, false))
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(0.94, 0.91, 0.86, 0.95)


func _make_bed_card_style(stage: int, watered: bool, has_hybrid: bool, fertilized: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if stage >= 3 and has_hybrid:
		sb.bg_color = Color(0.965, 0.945, 1.0, 1.0)
		sb.border_color = Color("945ad9")
		sb.set_border_width_all(3)
	elif stage >= 3:
		sb.bg_color = Color(1.0, 0.965, 0.855, 1.0)
		sb.border_color = Color("d89a2c")
		sb.set_border_width_all(3)
	elif stage >= 1 and fertilized:
		sb.bg_color = Color(0.925, 0.975, 0.985, 1.0)
		sb.border_color = Color("369db8")
		sb.set_border_width_all(2)
	elif stage >= 1 and watered:
		sb.bg_color = Color(0.955, 0.980, 0.935, 1.0)
		sb.border_color = Color("6b9c6e")
		sb.set_border_width_all(2)
	elif stage >= 1:
		sb.bg_color = Color(0.985, 0.960, 0.900, 1.0)
		sb.border_color = Color("b59068")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.965, 0.940, 0.885, 0.96)
		sb.border_color = Color("c8b28e")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _refresh_beds(from_process: bool) -> void:
	var plots: Array[Dictionary] = FluffSystem.garden_plots
	var dust_count: int = FluffSystem.get_item_count("star_dust")
	var planted_count: int = 0
	var ready_count: int = 0

	if _dust_strip_lbl != null:
		_dust_strip_lbl.text = "Звёздная пыльца: ×%d · Звездопад / Шустрик-Меняла" % dust_count

	for idx in range(4):
		if idx >= _bed_views.size():
			break
		var view: Dictionary = _bed_views[idx]
		var p: Dictionary = plots[idx] if idx < plots.size() else {
			"crop": "",
			"stage": 0,
			"watered": false,
			"progress": 0.0,
			"hybrid_id": "",
			"is_giant": false,
			"fertilized": false,
		}
		var crop: String = str(p.get("crop", ""))
		var stage: int = 0 if crop.is_empty() else int(p.get("stage", 1))
		var watered: bool = bool(p.get("watered", false))
		var fertilized: bool = bool(p.get("fertilized", false))
		var hybrid_id: String = str(p.get("hybrid_id", ""))
		var is_giant: bool = bool(p.get("is_giant", false))
		var prog: float = clampf(float(p.get("progress", 0.0)), 0.0, 1.0)

		if not crop.is_empty():
			planted_count += 1
			if stage >= 3:
				ready_count += 1

		var canvas: GardenBedCanvas = view["canvas"] as GardenBedCanvas
		canvas.crop_id = crop
		canvas.stage = stage
		canvas.watered = watered
		canvas.fertilized = fertilized
		canvas.hybrid_id = hybrid_id
		canvas.is_giant = is_giant
		canvas.hybrid_tex = _get_hybrid_texture(hybrid_id) if not hybrid_id.is_empty() else null
		canvas.giant_tex = _giant_tex
		canvas.progress = prog
		canvas.clock = _clock
		canvas.queue_redraw()

		var hybrid_ico: TextureRect = view["hybrid_ico"] as TextureRect
		var crop_lbl: Label = view["crop_lbl"] as Label
		var badge_row: HFlowContainer = view["badge_row"] as HFlowContainer
		var hybrid_pill: PanelContainer = view["hybrid_pill"] as PanelContainer
		var giant_pill: PanelContainer = view["giant_pill"] as PanelContainer
		var fert_pill: PanelContainer = view["fert_pill"] as PanelContainer
		var status_lbl: Label = view["status_lbl"] as Label
		var hint_lbl: Label = view["hint_lbl"] as Label
		var pbar: ProgressBar = view["pbar"] as ProgressBar
		var plant_btn: Button = view["plant_btn"] as Button
		var water_btn: Button = view["water_btn"] as Button
		var fert_btn: Button = view["fert_btn"] as Button
		var harvest_btn: Button = view["harvest_btn"] as Button
		var card: PanelContainer = view["card"] as PanelContainer

		var base_cfg: Dictionary = DataRegistry.get_item(crop) if not crop.is_empty() else {}
		var base_name: String = DataRegistry.loc(str(base_cfg.get("name_key", crop))) if not crop.is_empty() else ""
		var has_hybrid: bool = not hybrid_id.is_empty()
		var hybrid_name: String = ""
		if has_hybrid:
			var hdef: Dictionary = DataRegistry.get_item(hybrid_id)
			hybrid_name = DataRegistry.loc(str(hdef.get("name_key", hybrid_id)))

		var pct: int = int(round(prog * 100.0))
		if crop.is_empty() or stage <= 0:
			crop_lbl.text = "Пустая грядка"
			status_lbl.text = "Пустая грядка"
			pbar.visible = false
		elif stage == 1:
			crop_lbl.text = base_name
			status_lbl.text = "Росток · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		elif stage == 2:
			crop_lbl.text = base_name
			status_lbl.text = "Бутоны · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		else:
			crop_lbl.text = hybrid_name if has_hybrid else base_name
			status_lbl.text = "✨ Редкий гибрид созрел!" if has_hybrid else "★ Созрело! Можно собирать"
			pbar.visible = true
			pbar.value = 100.0

		var state_sig: String = "%s|%d|%s|%s|%s|%s|%d" % [
			crop, stage, str(watered), hybrid_id, str(is_giant), str(fertilized), dust_count,
		]
		if not from_process or _last_bed_states[idx] != state_sig:
			_last_bed_states[idx] = state_sig
			card.add_theme_stylebox_override("panel", _make_bed_card_style(stage, watered, has_hybrid, fertilized))

			# Hybrid pixel icon next to title
			if has_hybrid and stage >= 1:
				var htex: Texture2D = _get_hybrid_texture(hybrid_id)
				hybrid_ico.texture = htex
				hybrid_ico.visible = htex != null
			else:
				hybrid_ico.visible = false

			# Sparkling mutation & fertilizer badges
			var show_h: bool = has_hybrid and stage >= 1
			var show_g: bool = is_giant and stage >= 1
			var show_f: bool = fertilized and stage >= 1
			hybrid_pill.visible = show_h
			giant_pill.visible = show_g
			fert_pill.visible = show_f
			badge_row.visible = show_h or show_g or show_f

			if stage <= 0:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				status_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				hint_lbl.text = "Выбери культуру сверху и посади"
				hint_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				plant_btn.visible = true
				water_btn.visible = false
				fert_btn.visible = false
				harvest_btn.visible = false
			elif stage < 3:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("1b6d85") if fertilized else Color("367339"))
				if fertilized:
					hint_lbl.text = "✦ Удобрено пыльцой · ускоренный рост и шанс гибрида 100%!"
					hint_lbl.add_theme_color_override("font_color", Color("16657c"))
					water_btn.text = "💧 Полито"
					water_btn.disabled = true
				elif watered:
					hint_lbl.text = "💧 Полито · растёт быстрее (+3 шт.)"
					hint_lbl.add_theme_color_override("font_color", Color("2c6e8f"))
					water_btn.text = "💧 Полито"
					water_btn.disabled = true
				else:
					hint_lbl.text = "☀ Полей или посыпь пыльцой для ускорения и гибридов"
					hint_lbl.add_theme_color_override("font_color", Color("8a5a2b"))
					water_btn.text = "💧 Полить"
					water_btn.disabled = false

				fert_btn.text = "✦ Пыльца (×%d)" % dust_count
				fert_btn.disabled = dust_count <= 0
				fert_btn.tooltip_text = STAR_DUST_TOOLTIP

				var fl_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
				pbar.add_theme_stylebox_override("fill", fl_styles["fill"] as StyleBox)
				plant_btn.visible = false
				water_btn.visible = true
				fert_btn.visible = not fertilized
				harvest_btn.visible = false
			else:
				crop_lbl.add_theme_color_override("font_color", Color("50228a") if has_hybrid else PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("7a35c4") if has_hybrid else Color("b56d14"))
				if has_hybrid:
					var h_qty: int = 2 if watered else 1
					hint_lbl.text = "Урожай: %d× %s + 1× %s" % [h_qty, hybrid_name, base_name]
					hint_lbl.add_theme_color_override("font_color", Color("4d2a7d"))
					harvest_btn.text = "✨ Собрать гибрид"
				else:
					hint_lbl.text = "Урожай: %d шт." % (3 if watered else 2)
					hint_lbl.add_theme_color_override("font_color", Color("2c6a38"))
					harvest_btn.text = "★ Собрать урожай"
				var cr_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
				pbar.add_theme_stylebox_override("fill", cr_styles["fill"] as StyleBox)
				plant_btn.visible = false
				water_btn.visible = false
				fert_btn.visible = false
				harvest_btn.visible = true

	if _counter_lbl != null:
		_counter_lbl.text = "Созрело: %d/4 · Посажено: %d/4" % [ready_count, planted_count]


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_refresh_beds(true)
