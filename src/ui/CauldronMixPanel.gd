class_name CauldronMixPanel
extends Control

## Cozy freeform Cauldron Experiment panel designed to embed cleanly inside JournalModal Tab 1.
## Toss 2-3 owned berries, herbs, forage, or dishes into the bubbling cauldron to discover
## signature experimental treats or craft exact official recipes.

signal brewed(result: Dictionary)

const MAX_SLOTS := 3
const FALLBACK_ICON_PATH := "res://assets/original/ui/icon_berry_pip_full.png"
const EXPERIMENTAL_DISHES: Array[Dictionary] = [
	{
		"id": "fizzy_lemonade",
		"short": "Лимонад",
		"hint": "Подсказка: сладкие ягоды + прохладный дар (клюква, кокос, пыльца) или мята",
	},
	{
		"id": "dreamy_cupcake",
		"short": "Мятный кекс",
		"hint": "Подсказка: мята или лунный клевер + черника, горошек или морошка",
	},
	{
		"id": "fire_cookie",
		"short": "Пряник",
		"hint": "Подсказка: тёплый орешек, шишка или шиповник + сладкая ягода или пыльца",
	},
	{
		"id": "prickly_porridge",
		"short": "Колючая каша",
		"hint": "Подсказка: добавь колючку, крыжовник, пушицу, кокос или дождевик",
	},
]

const BERRY_TINT_IDS: Array[String] = [
	"strawberry", "raspberry", "currant", "blueberry", "cranberry",
	"lingonberry", "cloudberry", "twilight_berry", "southern_peach",
	"berry_jam", "berry_pie", "strawberry_cake", "otsi_berry_pie", "berry_pancakes",
]
const MINT_TINT_IDS: Array[String] = [
	"mint", "moon_clover", "clover", "pea", "gooseberry", "meadow_tea",
	"dreamy_cupcake", "tummy_broth",
]
const WARM_TINT_IDS: Array[String] = [
	"hazelnut", "cedar_cone", "rosehip", "golden_honeyberry", "fire_cookie",
	"warm_bun", "nut_berry_mix", "giant_prize_pumpkin",
]
const STARLIGHT_TINT_IDS: Array[String] = [
	"star_dust", "ice_crystal", "frost_cranberry", "ice_strawberry",
	"sweet_coconut_water", "glow_rain_shroom", "aurora_tea", "frost_cookie",
	"snow_icecream", "fizzy_lemonade",
]
const PRICKLY_TINT_IDS: Array[String] = [
	"thorn_bud", "bog_cotton", "bog_mushroom", "coconut_trepuhokos",
	"moss_bundle", "prickly_porridge",
]


class CauldronStageCanvas extends Control:
	var broth_color: Color = Color("6bb5ad")
	var broth_highlight: Color = Color("b7ece4")
	var item_count: int = 0
	var has_starlight: bool = false
	var clock: float = 0.0
	var flash: float = 0.0
	var slot_icons: Array[Texture2D] = []

	func _init() -> void:
		custom_minimum_size = Vector2(220, 114)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return

		var cx: float = floorf(s.x * 0.5)
		var floor_y: float = s.y - 12.0

		# Warm cozy apothecary stone hearth alcove
		draw_rect(Rect2(Vector2.ZERO, s), Color("362317"))
		draw_rect(Rect2(4.0, 4.0, s.x - 8.0, s.y - 8.0), Color("4a3120"))
		# Recessed hearth arch behind cauldron
		var arch_w: float = minf(s.x * 0.56, 210.0)
		var arch_x: float = floorf(cx - arch_w * 0.5)
		draw_rect(Rect2(arch_x, 10.0, arch_w, floor_y - 8.0), Color("281810"))
		draw_rect(Rect2(arch_x + 4.0, 14.0, arch_w - 8.0, floor_y - 14.0), Color("331f14"))
		# Subtle brick course seams on alcove walls
		for row in range(4):
			var by: float = 18.0 + float(row) * 22.0
			if by < floor_y - 8.0:
				draw_rect(Rect2(8.0, by, arch_x - 14.0, 2.0), Color("3c2618"))
				draw_rect(Rect2(arch_x + arch_w + 6.0, by, s.x - (arch_x + arch_w + 14.0), 2.0), Color("3c2618"))

		# Apothecary wooden side shelves with tiny cozy jars
		var left_w: float = arch_x - 14.0
		if left_w >= 46.0:
			var shelf_y: float = 44.0
			draw_rect(Rect2(10.0, shelf_y, left_w, 5.0), Color("7d4c26"))
			draw_rect(Rect2(10.0, shelf_y, left_w, 2.0), Color("a96c3b"))
			# Tiny potion bottles on left shelf
			draw_rect(Rect2(16.0, shelf_y - 14.0, 9.0, 14.0), Color("e05b84"))
			draw_rect(Rect2(18.0, shelf_y - 17.0, 5.0, 3.0), Color("d4a46a"))
			draw_rect(Rect2(18.0, shelf_y - 11.0, 2.0, 6.0), Color(1.0, 0.90, 0.94, 0.7))
			draw_rect(Rect2(30.0, shelf_y - 11.0, 10.0, 11.0), Color("48c982"))
			draw_rect(Rect2(32.0, shelf_y - 14.0, 6.0, 3.0), Color("d4a46a"))
			if left_w >= 64.0:
				draw_rect(Rect2(45.0, shelf_y - 16.0, 8.0, 16.0), Color("58d6ea"))
				draw_rect(Rect2(47.0, shelf_y - 19.0, 4.0, 3.0), Color("d4a46a"))

			var right_x: float = arch_x + arch_w + 4.0
			var right_w: float = s.x - right_x - 10.0
			draw_rect(Rect2(right_x, shelf_y, right_w, 5.0), Color("7d4c26"))
			draw_rect(Rect2(right_x, shelf_y, right_w, 2.0), Color("a96c3b"))
			draw_rect(Rect2(right_x + 8.0, shelf_y - 13.0, 10.0, 13.0), Color("f2a538"))
			draw_rect(Rect2(right_x + 10.0, shelf_y - 16.0, 6.0, 3.0), Color("d4a46a"))
			draw_rect(Rect2(right_x + 24.0, shelf_y - 15.0, 9.0, 15.0), Color("a874e6"))
			draw_rect(Rect2(right_x + 26.0, shelf_y - 18.0, 5.0, 3.0), Color("d4a46a"))
			if right_w >= 58.0:
				# Cozy herb bundle hanging below right shelf
				draw_rect(Rect2(right_x + 42.0, shelf_y + 5.0, 4.0, 12.0), Color("4f9c46"))
				draw_rect(Rect2(right_x + 39.0, shelf_y + 11.0, 10.0, 9.0), Color("6ac45b"))

		# Hearth floor stone slab
		draw_rect(Rect2(4.0, floor_y, s.x - 8.0, s.y - floor_y - 4.0), Color("5e4434"))
		draw_rect(Rect2(4.0, floor_y, s.x - 8.0, 2.0), Color("7e5f4b"))

		# Warm hearth firelight glow beneath cauldron
		var fire_pulse: float = 0.85 + 0.15 * sin(clock * 7.2)
		var glow_r: float = 54.0 + 5.0 * sin(clock * 4.5)
		draw_circle(Vector2(cx, floor_y - 12.0), glow_r, Color(1.0, 0.56, 0.18, 0.18 * fire_pulse))
		draw_circle(Vector2(cx, floor_y - 8.0), 34.0, Color(1.0, 0.72, 0.24, 0.22 * fire_pulse))

		# Broth ambient glow rising above the pot
		var broth_glow_a: float = (0.14 if item_count == 0 else (0.24 if item_count == 1 else 0.36)) + 0.06 * sin(clock * 3.8)
		draw_circle(Vector2(cx, floor_y - 54.0), 48.0, Color(broth_color.r, broth_color.g, broth_color.b, broth_glow_a))

		# Hearth firewood & animated cozy flames
		draw_rect(Rect2(cx - 26.0, floor_y - 5.0, 52.0, 6.0), Color("5c3218"))
		draw_rect(Rect2(cx - 22.0, floor_y - 4.0, 44.0, 3.0), Color("7b4523"))
		for fi in range(5):
			var fx: float = cx - 18.0 + float(fi) * 9.0
			var fh: float = 10.0 + 4.0 * sin(clock * 8.5 + float(fi) * 1.7) + (2.5 if item_count >= 2 else 0.0)
			var flame_pts := PackedVector2Array([
				Vector2(fx - 5.0, floor_y - 3.0),
				Vector2(fx, floor_y - 3.0 - fh),
				Vector2(fx + 5.0, floor_y - 3.0),
			])
			draw_colored_polygon(flame_pts, Color("e85d1a"))
			var inner_pts := PackedVector2Array([
				Vector2(fx - 2.5, floor_y - 3.0),
				Vector2(fx, floor_y - 3.0 - fh * 0.62),
				Vector2(fx + 2.5, floor_y - 3.0),
			])
			draw_colored_polygon(inner_pts, Color("ffd44a"))

		# Cast-iron cauldron legs
		var pot_y: float = floor_y - 36.0
		draw_rect(Rect2(cx - 28.0, floor_y - 14.0, 8.0, 12.0), Color("242228"))
		draw_rect(Rect2(cx + 20.0, floor_y - 14.0, 8.0, 12.0), Color("242228"))
		draw_rect(Rect2(cx - 26.0, floor_y - 14.0, 3.0, 10.0), Color("3c3944"))
		draw_rect(Rect2(cx + 22.0, floor_y - 14.0, 3.0, 10.0), Color("3c3944"))

		# Side handles
		draw_arc(Vector2(cx - 42.0, pot_y + 4.0), 9.0, PI * 0.55, PI * 1.55, 10, Color("201e24"), 4.5)
		draw_arc(Vector2(cx - 42.0, pot_y + 4.0), 9.0, PI * 0.55, PI * 1.55, 10, Color("494654"), 2.0)
		draw_arc(Vector2(cx + 42.0, pot_y + 4.0), 9.0, -PI * 0.55, PI * 0.45, 10, Color("201e24"), 4.5)
		draw_arc(Vector2(cx + 42.0, pot_y + 4.0), 9.0, -PI * 0.55, PI * 0.45, 10, Color("494654"), 2.0)

		# Cauldron belly (pixel-cozy layered cast iron)
		draw_circle(Vector2(cx, pot_y + 6.0), 34.0, Color("1d1b22"))
		draw_rect(Rect2(cx - 40.0, pot_y - 12.0, 80.0, 26.0), Color("1d1b22"))
		draw_circle(Vector2(cx, pot_y + 5.0), 31.0, Color("2f2d38"))
		draw_rect(Rect2(cx - 37.0, pot_y - 11.0, 74.0, 22.0), Color("2f2d38"))
		# Specular metal highlight on left curve + warm fire bounce at bottom
		draw_rect(Rect2(cx - 30.0, pot_y - 4.0, 6.0, 16.0), Color("535061"))
		draw_rect(Rect2(cx - 28.0, pot_y - 2.0, 3.0, 10.0), Color("79758b"))
		draw_arc(Vector2(cx, pot_y + 8.0), 27.0, PI * 0.22, PI * 0.78, 12, Color(1.0, 0.55, 0.22, 0.45), 2.5)

		# Cauldron rim
		var rim_y: float = pot_y - 18.0
		draw_rect(Rect2(cx - 44.0, rim_y, 88.0, 10.0), Color("1c1a20"))
		draw_rect(Rect2(cx - 42.0, rim_y + 2.0, 84.0, 6.0), Color("464352"))
		draw_rect(Rect2(cx - 40.0, rim_y + 2.0, 80.0, 2.0), Color("6b677a"))

		# Glowing broth surface inside rim
		var broth_rect := Rect2(cx - 36.0, rim_y - 3.0, 72.0, 9.0)
		draw_rect(broth_rect, broth_color)
		var wave_shift: float = sin(clock * 4.0) * 3.0
		draw_rect(Rect2(cx - 28.0 + wave_shift, rim_y - 1.0, 34.0, 3.0), broth_highlight)
		draw_rect(Rect2(cx + 10.0 - wave_shift * 0.7, rim_y + 1.0, 16.0, 2.0), broth_highlight)

		# Rising bubbles from broth
		var bubble_cnt: int = 4 + item_count * 2
		var speed_mul: float = 1.0 + float(item_count) * 0.35
		for bi in range(bubble_cnt):
			var fb: float = float(bi)
			var life: float = fmod(clock * (0.75 * speed_mul) + fb * 0.31, 1.0)
			var bx: float = cx + sin(fb * 2.3 + clock * 1.9) * (24.0 - life * 6.0)
			var by: float = (rim_y - 2.0) - life * (26.0 + float(item_count) * 7.0)
			var br: float = (2.2 + fmod(fb * 1.3, 2.4)) * (1.0 - life * 0.35)
			var ba: float = sin(life * PI) * 0.90
			var bcol := Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, ba)
			draw_circle(Vector2(bx, by), br, Color(broth_color.r, broth_color.g, broth_color.b, ba * 0.85))
			draw_circle(Vector2(bx - 0.6, by - 0.6), maxf(1.0, br * 0.52), bcol)

		# Soft rising steam curls
		for si in range(3):
			var fs: float = float(si)
			var sl: float = fmod(clock * 0.42 + fs * 0.33, 1.0)
			var sx: float = cx - 18.0 + fs * 18.0 + sin(clock * 2.2 + fs * 2.0) * 6.0
			var sy: float = (rim_y - 10.0) - sl * 34.0
			var sa: float = sin(sl * PI) * 0.24
			draw_circle(Vector2(sx, sy), 6.0 + sl * 5.0, Color(1.0, 0.98, 0.92, sa))

		# Floating miniature preview icons orbiting gently over the broth
		if not slot_icons.is_empty():
			var icon_cnt: int = slot_icons.size()
			for idx in range(icon_cnt):
				var tex: Texture2D = slot_icons[idx]
				if tex == null:
					continue
				var spread: float = float(idx) - float(icon_cnt - 1) * 0.5
				var ix: float = cx + spread * 26.0
				var iy: float = rim_y - 22.0 + sin(clock * 3.0 + float(idx) * 1.9) * 3.0
				draw_circle(Vector2(ix, iy), 11.0, Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, 0.22))
				draw_texture_rect(tex, Rect2(floorf(ix - 9.0), floorf(iy - 9.0), 18.0, 18.0), false)

		# Magical sparkles when 2-3 ingredients or starlight ingredient is tossed in
		if item_count >= 2 or has_starlight:
			var sp_cnt: int = 8 if has_starlight else 5
			for ki in range(sp_cnt):
				var fk: float = float(ki)
				var sp_a: float = 0.30 + 0.65 * (0.5 + 0.5 * sin(clock * 5.0 + fk * 1.7))
				var sp_x: float = cx + cos(clock * 1.3 + fk * 1.45) * (36.0 + fmod(fk * 7.0, 16.0))
				var sp_y: float = rim_y - 10.0 - fmod(clock * 12.0 + fk * 9.0, 34.0)
				var sp_c: Color = Color(0.55, 0.97, 1.0, sp_a) if has_starlight else Color(1.0, 0.92, 0.50, sp_a)
				draw_rect(Rect2(floorf(sp_x) - 1.0, floorf(sp_y) - 3.0, 2.0, 6.0), sp_c)
				draw_rect(Rect2(floorf(sp_x) - 3.0, floorf(sp_y) - 1.0, 6.0, 2.0), sp_c)

		# Celebratory sparkle flash right after brewing!
		if flash > 0.0:
			var fa: float = clampf(flash / 1.4, 0.0, 1.0)
			draw_circle(Vector2(cx, rim_y - 8.0), 68.0 * (1.25 - fa * 0.35), Color(1.0, 0.94, 0.55, fa * 0.34))
			draw_circle(Vector2(cx, rim_y - 8.0), 42.0, Color(1.0, 0.98, 0.85, fa * 0.45))
			for si in range(10):
				var ang: float = float(si) * (TAU / 10.0) + (1.0 - fa) * 1.8
				var dist: float = 16.0 + (1.0 - fa) * 58.0
				var px: float = cx + cos(ang) * dist
				var py: float = (rim_y - 10.0) + sin(ang) * dist * 0.65
				var star_c := Color(1.0, 0.95, 0.48, fa)
				draw_rect(Rect2(floorf(px) - 1.0, floorf(py) - 4.0, 2.0, 8.0), star_c)
				draw_rect(Rect2(floorf(px) - 4.0, floorf(py) - 1.0, 8.0, 2.0), star_c)


var _selected_items: Array[String] = []
var _last_result: Dictionary = {}
var _ui_built: bool = false
var _clock: float = 0.0
var _flash_timer: float = 0.0

var _discovery_counter_lbl: Label
var _cauldron_canvas: CauldronStageCanvas
var _slot_views: Array[Dictionary] = []
var _brew_btn: Button
var _clear_btn: Button
var _result_card: PanelContainer
var _result_icon: TextureRect
var _result_title_lbl: Label
var _result_effect_lbl: Label
var _discovery_badges: Array[Dictionary] = []

var _basket_status_lbl: Label
var _basket_scroll: ScrollContainer
var _basket_grid: GridContainer
var _empty_hint_panel: PanelContainer
var _empty_hint_lbl: Label


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	EventBus.item_collected.connect(_on_inventory_changed_2)
	EventBus.item_eaten.connect(_on_inventory_changed_1)
	EventBus.item_crafted.connect(_on_inventory_changed_4)
	refresh()


func _on_inventory_changed_1(_item_id: String) -> void:
	if is_visible_in_tree():
		refresh()


func _on_inventory_changed_2(_item_id: String, _amount: int) -> void:
	if is_visible_in_tree():
		refresh()


func _on_inventory_changed_4(_rid: String, _item_id: String, _amount: int, _first: bool) -> void:
	if is_visible_in_tree():
		refresh()


func _build_ui() -> void:
	if _ui_built:
		return
	_ui_built = true

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 6)
	add_child(root_vbox)

	# Top Title + Experimental Discovery Counter Strip
	var hdr_bar := PanelContainer.new()
	hdr_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hdr_sb := StyleBoxFlat.new()
	hdr_sb.bg_color = Color(0.955, 0.915, 0.825, 0.96)
	hdr_sb.border_color = Color("b68c54")
	hdr_sb.set_border_width_all(2)
	hdr_sb.set_corner_radius_all(8)
	hdr_sb.content_margin_left = 12
	hdr_sb.content_margin_right = 12
	hdr_sb.content_margin_top = 5
	hdr_sb.content_margin_bottom = 5
	hdr_bar.add_theme_stylebox_override("panel", hdr_sb)
	root_vbox.add_child(hdr_bar)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	hdr_bar.add_child(hdr_row)

	var title_lbl := PopuhovoTheme.make_label(
		"🍲 Волшебный котёл · Свободные эксперименты",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(title_lbl)

	var disc_pill := PanelContainer.new()
	var dp_sb := StyleBoxFlat.new()
	dp_sb.bg_color = Color(1.0, 0.94, 0.72, 1.0)
	dp_sb.border_color = Color("c88a22")
	dp_sb.set_border_width_all(1)
	dp_sb.set_corner_radius_all(12)
	dp_sb.content_margin_left = 10
	dp_sb.content_margin_right = 10
	dp_sb.content_margin_top = 2
	dp_sb.content_margin_bottom = 2
	disc_pill.add_theme_stylebox_override("panel", dp_sb)
	hdr_row.add_child(disc_pill)

	_discovery_counter_lbl = PopuhovoTheme.make_label(
		"Открыто новинок: 0 / 4",
		13,
		Color("6e4209"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	disc_pill.add_child(_discovery_counter_lbl)

	# Two Balanced Columns: Left = Cauldron Stage, Right = Ingredient Basket
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 10)
	root_vbox.add_child(columns)

	# ── LEFT COLUMN: Cauldron Stage ──
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(442, 0)
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.size_flags_stretch_ratio = 0.96
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.add_theme_stylebox_override("panel", _make_parchment_card_style(Color(0.972, 0.945, 0.880, 0.98), Color("b88d56")))
	columns.add_child(left_card)

	var left_vbox := VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 6)
	left_card.add_child(left_vbox)

	# Framed Custom-Drawn Steaming Cauldron Showcase
	var canvas_frame := PanelContainer.new()
	canvas_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cf_sb := StyleBoxFlat.new()
	cf_sb.bg_color = Color("362317")
	cf_sb.border_color = Color("8f6234")
	cf_sb.set_border_width_all(2)
	cf_sb.set_corner_radius_all(8)
	cf_sb.content_margin_left = 2
	cf_sb.content_margin_right = 2
	cf_sb.content_margin_top = 2
	cf_sb.content_margin_bottom = 2
	canvas_frame.add_theme_stylebox_override("panel", cf_sb)
	left_vbox.add_child(canvas_frame)

	_cauldron_canvas = CauldronStageCanvas.new()
	_cauldron_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cauldron_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_frame.add_child(_cauldron_canvas)

	# 3 Ingredient Slots ([ + ] [ + ] [ + ])
	var slots_row := HBoxContainer.new()
	slots_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slots_row.add_theme_constant_override("separation", 6)
	left_vbox.add_child(slots_row)

	_slot_views.clear()
	for slot_idx in range(MAX_SLOTS):
		var slot_btn := Button.new()
		slot_btn.text = ""
		slot_btn.custom_minimum_size = Vector2(0, 62)
		slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slot_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot_btn.focus_mode = Control.FOCUS_NONE
		var captured_idx: int = slot_idx
		slot_btn.pressed.connect(func() -> void: _on_slot_clicked(captured_idx))
		slots_row.add_child(slot_btn)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_theme_constant_override("margin_left", 5)
		mc.add_theme_constant_override("margin_right", 5)
		mc.add_theme_constant_override("margin_top", 4)
		mc.add_theme_constant_override("margin_bottom", 4)
		slot_btn.add_child(mc)

		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_theme_constant_override("separation", 2)
		mc.add_child(sv)

		var plus_lbl := PopuhovoTheme.make_label("+", 22, Color("9a7b56"), HORIZONTAL_ALIGNMENT_CENTER, true)
		plus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(plus_lbl)

		var ico_row := HBoxContainer.new()
		ico_row.alignment = BoxContainer.ALIGNMENT_CENTER
		ico_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_row.add_theme_constant_override("separation", 4)
		ico_row.visible = false
		sv.add_child(ico_row)

		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(24, 24)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_row.add_child(ico)

		var rem_tag := PopuhovoTheme.make_label("✕", 11, Color("96432a"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		rem_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_row.add_child(rem_tag)

		var name_lbl := PopuhovoTheme.make_label("Слот %d" % (slot_idx + 1), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(name_lbl)

		_slot_views.append({
			"btn": slot_btn,
			"plus_lbl": plus_lbl,
			"ico_row": ico_row,
			"ico": ico,
			"name_lbl": name_lbl,
		})

	# Action Row: Primary Golden Brew Button + Secondary Clear Button
	var act_row := HBoxContainer.new()
	act_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(act_row)

	_brew_btn = _make_golden_action_button("✨ Сварить (2–3 шт.)", Vector2(210, 38))
	_brew_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_brew_btn.pressed.connect(func() -> void: brew_current())
	act_row.add_child(_brew_btn)

	_clear_btn = _make_secondary_action_button("Очистить", Vector2(104, 38))
	_clear_btn.pressed.connect(_on_clear_pressed)
	act_row.add_child(_clear_btn)

	# Compact Result Banner
	_result_card = PanelContainer.new()
	_result_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_card.custom_minimum_size = Vector2(0, 46)
	_result_card.add_theme_stylebox_override("panel", _make_result_card_style(false, 0.0))
	left_vbox.add_child(_result_card)

	var res_hbox := HBoxContainer.new()
	res_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_hbox.add_theme_constant_override("separation", 8)
	_result_card.add_child(res_hbox)

	_result_icon = TextureRect.new()
	_result_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_result_icon.custom_minimum_size = Vector2(30, 30)
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_result_icon.visible = false
	res_hbox.add_child(_result_icon)

	var res_txt_col := VBoxContainer.new()
	res_txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_txt_col.add_theme_constant_override("separation", 1)
	res_hbox.add_child(res_txt_col)

	_result_title_lbl = PopuhovoTheme.make_label(
		"Брось 2–3 дара в котёл и свари новое угощение!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_result_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_txt_col.add_child(_result_title_lbl)

	_result_effect_lbl = PopuhovoTheme.make_label(
		"Точные рецепты тоже работают прямо в котле.",
		11,
		Color("6a5036"),
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_result_effect_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_txt_col.add_child(_result_effect_lbl)

	# Discovery Shelf: 4 Signature Experimental Dishes
	var disc_row := HBoxContainer.new()
	disc_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	disc_row.add_theme_constant_override("separation", 6)
	left_vbox.add_child(disc_row)

	_discovery_badges.clear()
	for spec: Dictionary in EXPERIMENTAL_DISHES:
		var badge := PanelContainer.new()
		badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badge.custom_minimum_size = Vector2(0, 52)
		disc_row.add_child(badge)

		var bv := VBoxContainer.new()
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 2)
		badge.add_child(bv)

		var b_ico := TextureRect.new()
		b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b_ico.custom_minimum_size = Vector2(24, 24)
		b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bv.add_child(b_ico)

		var b_lbl := PopuhovoTheme.make_label("???", 10, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bv.add_child(b_lbl)

		_discovery_badges.append({
			"id": str(spec.get("id", "")),
			"short": str(spec.get("short", "")),
			"hint": str(spec.get("hint", "")),
			"panel": badge,
			"ico": b_ico,
			"lbl": b_lbl,
		})

	# ── RIGHT COLUMN: Scrollable Ingredient Basket ──
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 1.08
	right_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_card.add_theme_stylebox_override("panel", _make_parchment_card_style(Color(0.978, 0.955, 0.896, 0.98), Color("bda074")))
	columns.add_child(right_card)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 6)
	right_card.add_child(right_vbox)

	var b_hdr := HBoxContainer.new()
	b_hdr.add_theme_constant_override("separation", 8)
	right_vbox.add_child(b_hdr)

	var b_title := PopuhovoTheme.make_label("🧺 Корзинка ингредиентов", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	b_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_hdr.add_child(b_title)

	_basket_status_lbl = PopuhovoTheme.make_label("В котле: 0/3", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	b_hdr.add_child(_basket_status_lbl)

	# Friendly centered hint (shown when basket has < 2 ingredients or all are in cauldron)
	_empty_hint_panel = PanelContainer.new()
	_empty_hint_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.visible = false
	var eh_sb := StyleBoxFlat.new()
	eh_sb.bg_color = Color(0.955, 0.922, 0.850, 0.85)
	eh_sb.border_color = Color("cbb28a")
	eh_sb.set_border_width_all(1)
	eh_sb.set_corner_radius_all(8)
	eh_sb.content_margin_left = 18
	eh_sb.content_margin_right = 18
	eh_sb.content_margin_top = 18
	eh_sb.content_margin_bottom = 18
	_empty_hint_panel.add_theme_stylebox_override("panel", eh_sb)
	right_vbox.add_child(_empty_hint_panel)

	var eh_center := CenterContainer.new()
	eh_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eh_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.add_child(eh_center)

	_empty_hint_lbl = PopuhovoTheme.make_label(
		"«Собери хотя бы 2 любых ягодки, травки или орешка в деревне, чтобы начать опыты!»",
		14,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_empty_hint_lbl.custom_minimum_size = Vector2(320, 0)
	_empty_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eh_center.add_child(_empty_hint_lbl)

	# Scrollable 3-column ingredient grid
	_basket_scroll = ScrollContainer.new()
	_basket_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basket_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_basket_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_vbox.add_child(_basket_scroll)

	_basket_grid = GridContainer.new()
	_basket_grid.columns = 3
	_basket_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basket_grid.add_theme_constant_override("h_separation", 7)
	_basket_grid.add_theme_constant_override("v_separation", 7)
	PopuhovoTheme.add_scroll_child(_basket_scroll, _basket_grid, 10)


func refresh() -> void:
	if not _ui_built:
		return
	_prune_selected_to_inventory()
	_refresh_visuals()


func select_ingredients_for_test(ids: Array[String]) -> void:
	_selected_items.clear()
	for iid in ids:
		if _selected_items.size() >= MAX_SLOTS:
			break
		if not iid.is_empty():
			_selected_items.append(iid)
	if _ui_built:
		_refresh_visuals()


func brew_current() -> Dictionary:
	var res: Dictionary = FluffSystem.brew_cauldron(_selected_items)
	if bool(res.get("ok", false)):
		AudioSystem.play_bubble_pop()
		AudioSystem.play_celebrate_chord()
		_last_result = res.duplicate(true)
		_flash_timer = 1.6
		_selected_items.clear()
		if _ui_built:
			refresh()
		brewed.emit(res)
	else:
		AudioSystem.play_ui_click()
	return res


func _prune_selected_to_inventory() -> void:
	var kept: Array[String] = []
	var used: Dictionary = {}
	for iid in _selected_items:
		var owned: int = FluffSystem.get_item_count(iid)
		var already: int = int(used.get(iid, 0))
		if already < owned and kept.size() < MAX_SLOTS:
			kept.append(iid)
			used[iid] = already + 1
	_selected_items = kept


func _on_add_ingredient(item_id: String) -> void:
	if _selected_items.size() >= MAX_SLOTS:
		return
	var selected_of_id: int = _count_selected(item_id)
	if FluffSystem.get_item_count(item_id) - selected_of_id <= 0:
		return
	AudioSystem.play_ui_click()
	_selected_items.append(item_id)
	_refresh_visuals()


func _on_slot_clicked(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _selected_items.size():
		return
	AudioSystem.play_ui_click()
	_selected_items.remove_at(slot_idx)
	_refresh_visuals()


func _on_clear_pressed() -> void:
	if _selected_items.is_empty():
		return
	AudioSystem.play_ui_click()
	_selected_items.clear()
	_refresh_visuals()


func _count_selected(item_id: String) -> int:
	var c: int = 0
	for s in _selected_items:
		if s == item_id:
			c += 1
	return c


func _is_cauldron_ingredient(item_id: String) -> bool:
	var def: Dictionary = DataRegistry.get_item(item_id)
	if def.is_empty():
		return true
	var cat: String = str(def.get("category", "berry"))
	return cat in ["berry", "forage", "dish"]


func _load_item_texture(item_id: String) -> Texture2D:
	var def: Dictionary = DataRegistry.get_item(item_id)
	var ipath: String = str(def.get("icon", ""))
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		return load(ipath) as Texture2D
	if ResourceLoader.exists(FALLBACK_ICON_PATH):
		return load(FALLBACK_ICON_PATH) as Texture2D
	return null


func _refresh_visuals() -> void:
	_refresh_discovery_shelf()
	_refresh_slots()
	_refresh_cauldron_colors()
	_refresh_action_buttons()
	_refresh_result_banner()
	_refresh_basket_grid()


func _refresh_discovery_shelf() -> void:
	var disc_count: int = 0
	for spec: Dictionary in EXPERIMENTAL_DISHES:
		var did: String = str(spec.get("id", ""))
		if FluffSystem.discovered_cauldron_combos.has(did):
			disc_count += 1
	if _discovery_counter_lbl != null:
		_discovery_counter_lbl.text = "Открыто новинок: %d / %d" % [disc_count, EXPERIMENTAL_DISHES.size()]

	for entry: Dictionary in _discovery_badges:
		var did: String = str(entry.get("id", ""))
		var short_name: String = str(entry.get("short", did))
		var hint_str: String = str(entry.get("hint", ""))
		var panel: PanelContainer = entry["panel"] as PanelContainer
		var ico: TextureRect = entry["ico"] as TextureRect
		var lbl: Label = entry["lbl"] as Label
		var discovered: bool = FluffSystem.discovered_cauldron_combos.has(did)

		var def: Dictionary = DataRegistry.get_item(did)
		var full_name: String = DataRegistry.loc(str(def.get("name_key", did)))
		ico.texture = _load_item_texture(did)

		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(7)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		if discovered:
			sb.bg_color = Color(1.0, 0.96, 0.82, 1.0)
			sb.border_color = Color("d39224")
			sb.set_border_width_all(2)
			ico.modulate = Color(1.0, 1.0, 1.0, 1.0)
			lbl.text = short_name
			lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			panel.tooltip_text = "%s\n%s" % [full_name, _format_dish_effects(did, def)]
		else:
			sb.bg_color = Color(0.92, 0.885, 0.815, 0.92)
			sb.border_color = Color("bfa988")
			sb.set_border_width_all(1)
			ico.modulate = Color(0.16, 0.10, 0.06, 0.58)
			lbl.text = "???"
			lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			panel.tooltip_text = "Неоткрытое блюдо котла\n%s" % hint_str
		panel.add_theme_stylebox_override("panel", sb)


func _refresh_slots() -> void:
	for i in range(MAX_SLOTS):
		if i >= _slot_views.size():
			break
		var view: Dictionary = _slot_views[i]
		var btn: Button = view["btn"] as Button
		var plus_lbl: Label = view["plus_lbl"] as Label
		var ico_row: HBoxContainer = view["ico_row"] as HBoxContainer
		var ico: TextureRect = view["ico"] as TextureRect
		var name_lbl: Label = view["name_lbl"] as Label

		var filled: bool = i < _selected_items.size()
		btn.add_theme_stylebox_override("normal", _make_slot_btn_style(filled, false))
		btn.add_theme_stylebox_override("hover", _make_slot_btn_style(filled, true))
		btn.add_theme_stylebox_override("pressed", _make_slot_btn_style(filled, true))
		btn.add_theme_stylebox_override("disabled", _make_slot_btn_style(false, false))

		if filled:
			var iid: String = _selected_items[i]
			var def: Dictionary = DataRegistry.get_item(iid)
			var iname: String = DataRegistry.loc(str(def.get("name_key", iid)))
			plus_lbl.visible = false
			ico_row.visible = true
			ico.texture = _load_item_texture(iid)
			name_lbl.text = iname
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.tooltip_text = "%s — нажми, чтобы убрать из котла" % iname
		else:
			plus_lbl.visible = true
			ico_row.visible = false
			name_lbl.text = "Слот %d" % (i + 1)
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			btn.tooltip_text = "Выбери ингредиент из корзинки справа"


func _refresh_cauldron_colors() -> void:
	if _cauldron_canvas == null:
		return
	var icons: Array[Texture2D] = []
	var has_star: bool = false
	var r_sum: float = 0.0
	var g_sum: float = 0.0
	var b_sum: float = 0.0
	var w_sum: float = 0.0

	for iid in _selected_items:
		var tex: Texture2D = _load_item_texture(iid)
		if tex != null:
			icons.append(tex)
		var tint: Color = Color("c9629c")
		if STARLIGHT_TINT_IDS.has(iid):
			tint = Color("3ad9ef")
			has_star = true
		elif MINT_TINT_IDS.has(iid):
			tint = Color("34c478")
		elif WARM_TINT_IDS.has(iid):
			tint = Color("f29a2c")
		elif PRICKLY_TINT_IDS.has(iid):
			tint = Color("9958e0")
		elif BERRY_TINT_IDS.has(iid):
			tint = Color("d84e8c")
		r_sum += tint.r
		g_sum += tint.g
		b_sum += tint.b
		w_sum += 1.0

	if w_sum <= 0.0:
		_cauldron_canvas.broth_color = Color("6bb5ad")
		_cauldron_canvas.broth_highlight = Color("b7ece4")
	else:
		var base := Color(r_sum / w_sum, g_sum / w_sum, b_sum / w_sum, 1.0)
		_cauldron_canvas.broth_color = base
		_cauldron_canvas.broth_highlight = base.lightened(0.45)

	_cauldron_canvas.item_count = _selected_items.size()
	_cauldron_canvas.has_starlight = has_star
	_cauldron_canvas.slot_icons = icons
	_cauldron_canvas.queue_redraw()


func _refresh_action_buttons() -> void:
	var can_brew: bool = _selected_items.size() >= 2 and _selected_items.size() <= MAX_SLOTS
	if _brew_btn != null:
		_brew_btn.disabled = not can_brew
		_brew_btn.text = "✨ Сварить (2–3 шт.)"
	if _clear_btn != null:
		_clear_btn.disabled = _selected_items.is_empty()
	if _basket_status_lbl != null:
		_basket_status_lbl.text = "В котле: %d / %d" % [_selected_items.size(), MAX_SLOTS]


func _refresh_result_banner() -> void:
	if _result_card == null:
		return
	var has_res: bool = bool(_last_result.get("ok", false))
	_result_card.add_theme_stylebox_override("panel", _make_result_card_style(has_res, _flash_timer))
	if not has_res:
		_result_icon.visible = false
		_result_title_lbl.text = "Брось 2–3 дара в котёл и свари новое угощение!"
		_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		_result_effect_lbl.text = "Сочетай ягоды, мяту, орешки и звёздную пыльцу."
		_result_effect_lbl.add_theme_color_override("font_color", Color("6e5539"))
		return

	var res_id: String = str(_last_result.get("result_item", ""))
	var def: Dictionary = DataRegistry.get_item(res_id)
	var rname: String = DataRegistry.loc(str(def.get("name_key", res_id)))
	var is_first: bool = bool(_last_result.get("first_discovery", false))
	var is_recipe: bool = bool(_last_result.get("is_recipe", false))
	var amt: int = maxi(1, int(_last_result.get("amount", 1)))
	var qty_suffix: String = " ×%d" % amt if amt > 1 else ""

	_result_icon.texture = _load_item_texture(res_id)
	_result_icon.visible = _result_icon.texture != null
	if is_first:
		_result_title_lbl.text = "✨ Новинка: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", Color("964f06"))
	elif is_recipe:
		_result_title_lbl.text = "★ Рецепт: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", Color("266134"))
	else:
		_result_title_lbl.text = "🍲 Сварено: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)

	_result_effect_lbl.text = _format_dish_effects(res_id, def)
	_result_effect_lbl.add_theme_color_override("font_color", Color("29633a"))


func _refresh_basket_grid() -> void:
	if _basket_grid == null:
		return
	for ch in _basket_grid.get_children():
		ch.queue_free()

	var total_owned_ingredients: int = 0
	var entries: Array[Dictionary] = []

	for key_var in FluffSystem.inventory.keys():
		var iid: String = str(key_var)
		var owned: int = int(FluffSystem.inventory.get(key_var, 0))
		if owned <= 0 or DataRegistry.get_item(iid).is_empty() or not _is_cauldron_ingredient(iid):
			continue
		total_owned_ingredients += owned
		var rem: int = owned - _count_selected(iid)
		if rem <= 0:
			continue
		var def: Dictionary = DataRegistry.get_item(iid)
		var cat: String = str(def.get("category", "berry"))
		var rank: int = 0 if cat == "berry" else (1 if cat == "forage" else 2)
		var iname: String = DataRegistry.loc(str(def.get("name_key", iid)))
		entries.append({
			"id": iid,
			"name": iname,
			"rem": rem,
			"rank": rank,
		})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra: int = int(a.get("rank", 9))
		var rb: int = int(b.get("rank", 9))
		if ra != rb:
			return ra < rb
		return str(a.get("name", "")) < str(b.get("name", ""))
	)

	if total_owned_ingredients < 2:
		_basket_scroll.visible = false
		_empty_hint_panel.visible = true
		_empty_hint_lbl.text = "«Собери хотя бы 2 любых ягодки, травки или орешка в деревне, чтобы начать опыты!»"
		return

	if entries.is_empty():
		_basket_scroll.visible = false
		_empty_hint_panel.visible = true
		_empty_hint_lbl.text = "Все собранные ингредиенты уже в котле! Нажми «✨ Сварить» или кликни по слоту, чтобы вернуть обратно."
		return

	_empty_hint_panel.visible = false
	_basket_scroll.visible = true

	var slots_full: bool = _selected_items.size() >= MAX_SLOTS
	for entry: Dictionary in entries:
		var iid: String = str(entry.get("id", ""))
		var iname: String = str(entry.get("name", iid))
		var rem: int = int(entry.get("rem", 0))

		var card_btn := Button.new()
		card_btn.text = ""
		card_btn.custom_minimum_size = Vector2(0, 74)
		card_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card_btn.focus_mode = Control.FOCUS_NONE
		card_btn.disabled = slots_full
		card_btn.add_theme_stylebox_override("normal", _make_ingredient_card_style(false, false))
		card_btn.add_theme_stylebox_override("hover", _make_ingredient_card_style(true, false))
		card_btn.add_theme_stylebox_override("pressed", _make_ingredient_card_style(true, true))
		card_btn.add_theme_stylebox_override("disabled", _make_ingredient_card_style(false, false, true))
		card_btn.tooltip_text = "Котёл полон (макс. 3 ингредиента)" if slots_full else ("Добавить «%s» в котёл" % iname)
		var captured_id: String = iid
		card_btn.pressed.connect(func() -> void: _on_add_ingredient(captured_id))
		_basket_grid.add_child(card_btn)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_theme_constant_override("margin_left", 6)
		mc.add_theme_constant_override("margin_right", 6)
		mc.add_theme_constant_override("margin_top", 5)
		mc.add_theme_constant_override("margin_bottom", 5)
		card_btn.add_child(mc)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 3)
		mc.add_child(vb)

		var top := HBoxContainer.new()
		top.alignment = BoxContainer.ALIGNMENT_CENTER
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.add_theme_constant_override("separation", 6)
		vb.add_child(top)

		var ico := TextureRect.new()
		ico.texture = _load_item_texture(iid)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(26, 26)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.modulate.a = 0.62 if slots_full else 1.0
		top.add_child(ico)

		var cnt_pill := PanelContainer.new()
		cnt_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var cp_sb := StyleBoxFlat.new()
		cp_sb.bg_color = Color(0.95, 0.87, 0.68, 1.0)
		cp_sb.border_color = Color("be9352")
		cp_sb.set_border_width_all(1)
		cp_sb.set_corner_radius_all(9)
		cp_sb.content_margin_left = 6
		cp_sb.content_margin_right = 6
		cp_sb.content_margin_top = 1
		cp_sb.content_margin_bottom = 1
		cnt_pill.add_theme_stylebox_override("panel", cp_sb)
		top.add_child(cnt_pill)

		var cnt_lbl := PopuhovoTheme.make_label("×%d" % rem, 11, Color("5a3412"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_pill.add_child(cnt_lbl)

		var name_lbl := PopuhovoTheme.make_label(iname, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_lbl.modulate.a = 0.72 if slots_full else 1.0
		vb.add_child(name_lbl)


func _format_dish_effects(item_id: String, def: Dictionary) -> String:
	var parts: Array[String] = []
	var sb_id: String = str(def.get("sandbox_buff", ""))
	var sb_sec: int = int(round(float(def.get("sandbox_buff_sec", 0.0))))
	if sb_id == "speed_cookie":
		parts.append("+35%% скорости (%dс)!" % maxi(1, sb_sec))
	elif sb_id == "fizz_bubbles":
		parts.append("Радужные пузырьки (%dс)!" % maxi(1, sb_sec))
	elif sb_id == "prickly_hair":
		parts.append("Колючий пух на %dс!" % maxi(1, sb_sec))
	elif item_id == "dreamy_cupcake":
		parts.append("Сладкая бодрость!")

	var wr: int = int(round(float(def.get("well_rested_sec", 0.0))))
	if wr > 0 and item_id != "dreamy_cupcake":
		parts.append("бодрость %dс" % wr)
	elif wr > 0 and item_id == "dreamy_cupcake":
		parts.append("%dс бодрости" % wr)

	var hg: int = int(def.get("hunger", 0))
	var eg: int = int(def.get("energy", 0))
	var fd: int = int(def.get("fluff_delta", 0))
	if hg > 0:
		parts.append("+%d%% сыт." % hg)
	if eg > 0:
		parts.append("+%d%% энерг." % eg)
	if fd > 0 and parts.size() < 3:
		parts.append("+%d%% пуш." % fd)
	if bool(def.get("cures_trepuh", false)):
		parts.append("снимает репьи")
	return " · ".join(parts) if not parts.is_empty() else "Ароматное угощение из котла!"


func _make_parchment_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_slot_btn_style(filled: bool, hovered: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if filled:
		sb.bg_color = Color(1.0, 0.96, 0.82, 1.0) if hovered else Color(0.995, 0.955, 0.855, 1.0)
		sb.border_color = Color("d88f20") if hovered else Color("c48a34")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.935, 0.900, 0.832, 0.94) if hovered else Color(0.920, 0.885, 0.815, 0.90)
		sb.border_color = Color("b2956d") if hovered else Color("c4ae8a")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	return sb


func _make_ingredient_card_style(hovered: bool, pressed: bool, disabled: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if disabled:
		sb.bg_color = Color(0.93, 0.90, 0.84, 0.72)
		sb.border_color = Color("cabaa0")
		sb.set_border_width_all(1)
	elif pressed:
		sb.bg_color = Color(0.98, 0.91, 0.72, 1.0)
		sb.border_color = Color("c5801c")
		sb.set_border_width_all(2)
	elif hovered:
		sb.bg_color = Color(1.0, 0.965, 0.845, 1.0)
		sb.border_color = Color("d4962c")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.992, 0.972, 0.918, 1.0)
		sb.border_color = Color("ccb48c")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	return sb


func _make_result_card_style(has_result: bool, flash_t: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if has_result:
		var glow: float = clampf(flash_t / 1.6, 0.0, 1.0)
		sb.bg_color = Color(0.99, 0.96, 0.84, 1.0).lerp(Color(1.0, 0.98, 0.72, 1.0), glow)
		sb.border_color = Color("c98b26").lerp(Color("ffbe2e"), glow)
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.948, 0.918, 0.848, 0.92)
		sb.border_color = Color("c4ad86")
		sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _make_golden_action_button(label_text: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("2d1604"))
	btn.add_theme_color_override("font_hover_color", Color("1d0c01"))
	btn.add_theme_color_override("font_pressed_color", Color("2d1604"))
	btn.add_theme_color_override("font_disabled_color", Color(0.38, 0.29, 0.20, 0.72))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.80, 0.55))
	btn.add_theme_constant_override("outline_size", 1)

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color("f6c344")
	normal_sb.border_color = Color("a66712")
	normal_sb.set_border_width_all(2)
	normal_sb.set_corner_radius_all(9)
	normal_sb.content_margin_left = 12
	normal_sb.content_margin_right = 12
	normal_sb.content_margin_top = 6
	normal_sb.content_margin_bottom = 6

	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color("ffd45e")
	hover_sb.border_color = Color("bd7614")
	hover_sb.set_border_width_all(2)
	hover_sb.set_corner_radius_all(9)
	hover_sb.content_margin_left = 12
	hover_sb.content_margin_right = 12
	hover_sb.content_margin_top = 6
	hover_sb.content_margin_bottom = 6

	var press_sb := StyleBoxFlat.new()
	press_sb.bg_color = Color("dfa72d")
	press_sb.border_color = Color("8c550c")
	press_sb.set_border_width_all(2)
	press_sb.set_corner_radius_all(9)
	press_sb.content_margin_left = 12
	press_sb.content_margin_right = 12
	press_sb.content_margin_top = 7
	press_sb.content_margin_bottom = 5

	var dis_sb := StyleBoxFlat.new()
	dis_sb.bg_color = Color(0.88, 0.84, 0.76, 0.88)
	dis_sb.border_color = Color("b6a488")
	dis_sb.set_border_width_all(2)
	dis_sb.set_corner_radius_all(9)
	dis_sb.content_margin_left = 12
	dis_sb.content_margin_right = 12
	dis_sb.content_margin_top = 6
	dis_sb.content_margin_bottom = 6

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)
	return btn


func _make_secondary_action_button(label_text: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.32, 0.24, 0.70))
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 14, 7, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 14, 7, true))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 14, 7, true))
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 14, 7, true))
	return btn


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		if _result_card != null and bool(_last_result.get("ok", false)):
			_result_card.add_theme_stylebox_override("panel", _make_result_card_style(true, _flash_timer))

	if _cauldron_canvas != null:
		_cauldron_canvas.clock = _clock
		_cauldron_canvas.flash = _flash_timer
		_cauldron_canvas.queue_redraw()
