class_name JournalModal
extends Control

## Open Birch-Bark Journal Modal with 3 tabs:
## 1) Berry Basket (all 9 species + counts + eat buttons)
## 2) Live Village Map (meadow, organic paths, all 7 nests, live player marker)
## 3) Villagers Almanac (live Popushok portraits & canonical Popuhovo notes)

const MEADOW_TILE_PATH := "res://assets/placeholder/glade_nest/glade_meadow_tiles.png"
const PATHS_OVERLAY_PATH := "res://assets/placeholder/glade_nest/popuhovo_paths_overlay.png"
const ILLUSTRATED_MAP_PATH := "res://assets/original/ui/map_popuhovo_illustrated.png"
const TEX_PUH_GAZETTE: Texture2D = preload("res://assets/original/icons/icon_puh_gazette.png")
const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const TEX_VN_CARE: Texture2D = preload("res://assets/original/icons/heart_candied_berry.png")
const TEX_VN_MISCHIEF: Texture2D = preload("res://assets/original/icons/treasure_star_dust.png")
const TEX_VN_WISDOM: Texture2D = preload("res://assets/original/icons/icon_larn_storybook.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_RAINBOW_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const PATH_PORTRAIT_ELDER_MOLE := "res://assets/original/portraits/elder_mole_portrait.png"
const PATH_PORTRAIT_AGENT_PUHPUHER := "res://assets/original/ui/portrait_agent_puhpuher.png"
const CHAPTERS_SUBTAB_ARCS := 0
const CHAPTERS_SUBTAB_SIDE := 1
const CHAPTERS_SUBTAB_VN := 2
const VN_SPEAKER_INST := {
	"Гнездюх": "Гнездюхом",
	"Снежинка": "Снежинкой",
	"Клубничная попушечка": "Клубничной попушечкой",
	"Агент Дейл Пухпухер": "Агентом Дейлом Пухпухером",
	"Лечебный попух": "Лечебным попухом",
	"Староста Крот": "Старостой Кротом",
	"Хозяин Болот": "Хозяином Болот",
	"Морозный Старейшина": "Морозным Старейшиной",
	"Дракон Ларн": "Драконом Ларном",
	"Оци": "Оци",
}
const MAP_TEXTURES := {
	"village": "res://assets/original/ui/map_popuhovo_illustrated.png",
	"underground_dungeon": "res://assets/original/ui/map_underground_dungeon_illustrated.png",
	"crystal_shore": "res://assets/original/ui/map_crystal_shore_illustrated.png",
	"sea_grotto": "res://assets/original/ui/map_sea_grotto_illustrated.png",
	"bramble_thicket": "res://assets/original/ui/map_bramble_thicket_illustrated.png",
	"magic_marshes": "res://assets/original/ui/map_magic_marshes_illustrated.png",
	"human_edge": "res://assets/original/ui/map_human_edge_illustrated.png",
	"snow_peaks": "res://assets/original/ui/map_snow_peaks_illustrated.png",
	"dragon_castle": "res://assets/original/ui/map_dragon_castle_illustrated.png",
	"rose_kingdom": "res://assets/original/ui/map_rose_kingdom_illustrated.png",
}
const MAP_ZONE_SPECS := [
	{"id": "village", "title": "Попухово", "full_title": "Деревня Попухово — Под Тёплым куполом", "arc": 1},
	{"id": "underground_dungeon", "title": "Подземелье", "full_title": "Подземное Попухово — Корневые залы", "arc": 1},
	{"id": "crystal_shore", "title": "Хр. берег", "full_title": "Хрустальный берег — Поющие кристаллы", "arc": 2},
	{"id": "sea_grotto", "title": "Море", "full_title": "Морской грот — Бухта Ракушечных попушков", "arc": 2},
	{"id": "bramble_thicket", "title": "Терновая чаща", "full_title": "Терновая чаща — Лесные ягодники", "arc": 3},
	{"id": "magic_marshes", "title": "Болота", "full_title": "Волшебные болота — Протоки и гати", "arc": 4},
	{"id": "human_edge", "title": "Опушка", "full_title": "Опушка Деревни людей — за Барьером", "arc": 1},
	{"id": "snow_peaks", "title": "Снежные пики", "full_title": "Снежные пики — Зеркальное озеро", "arc": 5},
	{"id": "dragon_castle", "title": "Замок Ларна", "full_title": "Замок Дракона Ларна — Каменная твердыня", "arc": 6},
	{"id": "rose_kingdom", "title": "Розовый Замок", "full_title": "Северное Королевство Альтаира — Замок из розового камня", "arc": 1},
]
const MAP_ZONE_LORE: Dictionary = {
	"village": "Тёплая полянка под куполом с гнёздышками, пекарней в дупле и уютными тропинками — здесь бьётся сердце всего Попухово.",
	"underground_dungeon": "Прохладные корневые галереи под деревней: тёплые баньки, грибной грот Кротиков и древнее Корневое Святилище.",
	"crystal_shore": "Солнечный берег с поющими кристаллами, мятным причалом и прозрачной водой, откуда видно хрустальные островки.",
	"sea_grotto": "Тихая подводная бухта с перламутровым светом, ракушечными попушками и мягким шёпотом морских волн.",
	"bramble_thicket": "Ароматная лесная чаща с ягодными просеками, старым мостиком, святилищем колокольчика и мшистым покоем.",
	"magic_marshes": "Туманные протоки и деревянные гати к избушке Хозяина Болот, где под ивами дремлют тихие болотные огоньки.",
	"human_edge": "Сумеречная опушка за Барьером: дуб Сороки-модницы, куст Древнего Пух-пуха и деревянный забор Деревни людей.",
	"snow_peaks": "Звенящие морозные склоны у Зеркального озера, кедровый очаг и маяк, ловящий переливы Северного сияния.",
	"dragon_castle": "Каменные залы Дракона Ларна с жарким камином, книжными полками, ароматом пирогов и зеркальцем Оци.",
	"rose_kingdom": "Светлый замок из розового камня на севере, где Принц Альтаир бережёт Кристалл памяти и Алтарь Короны.",
}

const TAB_BASKET := 0
const TAB_CRAFT := 1
const TAB_MAP := 2
const TAB_FOLK := 3
const TAB_CHAPTERS := 4
const TAB_PASS := 5
const TAB_STORIES := 6
const TAB_QUESTS := 7

const QUEST_CAT_STYLES: Dictionary = {
	"main": {
		"label": "★ СЮЖЕТ",
		"accent": Color("#2A7B47"),
		"bg": Color("#EFF9F1"),
		"border": Color("#3A8E58"),
		"badge_text": Color("#FFFDF5"),
	},
	"friends": {
		"label": "♥ Дружба",
		"accent": Color("#C85A78"),
		"bg": Color("#FDF2F5"),
		"border": Color("#D47A92"),
		"badge_text": Color("#FFFDF8"),
	},
	"kitchen": {
		"label": "★ Кухня и сбор",
		"accent": Color("#C88A24"),
		"bg": Color("#FDF7EC"),
		"border": Color("#D4A148"),
		"badge_text": Color("#FFFDF8"),
	},
	"care": {
		"label": "✦ Забота и уют",
		"accent": Color("#3E82B8"),
		"bg": Color("#F0F7FD"),
		"border": Color("#639CC8"),
		"badge_text": Color("#FFFDF8"),
	},
	"mystery": {
		"label": "◆ Тайны и открытия",
		"accent": Color("#7D5AB5"),
		"bg": Color("#F6F2FC"),
		"border": Color("#9A7BC8"),
		"badge_text": Color("#FFFDF8"),
	},
}

const BARRIER_WITNESS_FLAGS: Array[String] = [
	"witness_suetun_done",
	"witness_rain_done",
	"witness_bramble_done",
	"witness_marsh_done",
	"witness_aurora_done",
]

const BARRIER_CLUE_ITEM_IDS: Array[String] = [
	"clue_copper_feather",
	"clue_scratched_crystal",
	"clue_gloom_needle",
	"clue_barrier_blueprint",
	"clue_raven_ring",
]

const BARRIER_CLUE_FALLBACK_DESC: Dictionary = {
	"clue_copper_feather": "Медное перо со следами копоти — улика с Западного края",
	"clue_scratched_crystal": "Поцарапанный поющий кристалл — улика с Хрустального берега",
	"clue_gloom_needle": "Тёмная игла со спорами семени Хмари — улика из Терновой чащи",
	"clue_barrier_blueprint": "Обрывок чертежа Барьера с росчерком Мастера — улика с Болот",
	"clue_raven_ring": "Вороново колечко с меткой северной облавы — улика со Снежных пиков",
}

var _map_pixel_size: Vector2 = Vector2(1664.0, 1152.0)

var _book: PanelContainer
var _top_title_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = 0

var _basket_scroll: ScrollContainer
var _basket_grid: GridContainer
var _basket_count_lbl: Label
var _satiety_note: Label
var _basket_build_btn: Button
var _basket_scroll_lbl: Label
var _basket_filter: String = "all"
var _basket_filter_btns: Dictionary = {}

var _craft_scroll: ScrollContainer
var _craft_grid: GridContainer
var _craft_footer: HBoxContainer
var _cauldron_panel: CauldronMixPanel
var _craft_station_lbl: Label
var _craft_why_banner: PanelContainer
var _craft_mastery_lbl: Label
var _craft_feedback_lbl: Label
var _active_station: String = "camp"
var _craft_filter: String = "all"
var _craft_filter_btns: Dictionary = {}

var _map_bg_canvas: MapBackdropCanvas
var _map_fog_rect: ColorRect
var _map_canvas: VillageMapCanvas
var _map_body: HBoxContainer
var _map_aspect: AspectRatioContainer
var _map_tex_aspect: float = 1300.0 / 900.0
var _map_zone_row: HBoxContainer
var _map_zone_btns: Dictionary = {}
var _map_legend_title_lbl: Label
var _map_legend_badge: PanelContainer
var _map_legend_badge_lbl: Label
var _map_legend_lore_lbl: Label
var _map_landmarks_count_lbl: Label
var _map_landmarks_scroll: ScrollContainer
var _map_landmarks_vbox: VBoxContainer
var _map_travel_btn: Button
var _map_mail_btn: Button
var _map_hint_lbl: Label
var _map_footer: HBoxContainer
var _map_locked_card: PanelContainer
var _map_locked_hint_lbl: Label
var _active_map_zone: String = "village"
var _active_zone_total_pins: int = 0
var _map_fog_time: float = 0.0
var _folk_scroll: ScrollContainer
var _folk_grid: GridContainer
var _folk_date_lbl: Label
var _chapters_subtab_row: HBoxContainer
var _chapters_scroll: ScrollContainer
var _chapters_vbox: VBoxContainer
var _chapters_subtab: int = CHAPTERS_SUBTAB_ARCS
var _chapters_subtab_btns: Array[Button] = []
var _chapters_vn_status_lbl: Label
var _chapters_hint_lbl: Label
var _chapters_nav_box: Control
var _vn_scroll: ScrollContainer
var _vn_vbox: VBoxContainer
var _vn_nav_box: Control
var _holo_pass: HoloPassCard
var _pass_summary: Label
var _pass_demo_btn: Button
var _pass_flip_btn: Button
var _stories_scroll: ScrollContainer
var _stories_vbox: VBoxContainer
var _stories_progress_lbl: Label
var _stories_souvenirs_lbl: Label
var _quests_scroll: ScrollContainer
var _quests_vbox: VBoxContainer
var _quests_summary_lbl: Label
var _scroll_navs: Dictionary = {}
var _scroll_tweens: Dictionary = {}
var _scroll_targets: Dictionary = {}


class MapBackdropCanvas extends Control:
	var meadow_tex: Texture2D
	var paths_tex: Texture2D
	var illustrated_map_tex: Texture2D
	var fallback_zone_id: String = ""

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s := size
		if s.x <= 2.0 or s.y <= 2.0:
			return
		if illustrated_map_tex != null:
			draw_texture_rect(illustrated_map_tex, Rect2(Vector2.ZERO, s), false)
		elif fallback_zone_id == "human_edge":
			_draw_human_edge_fallback_map(s)
		else:
			if meadow_tex != null:
				draw_texture_rect(meadow_tex, Rect2(Vector2.ZERO, s), true)
			if paths_tex != null:
				draw_texture_rect(paths_tex, Rect2(Vector2.ZERO, s), false)

	func _draw_human_edge_fallback_map(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.56, 0.67, 0.48, 1.0))
		draw_rect(Rect2(0.0, 0.0, w * 0.22, h), Color(0.38, 0.56, 0.54, 0.62))
		draw_rect(Rect2(w * 0.78, 0.0, w * 0.22, h), Color(0.66, 0.60, 0.45, 0.58))
		var path_pts := PackedVector2Array([
			Vector2(w * 0.10, h * 0.51),
			Vector2(w * 0.28, h * 0.44),
			Vector2(w * 0.48, h * 0.54),
			Vector2(w * 0.68, h * 0.60),
			Vector2(w * 0.85, h * 0.48),
		])
		draw_polyline(path_pts, Color(0.76, 0.66, 0.47, 0.92), 18.0, true)
		draw_polyline(path_pts, Color(0.84, 0.76, 0.58, 0.85), 11.0, true)
		for i in range(6):
			var by: float = h * (0.12 + float(i) * 0.15)
			draw_circle(Vector2(w * 0.12, by), 26.0, Color(0.62, 0.92, 0.86, 0.22))
		var fx: float = w * 0.85
		draw_line(Vector2(fx, h * 0.14), Vector2(fx, h * 0.86), Color(0.42, 0.28, 0.16, 0.90), 4.0)
		for p_i in range(7):
			var py: float = h * (0.16 + float(p_i) * 0.11)
			draw_rect(Rect2(fx - 4.0, py - 6.0, 8.0, 12.0), Color(0.52, 0.35, 0.20, 0.95))
		draw_circle(Vector2(w * 0.33, h * 0.30), 34.0, Color(0.28, 0.48, 0.26, 0.78))
		draw_circle(Vector2(w * 0.52, h * 0.56), 24.0, Color(0.32, 0.50, 0.28, 0.76))
		draw_circle(Vector2(w * 0.66, h * 0.74), 22.0, Color(0.74, 0.64, 0.42, 0.65))


class VillageMapCanvas extends Control:
	signal pin_selected(pin_idx: int)
	signal pin_teleport_requested(pin_id: String)
	var show_player_marker: bool = true
	var meadow_tex: Texture2D
	var paths_tex: Texture2D
	var illustrated_map_tex: Texture2D
	var player_icon_tex: Texture2D
	var fallback_zone_id: String = ""
	var map_pixel_size: Vector2 = Vector2(1664.0, 1152.0)
	var equipped_wardrobe: Dictionary = {}
	var nest_items: Array[Dictionary] = []
	var landmark_items: Array[Dictionary] = []
	var all_pins: Array[Dictionary] = []
	var player_norm: Vector2 = Vector2(0.5, 0.5)
	var pulse: float = 0.0
	var _hovered_idx: int = -1
	var _external_hovered_idx: int = -1
	var _selected_idx: int = -1

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		mouse_filter = Control.MOUSE_FILTER_PASS

	func set_external_hover(idx: int) -> void:
		if _external_hovered_idx != idx:
			_external_hovered_idx = idx
			queue_redraw()

	func set_selected_pin(idx: int) -> void:
		if _selected_idx != idx:
			_selected_idx = idx
			queue_redraw()

	func get_selected_idx() -> int:
		return _selected_idx

	func _get_active_highlight_idx() -> int:
		if _hovered_idx >= 0 and _hovered_idx < all_pins.size():
			return _hovered_idx
		if _external_hovered_idx >= 0 and _external_hovered_idx < all_pins.size():
			return _external_hovered_idx
		if _selected_idx >= 0 and _selected_idx < all_pins.size():
			return _selected_idx
		return -1

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			var s := size
			var sx := s.x / maxf(1.0, map_pixel_size.x)
			var sy := s.y / maxf(1.0, map_pixel_size.y)
			var best_idx := -1
			var best_dist := 24.0
			for i in range(all_pins.size()):
				var wp := all_pins[i]["pos"] as Vector2
				var lp := Vector2(wp.x * sx, wp.y * sy)
				var d := lp.distance_to(mm.position)
				if d < best_dist:
					best_dist = d
					best_idx = i
			if best_idx != _hovered_idx:
				_hovered_idx = best_idx
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if best_idx >= 0 else Control.CURSOR_ARROW
				queue_redraw()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if _hovered_idx >= 0 and _hovered_idx < all_pins.size():
					var pin: Dictionary = all_pins[_hovered_idx]
					var pid: String = str(pin.get("id", ""))
					if mb.double_click or _hovered_idx == _selected_idx:
						pin_teleport_requested.emit(pid)
					else:
						_selected_idx = _hovered_idx
						pin_selected.emit(_selected_idx)
						queue_redraw()
				elif _selected_idx != -1:
					_selected_idx = -1
					pin_selected.emit(-1)
					queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT and _hovered_idx != -1:
			_hovered_idx = -1
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			queue_redraw()

	func _draw() -> void:
		var s := size
		if s.x <= 2.0 or s.y <= 2.0:
			return
		var sx := s.x / maxf(1.0, map_pixel_size.x)
		var sy := s.y / maxf(1.0, map_pixel_size.y)

		# Subtle warm antique inner map frame hairline
		draw_rect(Rect2(1.0, 1.0, s.x - 2.0, s.y - 2.0), Color(0.28, 0.16, 0.08, 0.55), false, 2.0)

		# Pass 1: discovered cartographic pins (non-highlighted first, highlighted last)
		var active_idx: int = _get_active_highlight_idx()
		for i in range(all_pins.size()):
			if i == active_idx:
				continue
			_draw_pin(all_pins[i], sx, sy, false, i == _selected_idx)
		if active_idx >= 0 and active_idx < all_pins.size():
			_draw_pin(all_pins[active_idx], sx, sy, true, active_idx == _selected_idx)

		# Pass 2: parchment callout labels (non-highlighted first, highlighted last)
		var font := PopuhovoTheme.get_bold_font()
		if font != null:
			for i in range(all_pins.size()):
				if i == active_idx:
					continue
				_draw_label_tag(all_pins[i], sx, sy, s, font, false, i == _selected_idx)
			if active_idx >= 0 and active_idx < all_pins.size():
				_draw_label_tag(all_pins[active_idx], sx, sy, s, font, true, active_idx == _selected_idx)

		# Live pulsing Popushok medallion
		if show_player_marker:
			var mp := Vector2(player_norm.x * s.x, player_norm.y * s.y)
			var ring_r := 17.0 + 3.0 * sin(pulse * 5.0)
			var aura_cfg := WardrobeArt.get_aura_config(str(equipped_wardrobe.get("aura", "")))
			var ring_col: Color = aura_cfg.get("ring", Color(1.0, 0.85, 0.32, 0.34))
			draw_circle(mp, ring_r, ring_col)
			draw_circle(mp, 15.5, PopuhovoTheme.INK_DARK)
			draw_circle(mp, 14.0, Color(0.98, 0.94, 0.82, 1.0))
			draw_arc(mp, 13.5, 0.0, TAU, 24, Color("c8942c"), 1.6)
			if player_icon_tex != null:
				draw_texture_rect(player_icon_tex, Rect2(mp.x - 11.0, mp.y - 11.0, 22.0, 22.0), false)
			else:
				draw_circle(mp, 5.2, Color(1.0, 0.96, 0.82, 1.0))
			WardrobeArt.draw_medallion_overlay(self, mp, equipped_wardrobe, pulse)

	func _draw_pin(pin: Dictionary, sx: float, sy: float, hovered: bool, selected: bool = false) -> void:
		var wp := pin["pos"] as Vector2
		var lp := Vector2(wp.x * sx, wp.y * sy)
		var kind := str(pin.get("kind", "landmark"))
		var jewel := Color("e8b242")
		if kind == "nest":
			jewel = Color("e05844")
		elif kind == "portal":
			jewel = Color("44d4b4")
		var r := 6.8 if (hovered or selected) else 4.8
		if selected:
			var sel_r: float = r + 6.5 + 2.6 * sin(pulse * 6.0)
			draw_circle(lp, sel_r, Color(1.0, 0.90, 0.42, 0.40))
			draw_arc(lp, sel_r, 0.0, TAU, 28, Color(0.96, 0.72, 0.16, 0.95), 2.2)
		elif hovered:
			var halo_r: float = r + 5.0 + 2.0 * sin(pulse * 5.2)
			draw_circle(lp, halo_r, Color(1.0, 0.88, 0.38, 0.34))
			draw_arc(lp, halo_r, 0.0, TAU, 24, Color(0.98, 0.78, 0.24, 0.85), 1.6)
		draw_circle(lp + Vector2(0.0, 1.2), r + 1.5, Color(0.10, 0.05, 0.02, 0.45))
		draw_circle(lp, r + 1.4, Color("2a1408"))
		draw_circle(lp, r, jewel)
		draw_circle(lp + Vector2(-r * 0.28, -r * 0.28), maxf(1.2, r * 0.32), Color(1.0, 0.98, 0.90, 0.88))

	func _draw_label_tag(pin: Dictionary, sx: float, sy: float, s: Vector2, font: Font, hovered: bool, selected: bool = false) -> void:
		var base_lbl := str(pin.get("label", ""))
		if base_lbl.is_empty():
			return
		var lbl := ("✦ " + base_lbl) if selected else base_lbl
		var wp := pin["pos"] as Vector2
		var lp := Vector2(wp.x * sx, wp.y * sy)
		var off := pin.get("offset", Vector2(0.0, 8.0)) as Vector2
		var fsize := 11
		var t_sz := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, fsize)
		var box_w := t_sz.x + 14.0
		var box_h := 18.0
		var raw_x := lp.x + off.x - box_w * 0.5
		var raw_y := lp.y + off.y
		var bx := clampf(raw_x, 6.0, maxf(6.0, s.x - box_w - 6.0))
		var by := clampf(raw_y, 6.0, maxf(6.0, s.y - box_h - 6.0))

		if off.length() > 10.0:
			var anchor := Vector2(clampf(lp.x, bx + 4.0, bx + box_w - 4.0), clampf(lp.y, by + 2.0, by + box_h - 2.0))
			draw_line(lp, anchor, Color(0.28, 0.16, 0.08, 0.65), 1.2)

		var fill := Color(1.0, 0.95, 0.78, 0.99) if selected else (Color(1.0, 0.96, 0.86, 0.98) if hovered else Color(0.97, 0.92, 0.80, 0.92))
		var bd_col := Color("b57314") if selected else (Color("c98b24") if hovered else Color("7d5328"))
		var bd_w := 2.2 if selected else (1.8 if hovered else 1.2)
		draw_rect(Rect2(bx + 1.0, by + 1.5, box_w, box_h), Color(0.14, 0.08, 0.03, 0.28))
		draw_rect(Rect2(bx, by, box_w, box_h), fill)
		draw_rect(Rect2(bx, by, box_w, box_h), bd_col, false, bd_w)
		draw_string(font, Vector2(bx + 7.0, by + 13.5), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, PopuhovoTheme.INK_DARK)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	_build_ui()
	get_viewport().size_changed.connect(_sync_book_scale)
	call_deferred("_sync_book_scale")

	EventBus.journal_toggle_requested.connect(_toggle_journal)
	EventBus.journal_open_tab_requested.connect(_open_tab)
	EventBus.crafting_station_requested.connect(_open_crafting_station)
	EventBus.cauldron_requested.connect(_open_cauldron_mode)
	EventBus.order_board_requested.connect(_open_order_board)
	EventBus.friendship_changed.connect(func(_s: String, _h: int, _d: int) -> void:
		if visible:
			_refresh_folk()
			_refresh_chapters()
			_refresh_quests()
	)
	EventBus.orders_changed.connect(func() -> void:
		if visible:
			_refresh_chapters()
			_refresh_quests()
			_refresh_basket()
			_refresh_folk()
	)
	EventBus.crown_changed.connect(func(_p: int, _g: bool) -> void:
		if _holo_pass != null:
			_holo_pass.refresh_data()
		if visible and _active_tab == TAB_PASS:
			_refresh_pass_panel()
	)
	EventBus.fluffiness_changed.connect(func(_v: int, _t: bool) -> void:
		if _holo_pass != null:
			_holo_pass.refresh_data()
		if visible and _active_tab == TAB_PASS:
			_refresh_pass_panel()
	)
	EventBus.item_collected.connect(func(_i: String, _a: int) -> void:
		if visible:
			_refresh_basket()
			_refresh_craft()
			if _active_tab == TAB_QUESTS:
				_refresh_quests()
	)
	EventBus.item_eaten.connect(func(_i: String) -> void:
		if visible:
			_refresh_basket()
			_refresh_craft()
	)
	EventBus.item_crafted.connect(func(_r: String, _i: String, _a: int, _f: bool) -> void:
		if visible:
			_refresh_basket()
			_refresh_craft()
			if _active_tab == TAB_QUESTS:
				_refresh_quests()
	)
	EventBus.hotbar_changed.connect(func() -> void:
		if visible:
			_refresh_basket()
	)
	EventBus.trepuh_washed.connect(func(_id: String) -> void:
		if visible:
			_refresh_folk()
			_refresh_quests()
	)
	EventBus.story_arc_changed.connect(func(_a: int, _c: int) -> void:
		_update_chapters_subtab_badges()
		_sync_tab_lock_badges()
		if visible:
			_refresh_chapters()
			_refresh_quests()
			if _chapters_subtab == CHAPTERS_SUBTAB_VN:
				_refresh_vn_chronicle()
			if _active_tab == TAB_PASS:
				_refresh_pass_panel()
	)
	EventBus.story_stage_changed.connect(func(_s: int, _b: int) -> void:
		_update_chapters_subtab_badges()
		_sync_tab_lock_badges()
		if visible:
			_refresh_chapters()
			_refresh_quests()
			if _chapters_subtab == CHAPTERS_SUBTAB_VN:
				_refresh_vn_chronicle()
	)
	EventBus.onboarding_progression_changed.connect(func() -> void:
		_update_chapters_subtab_badges()
		_sync_tab_lock_badges()
		if visible:
			_refresh_chapters()
			_refresh_quests()
			_refresh_basket()
	)
	EventBus.side_quest_changed.connect(func(_q: String, _st: int) -> void:
		if visible:
			_refresh_chapters()
			_refresh_quests()
			_refresh_folk()
			if _active_tab == TAB_PASS:
				_refresh_pass_panel()
	)
	EventBus.wild_popushok_groomed.connect(func(_s: String, _c: String) -> void:
		if visible:
			_refresh_folk()
			_refresh_chapters()
			_refresh_quests()
			_refresh_basket()
			if _active_tab == TAB_PASS:
				_refresh_pass_panel()
	)
	EventBus.nest_decor_requested.connect(_open_nest_decor)
	EventBus.nest_decor_changed.connect(func(_d: String, _p: bool) -> void:
		if visible:
			_refresh_basket()
			if _active_tab == TAB_QUESTS:
				_refresh_quests()
			if _active_tab == TAB_PASS:
				_refresh_pass_panel()
	)
	EventBus.achievement_unlocked.connect(func(_id: String) -> void:
		if visible and _active_tab == TAB_PASS:
			_refresh_pass_panel()
	)
	EventBus.wardrobe_changed.connect(func() -> void:
		_refresh_map_player_icon()
		if _holo_pass != null:
			_holo_pass.refresh_data()
		if visible and _active_tab == TAB_PASS:
			_refresh_pass_panel()
	)
	EventBus.day_changed.connect(func(_d: int, _s: String, _t: int, _y: int) -> void:
		if visible and _active_tab == TAB_FOLK:
			_refresh_folk()
	)
	EventBus.dungeon_progress_changed.connect(func() -> void:
		if visible:
			_refresh_chapters()
			_refresh_quests()
			if _active_tab == TAB_PASS:
				_refresh_pass_panel()
	)
	EventBus.daily_orders_changed.connect(_on_daily_orders_changed)
	EventBus.deep_burrow_progress_changed.connect(_on_deep_burrow_progress_changed)
	EventBus.baby_nursery_changed.connect(_on_baby_nursery_changed)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)
	EventBus.vn_ending_unlocked.connect(_on_vn_ending_unlocked)
	EventBus.council_decree_passed.connect(_on_council_or_school_changed)
	EventBus.school_stamp_earned.connect(_on_school_stamp_earned)
	EventBus.otsi_epilogue_unlocked.connect(_on_otsi_epilogue_unlocked)
	EventBus.personal_story_updated.connect(_on_personal_story_updated)
	EventBus.map_spot_discovered.connect(_on_map_spot_discovered)
	EventBus.villager_met.connect(_on_villager_met)


func _exit_tree() -> void:
	if EventBus.personal_story_updated.is_connected(_on_personal_story_updated):
		EventBus.personal_story_updated.disconnect(_on_personal_story_updated)
	if EventBus.map_spot_discovered.is_connected(_on_map_spot_discovered):
		EventBus.map_spot_discovered.disconnect(_on_map_spot_discovered)
	if EventBus.villager_met.is_connected(_on_villager_met):
		EventBus.villager_met.disconnect(_on_villager_met)


func _on_map_spot_discovered(_zone_id: String, _spot_id: String, _label: String) -> void:
	if visible and _active_tab == TAB_MAP and FluffSystem.is_feature_unlocked("valley_map"):
		_select_map_zone(_active_map_zone)


func _on_villager_met(_villager_id: String) -> void:
	if visible:
		if _active_tab == TAB_FOLK:
			_refresh_folk()
		elif _active_tab == TAB_QUESTS:
			_refresh_quests()
		elif _active_tab == TAB_CHAPTERS:
			_refresh_chapters()


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.04, 0.05, 0.06, 0.56)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.mouse_force_pass_scroll_events = false
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_force_pass_scroll_events = false
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = Vector2(1040, 636)
	_book.mouse_force_pass_scroll_events = false
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	_book.add_child(root_vbox)

	# Top Tab Bar — «Мухвник» with EXACTLY 4 visible tabs: Личные вещи · Задания · Главы · Карта
	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 6)
	root_vbox.add_child(top_bar)

	_top_title_lbl = PopuhovoTheme.make_label("✦ Мухвник", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_top_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_top_title_lbl.custom_minimum_size = Vector2(118.0, 0.0)
	top_bar.add_child(_top_title_lbl)

	# Indexed strictly by TAB_BASKET (0) .. TAB_QUESTS (7) so external callers never break
	var tab_specs: Array = [
		["JOURNAL_TAB_BASKET", "%sicon_berry_pip_full.png" % PopuhovoTheme.UI_DIR, ""],
		["JOURNAL_TAB_CRAFT", "res://assets/original/icons/craft_meadow_tea.png", "Рецептная"],
		["JOURNAL_TAB_MAP", "%sicon_journal.png" % PopuhovoTheme.UI_DIR, ""],
		["JOURNAL_TAB_FOLK", "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, ""],
		["JOURNAL_TAB_CHAPTERS", "%sicon_crown_gold.png" % PopuhovoTheme.UI_DIR, ""],
		["JOURNAL_TAB_PASS", "%sicon_crown_grey.png" % PopuhovoTheme.UI_DIR, ""],
		["", "res://assets/original/icons/icon_larn_storybook.png", "Истории"],
		["JOURNAL_TAB_QUESTS", "res://assets/original/icons/icon_star_trophy.png", ""],
	]
	for idx in range(tab_specs.size()):
		var spec: Array = tab_specs[idx] as Array
		var loc_key: String = str(spec[0])
		var icon_p: String = str(spec[1])
		var literal_title: String = str(spec[2])
		var tab_title: String = literal_title if not literal_title.is_empty() else DataRegistry.loc(loc_key)
		var btn: Button = _make_compact_tab_btn(tab_title, icon_p, 14, Vector2(88, 38), 18)
		btn.add_theme_constant_override("icon_max_width", 18)
		btn.add_theme_constant_override("h_separation", 5)
		for st_name: String in ["normal", "hover", "pressed", "disabled"]:
			var sb: StyleBox = btn.get_theme_stylebox(st_name)
			if sb is StyleBoxTexture:
				var sbt: StyleBoxTexture = sb as StyleBoxTexture
				sbt.content_margin_left = 18.0
				sbt.content_margin_right = 18.0
		var t_idx: int = idx
		btn.pressed.connect(func() -> void: _switch_tab(t_idx, true))
		_tab_buttons.append(btn)

	# Add visible tabs in clean order: Личные вещи -> Задания -> Главы -> Карта
	var visible_tab_order: Array[int] = [TAB_BASKET, TAB_QUESTS, TAB_CHAPTERS, TAB_MAP]
	for v_idx: int in visible_tab_order:
		_tab_buttons[v_idx].visible = true
		top_bar.add_child(_tab_buttons[v_idx])
	# Keep secondary programmatic tabs hidden in the top bar (still owned in tree)
	var hidden_tab_ids: Array[int] = [TAB_CRAFT, TAB_FOLK, TAB_PASS, TAB_STORIES]
	for h_idx: int in hidden_tab_ids:
		_tab_buttons[h_idx].visible = false
		top_bar.add_child(_tab_buttons[h_idx])

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	var close_btn: Button = _make_compact_tab_btn("✕ [Esc / J]", "", 13, Vector2(92, 38), 18)
	for st_name: String in ["normal", "hover", "pressed", "disabled"]:
		var csb: StyleBox = close_btn.get_theme_stylebox(st_name)
		if csb is StyleBoxTexture:
			var csbt: StyleBoxTexture = csb as StyleBoxTexture
			csbt.content_margin_left = 18.0
			csbt.content_margin_right = 18.0
	close_btn.pressed.connect(_close_journal)
	top_bar.add_child(close_btn)

	# Pages stack
	var pages_holder := Control.new()
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(pages_holder)

	# Page 0: Categorized Berry Basket & Pouch
	var basket_page := VBoxContainer.new()
	basket_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	basket_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(basket_page)

	var b_filter_row := HBoxContainer.new()
	b_filter_row.add_theme_constant_override("separation", 6)
	basket_page.add_child(b_filter_row)

	for fspec in [
		["all", "Все"],
		["berry", "Ягоды"],
		["forage", "Дары леса"],
		["dish", "Блюда"],
		["craft", "Снадобья"],
		["clue", "✦ Улики"],
		["decor", "★ Уют дома"],
	]:
		var fbtn := _make_compact_tab_btn(str(fspec[1]), "", 14, Vector2(72, 38), 16)
		var fkey := str(fspec[0])
		fbtn.pressed.connect(func() -> void:
			_basket_filter = fkey
			_refresh_basket(true)
		)
		b_filter_row.add_child(fbtn)
		_basket_filter_btns[fkey] = fbtn

	var b_sp := Control.new()
	b_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_filter_row.add_child(b_sp)

	_basket_count_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	b_filter_row.add_child(_basket_count_lbl)

	_basket_scroll = ScrollContainer.new()
	_basket_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_basket_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	basket_page.add_child(_basket_scroll)

	_basket_grid = GridContainer.new()
	_basket_grid.columns = 2
	_basket_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basket_grid.add_theme_constant_override("h_separation", 10)
	_basket_grid.add_theme_constant_override("v_separation", 8)
	PopuhovoTheme.add_scroll_child(_basket_scroll, _basket_grid, 10)

	var basket_footer := HBoxContainer.new()
	basket_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	basket_footer.add_theme_constant_override("separation", 10)
	basket_page.add_child(basket_footer)

	_satiety_note = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_satiety_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_satiety_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_satiety_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	basket_footer.add_child(_satiety_note)

	_basket_build_btn = _make_compact_tab_btn("Расставить [B]", "res://assets/original/ui/icon_sandbox_build.png", 14, Vector2(182, 34), 12)
	_basket_build_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_basket_build_btn.visible = false
	_basket_build_btn.pressed.connect(func() -> void:
		if not FluffSystem.is_feature_unlocked("nest_build"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(_get_nest_build_lock_hint())
			return
		_close_journal()
		EventBus.build_mode_requested.emit("")
	)
	basket_footer.add_child(_basket_build_btn)

	var basket_nav: Dictionary = _make_scroll_nav_bar(
		_basket_scroll,
		"▲ Вверх",
		"▼ Вниз",
		"Пролистать личные вещи вверх",
		"Пролистать личные вещи вниз",
		Vector2(96, 34),
		260,
		14
	)
	_basket_scroll_lbl = basket_nav.get("label", null) as Label
	var basket_nav_box: Control = basket_nav.get("box", null) as Control
	if basket_nav_box != null:
		basket_footer.add_child(basket_nav_box)
	_tab_pages.append(basket_page)

	# Page 1: Recipe Book & Cozy Crafting ("Рецепты")
	var craft_page := VBoxContainer.new()
	craft_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	craft_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(craft_page)

	_craft_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_craft",
		"Костерок, чай и рецепты",
		"Тёплый чай и угощения быстро утоляют голод, возвращают пушёность, помогают подружиться с жителями и приносят радужные пуговки."
	)
	craft_page.add_child(_craft_why_banner)

	var craft_banner := PanelContainer.new()
	craft_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	craft_banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 11))
	craft_page.add_child(craft_banner)

	var cb_row := HBoxContainer.new()
	cb_row.add_theme_constant_override("separation", 10)
	craft_banner.add_child(cb_row)

	_craft_station_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	cb_row.add_child(_craft_station_lbl)

	_craft_feedback_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT)
	_craft_feedback_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_feedback_lbl.clip_text = true
	_craft_feedback_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cb_row.add_child(_craft_feedback_lbl)

	_craft_mastery_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, true)
	cb_row.add_child(_craft_mastery_lbl)

	var c_filter_row := HBoxContainer.new()
	c_filter_row.add_theme_constant_override("separation", 6)
	craft_page.add_child(c_filter_row)

	for cspec in [
		["all", "Все рецепты"],
		["camp", "Походные"],
		["hearth", "Очаг"],
		["bakery", "Пекарня"],
		["herbalist", "Лечебная"],
		["cauldron", "✦ Котёл"],
	]:
		var cbtn := _make_compact_tab_btn(str(cspec[1]), "", 14, Vector2(80, 38), 14)
		var ckey := str(cspec[0])
		cbtn.pressed.connect(func() -> void:
			_craft_filter = ckey
			_refresh_craft(true)
		)
		c_filter_row.add_child(cbtn)
		_craft_filter_btns[ckey] = cbtn

	var c_sp := Control.new()
	c_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_filter_row.add_child(c_sp)

	var c_tip := PopuhovoTheme.make_label("★ +2% Короны за 1-е блюдо", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	c_filter_row.add_child(c_tip)

	_craft_scroll = ScrollContainer.new()
	_craft_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_craft_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	craft_page.add_child(_craft_scroll)

	_craft_grid = GridContainer.new()
	_craft_grid.columns = 2
	_craft_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_grid.add_theme_constant_override("h_separation", 12)
	_craft_grid.add_theme_constant_override("v_separation", 10)
	PopuhovoTheme.add_scroll_child(_craft_scroll, _craft_grid, 10)

	_craft_footer = HBoxContainer.new()
	_craft_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	_craft_footer.add_theme_constant_override("separation", 10)
	craft_page.add_child(_craft_footer)

	var craft_scroll_hint := PopuhovoTheme.make_label("Листай рецепты колёсиком, трекпадом, ↑/↓ или кнопками справа", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	craft_scroll_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_craft_footer.add_child(craft_scroll_hint)

	var craft_nav: Dictionary = _make_scroll_nav_bar(
		_craft_scroll,
		"▲",
		"▼",
		"Пролистать рецепты вверх",
		"Пролистать рецепты вниз",
		Vector2(42, 32),
		260,
		15
	)
	var craft_nav_box: Control = craft_nav.get("box", null) as Control
	if craft_nav_box != null:
		_craft_footer.add_child(craft_nav_box)

	_cauldron_panel = CauldronMixPanel.new()
	_cauldron_panel.name = "CauldronMixPanel"
	_cauldron_panel.visible = false
	_cauldron_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cauldron_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cauldron_panel.brewed.connect(func(_res: Dictionary) -> void:
		_refresh_basket()
		if _craft_mastery_lbl != null:
			_craft_mastery_lbl.text = "Опыты: %d/4 · Рецепты: %d/%d ★" % [FluffSystem.discovered_cauldron_combos.size(), FluffSystem.crafted_recipes.size(), DataRegistry.recipes.size()]
	)
	craft_page.add_child(_cauldron_panel)
	_tab_pages.append(craft_page)

	# Page 2: World Atlas (10 illustrated zone maps + cozy parchment «Путеводитель по краю»)
	var map_page := VBoxContainer.new()
	map_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_page.add_theme_constant_override("separation", 6)
	pages_holder.add_child(map_page)

	_map_zone_row = HBoxContainer.new()
	_map_zone_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_map_zone_row.add_theme_constant_override("separation", 5)
	map_page.add_child(_map_zone_row)
	for zspec: Dictionary in MAP_ZONE_SPECS:
		var zid: String = str(zspec["id"])
		var zbtn: Button = _make_map_zone_pill_btn(str(zspec["title"]))
		zbtn.pressed.connect(func() -> void: _select_map_zone(zid))
		_map_zone_row.add_child(zbtn)
		_map_zone_btns[zid] = zbtn

	_map_body = HBoxContainer.new()
	_map_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_body.add_theme_constant_override("separation", 12)
	_map_body.resized.connect(_sync_map_aspect_layout)
	map_page.add_child(_map_body)

	# Left: Tight-hugging carved dark-oak cartography frame around the illustrated map (0px brown pillarbox!)
	_map_aspect = AspectRatioContainer.new()
	_map_aspect.ratio = _map_tex_aspect
	_map_aspect.alignment_horizontal = AspectRatioContainer.ALIGNMENT_CENTER
	_map_aspect.alignment_vertical = AspectRatioContainer.ALIGNMENT_CENTER
	_map_aspect.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_map_aspect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_aspect.custom_minimum_size = Vector2(636.0, 0.0)
	_map_body.add_child(_map_aspect)

	var map_frame := PanelContainer.new()
	map_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 12))
	_map_aspect.add_child(map_frame)

	var map_stack := Control.new()
	map_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_stack.clip_contents = true
	map_frame.add_child(map_stack)

	_map_bg_canvas = MapBackdropCanvas.new()
	_map_bg_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_bg_canvas.illustrated_map_tex = load(ILLUSTRATED_MAP_PATH) if ResourceLoader.exists(ILLUSTRATED_MAP_PATH) else null
	_map_bg_canvas.meadow_tex = load(MEADOW_TILE_PATH)
	_map_bg_canvas.paths_tex = load(PATHS_OVERLAY_PATH)
	map_stack.add_child(_map_bg_canvas)

	_map_fog_rect = ColorRect.new()
	_map_fog_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_fog_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_fog_rect.color = Color.WHITE
	if ResourceLoader.exists("res://shaders/map_fog.gdshader"):
		var fog_mat := ShaderMaterial.new()
		fog_mat.shader = load("res://shaders/map_fog.gdshader") as Shader
		_map_fog_rect.material = fog_mat
	map_stack.add_child(_map_fog_rect)

	_map_canvas = VillageMapCanvas.new()
	_map_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_canvas.illustrated_map_tex = _map_bg_canvas.illustrated_map_tex
	_map_canvas.meadow_tex = _map_bg_canvas.meadow_tex
	_map_canvas.paths_tex = _map_bg_canvas.paths_tex
	_map_canvas.pin_selected.connect(_on_map_pin_selected)
	_map_canvas.pin_teleport_requested.connect(_teleport_to_map_pin)
	map_stack.add_child(_map_canvas)

	# Right: Cozy Royal Parchment «Путеводитель по краю» Zone Legend Card
	var legend_card := PanelContainer.new()
	legend_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legend_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	legend_card.custom_minimum_size = Vector2(304.0, 0.0)
	var legend_sb := StyleBoxFlat.new()
	legend_sb.bg_color = Color("#FBF3DE")
	legend_sb.border_color = Color("#9E6E28")
	legend_sb.set_border_width_all(2)
	legend_sb.set_corner_radius_all(8)
	legend_sb.content_margin_left = 12
	legend_sb.content_margin_right = 12
	legend_sb.content_margin_top = 10
	legend_sb.content_margin_bottom = 10
	legend_sb.shadow_color = Color(0.20, 0.11, 0.03, 0.16)
	legend_sb.shadow_size = 3
	legend_card.add_theme_stylebox_override("panel", legend_sb)
	_map_body.add_child(legend_card)

	var legend_vbox := VBoxContainer.new()
	legend_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legend_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	legend_vbox.add_theme_constant_override("separation", 7)
	legend_card.add_child(legend_vbox)

	# Dark-wood header plaque
	var leg_plaque := PanelContainer.new()
	leg_plaque.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lp_sb := StyleBoxFlat.new()
	lp_sb.bg_color = Color("#462814")
	lp_sb.border_color = Color("#D4A446")
	lp_sb.set_border_width_all(2)
	lp_sb.set_corner_radius_all(6)
	lp_sb.content_margin_left = 10
	lp_sb.content_margin_right = 10
	lp_sb.content_margin_top = 6
	lp_sb.content_margin_bottom = 7
	leg_plaque.add_theme_stylebox_override("panel", lp_sb)
	legend_vbox.add_child(leg_plaque)

	var lp_col := VBoxContainer.new()
	lp_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lp_col.add_theme_constant_override("separation", 1)
	leg_plaque.add_child(lp_col)

	var leg_eyebrow := PopuhovoTheme.make_label("✦ Путеводитель по краю", 10, Color("#F2CF78"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	lp_col.add_child(leg_eyebrow)

	_map_legend_title_lbl = PopuhovoTheme.make_label("Попухово", 15, Color("#FFF8E4"), HORIZONTAL_ALIGNMENT_LEFT, true)
	_map_legend_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lp_col.add_child(_map_legend_title_lbl)

	# Unlock / Current Location Badge
	var badge_row := HBoxContainer.new()
	badge_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	legend_vbox.add_child(badge_row)

	_map_legend_badge = PanelContainer.new()
	badge_row.add_child(_map_legend_badge)

	_map_legend_badge_lbl = PopuhovoTheme.make_label("★ Ты сейчас здесь", 11, Color("#215724"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_map_legend_badge.add_child(_map_legend_badge_lbl)

	# Atmospheric 2-3 line Russian zone description
	_map_legend_lore_lbl = PopuhovoTheme.make_label("", 12, Color("#4D3219"), HORIZONTAL_ALIGNMENT_LEFT)
	_map_legend_lore_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_legend_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_legend_lore_lbl.add_theme_constant_override("line_spacing", 1)
	legend_vbox.add_child(_map_legend_lore_lbl)

	# Warm divider
	var leg_div := ColorRect.new()
	leg_div.custom_minimum_size = Vector2(0.0, 1.0)
	leg_div.color = Color(0.62, 0.43, 0.16, 0.35)
	legend_vbox.add_child(leg_div)

	# Landmarks section header
	var lm_hdr := HBoxContainer.new()
	lm_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	lm_hdr.add_theme_constant_override("separation", 6)
	legend_vbox.add_child(lm_hdr)

	var lm_title := PopuhovoTheme.make_label("Ориентиры на карте", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	lm_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm_hdr.add_child(lm_title)

	_map_landmarks_count_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	lm_hdr.add_child(_map_landmarks_count_lbl)

	# Scrollable clickable landmarks list
	var lm_well := PanelContainer.new()
	lm_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lm_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var lmw_sb := StyleBoxFlat.new()
	lmw_sb.bg_color = Color(0.945, 0.900, 0.796, 0.72)
	lmw_sb.border_color = Color(0.68, 0.49, 0.22, 0.45)
	lmw_sb.set_border_width_all(1)
	lmw_sb.set_corner_radius_all(6)
	lmw_sb.content_margin_left = 5
	lmw_sb.content_margin_right = 3
	lmw_sb.content_margin_top = 5
	lmw_sb.content_margin_bottom = 5
	lm_well.add_theme_stylebox_override("panel", lmw_sb)
	legend_vbox.add_child(lm_well)

	_map_landmarks_scroll = ScrollContainer.new()
	_map_landmarks_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_landmarks_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_landmarks_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_map_landmarks_scroll, 6)
	lm_well.add_child(_map_landmarks_scroll)

	_map_landmarks_vbox = VBoxContainer.new()
	_map_landmarks_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_landmarks_vbox.add_theme_constant_override("separation", 3)
	PopuhovoTheme.add_scroll_child(_map_landmarks_scroll, _map_landmarks_vbox, 4)

	_map_footer = HBoxContainer.new()
	_map_footer.add_theme_constant_override("separation", 10)
	map_page.add_child(_map_footer)

	_map_hint_lbl = PopuhovoTheme.make_label("Медальон с попушком — где ты сейчас · Наведи на метку для подсветки", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_map_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_footer.add_child(_map_hint_lbl)

	_map_mail_btn = PopuhovoTheme.make_button(DataRegistry.loc("JOURNAL_BTN_POSTBOX"), "", 14, Vector2(146, 40), 28)
	_map_mail_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_map_mail_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.mailbox_requested.emit()
	)
	_map_footer.add_child(_map_mail_btn)

	_map_travel_btn = PopuhovoTheme.make_button(DataRegistry.loc("MAP_BTN_FAST_TRAVEL"), "", 14, Vector2(192, 40), 28)
	_map_travel_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_map_travel_btn.pressed.connect(_trigger_map_fast_travel)
	_map_footer.add_child(_map_travel_btn)

	# Locked placeholder shown if TAB_MAP is forced open before Swamp Master gifts the map
	_map_locked_card = PanelContainer.new()
	_map_locked_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_locked_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_locked_card.visible = false
	_map_locked_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_map_locked_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(36, 30))
	map_page.add_child(_map_locked_card)

	var ml_center := CenterContainer.new()
	ml_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ml_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_locked_card.add_child(ml_center)

	var ml_vb := VBoxContainer.new()
	ml_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ml_vb.add_theme_constant_override("separation", 12)
	ml_vb.custom_minimum_size = Vector2(560.0, 0.0)
	ml_center.add_child(ml_vb)

	var ml_ico := TextureRect.new()
	var ml_ico_p: String = "%sicon_journal.png" % PopuhovoTheme.UI_DIR
	if ResourceLoader.exists(ml_ico_p):
		ml_ico.texture = load(ml_ico_p) as Texture2D
	ml_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ml_ico.custom_minimum_size = Vector2(48, 48)
	ml_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ml_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ml_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ml_vb.add_child(ml_ico)

	var ml_title := PopuhovoTheme.make_label("◆ Карта долины ещё не получена", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	ml_vb.add_child(ml_title)

	_map_locked_hint_lbl = PopuhovoTheme.make_label(_get_valley_map_lock_hint(), 16, Color("#563616"), HORIZONTAL_ALIGNMENT_CENTER)
	_map_locked_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml_vb.add_child(_map_locked_hint_lbl)

	var ml_note := PopuhovoTheme.make_label("Как только Хозяин Болот подарит тебе Карту долины, на ней сами начнут открываться все тропинки, гнёздышки и ориентиры, где ты побываешь!", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	ml_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ml_vb.add_child(ml_note)

	if _sync_map_lock_state():
		_sync_map_to_current_zone()
	_tab_pages.append(map_page)

	# Page 3: Villagers Almanac
	var folk_page := VBoxContainer.new()
	folk_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	folk_page.add_theme_constant_override("separation", 6)
	pages_holder.add_child(folk_page)

	var folk_top_row := HBoxContainer.new()
	folk_top_row.alignment = BoxContainer.ALIGNMENT_CENTER
	folk_top_row.add_theme_constant_override("separation", 10)
	folk_page.add_child(folk_top_row)

	_folk_date_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_folk_date_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folk_top_row.add_child(_folk_date_lbl)

	var folk_cal_btn := _make_compact_tab_btn("Календарь и ДР [K]", "", 14, Vector2(184, 36), 14)
	folk_cal_btn.tooltip_text = "Открыть Календарь праздников и дней рождения Попухово [K]"
	folk_cal_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.calendar_requested.emit(0)
	)
	folk_top_row.add_child(folk_cal_btn)

	_folk_scroll = ScrollContainer.new()
	_folk_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_folk_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	folk_page.add_child(_folk_scroll)

	_folk_grid = GridContainer.new()
	_folk_grid.columns = 2
	_folk_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_folk_grid.add_theme_constant_override("h_separation", 16)
	_folk_grid.add_theme_constant_override("v_separation", 14)
	PopuhovoTheme.add_scroll_child(_folk_scroll, _folk_grid, 10)

	var folk_footer := HBoxContainer.new()
	folk_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	folk_footer.add_theme_constant_override("separation", 10)
	folk_page.add_child(folk_footer)

	var folk_hint := PopuhovoTheme.make_label("Альманах жителей Попухово · листай колёсиком, трекпадом, ↑/↓ или кнопками", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	folk_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folk_footer.add_child(folk_hint)

	var folk_nav: Dictionary = _make_scroll_nav_bar(
		_folk_scroll,
		"▲",
		"▼",
		"Пролистать альманах вверх",
		"Пролистать альманах вниз",
		Vector2(42, 32),
		260,
		15
	)
	var folk_nav_box: Control = folk_nav.get("box", null) as Control
	if folk_nav_box != null:
		folk_footer.add_child(folk_nav_box)
	_tab_pages.append(folk_page)

	# Page 4: Story Chapters & Visual Novel Choice Tree
	var chapters_page := VBoxContainer.new()
	chapters_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	chapters_page.add_theme_constant_override("separation", 6)
	pages_holder.add_child(chapters_page)

	_chapters_subtab_row = HBoxContainer.new()
	_chapters_subtab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_chapters_subtab_row.add_theme_constant_override("separation", 8)
	chapters_page.add_child(_chapters_subtab_row)

	var subtab_arcs_btn := _make_compact_tab_btn("★ Главы сюжета", "", 13, Vector2(174, 38), 12)
	subtab_arcs_btn.pressed.connect(set_chapters_subtab.bind(CHAPTERS_SUBTAB_ARCS))
	_chapters_subtab_row.add_child(subtab_arcs_btn)
	_chapters_subtab_btns.append(subtab_arcs_btn)

	var subtab_side_btn := _make_compact_tab_btn("○ Дополнительные", "", 13, Vector2(182, 38), 12)
	subtab_side_btn.visible = false
	subtab_side_btn.pressed.connect(func() -> void: _switch_tab(TAB_QUESTS, true))
	_chapters_subtab_row.add_child(subtab_side_btn)
	_chapters_subtab_btns.append(subtab_side_btn)

	var subtab_vn_btn := _make_compact_tab_btn("✦ Выборы и Судьбы", "", 13, Vector2(190, 38), 12)
	subtab_vn_btn.pressed.connect(set_chapters_subtab.bind(CHAPTERS_SUBTAB_VN))
	_chapters_subtab_row.add_child(subtab_vn_btn)
	_chapters_subtab_btns.append(subtab_vn_btn)

	var ch_sub_sp := Control.new()
	ch_sub_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chapters_subtab_row.add_child(ch_sub_sp)

	_chapters_vn_status_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_chapters_vn_status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_chapters_subtab_row.add_child(_chapters_vn_status_lbl)

	_chapters_scroll = ScrollContainer.new()
	_chapters_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chapters_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chapters_page.add_child(_chapters_scroll)

	_chapters_vbox = VBoxContainer.new()
	_chapters_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chapters_vbox.add_theme_constant_override("separation", 12)
	PopuhovoTheme.add_scroll_child(_chapters_scroll, _chapters_vbox, 10)

	_vn_scroll = ScrollContainer.new()
	_vn_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_vn_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_vn_scroll.visible = false
	chapters_page.add_child(_vn_scroll)

	_vn_vbox = VBoxContainer.new()
	_vn_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vn_vbox.add_theme_constant_override("separation", 10)
	PopuhovoTheme.add_scroll_child(_vn_scroll, _vn_vbox, 10)

	var chapters_footer := HBoxContainer.new()
	chapters_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	chapters_footer.add_theme_constant_override("separation", 10)
	chapters_page.add_child(chapters_footer)

	_chapters_hint_lbl = PopuhovoTheme.make_label("Поручения, главы и задания · листай колёсиком, трекпадом, ↑/↓ или кнопками", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_chapters_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapters_footer.add_child(_chapters_hint_lbl)

	var chapters_nav: Dictionary = _make_scroll_nav_bar(
		_chapters_scroll,
		"▲",
		"▼",
		"Пролистать главы вверх",
		"Пролистать главы вниз",
		Vector2(42, 32),
		260,
		15
	)
	_chapters_nav_box = chapters_nav.get("box", null) as Control
	if _chapters_nav_box != null:
		chapters_footer.add_child(_chapters_nav_box)

	var vn_nav: Dictionary = _make_scroll_nav_bar(
		_vn_scroll,
		"▲",
		"▼",
		"Пролистать древо решений вверх",
		"Пролистать древо решений вниз",
		Vector2(42, 32),
		260,
		15
	)
	_vn_nav_box = vn_nav.get("box", null) as Control
	if _vn_nav_box != null:
		_vn_nav_box.visible = false
		chapters_footer.add_child(_vn_nav_box)

	_update_chapters_subtab_ui()
	_tab_pages.append(chapters_page)

	# Page 5: Interactive Holographic Popushok Pass ("Пухо-паспорт")
	var pass_page := HBoxContainer.new()
	pass_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	pass_page.add_theme_constant_override("separation", 18)
	pages_holder.add_child(pass_page)

	var pass_stage := PanelContainer.new()
	pass_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pass_stage.custom_minimum_size = Vector2(436, 488)
	pass_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pass_stage.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 12))
	pass_page.add_child(pass_stage)

	var pass_velvet := PanelContainer.new()
	pass_velvet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_velvet.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var stage_sb := StyleBoxFlat.new()
	stage_sb.bg_color = Color("1a120d")
	stage_sb.set_corner_radius_all(8)
	stage_sb.set_border_width_all(1)
	stage_sb.border_color = Color("4a321e")
	stage_sb.content_margin_left = 4
	stage_sb.content_margin_right = 4
	stage_sb.content_margin_top = 2
	stage_sb.content_margin_bottom = 2
	pass_velvet.add_theme_stylebox_override("panel", stage_sb)
	pass_stage.add_child(pass_velvet)

	var stage_center := CenterContainer.new()
	stage_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pass_velvet.add_child(stage_center)

	_holo_pass = HoloPassCard.new()
	stage_center.add_child(_holo_pass)

	var pass_info_card := PanelContainer.new()
	pass_info_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_info_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pass_info_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	pass_page.add_child(pass_info_card)

	var p_col := VBoxContainer.new()
	p_col.add_theme_constant_override("separation", 8)
	pass_info_card.add_child(p_col)

	p_col.add_child(PopuhovoTheme.make_label("Королевская грамота", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var p_sub := PopuhovoTheme.make_label("Волшебная голографическая грамота жителя Попухово. На свету переливается радужным куполом и пыльцой, а при наклоне влево открывает тайную сторону Волшебных болот.", 14, PopuhovoTheme.INK_MUTED)
	p_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_col.add_child(p_sub)

	_pass_summary = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK)
	_pass_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_col.add_child(_pass_summary)

	var p_sp := Control.new()
	p_sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p_col.add_child(p_sp)

	var btn_grid := GridContainer.new()
	btn_grid.columns = 2
	btn_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_grid.add_theme_constant_override("h_separation", 10)
	btn_grid.add_theme_constant_override("v_separation", 8)
	p_col.add_child(btn_grid)

	_pass_demo_btn = PopuhovoTheme.make_button(DataRegistry.loc("PASS_BTN_PAUSE"), "", 14, Vector2(180, 40), 28)
	_pass_demo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pass_demo_btn.pressed.connect(func() -> void:
		if _holo_pass == null:
			return
		_holo_pass.set_demo_playing(not _holo_pass.demo_playing)
		_refresh_pass_panel()
	)
	btn_grid.add_child(_pass_demo_btn)

	_pass_flip_btn = PopuhovoTheme.make_button(DataRegistry.loc("PASS_BTN_FLIP"), "", 14, Vector2(180, 40), 28)
	_pass_flip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pass_flip_btn.pressed.connect(func() -> void:
		if _holo_pass == null:
			return
		_holo_pass.set_force_night(not _holo_pass.force_night)
		_refresh_pass_panel()
	)
	btn_grid.add_child(_pass_flip_btn)

	var pass_wardrobe_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_OPEN_FROM_PASS"), "", 14, Vector2(180, 40), 28)
	pass_wardrobe_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_wardrobe_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.salon_wardrobe_requested.emit()
	)
	btn_grid.add_child(pass_wardrobe_btn)

	var pass_album_btn := PopuhovoTheme.make_button(DataRegistry.loc("HUD_BTN_ALBUM"), "", 14, Vector2(180, 40), 28)
	pass_album_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_album_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.album_requested.emit()
	)
	btn_grid.add_child(pass_album_btn)

	var pass_photo_btn := PopuhovoTheme.make_button("%s [P]" % DataRegistry.loc("HUD_BTN_PHOTO"), "", 14, Vector2(220, 40), 28)
	pass_photo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_photo_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.photo_mode_requested.emit()
	)
	p_col.add_child(pass_photo_btn)

	var p_hint := PopuhovoTheme.make_label(DataRegistry.loc("PASS_HINT"), 13, PopuhovoTheme.INK_MUTED)
	p_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_col.add_child(p_hint)

	_tab_pages.append(pass_page)

	# Page 6: Personal Resident Story Arcs ("Истории")
	var stories_page := VBoxContainer.new()
	stories_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	stories_page.add_theme_constant_override("separation", 10)
	pages_holder.add_child(stories_page)

	var stories_banner := PanelContainer.new()
	stories_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stories_banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 12))
	stories_page.add_child(stories_banner)

	var sb_row := HBoxContainer.new()
	sb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sb_row.add_theme_constant_override("separation", 12)
	stories_banner.add_child(sb_row)

	var sb_slot := PanelContainer.new()
	sb_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sb_slot.custom_minimum_size = Vector2(38, 38)
	sb_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sb_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	sb_row.add_child(sb_slot)

	var sb_ico := TextureRect.new()
	sb_ico.texture = TEX_VN_WISDOM
	sb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sb_ico.custom_minimum_size = Vector2(24, 24)
	sb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sb_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sb_slot.add_child(sb_ico)

	_stories_progress_lbl = PopuhovoTheme.make_label("Личные истории друзей · Завершено: 0 / 5", 17, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_stories_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stories_progress_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.94))
	_stories_progress_lbl.add_theme_constant_override("outline_size", 1)
	sb_row.add_child(_stories_progress_lbl)

	var souv_pill := PanelContainer.new()
	souv_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sp_pill_sb := StyleBoxFlat.new()
	sp_pill_sb.bg_color = Color(0.24, 0.14, 0.06, 0.92)
	sp_pill_sb.border_color = Color("#d8a33a")
	sp_pill_sb.set_border_width_all(1)
	sp_pill_sb.set_corner_radius_all(7)
	sp_pill_sb.content_margin_left = 10
	sp_pill_sb.content_margin_right = 12
	sp_pill_sb.content_margin_top = 5
	sp_pill_sb.content_margin_bottom = 5
	souv_pill.add_theme_stylebox_override("panel", sp_pill_sb)
	sb_row.add_child(souv_pill)

	var souv_row := HBoxContainer.new()
	souv_row.alignment = BoxContainer.ALIGNMENT_CENTER
	souv_row.add_theme_constant_override("separation", 6)
	souv_pill.add_child(souv_row)

	var souv_ico := TextureRect.new()
	souv_ico.texture = TEX_STAR_TROPHY
	souv_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	souv_ico.custom_minimum_size = Vector2(20, 20)
	souv_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	souv_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	souv_row.add_child(souv_ico)

	_stories_souvenirs_lbl = PopuhovoTheme.make_label("Получено сувениров: 0 / 5", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_stories_souvenirs_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.92))
	_stories_souvenirs_lbl.add_theme_constant_override("outline_size", 1)
	souv_row.add_child(_stories_souvenirs_lbl)

	_stories_scroll = ScrollContainer.new()
	_stories_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stories_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stories_page.add_child(_stories_scroll)

	_stories_vbox = VBoxContainer.new()
	_stories_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stories_vbox.add_theme_constant_override("separation", 12)
	PopuhovoTheme.add_scroll_child(_stories_scroll, _stories_vbox, 10)

	var stories_footer := HBoxContainer.new()
	stories_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	stories_footer.add_theme_constant_override("separation", 10)
	stories_page.add_child(stories_footer)

	var stories_hint := PopuhovoTheme.make_label("Личные истории жителей (3 главы каждая) · за финал вручается памятный сувенир и +4 радужные пуговки", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	stories_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stories_footer.add_child(stories_hint)

	var stories_nav: Dictionary = _make_scroll_nav_bar(
		_stories_scroll,
		"▲",
		"▼",
		"Пролистать личные истории вверх",
		"Пролистать личные истории вниз",
		Vector2(42, 32),
		260,
		15
	)
	var stories_nav_box: Control = stories_nav.get("box", null) as Control
	if stories_nav_box != null:
		stories_footer.add_child(stories_nav_box)

	_tab_pages.append(stories_page)

	# Page 7: Dedicated Color-Coded Quests List ("Задания")
	var quests_page := VBoxContainer.new()
	quests_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	quests_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(quests_page)

	var q_legend_bar := PanelContainer.new()
	q_legend_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ql_sb := StyleBoxFlat.new()
	ql_sb.bg_color = Color("#FAF3E2")
	ql_sb.border_color = Color("#B89356")
	ql_sb.set_border_width_all(1)
	ql_sb.set_corner_radius_all(8)
	ql_sb.content_margin_left = 12
	ql_sb.content_margin_right = 12
	ql_sb.content_margin_top = 6
	ql_sb.content_margin_bottom = 6
	q_legend_bar.add_theme_stylebox_override("panel", ql_sb)
	quests_page.add_child(q_legend_bar)

	var ql_row := HBoxContainer.new()
	ql_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ql_row.add_theme_constant_override("separation", 8)
	q_legend_bar.add_child(ql_row)

	ql_row.add_child(_make_quest_legend_pill("● Зелёный — сюжетные", Color("#2A7B47"), Color("#FFFDF5")))
	var ql_sep := PopuhovoTheme.make_label("● Цветные — вспомогательные:", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	ql_row.add_child(ql_sep)
	ql_row.add_child(_make_quest_legend_pill("Дружба", Color("#C85A78"), Color("#FFFDF8")))
	ql_row.add_child(_make_quest_legend_pill("Кухня и сбор", Color("#C88A24"), Color("#FFFDF8")))
	ql_row.add_child(_make_quest_legend_pill("Забота и уют", Color("#3E82B8"), Color("#FFFDF8")))
	ql_row.add_child(_make_quest_legend_pill("Тайны", Color("#7D5AB5"), Color("#FFFDF8")))

	var ql_sp := Control.new()
	ql_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ql_row.add_child(ql_sp)

	_quests_summary_lbl = PopuhovoTheme.make_label("", 13, Color("#563616"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	ql_row.add_child(_quests_summary_lbl)

	_quests_scroll = ScrollContainer.new()
	_quests_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quests_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	quests_page.add_child(_quests_scroll)

	_quests_vbox = VBoxContainer.new()
	_quests_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quests_vbox.add_theme_constant_override("separation", 10)
	PopuhovoTheme.add_scroll_child(_quests_scroll, _quests_vbox, 10)

	var quests_footer := HBoxContainer.new()
	quests_footer.alignment = BoxContainer.ALIGNMENT_CENTER
	quests_footer.add_theme_constant_override("separation", 10)
	quests_page.add_child(quests_footer)

	var quests_hint := PopuhovoTheme.make_label("Зелёные карточки — основной сюжет · цветные — добрые поручения и тайны долины", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	quests_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quests_footer.add_child(quests_hint)

	var quests_nav: Dictionary = _make_scroll_nav_bar(
		_quests_scroll,
		"▲",
		"▼",
		"Пролистать задания вверх",
		"Пролистать задания вниз",
		Vector2(42, 32),
		260,
		15
	)
	var quests_nav_box: Control = quests_nav.get("box", null) as Control
	if quests_nav_box != null:
		quests_footer.add_child(quests_nav_box)

	_tab_pages.append(quests_page)

	_switch_tab(0)


func _load_map_nests() -> void:
	var map_data := DataRegistry.load_map("popuhovo_village")
	var ts := float(map_data.get("tile_size", 16))
	_map_pixel_size = Vector2(float(map_data.get("width", 104)) * ts, float(map_data.get("height", 72)) * ts)
	_map_canvas.map_pixel_size = _map_pixel_size
	var label_by_id := {
		"royal": "Будущее гнёздышко",
		"kindergarten": "Садик Гнездюха",
		"stump_bakery": "Пекарня в дупле",
		"herbalist": "Гриб-лечебная",
		"post": "Гнездо-почта",
		"pumpkin": "Тыквенный погреб",
		"burrow": "Мшистая нора",
	}
	_map_canvas.nest_items.clear()
	_map_canvas.all_pins.clear()
	var nest_offsets := {
		"kindergarten": Vector2(-20, -50),
		"royal": Vector2(22, -24),
		"stump_bakery": Vector2(20, -24),
		"herbalist": Vector2(-12, 12),
		"post": Vector2(-28, 12),
		"pumpkin": Vector2(0, 12),
		"burrow": Vector2(22, 12),
	}
	for nd in map_data.get("nests", []):
		var variant := str(nd.get("variant", "royal"))
		var fname := str(PopuhovoVillageScene.NEST_PATHS.get(variant, "nest_royal_snezhik.png"))
		var tex := load("%s%s" % [PopuhovoVillageScene.NEST_DIR, fname])
		var nid := str(nd.get("id", variant))
		var pin_d := {
			"id": nid,
			"tex": tex,
			"pos": Vector2(float(nd["x"]), float(nd["y"])),
			"label": str(label_by_id.get(nid, nid)),
			"kind": "nest",
			"offset": nest_offsets.get(nid, Vector2(0, 10)),
		}
		_map_canvas.nest_items.append(pin_d)
		_map_canvas.all_pins.append(pin_d)
	var lm_labels := {
		"altar_puhaltar": "Пухалтарь",
		"stage_teatralnaya": "Театр · Пухраоке",
		"magic_pond_shore": "Волшебный пруд",
		"barrier_edge": "Барьер болот",
		"bramble_hollow": "Терновник",
		"school_class": "Лесной класс",
		"school_house": "Школа Попухово",
		"hot_spring": "Тёплый источник",
		"puhdyuna_sandbox": "Пухдюна",
		"magic_greenhouse": "Оранжерея",
		"salon_puhmuh": "Пухосалон",
		"spirit_wigwam": "Вигвам духов",
		"crystal_shore_gate": "Хрустальная арка",
		"bramble_thicket_gate": "Терновая арка",
		"magic_marshes_gate": "Арка Болот",
		"snow_peaks_gate": "Ледяная арка",
		"dragon_castle_gate": "Проход Ларна",
		"underground_dungeon_gate": "Подземное Попухово",
	}
	var lm_offsets := {
		"school_class": Vector2(24, -22),
		"school_house": Vector2(-18, 12),
		"altar_puhaltar": Vector2(0, 10),
		"spirit_wigwam": Vector2(0, 10),
		"hot_spring": Vector2(0, 10),
		"magic_marshes_gate": Vector2(-22, 10),
		"snow_peaks_gate": Vector2(-10, 16),
		"dragon_castle_gate": Vector2(18, 14),
		"underground_dungeon_gate": Vector2(0, 14),
		"barrier_edge": Vector2(10, 10),
		"stage_teatralnaya": Vector2(-10, 10),
		"salon_puhmuh": Vector2(-14, 12),
		"puhdyuna_sandbox": Vector2(12, 10),
		"magic_greenhouse": Vector2(0, 12),
		"magic_pond_shore": Vector2(6, 12),
		"crystal_shore_gate": Vector2(-34, -22),
		"bramble_thicket_gate": Vector2(-34, -24),
		"bramble_hollow": Vector2(-18, 10),
	}
	var portal_ids := {
		"crystal_shore_gate": true,
		"bramble_thicket_gate": true,
		"magic_marshes_gate": true,
		"snow_peaks_gate": true,
		"dragon_castle_gate": true,
		"underground_dungeon_gate": true,
	}
	_map_canvas.landmark_items.clear()
	for lm in map_data.get("landmarks", []):
		var l_id := str(lm.get("id", ""))
		var sp_rel := str(lm.get("sprite", ""))
		var sp_path := sp_rel if sp_rel.begins_with("res://") else "%s%s" % [PopuhovoVillageScene.NEST_DIR, sp_rel]
		var ltex := load(sp_path) if ResourceLoader.exists(sp_path) else null
		var pin_l := {
			"id": l_id,
			"tex": ltex,
			"pos": Vector2(float(lm["x"]), float(lm["y"])),
			"label": str(lm_labels.get(l_id, l_id)),
			"kind": "portal" if portal_ids.has(l_id) else "landmark",
			"offset": lm_offsets.get(l_id, Vector2(0, 10)),
		}
		_map_canvas.landmark_items.append(pin_l)
		_map_canvas.all_pins.append(pin_l)


func _refresh_map_player_icon() -> void:
	if _map_canvas == null:
		return
	var sp := "trepuh_state" if FluffSystem.is_trepuh_state() else ("player_gold" if FluffSystem.is_gold_crown() else "player_baby")
	var icon_path := PopuhovoTheme.get_portrait_path(sp)
	if ResourceLoader.exists(icon_path):
		_map_canvas.player_icon_tex = load(icon_path)
	_map_canvas.equipped_wardrobe = FluffSystem.equipped_wardrobe.duplicate()
	_map_canvas.queue_redraw()


func _is_map_zone_unlocked(zone_id: String) -> bool:
	return FluffSystem.is_zone_discovered(zone_id)


func _detect_current_zone() -> String:
	var tree := get_tree()
	var root := tree.root if tree != null else null
	if root == null:
		return "village"
	if root.find_child("SchoolClassroomScene", true, false) != null:
		return "village"
	if root.find_child("HumanEdgeScene", true, false) != null:
		return "human_edge"
	if root.find_child("EndlessBurrowsScene", true, false) != null:
		return "endless_burrows"
	if root.find_child("UndergroundDungeonScene", true, false) != null:
		return "underground_dungeon"
	if root.find_child("SnowPeaksScene", true, false) != null:
		return "snow_peaks"
	if root.find_child("DragonCastleScene", true, false) != null:
		return "dragon_castle"
	if root.find_child("RoseKingdomScene", true, false) != null:
		return "rose_kingdom"
	if root.find_child("MagicMarshesScene", true, false) != null:
		return "magic_marshes"
	if root.find_child("BrambleThicketScene", true, false) != null:
		return "bramble_thicket"
	if root.find_child("SeaGrottoScene", true, false) != null:
		return "sea_grotto"
	if root.find_child("CrystalShoreScene", true, false) != null:
		return "crystal_shore"
	return "village"


func _find_zone_player(zone_id: String) -> Node2D:
	var tree := get_tree()
	var root := tree.root if tree != null else null
	if root == null:
		return null
	var scene_name := str({
		"endless_burrows": "EndlessBurrowsScene",
		"underground_dungeon": "UndergroundDungeonScene",
		"crystal_shore": "CrystalShoreScene",
		"sea_grotto": "SeaGrottoScene",
		"bramble_thicket": "BrambleThicketScene",
		"magic_marshes": "MagicMarshesScene",
		"human_edge": "HumanEdgeScene",
		"snow_peaks": "SnowPeaksScene",
		"dragon_castle": "DragonCastleScene",
		"rose_kingdom": "RoseKingdomScene",
	}.get(zone_id, ""))
	if scene_name != "":
		var zone_node := root.find_child(scene_name, true, false)
		if zone_node != null:
			return zone_node.find_child("PlayerPopushok", true, false) as Node2D
		return null
	return root.find_child("PlayerPopushok", true, false) as Node2D


func _make_map_zone_pill_btn(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(0.0, 30.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 11)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_map_zone_tab_style(bg: Color, border: Color, border_w: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _sync_map_aspect_layout() -> void:
	if _map_aspect == null:
		return
	var body_h: float = _map_body.size.y if (_map_body != null and _map_body.size.y > 120.0) else 446.0
	var frame_pad_x: float = 24.0
	var frame_pad_y: float = 24.0
	var inner_h: float = maxf(120.0, body_h - frame_pad_y)
	var inner_w: float = inner_h * maxf(0.5, _map_tex_aspect)
	var outer_w: float = clampf(inner_w + frame_pad_x, 540.0, 646.0)
	var outer_ratio: float = (inner_w + frame_pad_x) / maxf(1.0, inner_h + frame_pad_y)
	_map_aspect.ratio = outer_ratio
	var target_min_w: float = roundf(outer_w)
	if absf(_map_aspect.custom_minimum_size.x - target_min_w) > 1.0:
		_map_aspect.custom_minimum_size = Vector2(target_min_w, 0.0)


func _refresh_map_zone_tabs() -> void:
	var active_sb: StyleBoxFlat = _make_map_zone_tab_style(Color("#5E2436"), Color("#E2B44B"), 2)
	var active_hov_sb: StyleBoxFlat = _make_map_zone_tab_style(Color("#6E2B40"), Color("#F2C862"), 2)
	var norm_sb: StyleBoxFlat = _make_map_zone_tab_style(Color("#F8EED6"), Color("#9E6E28"), 1)
	var hov_sb: StyleBoxFlat = _make_map_zone_tab_style(Color("#FFF7E4"), Color("#C68C2E"), 1)
	var prs_sb: StyleBoxFlat = _make_map_zone_tab_style(Color("#EAD7B2"), Color("#7D4F20"), 1)
	var dis_sb: StyleBoxFlat = _make_map_zone_tab_style(Color(0.89, 0.85, 0.77, 0.72), Color(0.68, 0.59, 0.45, 0.68), 1)

	for zspec: Dictionary in MAP_ZONE_SPECS:
		var zid: String = str(zspec["id"])
		var btn: Button = _map_zone_btns.get(zid, null) as Button
		if btn == null:
			continue
		var unlocked: bool = _is_map_zone_unlocked(zid)
		var is_active: bool = (zid == _active_map_zone)
		btn.disabled = not unlocked
		btn.modulate = Color.WHITE
		if unlocked:
			btn.text = str(zspec["title"])
			var full_t: String = str(zspec.get("full_title", zspec["title"]))
			btn.tooltip_text = full_t
		else:
			btn.text = "◆ " + str(zspec["title"])
			var req_arc: int = int(zspec.get("arc", 1))
			if not FluffSystem.is_gate_unlocked(req_arc):
				btn.tooltip_text = "Откроется в Главе %d — исследуй мир, чтобы открыть карту" % req_arc
			else:
				btn.tooltip_text = "Неизведанный край — найди проход и побывай здесь впервые"
		if is_active:
			btn.add_theme_stylebox_override("normal", active_sb)
			btn.add_theme_stylebox_override("hover", active_hov_sb)
			btn.add_theme_stylebox_override("pressed", active_sb)
			btn.add_theme_stylebox_override("disabled", active_sb)
			btn.add_theme_color_override("font_color", Color("#FFF7DC"))
			btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
			btn.add_theme_color_override("font_pressed_color", Color("#FFF7DC"))
			btn.add_theme_color_override("font_outline_color", Color(0.18, 0.05, 0.07, 0.85))
			btn.add_theme_constant_override("outline_size", 1)
		elif unlocked:
			btn.add_theme_stylebox_override("normal", norm_sb)
			btn.add_theme_stylebox_override("hover", hov_sb)
			btn.add_theme_stylebox_override("pressed", prs_sb)
			btn.add_theme_stylebox_override("disabled", dis_sb)
			btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color("#261004"))
			btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
			btn.add_theme_constant_override("outline_size", 0)
		else:
			btn.add_theme_stylebox_override("normal", dis_sb)
			btn.add_theme_stylebox_override("hover", dis_sb)
			btn.add_theme_stylebox_override("pressed", dis_sb)
			btn.add_theme_stylebox_override("disabled", dis_sb)
			btn.add_theme_color_override("font_disabled_color", Color(0.48, 0.39, 0.30, 0.82))
			btn.add_theme_constant_override("outline_size", 0)


func _refresh_map_legend_card(zone_id: String, is_here: bool) -> void:
	if _map_legend_title_lbl == null or _map_landmarks_vbox == null:
		return
	var z_title: String = zone_id
	var z_arc: int = 1
	for zspec: Dictionary in MAP_ZONE_SPECS:
		if str(zspec["id"]) == zone_id:
			z_title = str(zspec.get("full_title", zspec["title"]))
			z_arc = int(zspec.get("arc", 1))
			break
	_map_legend_title_lbl.text = z_title

	var unlocked: bool = _is_map_zone_unlocked(zone_id)
	var b_sb := StyleBoxFlat.new()
	b_sb.set_border_width_all(1)
	b_sb.set_corner_radius_all(6)
	b_sb.content_margin_left = 9
	b_sb.content_margin_right = 9
	b_sb.content_margin_top = 3
	b_sb.content_margin_bottom = 3
	if is_here:
		b_sb.bg_color = Color("#DFF2D8")
		b_sb.border_color = Color("#5A944C")
		_map_legend_badge_lbl.text = "★ Ты сейчас здесь"
		_map_legend_badge_lbl.add_theme_color_override("font_color", Color("#215724"))
	elif unlocked:
		b_sb.bg_color = Color("#FFF0C4")
		b_sb.border_color = Color("#C98E26")
		_map_legend_badge_lbl.text = "✦ Перелёт доступен"
		_map_legend_badge_lbl.add_theme_color_override("font_color", Color("#6D4108"))
	else:
		b_sb.bg_color = Color("#ECE3D1")
		b_sb.border_color = Color("#B59E7A")
		_map_legend_badge_lbl.text = "◆ Откроется в Главе %d" % z_arc
		_map_legend_badge_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
	_map_legend_badge.add_theme_stylebox_override("panel", b_sb)

	_map_legend_lore_lbl.text = str(MAP_ZONE_LORE.get(zone_id, "Уютный уголок сказочного мира Попухово."))

	for ch: Node in _map_landmarks_vbox.get_children():
		_map_landmarks_vbox.remove_child(ch)
		ch.queue_free()

	var pin_count: int = _map_canvas.all_pins.size() if _map_canvas != null else 0
	var total_count: int = maxi(pin_count, _active_zone_total_pins)
	if _map_landmarks_count_lbl != null:
		_map_landmarks_count_lbl.text = "Открыто: %d / %d" % [pin_count, total_count]

	if _map_canvas == null or _map_canvas.all_pins.is_empty():
		var empty_lbl := PopuhovoTheme.make_label("Пока не открыто ни одного местечка — прогуляйся по краю!", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_map_landmarks_vbox.add_child(empty_lbl)
		return

	var item_norm := StyleBoxFlat.new()
	item_norm.bg_color = Color(0.992, 0.968, 0.905, 0.94)
	item_norm.border_color = Color(0.76, 0.59, 0.34, 0.55)
	item_norm.set_border_width_all(1)
	item_norm.set_corner_radius_all(5)
	item_norm.content_margin_left = 7
	item_norm.content_margin_right = 7
	item_norm.content_margin_top = 4
	item_norm.content_margin_bottom = 4

	var item_hov := StyleBoxFlat.new()
	item_hov.bg_color = Color("#FFF3CC")
	item_hov.border_color = Color("#C98B24")
	item_hov.set_border_width_all(1)
	item_hov.set_corner_radius_all(5)
	item_hov.content_margin_left = 7
	item_hov.content_margin_right = 7
	item_hov.content_margin_top = 4
	item_hov.content_margin_bottom = 4

	var item_prs := StyleBoxFlat.new()
	item_prs.bg_color = Color("#F5DFAA")
	item_prs.border_color = Color("#A86E18")
	item_prs.set_border_width_all(1)
	item_prs.set_corner_radius_all(5)
	item_prs.content_margin_left = 7
	item_prs.content_margin_right = 7
	item_prs.content_margin_top = 4
	item_prs.content_margin_bottom = 4

	var tp_norm := StyleBoxFlat.new()
	tp_norm.bg_color = Color("#FBE6AE")
	tp_norm.border_color = Color("#B87E1E")
	tp_norm.set_border_width_all(1)
	tp_norm.set_corner_radius_all(5)
	tp_norm.content_margin_left = 4
	tp_norm.content_margin_right = 4
	tp_norm.content_margin_top = 2
	tp_norm.content_margin_bottom = 2

	var tp_hov := StyleBoxFlat.new()
	tp_hov.bg_color = Color("#FFE288")
	tp_hov.border_color = Color("#9E6410")
	tp_hov.set_border_width_all(1)
	tp_hov.set_corner_radius_all(5)
	tp_hov.content_margin_left = 4
	tp_hov.content_margin_right = 4
	tp_hov.content_margin_top = 2
	tp_hov.content_margin_bottom = 2

	for i in range(_map_canvas.all_pins.size()):
		var pin: Dictionary = _map_canvas.all_pins[i]
		var pin_idx: int = i
		var pin_id: String = str(pin.get("id", ""))
		var pin_label: String = str(pin.get("label", ""))
		var pin_kind: String = str(pin.get("kind", "landmark"))

		var row_hbox := HBoxContainer.new()
		row_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_hbox.add_theme_constant_override("separation", 4)

		var row_btn := Button.new()
		row_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_btn.custom_minimum_size = Vector2(0.0, 28.0)
		row_btn.focus_mode = Control.FOCUS_NONE
		row_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row_btn.clip_text = true
		row_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		row_btn.add_theme_font_size_override("font_size", 11)
		row_btn.add_theme_stylebox_override("normal", item_norm)
		row_btn.add_theme_stylebox_override("hover", item_hov)
		row_btn.add_theme_stylebox_override("pressed", item_prs)

		var dot_prefix: String = "• "
		var text_col: Color = PopuhovoTheme.INK_DARK
		if pin_kind == "portal":
			dot_prefix = "✦ "
			text_col = Color("#1B6B5A")
			row_btn.text = "%s%s" % [dot_prefix, pin_label]
			row_btn.tooltip_text = "Выбрать «%s» (повторный клик — телепорт)" % pin_label
		elif pin_kind == "nest":
			dot_prefix = "♦ "
			text_col = Color("#8C2E20")
			row_btn.text = "%s%s" % [dot_prefix, pin_label]
			row_btn.tooltip_text = "Выбрать «%s» (повторный клик — телепорт)" % pin_label
		else:
			dot_prefix = "• "
			row_btn.text = "%s%s" % [dot_prefix, pin_label]
			row_btn.tooltip_text = "Выбрать «%s» (повторный клик — телепорт)" % pin_label

		row_btn.add_theme_color_override("font_color", text_col)
		row_btn.add_theme_color_override("font_hover_color", Color("#261004"))
		row_btn.add_theme_color_override("font_pressed_color", Color("#261004"))

		row_btn.mouse_entered.connect(func() -> void:
			if _map_canvas != null:
				_map_canvas.set_external_hover(pin_idx)
		)
		row_btn.mouse_exited.connect(func() -> void:
			if _map_canvas != null and _map_canvas._external_hovered_idx == pin_idx:
				_map_canvas.set_external_hover(-1)
		)
		row_btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			if _map_canvas != null:
				if _map_canvas.get_selected_idx() == pin_idx:
					_teleport_to_map_pin(pin_id)
				else:
					_map_canvas.set_selected_pin(pin_idx)
					_sync_map_selection_ui()
		)
		row_hbox.add_child(row_btn)

		var tp_btn := Button.new()
		tp_btn.text = "✦"
		tp_btn.custom_minimum_size = Vector2(34.0, 28.0)
		tp_btn.focus_mode = Control.FOCUS_NONE
		tp_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tp_btn.tooltip_text = "Телепортироваться: «%s»" % pin_label
		tp_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		tp_btn.add_theme_font_size_override("font_size", 13)
		tp_btn.add_theme_stylebox_override("normal", tp_norm)
		tp_btn.add_theme_stylebox_override("hover", tp_hov)
		tp_btn.add_theme_stylebox_override("pressed", item_prs)
		tp_btn.add_theme_color_override("font_color", Color("#6A3F06"))
		tp_btn.add_theme_color_override("font_hover_color", Color("#3B2002"))
		tp_btn.mouse_entered.connect(func() -> void:
			if _map_canvas != null:
				_map_canvas.set_external_hover(pin_idx)
		)
		tp_btn.mouse_exited.connect(func() -> void:
			if _map_canvas != null and _map_canvas._external_hovered_idx == pin_idx:
				_map_canvas.set_external_hover(-1)
		)
		tp_btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_teleport_to_map_pin(pin_id)
		)
		row_hbox.add_child(tp_btn)

		_map_landmarks_vbox.add_child(row_hbox)

	var remaining: int = total_count - pin_count
	if remaining > 0:
		var rem_lbl := PopuhovoTheme.make_label(
			"Ещё не открыто: %d — прогуляйся по краю, чтобы открыть новые местечки!" % remaining,
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		rem_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rem_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_map_landmarks_vbox.add_child(rem_lbl)

	PopuhovoTheme.set_scroll_children_pass(_map_landmarks_vbox)
	if _map_landmarks_scroll != null:
		_map_landmarks_scroll.scroll_vertical = 0


func _sync_map_to_current_zone() -> void:
	_select_map_zone(_detect_current_zone())


func _select_map_zone(zone_id: String) -> void:
	var target := zone_id if _is_map_zone_unlocked(zone_id) else "village"
	_active_map_zone = target
	_refresh_map_zone_tabs()
	if _map_canvas == null:
		return
	var tex_path := str(MAP_TEXTURES.get(target, ILLUSTRATED_MAP_PATH))
	var map_tex: Texture2D = load(tex_path) if ResourceLoader.exists(tex_path) else null
	var meadow_t: Texture2D = load(MEADOW_TILE_PATH) if target == "village" else null
	var paths_t: Texture2D = load(PATHS_OVERLAY_PATH) if target == "village" else null
	_map_canvas.fallback_zone_id = target
	_map_canvas.illustrated_map_tex = map_tex
	_map_canvas.meadow_tex = meadow_t
	_map_canvas.paths_tex = paths_t
	if _map_bg_canvas != null:
		_map_bg_canvas.fallback_zone_id = target
		_map_bg_canvas.illustrated_map_tex = map_tex
		_map_bg_canvas.meadow_tex = meadow_t
		_map_bg_canvas.paths_tex = paths_t
		_map_bg_canvas.queue_redraw()
	_map_canvas.nest_items.clear()
	_map_canvas.landmark_items.clear()
	_map_canvas.all_pins.clear()
	_map_canvas._hovered_idx = -1
	_map_canvas._external_hovered_idx = -1
	_map_canvas._selected_idx = -1
	_map_pixel_size = WorldMapRegistry.get_zone_map_size(target)
	_map_canvas.map_pixel_size = _map_pixel_size
	var full_pins: Array[Dictionary] = WorldMapRegistry.get_zone_pins(target)
	_active_zone_total_pins = full_pins.size()
	for pin: Dictionary in full_pins:
		var pid: String = str(pin.get("id", ""))
		if not FluffSystem.is_map_spot_discovered(target, pid):
			continue
		if str(pin.get("kind", "landmark")) == "nest":
			_map_canvas.nest_items.append(pin)
		else:
			_map_canvas.landmark_items.append(pin)
		_map_canvas.all_pins.append(pin)
	if map_tex != null:
		var tex_w: float = float(map_tex.get_width())
		var tex_h: float = float(map_tex.get_height())
		_map_tex_aspect = tex_w / maxf(1.0, tex_h) if (tex_w > 0.0 and tex_h > 0.0) else (_map_pixel_size.x / maxf(1.0, _map_pixel_size.y))
	else:
		_map_tex_aspect = _map_pixel_size.x / maxf(1.0, _map_pixel_size.y)
	_sync_map_aspect_layout()
	var cur_zone := _detect_current_zone()
	var is_here := (target == cur_zone)
	_map_canvas.show_player_marker = is_here
	if is_here:
		var zp := _find_zone_player(target)
		if zp != null:
			var ws: Vector2 = WorldMapRegistry.get_zone_world_size(target)
			_map_canvas.player_norm = Vector2(
				clampf(zp.position.x / maxf(1.0, ws.x), 0.0, 1.0),
				clampf(zp.position.y / maxf(1.0, ws.y), 0.0, 1.0)
			)
		elif target != "village":
			_map_canvas.player_norm = Vector2(0.18, 0.54)
	_update_map_fog_uniforms()
	_refresh_map_legend_card(target, is_here)
	_sync_map_selection_ui()
	if _map_mail_btn != null:
		var unread := FluffSystem.get_unread_letter_count()
		_map_mail_btn.text = "%s (%d)" % [DataRegistry.loc("JOURNAL_BTN_POSTBOX"), unread] if unread > 0 else DataRegistry.loc("JOURNAL_BTN_POSTBOX")
	_refresh_map_player_icon()


func _update_map_fog_uniforms() -> void:
	if _map_fog_rect == null or not (_map_fog_rect.material is ShaderMaterial):
		return
	var mat := _map_fog_rect.material as ShaderMaterial
	var reveals: Array[Vector4] = []
	var map_sz: Vector2 = _map_pixel_size
	var discovered_cnt: int = _map_canvas.all_pins.size() if _map_canvas != null else 0
	var all_clear: bool = (_active_zone_total_pins > 0 and discovered_cnt >= _active_zone_total_pins)
	if not all_clear and _map_canvas != null:
		for pin: Dictionary in _map_canvas.all_pins:
			if reveals.size() >= 32:
				break
			var wp: Vector2 = pin.get("pos", Vector2.ZERO) as Vector2
			var uv_x: float = clampf(wp.x / maxf(1.0, map_sz.x), 0.0, 1.0)
			var uv_y: float = clampf(wp.y / maxf(1.0, map_sz.y), 0.0, 1.0)
			var rad: float = float(pin.get("fog_radius", 0.16))
			reveals.append(Vector4(uv_x, uv_y, rad, 0.075))
		if _map_canvas.show_player_marker and reveals.size() < 32:
			reveals.append(Vector4(_map_canvas.player_norm.x, _map_canvas.player_norm.y, 0.11, 0.06))
	var reveal_count: int = reveals.size()
	while reveals.size() < 32:
		reveals.append(Vector4.ZERO)
	mat.set_shader_parameter("u_all_revealed", 1.0 if all_clear else 0.0)
	mat.set_shader_parameter("u_reveal_count", reveal_count)
	mat.set_shader_parameter("u_reveals", reveals)
	mat.set_shader_parameter("u_aspect", _map_tex_aspect)
	mat.set_shader_parameter("u_time", _map_fog_time)


func _on_map_pin_selected(_pin_idx: int) -> void:
	_sync_map_selection_ui()


func _sync_map_selection_ui() -> void:
	var cur_zone := _detect_current_zone()
	var sel_idx: int = _map_canvas.get_selected_idx() if _map_canvas != null else -1
	var has_sel: bool = (_map_canvas != null and sel_idx >= 0 and sel_idx < _map_canvas.all_pins.size())
	var target_full: String = ""
	for zspec_t: Dictionary in MAP_ZONE_SPECS:
		if str(zspec_t["id"]) == _active_map_zone:
			target_full = str(zspec_t.get("full_title", ""))
			break
	if has_sel:
		var sel_pin: Dictionary = _map_canvas.all_pins[sel_idx]
		var sel_label: String = str(sel_pin.get("label", ""))
		if _map_travel_btn != null:
			_map_travel_btn.disabled = false
			_map_travel_btn.text = "✦ Телепортироваться"
			_map_travel_btn.tooltip_text = "Телепортироваться в «%s»" % sel_label
		if _map_hint_lbl != null:
			_map_hint_lbl.text = "Выбрано: «%s» · Нажми «Телепортироваться» или кликни по метке ещё раз" % sel_label
	elif _active_map_zone != cur_zone and FluffSystem.is_zone_discovered(_active_map_zone):
		if _map_travel_btn != null:
			_map_travel_btn.disabled = false
			_map_travel_btn.text = DataRegistry.loc("MAP_BTN_FAST_TRAVEL")
			_map_travel_btn.tooltip_text = "Перелететь в край: «%s»" % WorldMapRegistry.get_zone_title(_active_map_zone)
		if _map_hint_lbl != null:
			_map_hint_lbl.text = "%s · Выбери открытую метку или перелети в этот край" % target_full
	else:
		if _map_travel_btn != null:
			_map_travel_btn.disabled = true
			_map_travel_btn.text = "Выбери метку"
			_map_travel_btn.tooltip_text = "Выбери открытое местечко на карте или справа"
		if _map_hint_lbl != null:
			_map_hint_lbl.text = "Нажми на открытую метку на карте или «✦» справа, чтобы телепортироваться"


func _teleport_to_map_pin(pin_id: String) -> void:
	if pin_id.is_empty():
		return
	if not FluffSystem.is_zone_discovered(_active_map_zone):
		return
	if not FluffSystem.is_map_spot_discovered(_active_map_zone, pin_id):
		return
	var dest_zone: String = _active_map_zone
	_close_journal()
	EventBus.map_teleport_requested.emit(dest_zone, pin_id)


func _trigger_map_fast_travel() -> void:
	var sel_idx: int = _map_canvas.get_selected_idx() if _map_canvas != null else -1
	if _map_canvas != null and sel_idx >= 0 and sel_idx < _map_canvas.all_pins.size():
		var sel_id: String = str(_map_canvas.all_pins[sel_idx].get("id", ""))
		_teleport_to_map_pin(sel_id)
		return
	var cur_zone := _detect_current_zone()
	if _active_map_zone == cur_zone or not FluffSystem.is_zone_discovered(_active_map_zone):
		return
	var dest := _active_map_zone
	_close_journal()
	EventBus.fast_travel_requested.emit(dest)


func _on_map_portal_clicked(pin_id: String) -> void:
	var dest_map := {
		"underground_dungeon_gate": "underground_dungeon",
		"crystal_shore_gate": "crystal_shore",
		"bramble_thicket_gate": "bramble_thicket",
		"magic_marshes_gate": "magic_marshes",
		"human_edge_gate": "human_edge",
		"snow_peaks_gate": "snow_peaks",
		"dragon_castle_gate": "dragon_castle",
		"rose_kingdom_gate": "rose_kingdom",
		"travel_arch": "village",
	}
	var dest := str(dest_map.get(pin_id, ""))
	if pin_id == "travel_arch" and _active_map_zone == "sea_grotto":
		dest = "crystal_shore"
	if dest.is_empty() or dest == _detect_current_zone() or not _is_map_zone_unlocked(dest):
		return
	_close_journal()
	EventBus.fast_travel_requested.emit(dest)


func _populate_remote_zone_pins(zone_id: String) -> void:
	var raw_pins: Array = []
	if zone_id == "crystal_shore":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(70, 229), "label": "Арка в Попухово", "kind": "portal", "offset": Vector2(22, 14)},
			{"id": "wash_tub", "pos": Vector2(200, 136), "label": "Купель у берега", "kind": "landmark", "offset": Vector2(0, -14)},
			{"id": "crystals", "pos": Vector2(358, 141), "label": "Поющие кристаллы", "kind": "landmark", "offset": Vector2(0, -16)},
			{"id": "pier", "pos": Vector2(422, 229), "label": "Причал Мятного попуха", "kind": "nest", "offset": Vector2(0, -14)},
			{"id": "campfire", "pos": Vector2(326, 330), "label": "Костерок у ягод", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "islet", "pos": Vector2(538, 79), "label": "Хрустальные островки", "kind": "landmark", "offset": Vector2(-24, 14)},
		]
	elif zone_id == "sea_grotto":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(76, 224), "label": "Всплыть на берег", "kind": "portal", "offset": Vector2(28, 16)},
			{"id": "pearl_shrine", "pos": Vector2(320, 126), "label": "Перламутровая Раковина", "kind": "landmark", "offset": Vector2(0, -16)},
			{"id": "east_cove", "pos": Vector2(536, 232), "label": "Бухта Ракушечных попушков", "kind": "nest", "offset": Vector2(-34, 16)},
		]
	elif zone_id == "bramble_thicket":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(70, 246), "label": "Арка в Попухово", "kind": "portal", "offset": Vector2(22, 14)},
			{"id": "wash_tub", "pos": Vector2(166, 167), "label": "Лесная купель", "kind": "landmark", "offset": Vector2(0, -14)},
			{"id": "shrine", "pos": Vector2(275, 123), "label": "Святилище колокольчика", "kind": "landmark", "offset": Vector2(0, -15)},
			{"id": "campfire", "pos": Vector2(262, 334), "label": "Костерок Шишечного", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "bridge", "pos": Vector2(365, 246), "label": "Мостик Ягодного попуха", "kind": "nest", "offset": Vector2(0, -14)},
			{"id": "grove", "pos": Vector2(499, 176), "label": "Ягодная рощица", "kind": "landmark", "offset": Vector2(-14, -14)},
			{"id": "moss", "pos": Vector2(550, 321), "label": "Мшистый сон Сонного", "kind": "landmark", "offset": Vector2(-24, 14)},
		]
	elif zone_id == "magic_marshes":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(96, 220), "label": "Арка в Попухово", "kind": "portal", "offset": Vector2(22, 14)},
			{"id": "wash_tub", "pos": Vector2(179, 321), "label": "Тёплая купель", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "campfire", "pos": Vector2(275, 216), "label": "Костерок на кочке", "kind": "landmark", "offset": Vector2(0, -15)},
			{"id": "boardwalk", "pos": Vector2(390, 251), "label": "Гать через протоку", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "swamp_hut", "pos": Vector2(278, 156), "label": "Избушка Хозяина Болот", "kind": "nest", "offset": Vector2(0, -16)},
			{"id": "keeper", "pos": Vector2(476, 272), "label": "Хранитель болот", "kind": "nest", "offset": Vector2(-10, 16)},
			{"id": "shrine", "pos": Vector2(524, 224), "label": "Сердце Ивы", "kind": "landmark", "offset": Vector2(-14, -16)},
		]
	elif zone_id == "snow_peaks":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(77, 211), "label": "Ледяная арка в Попухово", "kind": "portal", "offset": Vector2(26, 14)},
			{"id": "wash_tub", "pos": Vector2(160, 141), "label": "Снежная купель", "kind": "landmark", "offset": Vector2(0, -15)},
			{"id": "crystals", "pos": Vector2(282, 167), "label": "Полянка Сияющей Снежинки", "kind": "nest", "offset": Vector2(18, 16)},
			{"id": "hearth", "pos": Vector2(198, 308), "label": "Кедровый домик и очаг", "kind": "nest", "offset": Vector2(0, 14)},
			{"id": "bridge", "pos": Vector2(371, 242), "label": "Мост через Зеркальное озеро", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "beacon", "pos": Vector2(552, 180), "label": "Маяк Северного сияния", "kind": "landmark", "offset": Vector2(-38, 18)},
		]
	elif zone_id == "dragon_castle":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(96, 224), "label": "Проход Ларна в Попухово", "kind": "portal", "offset": Vector2(26, 16)},
			{"id": "hearth", "pos": Vector2(246, 174), "label": "Камин и книги Ларна", "kind": "nest", "offset": Vector2(0, -16)},
			{"id": "vanity", "pos": Vector2(204, 342), "label": "Пуховка и варенье", "kind": "landmark", "offset": Vector2(0, 16)},
			{"id": "table", "pos": Vector2(362, 312), "label": "Пироги и Трепухокос", "kind": "landmark", "offset": Vector2(0, 16)},
			{"id": "mirror", "pos": Vector2(442, 228), "label": "Зеркальце связи Оци", "kind": "landmark", "offset": Vector2(-12, -16)},
			{"id": "frost", "pos": Vector2(560, 212), "label": "Кристалл холода (балкон)", "kind": "landmark", "offset": Vector2(-34, 16)},
		]
	elif zone_id == "human_edge":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(76, 224), "label": "Проход через Барьер в Попухово", "kind": "portal", "offset": Vector2(46, 16)},
			{"id": "magpie_oak", "pos": Vector2(214, 134), "label": "Дуб Сороки-модницы", "kind": "nest", "offset": Vector2(0, -16)},
			{"id": "puhpuh_bush", "pos": Vector2(332, 246), "label": "Куст Древнего Пух-пуха", "kind": "landmark", "offset": Vector2(0, 16)},
			{"id": "cheese_trap", "pos": Vector2(424, 326), "label": "Полянка сырной ловушки", "kind": "landmark", "offset": Vector2(0, 14)},
			{"id": "human_fence", "pos": Vector2(548, 210), "label": "Забор Деревни людей", "kind": "landmark", "offset": Vector2(-34, -16)},
		]
	elif zone_id == "rose_kingdom":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(320, 368), "label": "Южная арка в Попухово", "kind": "portal", "offset": Vector2(0, -18)},
			{"id": "altair", "pos": Vector2(320, 146), "label": "Принц Альтаир", "kind": "nest", "offset": Vector2(0, -18)},
			{"id": "memory_crystal", "pos": Vector2(136, 212), "label": "Кристалл памяти Снежинки", "kind": "landmark", "offset": Vector2(18, 16)},
			{"id": "crown_altar", "pos": Vector2(504, 212), "label": "Алтарь Ледяной Короны", "kind": "landmark", "offset": Vector2(-18, 16)},
		]
	elif zone_id == "underground_dungeon":
		raw_pins = [
			{"id": "travel_arch", "pos": Vector2(480, 134), "label": "Выход на поверхность", "kind": "portal", "offset": Vector2(32, -24)},
			{"id": "hall_center", "pos": Vector2(440, 188), "label": "Зал «Нового муха» · Земляной", "kind": "nest", "offset": Vector2(0, 12)},
			{"id": "cool_cellar", "pos": Vector2(160, 175), "label": "Прохладная кладовая", "kind": "landmark", "offset": Vector2(12, 12)},
			{"id": "thermal_baths", "pos": Vector2(760, 180), "label": "Подземные баньки", "kind": "landmark", "offset": Vector2(-12, 12)},
			{"id": "mole_grotto", "pos": Vector2(170, 480), "label": "Грибной грот и Кротики", "kind": "nest", "offset": Vector2(16, -24)},
			{"id": "root_sanctuary", "pos": Vector2(786, 494), "label": "Корневое Святилище Древних", "kind": "landmark", "offset": Vector2(-26, -24)},
		]
	for p: Dictionary in raw_pins:
		var k := str(p.get("kind", "landmark"))
		if k == "nest":
			_map_canvas.nest_items.append(p)
		else:
			_map_canvas.landmark_items.append(p)
		_map_canvas.all_pins.append(p)


func _get_active_scroll_container() -> ScrollContainer:
	if not visible:
		return null
	match _active_tab:
		TAB_BASKET:
			return _basket_scroll
		TAB_CRAFT:
			if _craft_filter == "cauldron":
				return null
			return _craft_scroll
		TAB_MAP:
			if not FluffSystem.is_feature_unlocked("valley_map"):
				return null
			return _map_landmarks_scroll
		TAB_FOLK:
			return _folk_scroll
		TAB_CHAPTERS:
			return _vn_scroll if _chapters_subtab == CHAPTERS_SUBTAB_VN else _chapters_scroll
		TAB_STORIES:
			return _stories_scroll
		TAB_QUESTS:
			return _quests_scroll
		_:
			return null


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var parent := get_parent()
	if parent != null:
		var pause := parent.get_node_or_null("PauseMenu") as Control
		if pause != null and pause.visible:
			return
	var active_sc := _get_active_scroll_container()
	if active_sc == null:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index != MOUSE_BUTTON_WHEEL_UP and mb.button_index != MOUSE_BUTTON_WHEEL_DOWN:
				return
			if not mb.pressed:
				get_viewport().set_input_as_handled()
				return
		_cancel_scroll_tween(active_sc)
		if PopuhovoTheme.handle_scroll_input(active_sc, event, 110.0):
			get_viewport().set_input_as_handled()
			_sync_scroll_nav(active_sc)
			return
	elif event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed:
			var step := 0
			if key.keycode == KEY_UP:
				step = -110
			elif key.keycode == KEY_DOWN:
				step = 110
			elif key.keycode == KEY_PAGEUP:
				step = -320
			elif key.keycode == KEY_PAGEDOWN:
				step = 320
			if step != 0:
				_step_scroll(active_sc, step, false, false)
				get_viewport().set_input_as_handled()
				return


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_journal()
		return
	if visible:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventPanGesture:
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("toggle_journal"):
		var parent := get_parent()
		if parent != null:
			var pause := parent.get_node_or_null("PauseMenu") as Control
			var dlg := parent.get_node_or_null("DialogueBox") as Control
			var pfx := parent.get_node_or_null("PuhflixOverlay") as Control
			var sc := parent.get_node_or_null("StoryCutsceneOverlay")
			var salon := parent.get_node_or_null("SalonWardrobeModal") as Control
			var mini := parent.get_node_or_null("MinigamesModal") as Control
			var gar := parent.get_node_or_null("GreenhouseGardenModal") as Control
			var post := parent.get_node_or_null("PostboxModal") as Control
			var album := parent.get_node_or_null("AlbumModal") as Control
			var photo := parent.get_node_or_null("PhotoModeOverlay") as Control
			var trader := parent.get_node_or_null("WanderingTraderModal") as Control
			var cal := parent.get_node_or_null("CalendarModal") as Control
			var endless_hub := parent.get_node_or_null("EndlessHubModal") as Control
			var lore_modal: Control = parent.get_node_or_null("LoreActivitiesModal") as Control
			var root_parent := parent.get_parent()
			var catch_ov := root_parent.get_node_or_null("CatchTrepuhOverlay") if root_parent != null else null
			var catch_open := catch_ov != null and catch_ov.has_method("is_modal_open") and bool(catch_ov.call("is_modal_open"))
			var sc_open := sc != null and sc.has_method("is_modal_open") and bool(sc.is_modal_open())
			if (pause != null and pause.visible) or (dlg != null and dlg.visible) or (pfx != null and pfx.visible) or (salon != null and salon.visible) or (mini != null and mini.visible) or (gar != null and gar.visible) or (post != null and post.visible) or (album != null and album.visible) or (photo != null and photo.visible) or (trader != null and trader.visible) or (cal != null and cal.visible) or (endless_hub != null and endless_hub.visible) or (lore_modal != null and lore_modal.visible) or sc_open or catch_open:
				return
		get_viewport().set_input_as_handled()
		_toggle_journal()


func _toggle_journal() -> void:
	if visible:
		_close_journal()
	else:
		if not FluffSystem.is_feature_unlocked("journal"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("journal"))
			return
		var main_tabs: Array[int] = [TAB_BASKET, TAB_QUESTS, TAB_CHAPTERS, TAB_MAP]
		if not main_tabs.has(_active_tab) or (_active_tab == TAB_MAP and not FluffSystem.is_feature_unlocked("valley_map")):
			_active_tab = TAB_BASKET
		visible = true
		AudioSystem.play_page_turn()
		PopuhovoTheme.sync_why_tip_banner(_craft_why_banner, "why_craft")
		_switch_tab(_active_tab)
		_refresh_basket()
		_refresh_quests()
		_refresh_craft()
		if _sync_map_lock_state():
			_sync_map_to_current_zone()
		_refresh_folk()
		_refresh_chapters()
		_refresh_vn_chronicle()
		_update_chapters_subtab_badges()
		_refresh_pass_panel()
		_refresh_stories()
		if _holo_pass != null:
			_holo_pass.set_active_rendering(_active_tab == TAB_PASS)
		PopuhovoTheme.sync_modal_lock(get_parent())
		call_deferred("_sync_book_scale")
		call_deferred("_sync_all_scroll_navs")


func open_tab(tab_idx: int) -> void:
	_open_tab(tab_idx)


func open_modal(tab_idx: int = -1) -> void:
	if tab_idx >= 0:
		_open_tab(tab_idx)
	elif not visible:
		_open_tab(_active_tab)
	else:
		_switch_tab(_active_tab)


func open_stories_tab() -> void:
	_open_tab(TAB_STORIES)


func _open_tab(tab_idx: int) -> void:
	PopuhovoTheme.sync_why_tip_banner(_craft_why_banner, "why_craft")
	var target: int = clampi(tab_idx, 0, maxi(0, _tab_pages.size() - 1))
	_switch_tab(target, false)
	if not visible:
		visible = true
		AudioSystem.play_page_turn()
		_refresh_basket()
		_refresh_quests()
		_refresh_craft()
		if target != TAB_MAP and _sync_map_lock_state():
			_sync_map_to_current_zone()
		_refresh_folk()
		_refresh_chapters()
		_refresh_vn_chronicle()
		_update_chapters_subtab_badges()
		_refresh_stories()
		PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_book_scale")
	call_deferred("_sync_all_scroll_navs")
	_refresh_pass_panel()
	if _holo_pass != null:
		_holo_pass.set_active_rendering(visible and _active_tab == TAB_PASS)


func _open_crafting_station(station_id: String) -> void:
	if not FluffSystem.is_feature_unlocked("recipes"):
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("recipes"))
		return
	_active_station = station_id
	_craft_filter = station_id
	if _craft_scroll != null:
		_cancel_scroll_tween(_craft_scroll)
		_craft_scroll.scroll_vertical = 0
	if _craft_feedback_lbl != null:
		_craft_feedback_lbl.text = ""
	if _tab_buttons.size() > TAB_CRAFT and _tab_buttons[TAB_CRAFT] != null:
		_tab_buttons[TAB_CRAFT].visible = true
	_open_tab(TAB_CRAFT)


func _open_cauldron_mode() -> void:
	if not FluffSystem.is_feature_unlocked("recipes"):
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("recipes"))
		return
	_craft_filter = "cauldron"
	if _craft_feedback_lbl != null:
		_craft_feedback_lbl.text = ""
	if _tab_buttons.size() > TAB_CRAFT and _tab_buttons[TAB_CRAFT] != null:
		_tab_buttons[TAB_CRAFT].visible = true
	_open_tab(TAB_CRAFT)


func _open_order_board() -> void:
	if _quests_scroll != null:
		_cancel_scroll_tween(_quests_scroll)
		_quests_scroll.scroll_vertical = 0
	_open_tab(TAB_QUESTS)


func open_vn_chronicle() -> void:
	set_chapters_subtab(CHAPTERS_SUBTAB_VN)
	if _vn_scroll != null:
		_cancel_scroll_tween(_vn_scroll)
		_vn_scroll.scroll_vertical = 0
	_open_tab(TAB_CHAPTERS)


func set_chapters_subtab(idx: int) -> void:
	if idx == CHAPTERS_SUBTAB_SIDE:
		_switch_tab(TAB_QUESTS, false)
		return
	_chapters_subtab = clampi(idx, CHAPTERS_SUBTAB_ARCS, CHAPTERS_SUBTAB_VN)
	_update_chapters_subtab_ui()
	if _chapters_subtab == CHAPTERS_SUBTAB_VN:
		_refresh_vn_chronicle()
	else:
		_refresh_chapters()
	call_deferred("_sync_all_scroll_navs")


func _update_chapters_subtab_badges() -> void:
	var vn_unlocked: bool = FluffSystem.is_feature_unlocked("vn_chronicle")
	if _chapters_subtab == CHAPTERS_SUBTAB_SIDE or (not vn_unlocked and _chapters_subtab == CHAPTERS_SUBTAB_VN):
		_chapters_subtab = CHAPTERS_SUBTAB_ARCS
	if _chapters_subtab_row != null:
		_chapters_subtab_row.visible = vn_unlocked
	var avail_vn: int = FluffSystem.get_available_vn_count()
	if _chapters_subtab_btns.size() > CHAPTERS_SUBTAB_VN:
		var vn_btn: Button = _chapters_subtab_btns[CHAPTERS_SUBTAB_VN]
		if vn_btn != null:
			vn_btn.visible = vn_unlocked
			vn_btn.text = (
				"✦ Выборы (%d новых)" % avail_vn
				if avail_vn > 0
				else "✦ Выборы и Судьбы"
			)
	if _chapters_subtab_btns.size() > CHAPTERS_SUBTAB_SIDE:
		var side_btn: Button = _chapters_subtab_btns[CHAPTERS_SUBTAB_SIDE]
		if side_btn != null:
			side_btn.visible = false
	if _chapters_vn_status_lbl != null:
		_chapters_vn_status_lbl.visible = vn_unlocked
		var total_eps: int = maxi(1, DataRegistry.vn_episodes.size())
		var done_cnt: int = FluffSystem.vn_choices.size()
		var endings_cnt: int = FluffSystem.vn_unlocked_endings.size()
		_chapters_vn_status_lbl.text = "Развилок: %d / %d · Финалов: %d / 3" % [done_cnt, total_eps, endings_cnt]


func _update_chapters_subtab_ui() -> void:
	_update_chapters_subtab_badges()
	var is_vn: bool = (_chapters_subtab == CHAPTERS_SUBTAB_VN)
	if _chapters_scroll != null:
		_chapters_scroll.visible = not is_vn
	if _vn_scroll != null:
		_vn_scroll.visible = is_vn
	if _chapters_nav_box != null:
		_chapters_nav_box.visible = not is_vn
	if _vn_nav_box != null:
		_vn_nav_box.visible = is_vn
	if _chapters_hint_lbl != null:
		if is_vn:
			_chapters_hint_lbl.text = "Древо решений и Судьбы · выбери беседу, чтобы начать или переиграть развилку"
		else:
			_chapters_hint_lbl.text = "Основной сюжет (главы I–VI) · листай колёсиком, ↑/↓ или кнопками"
	var avail_vn: int = FluffSystem.get_available_vn_count()
	for i in range(_chapters_subtab_btns.size()):
		var btn: Button = _chapters_subtab_btns[i]
		if btn == null:
			continue
		if i == _chapters_subtab:
			btn.modulate = Color(1.0, 0.96, 0.78, 1.0)
		elif i == CHAPTERS_SUBTAB_VN and avail_vn > 0:
			btn.modulate = Color(1.0, 0.94, 0.74, 0.98)
		else:
			btn.modulate = Color(0.88, 0.84, 0.80, 0.90)


func _open_nest_decor() -> void:
	_basket_filter = "decor"
	if _basket_scroll != null:
		_cancel_scroll_tween(_basket_scroll)
		_basket_scroll.scroll_vertical = 0
	_open_tab(TAB_BASKET)


func _close_journal() -> void:
	visible = false
	_active_station = "camp"
	if _tab_buttons.size() > TAB_CRAFT and _tab_buttons[TAB_CRAFT] != null:
		_tab_buttons[TAB_CRAFT].visible = false
	if _active_tab == TAB_CRAFT or _active_tab == TAB_FOLK or _active_tab == TAB_PASS or _active_tab == TAB_STORIES:
		_active_tab = TAB_BASKET
	if _craft_feedback_lbl != null:
		_craft_feedback_lbl.text = ""
	if _holo_pass != null:
		_holo_pass.set_active_rendering(false)
	PopuhovoTheme.sync_modal_lock(get_parent())


func _get_valley_map_lock_hint() -> String:
	var hint: String = FluffSystem.get_feature_lock_hint("valley_map")
	if hint.is_empty() or hint.find("песочницу") != -1:
		return "Карту долины подарит Хозяин Болот у западного барьера — свари для него «Кофе с мятой»!"
	return hint


func _get_nest_build_lock_hint() -> String:
	var hint: String = FluffSystem.get_feature_lock_hint("nest_build")
	if hint.is_empty() or hint.find("песочницу") != -1:
		return "Обустройству гнёздышка и дворика научит Гнездюх после заданий Главы III!"
	return hint


func _sync_map_lock_state() -> bool:
	var map_unlocked: bool = FluffSystem.is_feature_unlocked("valley_map")
	if _map_zone_row != null:
		_map_zone_row.visible = map_unlocked
	if _map_body != null:
		_map_body.visible = map_unlocked
	if _map_footer != null:
		_map_footer.visible = map_unlocked
	if _map_locked_card != null:
		_map_locked_card.visible = not map_unlocked
	if _map_locked_hint_lbl != null:
		_map_locked_hint_lbl.text = _get_valley_map_lock_hint()
	return map_unlocked


func _sync_top_title() -> void:
	if _top_title_lbl == null:
		return
	match _active_tab:
		TAB_CRAFT:
			_top_title_lbl.text = "✦ Рецептная"
		TAB_FOLK:
			_top_title_lbl.text = "✦ Жители"
		TAB_PASS:
			_top_title_lbl.text = "✦ Грамота"
		TAB_STORIES:
			_top_title_lbl.text = "✦ Истории"
		_:
			_top_title_lbl.text = "✦ Мухвник"


func _sync_tab_lock_badges() -> void:
	if _tab_buttons.size() > TAB_CRAFT:
		var craft_btn: Button = _tab_buttons[TAB_CRAFT]
		if craft_btn != null:
			var unlocked: bool = FluffSystem.is_feature_unlocked("recipes")
			craft_btn.text = "Рецептная" if unlocked else "Рецептная (закр.)"
			craft_btn.tooltip_text = "" if unlocked else FluffSystem.get_feature_lock_hint("recipes")
	if _tab_buttons.size() > TAB_MAP:
		var map_btn: Button = _tab_buttons[TAB_MAP]
		if map_btn != null:
			var map_unlocked: bool = FluffSystem.is_feature_unlocked("valley_map")
			var map_title: String = DataRegistry.loc("JOURNAL_TAB_MAP")
			map_btn.text = map_title if map_unlocked else "%s (закр.)" % map_title
			map_btn.tooltip_text = "Карта долины Попухово" if map_unlocked else _get_valley_map_lock_hint()


func _switch_tab(idx: int, from_user_click: bool = false) -> void:
	_sync_tab_lock_badges()
	if idx == TAB_CRAFT and not FluffSystem.is_feature_unlocked("recipes"):
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("recipes"))
		if _active_tab == TAB_CRAFT:
			idx = TAB_BASKET
		else:
			return
	if idx == TAB_MAP and not FluffSystem.is_feature_unlocked("valley_map"):
		if from_user_click:
			AudioSystem.play_ui_click()
		EventBus.toast_message.emit(_get_valley_map_lock_hint())
	_active_tab = idx
	_sync_top_title()
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == idx)
	var map_unlocked: bool = FluffSystem.is_feature_unlocked("valley_map")
	for i in range(_tab_buttons.size()):
		if i == TAB_MAP and not map_unlocked:
			_tab_buttons[i].modulate = Color(0.94, 0.88, 0.74, 0.96) if i == idx else Color(0.74, 0.70, 0.66, 0.80)
		else:
			_tab_buttons[i].modulate = Color(1.0, 0.96, 0.78, 1.0) if i == idx else Color(0.90, 0.86, 0.82, 0.92)
	if idx == TAB_BASKET:
		_refresh_basket()
	elif idx == TAB_CRAFT:
		_refresh_craft()
	elif idx == TAB_MAP:
		if _sync_map_lock_state():
			_sync_map_to_current_zone()
	elif idx == TAB_FOLK:
		_refresh_folk()
	elif idx == TAB_CHAPTERS:
		_update_chapters_subtab_ui()
		if _chapters_subtab == CHAPTERS_SUBTAB_VN:
			_refresh_vn_chronicle()
		else:
			_refresh_chapters()
	elif idx == TAB_PASS:
		_refresh_pass_panel()
	elif idx == TAB_STORIES:
		_refresh_stories()
	elif idx == TAB_QUESTS:
		_refresh_quests()
	if _holo_pass != null:
		_holo_pass.set_active_rendering(visible and idx == TAB_PASS)
	call_deferred("_sync_all_scroll_navs")


func _sync_book_scale() -> void:
	if _book == null or not is_inside_tree():
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var base := Vector2(1040.0, 636.0)
	var s := clampf(minf((vp.x - 24.0) / base.x, (vp.y - 24.0) / base.y), 0.55, 1.0)
	var book_sz := _book.size
	if book_sz.x <= 1.0 or book_sz.y <= 1.0:
		book_sz = _book.custom_minimum_size
	_book.pivot_offset = book_sz * 0.5
	_book.scale = Vector2(s, s)


func _polish_dark_arrow_btn(btn: Button, font_size: int = 14) -> void:
	if btn == null:
		return
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.GOLD_ACCENT)
	btn.add_theme_color_override("font_disabled_color", Color(0.84, 0.76, 0.64, 0.50))
	btn.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.90))
	btn.add_theme_constant_override("outline_size", 1)
	var pad_x := 8 if btn.custom_minimum_size.x >= 80.0 else 5
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", pad_x, 4))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", pad_x, 4))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", pad_x, 4))
	var dis_sb := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", pad_x, 4)
	dis_sb.modulate_color = Color(0.76, 0.72, 0.68, 0.68)
	btn.add_theme_stylebox_override("disabled", dis_sb)


func _make_scroll_nav_bar(
	sc: ScrollContainer,
	up_text: String = "▲",
	down_text: String = "▼",
	up_tip: String = "Пролистать вверх",
	down_tip: String = "Пролистать вниз",
	btn_size: Vector2 = Vector2(42, 32),
	step_px: int = 260,
	font_size: int = 14
) -> Dictionary:
	var box := HBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 6)

	var up_btn := PopuhovoTheme.make_arrow_button(up_text, up_tip, btn_size)
	_polish_dark_arrow_btn(up_btn, font_size)
	up_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	up_btn.pressed.connect(func() -> void: _step_scroll(sc, -step_px, true, true))
	box.add_child(up_btn)

	var pill := PanelContainer.new()
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var pill_sb := StyleBoxFlat.new()
	pill_sb.bg_color = Color("f4e7cb")
	pill_sb.border_color = Color("b68b5a")
	pill_sb.set_border_width_all(1)
	pill_sb.set_corner_radius_all(6)
	pill_sb.content_margin_left = 8
	pill_sb.content_margin_right = 8
	pill_sb.content_margin_top = 4
	pill_sb.content_margin_bottom = 4
	pill.add_theme_stylebox_override("panel", pill_sb)
	box.add_child(pill)

	var lbl := PopuhovoTheme.make_label("Стр. 1 / 1", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.custom_minimum_size = Vector2(68, 0)
	pill.add_child(lbl)

	var down_btn := PopuhovoTheme.make_arrow_button(down_text, down_tip, btn_size)
	_polish_dark_arrow_btn(down_btn, font_size)
	down_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	down_btn.pressed.connect(func() -> void: _step_scroll(sc, step_px, true, true))
	box.add_child(down_btn)

	var sc_id := sc.get_instance_id()
	var entry: Dictionary = {
		"scroll": sc,
		"box": box,
		"up": up_btn,
		"down": down_btn,
		"label": lbl,
		"step": step_px,
	}
	_scroll_navs[sc_id] = entry

	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.value_changed.connect(func(_v: float) -> void: _sync_scroll_nav(sc))
		vbar.changed.connect(func() -> void: _sync_scroll_nav(sc))

	return entry


func _cancel_scroll_tween(sc: ScrollContainer) -> void:
	if sc == null:
		return
	var sc_id := sc.get_instance_id()
	if _scroll_tweens.has(sc_id):
		var old_tw: Tween = _scroll_tweens[sc_id] as Tween
		if old_tw != null and old_tw.is_running():
			old_tw.kill()
		_scroll_tweens.erase(sc_id)
	_scroll_targets.erase(sc_id)


func _step_scroll(sc: ScrollContainer, delta_px: int, play_sound: bool = true, smooth: bool = true) -> void:
	if sc == null or not is_instance_valid(sc):
		return
	var vbar := sc.get_v_scroll_bar()
	var max_scroll := int(ceil(maxf(0.0, vbar.max_value - vbar.page))) if vbar != null else 0
	if max_scroll <= 0:
		_sync_scroll_nav(sc)
		return
	var sc_id := sc.get_instance_id()
	var base_val := sc.scroll_vertical
	if _scroll_tweens.has(sc_id):
		var old_tw: Tween = _scroll_tweens[sc_id] as Tween
		if old_tw != null and old_tw.is_running():
			base_val = int(_scroll_targets.get(sc_id, base_val))
			old_tw.kill()
		_scroll_tweens.erase(sc_id)
	var target := clampi(base_val + delta_px, 0, max_scroll)
	if smooth:
		if delta_px > 0 and max_scroll - target < 28:
			target = max_scroll
		elif delta_px < 0 and target < 28:
			target = 0
	if target == sc.scroll_vertical:
		_scroll_targets.erase(sc_id)
		_sync_scroll_nav(sc)
		return
	if play_sound:
		AudioSystem.play_ui_click()
	if smooth and is_inside_tree():
		_scroll_targets[sc_id] = target
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.set_trans(Tween.TRANS_QUAD)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_property(sc, "scroll_vertical", target, 0.16)
		tw.finished.connect(func() -> void:
			_scroll_targets.erase(sc_id)
			_scroll_tweens.erase(sc_id)
			_sync_scroll_nav(sc)
		)
		_scroll_tweens[sc_id] = tw
		_sync_scroll_nav(sc, target)
	else:
		_scroll_targets.erase(sc_id)
		sc.scroll_vertical = target
		_sync_scroll_nav(sc)


func _restore_scroll_vertical(sc: ScrollContainer, target_y: int) -> void:
	if sc == null or not is_instance_valid(sc):
		return
	var vbar := sc.get_v_scroll_bar()
	var max_v := int(ceil(maxf(0.0, vbar.max_value - vbar.page))) if vbar != null else maxi(0, target_y)
	sc.scroll_vertical = clampi(target_y, 0, max_v)
	_sync_scroll_nav(sc)


func _sync_basket_scroll_controls() -> void:
	_sync_scroll_nav(_basket_scroll)


func _sync_all_scroll_navs() -> void:
	for sc_id_k in _scroll_navs.keys():
		var entry: Dictionary = _scroll_navs[sc_id_k] as Dictionary
		var sc: ScrollContainer = entry.get("scroll", null) as ScrollContainer
		if sc != null and is_instance_valid(sc):
			_sync_scroll_nav(sc)


func _sync_scroll_nav(sc: ScrollContainer, override_y: int = -1) -> void:
	if sc == null or not is_instance_valid(sc):
		return
	var sc_id := sc.get_instance_id()
	if not _scroll_navs.has(sc_id):
		return
	var entry: Dictionary = _scroll_navs[sc_id] as Dictionary
	var up_btn: Button = entry.get("up", null) as Button
	var down_btn: Button = entry.get("down", null) as Button
	var lbl: Label = entry.get("label", null) as Label
	var vbar := sc.get_v_scroll_bar()
	var max_scroll := maxf(0.0, vbar.max_value - vbar.page) if vbar != null else 0.0
	var page_h := vbar.page if (vbar != null and vbar.page > 1.0) else maxf(1.0, sc.size.y)
	var cur_int := override_y
	if cur_int < 0:
		if _scroll_targets.has(sc_id):
			var active_tw: Tween = _scroll_tweens.get(sc_id, null) as Tween
			if active_tw != null and active_tw.is_running():
				cur_int = int(_scroll_targets[sc_id])
			else:
				cur_int = sc.scroll_vertical
		else:
			cur_int = sc.scroll_vertical
	var cur := clampf(float(cur_int), 0.0, max_scroll)

	var can_scroll := max_scroll > 2.0
	var at_top := (not can_scroll) or (cur <= 2.0)
	var at_bottom := (not can_scroll) or (cur >= max_scroll - 2.0)

	if up_btn != null:
		up_btn.disabled = at_top
	if down_btn != null:
		down_btn.disabled = at_bottom

	var total_pages := 1
	var cur_page := 1
	if can_scroll:
		total_pages = maxi(2, int(ceil((max_scroll + page_h) / maxf(1.0, page_h))))
		if at_top:
			cur_page = 1
		elif at_bottom:
			cur_page = total_pages
		else:
			var ratio := clampf(cur / max_scroll, 0.0, 1.0)
			cur_page = clampi(1 + int(round(ratio * float(total_pages - 1))), 1, total_pages)
	if lbl != null:
		lbl.text = "Стр. %d / %d" % [cur_page, total_pages]


func _make_basket_card_style(owned: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fbf3df") if owned else Color("f2ead8")
	sb.border_color = Color("b68b5a") if owned else Color(0.714, 0.545, 0.353, 0.72)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _make_clue_basket_card_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#EFF9F1")
	sb.border_color = Color("#3A8E58")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _count_barrier_clues() -> int:
	var cnt: int = 0
	for flag_id: String in BARRIER_WITNESS_FLAGS:
		if FluffSystem.has_arc_flag(flag_id):
			cnt += 1
	return cnt


func _is_barrier_investigation_visible() -> bool:
	return FluffSystem.has_arc_flag("arc2_swamp_talked") or FluffSystem.story_arc >= 3 or _count_barrier_clues() > 0


func _is_story_clue_item(item_id: String, def: Dictionary) -> bool:
	if item_id.begins_with("clue_") or BARRIER_CLUE_ITEM_IDS.has(item_id):
		return true
	var cat: String = str(def.get("category", ""))
	return (
		cat == "story"
		or cat == "clue"
		or cat == "quest"
		or cat == "treasure"
		or cat == "relic"
		or bool(def.get("is_clue", false))
		or bool(def.get("is_story_clue", false))
		or bool(def.get("is_story_item", false))
	)


func _has_any_owned_clue_item() -> bool:
	for item_k: Variant in FluffSystem.inventory.keys():
		var iid: String = str(item_k)
		if int(FluffSystem.inventory.get(iid, 0)) <= 0:
			continue
		var def: Dictionary = DataRegistry.get_item(iid)
		if _is_story_clue_item(iid, def):
			return true
	return false


func _format_basket_item_desc(item_id: String, def: Dictionary) -> String:
	if _is_story_clue_item(item_id, def):
		var desc_key: String = str(def.get("desc_key", ""))
		if not desc_key.is_empty():
			var loc_desc: String = DataRegistry.loc(desc_key)
			if not loc_desc.is_empty() and loc_desc != desc_key:
				return loc_desc
		if BARRIER_CLUE_FALLBACK_DESC.has(item_id):
			return str(BARRIER_CLUE_FALLBACK_DESC[item_id])
		var cat: String = str(def.get("category", ""))
		if cat == "treasure" or cat == "relic":
			return "Памятная диковинка Попухово"
		return "Сюжетная улика расследования Барьера"
	return _format_item_effects(def)


func _make_barrier_progress_chip_row() -> HBoxContainer:
	var clues_found: int = _count_barrier_clues()
	var finale_ok: bool = FluffSystem.has_arc_flag("barrier_finale_done")
	var chip_row := HBoxContainer.new()
	chip_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	chip_row.add_theme_constant_override("separation", 8)
	var chip_txt: String = (
		"✓ Расследование Барьера · Улики: %d / 5 · Купол спасён!" % clues_found
		if finale_ok
		else "✦ Расследование Барьера · Улики: %d / 5" % clues_found
	)
	chip_row.add_child(_make_quest_legend_pill(chip_txt, Color("#2A7B47"), Color("#FFFDF5")))
	return chip_row


func _make_flat_btn_style(bg: Color, bd: Color, top_m: int = 6, bot_m: int = 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = bd
	s.set_border_width_all(2)
	s.set_corner_radius_all(7)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = top_m
	s.content_margin_bottom = bot_m
	return s


func _make_basket_use_btn(verb: String, owned: bool, is_food: bool) -> Button:
	var btn := Button.new()
	btn.text = verb
	btn.custom_minimum_size = Vector2(96, 36) if not is_food else Vector2(84, 36)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.34, 0.24, 0.72))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.80, 0.55))
	btn.add_theme_constant_override("outline_size", 1)

	if owned and is_food:
		btn.add_theme_stylebox_override("normal", _make_flat_btn_style(Color("f7ca62"), Color("b3731c"), 6, 6))
		btn.add_theme_stylebox_override("hover", _make_flat_btn_style(Color("ffdc7d"), Color("c78420"), 6, 6))
		btn.add_theme_stylebox_override("pressed", _make_flat_btn_style(Color("e6b54a"), Color("9c6014"), 7, 5))
	else:
		btn.add_theme_stylebox_override("normal", _make_flat_btn_style(Color("efe2b8"), Color("9d7743"), 6, 6))
		btn.add_theme_stylebox_override("hover", _make_flat_btn_style(Color("f9eec6"), Color("b2884e"), 6, 6))
		btn.add_theme_stylebox_override("pressed", _make_flat_btn_style(Color("dfd09c"), Color("876436"), 7, 5))
	btn.add_theme_stylebox_override("disabled", _make_flat_btn_style(Color("e6dcc8"), Color("c4b296"), 6, 6))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_compact_tab_btn(text: String, icon_path: String = "", font_size: int = 15, min_size: Vector2 = Vector2(94, 42), pad_x: int = 16) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_display_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.35, 0.24, 0.16, 0.78))
	btn.add_theme_constant_override("h_separation", 5)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 9, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 9, true))
	var pressed_sb := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 9, true)
	pressed_sb.content_margin_top += 1
	pressed_sb.content_margin_bottom = maxf(4.0, pressed_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 9, true))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		btn.expand_icon = false
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _refresh_endless_journal_views() -> void:
	if not visible:
		return
	if _active_tab == TAB_CHAPTERS:
		_refresh_chapters()
	elif _active_tab == TAB_QUESTS:
		_refresh_quests()
	elif _active_tab == TAB_BASKET:
		_refresh_basket()


func _on_daily_orders_changed() -> void:
	_refresh_endless_journal_views()


func _on_deep_burrow_progress_changed(_depth: int) -> void:
	_refresh_endless_journal_views()


func _on_baby_nursery_changed() -> void:
	_refresh_endless_journal_views()


func _on_open_endless_hub_pressed() -> void:
	_close_journal()
	EventBus.endless_hub_requested.emit(0)


func _on_vn_choice_made(_episode_id: String, _choice_id: String, _trait_id: String) -> void:
	_update_chapters_subtab_badges()
	if visible:
		if _active_tab == TAB_CHAPTERS:
			_update_chapters_subtab_ui()
			if _chapters_subtab == CHAPTERS_SUBTAB_VN:
				_refresh_vn_chronicle()
		elif _active_tab == TAB_QUESTS:
			_refresh_quests()
		elif _active_tab == TAB_PASS:
			_refresh_pass_panel()


func _on_vn_ending_unlocked(_ending_id: String) -> void:
	_update_chapters_subtab_badges()
	if visible:
		if _active_tab == TAB_CHAPTERS:
			_update_chapters_subtab_ui()
			if _chapters_subtab == CHAPTERS_SUBTAB_VN:
				_refresh_vn_chronicle()
		elif _active_tab == TAB_PASS:
			_refresh_pass_panel()


func _on_council_or_school_changed(_case_id: String, _choice_id: String, _trait_id: String) -> void:
	if visible and _active_tab == TAB_CHAPTERS and _chapters_subtab == CHAPTERS_SUBTAB_VN:
		_refresh_vn_chronicle()


func _on_school_stamp_earned(_teacher_id: String) -> void:
	if visible and _active_tab == TAB_CHAPTERS and _chapters_subtab == CHAPTERS_SUBTAB_VN:
		_refresh_vn_chronicle()


func _on_otsi_epilogue_unlocked() -> void:
	_update_chapters_subtab_badges()
	if visible and _active_tab == TAB_CHAPTERS and _chapters_subtab == CHAPTERS_SUBTAB_VN:
		_refresh_vn_chronicle()


func _on_open_council_from_vn_pressed() -> void:
	AudioSystem.play_ui_click()
	_close_journal()
	EventBus.council_requested.emit()


func _on_open_newspaper_from_vn_pressed() -> void:
	AudioSystem.play_ui_click()
	_close_journal()
	EventBus.newspaper_requested.emit()


func _on_vn_episode_launch_pressed(episode_id: String) -> void:
	if episode_id.is_empty():
		return
	AudioSystem.play_ui_click()
	_close_journal()
	EventBus.vn_episode_requested.emit(episode_id, null)


func _on_personal_story_updated(_arc_id: String, _stage: int) -> void:
	if visible:
		_refresh_stories()
		if _active_tab == TAB_FOLK:
			_refresh_folk()
		elif _active_tab == TAB_PASS:
			_refresh_pass_panel()


func _on_personal_story_launch_pressed(arc_id: String) -> void:
	if not FluffSystem.is_personal_story_unlocked(arc_id):
		EventBus.toast_message.emit(FluffSystem.get_personal_story_lock_hint(arc_id))
		return
	if arc_id.is_empty():
		return
	AudioSystem.play_ui_click()
	_close_journal()
	EventBus.personal_story_dialogue_requested.emit(arc_id)


func _make_story_portrait_medallion(tex_path: String, frame_px: int, rim_col: Color, is_done: bool) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(frame_px, frame_px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color("#fbf2dc") if not is_done else Color("#f3f8ec")
	fsb.border_color = Color("#d4921c") if is_done else rim_col
	fsb.set_border_width_all(2)
	fsb.set_corner_radius_all(9)
	fsb.content_margin_left = 4
	fsb.content_margin_right = 4
	fsb.content_margin_top = 4
	fsb.content_margin_bottom = 4
	frame.add_theme_stylebox_override("panel", fsb)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.custom_minimum_size = Vector2(frame_px - 10, frame_px - 10)
	ico.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ico.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		ico.texture = load(tex_path) as Texture2D
	frame.add_child(ico)
	return frame


func _refresh_stories() -> void:
	if _stories_vbox == null:
		return
	var prev_scroll: int = 0
	if _stories_scroll != null:
		_cancel_scroll_tween(_stories_scroll)
		prev_scroll = _stories_scroll.scroll_vertical
	for ch in _stories_vbox.get_children():
		_stories_vbox.remove_child(ch)
		ch.queue_free()

	var total_arcs: int = FluffSystem.PERSONAL_STORY_ARCS.size()
	var completed_arcs: int = 0
	for arc_chk: Dictionary in FluffSystem.PERSONAL_STORY_ARCS:
		var chk_id: String = str(arc_chk.get("id", ""))
		if FluffSystem.get_personal_story_stage(chk_id) >= 3:
			completed_arcs += 1

	if _stories_progress_lbl != null:
		_stories_progress_lbl.text = "Личные истории друзей · Завершено: %d / %d" % [completed_arcs, total_arcs]
	if _stories_souvenirs_lbl != null:
		_stories_souvenirs_lbl.text = "Получено сувениров: %d / %d" % [completed_arcs, total_arcs]

	for arc: Dictionary in FluffSystem.PERSONAL_STORY_ARCS:
		var arc_id: String = str(arc.get("id", ""))
		var arc_title: String = str(arc.get("title", arc_id))
		var arc_sub: String = str(arc.get("subtitle", ""))
		var primary_port: String = str(arc.get("portrait", ""))
		var secondary_port: String = str(arc.get("secondary_portrait", ""))
		var souvenir_name: String = str(arc.get("souvenir_name", ""))
		var accent_hex: String = str(arc.get("accent", "#cfa03c"))
		var accent_col: Color = Color(accent_hex)
		var stage: int = FluffSystem.get_personal_story_stage(arc_id)
		var is_unlocked: bool = FluffSystem.is_personal_story_unlocked(arc_id)
		var is_done: bool = stage >= 3
		var is_in_progress: bool = stage > 0 and stage < 3

		var stages_raw: Variant = arc.get("stages", [])
		var stages_arr: Array = stages_raw as Array if typeof(stages_raw) == TYPE_ARRAY else []

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c_sb := StyleBoxFlat.new()
		if is_done:
			c_sb.bg_color = Color("#f4f8ee")
			c_sb.border_color = Color("#5f9658")
		elif not is_unlocked:
			c_sb.bg_color = Color("#eee7da")
			c_sb.border_color = Color("#b8a892")
		elif is_in_progress:
			c_sb.bg_color = Color("#fffaf0")
			c_sb.border_color = Color("#d69624")
		else:
			c_sb.bg_color = Color("#fbf4e4")
			c_sb.border_color = Color("#b68b5a")
		c_sb.border_width_left = 5
		c_sb.border_width_top = 2
		c_sb.border_width_right = 2
		c_sb.border_width_bottom = 2
		c_sb.set_corner_radius_all(10)
		c_sb.content_margin_left = 14
		c_sb.content_margin_right = 16
		c_sb.content_margin_top = 12
		c_sb.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", c_sb)
		_stories_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		# Left: Framed 16-bit portrait medallion(s)
		var port_holder := HBoxContainer.new()
		port_holder.custom_minimum_size = Vector2(124, 72)
		port_holder.alignment = BoxContainer.ALIGNMENT_CENTER
		port_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		port_holder.add_theme_constant_override("separation", 6)
		row.add_child(port_holder)

		var has_secondary: bool = (not secondary_port.is_empty()) and ResourceLoader.exists(secondary_port)
		var rim_col: Color = accent_col.darkened(0.28)
		if has_secondary:
			port_holder.add_child(_make_story_portrait_medallion(primary_port, 58, rim_col, is_done))
			port_holder.add_child(_make_story_portrait_medallion(secondary_port, 58, rim_col, is_done))
		else:
			port_holder.add_child(_make_story_portrait_medallion(primary_port, 72, rim_col, is_done))

		# Center: Arc title, location subtitle, 3-step chapter progress ribbon, preview or souvenir plaque
		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mid.add_theme_constant_override("separation", 5)
		row.add_child(mid)

		var title_row := HBoxContainer.new()
		title_row.alignment = BoxContainer.ALIGNMENT_CENTER
		title_row.add_theme_constant_override("separation", 8)
		mid.add_child(title_row)

		var title_lbl := PopuhovoTheme.make_label(arc_title, 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_row.add_child(title_lbl)

		if not arc_sub.is_empty():
			var sub_pill := PanelContainer.new()
			sub_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var sub_sb := StyleBoxFlat.new()
			sub_sb.bg_color = Color(0.94, 0.89, 0.78, 0.90)
			sub_sb.border_color = Color(0.74, 0.58, 0.38, 0.78)
			sub_sb.set_border_width_all(1)
			sub_sb.set_corner_radius_all(6)
			sub_sb.content_margin_left = 7
			sub_sb.content_margin_right = 7
			sub_sb.content_margin_top = 2
			sub_sb.content_margin_bottom = 2
			sub_pill.add_theme_stylebox_override("panel", sub_sb)
			var sub_lbl := PopuhovoTheme.make_label(arc_sub, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			sub_pill.add_child(sub_lbl)
			title_row.add_child(sub_pill)

		# 3-step chapter progress ribbon
		var ribbon := HBoxContainer.new()
		ribbon.alignment = BoxContainer.ALIGNMENT_BEGIN
		ribbon.add_theme_constant_override("separation", 5)
		mid.add_child(ribbon)

		for step_i in range(3):
			if step_i > 0:
				var dot_lbl := PopuhovoTheme.make_label("·", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
				ribbon.add_child(dot_lbl)
			var step_done: bool = step_i < stage
			var step_active: bool = is_unlocked and (step_i == stage) and (not is_done)
			var step_pill := PanelContainer.new()
			step_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var step_sb := StyleBoxFlat.new()
			var step_txt: String = ""
			var step_col: Color = PopuhovoTheme.INK_MUTED
			if step_done:
				step_sb.bg_color = Color("#dff2d9")
				step_sb.border_color = Color("#4e9448")
				step_txt = "✓ Глава %s" % _roman_chapter(step_i + 1)
				step_col = Color("#215826")
			elif step_active:
				step_sb.bg_color = Color("#ffefc0")
				step_sb.border_color = Color("#d4921c")
				step_txt = "★ Глава %s" % _roman_chapter(step_i + 1)
				step_col = Color("#754004")
			else:
				step_sb.bg_color = Color("#efe6d4")
				step_sb.border_color = Color("#bfa988")
				step_txt = "○ Глава %s" % _roman_chapter(step_i + 1)
				step_col = PopuhovoTheme.INK_MUTED
			step_sb.set_border_width_all(1)
			step_sb.set_corner_radius_all(6)
			step_sb.content_margin_left = 8
			step_sb.content_margin_right = 8
			step_sb.content_margin_top = 2
			step_sb.content_margin_bottom = 2
			step_pill.add_theme_stylebox_override("panel", step_sb)
			var step_lbl := PopuhovoTheme.make_label(step_txt, 12, step_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			step_pill.add_child(step_lbl)
			ribbon.add_child(step_pill)

		var prog_lbl := PopuhovoTheme.make_label("  (%d / 3)" % mini(stage, 3), 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		ribbon.add_child(prog_lbl)

		# Current chapter preview OR completed souvenir plaque
		if is_done:
			var souv_plaque := PanelContainer.new()
			souv_plaque.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var sp_sb := StyleBoxFlat.new()
			sp_sb.bg_color = Color("#fff4d2")
			sp_sb.border_color = Color("#d4921c")
			sp_sb.set_border_width_all(1)
			sp_sb.set_corner_radius_all(7)
			sp_sb.content_margin_left = 10
			sp_sb.content_margin_right = 10
			sp_sb.content_margin_top = 5
			sp_sb.content_margin_bottom = 5
			souv_plaque.add_theme_stylebox_override("panel", sp_sb)
			mid.add_child(souv_plaque)

			var sp_inner := HBoxContainer.new()
			sp_inner.alignment = BoxContainer.ALIGNMENT_CENTER
			sp_inner.add_theme_constant_override("separation", 7)
			souv_plaque.add_child(sp_inner)

			var plaque_ico := TextureRect.new()
			plaque_ico.texture = TEX_STAR_TROPHY
			plaque_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			plaque_ico.custom_minimum_size = Vector2(20, 20)
			plaque_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			plaque_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sp_inner.add_child(plaque_ico)

			var plaque_lbl := PopuhovoTheme.make_label("★ Сувенир получен: %s" % souvenir_name, 13, Color("#7a4404"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
			plaque_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			plaque_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sp_inner.add_child(plaque_lbl)
		elif not is_unlocked:
			var lock_lbl := PopuhovoTheme.make_label(FluffSystem.get_personal_story_lock_hint(arc_id), 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
			lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mid.add_child(lock_lbl)
		elif stage < stages_arr.size() and typeof(stages_arr[stage]) == TYPE_DICTIONARY:
			var st_def: Dictionary = stages_arr[stage] as Dictionary
			var st_title: String = str(st_def.get("title", ""))
			var st_line: String = str(st_def.get("npc_line", ""))
			if not st_title.is_empty():
				var st_title_lbl := PopuhovoTheme.make_label(st_title, 13, Color("#60370e"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
				st_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				mid.add_child(st_title_lbl)
			if not st_line.is_empty():
				var st_line_lbl := PopuhovoTheme.make_label(st_line, 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
				st_line_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				mid.add_child(st_line_lbl)

		# Right: Action Column
		var act_col := VBoxContainer.new()
		act_col.custom_minimum_size = Vector2(214, 0)
		act_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_col.add_theme_constant_override("separation", 5)
		row.add_child(act_col)

		if not is_unlocked and not is_done:
			var lock_btn: Button = _make_vn_action_btn("Ещё не время", "locked")
			lock_btn.custom_minimum_size = Vector2(214, 42)
			act_col.add_child(lock_btn)
		elif not is_done:
			var next_roman: String = _roman_chapter(stage + 1)
			var play_btn: Button = _make_vn_action_btn("▶ Продолжить: Глава %s" % next_roman, "gold")
			play_btn.custom_minimum_size = Vector2(214, 42)
			play_btn.pressed.connect(_on_personal_story_launch_pressed.bind(arc_id))
			act_col.add_child(play_btn)

			var rew_hint_row := HBoxContainer.new()
			rew_hint_row.alignment = BoxContainer.ALIGNMENT_CENTER
			rew_hint_row.add_theme_constant_override("separation", 4)
			act_col.add_child(rew_hint_row)

			var rew_ico := TextureRect.new()
			rew_ico.texture = TEX_STAR_TROPHY if stage == 2 else TEX_RAINBOW_BUTTON
			rew_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rew_ico.custom_minimum_size = Vector2(15, 15)
			rew_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rew_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rew_hint_row.add_child(rew_ico)

			var rew_txt: String = "Финал: сувенир и +4 пуговки" if stage == 2 else "Награда: +1 пуговка · +1 ♥"
			var rew_lbl := PopuhovoTheme.make_label(rew_txt, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			rew_hint_row.add_child(rew_lbl)
		else:
			var done_badge := PanelContainer.new()
			done_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var db_sb := StyleBoxFlat.new()
			db_sb.bg_color = Color("#dff2d9")
			db_sb.border_color = Color("#4e9448")
			db_sb.set_border_width_all(2)
			db_sb.set_corner_radius_all(7)
			db_sb.content_margin_left = 8
			db_sb.content_margin_right = 8
			db_sb.content_margin_top = 5
			db_sb.content_margin_bottom = 5
			done_badge.add_theme_stylebox_override("panel", db_sb)
			var done_lbl := PopuhovoTheme.make_label("✓ История завершена ★", 13, Color("#215826"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			done_badge.add_child(done_lbl)
			act_col.add_child(done_badge)

			var replay_btn: Button = _make_vn_action_btn("→ Перечитать", "parchment")
			replay_btn.custom_minimum_size = Vector2(214, 34)
			replay_btn.pressed.connect(_on_personal_story_launch_pressed.bind(arc_id))
			act_col.add_child(replay_btn)

	PopuhovoTheme.set_scroll_children_pass(_stories_vbox)
	if _stories_scroll != null:
		call_deferred("_restore_scroll_vertical", _stories_scroll, prev_scroll)


func _resolve_vn_portrait_path(portrait_id: String) -> String:
	if portrait_id == "elder_mole" or portrait_id == "dungeon_elder_mole":
		return PATH_PORTRAIT_ELDER_MOLE
	if portrait_id == "agent_puhpuher":
		return PATH_PORTRAIT_AGENT_PUHPUHER
	return PopuhovoTheme.get_portrait_path(portrait_id)


func _get_vn_trait_tex(trait_id: String) -> Texture2D:
	match trait_id:
		"care":
			return TEX_VN_CARE
		"mischief":
			return TEX_VN_MISCHIEF
		"wisdom":
			return TEX_VN_WISDOM
		_:
			var tdef: Dictionary = DataRegistry.get_vn_trait(trait_id)
			var ipath: String = str(tdef.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				return load(ipath) as Texture2D
			return TEX_PUHTESTAT


func _roman_chapter(num: int) -> String:
	match num:
		1:
			return "I"
		2:
			return "II"
		3:
			return "III"
		4:
			return "IV"
		5:
			return "V"
		6:
			return "VI"
		7:
			return "VII"
		_:
			return str(num)


func _ru_decisions_word(n: int) -> String:
	var mod100: int = n % 100
	var mod10: int = n % 10
	if mod100 >= 11 and mod100 <= 14:
		return "сюжетных решений"
	if mod10 == 1:
		return "сюжетное решение"
	if mod10 >= 2 and mod10 <= 4:
		return "сюжетных решения"
	return "сюжетных решений"


func _make_vn_action_btn(label_text: String, style_kind: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14 if style_kind == "gold" else 13)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.34, 0.24, 0.78))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.80, 0.55))
	btn.add_theme_constant_override("outline_size", 1)

	if style_kind == "gold":
		btn.custom_minimum_size = Vector2(168, 40)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", _make_flat_btn_style(Color("#f7ca62"), Color("#b3731c"), 7, 7))
		btn.add_theme_stylebox_override("hover", _make_flat_btn_style(Color("#ffdc7d"), Color("#c78420"), 7, 7))
		btn.add_theme_stylebox_override("pressed", _make_flat_btn_style(Color("#e6b54a"), Color("#9c6014"), 8, 6))
	elif style_kind == "parchment":
		btn.custom_minimum_size = Vector2(168, 40)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", _make_flat_btn_style(Color("#efe2b8"), Color("#9d7743"), 7, 7))
		btn.add_theme_stylebox_override("hover", _make_flat_btn_style(Color("#f9eec6"), Color("#b2884e"), 7, 7))
		btn.add_theme_stylebox_override("pressed", _make_flat_btn_style(Color("#dfd09c"), Color("#876436"), 8, 6))
	else:
		btn.custom_minimum_size = Vector2(124, 38)
		btn.disabled = true
		btn.add_theme_stylebox_override("normal", _make_flat_btn_style(Color("#e6dcc8"), Color("#c4b296"), 6, 6))
		btn.add_theme_stylebox_override("disabled", _make_flat_btn_style(Color("#e6dcc8"), Color("#c4b296"), 6, 6))
	return btn


func _make_star_quality_badge(stars: int) -> PanelContainer:
	var clamped: int = clampi(stars, 1, 3)
	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	if clamped >= 3:
		sb.bg_color = Color("#fff0b5")
		sb.border_color = Color("#d48c14")
	elif clamped == 2:
		sb.bg_color = Color("#fbf2d6")
		sb.border_color = Color("#c4963c")
	else:
		sb.bg_color = Color("#f5ecd8")
		sb.border_color = Color("#b89a66")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	badge.add_theme_stylebox_override("panel", sb)

	var star_str: String = "★★★" if clamped >= 3 else ("★★" if clamped == 2 else "★")
	var txt_col: Color = Color("#8f5200") if clamped >= 3 else Color("#7a5112")
	var lbl := PopuhovoTheme.make_label(star_str, 12, txt_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	badge.add_child(lbl)
	badge.tooltip_text = "Сияющее качество ★★★" if clamped >= 3 else ("Отборное качество ★★" if clamped == 2 else "Обычное качество ★")
	return badge


func _format_item_effects(def: Dictionary) -> String:
	if not bool(def.get("usable", true)):
		return "Ингредиент для рецептов"
	var parts: Array[String] = []
	var hg := int(def.get("hunger", 0))
	var eg := int(def.get("energy", 0))
	var gg := int(def.get("groom", 0))
	var cg := int(def.get("cleanliness", 0))
	var fd := int(def.get("fluff_delta", 0))
	if hg > 0:
		parts.append("+%d%% сыт." % hg)
	if eg > 0:
		parts.append("+%d%% энерг." % eg)
	if gg > 0:
		parts.append("+%d%% подпуш." % gg)
	if cg > 0:
		parts.append("+%d%% чист." % cg)
	if fd != 0:
		parts.append("%+d%% пуш." % fd)
	if float(def.get("well_rested_sec", 0.0)) > 0.0:
		parts.append("бодрость")
	if bool(def.get("cures_trepuh", false)):
		parts.append("снимает репьи")
	elif bool(def.get("resets_streak", false)) or bool(def.get("is_pea", false)):
		parts.append("сброс сладкого")
	return " · ".join(parts) if not parts.is_empty() else "Полезный предмет"


func _refresh_pass_panel() -> void:
	if _holo_pass != null:
		_holo_pass.refresh_data()
	if _pass_summary != null:
		var crown_s := "Золотая (100%)" if FluffSystem.is_gold_crown() else ("%d%%" % FluffSystem.crown_progress)
		var state_s := "Затрепушён!" if FluffSystem.is_trepuh_state() else ("Пухёность %d%%" % FluffSystem.fluffiness)
		var ach_total := maxi(16, DataRegistry.achievements.size())
		_pass_summary.text = "• Корона: %s\n• Состояние: %s\n• Глава сюжета: %d / 5\n• Уход в чаще и болотах: %d / 7\n• Уют гнёздышка: %d / %d ★\n• Наклейки в Альбоме: %d / %d ★" % [
			crown_s, state_s, mini(FluffSystem.story_arc, 5), FluffSystem.get_groomed_wild_count(),
			FluffSystem.get_nest_cozy_score(), FluffSystem.get_max_nest_cozy_score(),
			FluffSystem.unlocked_achievements.size(), ach_total,
		]
	if _pass_demo_btn != null and _holo_pass != null:
		_pass_demo_btn.text = DataRegistry.loc("PASS_BTN_PAUSE" if _holo_pass.demo_playing else "PASS_BTN_DEMO")
	if _pass_flip_btn != null and _holo_pass != null:
		_pass_flip_btn.text = DataRegistry.loc("PASS_BTN_DAY" if _holo_pass.force_night else "PASS_BTN_FLIP")


func _refresh_basket(reset_scroll: bool = false) -> void:
	if _basket_grid == null:
		return
	var prev_scroll := 0
	if _basket_scroll != null:
		_cancel_scroll_tween(_basket_scroll)
		prev_scroll = 0 if reset_scroll else _basket_scroll.scroll_vertical
		if reset_scroll:
			_basket_scroll.scroll_vertical = 0

	for ch in _basket_grid.get_children():
		_basket_grid.remove_child(ch)
		ch.queue_free()

	var show_clue_tab: bool = _is_barrier_investigation_visible() or _has_any_owned_clue_item()
	if not show_clue_tab and _basket_filter == "clue":
		_basket_filter = "all"

	for fk in _basket_filter_btns.keys():
		var fb := _basket_filter_btns[fk] as Button
		if fb != null:
			if str(fk) == "clue":
				fb.visible = show_clue_tab
			fb.modulate = Color(1.0, 0.96, 0.72, 1.0) if str(fk) == _basket_filter else Color(0.88, 0.84, 0.80, 0.88)

	if _basket_build_btn != null:
		var is_decor_tab: bool = (_basket_filter == "decor")
		var build_unlocked: bool = FluffSystem.is_feature_unlocked("nest_build")
		_basket_build_btn.visible = is_decor_tab
		if is_decor_tab:
			_basket_build_btn.text = "Расставить [B]" if build_unlocked else "Расставить [B] (закр.)"
			_basket_build_btn.modulate = Color.WHITE if build_unlocked else Color(0.76, 0.72, 0.68, 0.88)
			_basket_build_btn.tooltip_text = (
				"Обустроить гнёздышко и дворик [B]"
				if build_unlocked
				else _get_nest_build_lock_hint()
			)

	if _basket_filter == "decor":
		_refresh_nest_decor_cards()
		PopuhovoTheme.set_scroll_children_pass(_basket_grid)
		if _basket_scroll != null:
			call_deferred("_restore_scroll_vertical", _basket_scroll, prev_scroll)
		return

	var total_owned := 0
	var display_owned: Array[String] = []
	var display_empty: Array[String] = []
	for item_k in DataRegistry.items.keys():
		var iid := str(item_k)
		var def := DataRegistry.get_item(iid)
		var cnt := int(FluffSystem.inventory.get(iid, 0))
		total_owned += cnt
		var cat := str(def.get("category", "berry"))
		var is_clue: bool = _is_story_clue_item(iid, def)
		if _basket_filter == "all":
			if cnt > 0:
				display_owned.append(iid)
			elif not is_clue and (cat == "berry" or cat == "forage"):
				display_empty.append(iid)
		elif _basket_filter == "forage":
			if cat != "forage" and not is_clue:
				continue
			if cnt > 0:
				display_owned.append(iid)
			elif not is_clue:
				display_empty.append(iid)
		elif _basket_filter == "clue":
			if not is_clue:
				continue
			if cnt > 0:
				display_owned.append(iid)
		else:
			if cat != _basket_filter:
				continue
			if cnt > 0:
				display_owned.append(iid)
			else:
				display_empty.append(iid)

	if _basket_filter == "clue":
		display_owned.sort_custom(func(a: String, b: String) -> bool:
			var ia: int = BARRIER_CLUE_ITEM_IDS.find(a)
			var ib: int = BARRIER_CLUE_ITEM_IDS.find(b)
			if ia != -1 or ib != -1:
				if ia == -1:
					return false
				if ib == -1:
					return true
				return ia < ib
			return a < b
		)
	else:
		display_owned.sort()
	display_empty.sort()
	var ordered := display_owned
	ordered.append_array(display_empty)

	if _basket_count_lbl != null:
		if _basket_filter == "clue":
			_basket_count_lbl.text = "Расследование Барьера · Улики: %d / 5" % _count_barrier_clues()
		else:
			_basket_count_lbl.text = "Личных вещей: %d шт." % total_owned

	if _basket_filter == "clue" and ordered.is_empty():
		var empty_clue_card := PanelContainer.new()
		empty_clue_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_clue_card.add_theme_stylebox_override("panel", _make_clue_basket_card_style())
		var ec_lbl := PopuhovoTheme.make_label(
			"Пока ни одной улики Барьера не собрано. Расспроси Суетуна у Западного края — с него начинается расследование!",
			14,
			Color("#184E2B"),
			HORIZONTAL_ALIGNMENT_LEFT
		)
		ec_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_clue_card.add_child(ec_lbl)
		_basket_grid.add_child(empty_clue_card)

	for item_id in ordered:
		var def := DataRegistry.get_item(item_id)
		var count := int(FluffSystem.inventory.get(item_id, 0))
		var owned := count > 0
		var icon_path := str(def.get("icon", ""))
		var item_name := DataRegistry.loc(str(def.get("name_key", item_id)))
		var is_usable := bool(def.get("usable", true))
		var cat := str(def.get("category", "berry"))
		var is_clue_item: bool = _is_story_clue_item(item_id, def)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", _make_clue_basket_card_style() if is_clue_item else _make_basket_card_style(owned))
		var b_guide: Dictionary = PopuhovoTheme.build_item_guide_info(item_id)
		card.tooltip_text = str(b_guide.get("full_tooltip", ""))
		var b_iid := item_id
		var b_usable := is_usable
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				var mpos: Vector2 = get_viewport().get_mouse_position()
				var opts: Dictionary = {}
				if b_usable:
					opts["on_use"] = func() -> void: FluffSystem.use_item(b_iid)
				ItemGuidePopup.show_for_item(self, b_iid, mpos, opts)
				card.accept_event()
		)
		_basket_grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 8)
		card.add_child(hbox)

		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(44, 44)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(owned))
		hbox.add_child(slot)

		var ico := TextureRect.new()
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			ico.texture = load(icon_path)
		elif is_clue_item:
			ico.texture = TEX_VN_WISDOM
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(30, 30)
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.modulate.a = 1.0 if owned else 0.45
		slot.add_child(ico)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 1)
		hbox.add_child(info)

		var pin_prefix := "★ " if FluffSystem.is_hotbar_pinned(item_id) else ""
		var title_col := PopuhovoTheme.INK_DARK if owned else Color(0.36, 0.25, 0.16, 0.85)
		var best_stars: int = 0
		if FluffSystem.has_method("get_item_best_stars"):
			best_stars = int(FluffSystem.call("get_item_best_stars", item_id))
		var title_row := HBoxContainer.new()
		title_row.add_theme_constant_override("separation", 6)
		info.add_child(title_row)
		var item_title_lbl := PopuhovoTheme.make_label("%s%s (×%d)" % [pin_prefix, item_name, count], 15, title_col, HORIZONTAL_ALIGNMENT_LEFT, true)
		item_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_row.add_child(item_title_lbl)
		if best_stars >= 2:
			title_row.add_child(_make_star_quality_badge(best_stars))
		var eff_lbl := PopuhovoTheme.make_label(_format_basket_item_desc(item_id, def), 13, Color("#245E38") if is_clue_item else PopuhovoTheme.INK_MUTED)
		eff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(eff_lbl)

		if is_usable:
			var pinned := FluffSystem.is_hotbar_pinned(item_id)
			var pin_btn := _make_compact_tab_btn("★" if pinned else "☆", "", 15, Vector2(38, 36), 10)
			pin_btn.modulate = Color(1.0, 0.92, 0.45, 1.0) if pinned else Color(0.84, 0.80, 0.76, 0.88)
			pin_btn.tooltip_text = "Закрепить в быстром кармашке [1–6]"
			var p_iid := item_id
			pin_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			pin_btn.pressed.connect(func() -> void:
				FluffSystem.toggle_hotbar_pin(p_iid)
			)
			hbox.add_child(pin_btn)

			var is_care := (cat == "craft")
			var verb := "Применить" if is_care else "Съесть"
			var use_btn := _make_basket_use_btn(verb, owned, not is_care)
			use_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			use_btn.disabled = not owned
			var u_iid := item_id
			use_btn.pressed.connect(func() -> void: FluffSystem.use_item(u_iid))
			hbox.add_child(use_btn)
		elif is_clue_item:
			var clue_idx: int = BARRIER_CLUE_ITEM_IDS.find(item_id)
			var clue_badge_txt: String = "✦ Улика %d/5" % (clue_idx + 1) if clue_idx >= 0 else ("★ Реликвия" if (cat == "treasure" or cat == "relic") else "★ Улика")
			var clue_badge_col: Color = Color("#2A7B47") if (clue_idx >= 0 or cat != "treasure") else Color("#9C6B1E")
			hbox.add_child(_make_quest_legend_pill(clue_badge_txt, clue_badge_col, Color("#FFFDF5")))
		else:
			var tag_wrap := MarginContainer.new()
			tag_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tag_wrap.add_theme_constant_override("margin_right", 4)
			tag_wrap.add_child(PopuhovoTheme.make_label("Для рецептов", 12, Color("6c5234"), HORIZONTAL_ALIGNMENT_RIGHT, false, true))
			hbox.add_child(tag_wrap)

	if _basket_filter == "clue":
		_satiety_note.text = "Собери все 5 улик по долине и покажи их Дракону Ларну в Замке, чтобы раскрыть тайну Западного Барьера!"
	else:
		_satiety_note.text = "Ягоды подряд: %d/3 (3-я даёт боль в животике; чай, блюдо или горошек сбрасывают) · ПКМ по карточке — от чего помогает" % FluffSystem.fruit_streak
	PopuhovoTheme.set_scroll_children_pass(_basket_grid)
	if _basket_scroll != null:
		call_deferred("_restore_scroll_vertical", _basket_scroll, prev_scroll)


func _refresh_nest_decor_cards() -> void:
	var cozy := FluffSystem.get_nest_cozy_score()
	var max_cozy := FluffSystem.get_max_nest_cozy_score()
	var bonus_sec := FluffSystem.get_nest_rest_bonus_sec()
	if _basket_count_lbl != null:
		_basket_count_lbl.text = "Уют: %d/%d ★ · +%dс сна" % [cozy, max_cozy, bonus_sec]

	for d: Dictionary in DataRegistry.nest_decor:
		var did := str(d.get("id", ""))
		var placed := FluffSystem.is_nest_decor_placed(did)
		var unlocked := FluffSystem.is_nest_decor_unlocked(did)
		var can_place := FluffSystem.can_place_nest_decor(did)
		var dname := DataRegistry.loc(str(d.get("name_key", did)))
		var floor_num := int(d.get("floor", 1))
		var pts := int(d.get("cozy_points", 1))
		var rest_s := int(d.get("rest_bonus_sec", 0))
		var st := str(d.get("source_type", ""))
		var avail := placed or unlocked or can_place

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card.add_theme_stylebox_override("panel", _make_basket_card_style(avail))
		_basket_grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 8)
		card.add_child(hbox)

		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(44, 44)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(avail))
		hbox.add_child(slot)

		var spr_p := "res://assets/original/interior/%s" % str(d.get("sprite", ""))
		var ico := TextureRect.new()
		if ResourceLoader.exists(spr_p):
			ico.texture = load(spr_p)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(32, 32)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.modulate.a = 1.0 if avail else 0.45
		slot.add_child(ico)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 2)
		hbox.add_child(info)

		var title_s := ("✓ " + dname) if placed else dname
		var title_lbl := PopuhovoTheme.make_label(title_s, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(title_lbl)

		var meta_lbl := PopuhovoTheme.make_label("%d-й эт. · +%d ★ · +%dс бодрости" % [floor_num, pts, rest_s], 12, Color(0.62, 0.38, 0.06, 1.0), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(meta_lbl)

		var src_txt := ""
		var src_col := PopuhovoTheme.INK_MUTED
		if placed:
			src_txt = "Стоит в Королевском гнёздышке"
			src_col = Color(0.18, 0.50, 0.26, 1.0)
		elif unlocked:
			src_txt = "Открыто · можно поставить"
			src_col = Color(0.18, 0.50, 0.26, 1.0)
		elif st == "craft_item":
			var iid := str(d.get("item_id", ""))
			var idef := DataRegistry.get_item(iid)
			var iname := DataRegistry.loc(str(idef.get("name_key", iid)))
			var have := int(FluffSystem.inventory.get(iid, 0))
			src_txt = "Нужно: %s (%d/1)" % [iname, have]
			src_col = Color(0.18, 0.50, 0.26, 1.0) if have > 0 else PopuhovoTheme.WARN_TEXT
		elif st == "friendship":
			var vid := str(d.get("villager", ""))
			var pdef := DataRegistry.get_popushok(vid)
			var vname := DataRegistry.loc(str(pdef.get("name_key", vid)))
			src_txt = "Дружба: %s (%d/5 ♥)" % [vname, FluffSystem.get_villager_hearts(vid)]
		elif st == "milestone":
			if str(d.get("milestone", "")) == "aurora_beacon":
				src_txt = "Маяк Северного сияния (Глава V)"
			else:
				src_txt = "Уход в чаще и болотах: %d/7" % FluffSystem.get_groomed_wild_count()

		var src_lbl := PopuhovoTheme.make_label(src_txt, 12, src_col)
		src_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(src_lbl)

		var btn_txt := "Убрать" if placed else ("Поставить" if can_place else ("Смастерить" if st == "craft_item" else "Закрыто"))
		var act_btn := _make_compact_tab_btn(btn_txt, "", 13, Vector2(106, 36), 14)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.disabled = (not placed) and (not can_place)
		var c_did := did
		act_btn.pressed.connect(func() -> void:
			var res := FluffSystem.toggle_nest_decor(c_did)
			if bool(res.get("ok", false)) and bool(res.get("placed", false)):
				AudioSystem.play_celebrate_chord()
		)
		hbox.add_child(act_btn)

	if _satiety_note != null:
		_satiety_note.text = "Украшай Королевское гнёздышко — уют продлевает «Бодрость» и усиливает отдых после сна!"


func _refresh_craft(reset_scroll: bool = false) -> void:
	if _craft_grid == null:
		return
	var prev_scroll := 0
	if _craft_scroll != null:
		_cancel_scroll_tween(_craft_scroll)
		prev_scroll = 0 if reset_scroll else _craft_scroll.scroll_vertical
		if reset_scroll:
			_craft_scroll.scroll_vertical = 0

	for ch in _craft_grid.get_children():
		_craft_grid.remove_child(ch)
		ch.queue_free()

	for ck in _craft_filter_btns.keys():
		var cb := _craft_filter_btns[ck] as Button
		if cb != null:
			cb.modulate = Color(1.0, 0.96, 0.72, 1.0) if str(ck) == _craft_filter else Color(0.88, 0.84, 0.80, 0.88)

	var is_cauldron := (_craft_filter == "cauldron")
	if _craft_scroll != null:
		_craft_scroll.visible = not is_cauldron
	if _craft_footer != null:
		_craft_footer.visible = not is_cauldron
	if _cauldron_panel != null:
		_cauldron_panel.visible = is_cauldron
		if is_cauldron:
			if _craft_station_lbl != null:
				_craft_station_lbl.text = "✦ Волшебный котёл-эксперимент"
			if _craft_mastery_lbl != null:
				_craft_mastery_lbl.text = "Опыты: %d/4 · Рецепты: %d/%d ★" % [FluffSystem.discovered_cauldron_combos.size(), FluffSystem.crafted_recipes.size(), DataRegistry.recipes.size()]
			_cauldron_panel.refresh()
			return

	if _craft_station_lbl != null:
		match _active_station:
			"bakery":
				_craft_station_lbl.text = "★ Печь Пекарни в дупле"
			"herbalist":
				_craft_station_lbl.text = "✦ Котёл Грибной лечебной"
			"hearth":
				_craft_station_lbl.text = "♥ Домашний очаг"
			_:
				_craft_station_lbl.text = "◆ Походное рукоделие"

	if _craft_mastery_lbl != null:
		_craft_mastery_lbl.text = "Освоено: %d / %d ★" % [FluffSystem.crafted_recipes.size(), DataRegistry.recipes.size()]

	var station_names := {
		"camp": "Походный",
		"hearth": "Очаг",
		"bakery": "Пекарня",
		"herbalist": "Лечебная",
	}
	var station_need := {
		"hearth": "Нужен очаг",
		"bakery": "Нужна Пекарня",
		"herbalist": "Нужна Лечебная",
	}

	var list := DataRegistry.get_recipes_for_station(_craft_filter)
	for rec: Dictionary in list:
		var rid := str(rec.get("id", ""))
		var st := str(rec.get("station", "camp"))
		var res_id := str(rec.get("result_item", rid))
		var rdef := DataRegistry.get_item(res_id)
		var r_name := DataRegistry.loc(str(rdef.get("name_key", res_id)))
		var r_icon := str(rdef.get("icon", ""))
		var r_cat := str(rdef.get("category", "dish"))
		var crafted_before := FluffSystem.is_recipe_crafted(rid)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		var r_guide: Dictionary = PopuhovoTheme.build_item_guide_info(res_id, rid)
		card.tooltip_text = str(r_guide.get("full_tooltip", ""))
		var rg_iid := res_id
		var rg_rid := rid
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				var mpos: Vector2 = get_viewport().get_mouse_position()
				ItemGuidePopup.show_for_item(self, rg_iid, mpos, {"recipe_id": rg_rid})
				card.accept_event()
		)
		_craft_grid.add_child(card)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(44, 44)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(FluffSystem.can_craft(rid)))
		row.add_child(slot)

		var ico := TextureRect.new()
		if ResourceLoader.exists(r_icon):
			ico.texture = load(r_icon)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(30, 30)
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		slot.add_child(ico)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var r_title_lbl := PopuhovoTheme.make_label(r_name, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		r_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(r_title_lbl)
		var badge_txt := "★ Освоен" if crafted_before else "+%d%% Короны" % int(rec.get("crown_first_bonus", 2))
		var badge_col := Color(0.22, 0.52, 0.28, 1.0) if crafted_before else Color(0.68, 0.44, 0.08, 1.0)
		if rid == "mint_coffee" and FluffSystem.is_swamp_coffee_quest_active():
			badge_txt = "★ Заказ Хозяина Болот (+%d%% Короны)" % int(rec.get("crown_first_bonus", 3))
			badge_col = Color(0.76, 0.36, 0.04, 1.0)
		var r_badge_lbl := PopuhovoTheme.make_label(badge_txt, 12, badge_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		info.add_child(r_badge_lbl)

		var st_eff := "%s · %s" % [str(station_names.get(st, st)), _format_item_effects(rdef)]
		var eff_lbl := PopuhovoTheme.make_label(st_eff, 12, PopuhovoTheme.INK_MUTED)
		eff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(eff_lbl)

		var ing_row := HFlowContainer.new()
		ing_row.add_theme_constant_override("h_separation", 8)
		ing_row.add_theme_constant_override("v_separation", 2)
		info.add_child(ing_row)
		var ings: Dictionary = rec.get("ingredients", {})
		for ing_k in ings.keys():
			var iid := str(ing_k)
			var req := int(ings[ing_k])
			var have := int(FluffSystem.inventory.get(iid, 0))
			var idef := DataRegistry.get_item(iid)
			var chip := HBoxContainer.new()
			chip.add_theme_constant_override("separation", 3)
			ing_row.add_child(chip)
			var i_tex := TextureRect.new()
			var ip := str(idef.get("icon", ""))
			if ResourceLoader.exists(ip):
				i_tex.texture = load(ip)
			i_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			i_tex.custom_minimum_size = Vector2(14, 14)
			i_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			i_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			chip.add_child(i_tex)
			var iname := DataRegistry.loc(str(idef.get("name_key", iid)))
			var col := Color(0.18, 0.48, 0.22, 1.0) if have >= req else PopuhovoTheme.WARN_TEXT
			chip.add_child(PopuhovoTheme.make_label("%s %d/%d" % [iname, have, req], 12, col, HORIZONTAL_ALIGNMENT_LEFT, false, true))

		var station_ok := (st == "camp") or (_active_station == st) or ((_active_station == "bakery" or _active_station == "herbalist") and st == "hearth")
		var can_make := station_ok and FluffSystem.can_craft(rid)
		var btn_label := ("Готовить" if r_cat == "dish" else "Сделать") if station_ok else str(station_need.get(st, "Нужна печь"))
		if station_ok and not FluffSystem.can_craft(rid):
			btn_label = "Мало даров"
		var make_btn := _make_compact_tab_btn(btn_label, "", 13, Vector2(114, 40), 16)
		make_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		make_btn.disabled = not can_make
		var c_rid := rid
		var c_at_st := (_active_station == st)
		make_btn.pressed.connect(func() -> void:
			var res := FluffSystem.craft_recipe(c_rid, c_at_st)
			if bool(res.get("ok", false)):
				if bool(res.get("first_time", false)) or bool(res.get("bonus", false)):
					AudioSystem.play_celebrate_chord()
				else:
					AudioSystem.play_berry_pick()
				if _craft_feedback_lbl != null:
					var msg := "★ Впервые! +%d%% Короны" % int(rec.get("crown_first_bonus", 2)) if bool(res.get("first_time", false)) else ("★ Бонусная порция ×2!" if bool(res.get("bonus", false)) else "Готово!")
					_craft_feedback_lbl.text = msg
				_refresh_craft()
				_refresh_basket()
		)
		row.add_child(make_btn)

	PopuhovoTheme.set_scroll_children_pass(_craft_grid)
	if _craft_scroll != null:
		call_deferred("_restore_scroll_vertical", _craft_scroll, prev_scroll)


func _refresh_folk() -> void:
	if _folk_grid == null:
		return
	if _folk_date_lbl != null:
		_folk_date_lbl.text = "Сегодня: %s (Год %d) · Рост: крошки (~100 г) с ладошку, Гнездюх вдвое крупнее, люди и драконы в 3–4 раза выше" % [TimeSystem.get_date_label(), TimeSystem.year]
	var prev_scroll := 0
	if _folk_scroll != null:
		_cancel_scroll_tween(_folk_scroll)
		prev_scroll = _folk_scroll.scroll_vertical
	for ch in _folk_grid.get_children():
		_folk_grid.remove_child(ch)
		ch.queue_free()

	var snezhinka_saved := FluffSystem.is_snezhinka_rescued()
	var snezhinka_desc := "Кто-то очень стеснительный запутался в репейнике на юго-востоке. Принеси ягодку и бережно помоги отмыться!"
	if FluffSystem.is_snezhinka_with_gnezdyuh():
		snezhinka_desc = "Маленькая северная Снежинка, спасённая из колючек! Теперь греется в садике Гнездюха под его большим пушистым хвостом."
	elif snezhinka_saved:
		snezhinka_desc = "Спасённая тобой из колючек маленькая застенчивая Снежинка! Проводи её в садик Гнездюха."
	var snezhinka_acc := "snowflake" if snezhinka_saved else "trepuh_burrs"
	if snezhinka_saved and FluffSystem.is_snezhinka_missing_snowflake():
		snezhinka_acc = "none"
		snezhinka_desc = "Маленькая северная Снежинка в беде: озорные трепухи утащили её волшебную снежинку в Терновую чащу!"
	var entries := [
		{
			"type": "popushok",
			"species": "trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby",
			"acc": "trepuh_burrs" if FluffSystem.is_trepuh_state() else ("crown_gold" if FluffSystem.is_gold_crown() else "crown_grey"),
			"name": "Уголёк — Королевский попух (Ты)" if FluffSystem.is_gold_crown() else "Уголёк — юный Королевский попушочек (Ты)",
			"desc": "Чёрный как уголёк малыш с золотыми глазками и окрепшими крылышками. Только вышел из садика Гнездюха — добрые дела зажгут твою корону золотом.",
		},
		{
			"type": "popushok",
			"species": "snezhik" if snezhinka_saved else "wild_trepuh",
			"acc": snezhinka_acc,
			"name": DataRegistry.loc("CHAR_SNEZHIK" if snezhinka_saved else "CHAR_WILD_TREPUH"),
			"desc": snezhinka_desc,
		},
		{
			"type": "popushok",
			"species": "gnezdyuh",
			"acc": "gnezdyuh_tail",
			"name": DataRegistry.loc("CHAR_BABY_GNEZDYUH"),
			"desc": "Самый первый и самый крупный попух: пухленький, коричневый как кокос, с большими щёчками и огромным хвостом-одеялом. Главный воспитатель садика, никогда не трепушится.",
		},
		{
			"type": "popushok",
			"species": "mint_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_MINT_POPUH"),
			"desc": "Учёный мятный пушочек в круглых очёчках и с двумя свежими ростками мяты на макушке! Преподаёт в лесной школе и напевает у Хрустального берега.",
		},
		{
			"type": "popushok",
			"species": "solar_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_SOLAR_POPUH"),
			"desc": "Крупный дневной страж в золотой «львиной» гривке с кисточками на ушках! Хранит Тёплые источники и следит, чтобы варежки и перья не намокли.",
		},
		{
			"type": "popushok",
			"species": "fire_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_FIRE_POPUH"),
			"desc": "Озорной ярко-рыжий попух с тёмными ушками и живым огоньком на макушке! Греет котёл на площади, варит утренний кофе и тайком опекает Лечебного попуха.",
		},
		{
			"type": "popushok",
			"species": "strawberry_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_STRAWBERRY_POPUH"),
			"desc": "Крошечная нежно-розовая «пушинка» (~100 г) с хохолком и алым бантиком! Модница, хозяйка пухосалона и оранжереи, обожает ягоды и очень впечатлительна от обидных стихов.",
		},
		{
			"type": "popushok",
			"species": "blueberry_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_BLUEBERRY_POPUH"),
			"desc": "Крупный и сильный чёрно-фиолетовый поэт-несун с огромными крыльями, лавандовым шарфиком и пером за ушком. Робко ухаживает за Клубничной попушечкой.",
		},
		{
			"type": "popushok",
			"species": "healer_popuh" if FluffSystem.healer_washed else "healer_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_HEALER_POPUH" if FluffSystem.healer_washed else "CHAR_HEALER_TREPUH"),
			"desc": "Белый голубоглазый альбинос без снежинки на лбу! Ворчун-травник из Грибной лечебной, иногда срывается в репьи и сочиняет хулиганские рифмы." if not FluffSystem.healer_washed else "Отмытый белый голубоглазый Лечебный попух с травнической сумочкой! Признался в шалости со стихами и снова варит нежно-зелёные бальзамы.",
		},
		{
			"type": "popushok",
			"species": "lingon_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_LINGON_POPUH"),
			"desc": "Шустрый брусничный следопыт в листике-беретике с двумя алыми ягодками! Дежурит у западного мостика Терновой чащи и подсказывает дорогу к ягодной рощице.",
		},
		{
			"type": "popushok",
			"species": "marsh_popuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_MARSH_POPUH"),
			"desc": "Спокойный хранитель Волшебных болот на севере-востоке за Ивовой аркой. Носит кувшинку и дружит с изумрудным болотным огоньком.",
		},
		{
			"type": "popushok",
			"species": "swamp_master",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_SWAMP_MASTER"),
			"status": "✦ Тёплый купол открыт" if FluffSystem.swamp_blessing_done else "Волшебные болота и Западный барьер",
			"status_color": Color(0.24, 0.56, 0.34, 1.0) if FluffSystem.swamp_blessing_done else PopuhovoTheme.INK_MUTED,
			"desc": "Бессмертный двухсотлетний хранитель с длинными зелёными кудрями, рубиновыми глазами и ветвистыми рогами, в которых спят 2–3 разноцветных попушка. Любит крепкий кофе, собирает деревянные гребешки, играет в прятки с горошком и укрывает малышей Тёплым куполом.",
		},
		{
			"type": "popushok",
			"species": "larn",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_LARN"),
			"status": "★ Пироговый суд пройден" if FluffSystem.castle_pie_trial_done else "Драконий замок (Глава VI)",
			"status_color": Color(0.24, 0.48, 0.74, 1.0) if FluffSystem.castle_pie_trial_done else PopuhovoTheme.INK_MUTED,
			"desc": "Древний ледяной дракон с длинными иссиня-чёрными волосами, светло-голубыми глазами и тёмно-синим плащом с мехом. Архитектор, хранитель летописей и строгий, но заботливый отчим принца Оци: когда-то Ларн дал слово матери Оци оберегать огненного наследника и приютил его в своём северном замке.",
		},
		{
			"type": "popushok",
			"species": "otsi",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_OTSI"),
			"status": "♪ Спектакль в 4 актах открыт" if FluffSystem.castle_pie_trial_done else "Драконий замок (Глава VI)",
			"status_color": Color(0.76, 0.24, 0.28, 1.0) if FluffSystem.castle_pie_trial_done else PopuhovoTheme.INK_MUTED,
			"desc": "Наследный принц-повелитель огня с длинной тяжёлой тёмной косой до щиколоток, дымчато-серыми глазами и в багряном кафтане с золотой вышивкой. Пасынок и воспитанник Дракона Ларна, который учит его этикету в северном замке — хотя сам Оци куда больше любит печь ягодные пироги и катать попушков на косе.",
		},
		{
			"type": "popushok",
			"species": "frost_elder",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_FROST_ELDER"),
			"status": "Северные Снежные вершины",
			"status_color": Color(0.24, 0.44, 0.68, 1.0),
			"desc": "Мудрый бело-голубой Снежик в сапфировом шарфике с ледяной снежинкой на лбу. Хранит Маяк Северного сияния и ждёт вестей о маленькой Снежинке.",
		},
		{
			"type": "popushok",
			"species": "aurora_snezhik",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_AURORA_SNEZHIK"),
			"status": "Северные Снежные вершины",
			"status_color": Color(0.24, 0.44, 0.68, 1.0),
			"desc": "Нежная сиренево-бирюзовая Снежинка с мерцающим ажурным ореолом. Собирает полярные льдинки у Зеркального озера и рисует узоры на инее.",
		},
		{
			"type": "popushok",
			"species": "pine_snezhik",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_PINE_SNEZHIK"),
			"status": "Северные Снежные вершины",
			"status_color": Color(0.24, 0.44, 0.68, 1.0),
			"desc": "Уютный кремовый Снежик в красной вязаной шапочке с помпоном! Топит кедровый домик на перевале и печёт сдобное печенье с кедровыми шишками.",
		},
		{
			"type": "popushok",
			"species": "bramble_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_BRAMBLE_TREPUH"),
			"status": "✦ Ухожен · Терновая чаща" if FluffSystem.is_wild_popushok_groomed("bramble_trepuh") else "Затрепушённый · Терновая чаща",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("bramble_trepuh") else Color("8a5a2b"),
			"desc": "Расчёсанный попух из Терновой чащи без единой колючки. Иногда всё ещё по-свойски ворчит, но уже пускает гостей поближе и охотно болтает." if FluffSystem.is_wild_popushok_groomed("bramble_trepuh") else "Ершистый попух, ушедший в Терновую чащу и обросший колючими веточками тёрна. Принципиально не моется и ворчит на гостей.",
		},
		{
			"type": "popushok",
			"species": "plum_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_PLUM_TREPUH"),
			"status": "✦ Ухожен · Терновая чаща" if FluffSystem.is_wild_popushok_groomed("plum_trepuh") else "Затрепушённый · Терновая чаща",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("plum_trepuh") else Color("8a5a2b"),
			"desc": "Нежный сиреневый попушок со свежей ежевичной шёрсткой, распутанной чесалкой и бальзамом. Больше не прячется в тени бубенца и смело выходит поздороваться." if FluffSystem.is_wild_popushok_groomed("plum_trepuh") else "Застенчивый попушок, сбежавший от мыльной пены в сумрачную чащу. Запутался в лозе ежевики, но в тени бубенца чувствует себя уютно.",
		},
		{
			"type": "popushok",
			"species": "bog_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_BOG_TREPUH"),
			"status": "✦ Ухожен · Волшебные болота" if FluffSystem.is_wild_popushok_groomed("bog_trepuh") else "Затрепушённый · Волшебные болота",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("bog_trepuh") else Color("8a5a2b"),
			"desc": "Попух с Волшебных болот с сияющим грибочком на макушке и ровным шёлковым мхом на ушках. Изумрудный болотный огонёк теперь с радостью кружит рядом." if FluffSystem.is_wild_popushok_groomed("bog_trepuh") else "Попух с Волшебных болот со светящимся грибочком на макушке. Специально не счёсывает мягкий мох с ушек, чтобы в тумане было теплее.",
		},
		{
			"type": "popushok",
			"species": "bog_berry_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_BOG_BERRY_TREPUH"),
			"status": "✦ Ухожен · Волшебные болота" if FluffSystem.is_wild_popushok_groomed("bog_berry_trepuh") else "Затрепушённый · Волшебные болота",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("bog_berry_trepuh") else Color("8a5a2b"),
			"desc": "Ухоженный торфяной попух с блестящей золотистой морошкой за ушком. Теперь все сухие стебельки рогоза вычесаны, и прыгать по кочкам вдвое легче!" if FluffSystem.is_wild_popushok_groomed("bog_berry_trepuh") else "Добродушный попух с торфяных кочек, слегка затрепушившийся в рогозе. Носит золотистую морошку за ушком и знает все ягодные места.",
		},
		{
			"type": "popushok",
			"species": "pine_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_PINE_TREPUH"),
			"status": "✦ Ухожен · Терновая чаща" if FluffSystem.is_wild_popushok_groomed("pine_trepuh") else "Затрепушённый · Терновая чаща",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("pine_trepuh") else Color("8a5a2b"),
			"desc": "Тёплый лесной попух у костерка чащи без сажи и сухих иголок. Шишка на лбу блестит, а пахнет от него душистой мятой и сосновой смолкой." if FluffSystem.is_wild_popushok_groomed("pine_trepuh") else "Ворчливый попух у костерка Терновой чащи, прокопчённый дымком и обросший сосновой хвоей с шишкой на лбу. Любит греть лапки у углей.",
		},
		{
			"type": "popushok",
			"species": "sleepy_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_SLEEPY_TREPUH"),
			"status": "✦ Ухожен · Терновая чаща" if FluffSystem.is_wild_popushok_groomed("sleepy_trepuh") else "Затрепушённый · Терновая чаща",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("sleepy_trepuh") else Color("8a5a2b"),
			"desc": "Бархатный соня-попушок с бережно расчёсанным пухом под кленовым листочком набекрень. Его мягкий мох и шёрстка сияют даже в полудрёме." if FluffSystem.is_wild_popushok_groomed("sleepy_trepuh") else "Уютный соня-попушок, который так сладко спал в мягком мху, что затрепушился и обзавёлся рыжим кленовым листом набекрень.",
		},
		{
			"type": "popushok",
			"species": "grove_trepuh",
			"acc": "none",
			"name": DataRegistry.loc("CHAR_GROVE_TREPUH"),
			"status": "✦ Ухожен · Терновая чаща" if FluffSystem.is_wild_popushok_groomed("grove_trepuh") else "Затрепушённый · Терновая чаща",
			"status_color": Color(0.18, 0.50, 0.26, 1.0) if FluffSystem.is_wild_popushok_groomed("grove_trepuh") else Color("8a5a2b"),
			"desc": "Нарядный лесной собиратель в рощице за ручьём: ежевичные пятна смыты, дубовые листики и алые ягодки на макушке аккуратно уложены." if FluffSystem.is_wild_popushok_groomed("grove_trepuh") else "Лесной собиратель-попух, измазанный ежевикой и обросший дубовыми листиками с ягодками. Охраняет тайную ягодную рощицу за ручьём.",
		},
		{
			"type": "sprite",
			"path": "res://assets/placeholder/glade_nest/nest_kindergarten_twin.png",
			"name": DataRegistry.loc("CHAR_GNEZDYUH"),
			"desc": "Тёплый двойной садик на северо-западе, откуда каждый малыш отправляется в большой мир.",
		},
		{
			"type": "sprite",
			"path": "res://assets/placeholder/glade_nest/nest_mushroom_healer.png",
			"name": DataRegistry.loc("CHAR_HEALER"),
			"desc": "Грибной домик травницы на восточной опушке. Здесь пахнет лавандой, мятой и ромашкой.",
		},
	]

	var total_villagers: int = 0
	var met_villagers_count: int = 0
	var visible_entries: Array[Dictionary] = []
	for e_raw in entries:
		var e: Dictionary = e_raw as Dictionary
		if str(e.get("type", "")) == "popushok":
			total_villagers += 1
			if FluffSystem.is_villager_met(str(e.get("species", ""))):
				met_villagers_count += 1
				visible_entries.append(e)
		else:
			var sp_path: String = str(e.get("path", ""))
			if sp_path.ends_with("nest_mushroom_healer.png"):
				if FluffSystem.is_villager_met("healer_popuh") or FluffSystem.is_map_spot_discovered("village", "herbalist"):
					visible_entries.append(e)
			else:
				visible_entries.append(e)

	if _folk_date_lbl != null:
		if met_villagers_count >= total_villagers:
			_folk_date_lbl.text = "★ Все жители знакомы (%d / %d) · Сегодня: %s (Год %d)" % [met_villagers_count, total_villagers, TimeSystem.get_date_label(), TimeSystem.year]
		else:
			_folk_date_lbl.text = "Знакомства: %d / %d · Сегодня: %s (Год %d)" % [met_villagers_count, total_villagers, TimeSystem.get_date_label(), TimeSystem.year]

	for e: Dictionary in visible_entries:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_folk_grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		card.add_child(hbox)

		if str(e["type"]) == "popushok":
			var sp_id_p := str(e["species"])
			if AnimatedPopushokPortrait.is_bust_species(sp_id_p):
				var b_bg := Color(0.95, 0.91, 0.82, 1.0)
				var b_border := Color(0.42, 0.25, 0.12, 1.0)
				if sp_id_p.begins_with("larn"):
					b_bg = Color(0.89, 0.93, 0.98, 1.0)
					b_border = Color(0.30, 0.44, 0.66, 0.96)
				elif sp_id_p.begins_with("otsi"):
					b_bg = Color(0.98, 0.92, 0.86, 1.0)
					b_border = Color(0.66, 0.24, 0.24, 0.96)
				elif sp_id_p.begins_with("swamp_master"):
					b_bg = Color(0.86, 0.92, 0.82, 1.0)
					b_border = Color(0.32, 0.46, 0.28, 0.96)
				var b_slot := PopuhovoTheme.make_bust_portrait_frame(sp_id_p, b_bg, b_border, Vector2(152.0, 148.0), 2, false)
				var b_frame: Control = b_slot["frame"]
				b_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				hbox.add_child(b_frame)
			else:
				var p_center := CenterContainer.new()
				p_center.custom_minimum_size = Vector2(152.0, 136.0)
				p_center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				var p := PopuhovoTheme.make_popushok_portrait(sp_id_p, str(e["acc"]), 2)
				p_center.add_child(p)
				hbox.add_child(p_center)
		else:
			var s_center := CenterContainer.new()
			s_center.custom_minimum_size = Vector2(152.0, 136.0)
			s_center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var spr := PopuhovoTheme.make_prop_medallion(str(e["path"]), 108)
			s_center.add_child(spr)
			hbox.add_child(s_center)

		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 4)
		hbox.add_child(vbox)

		var name_lbl := PopuhovoTheme.make_label(str(e["name"]), 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(name_lbl)
		var status_txt := str(e.get("status", ""))
		if not status_txt.is_empty():
			var st_col: Color = e.get("status_color", Color("8a5a2b"))
			var st_lbl := PopuhovoTheme.make_label(status_txt, 13, st_col, HORIZONTAL_ALIGNMENT_LEFT, true)
			st_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(st_lbl)
		if str(e["type"]) == "popushok":
			var sp_id := str(e["species"])
			if sp_id != "player_baby" and sp_id != "trepuh_state":
				var hearts := FluffSystem.get_villager_hearts(sp_id)
				var h_str := ""
				for hi in range(5):
					h_str += "♥" if hi < hearts else "♡"
				var h_note := "%s  %s" % [h_str, "★ Лучший друг" if hearts >= 5 else "(%d/5)" % hearts]
				var h_lbl := PopuhovoTheme.make_label(h_note, 14, Color(0.82, 0.22, 0.34, 1.0), HORIZONTAL_ALIGNMENT_LEFT, false, true)
				h_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				vbox.add_child(h_lbl)
				var favs := FluffSystem.get_discovered_favorites(sp_id)
				var fav_names: Array[String] = []
				for fid in favs:
					var fdef := DataRegistry.get_item(str(fid))
					fav_names.append(DataRegistry.loc(str(fdef.get("name_key", fid))))
				var fav_line := "Любит: " + (", ".join(fav_names) if not fav_names.is_empty() else "? (угости в диалоге)")
				var fav_lbl := PopuhovoTheme.make_label(fav_line, 13, Color("6c5234"))
				fav_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				vbox.add_child(fav_lbl)
			var bday_sp: String = "player_baby" if sp_id == "trepuh_state" else FluffSystem.canonical_villager_id(sp_id)
			var bday_def: Dictionary = DataRegistry.get_villager_birthday(bday_sp)
			if not bday_def.is_empty():
				var b_season: String = str(bday_def.get("season", "summer"))
				var b_day: int = int(bday_def.get("day", 1))
				var is_bday_today: bool = FluffSystem.is_player_birthday_today() if bday_sp == "player_baby" else FluffSystem.is_villager_birthday_today(bday_sp)
				var b_text: String = (
					"★ СЕГОДНЯ ДЕНЬ РОЖДЕНИЯ!"
					if is_bday_today
					else "День рождения: %s, день %d" % [TimeSystem.get_season_title(b_season), b_day]
				)
				var b_chip := PanelContainer.new()
				b_chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				b_chip.mouse_filter = Control.MOUSE_FILTER_PASS
				var b_sb := StyleBoxFlat.new()
				if is_bday_today:
					b_sb.bg_color = Color(0.99, 0.88, 0.44, 0.96)
					b_sb.border_color = Color(0.76, 0.46, 0.06, 1.0)
				else:
					b_sb.bg_color = Color(0.94, 0.88, 0.75, 0.85)
					b_sb.border_color = Color(0.70, 0.54, 0.34, 0.78)
				b_sb.set_border_width_all(1)
				b_sb.set_corner_radius_all(6)
				b_sb.content_margin_left = 8
				b_sb.content_margin_right = 8
				b_sb.content_margin_top = 2
				b_sb.content_margin_bottom = 2
				b_chip.add_theme_stylebox_override("panel", b_sb)
				var b_lbl := PopuhovoTheme.make_label(
					b_text,
					12,
					Color(0.48, 0.22, 0.02, 1.0) if is_bday_today else Color(0.38, 0.24, 0.12, 1.0),
					HORIZONTAL_ALIGNMENT_LEFT,
					false,
					is_bday_today
				)
				b_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				b_chip.add_child(b_lbl)
				vbox.add_child(b_chip)
		var desc := PopuhovoTheme.make_label(str(e["desc"]), 14, PopuhovoTheme.INK_MUTED)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(desc)

	var unmet_count: int = total_villagers - met_villagers_count
	if unmet_count > 0:
		var m_card := PanelContainer.new()
		m_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		m_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_folk_grid.add_child(m_card)

		var m_hbox := HBoxContainer.new()
		m_hbox.add_theme_constant_override("separation", 12)
		m_card.add_child(m_hbox)

		var m_center := CenterContainer.new()
		m_center.custom_minimum_size = Vector2(152.0, 136.0)
		m_center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		m_hbox.add_child(m_center)

		var m_badge := PanelContainer.new()
		m_badge.custom_minimum_size = Vector2(104.0, 104.0)
		var m_sb := StyleBoxFlat.new()
		m_sb.bg_color = Color("#462814")
		m_sb.border_color = Color("#D4A446")
		m_sb.set_border_width_all(3)
		m_sb.set_corner_radius_all(52)
		m_sb.shadow_color = Color(0.18, 0.10, 0.03, 0.25)
		m_sb.shadow_size = 3
		m_badge.add_theme_stylebox_override("panel", m_sb)
		m_center.add_child(m_badge)

		var m_q := PopuhovoTheme.make_label("?", 46, Color("#F5D37B"), HORIZONTAL_ALIGNMENT_CENTER, true)
		m_q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_q.size_flags_vertical = Control.SIZE_EXPAND_FILL
		m_q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		m_badge.add_child(m_q)

		var m_vbox := VBoxContainer.new()
		m_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		m_vbox.add_theme_constant_override("separation", 5)
		m_hbox.add_child(m_vbox)

		var m_title := PopuhovoTheme.make_label("Незнакомые жители (ещё %d)" % unmet_count, 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		m_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m_vbox.add_child(m_title)

		var m_sub := PopuhovoTheme.make_label("Открываются постепенно через знакомства", 13, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_LEFT, true)
		m_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m_vbox.add_child(m_sub)

		var m_desc := PopuhovoTheme.make_label(
			"Гуляй по Попухово и дальним краям и заговаривай с пушистыми жителями — после первой беседы в альманахе появятся их портрет, история, любимые угощения и день рождения!",
			14,
			PopuhovoTheme.INK_MUTED
		)
		m_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		m_vbox.add_child(m_desc)

	PopuhovoTheme.set_scroll_children_pass(_folk_grid)
	if _folk_scroll != null:
		call_deferred("_restore_scroll_vertical", _folk_scroll, prev_scroll)
		call_deferred("_sync_scroll_nav", _folk_scroll)


func _refresh_chapters() -> void:
	if _chapters_vbox == null:
		return
	var prev_scroll := 0
	if _chapters_scroll != null:
		_cancel_scroll_tween(_chapters_scroll)
		prev_scroll = _chapters_scroll.scroll_vertical
	for ch in _chapters_vbox.get_children():
		_chapters_vbox.remove_child(ch)
		ch.queue_free()

	FluffSystem.ensure_active_orders()

	if _chapters_subtab == CHAPTERS_SUBTAB_SIDE:
		_build_side_quests_section()
		PopuhovoTheme.set_scroll_children_pass(_chapters_vbox)
		if _chapters_scroll != null:
			call_deferred("_restore_scroll_vertical", _chapters_scroll, prev_scroll)
		_update_chapters_subtab_badges()
		return

	# Main Story Header Banner
	var main_banner := PanelContainer.new()
	main_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mb_sb := StyleBoxFlat.new()
	mb_sb.bg_color = Color(0.99, 0.96, 0.87, 0.96)
	mb_sb.border_color = Color(0.76, 0.56, 0.24, 0.85)
	mb_sb.set_border_width_all(2)
	mb_sb.set_corner_radius_all(8)
	mb_sb.content_margin_left = 12
	mb_sb.content_margin_right = 12
	mb_sb.content_margin_top = 7
	mb_sb.content_margin_bottom = 7
	main_banner.add_theme_stylebox_override("panel", mb_sb)
	var mb_lbl := PopuhovoTheme.make_label(
		"★ Основная сюжетная ветка — обязательные шаги от первого дня в садике до Золотой Короны.",
		13,
		Color("#5b3416"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	mb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main_banner.add_child(mb_lbl)
	_chapters_vbox.add_child(main_banner)

	var intro_card := PanelContainer.new()
	intro_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intro_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(intro_card)

	var intro_row := HBoxContainer.new()
	intro_row.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_row.add_theme_constant_override("separation", 16)
	intro_card.add_child(intro_row)

	var intro_txt := VBoxContainer.new()
	intro_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_txt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	intro_txt.add_theme_constant_override("separation", 4)
	intro_row.add_child(intro_txt)
	intro_txt.add_child(PopuhovoTheme.make_label(DataRegistry.loc("JOURNAL_ORIGIN_CARD_TITLE"), 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true))
	var intro_desc := PopuhovoTheme.make_label(DataRegistry.loc("JOURNAL_ORIGIN_CARD_DESC"), 15, PopuhovoTheme.INK_MUTED)
	intro_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_txt.add_child(intro_desc)

	var intro_btn := PopuhovoTheme.make_button(DataRegistry.loc("JOURNAL_WATCH_ORIGIN_INTRO"), "", 15, Vector2(256, 44), 28)
	intro_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	intro_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.story_cutscene_requested.emit("popuhovo_origin")
	)
	intro_row.add_child(intro_btn)

	var cur_arc := FluffSystem.story_arc
	if _is_barrier_investigation_visible():
		_chapters_vbox.add_child(_make_barrier_progress_chip_row())
	var arc2_swamp_done: bool = FluffSystem.has_arc_flag("arc2_swamp_talked") or cur_arc > 2
	var arc2_checks: Array = [
		["Поговорить с Гнездюхом в садике (★ Сюжетная беседа)", not FluffSystem.get_vn_choice("vn_ep1_gnezdyuh_first_wing").is_empty() or FluffSystem.has_arc_flag("arc2_swamp_coffee_asked") or FluffSystem.has_arc_flag("arc2_swamp_talked") or cur_arc > 2],
		["Познакомиться с Хозяином Болот у западного барьера", FluffSystem.has_arc_flag("arc2_swamp_coffee_asked") or FluffSystem.has_arc_flag("arc2_swamp_talked") or cur_arc > 2],
		["Сварить «Кофе с мятой» на печке Гнездюха и отнести Хозяину Болот", FluffSystem.has_arc_flag("arc2_swamp_talked") or cur_arc > 2],
	]
	if arc2_swamp_done:
		arc2_checks.append(["Расспросить Суетуна у Западного края (Улика 1/5)", FluffSystem.has_arc_flag("witness_suetun_done")])
	arc2_checks.append(["Расспросить о трепушащихся малышах Клубничную на южном лугу (откроет Оранжерею)", FluffSystem.is_villager_met("strawberry_popuh") or cur_arc > 2])
	arc2_checks.append(["Расспросить о трепушащихся малышах Черничного у Кладовой (откроет его гнёздышко)", FluffSystem.is_villager_met("blueberry_popuh") or cur_arc > 2])
	arc2_checks.append(["Перелететь на Хрустальный берег через Хрустальную арку на востоке", FluffSystem.has_arc_flag("arc2_visited") or cur_arc > 2])
	arc2_checks.append(["Поговорить с Дождинкой на Хрустальном берегу", FluffSystem.has_arc_flag("arc2_mint_talked") or cur_arc > 2])
	if arc2_swamp_done:
		arc2_checks.append(["Выслушать Дождинку у берега (Улика 2/5)", FluffSystem.has_arc_flag("witness_rain_done")])
	arc2_checks.append(["Послушать звон Поющих кристаллов", FluffSystem.has_arc_flag("arc2_crystal_chimed") or cur_arc > 2])

	var arc_specs := [
		{
			"num": 1,
			"title": DataRegistry.loc("ARC_TITLE_1"),
			"desc": DataRegistry.loc("ARC_DESC_1"),
			"checks": [
				["Выйти из садика Гнездюха в деревню", FluffSystem.story_stage >= 1],
				["Собрать ягодки (%d / %d) и подпушиться [R]" % [FluffSystem.story_berries_gathered, FluffSystem.STORY_BERRY_GOAL], FluffSystem.story_berries_gathered >= FluffSystem.STORY_BERRY_GOAL],
				["Спасти Снежинку из терновника и отмыть её", FluffSystem.is_snezhinka_rescued()],
				["Проводить Снежинку в садик Гнездюха", FluffSystem.is_snezhinka_with_gnezdyuh()],
			],
		},
		{
			"num": 2,
			"title": DataRegistry.loc("ARC_TITLE_2"),
			"desc": DataRegistry.loc("ARC_DESC_2"),
			"checks": arc2_checks,
		},
		{
			"num": 3,
			"title": DataRegistry.loc("ARC_TITLE_3"),
			"desc": DataRegistry.loc("ARC_DESC_3"),
			"checks": [
				["Перелететь в Терновую чащу через Терновую арку на юго-востоке", FluffSystem.has_arc_flag("arc3_visited") or cur_arc > 3],
				["Познакомиться с Ягодкой или трепухами чащи", FluffSystem.has_arc_flag("arc3_trepuh_talked") or cur_arc > 3],
				["Поговорить с Терновым попухом об игле и Хмари (Улика 3/5)", FluffSystem.has_arc_flag("witness_bramble_done")],
				["Показать семя Хмари Лечебному попуху", FluffSystem.has_arc_flag("healer_seed_checked")],
				["Позвонить в терновый колокольчик", FluffSystem.has_arc_flag("arc3_shrine_rung") or cur_arc > 3],
			],
		},
		{
			"num": 4,
			"title": DataRegistry.loc("ARC_TITLE_4"),
			"desc": DataRegistry.loc("ARC_DESC_4"),
			"checks": [
				["Перелететь на Волшебные болота через Арку Болот на северо-востоке", FluffSystem.has_arc_flag("arc4_visited") or cur_arc > 4],
				["Поговорить с Хранителем болот", FluffSystem.has_arc_flag("arc4_keeper_talked") or cur_arc > 4],
				["Выслушать Хранителя болот у дальней гати (Улика 4/5)", FluffSystem.has_arc_flag("witness_marsh_done")],
				["Показать чертёж Хозяину Болот (тайна Мастера Корнелия)", FluffSystem.has_arc_flag("swamp_cornelius_revealed")],
				["Зажечь древнее Сердце Ивы на восточном островке", FluffSystem.has_arc_flag("arc4_willow_lit") or cur_arc > 4],
			],
		},
		{
			"num": 5,
			"title": DataRegistry.loc("ARC_TITLE_5"),
			"desc": DataRegistry.loc("ARC_DESC_5"),
			"checks": [
				["Перелететь на Северные вершины через Ледяную арку на севере", FluffSystem.has_arc_flag("arc5_visited") or cur_arc > 5],
				["Поговорить со Старейшиной или Снежиками за Зеркальным озером", FluffSystem.has_arc_flag("arc5_elder_talked") or cur_arc > 5],
				["Выслушать Сияющую Снежинку о северной облаве (Улика 5/5)", FluffSystem.has_arc_flag("witness_aurora_done")],
				["Зажечь Маяк Северного сияния на восточном берегу [E]", FluffSystem.has_arc_flag("arc5_beacon_lit") or cur_arc > 5],
			],
		},
		{
			"num": 6,
			"title": DataRegistry.loc("ARC_TITLE_6"),
			"desc": DataRegistry.loc("ARC_DESC_6"),
			"checks": [
				["Войти в Проход Ларна на западной поляне", FluffSystem.has_arc_flag("arc6_visited") or cur_arc > 6],
				["Отмыть загадочного Трепухокоса на столе Оци", FluffSystem.has_arc_flag("arc6_trepuhokos_done") or cur_arc > 6],
				["Позвонить в Попухово по зеркальцу Оци", FluffSystem.has_arc_flag("arc6_mirror_called") or cur_arc > 6],
				["Пройти Пироговый суд Хозяина Болот", FluffSystem.has_arc_flag("arc6_trial_done") or cur_arc > 6],
				["Показать все 5 улик Дракону Ларну в библиотеке", FluffSystem.has_arc_flag("larn_cornelius_deduced")],
				["Остановить замысел Корнелия у Западного Барьера («Напев Тёплого Купола»)", FluffSystem.has_arc_flag("barrier_finale_done")],
			],
		},
	]

	for a: Dictionary in arc_specs:
		var num := int(a["num"])
		var done := FluffSystem.is_arc_completed(num)
		var active := (cur_arc == num)
		var locked := (cur_arc < num)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_chapters_vbox.add_child(card)

		var cvbox := VBoxContainer.new()
		cvbox.add_theme_constant_override("separation", 6)
		card.add_child(cvbox)

		var hrow := HBoxContainer.new()
		hrow.add_theme_constant_override("separation", 10)
		cvbox.add_child(hrow)

		var badge_txt := "✓ Пройдена" if done else ("★ Текущая" if active else "◆ Закрыта")
		var badge_col := Color("#7A4A08") if active else (Color(0.28, 0.56, 0.32, 1.0) if done else PopuhovoTheme.INK_MUTED)
		var arc_title_lbl := PopuhovoTheme.make_label(str(a["title"]), 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		arc_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		arc_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hrow.add_child(arc_title_lbl)
		hrow.add_child(PopuhovoTheme.make_label(badge_txt, 16, badge_col, HORIZONTAL_ALIGNMENT_RIGHT, false, true))

		var d_lbl := PopuhovoTheme.make_label(str(a["desc"]), 15, PopuhovoTheme.INK_MUTED)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cvbox.add_child(d_lbl)

		if not locked:
			for chk in a["checks"]:
				var is_ok := bool(chk[1])
				var mark := "✓ " if is_ok else "○ "
				var col := Color(0.22, 0.52, 0.28, 1.0) if is_ok else PopuhovoTheme.INK_DARK
				var chk_lbl := PopuhovoTheme.make_label("   %s%s" % [mark, str(chk[0])], 14, col)
				chk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				cvbox.add_child(chk_lbl)

		if num == 4:
			var c_row := HBoxContainer.new()
			c_row.alignment = BoxContainer.ALIGNMENT_END
			cvbox.add_child(c_row)
			var can_watch := (cur_arc >= 4) or FluffSystem.seen_cutscenes.has("magic_marshes_legend")
			var btn_txt := DataRegistry.loc("JOURNAL_WATCH_MARSH_CUTSCENE") if can_watch else DataRegistry.loc("JOURNAL_CUTSCENE_LOCKED")
			var play_btn := PopuhovoTheme.make_button(btn_txt, "", 15, Vector2(304, 44), 28)
			play_btn.disabled = not can_watch
			play_btn.pressed.connect(func() -> void:
				_close_journal()
				EventBus.story_cutscene_requested.emit("magic_marshes_legend")
			)
			c_row.add_child(play_btn)

	# Grand Finale Coronation Cutscene Replay Card
	var can_watch_coronation := (
		FluffSystem.seen_cutscenes.has("royal_coronation")
		or FluffSystem.is_gold_crown()
		or FluffSystem.story_arc >= 7
	)
	var coron_card := PanelContainer.new()
	coron_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coron_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coron_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(coron_card)

	var coron_row := HBoxContainer.new()
	coron_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coron_row.add_theme_constant_override("separation", 14)
	coron_card.add_child(coron_row)

	var coron_ico := TextureRect.new()
	var coron_ico_path := "res://assets/original/ui/icon_crown_gold.png" if can_watch_coronation else "res://assets/original/ui/icon_crown_grey.png"
	if ResourceLoader.exists(coron_ico_path):
		coron_ico.texture = load(coron_ico_path)
	coron_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coron_ico.custom_minimum_size = Vector2(36, 36)
	coron_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coron_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coron_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coron_row.add_child(coron_ico)

	var coron_txt := VBoxContainer.new()
	coron_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coron_txt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coron_txt.add_theme_constant_override("separation", 4)
	coron_row.add_child(coron_txt)
	var coron_title := PopuhovoTheme.make_label(
		DataRegistry.loc("CUTSCENE_CORONATION_BADGE"),
		20,
		Color(0.58, 0.36, 0.04, 1.0) if can_watch_coronation else PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	coron_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coron_txt.add_child(coron_title)
	var coron_desc_text := (
		"Трёхактный иллюстрированный финал Золотой Короны с Гнездюхом, Хозяином болот, Ларном, Оци и Снежинкой."
		if can_watch_coronation
		else "Откроется при наполнении Золотой Короны (100%%) или после завершения всех глав (%d%% / 100%%)." % FluffSystem.crown_progress
	)
	var coron_desc := PopuhovoTheme.make_label(coron_desc_text, 14, PopuhovoTheme.INK_MUTED)
	coron_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coron_txt.add_child(coron_desc)

	var coron_btn_txt := "★ Посмотреть Коронацию" if can_watch_coronation else "◆ Коронация (100% Короны)"
	var coron_btn := PopuhovoTheme.make_button(coron_btn_txt, "", 15, Vector2(276, 46), 24)
	coron_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coron_btn.disabled = not can_watch_coronation
	if can_watch_coronation:
		coron_btn.modulate = Color(1.0, 0.97, 0.84, 1.0)
	coron_btn.pressed.connect(func() -> void:
		_close_journal()
		EventBus.story_cutscene_requested.emit("royal_coronation")
	)
	coron_row.add_child(coron_btn)

	PopuhovoTheme.set_scroll_children_pass(_chapters_vbox)
	if _chapters_scroll != null:
		call_deferred("_restore_scroll_vertical", _chapters_scroll, prev_scroll)
	_update_chapters_subtab_badges()


func _append_side_quests_archive() -> void:
	# Side-Quests & Clue Archive
	var sq_hdr := PopuhovoTheme.make_label(DataRegistry.loc("JOURNAL_SIDEQUESTS_HDR"), 21, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	_chapters_vbox.add_child(sq_hdr)

	var pq := FluffSystem.poetry_quest_stage
	var p_card := PanelContainer.new()
	p_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(p_card)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 6)
	p_card.add_child(pv)

	var p_top := HBoxContainer.new()
	p_top.add_theme_constant_override("separation", 10)
	pv.add_child(p_top)
	var p_ico := TextureRect.new()
	var poem_ico_p := "res://assets/original/icons/clue_poem.png"
	if ResourceLoader.exists(poem_ico_p):
		p_ico.texture = load(poem_ico_p)
	p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_ico.custom_minimum_size = Vector2(28, 28)
	p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p_top.add_child(p_ico)
	var p_title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("QUEST_POETRY_TITLE"), 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	p_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_top.add_child(p_title_lbl)
	var p_badge := "✓ Дело раскрыто" if pq >= 5 else ("★ Идёт следствие" if pq >= 1 else "○ Поговори с Черничным у Почты")
	var p_bcol := Color(0.28, 0.56, 0.32, 1.0) if pq >= 5 else (PopuhovoTheme.GOLD_ACCENT if pq >= 1 else PopuhovoTheme.INK_MUTED)
	var p_badge_lbl := PopuhovoTheme.make_label(p_badge, 14, p_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	p_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_badge_lbl.custom_minimum_size = Vector2(220, 0)
	p_top.add_child(p_badge_lbl)

	var p_checks := [
		["Поговорить с Черничным попушочком у Почты", pq >= 1],
		["Взять листочек с обидными стихами у Клубничной попушечки у Оранжереи", pq >= 2],
		["Сверить колючий отпечаток лапки и прижать Лечебного трепуха у лечебной", pq >= 3],
		["Показать признание Клубничной попушечке и обелить имя Черничного", pq >= 5],
	]
	for chk in p_checks:
		var ok := bool(chk[1])
		var p_chk_lbl := PopuhovoTheme.make_label("   %s%s" % ["✓ " if ok else "○ ", str(chk[0])], 14, Color(0.22, 0.52, 0.28, 1.0) if ok else PopuhovoTheme.INK_DARK)
		p_chk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pv.add_child(p_chk_lbl)

	if FluffSystem.poetry_clues.has("clue_poem"):
		var clue_box := PanelContainer.new()
		clue_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 11))
		pv.add_child(clue_box)
		var clue_lbl := PopuhovoTheme.make_label(DataRegistry.loc("CLUE_CANON_POEM"), 14, PopuhovoTheme.CREAM_LIGHT)
		clue_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		clue_box.add_child(clue_lbl)

	var clue_tags := []
	if FluffSystem.poetry_clues.has("clue_pawprint"):
		clue_tags.append("◆ Колючий след в репьях (не Черничный!)")
	if FluffSystem.poetry_clues.has("clue_confession"):
		clue_tags.append("✦ Признание Лечебного трепуха")
	if FluffSystem.healer_washed:
		clue_tags.append("✓ Лечебный попух отмылся")
	if not clue_tags.is_empty():
		var tags_lbl := PopuhovoTheme.make_label("Улики: " + "  •  ".join(clue_tags), 14, PopuhovoTheme.INK_MUTED)
		tags_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pv.add_child(tags_lbl)

	# Side-Quest 2: Stolen Snowflake
	var sq := FluffSystem.snowflake_quest_stage
	var s_card := PanelContainer.new()
	s_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(s_card)

	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	s_card.add_child(sv)

	var s_top := HBoxContainer.new()
	s_top.add_theme_constant_override("separation", 10)
	sv.add_child(s_top)
	var s_ico := TextureRect.new()
	var sf_ico_p := "res://assets/original/icons/clue_snowflake.png"
	if ResourceLoader.exists(sf_ico_p):
		s_ico.texture = load(sf_ico_p)
	s_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s_ico.custom_minimum_size = Vector2(28, 28)
	s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	s_top.add_child(s_ico)
	var s_title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("QUEST_SNOWFLAKE_TITLE"), 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	s_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s_top.add_child(s_title_lbl)
	var s_badge := "✓ Снежинка вернулась!" if sq >= 3 else ("★ Поиски в чаще" if sq >= 1 else ("○ Поговори со Снежинкой в садике" if FluffSystem.is_snezhinka_ready_for_visits() else ("◆ Сначала познакомься с Хозяином Болот" if FluffSystem.is_snezhinka_with_gnezdyuh() else "◆ Сначала спаси Снежинку")))
	var s_bcol := Color(0.28, 0.56, 0.32, 1.0) if sq >= 3 else (PopuhovoTheme.GOLD_ACCENT if sq >= 1 else PopuhovoTheme.INK_MUTED)
	var s_badge_lbl := PopuhovoTheme.make_label(s_badge, 14, s_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	s_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s_badge_lbl.custom_minimum_size = Vector2(220, 0)
	s_top.add_child(s_badge_lbl)

	for chk in [
		["Навестить спасённую Снежинку в садике Гнездюха и узнать о пропаже", sq >= 1],
		["Найти тернового трепуха-воришку в Терновой чаще и забрать снежинку", sq >= 2],
		["Вернуть ажурную снежинку обратно на ушки Снежинки", sq >= 3],
	]:
		var ok := bool(chk[1])
		var s_chk_lbl := PopuhovoTheme.make_label("   %s%s" % ["✓ " if ok else "○ ", str(chk[0])], 14, Color(0.22, 0.52, 0.28, 1.0) if ok else PopuhovoTheme.INK_DARK)
		s_chk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sv.add_child(s_chk_lbl)

	# Side-Quest 3: Grooming all 7 Wild Thicket & Marsh Popushki
	var g_count := FluffSystem.get_groomed_wild_count()
	var g_total := FluffSystem.WILD_TREPUH_SPECIES.size()
	var g_card := PanelContainer.new()
	g_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(g_card)

	var gv := VBoxContainer.new()
	gv.add_theme_constant_override("separation", 6)
	g_card.add_child(gv)

	var g_top := HBoxContainer.new()
	g_top.add_theme_constant_override("separation", 10)
	gv.add_child(g_top)
	var g_ico := TextureRect.new()
	var comb_ico_p := "res://assets/original/icons/craft_fluff_comb.png"
	if ResourceLoader.exists(comb_ico_p):
		g_ico.texture = load(comb_ico_p)
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g_ico.custom_minimum_size = Vector2(28, 28)
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g_top.add_child(g_ico)
	var g_title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("QUEST_WILD_GROOM_TITLE"), 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	g_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g_top.add_child(g_title_lbl)
	var g_badge := "✓ Все 7 ухожены! (+5% Короны)" if g_count >= g_total else ("★ Ухожено: %d / %d" % [g_count, g_total])
	var g_bcol := Color(0.22, 0.52, 0.28, 1.0) if g_count >= g_total else (Color(0.62, 0.38, 0.06, 1.0) if g_count > 0 else PopuhovoTheme.INK_MUTED)
	var g_badge_lbl := PopuhovoTheme.make_label(g_badge, 14, g_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	g_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	g_badge_lbl.custom_minimum_size = Vector2(210, 0)
	g_top.add_child(g_badge_lbl)

	var g_hint := PopuhovoTheme.make_label("Смастери Пуховую чесалку, Мятный бальзам или Шёлковый шампунь на очаге, в Пекарне или Лечебной и расчеши попушков в Терновой чаще и на Болотах.", 14, PopuhovoTheme.INK_MUTED)
	g_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gv.add_child(g_hint)

	var g_grid := GridContainer.new()
	g_grid.columns = 2
	g_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_grid.add_theme_constant_override("h_separation", 18)
	g_grid.add_theme_constant_override("v_separation", 4)
	gv.add_child(g_grid)

	var wild_specs := [
		["bramble_trepuh", "CHAR_BRAMBLE_TREPUH", "Терновая чаща"],
		["plum_trepuh", "CHAR_PLUM_TREPUH", "Терновая чаща"],
		["pine_trepuh", "CHAR_PINE_TREPUH", "Терновая чаща"],
		["grove_trepuh", "CHAR_GROVE_TREPUH", "Терновая чаща"],
		["sleepy_trepuh", "CHAR_SLEEPY_TREPUH", "Терновая чаща"],
		["bog_trepuh", "CHAR_BOG_TREPUH", "Волшебные болота"],
		["bog_berry_trepuh", "CHAR_BOG_BERRY_TREPUH", "Волшебные болота"],
	]
	for ws: Array in wild_specs:
		var sp_id := str(ws[0])
		var w_ok := FluffSystem.is_wild_popushok_groomed(sp_id)
		var w_lbl := PopuhovoTheme.make_label("%s%s (%s)" % ["✓ " if w_ok else "○ ", DataRegistry.loc(str(ws[1])), str(ws[2])], 14, Color(0.22, 0.52, 0.28, 1.0) if w_ok else PopuhovoTheme.INK_DARK)
		w_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		w_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		g_grid.add_child(w_lbl)

	# Side-Quests 4-6: Warm Spring, Festival Pie, Starry Fluff Book
	var new_quest_specs := [
		{
			"title": "Тайна Тёплого источника",
			"icon": "res://assets/original/icons/craft_mint_balm.png",
			"stage": FluffSystem.fire_spring_quest_stage,
			"done_badge": "✓ Источник отогрет! (+6% Короны)",
			"active_badge": "★ Ищем камень в источнике",
			"idle_badge": "○ Поговори с Огненным попухом",
			"steps": [
				["Поговорить с Огненным попухом о стынущем источнике", FluffSystem.fire_spring_quest_stage >= 1],
				["Отогреть камень у Тёплого источника (северо-восток деревни)", FluffSystem.fire_spring_quest_stage >= 2],
				["Вернуться к Огненному попуху за наградой и рецептом фонаря", FluffSystem.fire_spring_quest_stage >= 3],
			],
		},
		{
			"title": "Главный пирог Пухстиваля",
			"icon": "res://assets/original/icons/berry_strawberry.png",
			"stage": FluffSystem.pie_festival_quest_stage,
			"done_badge": "✓ Пирог готов, Пухстеваль сияет! (+6%)",
			"active_badge": "★ Печём торт в Пекарне в дупле",
			"idle_badge": "○ Загляни к Гнездюху в Садик (после спасения Снежинки)",
			"steps": [
				["Взять задание у Гнездюха в Садике Гнездюха", FluffSystem.pie_festival_quest_stage >= 1],
				["Принести 2 Клубники + 2 Черники (или Ягодный пирог) к Пекарне в дупле", FluffSystem.pie_festival_quest_stage >= 2],
				["Отнести праздничный торт Гнездюху и зажечь Пухстеваль", FluffSystem.pie_festival_quest_stage >= 3],
			],
		},
		{
			"title": "Пропавшая книга звёздного пуха",
			"icon": "%sicon_journal.png" % PopuhovoTheme.UI_DIR,
			"stage": FluffSystem.school_book_quest_stage,
			"done_badge": "✓ Книга вернулась в школу! (+5%)",
			"active_badge": "★ Ищем у Волшебного пруда",
			"idle_badge": "○ Поговори с Мятным попухом",
			"steps": [
				["Узнать у Мятного попуха о пропаже книжки с картинками", FluffSystem.school_book_quest_stage >= 1],
				["Проверить бережок Волшебного пруда на востоке деревни", FluffSystem.school_book_quest_stage >= 2],
				["Вернуть книгу Мятному попуху и получить 2 Шёлковых шампуня", FluffSystem.school_book_quest_stage >= 3],
			],
		},
		{
			"title": "Болотный совет Хозяина Болот",
			"icon": "res://assets/original/ui/portrait_swamp_master.png",
			"stage": int(FluffSystem.get_swamp_council_progress().get("done", 0)),
			"done_badge": "✓ Тёплый купол подарен! (+5% Короны)",
			"active_badge": "★ Идут дела Болотного совета (%d/3)" % int(FluffSystem.get_swamp_council_progress().get("done", 0)),
			"idle_badge": "○ Загляни к Хозяину Болот у Избушки или Западного барьера",
			"steps": [
				["Успокоить кротиков (1 Мята + 1 Болотная пушица)", FluffSystem.swamp_council_moles_done],
				["Сварить крепкий кофе (1 Лесной орех + 1 Морошка)", FluffSystem.swamp_council_coffee_done],
				["Выиграть раунд в прятки с горошком и получить Тёплый купол", FluffSystem.swamp_blessing_done],
			],
		},
	]
	for nq: Dictionary in new_quest_specs:
		if str(nq.get("title", "")) == "Главный пирог Пухстиваля" and FluffSystem.story_arc < 3 and FluffSystem.pie_festival_quest_stage == 0:
			continue
		var st_val := int(nq.get("stage", 0))
		var q_card := PanelContainer.new()
		q_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		q_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_chapters_vbox.add_child(q_card)

		var qv := VBoxContainer.new()
		qv.add_theme_constant_override("separation", 6)
		q_card.add_child(qv)

		var q_top := HBoxContainer.new()
		q_top.add_theme_constant_override("separation", 10)
		qv.add_child(q_top)
		var q_ico := TextureRect.new()
		var q_ico_p := str(nq.get("icon", ""))
		if ResourceLoader.exists(q_ico_p):
			q_ico.texture = load(q_ico_p)
		q_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		q_ico.custom_minimum_size = Vector2(28, 28)
		q_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		q_top.add_child(q_ico)
		var q_title_lbl := PopuhovoTheme.make_label(str(nq.get("title", "")), 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		q_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		q_top.add_child(q_title_lbl)
		var q_badge := str(nq["done_badge"]) if st_val >= 3 else (str(nq["active_badge"]) if st_val >= 1 else str(nq["idle_badge"]))
		var q_bcol := Color(0.28, 0.56, 0.32, 1.0) if st_val >= 3 else (Color(0.58, 0.34, 0.06, 1.0) if st_val >= 1 else PopuhovoTheme.INK_MUTED)
		var q_badge_lbl := PopuhovoTheme.make_label(q_badge, 14, q_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		q_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		q_badge_lbl.custom_minimum_size = Vector2(240, 0)
		q_top.add_child(q_badge_lbl)

		for qchk in nq.get("steps", []):
			var qok := bool(qchk[1])
			var q_chk_lbl := PopuhovoTheme.make_label("   %s%s" % ["✓ " if qok else "○ ", str(qchk[0])], 14, Color(0.22, 0.52, 0.28, 1.0) if qok else PopuhovoTheme.INK_DARK)
			q_chk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			qv.add_child(q_chk_lbl)

	# Side-Quest: Mysteries of Underground Popuhovo
	var d_sum: Dictionary = FluffSystem.get_dungeon_summary()
	var d_stones: int = int(d_sum.get("stones", 0))
	var d_stones_total: int = maxi(1, int(d_sum.get("stones_total", 4)))
	var d_tablets: int = int(d_sum.get("tablets", 0))
	var d_tablets_total: int = maxi(1, int(d_sum.get("tablets_total", 6)))
	var d_king_ok: bool = bool(d_sum.get("trepuh_rescued", false))
	var d_beacon_ok: bool = bool(d_sum.get("shrine_awakened", false))
	var d_visited: bool = bool(d_sum.get("visited", false)) or d_stones > 0 or d_tablets > 0 or d_king_ok or d_beacon_ok
	var d_done_steps: int = (1 if d_stones >= d_stones_total else 0) + (1 if d_tablets >= d_tablets_total else 0) + (1 if d_king_ok else 0) + (1 if d_beacon_ok else 0)

	var d_card := PanelContainer.new()
	d_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
	_chapters_vbox.add_child(d_card)

	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	d_card.add_child(dv)

	var d_top := HBoxContainer.new()
	d_top.add_theme_constant_override("separation", 10)
	dv.add_child(d_top)
	var d_ico := TextureRect.new()
	var d_ico_p: String = "res://assets/original/dungeon/dungeon_root_shrine.png"
	if ResourceLoader.exists(d_ico_p):
		d_ico.texture = load(d_ico_p) as Texture2D
	d_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d_ico.custom_minimum_size = Vector2(28, 28)
	d_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	d_top.add_child(d_ico)
	var d_title_lbl := PopuhovoTheme.make_label("Тайны Подземного Попухово", 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	d_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_top.add_child(d_title_lbl)
	var d_badge_txt: String = (
		"✓ Все тайны раскрыты!"
		if d_done_steps >= 4
		else ("★ В пещерах: %d / 4" % d_done_steps if d_visited else "○ Спуск в северной роще или из погреба")
	)
	var d_bcol: Color = Color(0.28, 0.56, 0.32, 1.0) if d_done_steps >= 4 else (Color(0.58, 0.34, 0.06, 1.0) if d_visited else PopuhovoTheme.INK_MUTED)
	var d_badge_lbl := PopuhovoTheme.make_label(d_badge_txt, 14, d_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	d_badge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_badge_lbl.custom_minimum_size = Vector2(240, 0)
	d_top.add_child(d_badge_lbl)

	var d_steps: Array[Array] = [
		["Зачарованные камни подземелья: %d / %d" % [d_stones, d_stones_total], d_stones >= d_stones_total],
		["Древние скрижали Подземного Попухово: %d / %d" % [d_tablets, d_tablets_total], d_tablets >= d_tablets_total],
		["Угостить и успокоить Королевского трепуха в Грибном гроте", d_king_ok],
		["Зажечь Корневой Маяк в Корневом Святилище Древних", d_beacon_ok],
	]
	for dchk: Array in d_steps:
		var dok: bool = bool(dchk[1])
		var d_chk_lbl := PopuhovoTheme.make_label("   %s%s" % ["✓ " if dok else "○ ", str(dchk[0])], 14, Color(0.22, 0.52, 0.28, 1.0) if dok else PopuhovoTheme.INK_DARK)
		d_chk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dv.add_child(d_chk_lbl)


func _build_side_quests_section() -> void:
	# Auxiliary Header Banner
	var aux_banner := PanelContainer.new()
	aux_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ab_sb := StyleBoxFlat.new()
	ab_sb.bg_color = Color(0.95, 0.96, 0.91, 0.96)
	ab_sb.border_color = Color(0.46, 0.62, 0.36, 0.80)
	ab_sb.set_border_width_all(2)
	ab_sb.set_corner_radius_all(8)
	ab_sb.content_margin_left = 12
	ab_sb.content_margin_right = 12
	ab_sb.content_margin_top = 7
	ab_sb.content_margin_bottom = 7
	aux_banner.add_theme_stylebox_override("panel", ab_sb)
	var ab_lbl := PopuhovoTheme.make_label(
		"○ Вспомогательные задания (по желанию) — выполняй в любое удобное время, на основной сюжет они не давят.",
		13,
		Color("#2e4a24"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	ab_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aux_banner.add_child(ab_lbl)
	_chapters_vbox.add_child(aux_banner)

	# 1. Organize the First Puhsteval Festival Card (Arc III surprise — hidden in Arc I-II!)
	var fp: Dictionary = FluffSystem.get_festival_prep_status()
	if bool(fp.get("announced", false)):
		var f_done: bool = bool(fp.get("done", false))
		var f_ready: bool = bool(fp.get("ready", false))
		var f_card := PanelContainer.new()
		f_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		f_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_chapters_vbox.add_child(f_card)

		var fv := VBoxContainer.new()
		fv.add_theme_constant_override("separation", 6)
		f_card.add_child(fv)

		var f_top := HBoxContainer.new()
		f_top.add_theme_constant_override("separation", 10)
		fv.add_child(f_top)
		var f_title := PopuhovoTheme.make_label("★ Сюрприз Попухово: Первый Пухстеваль", 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		f_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		f_top.add_child(f_title)
		var f_badge_txt: String = "✓ Праздник открыт!" if f_done else ("★ Готово — открываем!" if f_ready else "○ Сюрприз в подготовке")
		var f_bcol: Color = Color(0.22, 0.48, 0.24, 1.0) if f_done else (Color(0.62, 0.36, 0.04, 1.0) if f_ready else PopuhovoTheme.INK_MUTED)
		f_top.add_child(PopuhovoTheme.make_label(f_badge_txt, 14, f_bcol, HORIZONTAL_ALIGNMENT_RIGHT, false, true))

		var f_desc := PopuhovoTheme.make_label(
			"Веселух и Суетун тайно готовят Первый Пухстеваль — но терновые трепухи растащили гирлянды, а музыкальный номер срывается! Выполни все 3 испытания, и площадь засияет огнями!",
			14,
			PopuhovoTheme.INK_MUTED
		)
		f_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fv.add_child(f_desc)

		var groomed_cnt: int = int(fp.get("groomed_count", 0))
		var catch_best: int = int(fp.get("catch_trepuh_best", 0))
		var puhraoke_best: int = int(fp.get("puhraoke_best", 0))
		var orch_cnt: int = int(fp.get("orchestra_count", 0))
		var cooked_cnt: int = int(fp.get("cooked_count", 0))
		var f_checks: Array[Array] = [
			["Суетун: усмирить 2 диких трепухов (%d / 2), набрать ≥80 в «Поймай трепуха!» (%d / 80) или вернуть Снежинке звёздочку" % [mini(2, groomed_cnt), mini(80, catch_best)], bool(fp.get("step_trepuhs", false))],
			["Веселух: Пухраоке на счёт ≥ 5 (%d / 5) или концерт в Оркестре (%d / 1)" % [mini(5, puhraoke_best), mini(1, orch_cnt)], bool(fp.get("step_rehearsal", false))],
			["Пекарня: приготовить 2 угощения/рецепта для стола (%d / 2)" % mini(2, cooked_cnt), bool(fp.get("step_feast", false))],
		]
		for fchk: Array in f_checks:
			var ok: bool = bool(fchk[1])
			var fc_lbl := PopuhovoTheme.make_label(
				"   %s%s" % ["✓ " if ok else "○ ", str(fchk[0])],
				14,
				Color(0.22, 0.52, 0.28, 1.0) if ok else PopuhovoTheme.INK_DARK
			)
			fc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fv.add_child(fc_lbl)

		if not f_done:
			var f_btn_row := HBoxContainer.new()
			f_btn_row.alignment = BoxContainer.ALIGNMENT_END
			fv.add_child(f_btn_row)
			var f_btn := PopuhovoTheme.make_button(
				"★ Открыть Первый Пухстеваль!" if f_ready else "Сначала выполни все 3 испытания",
				"",
				14,
				Vector2(296, 42),
				18,
				true
			)
			f_btn.disabled = not f_ready
			f_btn.pressed.connect(func() -> void:
				if FluffSystem.unlock_village_festivals():
					AudioSystem.play_celebrate_chord()
					_close_journal()
			)
			f_btn_row.add_child(f_btn)

	# 2. Endless Gazette & Daily Orders Card (shown only once Gazette unlocks in Chapter III)
	if FluffSystem.is_feature_unlocked("gazette"):
		var daily_streak: int = FluffSystem.daily_order_streak
		var daily_done: int = FluffSystem.daily_orders_total_done
		var max_depth: int = FluffSystem.deep_burrow_max_depth

		var endless_card := PanelContainer.new()
		endless_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		endless_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		endless_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_chapters_vbox.add_child(endless_card)

		var e_row := HBoxContainer.new()
		e_row.alignment = BoxContainer.ALIGNMENT_CENTER
		e_row.add_theme_constant_override("separation", 14)
		endless_card.add_child(e_row)

		var e_slot := PanelContainer.new()
		e_slot.custom_minimum_size = Vector2(48, 48)
		e_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		e_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
		e_row.add_child(e_slot)

		var e_ico := TextureRect.new()
		e_ico.texture = TEX_PUH_GAZETTE
		e_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		e_ico.custom_minimum_size = Vector2(34, 34)
		e_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		e_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		e_slot.add_child(e_ico)

		var e_mid := VBoxContainer.new()
		e_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		e_mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		e_mid.add_theme_constant_override("separation", 4)
		e_row.add_child(e_mid)

		var e_title := PopuhovoTheme.make_label("Вестник Попухово и Ежедневные поручения", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		e_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e_mid.add_child(e_title)

		var e_badge := PanelContainer.new()
		e_badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var e_sb := StyleBoxFlat.new()
		e_sb.bg_color = Color(0.97, 0.92, 0.80, 0.96)
		e_sb.border_color = Color("cfa968")
		e_sb.set_border_width_all(1)
		e_sb.set_corner_radius_all(6)
		e_sb.content_margin_left = 8
		e_sb.content_margin_right = 8
		e_sb.content_margin_top = 3
		e_sb.content_margin_bottom = 3
		e_badge.add_theme_stylebox_override("panel", e_sb)
		e_mid.add_child(e_badge)

		var e_summary := PopuhovoTheme.make_label(
			"Серия поручений: %d дн. · Выполнено: %d · Макс. глубина нор: %d ур." % [daily_streak, daily_done, max_depth],
			13,
			Color("5e3d16"),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		e_badge.add_child(e_summary)

		var e_btn := PopuhovoTheme.make_button("Открыть Вестник и Поручения дня [N]", "", 14, Vector2(292, 44), 18, true)
		e_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		e_btn.pressed.connect(_on_open_endless_hub_pressed)
		e_row.add_child(e_btn)

	# 3. Village Order Board (shown once Village Orders unlock in Chapter II)
	if not FluffSystem.is_feature_unlocked("orders"):
		return
	var ord_hdr := PopuhovoTheme.make_label("★ Доска поручений у Почты (выполнено: %d)" % FluffSystem.completed_orders_count, 21, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	_chapters_vbox.add_child(ord_hdr)

	for oid in FluffSystem.active_order_ids:
		var od := DataRegistry.get_order(oid)
		if od.is_empty():
			continue
		var vid := str(od.get("villager", "gnezdyuh"))
		var pop_def := DataRegistry.get_popushok(vid)
		var vname := DataRegistry.loc(str(pop_def.get("name_key", vid)))
		var req_id := str(od.get("item_id", ""))
		var req_cnt := int(od.get("count", 1))
		var have := int(FluffSystem.inventory.get(req_id, 0))
		var req_def := DataRegistry.get_item(req_id)
		var req_name := DataRegistry.loc(str(req_def.get("name_key", req_id)))
		var rew_id := str(od.get("reward_item", ""))
		var rew_def := DataRegistry.get_item(rew_id)
		var rew_name := DataRegistry.loc(str(rew_def.get("name_key", rew_id)))
		var ready := FluffSystem.can_complete_order(oid)

		var o_card := PanelContainer.new()
		o_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		o_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box())
		_chapters_vbox.add_child(o_card)

		var o_row := HBoxContainer.new()
		o_row.alignment = BoxContainer.ALIGNMENT_CENTER
		o_row.add_theme_constant_override("separation", 14)
		o_card.add_child(o_row)

		var vp_center := CenterContainer.new()
		vp_center.custom_minimum_size = Vector2(78.0, 68.0)
		vp_center.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var vp := PopuhovoTheme.make_popushok_portrait(vid, "", 1)
		vp_center.add_child(vp)
		o_row.add_child(vp_center)

		var o_mid := VBoxContainer.new()
		o_mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o_mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		o_mid.add_theme_constant_override("separation", 4)
		o_row.add_child(o_mid)

		var o_title := PopuhovoTheme.make_label("%s  —  %s" % [str(od.get("title", "")), vname], 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		o_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		o_mid.add_child(o_title)
		var o_desc := PopuhovoTheme.make_label(str(od.get("desc", "")), 14, PopuhovoTheme.INK_MUTED)
		o_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		o_mid.add_child(o_desc)

		var req_row := HBoxContainer.new()
		req_row.alignment = BoxContainer.ALIGNMENT_CENTER
		req_row.add_theme_constant_override("separation", 6)
		o_mid.add_child(req_row)
		var r_ico := TextureRect.new()
		var rp := str(req_def.get("icon", ""))
		if ResourceLoader.exists(rp):
			r_ico.texture = load(rp)
		r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r_ico.custom_minimum_size = Vector2(18, 18)
		r_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		req_row.add_child(r_ico)
		var req_col := Color(0.18, 0.48, 0.22, 1.0) if ready else PopuhovoTheme.WARN_TEXT
		req_row.add_child(PopuhovoTheme.make_label("Нужно: %s (%d/%d)" % [req_name, have, req_cnt], 14, req_col, HORIZONTAL_ALIGNMENT_LEFT, false, true))
		var rew_str := "· Награда: +%d ♥ · +%d%% Короны · +%d %s" % [int(od.get("hearts_reward", 2)), int(od.get("crown_reward", 2)), int(od.get("reward_count", 1)), rew_name]
		var rew_lbl := PopuhovoTheme.make_label(rew_str, 13, Color("6c5234"))
		rew_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rew_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		req_row.add_child(rew_lbl)

		var turn_btn := _make_compact_tab_btn("Выполнить" if ready else "Соберу", "", 14, Vector2(120, 42), 16)
		turn_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		turn_btn.disabled = not ready
		var c_oid := oid
		turn_btn.pressed.connect(func() -> void:
			var res := FluffSystem.complete_order(c_oid)
			if bool(res.get("ok", false)):
				AudioSystem.play_celebrate_chord()
				_refresh_chapters()
				_refresh_basket()
				_refresh_folk()
				_refresh_pass_panel()
		)
		o_row.add_child(turn_btn)

	# 4. Move Side-Quests Archive right below Order Board inside this tab
	_append_side_quests_archive()


func _refresh_vn_chronicle() -> void:
	if _vn_vbox == null:
		return
	var prev_scroll: int = 0
	if _vn_scroll != null:
		_cancel_scroll_tween(_vn_scroll)
		prev_scroll = _vn_scroll.scroll_vertical
	for ch in _vn_vbox.get_children():
		_vn_vbox.remove_child(ch)
		ch.queue_free()

	_update_chapters_subtab_badges()

	var episodes: Array[Dictionary] = DataRegistry.vn_episodes
	var total_eps: int = maxi(1, episodes.size())
	var completed_cnt: int = FluffSystem.vn_choices.size()
	var total_endings: int = maxi(1, DataRegistry.vn_endings.size())
	var unlocked_endings_cnt: int = FluffSystem.vn_unlocked_endings.size()
	var royal_title: String = FluffSystem.get_vn_royal_title()
	var dom_trait: String = FluffSystem.get_dominant_vn_trait()

	var care_score: int = int(FluffSystem.vn_traits.get("care", 0))
	var mischief_score: int = int(FluffSystem.vn_traits.get("mischief", 0))
	var wisdom_score: int = int(FluffSystem.vn_traits.get("wisdom", 0))
	var total_trait_pts: int = care_score + mischief_score + wisdom_score
	var meter_max: float = float(maxi(3, total_trait_pts))

	# 1. Top Royal Destiny Summary Card
	var summary_card := PanelContainer.new()
	summary_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sum_sb := StyleBoxFlat.new()
	sum_sb.bg_color = Color(0.992, 0.962, 0.878, 1.0)
	sum_sb.border_color = Color("#cfa03c")
	sum_sb.set_border_width_all(2)
	sum_sb.set_corner_radius_all(10)
	sum_sb.content_margin_left = 16
	sum_sb.content_margin_right = 16
	sum_sb.content_margin_top = 12
	sum_sb.content_margin_bottom = 12
	summary_card.add_theme_stylebox_override("panel", sum_sb)
	_vn_vbox.add_child(summary_card)

	var sum_v := VBoxContainer.new()
	sum_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_v.add_theme_constant_override("separation", 10)
	summary_card.add_child(sum_v)

	# Header Row: icon + royal path title + stat pills
	var hdr_row := HBoxContainer.new()
	hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_row.add_theme_constant_override("separation", 12)
	sum_v.add_child(hdr_row)

	var title_slot := PanelContainer.new()
	title_slot.custom_minimum_size = Vector2(46, 46)
	title_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr_row.add_child(title_slot)

	var title_ico := TextureRect.new()
	title_ico.texture = TEX_PUHTESTAT
	title_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_ico.custom_minimum_size = Vector2(32, 32)
	title_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_slot.add_child(title_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 2)
	hdr_row.add_child(title_col)

	var royal_lbl := PopuhovoTheme.make_label("Путь Короля: %s" % royal_title, 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	royal_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(royal_lbl)

	var dom_def: Dictionary = DataRegistry.get_vn_trait(dom_trait)
	var path_desc: String = (
		str(dom_def.get("desc", ""))
		if completed_cnt > 0
		else "Веди сюжетные беседы с жителями Попухово и Замка Дракона, формируй свой Путь Короля и открывай финалы судьбы!"
	)
	var path_desc_lbl := PopuhovoTheme.make_label(path_desc, 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	path_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(path_desc_lbl)

	var pills_row := HBoxContainer.new()
	pills_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pills_row.add_theme_constant_override("separation", 8)
	hdr_row.add_child(pills_row)

	for pill_spec: Array in [
		["Развилок: %d / %d" % [completed_cnt, total_eps], Color("#f6ebd0"), Color("#c49a52"), Color("#5c3a12")],
		["Финалов: %d / %d" % [unlocked_endings_cnt, total_endings], Color("#fff1c4") if unlocked_endings_cnt > 0 else Color("#f3ebda"), Color("#d4921c") if unlocked_endings_cnt > 0 else Color("#bfa988"), Color("#7a4604") if unlocked_endings_cnt > 0 else PopuhovoTheme.INK_MUTED],
	]:
		var sp_pill := PanelContainer.new()
		var sp_sb := StyleBoxFlat.new()
		sp_sb.bg_color = pill_spec[1] as Color
		sp_sb.border_color = pill_spec[2] as Color
		sp_sb.set_border_width_all(1)
		sp_sb.set_corner_radius_all(7)
		sp_sb.content_margin_left = 10
		sp_sb.content_margin_right = 10
		sp_sb.content_margin_top = 4
		sp_sb.content_margin_bottom = 4
		sp_pill.add_theme_stylebox_override("panel", sp_sb)
		pills_row.add_child(sp_pill)
		var sp_lbl := PopuhovoTheme.make_label(str(pill_spec[0]), 13, pill_spec[3] as Color, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		sp_pill.add_child(sp_lbl)

	# 3 Royal Path Meters Row
	var meters_row := HBoxContainer.new()
	meters_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meters_row.add_theme_constant_override("separation", 10)
	sum_v.add_child(meters_row)

	var meter_specs: Array[Dictionary] = [
		{
			"id": "care",
			"name": "Сердце Уюта",
			"score": care_score,
			"tex": TEX_VN_CARE,
			"fill": Color("#c9425a"),
			"bg": Color("#fdf2f4"),
			"border": Color("#dfa7b1"),
		},
		{
			"id": "mischief",
			"name": "Искорка Задора",
			"score": mischief_score,
			"tex": TEX_VN_MISCHIEF,
			"fill": Color("#d4881c"),
			"bg": Color("#fef8ea"),
			"border": Color("#e0bf7e"),
		},
		{
			"id": "wisdom",
			"name": "Хранитель Летописи",
			"score": wisdom_score,
			"tex": TEX_VN_WISDOM,
			"fill": Color("#3d6cb8"),
			"bg": Color("#f1f6fd"),
			"border": Color("#9db8e0"),
		},
	]
	for ms: Dictionary in meter_specs:
		var mid: String = str(ms["id"])
		var mscore: int = int(ms["score"])
		var mfill: Color = ms["fill"] as Color
		var is_lead: bool = (completed_cnt > 0 and dom_trait == mid and mscore > 0)

		var mcard := PanelContainer.new()
		mcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var msb := StyleBoxFlat.new()
		msb.bg_color = ms["bg"] as Color
		msb.border_color = Color("#d8941c") if is_lead else (ms["border"] as Color)
		msb.set_border_width_all(2 if is_lead else 1)
		msb.set_corner_radius_all(8)
		msb.content_margin_left = 12
		msb.content_margin_right = 12
		msb.content_margin_top = 8
		msb.content_margin_bottom = 9
		mcard.add_theme_stylebox_override("panel", msb)
		meters_row.add_child(mcard)

		var mv := VBoxContainer.new()
		mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mv.add_theme_constant_override("separation", 6)
		mcard.add_child(mv)

		var mtop := HBoxContainer.new()
		mtop.alignment = BoxContainer.ALIGNMENT_CENTER
		mtop.add_theme_constant_override("separation", 7)
		mv.add_child(mtop)

		var mico := TextureRect.new()
		mico.texture = ms["tex"] as Texture2D
		mico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mico.custom_minimum_size = Vector2(22, 22)
		mico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mtop.add_child(mico)

		var mname_txt: String = ("★ " + str(ms["name"])) if is_lead else str(ms["name"])
		var mname_lbl := PopuhovoTheme.make_label(mname_txt, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		mname_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mtop.add_child(mname_lbl)

		var mscore_lbl := PopuhovoTheme.make_label(str(mscore), 15, mfill, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		mtop.add_child(mscore_lbl)

		var mbar := ProgressBar.new()
		mbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mbar.custom_minimum_size = Vector2(0, 10)
		mbar.min_value = 0.0
		mbar.max_value = meter_max
		mbar.value = float(mscore)
		mbar.show_percentage = false

		var bar_bg := StyleBoxFlat.new()
		bar_bg.bg_color = Color(0.87, 0.82, 0.74, 0.88)
		bar_bg.border_color = Color(0.74, 0.66, 0.56, 0.75)
		bar_bg.set_border_width_all(1)
		bar_bg.set_corner_radius_all(4)
		var bar_fill := StyleBoxFlat.new()
		bar_fill.bg_color = mfill
		bar_fill.set_corner_radius_all(4)
		mbar.add_theme_stylebox_override("background", bar_bg)
		mbar.add_theme_stylebox_override("fill", bar_fill)
		mv.add_child(mbar)

	# Active Ending Banner (if unlocked)
	if not FluffSystem.vn_active_ending.is_empty():
		var edef: Dictionary = DataRegistry.get_vn_ending(FluffSystem.vn_active_ending)
		if not edef.is_empty():
			var end_banner := PanelContainer.new()
			end_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var eb_sb := StyleBoxFlat.new()
			eb_sb.bg_color = Color("#fff4d2")
			eb_sb.border_color = Color("#d4921c")
			eb_sb.set_border_width_all(2)
			eb_sb.set_corner_radius_all(8)
			eb_sb.content_margin_left = 14
			eb_sb.content_margin_right = 14
			eb_sb.content_margin_top = 10
			eb_sb.content_margin_bottom = 10
			end_banner.add_theme_stylebox_override("panel", eb_sb)
			sum_v.add_child(end_banner)

			var eb_row := HBoxContainer.new()
			eb_row.alignment = BoxContainer.ALIGNMENT_CENTER
			eb_row.add_theme_constant_override("separation", 12)
			end_banner.add_child(eb_row)

			var eb_slot := PanelContainer.new()
			eb_slot.custom_minimum_size = Vector2(44, 44)
			eb_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var ebs_sb := StyleBoxFlat.new()
			ebs_sb.bg_color = Color("#ffebc0")
			ebs_sb.border_color = Color("#c98a1e")
			ebs_sb.set_border_width_all(1)
			ebs_sb.set_corner_radius_all(8)
			ebs_sb.content_margin_left = 5
			ebs_sb.content_margin_right = 5
			ebs_sb.content_margin_top = 5
			ebs_sb.content_margin_bottom = 5
			eb_slot.add_theme_stylebox_override("panel", ebs_sb)
			eb_row.add_child(eb_slot)

			var eb_ico := TextureRect.new()
			var e_icon_path: String = str(edef.get("icon", ""))
			if not e_icon_path.is_empty() and ResourceLoader.exists(e_icon_path):
				eb_ico.texture = load(e_icon_path) as Texture2D
			else:
				eb_ico.texture = _get_vn_trait_tex(str(edef.get("trait", "care")))
			eb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			eb_ico.custom_minimum_size = Vector2(30, 30)
			eb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			eb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			eb_slot.add_child(eb_ico)

			var eb_col := VBoxContainer.new()
			eb_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			eb_col.add_theme_constant_override("separation", 3)
			eb_row.add_child(eb_col)

			var eb_title := PopuhovoTheme.make_label("★ Финал судьбы: %s" % str(edef.get("title", "")), 16, Color("#7c4604"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
			eb_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			eb_col.add_child(eb_title)

			var eb_summary := PopuhovoTheme.make_label(str(edef.get("summary", "")), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
			eb_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			eb_col.add_child(eb_summary)

			if FluffSystem.vn_unlocked_endings.size() > 1:
				var unlocked_names: Array[String] = []
				for ueid: String in FluffSystem.vn_unlocked_endings:
					var udef: Dictionary = DataRegistry.get_vn_ending(ueid)
					var utitle: String = str(udef.get("title", ueid))
					if not utitle.is_empty():
						unlocked_names.append(utitle)
				if not unlocked_names.is_empty():
					var eb_all := PopuhovoTheme.make_label("Открытые финалы: %s" % ", ".join(unlocked_names), 12, Color("#6c4b22"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
					eb_all.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					eb_col.add_child(eb_all)

	# 1b. Compact Grand Canon Status Strip: Совет Попухово (X/6) + Пухтестат Школы (Y/6) + 1-click buttons
	var decrees_done: int = FluffSystem.council_decrees.size()
	var decrees_total: int = maxi(6, DataRegistry.council_cases.size())
	var stamps_done: int = FluffSystem.get_school_stamp_count()
	var stamps_total: int = maxi(6, DataRegistry.school_teachers.size())

	var canon_strip := PanelContainer.new()
	canon_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cs_sb := StyleBoxFlat.new()
	cs_sb.bg_color = Color("#fbf5e3")
	cs_sb.border_color = Color("#c8a258")
	cs_sb.set_border_width_all(1)
	cs_sb.set_corner_radius_all(8)
	cs_sb.content_margin_left = 12
	cs_sb.content_margin_right = 12
	cs_sb.content_margin_top = 8
	cs_sb.content_margin_bottom = 8
	canon_strip.add_theme_stylebox_override("panel", cs_sb)
	_vn_vbox.add_child(canon_strip)

	var cs_row := HBoxContainer.new()
	cs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cs_row.add_theme_constant_override("separation", 10)
	canon_strip.add_child(cs_row)

	var council_pill := PanelContainer.new()
	var cp_sb := StyleBoxFlat.new()
	cp_sb.bg_color = Color("#e3f3dc") if decrees_done >= decrees_total else Color("#f6ebd0")
	cp_sb.border_color = Color("#589652") if decrees_done >= decrees_total else Color("#c49a52")
	cp_sb.set_border_width_all(1)
	cp_sb.set_corner_radius_all(7)
	cp_sb.content_margin_left = 10
	cp_sb.content_margin_right = 10
	cp_sb.content_margin_top = 4
	cp_sb.content_margin_bottom = 4
	council_pill.add_theme_stylebox_override("panel", cp_sb)
	cs_row.add_child(council_pill)
	var council_lbl := PopuhovoTheme.make_label(
		"★ Совет Попухово: %d/%d указов" % [decrees_done, decrees_total],
		13,
		Color("#245e29") if decrees_done >= decrees_total else Color("#5c3a12"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	council_pill.add_child(council_lbl)

	var school_pill := PanelContainer.new()
	var sch_sb := StyleBoxFlat.new()
	sch_sb.bg_color = Color("#e3f3dc") if stamps_done >= stamps_total else Color("#eef3fb")
	sch_sb.border_color = Color("#589652") if stamps_done >= stamps_total else Color("#8baad6")
	sch_sb.set_border_width_all(1)
	sch_sb.set_corner_radius_all(7)
	sch_sb.content_margin_left = 10
	sch_sb.content_margin_right = 10
	sch_sb.content_margin_top = 4
	sch_sb.content_margin_bottom = 4
	school_pill.add_theme_stylebox_override("panel", sch_sb)
	cs_row.add_child(school_pill)

	var sch_inner := HBoxContainer.new()
	sch_inner.alignment = BoxContainer.ALIGNMENT_CENTER
	sch_inner.add_theme_constant_override("separation", 6)
	school_pill.add_child(sch_inner)

	var sch_ico := TextureRect.new()
	sch_ico.texture = TEX_PUHTESTAT
	sch_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sch_ico.custom_minimum_size = Vector2(18, 18)
	sch_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sch_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sch_inner.add_child(sch_ico)

	var school_lbl := PopuhovoTheme.make_label(
		"Пухтестат Школы: %d/%d печатей" % [stamps_done, stamps_total],
		13,
		Color("#245e29") if stamps_done >= stamps_total else Color("#284673"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	sch_inner.add_child(school_lbl)

	var cs_sp := Control.new()
	cs_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cs_row.add_child(cs_sp)

	var jump_council_btn := _make_vn_action_btn("★ Совет Попухово", "gold")
	jump_council_btn.custom_minimum_size = Vector2(162, 34)
	jump_council_btn.pressed.connect(_on_open_council_from_vn_pressed)
	cs_row.add_child(jump_council_btn)

	var jump_news_btn := _make_vn_action_btn("✦ Попух-Вестник", "parchment")
	jump_news_btn.custom_minimum_size = Vector2(162, 34)
	jump_news_btn.pressed.connect(_on_open_newspaper_from_vn_pressed)
	cs_row.add_child(jump_news_btn)

	# 2. Section Heading for all 11 Episodes (incl. ep11_otsi_head_epilogue)
	var ep_hdr_row := HBoxContainer.new()
	ep_hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ep_hdr_row.add_theme_constant_override("separation", 10)
	_vn_vbox.add_child(ep_hdr_row)

	var ep_hdr_lbl := PopuhovoTheme.make_label("Ветви истории Попухово (%d бесед)" % episodes.size(), 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	ep_hdr_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_hdr_row.add_child(ep_hdr_lbl)

	var ep_legend := PopuhovoTheme.make_label("★ Доступна · ✓ Решено · → Можно переиграть", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
	ep_hdr_row.add_child(ep_legend)

	# 3. Interactive Branching Episode Cards (all 11 episodes including Otsi Epilogue)
	for ep: Dictionary in episodes:
		var ep_id: String = str(ep.get("id", ""))
		var ep_order: int = int(ep.get("order", 1))
		var ep_title: String = str(ep.get("title", ep_id))
		var ep_subtitle: String = str(ep.get("subtitle", ""))
		var ep_speaker: String = str(ep.get("speaker_name", ""))
		var ep_portrait: String = str(ep.get("portrait", ""))
		var ep_prompt: String = str(ep.get("prompt", ""))
		var ep_min_arc: int = int(ep.get("min_arc", 1))
		var ep_min_choices: int = int(ep.get("min_vn_choices", 0))
		var is_epilogue_ep: bool = (ep_id == "ep11_otsi_head_epilogue") or bool(ep.get("requires_coronation_and_ending", false))
		var chosen_id: String = FluffSystem.get_vn_choice(ep_id)
		var is_completed: bool = not chosen_id.is_empty()
		var is_unlocked: bool = FluffSystem.is_vn_episode_unlocked(ep)
		var is_available: bool = is_unlocked and not is_completed

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c_sb := StyleBoxFlat.new()
		if is_available:
			c_sb.bg_color = Color("#fff9ea")
			c_sb.border_color = Color("#d69624")
			c_sb.set_border_width_all(2)
		elif is_completed:
			c_sb.bg_color = Color("#f3f8ed")
			c_sb.border_color = Color("#6c9f66")
			c_sb.set_border_width_all(2)
		else:
			c_sb.bg_color = Color("#eee7da")
			c_sb.border_color = Color("#b8a892")
			c_sb.set_border_width_all(1)
		c_sb.set_corner_radius_all(9)
		c_sb.content_margin_left = 16
		c_sb.content_margin_right = 16
		c_sb.content_margin_top = 12
		c_sb.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", c_sb)
		_vn_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		card.add_child(row)

		# Left: 48x48 Speaker Portrait inside cozy warm wooden frame
		var p_frame := PanelContainer.new()
		p_frame.custom_minimum_size = Vector2(58, 58)
		p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pf_sb := StyleBoxFlat.new()
		pf_sb.bg_color = Color("#f3e6cc") if is_unlocked else Color("#ddd4c4")
		pf_sb.border_color = Color("#c88a24") if is_available else (Color("#6c9466") if is_completed else Color("#8f785c"))
		pf_sb.set_border_width_all(2)
		pf_sb.set_corner_radius_all(8)
		pf_sb.content_margin_left = 4
		pf_sb.content_margin_right = 4
		pf_sb.content_margin_top = 4
		pf_sb.content_margin_bottom = 4
		p_frame.add_theme_stylebox_override("panel", pf_sb)
		row.add_child(p_frame)

		var p_ico := TextureRect.new()
		p_ico.custom_minimum_size = Vector2(48, 48)
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_path: String = _resolve_vn_portrait_path(ep_portrait)
		if not p_path.is_empty() and ResourceLoader.exists(p_path):
			p_ico.texture = load(p_path) as Texture2D
		p_ico.modulate = Color.WHITE if is_unlocked else Color(0.55, 0.52, 0.48, 0.72)
		p_frame.add_child(p_ico)

		# Center: Title, subtitle, status pill, and choice/prompt/lock details
		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mid.add_theme_constant_override("separation", 4)
		row.add_child(mid)

		var top_line := HBoxContainer.new()
		top_line.alignment = BoxContainer.ALIGNMENT_CENTER
		top_line.add_theme_constant_override("separation", 8)
		mid.add_child(top_line)

		var ep_title_lbl := PopuhovoTheme.make_label(
			"#%d · %s" % [ep_order, ep_title],
			16,
			PopuhovoTheme.INK_DARK if is_unlocked else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		ep_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ep_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top_line.add_child(ep_title_lbl)

		var badge_txt: String = ""
		var badge_bg: Color = Color("#efe6d4")
		var badge_bd: Color = Color("#bfa988")
		var badge_col: Color = PopuhovoTheme.INK_MUTED
		if is_available:
			badge_txt = "★ Эпилог открыт!" if is_epilogue_ep else "★ Доступна!"
			badge_bg = Color("#ffefc0")
			badge_bd = Color("#d4921c")
			badge_col = Color("#7c4604")
		elif is_completed:
			badge_txt = "✓ Эпилог пройден" if is_epilogue_ep else "✓ Решено"
			badge_bg = Color("#dff2d9")
			badge_bd = Color("#4e9448")
			badge_col = Color("#245e29")
		elif is_epilogue_ep:
			badge_txt = "★ Тайный эпилог"
			badge_bg = Color("#f6ecd6")
			badge_bd = Color("#c8a056")
			badge_col = Color("#6e4c1a")
		elif bool(ep.get("requires_snezhinka_escort", false)) and not FluffSystem.is_snezhinka_with_gnezdyuh():
			badge_txt = "После спасения Снежинки"
		elif bool(ep.get("requires_swamp_intro", false)) and not FluffSystem.is_snezhinka_ready_for_visits():
			badge_txt = "После Хозяина Болот"
		elif FluffSystem.story_arc < ep_min_arc:
			badge_txt = "Откроется в Главе %s" % _roman_chapter(ep_min_arc)
		else:
			badge_txt = "Нужно %d реш." % ep_min_choices

		var st_pill := PanelContainer.new()
		st_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var st_sb := StyleBoxFlat.new()
		st_sb.bg_color = badge_bg
		st_sb.border_color = badge_bd
		st_sb.set_border_width_all(1)
		st_sb.set_corner_radius_all(6)
		st_sb.content_margin_left = 8
		st_sb.content_margin_right = 8
		st_sb.content_margin_top = 2
		st_sb.content_margin_bottom = 2
		st_pill.add_theme_stylebox_override("panel", st_sb)
		top_line.add_child(st_pill)

		var st_lbl := PopuhovoTheme.make_label(badge_txt, 12, badge_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		st_pill.add_child(st_lbl)

		var speaker_inst: String = str(VN_SPEAKER_INST.get(ep_speaker, ""))
		var talk_part: String = ("Разговор с %s" % speaker_inst) if not speaker_inst.is_empty() else ("Собеседник: %s" % ep_speaker)
		var sub_txt: String = "%s · %s" % [ep_subtitle, talk_part] if not ep_subtitle.is_empty() else talk_part
		var sub_lbl := PopuhovoTheme.make_label(sub_txt, 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mid.add_child(sub_lbl)

		if is_completed:
			var chosen_ch: Dictionary = {}
			var ch_raw: Variant = ep.get("choices", [])
			if typeof(ch_raw) == TYPE_ARRAY:
				for c_v in (ch_raw as Array):
					if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == chosen_id:
						chosen_ch = c_v as Dictionary
						break
			var c_trait: String = str(chosen_ch.get("trait", "care"))
			var c_label: String = str(chosen_ch.get("label", chosen_id))
			var c_conseq: String = str(chosen_ch.get("consequence_summary", ""))
			var tdef: Dictionary = DataRegistry.get_vn_trait(c_trait)
			var tcol: Color = Color(str(tdef.get("color", "#5e3d16")))

			var ch_row := HBoxContainer.new()
			ch_row.alignment = BoxContainer.ALIGNMENT_CENTER
			ch_row.add_theme_constant_override("separation", 6)
			mid.add_child(ch_row)

			var c_ico := TextureRect.new()
			c_ico.texture = _get_vn_trait_tex(c_trait)
			c_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			c_ico.custom_minimum_size = Vector2(18, 18)
			c_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			c_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ch_row.add_child(c_ico)

			var c_lbl := PopuhovoTheme.make_label("Твой выбор: «%s»" % c_label, 13, tcol, HORIZONTAL_ALIGNMENT_LEFT, false, true)
			c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			c_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ch_row.add_child(c_lbl)

			if not c_conseq.is_empty():
				var cons_lbl := PopuhovoTheme.make_label(c_conseq, 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
				cons_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				mid.add_child(cons_lbl)
		elif is_unlocked:
			var who_txt: String = speaker_inst if not speaker_inst.is_empty() else ep_speaker
			var prompt_txt: String = "«%s» — поговори с %s или начни прямо сейчас!" % [ep_prompt, who_txt]
			var prompt_lbl := PopuhovoTheme.make_label(prompt_txt, 13, Color("#5c3f1e"), HORIZONTAL_ALIGNMENT_LEFT)
			prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mid.add_child(prompt_lbl)
		else:
			var lock_txt: String = ""
			if is_epilogue_ep:
				lock_txt = "Тайный эпилог откроется после Золотой Короны и любого финала визуальной новеллы!"
			elif bool(ep.get("requires_snezhinka_escort", false)) and not FluffSystem.is_snezhinka_with_gnezdyuh():
				lock_txt = "Ещё не время — откроется после того, как приведёшь Снежинку в садик Гнездюха."
			elif bool(ep.get("requires_swamp_intro", false)) and not FluffSystem.is_snezhinka_ready_for_visits():
				lock_txt = "Ещё не время — сначала познакомься с Хозяином Болот, а потом загляни к Снежинке в садик!"
			elif FluffSystem.story_arc < ep_min_arc:
				lock_txt = "Ещё не время — откроется в Главе %s по мере прохождения сюжета." % _roman_chapter(ep_min_arc)
			else:
				var need_more: int = maxi(1, ep_min_choices - FluffSystem.vn_choices.size())
				lock_txt = "Ещё не время — прими ещё %d %s в беседах (или дойди до Главы VI)!" % [need_more, _ru_decisions_word(need_more)]
			var lock_lbl := PopuhovoTheme.make_label(lock_txt, 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
			lock_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			mid.add_child(lock_lbl)

		# Right: Interactive Launch / Replay / Locked button
		var act_btn: Button
		if is_available:
			act_btn = _make_vn_action_btn("▶ Начать беседу", "gold")
			act_btn.pressed.connect(_on_vn_episode_launch_pressed.bind(ep_id))
		elif is_completed:
			act_btn = _make_vn_action_btn("→ Изменить выбор", "parchment")
			act_btn.pressed.connect(_on_vn_episode_launch_pressed.bind(ep_id))
		else:
			act_btn = _make_vn_action_btn("Ещё не время", "locked")
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(act_btn)

	PopuhovoTheme.set_scroll_children_pass(_vn_vbox)
	if _vn_scroll != null:
		call_deferred("_restore_scroll_vertical", _vn_scroll, prev_scroll)


func _make_quest_legend_pill(label_text: String, bg_col: Color, text_col: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", sb)
	var lbl := PopuhovoTheme.make_label(label_text, 11, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pill.add_child(lbl)
	return pill


func _make_colored_quest_card(
	cat_key: String,
	title_text: String,
	status_text: String,
	is_done: bool,
	icon_path: String = "",
	badge_override: String = ""
) -> Dictionary:
	var style_cfg: Dictionary = QUEST_CAT_STYLES.get(cat_key, QUEST_CAT_STYLES["mystery"]) as Dictionary
	var accent: Color = style_cfg.get("accent", Color("#7D5AB5")) as Color
	var bg_col: Color = style_cfg.get("bg", Color("#FAF6EC")) as Color
	var border_col: Color = style_cfg.get("border", accent) as Color
	var badge_text_col: Color = style_cfg.get("badge_text", Color("#FFFDF8")) as Color
	var badge_lbl_txt: String = badge_override if not badge_override.is_empty() else str(style_cfg.get("label", ""))

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = bg_col.lerp(Color("#F6F4EE"), 0.35) if is_done else bg_col
	card_sb.border_color = border_col
	card_sb.set_border_width_all(2)
	card_sb.set_corner_radius_all(9)
	card_sb.content_margin_left = 0
	card_sb.content_margin_right = 14
	card_sb.content_margin_top = 10
	card_sb.content_margin_bottom = 10
	card_sb.shadow_color = Color(0.16, 0.10, 0.04, 0.12)
	card_sb.shadow_size = 3
	card.add_theme_stylebox_override("panel", card_sb)
	if is_done and cat_key != "main":
		card.modulate = Color(1.0, 1.0, 1.0, 0.88)

	var outer_row := HBoxContainer.new()
	outer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_row.add_theme_constant_override("separation", 12)
	card.add_child(outer_row)

	var accent_bar := ColorRect.new()
	accent_bar.color = accent
	accent_bar.custom_minimum_size = Vector2(7.0, 0.0)
	accent_bar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_row.add_child(accent_bar)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 6)
	outer_row.add_child(body)

	var hdr_row := HBoxContainer.new()
	hdr_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_row.add_theme_constant_override("separation", 8)
	body.add_child(hdr_row)

	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		var q_ico := TextureRect.new()
		q_ico.texture = load(icon_path) as Texture2D
		q_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		q_ico.custom_minimum_size = Vector2(26, 26)
		q_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		q_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		q_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hdr_row.add_child(q_ico)

	hdr_row.add_child(_make_quest_legend_pill(badge_lbl_txt, accent, badge_text_col))

	var title_lbl := PopuhovoTheme.make_label(title_text, 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_row.add_child(title_lbl)

	if not status_text.is_empty():
		var st_col: Color = Color("#1F6A38") if is_done else accent.darkened(0.18)
		var st_lbl := PopuhovoTheme.make_label(status_text, 13, st_col, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		st_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hdr_row.add_child(st_lbl)

	return {"card": card, "body": body}


func _get_live_main_quest_step() -> String:
	var arc: int = FluffSystem.story_arc
	if FluffSystem.trepuh_leading_to_bath and not FluffSystem.is_snezhinka_rescued():
		return "Доведи трепуха до ванночки (он бежит следом на лапках!)"
	if arc == 1:
		match FluffSystem.story_stage:
			0:
				return "Выйди из садика Гнездюха в деревню Попухово"
			1:
				return "Собери спелые ягодки (%d / %d) и подпушись [R]" % [FluffSystem.story_berries_gathered, FluffSystem.STORY_BERRY_GOAL]
			2:
				return "Проверь тихий писк в терновнике на юго-востоке и помоги Снежинке отмыться"
			3:
				return "Проводи маленькую Снежинку в садик Гнездюха"
			_:
				return "Снежинка в садике! Поговори с Гнездюхом (★ Сюжетная беседа)"
	if arc == 2:
		if not FluffSystem.has_arc_flag("arc2_swamp_talked"):
			if FluffSystem.get_vn_choice("vn_ep1_gnezdyuh_first_wing").is_empty() and not FluffSystem.has_arc_flag("arc2_swamp_coffee_asked"):
				return "Поговори с Гнездюхом в его садике (★ Сюжетная беседа)"
			if not FluffSystem.has_arc_flag("arc2_swamp_coffee_asked"):
				return "Познакомься с Хозяином Болот у западного барьера (налево от садика)"
			if FluffSystem.get_item_count("mint_coffee") >= 1:
				return "Отнеси горячий «Кофе с мятой» Хозяину Болот у западного барьера"
			if FluffSystem.get_item_count("mint") < 1:
				return "Сорви свежую мяту у тропинки (0 / 1) для кофе Хозяина Болот"
			return "Свари «Кофе с мятой» на печке в садике Гнездюха [E]"
		if not FluffSystem.has_arc_flag("witness_suetun_done"):
			return "Поговори с Суетуном у Западного края (Улика 1/5)"
		if not FluffSystem.is_villager_met("strawberry_popuh") or not FluffSystem.is_villager_met("blueberry_popuh"):
			var rem: Array[String] = []
			if not FluffSystem.is_villager_met("strawberry_popuh"):
				rem.append("Клубничную (южный луг)")
			if not FluffSystem.is_villager_met("blueberry_popuh"):
				rem.append("Черничного (у Кладовой)")
			return "Расспроси о трепушащихся малышах: %s" % " и ".join(rem)
		if not FluffSystem.has_arc_flag("arc2_visited"):
			return "Перелети на Хрустальный берег через восточную арку"
		if not FluffSystem.has_arc_flag("arc2_mint_talked"):
			return "Поговори с Дождинкой на Хрустальном берегу"
		if not FluffSystem.has_arc_flag("witness_rain_done"):
			return "Выслушай Дождинку у берега (Улика 2/5)"
		return "Послушай звон Поющих кристаллов [E]"
	if arc == 3:
		if FluffSystem.has_arc_flag("witness_bramble_done") and not FluffSystem.has_arc_flag("healer_seed_checked"):
			return "Покажи семя Хмари Лечебному попуху"
		if not FluffSystem.has_arc_flag("arc3_visited"):
			return "Перелети в Терновую чащу через юго-восточную арку"
		if not FluffSystem.has_arc_flag("arc3_trepuh_talked"):
			return "Познакомься с Ягодкой или трепухами чащи"
		if not FluffSystem.has_arc_flag("witness_bramble_done"):
			return "Поговори с Терновым попухом об игле и Хмари (Улика 3/5)"
		return "Позвони в терновый колокольчик на северной поляне [E]"
	if arc == 4:
		if FluffSystem.has_arc_flag("witness_marsh_done") and not FluffSystem.has_arc_flag("swamp_cornelius_revealed"):
			return "Покажи обрывок чертежа Хозяину Болот"
		if not FluffSystem.has_arc_flag("arc4_visited"):
			return "Перелети на Волшебные болота через северо-восточную арку"
		if not FluffSystem.has_arc_flag("arc4_keeper_talked"):
			return "Поговори с Хранителем болот за дощатым мостиком"
		if not FluffSystem.has_arc_flag("witness_marsh_done"):
			return "Выслушай Хранителя болот у дальней гати (Улика 4/5)"
		return "Зажги древнее Сердце Ивы на восточном островке [E]"
	if arc == 5:
		if not FluffSystem.has_arc_flag("arc5_visited"):
			return "Перелети на Северные вершины через Ледяную арку на севере"
		if not FluffSystem.has_arc_flag("arc5_elder_talked"):
			return "Поговори со Старейшиной или Снежиками за Зеркальным озером"
		if not FluffSystem.has_arc_flag("witness_aurora_done"):
			return "Выслушай Сияющую Снежинку о северной облаве (Улика 5/5)"
		return "Зажги Маяк Северного сияния на восточном берегу [E]"
	if arc == 6:
		if FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
			return "Покажи все 5 улик Дракону Ларну"
		if FluffSystem.has_arc_flag("larn_cornelius_deduced") and not FluffSystem.has_arc_flag("barrier_finale_done"):
			return "Лети к Западному Барьеру: останови замысел Корнелия!"
		if FluffSystem.has_arc_flag("barrier_finale_done") and not FluffSystem.has_arc_flag("arc6_trial_done"):
			return "Пройди Пироговый суд Хозяина Болот"
		if not FluffSystem.has_arc_flag("arc6_visited"):
			return "Войди в Проход Ларна на западной поляне"
		if not FluffSystem.has_arc_flag("arc6_trepuhokos_done"):
			return "Отмой загадочного Трепухокоса на столе Оци"
		if not FluffSystem.has_arc_flag("arc6_mirror_called"):
			return "Позвони в Попухово по зеркальцу Оци"
		if not FluffSystem.has_arc_flag("arc6_trial_done"):
			return "Пройди Пироговый суд Хозяина Болот"
		return "Замысел Корнелия остановлен! Празднуй победу в Попухово!"
	if FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
		return "Покажи все 5 улик Дракону Ларну"
	if FluffSystem.has_arc_flag("larn_cornelius_deduced") and not FluffSystem.has_arc_flag("barrier_finale_done"):
		return "Лети к Западному Барьеру: останови замысел Корнелия!"
	if FluffSystem.has_arc_flag("barrier_finale_done") and not FluffSystem.has_arc_flag("arc6_trial_done"):
		return "Пройди Пироговый суд Хозяина Болот"
	if FluffSystem.is_gold_crown():
		return "Все 6 глав пройдены, а Золотая Корона сияет над Попухово!"
	return "Все главы пройдены! Наполни Корону добрыми делами (%d%% / %d%%)" % [FluffSystem.crown_progress, FluffSystem.GOLD_CROWN_THRESHOLD]


func _append_quest_steps(body: VBoxContainer, steps: Array, done_col: Color) -> void:
	for raw_step: Variant in steps:
		var st: Array = raw_step as Array
		var is_ok: bool = bool(st[1])
		var mark: String = "✓ " if is_ok else "○ "
		var col: Color = done_col if is_ok else PopuhovoTheme.INK_DARK
		var lbl := PopuhovoTheme.make_label("   %s%s" % [mark, str(st[0])], 13, col)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(lbl)


func _refresh_quests() -> void:
	if _quests_vbox == null:
		return
	var prev_scroll: int = 0
	if _quests_scroll != null:
		_cancel_scroll_tween(_quests_scroll)
		prev_scroll = _quests_scroll.scroll_vertical
	for ch: Node in _quests_vbox.get_children():
		_quests_vbox.remove_child(ch)
		ch.queue_free()

	FluffSystem.ensure_active_orders()
	var cur_arc: int = FluffSystem.story_arc
	var sb_all: bool = FluffSystem.sandbox_all_unlocked

	# 1. EMERALD GREEN MAIN STORY CARD (live current chapter progress)
	var main_checks: Array = []
	var main_title: String = ""
	var main_badge: String = ""
	if cur_arc == 1:
		main_badge = "★ СЮЖЕТ · ГЛАВА I"
		main_title = DataRegistry.loc("ARC_TITLE_1")
		main_checks = [
			["Выйти из садика Гнездюха в деревню", FluffSystem.story_stage >= 1],
			["Собрать ягодки (%d / %d) и подпушиться [R]" % [FluffSystem.story_berries_gathered, FluffSystem.STORY_BERRY_GOAL], FluffSystem.story_berries_gathered >= FluffSystem.STORY_BERRY_GOAL],
			["Спасти Снежинку из терновника и отмыть её", FluffSystem.is_snezhinka_rescued()],
			["Проводить Снежинку в садик Гнездюха", FluffSystem.is_snezhinka_with_gnezdyuh()],
		]
	elif cur_arc == 2:
		main_badge = "★ СЮЖЕТ · ГЛАВА II"
		main_title = DataRegistry.loc("ARC_TITLE_2")
		main_checks = [
			["Поговорить с Гнездюхом в садике (★ Сюжетная беседа)", not FluffSystem.get_vn_choice("vn_ep1_gnezdyuh_first_wing").is_empty() or FluffSystem.has_arc_flag("arc2_swamp_coffee_asked") or FluffSystem.has_arc_flag("arc2_swamp_talked")],
			["Познакомиться с Хозяином Болот у западного барьера", FluffSystem.has_arc_flag("arc2_swamp_coffee_asked") or FluffSystem.has_arc_flag("arc2_swamp_talked")],
			["Сварить «Кофе с мятой» на печке Гнездюха и отнести Хозяину Болот", FluffSystem.has_arc_flag("arc2_swamp_talked")],
		]
		if FluffSystem.has_arc_flag("arc2_swamp_talked"):
			main_checks.append(["Расспросить Суетуна у Западного края (Улика 1/5)", FluffSystem.has_arc_flag("witness_suetun_done")])
		main_checks.append(["Расспросить Клубничную на южном лугу (откроет Оранжерею и Салон)", FluffSystem.is_villager_met("strawberry_popuh")])
		main_checks.append(["Расспросить Черничного у Кладовой (откроет Кладовую и Почту)", FluffSystem.is_villager_met("blueberry_popuh")])
		main_checks.append(["Перелететь на Хрустальный берег через восточную арку", FluffSystem.has_arc_flag("arc2_visited")])
		main_checks.append(["Поговорить с Дождинкой на Хрустальном берегу", FluffSystem.has_arc_flag("arc2_mint_talked")])
		if FluffSystem.has_arc_flag("arc2_swamp_talked"):
			main_checks.append(["Выслушать Дождинку у берега (Улика 2/5)", FluffSystem.has_arc_flag("witness_rain_done")])
		main_checks.append(["Послушать звон Поющих кристаллов", FluffSystem.has_arc_flag("arc2_crystal_chimed")])
	elif cur_arc == 3:
		main_badge = "★ СЮЖЕТ · ГЛАВА III"
		main_title = DataRegistry.loc("ARC_TITLE_3")
		main_checks = [
			["Перелететь в Терновую чащу через юго-восточную арку", FluffSystem.has_arc_flag("arc3_visited")],
			["Познакомиться с Ягодкой или трепухами чащи", FluffSystem.has_arc_flag("arc3_trepuh_talked")],
			["Поговорить с Терновым попухом об игле и Хмари (Улика 3/5)", FluffSystem.has_arc_flag("witness_bramble_done")],
			["Показать семя Хмари Лечебному попуху", FluffSystem.has_arc_flag("healer_seed_checked")],
			["Позвонить в терновый колокольчик", FluffSystem.has_arc_flag("arc3_shrine_rung")],
		]
	elif cur_arc == 4:
		main_badge = "★ СЮЖЕТ · ГЛАВА IV"
		main_title = DataRegistry.loc("ARC_TITLE_4")
		main_checks = [
			["Перелететь на Волшебные болота через Арку Болот", FluffSystem.has_arc_flag("arc4_visited")],
			["Поговорить с Хранителем болот", FluffSystem.has_arc_flag("arc4_keeper_talked")],
			["Выслушать Хранителя болот у дальней гати (Улика 4/5)", FluffSystem.has_arc_flag("witness_marsh_done")],
			["Показать чертёж Хозяину Болот (тайна Мастера Корнелия)", FluffSystem.has_arc_flag("swamp_cornelius_revealed")],
			["Зажечь древнее Сердце Ивы на восточном островке", FluffSystem.has_arc_flag("arc4_willow_lit")],
		]
	elif cur_arc == 5:
		main_badge = "★ СЮЖЕТ · ГЛАВА V"
		main_title = DataRegistry.loc("ARC_TITLE_5")
		main_checks = [
			["Перелететь на Северные вершины через Ледяную арку", FluffSystem.has_arc_flag("arc5_visited")],
			["Поговорить со Старейшиной или Снежиками за Зеркальным озером", FluffSystem.has_arc_flag("arc5_elder_talked")],
			["Выслушать Сияющую Снежинку о северной облаве (Улика 5/5)", FluffSystem.has_arc_flag("witness_aurora_done")],
			["Зажечь Маяк Северного сияния", FluffSystem.has_arc_flag("arc5_beacon_lit")],
		]
	elif cur_arc == 6:
		main_badge = "★ СЮЖЕТ · ГЛАВА VI"
		main_title = DataRegistry.loc("ARC_TITLE_6")
		main_checks = [
			["Войти в Проход Ларна на западной поляне", FluffSystem.has_arc_flag("arc6_visited")],
			["Отмыть загадочного Трепухокоса на столе Оци", FluffSystem.has_arc_flag("arc6_trepuhokos_done")],
			["Позвонить в Попухово по зеркальцу Оци", FluffSystem.has_arc_flag("arc6_mirror_called")],
			["Пройти Пироговый суд Хозяина Болот", FluffSystem.has_arc_flag("arc6_trial_done")],
			["Показать все 5 улик Дракону Ларну в библиотеке", FluffSystem.has_arc_flag("larn_cornelius_deduced")],
			["Остановить замысел Корнелия у Западного Барьера («Напев Тёплого Купола»)", FluffSystem.has_arc_flag("barrier_finale_done")],
		]
	else:
		main_badge = "★ СЮЖЕТ · ФИНАЛ"
		main_title = "Золотая Корона Попухово"
		main_checks = [
			["Завершить все 6 глав истории Попухово", true],
			["Показать все 5 улик Дракону Ларну в библиотеке", FluffSystem.has_arc_flag("larn_cornelius_deduced")],
			["Остановить замысел Корнелия у Западного Барьера («Напев Тёплого Купола»)", FluffSystem.has_arc_flag("barrier_finale_done")],
			["Наполнить Корону до 100%% (%d%% / %d%%)" % [FluffSystem.crown_progress, FluffSystem.GOLD_CROWN_THRESHOLD], FluffSystem.is_gold_crown()],
		]

	var main_done_cnt: int = 0
	for mc: Variant in main_checks:
		if bool((mc as Array)[1]):
			main_done_cnt += 1
	var main_all_done: bool = (main_checks.size() > 0 and main_done_cnt >= main_checks.size())
	var main_status: String = "✓ Глава завершена" if main_all_done else "Шагов: %d / %d" % [main_done_cnt, main_checks.size()]

	var main_card_d: Dictionary = _make_colored_quest_card(
		"main",
		main_title,
		main_status,
		main_all_done,
		"%sicon_crown_gold.png" % PopuhovoTheme.UI_DIR,
		main_badge
	)
	var main_body: VBoxContainer = main_card_d["body"] as VBoxContainer
	_quests_vbox.add_child(main_card_d["card"] as Control)

	# Highlighted active next-step pill inside emerald card
	var next_box := PanelContainer.new()
	next_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nb_sb := StyleBoxFlat.new()
	nb_sb.bg_color = Color("#DCF2E2")
	nb_sb.border_color = Color("#3E925B")
	nb_sb.set_border_width_all(1)
	nb_sb.set_corner_radius_all(6)
	nb_sb.content_margin_left = 10
	nb_sb.content_margin_right = 10
	nb_sb.content_margin_top = 5
	nb_sb.content_margin_bottom = 5
	next_box.add_theme_stylebox_override("panel", nb_sb)
	var next_lbl := PopuhovoTheme.make_label("▶ Сейчас: %s" % _get_live_main_quest_step(), 14, Color("#184E2B"), HORIZONTAL_ALIGNMENT_LEFT, true)
	next_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next_box.add_child(next_lbl)
	main_body.add_child(next_box)

	if _is_barrier_investigation_visible():
		main_body.add_child(_make_barrier_progress_chip_row())

	_append_quest_steps(main_body, main_checks, Color("#1E6B38"))

	var main_foot := HBoxContainer.new()
	main_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	main_foot.add_theme_constant_override("separation", 8)
	main_body.add_child(main_foot)
	var done_arcs_txt: Array[String] = []
	for a_n: int in range(1, 7):
		if FluffSystem.is_arc_completed(a_n):
			done_arcs_txt.append(_roman_chapter(a_n))
	var completed_note: String = (
		"✓ Пройденные главы: %s" % ", ".join(done_arcs_txt)
		if not done_arcs_txt.is_empty()
		else "Первая глава — начало твоего пути в Попухово"
	)
	var comp_lbl := PopuhovoTheme.make_label(completed_note, 12, Color("#2B6A40"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	comp_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_foot.add_child(comp_lbl)

	var to_chapters_btn := _make_compact_tab_btn("Все главы →", "", 12, Vector2(118, 30), 10)
	to_chapters_btn.pressed.connect(func() -> void: _switch_tab(TAB_CHAPTERS, true))
	main_foot.add_child(to_chapters_btn)

	# 2. PROGRESSIVE COLOR-CODED SIDE QUESTS (spoiler-free for current arc!)
	var side_hdr := PopuhovoTheme.make_label("Вспомогательные задания", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_quests_vbox.add_child(side_hdr)

	var active_side_count: int = 0
	var side_entries: Array[Dictionary] = []

	# 2a. First Puhsteval Surprise (friends — Arc III+)
	var fp: Dictionary = FluffSystem.get_festival_prep_status()
	if bool(fp.get("announced", false)):
		var f_done: bool = bool(fp.get("done", false))
		var f_ready: bool = bool(fp.get("ready", false))
		if not f_done:
			active_side_count += 1
		var groomed_cnt: int = int(fp.get("groomed_count", 0))
		var catch_best: int = int(fp.get("catch_trepuh_best", 0))
		var puhraoke_best: int = int(fp.get("puhraoke_best", 0))
		var orch_cnt: int = int(fp.get("orchestra_count", 0))
		var cooked_cnt: int = int(fp.get("cooked_count", 0))
		side_entries.append({
			"priority": 0 if f_ready and not f_done else (1 if not f_done else 3),
			"cat": "friends",
			"title": "Сюрприз Попухово: Первый Пухстеваль",
			"status": "✓ Праздник открыт!" if f_done else ("★ Готово — открываем!" if f_ready else "В подготовке"),
			"done": f_done,
			"icon": "res://assets/original/icons/icon_star_trophy.png",
			"desc": "Веселух и Суетун тайно готовят Первый Пухстеваль — выполни 3 испытания, чтобы площадь засияла огнями!",
			"steps": [
				["Суетун: усмирить 2 трепухов (%d/2), набрать ≥80 в «Поймай трепуха!» (%d/80) или вернуть звёздочку Снежинки" % [mini(2, groomed_cnt), mini(80, catch_best)], bool(fp.get("step_trepuhs", false))],
				["Веселух: Пухраоке на ≥5 (%d/5) или концерт в Оркестре (%d/1)" % [mini(5, puhraoke_best), mini(1, orch_cnt)], bool(fp.get("step_rehearsal", false))],
				["Пекарня: приготовить 2 угощения (%d/2)" % mini(2, cooked_cnt), bool(fp.get("step_feast", false))],
			],
			"action": "festival" if not f_done else "",
			"action_ready": f_ready,
		})

	# 2b. Poetry Mystery (friends — Arc II+ once Blueberry met)
	var pq: int = FluffSystem.poetry_quest_stage
	if cur_arc >= 3 or sb_all or pq > 0 or (cur_arc >= 2 and FluffSystem.is_villager_met("blueberry_popuh")):
		var pq_done: bool = pq >= 5
		if not pq_done:
			active_side_count += 1
		var clue_notes: Array[String] = []
		if FluffSystem.poetry_clues.has("clue_pawprint"):
			clue_notes.append("◆ Колючий след в репьях")
		if FluffSystem.poetry_clues.has("clue_confession"):
			clue_notes.append("✦ Признание Лечебного")
		if FluffSystem.healer_washed:
			clue_notes.append("✓ Лечебный попух отмылся")
		side_entries.append({
			"priority": 1 if pq >= 1 and not pq_done else (2 if not pq_done else 3),
			"cat": "friends",
			"title": DataRegistry.loc("QUEST_POETRY_TITLE"),
			"status": "✓ Дело раскрыто" if pq_done else ("★ Идёт следствие" if pq >= 1 else "Поговори с Черничным"),
			"done": pq_done,
			"icon": "res://assets/original/icons/clue_poem.png",
			"desc": ("Улики: " + " · ".join(clue_notes)) if not clue_notes.is_empty() else "",
			"steps": [
				["Поговорить с Черничным попушком у Почты", pq >= 1],
				["Взять листочек со стихами у Клубничной у Оранжереи", pq >= 2],
				["Сверить след лапки и поговорить с Лечебным трепухом у лечебной", pq >= 3],
				["Показать признание Клубничной и обелить имя Черничного", pq >= 5],
			],
		})

	# 2c. Snezhinka's Stolen Snowflake (care — Arc II+ once ready for visits)
	var sq: int = FluffSystem.snowflake_quest_stage
	if cur_arc >= 3 or sb_all or sq > 0 or FluffSystem.is_snezhinka_ready_for_visits():
		var sq_done: bool = sq >= 3
		if not sq_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if sq >= 1 and not sq_done else (2 if not sq_done else 3),
			"cat": "care",
			"title": DataRegistry.loc("QUEST_SNOWFLAKE_TITLE"),
			"status": "✓ Снежинка вернулась!" if sq_done else ("★ Поиски в чаще" if sq >= 1 else "Навести Снежинку в садике"),
			"done": sq_done,
			"icon": "res://assets/original/icons/clue_snowflake.png",
			"steps": [
				["Навестить Снежинку в садике Гнездюха и узнать о пропаже", sq >= 1],
				["Найти тернового трепуха-воришку в Терновой чаще", sq >= 2],
				["Вернуть ажурную снежинку на ушки Снежинки", sq >= 3],
			],
		})

	# 2d. Nest & Yard Build Tutorial (care — Arc IV+)
	if cur_arc >= 4 or sb_all or FluffSystem.is_feature_unlocked("nest_build"):
		var nb_done: bool = FluffSystem.is_feature_unlocked("nest_build")
		if not nb_done:
			active_side_count += 1
		var cozy_now: int = FluffSystem.get_nest_cozy_score()
		var cozy_max: int = FluffSystem.get_max_nest_cozy_score()
		side_entries.append({
			"priority": 1 if not nb_done else 3,
			"cat": "care",
			"title": "Обустройство гнёздышка и дворика",
			"status": "✓ Уют: %d/%d ★" % [cozy_now, cozy_max] if nb_done else "Урок у Гнездюха",
			"done": nb_done,
			"icon": "res://assets/original/ui/icon_sandbox_build.png",
			"desc": "После подвигов в Терновой чаще Гнездюх научит тебя обустраивать собственное гнёздышко и дворик клавишей [B].",
			"steps": [
				["Завершить Главу III и окрепнуть в долине", cur_arc >= 4 or nb_done],
				["Поговорить с Гнездюхом в его садике и пройти урок обустройства", nb_done],
			],
			"action": "nest_build" if nb_done else "",
			"action_ready": nb_done,
		})

	# 2e. Fire Spring Mystery (mystery — Arc II+ once Hot Springs unlocked)
	var fsq: int = FluffSystem.fire_spring_quest_stage
	if cur_arc >= 3 or sb_all or fsq > 0 or FluffSystem.is_feature_unlocked("hot_springs"):
		var fsq_done: bool = fsq >= 3
		if not fsq_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if fsq >= 1 and not fsq_done else (2 if not fsq_done else 3),
			"cat": "mystery",
			"title": "Тайна Тёплого источника",
			"status": "✓ Источник отогрет!" if fsq_done else ("★ Ищем камень" if fsq >= 1 else "Поговори с Солнечным"),
			"done": fsq_done,
			"icon": "res://assets/original/icons/craft_mint_balm.png",
			"steps": [
				["Поговорить с Солнечным о стынущем источнике", fsq >= 1],
				["Отогреть камень у Тёплого источника", fsq >= 2],
				["Вернуться за наградой и рецептом фонаря", fsq >= 3],
			],
		})

	# 2f. Missing Starry Fluff Book (mystery — Arc II+ once School unlocked)
	var sbq: int = FluffSystem.school_book_quest_stage
	if cur_arc >= 3 or sb_all or sbq > 0 or FluffSystem.is_feature_unlocked("school"):
		var sbq_done: bool = sbq >= 3
		if not sbq_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if sbq >= 1 and not sbq_done else (2 if not sbq_done else 3),
			"cat": "mystery",
			"title": "Пропавшая книга звёздного пуха",
			"status": "✓ Книга в школе!" if sbq_done else ("★ Ищем у пруда" if sbq >= 1 else "Поговори с Мятным"),
			"done": sbq_done,
			"icon": "res://assets/original/icons/icon_larn_storybook.png",
			"steps": [
				["Узнать у Мятного попуха о пропаже книжки", sbq >= 1],
				["Проверить бережок Волшебного пруда на востоке", sbq >= 2],
				["Вернуть книгу Мятному попуху", sbq >= 3],
			],
		})

	# 2g. Festival Pie (kitchen — Arc III+)
	var pfq: int = FluffSystem.pie_festival_quest_stage
	if cur_arc >= 3 or sb_all or pfq > 0:
		var pfq_done: bool = pfq >= 3
		if not pfq_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if pfq >= 1 and not pfq_done else (2 if not pfq_done else 3),
			"cat": "kitchen",
			"title": "Главный пирог Пухстеваля",
			"status": "✓ Пирог готов!" if pfq_done else ("★ Печём в Пекарне" if pfq >= 1 else "Загляни к Гнездюху"),
			"done": pfq_done,
			"icon": "res://assets/original/icons/dish_berry_pie.png",
			"steps": [
				["Взять поручение у Гнездюха в Садике", pfq >= 1],
				["Принести 2 Клубники + 2 Черники (или Ягодный пирог) в Пекарню", pfq >= 2],
				["Отнести праздничный торт Гнездюху", pfq >= 3],
			],
		})

	# 2h. Grooming Wild Popushki (care — Arc III+)
	var g_count: int = FluffSystem.get_groomed_wild_count()
	var g_total: int = FluffSystem.WILD_TREPUH_SPECIES.size()
	if cur_arc >= 3 or sb_all or g_count > 0:
		var g_done: bool = g_count >= g_total
		if not g_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if g_count > 0 and not g_done else (2 if not g_done else 3),
			"cat": "care",
			"title": DataRegistry.loc("QUEST_WILD_GROOM_TITLE"),
			"status": "✓ Все %d ухожены!" % g_total if g_done else "Ухожено: %d / %d" % [g_count, g_total],
			"done": g_done,
			"icon": "res://assets/original/icons/craft_fluff_comb.png",
			"desc": "Смастери Пуховую чесалку, Мятный бальзам или Шёлковый шампунь на очаге или в Лечебной и расчеши попушков в Терновой чаще и на Болотах.",
			"steps": [],
		})

	# 2i. Swamp Master Council (friends — Arc IV+)
	var sw_prog: Dictionary = FluffSystem.get_swamp_council_progress()
	var sw_done_n: int = int(sw_prog.get("done", 0))
	if cur_arc >= 4 or sb_all or sw_done_n > 0:
		var sw_done: bool = sw_done_n >= 3
		if not sw_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if sw_done_n > 0 and not sw_done else (2 if not sw_done else 3),
			"cat": "friends",
			"title": "Болотный совет Хозяина Болот",
			"status": "✓ Тёплый купол подарен!" if sw_done else "Дела совета: %d / 3" % sw_done_n,
			"done": sw_done,
			"icon": "res://assets/original/ui/portrait_swamp_master.png",
			"steps": [
				["Успокоить кротиков (1 Мята + 1 Болотная пушица)", FluffSystem.swamp_council_moles_done],
				["Сварить крепкий кофе (1 Лесной орех + 1 Морошка)", FluffSystem.swamp_council_coffee_done],
				["Выиграть раунд в прятки с горошком", FluffSystem.swamp_blessing_done],
			],
		})

	# 2j. Underground Popuhovo Mysteries (mystery — Arc IV+ or visited)
	var d_sum: Dictionary = FluffSystem.get_dungeon_summary()
	var d_stones: int = int(d_sum.get("stones", 0))
	var d_stones_total: int = maxi(1, int(d_sum.get("stones_total", 4)))
	var d_tablets: int = int(d_sum.get("tablets", 0))
	var d_tablets_total: int = maxi(1, int(d_sum.get("tablets_total", 6)))
	var d_king_ok: bool = bool(d_sum.get("trepuh_rescued", false))
	var d_beacon_ok: bool = bool(d_sum.get("shrine_awakened", false))
	var d_visited: bool = bool(d_sum.get("visited", false)) or d_stones > 0 or d_tablets > 0 or d_king_ok or d_beacon_ok
	var d_done_steps: int = (1 if d_stones >= d_stones_total else 0) + (1 if d_tablets >= d_tablets_total else 0) + (1 if d_king_ok else 0) + (1 if d_beacon_ok else 0)
	if FluffSystem.is_feature_unlocked("dungeon") or d_visited:
		var d_done: bool = d_done_steps >= 4
		if not d_done:
			active_side_count += 1
		side_entries.append({
			"priority": 1 if d_visited and not d_done else (2 if not d_done else 3),
			"cat": "mystery",
			"title": "Тайны Подземного Попухово",
			"status": "✓ Все тайны раскрыты!" if d_done else "Прогресс: %d / 4" % d_done_steps,
			"done": d_done,
			"icon": "res://assets/original/dungeon/dungeon_root_shrine.png",
			"steps": [
				["Зачарованные камни подземелья: %d / %d" % [d_stones, d_stones_total], d_stones >= d_stones_total],
				["Древние скрижали подземелья: %d / %d" % [d_tablets, d_tablets_total], d_tablets >= d_tablets_total],
				["Угостить Королевского трепуха в Грибном гроте", d_king_ok],
				["Зажечь Корневой Маяк в Святилище Древних", d_beacon_ok],
			],
		})

	# Active village orders (kitchen — unlocked after Blueberry in Arc II)
	var orders_shown: int = 0
	if FluffSystem.is_feature_unlocked("orders"):
		for oid_v: Variant in FluffSystem.active_order_ids:
			var oid: String = str(oid_v)
			var od: Dictionary = DataRegistry.get_order(oid)
			if od.is_empty():
				continue
			orders_shown += 1
			active_side_count += 1
			var vid: String = str(od.get("villager", "gnezdyuh"))
			var pop_def: Dictionary = DataRegistry.get_popushok(vid)
			var vname: String = DataRegistry.loc(str(pop_def.get("name_key", vid)))
			var req_id: String = str(od.get("item_id", ""))
			var req_cnt: int = int(od.get("count", 1))
			var have: int = int(FluffSystem.inventory.get(req_id, 0))
			var req_def: Dictionary = DataRegistry.get_item(req_id)
			var req_name: String = DataRegistry.loc(str(req_def.get("name_key", req_id)))
			var rew_id: String = str(od.get("reward_item", ""))
			var rew_def: Dictionary = DataRegistry.get_item(rew_id)
			var rew_name: String = DataRegistry.loc(str(rew_def.get("name_key", rew_id)))
			var ready: bool = FluffSystem.can_complete_order(oid)
			var o_card_d: Dictionary = _make_colored_quest_card(
				"kitchen",
				"%s — %s" % [str(od.get("title", "")), vname],
				"★ Готово к сдаче!" if ready else "%s: %d / %d" % [req_name, have, req_cnt],
				false,
				str(req_def.get("icon", ""))
			)
			var o_body: VBoxContainer = o_card_d["body"] as VBoxContainer
			var o_desc := PopuhovoTheme.make_label(str(od.get("desc", "")), 13, PopuhovoTheme.INK_MUTED)
			o_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			o_body.add_child(o_desc)

			var o_foot := HBoxContainer.new()
			o_foot.alignment = BoxContainer.ALIGNMENT_CENTER
			o_foot.add_theme_constant_override("separation", 8)
			o_body.add_child(o_foot)
			var rew_lbl := PopuhovoTheme.make_label(
				"Награда: +%d ♥ · +%d%% Короны · +%d %s" % [int(od.get("hearts_reward", 2)), int(od.get("crown_reward", 2)), int(od.get("reward_count", 1)), rew_name],
				12,
				Color("#6E4C1B")
			)
			rew_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			rew_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			o_foot.add_child(rew_lbl)

			var turn_btn := _make_compact_tab_btn("Выполнить" if ready else "Соберу", "", 13, Vector2(114, 34), 12)
			turn_btn.disabled = not ready
			var c_oid: String = oid
			turn_btn.pressed.connect(func() -> void:
				var res: Dictionary = FluffSystem.complete_order(c_oid)
				if bool(res.get("ok", false)):
					AudioSystem.play_celebrate_chord()
					_refresh_quests()
					_refresh_basket()
					_refresh_folk()
					_refresh_pass_panel()
			)
			o_foot.add_child(turn_btn)
			_quests_vbox.add_child(o_card_d["card"] as Control)

	# Sort side quests: ready/in-progress first, then available, then completed
	side_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("priority", 2)) < int(b.get("priority", 2))
	)

	for se: Dictionary in side_entries:
		var se_card_d: Dictionary = _make_colored_quest_card(
			str(se.get("cat", "mystery")),
			str(se.get("title", "")),
			str(se.get("status", "")),
			bool(se.get("done", false)),
			str(se.get("icon", ""))
		)
		var se_body: VBoxContainer = se_card_d["body"] as VBoxContainer
		var se_desc: String = str(se.get("desc", ""))
		if not se_desc.is_empty():
			var dlbl := PopuhovoTheme.make_label(se_desc, 13, PopuhovoTheme.INK_MUTED)
			dlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			se_body.add_child(dlbl)
		var se_steps: Array = se.get("steps", []) as Array
		if not se_steps.is_empty():
			_append_quest_steps(se_body, se_steps, Color("#246B3B"))
		var act_kind: String = str(se.get("action", ""))
		if act_kind == "festival":
			var f_ready_flag: bool = bool(se.get("action_ready", false))
			var f_row := HBoxContainer.new()
			f_row.alignment = BoxContainer.ALIGNMENT_END
			se_body.add_child(f_row)
			var f_btn := PopuhovoTheme.make_button(
				"★ Открыть Первый Пухстеваль!" if f_ready_flag else "Сначала выполни все 3 испытания",
				"",
				13,
				Vector2(276, 38),
				16,
				true
			)
			f_btn.disabled = not f_ready_flag
			f_btn.pressed.connect(func() -> void:
				if FluffSystem.unlock_village_festivals():
					AudioSystem.play_celebrate_chord()
					_close_journal()
			)
			f_row.add_child(f_btn)
		elif act_kind == "nest_build":
			var nb_row := HBoxContainer.new()
			nb_row.alignment = BoxContainer.ALIGNMENT_END
			se_body.add_child(nb_row)
			var nb_btn := _make_compact_tab_btn("Обустроить [B]", "res://assets/original/ui/icon_sandbox_build.png", 13, Vector2(168, 34), 12)
			nb_btn.pressed.connect(func() -> void:
				_close_journal()
				EventBus.build_mode_requested.emit("")
			)
			nb_row.add_child(nb_btn)
		_quests_vbox.add_child(se_card_d["card"] as Control)

	# Daily Gazette card (kitchen — unlocked in Arc III)
	if FluffSystem.is_feature_unlocked("gazette"):
		var g_card_d: Dictionary = _make_colored_quest_card(
			"kitchen",
			"Вестник Попухово и Ежедневные поручения",
			"Серия: %d дн." % FluffSystem.daily_order_streak,
			false,
			"res://assets/original/icons/icon_puh_gazette.png"
		)
		var g_body: VBoxContainer = g_card_d["body"] as VBoxContainer
		var g_row := HBoxContainer.new()
		g_row.alignment = BoxContainer.ALIGNMENT_CENTER
		g_row.add_theme_constant_override("separation", 8)
		g_body.add_child(g_row)
		var g_sum := PopuhovoTheme.make_label(
			"Выполнено поручений дня: %d · Глубина нор: %d ур." % [FluffSystem.daily_orders_total_done, FluffSystem.deep_burrow_max_depth],
			13,
			PopuhovoTheme.INK_MUTED
		)
		g_sum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		g_row.add_child(g_sum)
		var g_btn := _make_compact_tab_btn("Открыть Вестник [N]", "", 13, Vector2(188, 36), 12)
		g_btn.pressed.connect(_on_open_endless_hub_pressed)
		g_row.add_child(g_btn)
		_quests_vbox.add_child(g_card_d["card"] as Control)

	# Early-game spoiler-free friendly empty state when no side quests are unlocked yet
	if side_entries.is_empty() and orders_shown == 0 and not FluffSystem.is_feature_unlocked("gazette"):
		var empty_card := PanelContainer.new()
		empty_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ec_sb := StyleBoxFlat.new()
		ec_sb.bg_color = Color("#F9F3E4")
		ec_sb.border_color = Color("#C4A56E")
		ec_sb.set_border_width_all(1)
		ec_sb.set_corner_radius_all(8)
		ec_sb.content_margin_left = 14
		ec_sb.content_margin_right = 14
		ec_sb.content_margin_top = 12
		ec_sb.content_margin_bottom = 12
		empty_card.add_theme_stylebox_override("panel", ec_sb)
		var ec_lbl := PopuhovoTheme.make_label(
			"Пока главная забота — освоиться в Попухово и выполнить шаги текущей главы. По мере знакомства с жителями здесь появятся добрые поручения и тайны долины!",
			14,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		ec_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_card.add_child(ec_lbl)
		_quests_vbox.add_child(empty_card)

	if _quests_summary_lbl != null:
		var arc_tag: String = "Глава %s" % _roman_chapter(cur_arc) if cur_arc <= 6 else "Финал"
		_quests_summary_lbl.text = "%s · Побочных: %d" % [arc_tag, active_side_count]

	PopuhovoTheme.set_scroll_children_pass(_quests_vbox)
	if _quests_scroll != null:
		call_deferred("_restore_scroll_vertical", _quests_scroll, prev_scroll)
		call_deferred("_sync_scroll_nav", _quests_scroll)


func _process(delta: float) -> void:
	if not visible or _active_tab != TAB_MAP or _map_canvas == null or not FluffSystem.is_feature_unlocked("valley_map"):
		return
	_map_canvas.pulse += delta
	_map_fog_time += delta
	if _map_fog_rect != null and _map_fog_rect.material is ShaderMaterial:
		(_map_fog_rect.material as ShaderMaterial).set_shader_parameter("u_time", _map_fog_time)
	if _map_canvas.show_player_marker:
		var zone_player := _find_zone_player(_active_map_zone)
		if zone_player != null:
			var ws: Vector2 = WorldMapRegistry.get_zone_world_size(_active_map_zone)
			_map_canvas.player_norm = Vector2(
				clampf(zone_player.position.x / maxf(1.0, ws.x), 0.0, 1.0),
				clampf(zone_player.position.y / maxf(1.0, ws.y), 0.0, 1.0)
			)
	_map_canvas.queue_redraw()
