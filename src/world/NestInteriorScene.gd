class_name NestInteriorScene
extends Node2D

## Enterable cozy circular Popushok nest room (320x224) with multi-floor furniture
## (подУхи, очаг с чаем, корзинка с клубочками и варежками, Пухфликс, Тетрадь попуха, погребок).

const INT_DIR := "res://assets/original/interior/"
const INTERIORS_JSON := "res://data/interiors.json"
const ROOM_WORLD_W := 320.0
const ROOM_WORLD_H := 224.0
const PATH_COTTAGE_ARCH_FG := "res://assets/original/interior/cottage_arch_overlay.png"
const PATH_NEST_ARCH_FG := "res://assets/original/interior/nest_arch_overlay.png"
const RECT_GROUND_ROOM_SPRITES: Array[String] = [
	"cottage_rect_interior_base.png",
	"bakery_rect_interior_base.png",
	"salon_rect_interior_base.png",
	"burrow_rect_interior_base.png",
	"greenhouse_interior_base.png",
]
const MAX_LIGHTS := 32
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_NEST_TREAT_TABLE: Texture2D = preload("res://assets/original/props/mw12_nest_treat_table.png")
const TEX_TROPHY_PEDESTAL: Texture2D = preload("res://assets/original/props/mw12_trophy_pedestal.png")
const TEX_CAKE_HONEY_BERRY: Texture2D = preload("res://assets/original/props/mw11_cake_honey_berry.png")
const TEX_CAKE_ROYAL_CHOCO: Texture2D = preload("res://assets/original/props/mw11_cake_royal_choco.png")
const TEX_CAKE_BERRY_CREAM: Texture2D = preload("res://assets/original/props/mw11_cake_berry_cream.png")
const TEX_NEST_GUEST_TEA: Texture2D = preload("res://assets/original/icons/icon_nest_guest_tea.png")
const TEX_GUEST_LARN_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const TEX_GUEST_OTSI_ANIM: Texture2D = preload("res://assets/original/sprites/species/otsi_anim_sheet.png")
const TEX_GUEST_SWAMP_MASTER: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")
const ICON_NEST_GUEST_TEA_PATH := "res://assets/original/icons/icon_nest_guest_tea.png"
const ICON_NEST_THEME_PATH := "res://assets/original/ui/icon_sandbox_build.png"
const NEST_GUEST_POS := Vector2(174.0, 122.0)
const NEST_TREAT_TABLE_POS := Vector2(155.0, 133.0)
const ANNUAL_TROPHY_POS := Vector2(130.0, 94.0)
const NEST_LEFT_WINDOW_POS := Vector2(111.0, 45.0)
const NEST_RIGHT_WINDOW_POS := Vector2(203.0, 45.0)
const NEST_WALL_PHOTO_POS := Vector2(159.0, 44.0)
const NEST_INVITE_GUESTS: Array[Dictionary] = [
	{"id": "snezhik", "name": "Снежинка"},
	{"id": "mint_popuh", "name": "Мятный"},
	{"id": "strawberry_popuh", "name": "Клубничка"},
	{"id": "blueberry_popuh", "name": "Черничный"},
	{"id": "gnezdyuh", "name": "Гнездюх"},
	{"id": "larn", "name": "Дракон Ларн"},
	{"id": "otsi", "name": "Оци"},
	{"id": "swamp_master", "name": "Хозяин болот"},
]
const WALL_PHOTO_ZONE_NAMES: Dictionary = {
	"village": "Деревня Попухово",
	"underground_dungeon": "Подземное Попухово",
	"endless_burrows": "Бесконечные Корневые Норы",
	"glade_nest": "Уютное гнёздышко",
	"nest_interior": "Королевское гнёздышко",
	"crystal_shore": "Хрустальный берег",
	"sea_grotto": "Ракушечный Грот",
	"bramble_thicket": "Терновая чаща",
	"magic_marshes": "Волшебные болота",
	"snow_peaks": "Снежные пики",
	"hozyaiskaya_yard": "Хозяйский двор",
	"dragon_castle": "Замок Дракона",
}
const WALL_PHOTO_SEASON_NAMES: Dictionary = {
	"spring": "Весна",
	"summer": "Лето",
	"autumn": "Осень",
	"winter": "Зима",
}
const WALL_PHOTO_PHASE_NAMES: Dictionary = {
	"morning": "Утро",
	"day": "День",
	"evening": "Вечер",
	"night": "Ночь",
}
const CELLAR_FRUITS := [
	"cloudberry", "strawberry", "blueberry", "raspberry",
	"lingonberry", "gooseberry", "cranberry", "currant",
]
const FURNITURE_SCALES: Dictionary = {
	"furn_plush_rug": 0.78,
	"furn_tea_table": 0.68,
	"furn_bookshelf": 0.70,
	"furn_armchair": 0.70,
	"furn_floor_lamp": 0.66,
	"furn_potted_fern": 0.66,
	"furn_cat_cushion": 0.66,
	"furn_music_box": 0.65,
}
const FURNITURE_BOOK_QUOTES: Array[String] = [
	"«Кто расчёсывает пух перед сном, тому снятся ягодные облака»",
	"«Сказка о Ларне и Оци: даже дракон любит горячий чай с пирогом»",
	"«Попуховая мудрость: самый уютный дом — тот, что украшен лапками»",
	"«Легенда Северных пиков: звёзды зажигаются от доброго смеха»",
	"«Трактат о чаепитии: две ягоды — сладость, три — пора к купели!»",
]
const FURNITURE_MUSIC_MELODIES: Array = [
	[1046.50, 1174.66, 1318.51, 1567.98, 1318.51, 1046.50],
	[1318.51, 1567.98, 1760.00, 1567.98, 1318.51, 1174.66],
	[1046.50, 1318.51, 1567.98, 2093.00, 1760.00, 1567.98],
]

var nest_id: String = "royal"
var nest_variant: String = "royal"
var initial_spawn_pos: Vector2 = Vector2(160.0, 152.0)
var initial_facing_x: float = 0.0

var player: PlayerPopushok
var _gnezdyuh_npc: NpcPopushok
var _snezhinka_npc: NpcPopushok
var _companion_npc: NpcPopushok
var _nest_guest_npc: NestGuestNpc
var _treat_table_node: NestTreatTableDisplay = null
var _annual_trophy_node: AnnualTrophyPedestal
var _cam: Camera2D
var _zoom_level: float = 3.2
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _puhflix_idx: int = 0
var _music_box_rewarded: bool = false
var _music_box_fx: Node2D = null
var _music_box_fx_floor: int = -1
var _music_box_fx_pos: Vector2 = Vector2.ZERO
var _snack_taken: bool = false
var _basket_rewarded: bool = false
var _cellar_picks: int = 0
var _cellar_supply_taken: bool = false
var _lamp_lit: bool = true
var _lamp_pos: Vector2 = Vector2.ZERO
var _lamp_particles: CPUParticles2D
var _lamp_sprite: Sprite2D
var _treasure_rewarded: bool = false
var _treasure_idx: int = 0
var _oven_treated: bool = false
var _mail_idx: int = 0
var _mail_rewarded: bool = false
var _chalk_rewarded: bool = false
var _salon_rewarded: bool = false
var _spirit_rewarded: bool = false
var _greenhouse_bed_picks: int = 0
var _school_lesson_idx: int = 0
var _snack_item: String = "cloudberry"
var _hearth_pos: Vector2 = Vector2(160.0, 95.0)
var _mirror_pos: Vector2 = Vector2.ZERO
var _tunnel_pos: Vector2 = Vector2.ZERO
var _current_floor: int = 1
var _nest_cfg: Dictionary = {}
var _all_floors: Dictionary = {}
var _nest_title: String = ""
var _room_sprite: Sprite2D
var _void_rect: Polygon2D
var _door_arch_fg: Sprite2D
var _room_base_tint: Color = Color.WHITE
var _current_room_file: String = "nest_interior_base.png"
var _user_zoom_overridden: bool = false
var _fallback_tex_cache: Dictionary = {}
var _floor_rug_node: CanvasItem = null
var _floor_rug_base_tint: Color = Color.WHITE
var _room_bounds: StaticBody2D
var _current_room_shape: String = ""
var _doorway_stopper: CollisionShape2D
var _exit_node: NestExitInteractable
var _floor_nodes: Array[Node] = []
var _decor_nodes: Array[Node] = []
var _furniture_nodes: Array[Node] = []
var _trophy_lights: Array[Array] = []
var _furniture_lights: Array[Array] = []
var _annual_trophy_lights: Array[Array] = []
var _treat_table_lights: Array[Array] = []
var _decor_lights: Array[Array] = []
var _last_treat_sig: String = ""
var _furn_melody_idx: int = 0
var _furn_book_idx: int = 0
var _lullaby_layer: CanvasLayer
var _lullaby_rect: ColorRect
var _lullaby_lbl: Label
var _busy: bool = false
var _in_bed: bool = false
var _bed_pos: Vector2 = Vector2.ZERO
var _bed_return_pos: Vector2 = Vector2.ZERO
var _bed_rest_accum: float = 0.0
var _weather_windows: Array[NestWeatherWindow] = []
var _live_hearth_fx: NestLiveHearthFx = null
var _wall_photo_frame: NestWallPhotoFrame = null
var _theme_garland_node: NestThemeGarlandNode = null
var _rug_accent_border: NestRugAccentBorder = null
var _dialogue_open: bool = false
var _nest_hud_layer: CanvasLayer = null
var _nest_hud_root: Control = null
var _guest_btn: Button = null
var _theme_btn: Button = null
var _guest_popover: PanelContainer = null
var _theme_popover: PanelContainer = null
var _guest_item_btns: Dictionary = {}
var _theme_item_btns: Dictionary = {}
var _theme_name_lbls: Dictionary = {}
var _theme_active_lbls: Dictionary = {}


class PropShadowOval extends Node2D:
	var rx: float = 20.0
	var ry: float = 7.0

	func _draw() -> void:
		var col := Color(0.14, 0.08, 0.04, 0.24)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)


class FloorRugDecor extends Node2D:
	var rug_style: String = "royal_carpet"
	var rx: float = 46.0
	var ry: float = 26.0
	var col_primary: Color = Color("#2B3E78")
	var col_secondary: Color = Color("#41579A")
	var col_border: Color = Color("#E5B94C")
	var col_accent: Color = Color("#FFF0A6")

	func _draw() -> void:
		var irx := int(roundf(rx))
		var iry := int(roundf(ry))
		var ol := Color("#2B1810")
		var sh := Color(0.10, 0.05, 0.02, 0.26)
		match rug_style:
			"royal_carpet":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 3.0, w - 2.0, h - 1.0), sh)
				draw_rect(Rect2(-rx + 1.0, -ry, w - 2.0, h), ol)
				draw_rect(Rect2(-rx, -ry + 1.0, w, h - 2.0), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_border)
				draw_rect(Rect2(-rx + 4.0, -ry + 4.0, w - 8.0, h - 8.0), col_primary)
				draw_rect(Rect2(-rx + 8.0, -ry + 7.0, w - 16.0, h - 14.0), col_secondary)
				# Gold corner diamond accents & side fringe tassels
				for dx in [-rx + 6.0, rx - 8.0]:
					for dy in [-ry + 6.0, ry - 8.0]:
						draw_rect(Rect2(dx, dy, 2.0, 2.0), col_accent)
				for fy in range(-iry + 4, iry - 2, 4):
					draw_rect(Rect2(-rx - 2.0, float(fy), 2.0, 2.0), col_accent)
					draw_rect(Rect2(rx, float(fy), 2.0, 2.0), col_accent)
				draw_rect(Rect2(-4.0, -4.0, 8.0, 8.0), col_border)
				draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), col_accent)
			"patchwork_quilt":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx + 1.0, -ry, w - 2.0, h), ol)
				draw_rect(Rect2(-rx, -ry + 1.0, w, h - 2.0), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_border)
				var cols := [col_primary, col_secondary, col_accent, col_primary.lightened(0.18)]
				var pw := floorf((w - 6.0) / 3.0)
				var ph := floorf((h - 6.0) / 2.0)
				for row in range(2):
					for col_i in range(3):
						var sx := -rx + 3.0 + float(col_i) * pw
						var sy := -ry + 3.0 + float(row) * ph
						draw_rect(Rect2(sx, sy, pw - 1.0, ph - 1.0), cols[(row * 2 + col_i) % cols.size()])
				# Stitched dashed seams
				for sx_i in range(-irx + 6, irx - 4, 4):
					draw_rect(Rect2(float(sx_i), 0.0, 2.0, 1.0), col_border)
			"gingham_mat":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx, -ry, w, h), ol)
				draw_rect(Rect2(-rx + 1.0, -ry + 1.0, w - 2.0, h - 2.0), col_border)
				for gy in range(-iry + 3, iry - 3, 5):
					for gx in range(-irx + 3, irx - 3, 5):
						var chk := ((int(gx / 5) + int(gy / 5)) % 2) == 0
						var cell_col := col_primary if chk else col_secondary
						draw_rect(Rect2(float(gx), float(gy), minf(5.0, rx - 3.0 - float(gx)), minf(5.0, ry - 3.0 - float(gy))), cell_col)
				for fy in range(-iry + 3, iry - 1, 4):
					draw_rect(Rect2(-rx - 3.0, float(fy), 3.0, 2.0), col_accent)
					draw_rect(Rect2(rx, float(fy), 3.0, 2.0), col_accent)
			"post_runner":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx, -ry, w, h), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_primary)
				draw_rect(Rect2(-rx + 5.0, -ry + 5.0, w - 10.0, h - 10.0), col_secondary)
				draw_rect(Rect2(-rx + 7.0, -ry + 7.0, w - 14.0, h - 14.0), col_primary.darkened(0.08))
				for dx in [-rx + 4.0, rx - 6.0]:
					for dy in [-ry + 4.0, ry - 6.0]:
						draw_rect(Rect2(dx, dy, 2.0, 2.0), col_border)
				draw_rect(Rect2(-5.0, -3.0, 10.0, 6.0), col_border)
				draw_rect(Rect2(-3.0, -1.0, 6.0, 2.0), col_accent)
			_:
				# Oval woven / braided / botanical / autumn / moss rugs
				for dy in range(-iry, iry + 1):
					var norm_y := float(dy) / maxf(1.0, ry)
					var hw := floorf(rx * sqrt(maxf(0.0, 1.0 - norm_y * norm_y)))
					if hw < 1.0:
						continue
					var fy := float(dy)
					draw_rect(Rect2(-hw + 2.0, fy + 2.0, hw * 2.0, 1.0), sh)
					draw_rect(Rect2(-hw, fy, hw * 2.0, 1.0), ol if (absi(dy) >= iry - 1) else col_border)
					if absf(fy) <= ry - 2.0 and hw > 3.0:
						draw_rect(Rect2(-hw + 2.0, fy, (hw - 2.0) * 2.0, 1.0), col_primary)
					if absf(fy) <= ry - 6.0 and hw > 9.0:
						draw_rect(Rect2(-hw + 8.0, fy, (hw - 8.0) * 2.0, 1.0), col_secondary)
				if rug_style == "moss_rug":
					for i in range(10):
						var ang := float(i) * TAU / 10.0
						var mx := roundf(cos(ang) * (rx - 4.0))
						var my := roundf(sin(ang) * (ry - 3.0))
						draw_rect(Rect2(mx - 2.0, my - 1.0, 4.0, 3.0), col_accent if i % 2 == 0 else col_secondary)
				elif rug_style == "botanical_rug" or rug_style == "autumn_rug":
					for i in range(8):
						var ang := float(i) * TAU / 8.0 + 0.35
						var px := roundf(cos(ang) * (rx * 0.68))
						var py := roundf(sin(ang) * (ry * 0.65))
						draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), col_accent)
						draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), col_border)


class InteriorPropInteractable extends Node2D:
	var prompt_key: String = "PROMPT_TEA"
	var prompt_text: String = ""
	var action: String = "drink_tea"
	var diary_id: String = "nest_diary_royal"
	var target_floor: int = 1
	var spawn_pos: Vector2 = Vector2(160.0, 152.0)
	var radius: float = 22.0
	var owner_scene: NestInteriorScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = radius
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		if action == "play_music_box" or action == "furn_music_box":
			return "[E] Шкатулка песен (играет «%s»)" % str(AudioSystem.get_music_box_track_info().get("title", "Тинь-нянь")) if AudioSystem.is_music_box_playing() else "[E] Открыть шкатулку песен («Тинь-нянь»)"
		if action == "drink_tea":
			if not FluffSystem.is_feature_unlocked("recipes"):
				return "[E] Очаг и печка (готовка откроется со временем)"
			if FluffSystem.is_swamp_coffee_quest_active() and FluffSystem.get_item_count("mint_coffee") < 1:
				return "[E] Печка Гнездюха · Сварить «Кофе с мятой»"
		if (action == "bake_bakery_oven" or action == "knead_dough" or action == "sip_pumpkin_tea" or action == "inspect_herb_rack" or action == "brew_herbal_balm") and not FluffSystem.is_feature_unlocked("culinary"):
			return "[E] Печка для готовки (ещё не время — откроется со временем)"
		if action == "rock_nursery_cradle" and not FluffSystem.is_feature_unlocked("nursery"):
			return "[E] Колыбелька в садике (ещё не время — откроется со временем)"
		if not prompt_text.is_empty():
			return prompt_text
		return DataRegistry.loc(prompt_key)

	func interact(_p: Node) -> void:
		if owner_scene != null:
			owner_scene._perform_prop_action(action, diary_id, target_floor, spawn_pos, global_position + Vector2(0.0, -18.0), global_position)


class MusicBoxNotesFx extends Node2D:
	var _t: float = 0.0

	func _ready() -> void:
		z_index = 12
		var p := CPUParticles2D.new()
		p.position = Vector2(0.0, -4.0)
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(7.0, 2.0)
		p.amount = 5
		p.lifetime = 1.6
		p.gravity = Vector2(0.0, -10.0)
		p.initial_velocity_min = 1.5
		p.initial_velocity_max = 4.5
		p.scale_amount_min = 0.85
		p.scale_amount_max = 1.35
		p.color = Color(1.0, 0.90, 0.48, 0.88)
		SparkleFx.style(p, "glint")
		add_child(p)

	func _process(delta: float) -> void:
		if not AudioSystem.is_music_box_playing():
			queue_free()
			return
		_t += delta
		queue_redraw()

	func _draw_pixel_note(pos: Vector2, double_note: bool, col: Color, alpha: float) -> void:
		var c := Color(col.r, col.g, col.b, alpha)
		var out_c := Color(0.24, 0.14, 0.05, alpha * 0.78)
		var x := floorf(pos.x)
		var y := floorf(pos.y)
		# Soft warm glow halo behind note
		draw_circle(Vector2(x + (2.0 if double_note else 0.0), y - 2.0), 3.6, Color(1.0, 0.92, 0.56, alpha * 0.20))
		# First note head + stem
		draw_rect(Rect2(x - 1.0, y - 1.0, 4.0, 3.0), out_c)
		draw_rect(Rect2(x, y, 2.0, 2.0), c)
		draw_rect(Rect2(x + 1.0, y - 5.0, 1.0, 6.0), c)
		if double_note:
			draw_rect(Rect2(x + 3.0, y, 4.0, 3.0), out_c)
			draw_rect(Rect2(x + 4.0, y + 1.0, 2.0, 2.0), c)
			draw_rect(Rect2(x + 5.0, y - 4.0, 1.0, 6.0), c)
			draw_rect(Rect2(x + 1.0, y - 5.0, 5.0, 1.0), c)
		else:
			draw_rect(Rect2(x + 2.0, y - 5.0, 2.0, 1.0), c)
			draw_rect(Rect2(x + 3.0, y - 4.0, 1.0, 2.0), c)

	func _draw() -> void:
		var palettes: Array[Color] = [
			Color(1.0, 0.88, 0.42, 1.0),
			Color(1.0, 0.78, 0.92, 1.0),
			Color(0.76, 0.94, 1.0, 1.0),
		]
		for i in range(3):
			var ph := fmod(_t * 0.58 + float(i) * 0.333, 1.0)
			var rise := ph * 22.0
			var sway := sin(_t * 2.4 + float(i) * 2.1) * 6.0 + float(i - 1) * 4.0
			var alpha := sin(ph * PI) * 0.95
			if alpha <= 0.04:
				continue
			_draw_pixel_note(Vector2(sway, -rise), (i % 2 == 1), palettes[i], alpha)


class NestExitInteractable extends Node2D:
	var _area: Area2D

	func _ready() -> void:
		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		_area.add_child(col)
		add_child(_area)

	func set_active(enabled: bool) -> void:
		visible = enabled
		if _area != null:
			_area.set_deferred("monitorable", enabled)
			_area.set_deferred("monitoring", false)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_EXIT_NEST")

	func interact(_p: Node) -> void:
		if visible:
			EventBus.nest_exit_requested.emit()


class GuestTeaBurstFx extends Node2D:
	var _t: float = 0.0
	const DURATION := 2.1

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		draw_rect(Rect2(cx - 2.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx + 1.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), col)
		draw_rect(Rect2(cx - 1.0, cy + 1.0, 3.0, 1.0), col)
		draw_rect(Rect2(cx, cy + 2.0, 1.0, 1.0), col)

	func _draw() -> void:
		var p: float = clampf(_t / DURATION, 0.0, 1.0)
		# Warm pink floating hearts
		for i in range(5):
			var fi: float = float(i)
			var lp: float = clampf((_t - fi * 0.14) / 1.35, 0.0, 1.0)
			if lp <= 0.0 or lp >= 1.0:
				continue
			var ha: float = sin(lp * PI) * 0.96
			var hx: float = -12.0 + fi * 6.0 + sin(_t * 3.4 + fi * 1.4) * 3.0
			var hy: float = -14.0 - lp * 24.0
			_draw_pixel_heart(Vector2(hx, hy), Color(1.0, 0.46, 0.68, ha))

		# Golden rising tea steam sparkles
		for j in range(7):
			var fj: float = float(j)
			var sp: float = clampf((_t - fj * 0.10) / 1.50, 0.0, 1.0)
			if sp <= 0.0 or sp >= 1.0:
				continue
			var sa: float = sin(sp * PI) * 0.94 * (1.0 - p * 0.2)
			var sx: float = floorf(-15.0 + fj * 5.0 + cos(_t * 4.2 + fj) * 2.5)
			var sy: float = floorf(-10.0 - sp * 28.0)
			var col := Color(1.0, 0.92, 0.50, sa) if (j % 2 == 0) else Color(1.0, 0.98, 0.84, sa)
			draw_rect(Rect2(sx, sy - 1.0, 1.0, 3.0), col)
			draw_rect(Rect2(sx - 1.0, sy, 3.0, 1.0), col)


class TreatNibbleBurstFx extends Node2D:
	var crumb_color: Color = Color("#F4C464")
	var radiant_gold: bool = false
	var _t: float = 0.0
	const DURATION := 1.45

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		draw_rect(Rect2(cx - 2.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx + 1.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), col)
		draw_rect(Rect2(cx - 1.0, cy + 1.0, 3.0, 1.0), col)
		draw_rect(Rect2(cx, cy + 2.0, 1.0, 1.0), col)

	func _draw() -> void:
		var p: float = clampf(_t / DURATION, 0.0, 1.0)
		# Floating happy pixel hearts
		for i in range(3):
			var fi: float = float(i)
			var lp: float = clampf((_t - fi * 0.12) / 1.05, 0.0, 1.0)
			if lp <= 0.0 or lp >= 1.0:
				continue
			var ha: float = sin(lp * PI) * 0.95
			var hx: float = -7.0 + fi * 7.0 + sin(_t * 4.0 + fi * 1.7) * 2.2
			var hy: float = -6.0 - lp * 20.0
			var hcol := Color(1.0, 0.44, 0.66, ha) if (i != 1 or not radiant_gold) else Color(1.0, 0.84, 0.30, ha)
			_draw_pixel_heart(Vector2(hx, hy), hcol)

		# Playful tumbling pastry/cake crumbs
		for c in range(7):
			var fc: float = float(c)
			var cp: float = clampf(_t / 0.72, 0.0, 1.0)
			if cp >= 1.0:
				continue
			var ang: float = -2.6 + fc * 0.34
			var spd: float = 11.0 + fmod(fc * 5.7, 9.0)
			var cx: float = floorf(cos(ang) * spd * cp)
			var cy: float = floorf(sin(ang) * spd * cp + 22.0 * cp * cp)
			var ca: float = (1.0 - cp) * 0.96
			var ccol: Color = crumb_color if (c % 2 == 0) else crumb_color.lightened(0.28)
			ccol.a = ca
			draw_rect(Rect2(cx, cy, 2.0 if c % 3 == 0 else 1.0, 1.0), ccol)

		# Golden star sparkles
		var sparkle_n: int = 6 if radiant_gold else 4
		for s in range(sparkle_n):
			var fs: float = float(s)
			var sp: float = clampf((_t - fs * 0.09) / 1.10, 0.0, 1.0)
			if sp <= 0.0 or sp >= 1.0:
				continue
			var sa: float = sin(sp * PI) * (1.0 - p * 0.25)
			var sx: float = floorf(-11.0 + fs * (22.0 / maxf(1.0, float(sparkle_n - 1))) + cos(_t * 3.8 + fs) * 2.0)
			var sy: float = floorf(-4.0 - sp * 22.0)
			var scol := Color(1.0, 0.92, 0.44, sa) if (s % 2 == 0) else Color(1.0, 0.98, 0.86, sa)
			draw_rect(Rect2(sx, sy - 1.0, 1.0, 3.0), scol)
			draw_rect(Rect2(sx - 1.0, sy, 3.0, 1.0), scol)


class GuestTreatHeartFx extends Node2D:
	var _t: float = 0.0
	const DURATION := 1.65

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		draw_rect(Rect2(cx - 2.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx + 1.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), col)
		draw_rect(Rect2(cx - 1.0, cy + 1.0, 3.0, 1.0), col)
		draw_rect(Rect2(cx, cy + 2.0, 1.0, 1.0), col)

	func _draw() -> void:
		for i in range(3):
			var fi: float = float(i)
			var lp: float = clampf((_t - fi * 0.22) / 1.15, 0.0, 1.0)
			if lp <= 0.0 or lp >= 1.0:
				continue
			var ha: float = sin(lp * PI) * 0.95
			var hx: float = -6.0 + fi * 6.0 + sin(_t * 3.2 + fi * 1.5) * 2.4
			var hy: float = -4.0 - lp * 18.0
			var col := Color(1.0, 0.46, 0.68, ha) if (i != 2) else Color(1.0, 0.86, 0.42, ha)
			_draw_pixel_heart(Vector2(hx, hy), col)


class NestWeatherWindow extends Node2D:
	var window_seed: int = 0
	var is_right_window: bool = false
	var _t: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	static func is_golden_hour(h: float) -> bool:
		return (h >= 16.0 and h <= 20.0) or (h >= 28.0 and h < 33.0)

	static func is_twilight_aurora_hour(h: float) -> bool:
		return h >= 38.0 and h <= 42.0

	static func get_window_light_tint() -> Vector4:
		var h: float = TimeSystem.hour_48
		var is_n: bool = TimeSystem.is_night()
		var w_id: String = TimeSystem.weather_id
		if is_n:
			if w_id == "starfall" or TimeSystem.season_id == "winter" or is_twilight_aurora_hour(h):
				return Vector4(0.56, 0.84, 1.0, 1.0)
			return Vector4(0.56, 0.70, 1.0, 1.0)
		if is_golden_hour(h):
			return Vector4(1.0, 0.76, 0.42, 1.0)
		if w_id == "mushroom_rain" or w_id == "mist":
			return Vector4(0.76, 0.88, 0.98, 1.0)
		if h < 11.0:
			return Vector4(1.0, 0.90, 0.82, 1.0)
		return Vector4(1.0, 0.96, 0.82, 1.0)

	func _arch_half_w(row_y: float) -> float:
		# Matches the 24x24 arched glass opening (-12..+12 x, -12..+12 y) of nest_interior_base.png
		if row_y < -11.0 or row_y > 11.0:
			return 0.0
		if row_y >= -2.0:
			return 11.0
		var dy: float = (-2.0 - row_y) / 9.5
		if dy >= 1.0:
			return 0.0
		return floorf(11.0 * sqrt(maxf(0.0, 1.0 - dy * dy)))

	func _inside_pane(px: float, py: float, pad: float = 0.5) -> bool:
		var hw: float = _arch_half_w(py) - pad
		return hw > 0.5 and absf(px) <= hw and py >= -11.0 and py <= 10.5

	func _draw() -> void:
		var h: float = TimeSystem.hour_48
		var season: String = TimeSystem.season_id
		var weather: String = TimeSystem.weather_id
		var is_n: bool = TimeSystem.is_night()
		var golden: bool = (not is_n) and is_golden_hour(h)
		var twilight_gold: bool = is_n and is_twilight_aurora_hour(h)
		var morning: bool = (not is_n) and (h >= 6.0 and h < 11.0)
		var rainy: bool = (weather == "mushroom_rain")
		var misty: bool = (weather == "mist")
		var starfall: bool = is_n and (weather == "starfall")
		var seed_f: float = float(window_seed) * 1.73

		# 1. Soft tinted window light beam projecting onto the floorboards below
		var beam_col: Color = Color(1.0, 0.95, 0.74, 0.20)
		if is_n:
			if starfall or season == "winter" or twilight_gold:
				beam_col = Color(0.52, 0.84, 0.98, 0.19)
			else:
				beam_col = Color(0.54, 0.68, 1.0, 0.17)
		elif golden:
			beam_col = Color(1.0, 0.74, 0.34, 0.25)
		elif rainy or misty:
			beam_col = Color(0.72, 0.84, 0.96, 0.13)
		elif morning:
			beam_col = Color(1.0, 0.88, 0.74, 0.21)
		var beam_pulse: float = 0.92 + 0.08 * sin(_t * 1.3 + seed_f)
		var top_col := Color(beam_col.r, beam_col.g, beam_col.b, beam_col.a * beam_pulse)
		var mid_col := Color(beam_col.r, beam_col.g, beam_col.b, beam_col.a * 0.45 * beam_pulse)
		var zero_col := Color(beam_col.r, beam_col.g, beam_col.b, 0.0)
		var slant: float = -4.5 if is_right_window else 4.5
		draw_polygon(
			PackedVector2Array([
				Vector2(-10.0, 12.0),
				Vector2(10.0, 12.0),
				Vector2(14.0 + slant * 0.65, 29.0),
				Vector2(-14.0 + slant * 0.65, 29.0),
			]),
			PackedColorArray([top_col, top_col, mid_col, mid_col])
		)
		draw_polygon(
			PackedVector2Array([
				Vector2(-14.0 + slant * 0.65, 29.0),
				Vector2(14.0 + slant * 0.65, 29.0),
				Vector2(18.0 + slant, 45.0),
				Vector2(-18.0 + slant, 45.0),
			]),
			PackedColorArray([mid_col, mid_col, zero_col, zero_col])
		)
		# Floating sunlit dust motes / moonbeam motes inside the beam
		for mi in range(3):
			var fm: float = float(mi)
			var mp: float = fmod(_t * 0.18 + fm * 0.33 + seed_f * 0.1, 1.0)
			var mx: float = floorf(lerpf(-7.0, 7.0, fmod(fm * 0.37 + 0.2, 1.0)) + slant * mp + sin(_t * 1.4 + fm * 2.1) * 2.0)
			var my: float = floorf(16.0 + mp * 24.0)
			var ma: float = sin(mp * PI) * 0.42
			draw_rect(Rect2(mx, my, 1.0, 1.0), Color(beam_col.r, beam_col.g, beam_col.b, ma))

		# 2. Sky gradient clipped row-by-row inside the arched windowpane
		var sky_top: Color
		var sky_mid: Color
		var sky_bot: Color
		if is_n:
			sky_top = Color("#101738")
			sky_mid = Color("#1B2A5C")
			sky_bot = Color("#3F3A68") if twilight_gold else Color("#283C74")
		elif golden:
			sky_top = Color("#C95C42")
			sky_mid = Color("#F29A49")
			sky_bot = Color("#FFE394")
		elif morning:
			sky_top = Color("#58A6E6")
			sky_mid = Color("#9BD6F8")
			sky_bot = Color("#FFE0C4")
		else:
			sky_top = Color("#3F98E6")
			sky_mid = Color("#7ACAF8")
			sky_bot = Color("#CBEFFF")

		if rainy:
			sky_top = sky_top.lerp(Color("#4E637C"), 0.45)
			sky_mid = sky_mid.lerp(Color("#6A8098"), 0.45)
			sky_bot = sky_bot.lerp(Color("#8FA4B8"), 0.40)
		elif misty:
			sky_top = sky_top.lerp(Color("#8EA5B8"), 0.32)
			sky_mid = sky_mid.lerp(Color("#B6C8D6"), 0.35)
			sky_bot = sky_bot.lerp(Color("#D8E4EC"), 0.40)

		for ry_i in range(-11, 12):
			var fy: float = float(ry_i)
			var hw: float = _arch_half_w(fy)
			if hw <= 0.0:
				continue
			var frac: float = clampf((fy + 11.0) / 22.0, 0.0, 1.0)
			var col: Color = sky_top.lerp(sky_mid, frac * 2.0) if frac < 0.5 else sky_mid.lerp(sky_bot, (frac - 0.5) * 2.0)
			draw_rect(Rect2(-hw, fy, hw * 2.0, 1.0), col)

		# 3. Celestial details: aurora / stars / crescent moon OR sun & drifting pixel clouds
		if is_n:
			# Shimmering northern aurora curtain at night (extra bright in winter, starfall, or 38-42h)
			var show_aurora: bool = (season == "winter" or starfall or twilight_gold or is_right_window)
			if show_aurora:
				var aur_str: float = 0.58 if (season == "winter" or starfall or twilight_gold) else 0.32
				for ax_i in range(-9, 10):
					var fax: float = float(ax_i)
					var wave: float = sin(fax * 0.38 + _t * 1.45 + seed_f) * 2.2
					var ay: float = floorf(-5.0 + wave)
					if _inside_pane(fax, ay, 1.0):
						var a_col := Color(0.32, 0.96, 0.78, aur_str * (0.65 + 0.35 * sin(_t * 2.1 + fax * 0.5)))
						draw_rect(Rect2(fax, ay, 1.0, 2.0), a_col)
					if _inside_pane(fax, ay + 2.0, 1.0):
						var v_col := Color(0.68, 0.52, 0.98, aur_str * 0.65)
						draw_rect(Rect2(fax, ay + 2.0, 1.0, 1.0), v_col)
			if twilight_gold:
				for gy_i in range(6, 11):
					var fg: float = float(gy_i)
					var ghw: float = _arch_half_w(fg) - 0.5
					if ghw > 1.0:
						var ga: float = lerpf(0.18, 0.42, (fg - 6.0) / 4.0)
						draw_rect(Rect2(-ghw, fg, ghw * 2.0, 1.0), Color(1.0, 0.72, 0.36, ga))
			# Twinkling stars
			var star_coords: Array[Vector2] = [
				Vector2(-6.0, -7.0), Vector2(3.0, -8.0), Vector2(-2.0, -4.0),
				Vector2(7.0, -3.0), Vector2(-7.0, 1.0), Vector2(2.0, 2.0), Vector2(-3.0, 4.0),
			]
			for si in range(star_coords.size()):
				var sp: Vector2 = star_coords[si]
				if is_right_window:
					sp.x = -sp.x
				if _inside_pane(sp.x, sp.y, 1.0):
					var tw: float = 0.42 + 0.58 * (0.5 + 0.5 * sin(_t * 3.1 + float(si) * 1.9 + seed_f))
					var scol := Color(1.0, 0.97, 0.80, tw) if (si % 2 == 0) else Color(0.80, 0.94, 1.0, tw)
					draw_rect(Rect2(floorf(sp.x), floorf(sp.y), 1.0, 1.0), scol)
			# Crisp golden-cream crescent moon
			var mx_c: float = -4.0 if is_right_window else 4.0
			var my_c: float = -5.0
			var moon_col := Color("#FFF3B8")
			draw_rect(Rect2(mx_c, my_c - 2.0, 2.0, 1.0), moon_col)
			draw_rect(Rect2(mx_c - 1.0, my_c - 1.0, 2.0, 3.0), moon_col)
			draw_rect(Rect2(mx_c, my_c + 2.0, 2.0, 1.0), moon_col)
			draw_rect(Rect2(mx_c + 1.0, my_c - 1.0, 1.0, 1.0), sky_top.lerp(sky_mid, 0.4))
			draw_rect(Rect2(mx_c + 1.0, my_c, 1.0, 2.0), sky_top.lerp(sky_mid, 0.5))
		else:
			# Sun / golden sunset orb
			var sun_x: float = -4.0 if is_right_window else 4.0
			var sun_y: float = 4.0 if golden else (-5.0 if not morning else 1.0)
			if not rainy and _inside_pane(sun_x, sun_y, 2.0):
				var halo_col := Color(1.0, 0.84, 0.42, 0.42) if golden else Color(1.0, 0.97, 0.72, 0.34)
				draw_rect(Rect2(sun_x - 2.0, sun_y - 2.0, 5.0, 5.0), halo_col)
				draw_rect(Rect2(sun_x - 1.0, sun_y - 1.0, 3.0, 3.0), Color("#FFF7C2") if not golden else Color("#FFD76A"))
			# Drifting multi-pixel fluffy clouds
			var cloud_col: Color = Color(1.0, 0.99, 0.97, 0.92)
			if golden:
				cloud_col = Color(1.0, 0.88, 0.70, 0.88)
			elif rainy or misty:
				cloud_col = Color(0.84, 0.89, 0.94, 0.78)
			for ci in range(2):
				var fci: float = float(ci)
				var cx: float = fmod(_t * (1.25 + fci * 0.45) + fci * 13.0 + seed_f * 3.0, 26.0) - 13.0
				var cy: float = -4.0 + fci * 5.0
				for dx_i in range(-3, 4):
					var px: float = floorf(cx + float(dx_i))
					if _inside_pane(px, cy, 0.8):
						draw_rect(Rect2(px, cy, 1.0, 1.0), cloud_col)
					if absf(float(dx_i)) <= 2.0 and _inside_pane(px, cy - 1.0, 0.8):
						draw_rect(Rect2(px, cy - 1.0, 1.0, 1.0), cloud_col)

		# 4. Distant seasonal treeline silhouette at bottom of pane (y = 8..10)
		var tree_col: Color = Color("#4B8B46")
		var tree_hi: Color = Color("#6FB45A")
		if season == "winter":
			tree_col = Color("#A8CBE4")
			tree_hi = Color("#E8F6FF")
		elif season == "spring":
			tree_col = Color("#64A862")
			tree_hi = Color("#F5A6C8")
		elif season == "autumn":
			tree_col = Color("#B55628")
			tree_hi = Color("#E59D36")
		if is_n:
			tree_col = tree_col.darkened(0.55)
			tree_hi = tree_hi.darkened(0.45)
		elif golden:
			tree_col = tree_col.lerp(Color("#7C4424"), 0.35)
		for tx_i in range(-10, 11):
			var ftx: float = float(tx_i)
			var h_tree: int = 2 + int(absi((tx_i * 7 + window_seed * 3) % 3))
			for th in range(h_tree):
				var ty: float = 10.0 - float(th)
				if _inside_pane(ftx, ty, 0.5):
					draw_rect(Rect2(ftx, ty, 1.0, 1.0), tree_hi if th == h_tree - 1 else tree_col)

		# 5. Live animated seasonal & weather particles strictly inside the arched windowpane
		if rainy:
			for ri in range(8):
				var fri: float = float(ri)
				var rp: float = fmod(_t * 1.85 + fri * 0.137 + seed_f * 0.2, 1.0)
				var rx: float = floorf(-9.0 + fmod(fri * 4.7 + seed_f, 18.0) - rp * 3.0)
				var ry: float = floorf(-10.0 + rp * 20.0)
				if _inside_pane(rx, ry, 0.8) and _inside_pane(rx - 1.0, ry + 2.0, 0.8):
					draw_rect(Rect2(rx, ry, 1.0, 2.0), Color(0.76, 0.91, 1.0, 0.78))
		if starfall:
			for sti in range(2):
				var fsti: float = float(sti)
				var sp: float = fmod(_t * 0.85 + fsti * 0.52 + seed_f * 0.3, 1.0)
				if sp < 0.45:
					var lp: float = sp / 0.45
					var sx: float = floorf(7.0 - lp * 14.0 - fsti * 2.0)
					var sy: float = floorf(-8.0 + lp * 11.0 + fsti * 3.0)
					if _inside_pane(sx, sy, 1.0):
						draw_rect(Rect2(sx, sy, 2.0, 1.0), Color(1.0, 0.96, 0.62, sin(lp * PI) * 0.95))
						if _inside_pane(sx + 2.0, sy - 1.0, 1.0):
							draw_rect(Rect2(sx + 2.0, sy - 1.0, 1.0, 1.0), Color(1.0, 0.92, 0.52, sin(lp * PI) * 0.55))

		match season:
			"winter":
				for wi in range(9):
					var fw: float = float(wi)
					var wp: float = fmod(_t * (0.28 + fmod(fw * 0.11, 0.16)) + fw * 0.19 + seed_f * 0.2, 1.0)
					var wx: float = floorf(-9.0 + fmod(fw * 3.9 + seed_f, 18.0) + sin(_t * 2.1 + fw * 1.7) * 2.0)
					var wy: float = floorf(-10.0 + wp * 20.0)
					if _inside_pane(wx, wy, 0.8):
						var flk_col := Color(0.97, 0.99, 1.0, 0.92) if (wi % 2 == 0) else Color(0.80, 0.92, 1.0, 0.82)
						draw_rect(Rect2(wx, wy, 1.0, 1.0), flk_col)
			"spring":
				for pi in range(7):
					var fp: float = float(pi)
					var pp: float = fmod(_t * 0.32 + fp * 0.23 + seed_f * 0.15, 1.0)
					var px: float = floorf(-9.0 + fmod(fp * 4.3 + pp * 9.0 + seed_f, 18.0) + sin(_t * 2.6 + fp) * 1.5)
					var py: float = floorf(-9.0 + pp * 19.0)
					if _inside_pane(px, py, 0.8):
						var pcol := Color("#FFAED2") if (pi % 2 == 0) else Color("#FFE0EE")
						draw_rect(Rect2(px, py, 1.0, 1.0), pcol)
						if pi % 3 == 0 and _inside_pane(px + 1.0, py, 0.8):
							draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), Color("#FFC8E2"))
			"autumn":
				var leaf_cols: Array[Color] = [Color("#E87A2E"), Color("#D94828"), Color("#F2BC42")]
				for ai in range(7):
					var fa: float = float(ai)
					var ap: float = fmod(_t * 0.34 + fa * 0.21 + seed_f * 0.2, 1.0)
					var ax: float = floorf(-9.0 + fmod(fa * 4.9 + ap * 7.0 + seed_f, 18.0) + cos(_t * 2.4 + fa) * 1.8)
					var ay: float = floorf(-9.0 + ap * 19.0)
					if _inside_pane(ax, ay, 0.8):
						draw_rect(Rect2(ax, ay, 1.0, 1.0), leaf_cols[ai % leaf_cols.size()])
						if _inside_pane(ax + 1.0, ay + 1.0, 0.8) and ai % 2 == 0:
							draw_rect(Rect2(ax + 1.0, ay + 1.0, 1.0, 1.0), leaf_cols[(ai + 1) % leaf_cols.size()])
			_:
				# Summer: golden floating pollen by day, glowing warm fireflies by golden hour & night
				for sui in range(7):
					var fs: float = float(sui)
					var sp: float = fmod(_t * 0.22 + fs * 0.17 + seed_f * 0.25, 1.0)
					var sx: float = floorf(-8.0 + fmod(fs * 4.1 + seed_f, 16.0) + sin(_t * 1.8 + fs * 2.3) * 2.4)
					var sy: float = floorf(-6.0 + fmod(fs * 3.7, 14.0) + cos(_t * 1.5 + fs * 1.9) * 2.0)
					if _inside_pane(sx, sy, 0.8):
						var pulse: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 3.8 + fs * 2.1 + sp * TAU))
						var fcol := Color(0.95, 1.0, 0.48, pulse) if (is_n or golden) else Color(1.0, 0.95, 0.66, pulse * 0.78)
						draw_rect(Rect2(sx, sy, 1.0, 1.0), fcol)

		if misty:
			for msi in range(3):
				var fms: float = float(msi)
				var my: float = 4.0 + fms * 2.0
				var mhw: float = _arch_half_w(my) - 1.0
				if mhw > 2.0:
					var ma: float = 0.18 + 0.08 * sin(_t * 1.2 + fms * 1.4)
					draw_rect(Rect2(-mhw, my, mhw * 2.0, 1.0), Color(0.90, 0.95, 0.98, ma))

		# 6. Delicate wooden window mullions inside the glass
		var mul_dk := Color("#5C3216")
		var mul_lt := Color("#9A602E")
		draw_rect(Rect2(-1.0, -10.0, 1.0, 21.0), mul_dk)
		draw_rect(Rect2(0.0, -10.0, 1.0, 21.0), mul_lt)
		draw_rect(Rect2(-10.0, 1.0, 20.0, 1.0), mul_dk)
		draw_rect(Rect2(-10.0, 2.0, 20.0, 1.0), mul_lt)

		# 7. Cozy scalloped cream lace curtain valance & tied-back drapery inside the arch
		var lace_hi := Color("#FFF8E8")
		var lace_md := Color("#EAD6B2")
		var lace_sh := Color("#B8986E")
		if is_n:
			lace_hi = lace_hi.lerp(Color("#D4D8EE"), 0.26)
			lace_md = lace_md.lerp(Color("#9DA4C4"), 0.28)
			lace_sh = lace_sh.lerp(Color("#6E7494"), 0.30)
		for lrow in range(-10, -4):
			var flr: float = float(lrow)
			var lhw: float = _arch_half_w(flr)
			if lhw <= 1.0:
				continue
			if lrow <= -8:
				draw_rect(Rect2(-lhw, flr, lhw * 2.0, 1.0), lace_hi if lrow == -10 else lace_md)
			else:
				# Scalloped valance & gentle curved side curtain folds
				var side_w: float = maxf(2.0, lhw - 5.0)
				draw_rect(Rect2(-lhw, flr, side_w, 1.0), lace_hi if (lrow % 2 == 0) else lace_md)
				draw_rect(Rect2(lhw - side_w, flr, side_w, 1.0), lace_hi if (lrow % 2 == 0) else lace_md)
				if lrow == -7:
					for sx_i in range(-int(lhw) + 2, int(lhw) - 1, 3):
						draw_rect(Rect2(float(sx_i), flr, 2.0, 1.0), lace_sh)
		# Tied-back side drapery fringes down left & right edges
		for srow in range(-4, 9):
			var fsr: float = float(srow)
			var cur_w: float = 3.0 if srow < 2 else (2.0 if srow < 5 else 3.0)
			var shw: float = _arch_half_w(fsr)
			if shw >= cur_w + 1.0:
				draw_rect(Rect2(-shw, fsr, cur_w, 1.0), lace_hi if (srow % 2 == 0) else lace_md)
				draw_rect(Rect2(-shw + cur_w - 1.0, fsr, 1.0, 1.0), lace_sh)
				draw_rect(Rect2(shw - cur_w, fsr, cur_w, 1.0), lace_hi if (srow % 2 == 0) else lace_md)
				draw_rect(Rect2(shw - cur_w, fsr, 1.0, 1.0), lace_sh)
		# Tiny ribbon tie-backs at y = 3
		draw_rect(Rect2(-11.0, 3.0, 3.0, 1.0), Color("#D67C46"))
		draw_rect(Rect2(8.0, 3.0, 3.0, 1.0), Color("#D67C46"))

		# 8. Rich 16-bit carved oak arched window frame + sill shelf
		var ol := Color("#341B0E")
		var oak_dk := Color("#6E3D1A")
		var oak_md := Color("#9A5B2A")
		var oak_lt := Color("#C98948")
		for fy_i in range(-13, 12):
			var fy: float = float(fy_i)
			var in_hw: float = _arch_half_w(fy)
			var out_hw: float = 14.0 if fy >= -2.0 else floorf(14.0 * sqrt(maxf(0.0, 1.0 - pow((-2.0 - fy) / 12.2, 2.0))))
			if out_hw <= 0.0:
				continue
			if in_hw <= 0.0:
				# Solid top arch wood crown
				draw_rect(Rect2(-out_hw, fy, out_hw * 2.0, 1.0), ol if fy_i <= -13 else (oak_lt if fy_i == -12 else oak_md))
			else:
				var rim_w: float = maxf(2.0, out_hw - in_hw)
				draw_rect(Rect2(-out_hw, fy, 1.0, 1.0), ol)
				draw_rect(Rect2(-out_hw + 1.0, fy, maxf(1.0, rim_w - 1.0), 1.0), oak_lt if fy < -4.0 else oak_md)
				draw_rect(Rect2(-in_hw - 1.0, fy, 1.0, 1.0), oak_dk)
				draw_rect(Rect2(in_hw, fy, 1.0, 1.0), oak_dk)
				draw_rect(Rect2(in_hw + 1.0, fy, maxf(1.0, rim_w - 1.0), 1.0), oak_md if fy >= -4.0 else oak_lt)
				draw_rect(Rect2(out_hw - 1.0, fy, 1.0, 1.0), ol)
		# Carved wooden window sill shelf at bottom
		draw_rect(Rect2(-15.0, 11.0, 30.0, 4.0), ol)
		draw_rect(Rect2(-14.0, 11.0, 28.0, 1.0), oak_lt)
		draw_rect(Rect2(-14.0, 12.0, 28.0, 1.0), oak_md)
		draw_rect(Rect2(-14.0, 13.0, 28.0, 1.0), oak_dk)


class NestLiveHearthFx extends Node2D:
	var is_bakery_oven: bool = false
	var _t: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func get_flicker() -> float:
		return 0.55 * sin(_t * 7.2) + 0.30 * sin(_t * 13.7 + 0.8) + 0.15 * cos(_t * 19.3)

	func _draw() -> void:
		var flk: float = get_flicker()
		var pulse: float = clampf(0.5 + 0.5 * flk, 0.0, 1.0)
		var fire_cx: float = -0.5
		var fire_base_y: float = -5.0 if not is_bakery_oven else -7.0

		# 1. Subtle pulsing warm firelight halo over hearth opening & floorboards
		var halo_r: float = 15.0 + pulse * 3.5
		draw_circle(Vector2(fire_cx, fire_base_y - 4.0), halo_r, Color(1.0, 0.58, 0.18, 0.11 + pulse * 0.06))
		draw_circle(Vector2(fire_cx, fire_base_y - 3.0), halo_r * 0.58, Color(1.0, 0.76, 0.28, 0.16 + pulse * 0.07))

		# 2. Glowing coal & ember bed inside the stone firebox arch
		draw_rect(Rect2(-7.0, fire_base_y - 1.0, 13.0, 2.0), Color("#A82412"))
		draw_rect(Rect2(-6.0, fire_base_y - 1.0, 11.0, 1.0), Color("#F05E16"))
		for ci in range(4):
			var fci: float = float(ci)
			var cp: float = 0.5 + 0.5 * sin(_t * 6.5 + fci * 2.1)
			draw_rect(Rect2(-5.0 + fci * 3.0, fire_base_y - 1.0, 2.0, 1.0), Color(1.0, 0.84, 0.38, 0.55 + cp * 0.45))

		# 3. Animated multi-layered 16-bit pixel flames (deep amber -> bright gold -> warm cream core)
		var tongue_xs: Array[float] = [-5.0, -2.0, 1.0, 4.0]
		var tongue_base_hs: Array[float] = [5.0, 8.0, 7.0, 5.0]
		for ti in range(tongue_xs.size()):
			var fti: float = float(ti)
			var sway: float = roundf(sin(_t * (6.8 + fti * 1.3) + fti * 1.9) * 1.0)
			var h_wave: float = sin(_t * (9.4 + fti * 1.7) + fti * 2.4) * 1.6
			var flame_h: int = clampi(int(roundf(tongue_base_hs[ti] + h_wave)), 4, 10)
			var tx: float = tongue_xs[ti]
			for dy in range(flame_h):
				var frac: float = float(dy) / maxf(1.0, float(flame_h - 1))
				var px: float = floorf(tx + (sway if dy >= 3 else 0.0))
				var py: float = floorf(fire_base_y - 2.0 - float(dy))
				var w_out: float = 3.0 if frac < 0.45 else (2.0 if frac < 0.80 else 1.0)
				draw_rect(Rect2(px - floorf(w_out * 0.5), py, w_out, 1.0), Color("#E85316") if frac > 0.35 else Color("#FF741E"))
				if frac < 0.72:
					var w_mid: float = 2.0 if frac < 0.38 else 1.0
					draw_rect(Rect2(px - floorf(w_mid * 0.5), py, w_mid, 1.0), Color("#FFCC38"))
				if frac < 0.36 and (ti == 1 or ti == 2):
					draw_rect(Rect2(px, py, 1.0, 1.0), Color("#FFF8D2"))

		# 4. Tiny drifting glowing embers rising out of the hearth
		for ei in range(6):
			var fei: float = float(ei)
			var ep: float = fmod(_t * (0.48 + fmod(fei * 0.13, 0.26)) + fei * 0.19, 1.0)
			var ex: float = floorf(-5.0 + fmod(fei * 2.7, 10.0) + sin(_t * 3.2 + fei * 2.0) * 2.6)
			var ey: float = floorf(fire_base_y - 5.0 - ep * 21.0)
			var ea: float = sin(ep * PI) * 0.94
			var ecol: Color = Color(1.0, 0.92, 0.46, ea) if ep < 0.45 else Color(1.0, 0.46, 0.18, ea * 0.85)
			draw_rect(Rect2(ex, ey, 1.0, 1.0), ecol)

		# 5. Gently curling animated pixel kettle steam wisps (hearth kettle only)
		if not is_bakery_oven:
			for si in range(5):
				var fsi: float = float(si)
				var sp: float = fmod(_t * 0.42 + fsi * 0.20, 1.0)
				var sx: float = floorf(-4.0 + sin(sp * TAU * 1.2 + fsi * 1.4) * (1.2 + sp * 2.4))
				var sy: float = floorf(-34.0 - sp * 15.0)
				var sa: float = sin(sp * PI) * 0.62
				var sw: float = 2.0 if (sp > 0.25 and sp < 0.78) else 1.0
				draw_rect(Rect2(sx, sy, sw, 1.0), Color(1.0, 0.98, 0.92, sa))
				if sp > 0.32 and sp < 0.70:
					draw_rect(Rect2(sx + 1.0, sy - 1.0, 1.0, 1.0), Color(1.0, 0.98, 0.92, sa * 0.65))


class NestThemeGarlandNode extends Node2D:
	var theme_id: String = "classic_oak"
	var _t: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cord_col := Color("#784822")
		var leaf_a := Color("#D89B3C")
		var leaf_b := Color("#A86C28")
		var bulb_a := Color("#FFE684")
		var bulb_b := Color("#FFB652")
		match theme_id:
			"starlight_loft":
				cord_col = Color("#46508A")
				leaf_a = Color("#9CB4F8")
				leaf_b = Color("#7486D6")
				bulb_a = Color("#9CF4FF")
				bulb_b = Color("#D4B4FF")
			"botanical_bloom":
				cord_col = Color("#3A6E38")
				leaf_a = Color("#62B45A")
				leaf_b = Color("#88D474")
				bulb_a = Color("#FFB8D8")
				bulb_b = Color("#FFF094")
			"dragon_velvet":
				cord_col = Color("#C99A34")
				leaf_a = Color("#A82438")
				leaf_b = Color("#7E1828")
				bulb_a = Color("#FFD45C")
				bulb_b = Color("#FF7C56")

		# Two graceful garland swags curving along the upper timber rim on left & right of center wreath
		var swags: Array[Array] = [
			[Vector2(56.0, 46.0), Vector2(96.0, 26.0), Vector2(146.0, 20.0)],
			[Vector2(174.0, 20.0), Vector2(224.0, 26.0), Vector2(264.0, 46.0)],
		]
		var bulb_idx: int = 0
		for sw: Array in swags:
			var p0: Vector2 = sw[0] as Vector2
			var p1: Vector2 = sw[1] as Vector2
			var p2: Vector2 = sw[2] as Vector2
			var steps: int = 18
			for i in range(steps + 1):
				var u: float = float(i) / float(steps)
				var inv: float = 1.0 - u
				var pt: Vector2 = p0 * (inv * inv) + p1 * (2.0 * inv * u) + p2 * (u * u)
				# Subtle garland sag between anchor nails
				var sag: float = sin(u * PI) * 4.0
				var gx: float = floorf(pt.x)
				var gy: float = floorf(pt.y + sag)
				draw_rect(Rect2(gx, gy, 2.0, 1.0), cord_col)
				if i % 2 == 1 and i < steps:
					var lcol: Color = leaf_a if ((i / 2) % 2 == 0) else leaf_b
					if theme_id == "dragon_velvet":
						# Miniature crimson velvet pennant with gold fringe pip
						draw_rect(Rect2(gx - 1.0, gy + 1.0, 3.0, 2.0), lcol)
						draw_rect(Rect2(gx, gy + 3.0, 1.0, 1.0), Color("#F2C44C"))
					elif theme_id == "starlight_loft":
						# Delicate hanging silver star drop
						draw_rect(Rect2(gx, gy + 1.0, 1.0, 2.0), lcol)
						draw_rect(Rect2(gx - 1.0, gy + 2.0, 3.0, 1.0), lcol)
					else:
						# Cozy leaf / blossom sprig
						draw_rect(Rect2(gx - 1.0, gy + 1.0, 2.0, 2.0), lcol)
						draw_rect(Rect2(gx + 1.0, gy + 1.0, 1.0, 1.0), leaf_b)
				if i % 3 == 2 and i < steps:
					var tw: float = 0.58 + 0.42 * (0.5 + 0.5 * sin(_t * 2.9 + float(bulb_idx) * 1.35))
					var bcol: Color = bulb_a if (bulb_idx % 2 == 0) else bulb_b
					draw_rect(Rect2(gx - 1.0, gy + 1.0, 3.0, 3.0), Color(bcol.r, bcol.g, bcol.b, 0.24 * tw))
					draw_rect(Rect2(gx, gy + 2.0, 1.0, 1.0), Color(bcol.r, bcol.g, bcol.b, 0.72 + 0.28 * tw))
					bulb_idx += 1


class NestRugAccentBorder extends Node2D:
	var half_w: float = 45.0
	var half_h: float = 22.0
	var theme_id: String = "classic_oak"

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var ol := Color("#3B2010")
		var trim := Color("#E5B44A")
		var accent := Color("#FFF0A6")
		var fringe := Color("#D8A658")
		match theme_id:
			"starlight_loft":
				ol = Color("#20244C")
				trim = Color("#869BF2")
				accent = Color("#D6F4FF")
				fringe = Color("#A2B4F4")
			"botanical_bloom":
				ol = Color("#224222")
				trim = Color("#74C46A")
				accent = Color("#FFF4B2")
				fringe = Color("#A8DC90")
			"dragon_velvet":
				ol = Color("#42101A")
				trim = Color("#D89C34")
				accent = Color("#FF6B7E")
				fringe = Color("#F0C24C")

		var rx: float = half_w + 1.0
		var ry: float = half_h + 1.0
		# Subtle braided outer perimeter trim hugging the woven carpet
		draw_rect(Rect2(-rx, -ry, rx * 2.0, 1.0), ol)
		draw_rect(Rect2(-rx, ry - 1.0, rx * 2.0, 1.0), ol)
		draw_rect(Rect2(-rx, -ry, 1.0, ry * 2.0), ol)
		draw_rect(Rect2(rx - 1.0, -ry, 1.0, ry * 2.0), ol)

		# Alternating embroidered stitch ticks along top & bottom edges
		for sx_i in range(-int(rx) + 3, int(rx) - 3, 4):
			var col_s: Color = trim if ((sx_i / 4) % 2 == 0) else accent
			draw_rect(Rect2(float(sx_i), -ry + 1.0, 2.0, 1.0), col_s)
			draw_rect(Rect2(float(sx_i), ry - 2.0, 2.0, 1.0), col_s)

		# Ornate corner diamond medallions
		for cx_s in [-1.0, 1.0]:
			for cy_s in [-1.0, 1.0]:
				var cx: float = cx_s * (rx - 3.0)
				var cy: float = cy_s * (ry - 3.0)
				draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), trim)
				draw_rect(Rect2(cx, cy, 1.0, 1.0), accent)

		# Woven side fringe tassel accents
		for fy_i in range(-int(ry) + 3, int(ry) - 2, 4):
			draw_rect(Rect2(-rx - 2.0, float(fy_i), 2.0, 1.0), fringe)
			draw_rect(Rect2(rx, float(fy_i), 2.0, 1.0), fringe)


class NestWallPhotoInteractAnchor extends Node2D:
	var frame_ref: Node = null

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		if frame_ref != null and is_instance_valid(frame_ref) and frame_ref.has_method("get_prompt"):
			return str(frame_ref.call("get_prompt"))
		return ""

	func interact(p: Node) -> void:
		if frame_ref != null and is_instance_valid(frame_ref) and frame_ref.has_method("interact"):
			frame_ref.call("interact", p)


class NestWallPhotoFrame extends Node2D:
	var owner_scene: NestInteriorScene = null
	var _entry: Dictionary = {}
	var _live_tex: Texture2D = null
	var _photo_sprite: Sprite2D = null
	var _t: float = 0.0

	const FRAME_OUT_W := 30.0
	const FRAME_OUT_H := 20.0
	const PHOTO_IN_W := 24.0
	const PHOTO_IN_H := 14.0

	func _ready() -> void:
		name = "NestWallPhotoFrame"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		_photo_sprite = Sprite2D.new()
		_photo_sprite.name = "LiveWallPhotoSprite"
		_photo_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_photo_sprite.centered = true
		_photo_sprite.position = Vector2.ZERO
		_photo_sprite.z_index = 1
		_photo_sprite.visible = false
		add_child(_photo_sprite)

		var anchor := NestWallPhotoInteractAnchor.new()
		anchor.frame_ref = self
		anchor.position = Vector2(0.0, 42.0)
		add_child(anchor)

		refresh_photo()

	func _process(delta: float) -> void:
		_t += delta
		if _live_tex == null:
			queue_redraw()

	func refresh_photo() -> void:
		_entry = FluffSystem.get_wall_photo()
		_live_tex = FluffSystem.get_photo_texture(_entry) if not _entry.is_empty() else null
		if _photo_sprite != null:
			if _live_tex != null and _live_tex.get_width() > 0 and _live_tex.get_height() > 0:
				_photo_sprite.texture = _live_tex
				_photo_sprite.scale = Vector2(
					PHOTO_IN_W / float(_live_tex.get_width()),
					PHOTO_IN_H / float(_live_tex.get_height())
				)
				_photo_sprite.visible = true
			else:
				_photo_sprite.texture = null
				_photo_sprite.visible = false
		queue_redraw()

	func _draw_painted_memory_postcard() -> void:
		var x0: float = -PHOTO_IN_W * 0.5
		var y0: float = -PHOTO_IN_H * 0.5
		var w: float = PHOTO_IN_W
		var h: float = PHOTO_IN_H
		var zone_id: String = str(_entry.get("zone", "village"))
		var phase_id: String = str(_entry.get("phase", "day"))
		var season_id: String = str(_entry.get("season", TimeSystem.season_id))

		var sky_col := Color("#6EC4F8")
		var hill_col := Color("#4C9A48")
		if phase_id == "morning":
			sky_col = Color("#F8C89E")
		elif phase_id == "evening":
			sky_col = Color("#E48A5E")
			hill_col = Color("#3F6842")
		elif phase_id == "night":
			sky_col = Color("#1B2552")
			hill_col = Color("#1F3834")

		if season_id == "winter" or zone_id == "snow_peaks":
			hill_col = Color("#DCEEFF") if phase_id != "night" else Color("#4C668E")
		elif season_id == "autumn":
			hill_col = Color("#C46C2E") if phase_id != "night" else Color("#5A3422")
		elif season_id == "spring":
			hill_col = Color("#64B260") if phase_id != "night" else Color("#284A38")
		if zone_id == "crystal_shore" or zone_id == "sea_grotto":
			hill_col = Color("#46A4BA")
		elif zone_id == "magic_marshes":
			hill_col = Color("#2C6658")
		elif zone_id == "dragon_castle":
			hill_col = Color("#584266")

		draw_rect(Rect2(x0, y0, w, h), sky_col)
		# Miniature sun or moon & star
		if phase_id == "night":
			draw_rect(Rect2(x0 + 11.0, y0 + 1.0, 2.0, 2.0), Color("#FFF4B8"))
			draw_rect(Rect2(x0 + 3.0, y0 + 2.0, 1.0, 1.0), Color("#FFFFFF"))
			draw_rect(Rect2(x0 + 7.0, y0 + 1.0, 1.0, 1.0), Color("#C6E4FF"))
		else:
			draw_rect(Rect2(x0 + 11.0, y0 + 1.0, 3.0, 3.0), Color("#FFE87C"))
		# Rolling hills
		draw_rect(Rect2(x0, y0 + 6.0, w, 4.0), hill_col)
		draw_rect(Rect2(x0 + 1.0, y0 + 5.0, 6.0, 1.0), hill_col.lightened(0.10))
		draw_rect(Rect2(x0 + 9.0, y0 + 5.0, 6.0, 1.0), hill_col.darkened(0.08))
		# Tiny Popushok silhouette with golden crown in center
		draw_rect(Rect2(x0 + 6.0, y0 + 4.0, 4.0, 4.0), Color("#3A3548"))
		draw_rect(Rect2(x0 + 7.0, y0 + 3.0, 2.0, 1.0), Color("#F4C444"))
		draw_rect(Rect2(x0 + 7.0, y0 + 5.0, 1.0, 1.0), Color("#FFE46B"))
		draw_rect(Rect2(x0 + 9.0, y0 + 5.0, 1.0, 1.0), Color("#FFE46B"))
		# Seasonal tiny accent pips
		if season_id == "winter":
			draw_rect(Rect2(x0 + 2.0, y0 + 2.0, 1.0, 1.0), Color.WHITE)
			draw_rect(Rect2(x0 + 13.0, y0 + 4.0, 1.0, 1.0), Color.WHITE)
		elif season_id == "spring":
			draw_rect(Rect2(x0 + 3.0, y0 + 6.0, 1.0, 1.0), Color("#FFB4D4"))
			draw_rect(Rect2(x0 + 12.0, y0 + 6.0, 1.0, 1.0), Color("#FFD2E6"))

	func _draw_empty_plaque() -> void:
		var x0: float = -PHOTO_IN_W * 0.5
		var y0: float = -PHOTO_IN_H * 0.5
		# Warm cream parchment plaque inside the carved frame
		draw_rect(Rect2(x0, y0, PHOTO_IN_W, PHOTO_IN_H), Color("#F5E6C8"))
		draw_rect(Rect2(x0, y0, PHOTO_IN_W, 1.0), Color("#FFF7E4"))
		draw_rect(Rect2(x0, y0 + PHOTO_IN_H - 1.0, PHOTO_IN_W, 1.0), Color("#D8BE92"))
		# Tiny 16-bit vintage wooden camera emblem in center
		draw_rect(Rect2(-4.0, -2.0, 8.0, 5.0), Color("#4A2B18"))
		draw_rect(Rect2(-2.0, -3.0, 3.0, 1.0), Color("#6E4224"))
		draw_rect(Rect2(-3.0, -1.0, 6.0, 3.0), Color("#80502E"))
		draw_rect(Rect2(-1.0, -1.0, 3.0, 3.0), Color("#D6AA46"))
		draw_rect(Rect2(0.0, 0.0, 1.0, 1.0), Color("#B8F2FF"))
		# Gentle pulsing brass sparkle hint
		var sp_a: float = 0.35 + 0.55 * (0.5 + 0.5 * sin(_t * 3.0))
		draw_rect(Rect2(5.0, -4.0, 1.0, 1.0), Color(1.0, 0.90, 0.42, sp_a))

	func _draw() -> void:
		var hw: float = FRAME_OUT_W * 0.5
		var hh: float = FRAME_OUT_H * 0.5
		var ol := Color("#2B140A")
		var oak_dk := Color("#663718")
		var oak_md := Color("#9A5A28")
		var oak_lt := Color("#CE8F4C")
		var brass := Color("#E8BC4A")
		var brass_hi := Color("#FFF0A6")

		# Brass hanging cord & wall nail above the frame
		draw_line(Vector2(0.0, -hh - 4.0), Vector2(-hw + 4.0, -hh), brass, 1.0)
		draw_line(Vector2(0.0, -hh - 4.0), Vector2(hw - 4.0, -hh), brass, 1.0)
		draw_rect(Rect2(-1.0, -hh - 5.0, 3.0, 3.0), ol)
		draw_rect(Rect2(0.0, -hh - 4.0, 1.0, 1.0), brass_hi)

		# Soft drop shadow onto the circular straw wall
		draw_rect(Rect2(-hw + 1.0, -hh + 2.0, FRAME_OUT_W, FRAME_OUT_H), Color(0.12, 0.06, 0.03, 0.34))

		# Carved oak outer border + sunlit top-left bevel
		draw_rect(Rect2(-hw, -hh, FRAME_OUT_W, FRAME_OUT_H), ol)
		draw_rect(Rect2(-hw + 1.0, -hh + 1.0, FRAME_OUT_W - 2.0, FRAME_OUT_H - 2.0), oak_md)
		draw_rect(Rect2(-hw + 1.0, -hh + 1.0, FRAME_OUT_W - 2.0, 1.0), oak_lt)
		draw_rect(Rect2(-hw + 1.0, -hh + 1.0, 1.0, FRAME_OUT_H - 2.0), oak_lt)
		draw_rect(Rect2(-hw + 1.0, hh - 2.0, FRAME_OUT_W - 2.0, 1.0), oak_dk)
		draw_rect(Rect2(hw - 2.0, -hh + 1.0, 1.0, FRAME_OUT_H - 2.0), oak_dk)

		# Antique brass corner studs
		draw_rect(Rect2(-hw + 1.0, -hh + 1.0, 1.0, 1.0), brass_hi)
		draw_rect(Rect2(hw - 2.0, -hh + 1.0, 1.0, 1.0), brass)
		draw_rect(Rect2(-hw + 1.0, hh - 2.0, 1.0, 1.0), brass)
		draw_rect(Rect2(hw - 2.0, hh - 2.0, 1.0, 1.0), brass)

		# Ivory passe-partout inner mat border
		draw_rect(Rect2(-PHOTO_IN_W * 0.5 - 1.0, -PHOTO_IN_H * 0.5 - 1.0, PHOTO_IN_W + 2.0, PHOTO_IN_H + 2.0), Color("#F2E4C8"))

		if _live_tex == null:
			if _entry.is_empty():
				_draw_empty_plaque()
			else:
				_draw_painted_memory_postcard()

	func get_prompt() -> String:
		if _entry.is_empty():
			return "[E] Повесь фото из Альбома! (или [P] Фоторежим)"
		return "[E] Посмотреть фото в рамке"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.9, global_position + Vector2(0.0, 32.0))
		AudioSystem.play_page_turn()
		if owner_scene != null:
			owner_scene._spawn_burst(global_position, Color(1.0, 0.90, 0.52, 0.94))
		if _entry.is_empty():
			EventBus.toast_message.emit("Повесь фото из Альбома! Или сделай памятный снимок в Фоторежиме [P].")
			return
		var cap: String = str(_entry.get("caption", "Памятный снимок"))
		var zid: String = str(_entry.get("zone", "village"))
		var sid: String = str(_entry.get("season", TimeSystem.season_id))
		var pid: String = str(_entry.get("phase", "day"))
		var ts: String = str(_entry.get("timestamp", "")).strip_edges()
		var z_lbl: String = str(WALL_PHOTO_ZONE_NAMES.get(zid, "Попухово"))
		var s_lbl: String = str(WALL_PHOTO_SEASON_NAMES.get(sid, "Лето"))
		var p_lbl: String = str(WALL_PHOTO_PHASE_NAMES.get(pid, "День"))
		var meta_parts: Array[String] = [z_lbl, "%s, %s" % [s_lbl, p_lbl]]
		if not ts.is_empty():
			meta_parts.append(ts)
		EventBus.toast_message.emit("Фото на стене: «%s» (%s)" % [cap, " · ".join(meta_parts)])


class NestGuestNpc extends StaticBody2D:
	const DEFAULT_POPUSHOK_LINES: Array[String] = [
		"Какое у тебя уютное гнёздышко — прямо пахнет тёплым чаем!",
		"Как красиво обустроена комната, лапки сами радуются!",
		"Пиии! Заглянул на огонёк — здесь так тепло и светло!",
		"У тебя самый гостеприимный дом во всём Попухово!",
	]
	const LARN_LINES: Array[String] = [
		"Тихое тепло очага в твоём гнёздышке достойно страницы в летописи.",
		"Редко встретишь такой уютный приют — благодарю за приглашение.",
		"Чай здесь пахнет летним лугом даже в морозный вечер.",
	]
	const OTSI_LINES: Array[String] = [
		"Ого, какой изысканный уют! Почти как в замке, только ещё теплее!",
		"Аромат чая чувствуется с порога — я принёс отличное настроение!",
		"Твоё гнёздышко обставлено со вкусом, хвалю!",
	]
	const SWAMP_MASTER_LINES: Array[String] = [
		"Хм, сухо, тепло и пахнет травами — славное местечко, одобряю.",
		"Посидеть у твоего очага с чашкой чая — настоящее удовольствие.",
	]
	const POST_TEA_LINES: Array[String] = [
		"Чудесное было чаепитие! Зайду в гости ещё как-нибудь!",
		"Ммм, какой душистый чай — весь день теперь будет светлым!",
		"Спасибо за тёплый приём в твоём прекрасном гнёздышке!",
	]

	var guest_id: String = ""
	var guest_name: String = ""
	var tea_served: bool = false
	var guest_data: Dictionary = {}
	var owner_scene: NestInteriorScene = null

	var _rig: Popushok3DAnimator.TurnRig = null
	var _chibi_vis: PopushokVisual = null
	var _front_tex: Texture2D = null
	var _blink_tex: Texture2D = null
	var _talk_tex: Texture2D = null
	var _sheet_tex: Texture2D = null
	var _sheet_cols: int = 4
	var _sheet_rows: int = 4
	var _cur_col: int = 0
	var _cur_row: int = 0
	var _is_grid_anim_sheet: bool = false
	var _is_humanoid: bool = false
	var _speech_bubble: SpeechBubbleOverlay = null
	var _tea_badge: Sprite2D = null
	var _tea_badge_base_y: float = -32.0
	var _speech_anchor_y: float = -36.0
	var _clock: float = 0.0
	var _celebrate_timer: float = 0.0
	var _ambient_cd: float = 3.8
	var _ambient_idx: int = 0
	var _chat_idx: int = 0
	var _interact_cd: float = 0.0
	var _home_pos: Vector2 = NEST_GUEST_POS
	var _stroll_state: int = 0 # 0=home, 1=walking_to_treat, 2=admiring_treat, 3=returning_home
	var _stroll_target: Vector2 = NEST_GUEST_POS
	var _stroll_dwell: float = 0.0
	var _treat_visit_cd: float = 6.5
	var _treat_praise_idx: int = 0

	func setup(gdata: Dictionary, scene_ref: NestInteriorScene) -> void:
		guest_data = gdata
		owner_scene = scene_ref
		guest_id = str(gdata.get("species_id", gdata.get("id", gdata.get("guest_id", ""))))
		guest_name = _resolve_guest_name(gdata, guest_id)
		tea_served = bool(gdata.get("tea_served", gdata.get("served", gdata.get("hosted", false))))
		if not tea_served and FluffSystem.has_method("is_today_nest_guest_served"):
			tea_served = bool(FluffSystem.call("is_today_nest_guest_served"))
		elif not tea_served and FluffSystem.has_method("is_nest_guest_tea_served"):
			tea_served = bool(FluffSystem.call("is_nest_guest_tea_served"))
		name = "NestGuestNpc_%s" % guest_id

	func _resolve_guest_name(gdata: Dictionary, gid: String) -> String:
		var gname: String = str(gdata.get("name", gdata.get("display_name", "")))
		if not gname.is_empty():
			return gname
		var nkey: String = str(gdata.get("name_key", ""))
		if not nkey.is_empty():
			var loc_n: String = DataRegistry.loc(nkey)
			if loc_n != nkey:
				return loc_n
		var pdef: Dictionary = DataRegistry.get_popushok(gid)
		var pkey: String = str(pdef.get("name_key", ""))
		if not pkey.is_empty():
			var loc_p: String = DataRegistry.loc(pkey)
			if loc_p != pkey:
				return loc_p
		match gid:
			"larn":
				return "Дракон Ларн"
			"otsi":
				return "Оци"
			"swamp_master":
				return "Хозяин болот"
		return gid

	func _load_optional_tex(path: String) -> Texture2D:
		if path.is_empty() or not ResourceLoader.exists(path):
			return null
		var loaded: Variant = load(path)
		return loaded as Texture2D if loaded is Texture2D else null

	func _ready() -> void:
		_home_pos = position
		_treat_visit_cd = randf_range(5.5, 9.5)
		collision_layer = 1
		collision_mask = 0
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var col := CollisionShape2D.new()
		var cshape := CircleShape2D.new()
		cshape.radius = 5.5
		col.shape = cshape
		col.position = Vector2(0.0, -2.0)
		add_child(col)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 20.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -2.0)
		area.add_child(acol)
		add_child(area)

		_is_humanoid = guest_id in ["larn", "otsi", "swamp_master"]
		_rig = Popushok3DAnimator.TurnRig.new(guest_id if not guest_id.is_empty() else "snezhik", -1.0)
		_rig.auto_face_velocity = false
		_rig.set_yaw_direct(-0.46)

		if _is_humanoid:
			if guest_id == "larn":
				_sheet_tex = TEX_GUEST_LARN_ANIM
				_sheet_cols = 4
				_sheet_rows = 4
				_is_grid_anim_sheet = true
				_tea_badge_base_y = -62.0
				_speech_anchor_y = -68.0
			elif guest_id == "otsi":
				_sheet_tex = TEX_GUEST_OTSI_ANIM
				_sheet_cols = 4
				_sheet_rows = 4
				_is_grid_anim_sheet = true
				_tea_badge_base_y = -62.0
				_speech_anchor_y = -68.0
			else:
				_sheet_tex = TEX_GUEST_SWAMP_MASTER
				_sheet_cols = 4
				_sheet_rows = 1
				_is_grid_anim_sheet = false
				_tea_badge_base_y = -60.0
				_speech_anchor_y = -66.0
		else:
			_chibi_vis = PopushokVisual.new()
			_chibi_vis.species_id = guest_id if not guest_id.is_empty() else "snezhik"
			_chibi_vis.use_detailed_art = false
			add_child(_chibi_vis)
			_chibi_vis.set_facing(-1.0)
			_tea_badge_base_y = -28.0
			_speech_anchor_y = -30.0

		_speech_bubble = SpeechBubbleOverlay.new()
		_speech_bubble.z_index = 40
		_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_speech_bubble.visible = false
		add_child(_speech_bubble)

		# Floating miniature tea cup invite icon before tea is served today
		_tea_badge = Sprite2D.new()
		_tea_badge.texture = TEX_NEST_GUEST_TEA
		_tea_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tea_badge.scale = Vector2(0.42, 0.42)
		_tea_badge.position = Vector2(12.0, _tea_badge_base_y)
		_tea_badge.z_index = 10
		_tea_badge.visible = not tea_served
		add_child(_tea_badge)

	func play_arrival_welcome() -> void:
		_celebrate_timer = 1.15
		if _rig != null:
			_rig.trigger_hop_squash(0.92, 1.08)
		if _chibi_vis != null:
			_chibi_vis.play_action("greet", 1.1)
		_say_line(_pick_arrival_line(), 3.8)

	func react_to_fresh_treat() -> void:
		if FluffSystem.nest_treat_table.is_empty():
			return
		_treat_visit_cd = 0.45
		if _stroll_state == 2:
			_stroll_dwell = 3.4
			_spawn_treat_heart_reaction()
			_say_line(_pick_treat_praise_line(), 4.2)

	func react_to_player_nibble() -> void:
		_celebrate_timer = maxf(_celebrate_timer, 0.9)
		if _rig != null:
			_rig.trigger_hop_squash(0.93, 1.07)

	func _spawn_treat_heart_reaction() -> void:
		var fx := GuestTreatHeartFx.new()
		fx.position = Vector2(-4.0, -48.0 if _is_humanoid else -22.0)
		fx.z_index = 26
		add_child(fx)

	func _pick_treat_praise_line() -> String:
		var treat_title: String = str(FluffSystem.nest_treat_table.get("title", "угощение")).strip_edges()
		if treat_title.is_empty():
			treat_title = "угощение"
		var stars: int = clampi(int(FluffSystem.nest_treat_table.get("stars", 1)), 1, 3)
		var lines: Array[String] = [
			"Ах, какой аромат! Твоё угощение «%s» выглядит просто сказочно!" % treat_title,
			"Ммм! «%s» на столике так и манит — у тебя золотые лапки, настоящий кондитер!" % treat_title,
			"Пиии! Можно любоваться «%s» хоть целый день — пахнет на всё гнёздышко!" % treat_title,
		]
		if stars >= 3:
			if guest_id == "larn" or guest_id == "otsi":
				lines.append("Ого, «%s» на все три звезды! Даже в Замке Дракона такого шедевра не сыскать!" % treat_title)
			else:
				lines.append("Целых три звезды у «%s»! Это самое вкусное чудо во всём Попухово!" % treat_title)
		var picked: String = lines[_treat_praise_idx % lines.size()]
		_treat_praise_idx += 1
		return picked

	func _pick_arrival_line() -> String:
		match guest_id:
			"larn":
				return "Приветствую! Рад заглянуть в твоё тёплое гнёздышко на чай."
			"otsi":
				return "Я здесь! Слышал, тут заваривают лучший чай в Попухово!"
			"swamp_master":
				return "Зашёл погреться у твоего очага — чем угостишь старого друга?"
			"snezhik":
				return "Пиии! Прилетела на аромат тёплого чая и твоей уютной комнаты!"
			"gnezdyuh":
				return "Здравствуй, дружок! Как приятно посидеть в твоём родном гнёздышке!"
		return "Пиии! Как рад заглянуть к тебе в гости на чашечку чая!"

	func _process(delta: float) -> void:
		_clock += delta
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)
		if _celebrate_timer > 0.0:
			_celebrate_timer = maxf(0.0, _celebrate_timer - delta)

		var ui_paused: bool = owner_scene != null and (owner_scene._ui_locked or owner_scene._busy)
		var has_treat: bool = not FluffSystem.nest_treat_table.is_empty() and int(FluffSystem.nest_treat_table.get("servings", 0)) > 0
		var stroll_vel: Vector2 = Vector2.ZERO

		if not ui_paused:
			if not has_treat and (_stroll_state == 1 or _stroll_state == 2):
				_stroll_state = 3
				_stroll_target = _home_pos
			if _stroll_state == 0 and has_treat:
				_treat_visit_cd -= delta
				if _treat_visit_cd <= 0.0:
					var admire_spot: Vector2 = NEST_TREAT_TABLE_POS + Vector2(21.0 if _is_humanoid else 17.0, -1.0)
					var blocked_by_player: bool = (
						owner_scene != null
						and owner_scene.player != null
						and is_instance_valid(owner_scene.player)
						and owner_scene.player.position.distance_to(admire_spot) < 15.0
					)
					if blocked_by_player:
						_treat_visit_cd = 2.0
					else:
						_stroll_target = admire_spot
						_stroll_state = 1
			elif _stroll_state == 1 and _celebrate_timer <= 0.0:
				var to_spot: Vector2 = _stroll_target - position
				var step_d: float = 22.0 * delta
				if to_spot.length() <= maxf(1.2, step_d):
					position = _stroll_target
					_stroll_state = 2
					_stroll_dwell = randf_range(3.4, 4.6)
					_celebrate_timer = maxf(_celebrate_timer, 1.05)
					if _rig != null:
						_rig.trigger_hop_squash(0.92, 1.08)
					_spawn_treat_heart_reaction()
					_say_line(_pick_treat_praise_line(), 4.2)
					_ambient_cd = maxf(_ambient_cd, 6.2)
				else:
					var dir_v: Vector2 = to_spot.normalized()
					position += dir_v * step_d
					stroll_vel = dir_v * 22.0
			elif _stroll_state == 2:
				_stroll_dwell -= delta
				if _stroll_dwell <= 0.0:
					_stroll_state = 3
					_stroll_target = _home_pos
			elif _stroll_state == 3 and _celebrate_timer <= 0.0:
				var to_home: Vector2 = _home_pos - position
				var step_h: float = 20.0 * delta
				if to_home.length() <= maxf(1.2, step_h):
					position = _home_pos
					_stroll_state = 0
					_treat_visit_cd = randf_range(13.5, 20.5)
				else:
					var dir_h: Vector2 = to_home.normalized()
					position += dir_h * step_h
					stroll_vel = dir_h * 20.0

		# Warmly turn in true 3D toward the player when approached inside the nest, or toward the treat table when admiring
		if _rig != null:
			if _stroll_state == 2 and not _rig.is_spinning():
				_rig.target_yaw = -0.68
				_rig.facing_sign = -1.0
			elif stroll_vel.length_squared() > 1.0 and not _rig.is_spinning():
				var desired_walk_yaw: float = clampf(stroll_vel.x / 28.0, -0.72, 0.72)
				_rig.target_yaw = desired_walk_yaw if absf(desired_walk_yaw) > 0.10 else (-0.42 if _stroll_state == 1 else 0.28)
				_rig.facing_sign = 1.0 if _rig.target_yaw >= 0.0 else -1.0
			elif owner_scene != null and owner_scene.player != null and is_instance_valid(owner_scene.player):
				var to_player: Vector2 = owner_scene.player.global_position - global_position
				var dist: float = to_player.length()
				if dist < 82.0:
					var desired_yaw: float = clampf(to_player.x / 36.0, -0.78, 0.78)
					if absf(to_player.x) < 10.0 and to_player.y > 0.0:
						desired_yaw = clampf(to_player.x * 0.025, -0.18, 0.18)
					if not _rig.is_spinning():
						_rig.target_yaw = desired_yaw
						if absf(desired_yaw) > 0.04:
							_rig.facing_sign = 1.0 if desired_yaw >= 0.0 else -1.0
				elif not _rig.is_spinning():
					_rig.target_yaw = -0.44 + sin(_clock * 0.65) * 0.14
					_rig.facing_sign = -1.0

		var anim_mode: String = "idle"
		if stroll_vel.length_squared() > 1.0:
			anim_mode = "walk"
		elif _celebrate_timer > 0.0:
			anim_mode = "hop" if not _is_humanoid else "sing"
		elif _speech_bubble != null and _speech_bubble.visible:
			anim_mode = "sing"

		if _rig != null:
			_rig.step(delta, stroll_vel if stroll_vel.length_squared() > 1.0 else Vector2.INF, anim_mode, stroll_vel.length())

		if _is_humanoid:
			if _is_grid_anim_sheet:
				_update_guest_grid_anim()
			else:
				_cur_row = 0
				_cur_col = int(floor(_clock / 0.58)) % 4
		elif _chibi_vis != null:
			_chibi_vis.is_moving = stroll_vel.length_squared() > 1.0
			if _rig != null:
				_chibi_vis.set_facing(_rig.facing_sign)

		if _tea_badge != null:
			_tea_badge.visible = not tea_served
			if _tea_badge.visible:
				_tea_badge.position.y = _tea_badge_base_y + sin(_clock * 3.4) * 2.0
		if _speech_bubble != null:
			_speech_bubble.update_bubble(delta, Vector2(0.0, _speech_anchor_y), scale)

		queue_redraw()

		if owner_scene != null and (owner_scene._ui_locked or owner_scene._busy):
			return
		_ambient_cd -= delta
		if _ambient_cd <= 0.0:
			_ambient_cd = randf_range(7.8, 11.8)
			_say_line(_pick_ambient_line(), 3.6)

	func _draw() -> void:
		if _rig == null:
			return
		var talking: bool = _speech_bubble != null and _speech_bubble.visible
		if _is_humanoid:
			if _sheet_tex != null:
				var sz: Vector2 = Vector2(50.0, 66.0) if _is_grid_anim_sheet else Vector2(48.0, 64.0)
				var ctr: Vector2 = Vector2(0.0, -31.0) if _is_grid_anim_sheet else Vector2(0.0, -30.0)
				var sh_off: float = 29.0 if _is_grid_anim_sheet else 28.0
				Popushok3DAnimator.draw_sheet_actor_3d(
					self,
					_sheet_tex,
					_cur_col,
					_cur_row,
					_sheet_cols,
					_sheet_rows,
					ctr,
					sz,
					_rig,
					{
						"default_faces_right": true,
						"draw_shadow": true,
						"shadow_y_offset": sh_off,
						"slices": 6,
					}
				)
		elif _chibi_vis == null:
			var mode: String = "hop" if _celebrate_timer > 0.0 else ("sing" if talking else "idle")
			var opts: Dictionary = {
				"draw_wings": (_celebrate_timer > 0.0 or talking),
				"draw_paws": false,
				"draw_shadow": true,
				"shadow_y_offset": 12.0,
				"is_talking": talking,
				"slices": 10,
			}
			if _blink_tex != null:
				opts["blink_tex"] = _blink_tex
			if _talk_tex != null:
				opts["talk_tex"] = _talk_tex
			Popushok3DAnimator.draw_popushok_3d(
				self,
				_front_tex,
				Vector2(0.0, -13.0),
				Vector2(28.0, 26.0),
				_rig,
				mode,
				opts
			)

	func _update_guest_grid_anim() -> void:
		var row: int = 0
		var col: int = 0
		if guest_id == "larn":
			if _celebrate_timer > 0.0:
				var p: float = 1.0 - clampf(_celebrate_timer / 2.0, 0.0, 1.0)
				row = 2
				col = 0 if p < 0.25 else (2 if p < 0.72 else 3)
			else:
				var cyc: float = fmod(_clock, 14.8)
				if cyc < 4.2:
					row = 0
					var l_idle: Array[int] = [0, 1, 0, 2, 3, 1]
					col = l_idle[int(floor(cyc / 0.70)) % l_idle.size()]
				elif cyc < 8.0:
					row = 3
					var rt: float = cyc - 4.2
					col = 0 if rt < 0.90 else (1 if rt < 1.75 else (2 if rt < 2.95 else 3))
				elif cyc < 12.0:
					row = 0
					var l_idle2: Array[int] = [0, 1, 0, 2, 3, 1]
					col = l_idle2[int(floor((cyc - 8.0) / 0.67)) % l_idle2.size()]
				else:
					row = 2
					var ft: float = cyc - 12.0
					col = 0 if ft < 0.55 else (1 if ft < 1.15 else (2 if ft < 2.05 else 3))
		elif guest_id == "otsi":
			if _celebrate_timer > 0.0:
				var p: float = 1.0 - clampf(_celebrate_timer / 2.0, 0.0, 1.0)
				row = 3
				col = 1 if p < 0.30 else (2 if p < 0.72 else 3)
			else:
				var cyc: float = fmod(_clock, 14.0)
				if cyc < 3.8:
					row = 0
					var o_idle: Array[int] = [0, 1, 2, 1, 3, 0]
					col = o_idle[int(floor(cyc / 0.63)) % o_idle.size()]
				elif cyc < 7.2:
					row = 2
					var pt: float = cyc - 3.8
					col = 0 if pt < 0.75 else (1 if pt < 1.65 else (2 if pt < 2.60 else 3))
				elif cyc < 10.8:
					row = 0
					var o_idle2: Array[int] = [0, 1, 2, 1, 3, 0]
					col = o_idle2[int(floor((cyc - 7.2) / 0.60)) % o_idle2.size()]
				else:
					row = 3
					var bt: float = cyc - 10.8
					col = 0 if bt < 0.65 else (1 if bt < 1.55 else (2 if bt < 2.45 else 3))
		_cur_col = clampi(col, 0, 3)
		_cur_row = clampi(row, 0, 3)

	func _has_placed_furniture(fid: String) -> bool:
		for entry: Dictionary in FluffSystem.nest_furniture_placements:
			if str(entry.get("id", "")) == fid:
				return true
		return false

	func _pick_decor_aware_tea_compliment() -> String:
		var pool: Array[String] = []
		var theme_id: String = FluffSystem.nest_theme
		var wall_photo: Dictionary = FluffSystem.get_wall_photo()

		# 0. Home Nest Treat Table dish praise
		if not FluffSystem.nest_treat_table.is_empty() and int(FluffSystem.nest_treat_table.get("servings", 0)) > 0:
			var treat_title: String = str(FluffSystem.nest_treat_table.get("title", "угощение")).strip_edges()
			if not treat_title.is_empty():
				pool.append("А какое дивное угощение на столике — «%s»! К чаю лучшего не придумаешь!" % treat_title)
				pool.append("От твоего «%s» на всё гнёздышко такой сладкий аромат — у тебя талант кондитера!" % treat_title)

		# 1. Framed wall photo praise
		if not wall_photo.is_empty():
			var photo_cap: String = str(wall_photo.get("caption", "")).strip_edges()
			if not photo_cap.is_empty():
				pool.append("Какая трогательная фотография в рамке — «%s»! За чаем её можно рассматривать бесконечно!" % photo_cap)
			else:
				pool.append("Дубовая фоторамка на стене делает комнату по-настоящему живой и родной!")

		# 2. Room theme praise
		match theme_id:
			"dragon_velvet":
				if guest_id == "otsi" or guest_id == "larn":
					pool.append("Замковый бархат и золотая кайма — вкус достойный нашего замка! Восхитительный чай!")
				else:
					pool.append("Бархатная тема с багряными флажками смотрится по-королевски, а чай просто сказка!")
			"starlight_loft":
				if guest_id == "larn":
					pool.append("Звёздная полночь и серебряные огоньки под сводом — в таком полумраке чай особенно душист.")
				else:
					pool.append("Ого, эти звёздные гирлянды и фиалковый уют просто завораживают за чашечкой чая!")
			"botanical_bloom":
				if guest_id == "swamp_master":
					pool.append("Зелёная оранжерея, плющ на стенах и горячий травяной чай — одобряю от души!")
				else:
					pool.append("Солнечная оранжерея пахнет мятой и весной — самый свежий уют для чаепития!")
			_:
				pool.append("Медовый дуб, мягкий ковёр и треск очага — в твоём гнёздышке тает любая усталость!")

		# 3. Placed furniture praise
		if _has_placed_furniture("furn_bookshelf"):
			pool.append("Какой чудесный книжный стеллаж! За этим чаем так и хочется полистать старые сказки!")
		if _has_placed_furniture("furn_music_box"):
			pool.append("С музыкальной шкатулкой и тёплым чаем твоё гнёздышко похоже на сказочную шкатулку!")
		if _has_placed_furniture("furn_tea_table"):
			pool.append("Твой уютный чайный столик просто создан для долгих тёплых бесед!")
		if _has_placed_furniture("furn_armchair") or _has_placed_furniture("furn_cat_cushion"):
			pool.append("Мягкие подушки и креслице так и манят устроиться поудобнее с чашкой чая!")
		if _has_placed_furniture("furn_floor_lamp"):
			pool.append("Грибной торшер разливает такой медовый свет — прямо душа радуется!")
		if _has_placed_furniture("furn_potted_fern"):
			pool.append("Зелёный папоротник у стены освежает комнату, а чай с ним кажется ещё ароматнее!")

		# 4. Outdoor window season / weather & crackling hearth praise
		if TimeSystem.season_id == "winter":
			pool.append("За арочным окном кружится снежок, а у твоего очага с чаем тепло-претепло!")
		elif TimeSystem.weather_id == "mushroom_rain":
			pool.append("За окном шуршит грибной дождик, а у твоего очага сухо, уютно и пахнет чаем!")
		elif TimeSystem.is_night():
			pool.append("Звёзды в окне, треск огня в очаге и душистый чай — лучший вечер в Попухово!")
		else:
			pool.append("Твой потрескивающий очаг и солнечный свет из арочного окна делают чай волшебным!")

		if not pool.is_empty():
			var idx: int = posmod(guest_id.hash() + FluffSystem.nest_guests_hosted + _chat_idx, pool.size())
			return pool[idx]

		match guest_id:
			"larn":
				return "Этот чай согрел бы даже ледяной зал замка — благодарю за уют."
			"otsi":
				return "Восхитительный чай и безупречное гнёздышко! Прими мой скромный сувенир!"
			"swamp_master":
				return "Настоящий травяной уют — вот ради такого чая стоит заглядывать в гости!"
		return "Какой чудесный чай и уютнейшее гнёздышко! Прими гостинец на память!"

	func _pick_ambient_line() -> String:
		if not FluffSystem.nest_treat_table.is_empty() and int(FluffSystem.nest_treat_table.get("servings", 0)) > 0 and (_ambient_idx % 2 == 0):
			_ambient_idx += 1
			return _pick_treat_praise_line()
		if tea_served and randf() < 0.55:
			var post_line: String = POST_TEA_LINES[_ambient_idx % POST_TEA_LINES.size()]
			_ambient_idx += 1
			return post_line
		var custom_lines_v: Variant = guest_data.get("ambient_lines", guest_data.get("lines", null))
		if custom_lines_v is Array and not (custom_lines_v as Array).is_empty():
			var clist: Array = custom_lines_v as Array
			var picked: String = str(clist[_ambient_idx % clist.size()])
			_ambient_idx += 1
			if not picked.is_empty():
				return picked
		if _ambient_idx % 3 == 1:
			_ambient_idx += 1
			return _pick_decor_aware_tea_compliment()
		var pool: Array[String] = DEFAULT_POPUSHOK_LINES
		if guest_id == "larn":
			pool = LARN_LINES
		elif guest_id == "otsi":
			pool = OTSI_LINES
		elif guest_id == "swamp_master":
			pool = SWAMP_MASTER_LINES
		var line: String = pool[_ambient_idx % pool.size()]
		_ambient_idx += 1
		return line

	func _say_line(msg: String, dur: float = 3.6) -> void:
		if msg.is_empty() or _speech_bubble == null:
			return
		var theme_k: String = "forest"
		if guest_id == "larn" or guest_id == "snezhik":
			theme_k = "snow"
		elif guest_id == "otsi" or guest_id == "fire_popuh":
			theme_k = "fire"
		elif guest_id == "swamp_master":
			theme_k = "swamp"
		elif guest_id == "gnezdyuh":
			theme_k = "royal"
		_speech_bubble.show_bubble(msg, dur, theme_k)
		_speech_bubble.update_bubble(0.0, Vector2(0.0, _speech_anchor_y), scale)

	func _face_toward(target_pos: Vector2) -> void:
		var dx: float = target_pos.x - global_position.x
		if _rig != null:
			var ang: float = clampf(absf(dx) / 42.0, 0.14, 0.72)
			_rig.set_facing(dx, ang, false)

	func get_prompt() -> String:
		if not tea_served:
			return "[E] Устроить чаепитие с гостем (%s)" % guest_name
		return "[E] Поболтать с гостем за чаем (%s)" % guest_name

	func interact(p: Node) -> void:
		if _interact_cd > 0.0:
			return
		_interact_cd = 0.85
		if p is Node2D:
			_face_toward((p as Node2D).global_position)
		_celebrate_timer = 2.1

		if not tea_served:
			var res: Dictionary = {}
			if FluffSystem.has_method("host_nest_guest_tea"):
				var raw_res: Variant = FluffSystem.call("host_nest_guest_tea", guest_id)
				if typeof(raw_res) == TYPE_DICTIONARY:
					res = raw_res as Dictionary

			tea_served = true
			if _tea_badge != null:
				_tea_badge.visible = false

			AudioSystem.play_celebrate_chord()
			if _rig != null:
				_rig.trigger_hop_squash(0.92, 1.08)
				if not _is_humanoid:
					_rig.trigger_spin(1.0, 1.0 if _rig.facing_sign >= 0.0 else -1.0, 10.8)
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("drink_tea", 1.2, global_position)

			# Burst warm pink hearts & golden steam sparkles
			var tea_fx := GuestTeaBurstFx.new()
			tea_fx.position = Vector2(0.0, -10.0)
			tea_fx.z_index = 22
			add_child(tea_fx)

			var compliment: String = _pick_decor_aware_tea_compliment()
			_say_line(compliment, 4.6)

			var gift_parts: Array[String] = []
			var gift_name: String = str(res.get("souvenir_name", res.get("gift_name", "")))
			if gift_name.is_empty():
				var gift_id: String = str(res.get("treat_item", res.get("souvenir_id", res.get("gift_item", res.get("item_id", "")))))
				if not gift_id.is_empty():
					var idef: Dictionary = DataRegistry.get_item(gift_id)
					var ikey: String = str(idef.get("name_key", gift_id))
					gift_name = DataRegistry.loc(ikey)
			if not gift_name.is_empty():
				gift_parts.append("гостинец: %s" % gift_name)
			var hearts_gain: int = int(res.get("hearts_gain", 0))
			if hearts_gain > 0:
				gift_parts.append("+%d к дружбе" % hearts_gain)
			var reward_btns: int = int(res.get("reward_buttons", res.get("buttons", 0)))
			if reward_btns > 0:
				gift_parts.append("+%d пуговки" % reward_btns)
			if not gift_parts.is_empty():
				EventBus.toast_message.emit("%s: «%s» (%s)" % [guest_name, compliment, ", ".join(gift_parts)])
			else:
				EventBus.toast_message.emit("Чаепитие с %s: «%s»" % [guest_name, compliment])

			if p != null and p.has_method("_refresh_prompt"):
				p.call("_refresh_prompt")
		else:
			if _is_humanoid:
				AudioSystem.play_flute_note(880.0, 0.18, 0.11)
			else:
				AudioSystem.play_chirp(guest_id)
			if _rig != null:
				_rig.trigger_hop_squash(0.94, 1.06)
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("greet", 0.9, global_position)
			var chat_line: String = _pick_decor_aware_tea_compliment() if (_chat_idx % 2 == 0) else POST_TEA_LINES[_chat_idx % POST_TEA_LINES.size()]
			_chat_idx += 1
			_say_line(chat_line, 3.8)
			if owner_scene != null:
				owner_scene._spawn_burst(global_position + Vector2(0.0, -22.0), Color(1.0, 0.68, 0.80, 0.92))


class AnnualTrophyPedestal extends Node2D:
	var owner_scene: NestInteriorScene = null
	var _t: float = 0.0
	var _pedestal_spr: Sprite2D = null
	var _trophy_spr: Sprite2D = null

	func _ready() -> void:
		name = "AnnualYearTrophyPedestal"

		var shadow := PropShadowOval.new()
		shadow.position = Vector2(0.0, -1.0)
		shadow.rx = 13.5
		shadow.ry = 4.5
		shadow.z_index = -1
		add_child(shadow)

		_pedestal_spr = Sprite2D.new()
		_pedestal_spr.texture = TEX_TROPHY_PEDESTAL
		_pedestal_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if TEX_TROPHY_PEDESTAL != null:
			_pedestal_spr.scale = Vector2(
				26.0 / maxf(1.0, float(TEX_TROPHY_PEDESTAL.get_width())),
				42.0 / maxf(1.0, float(TEX_TROPHY_PEDESTAL.get_height()))
			)
		_pedestal_spr.position = Vector2(0.0, -21.0)
		add_child(_pedestal_spr)

		_trophy_spr = Sprite2D.new()
		_trophy_spr.texture = TEX_STAR_TROPHY
		_trophy_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_trophy_spr.scale = Vector2(0.58, 0.58)
		_trophy_spr.position = Vector2(0.0, -45.0)
		add_child(_trophy_spr)

		var glint := CPUParticles2D.new()
		glint.position = Vector2(0.0, -47.0)
		glint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glint.emission_sphere_radius = 8.0
		glint.amount = 5
		glint.lifetime = 1.45
		glint.gravity = Vector2(0.0, -7.0)
		glint.initial_velocity_min = 1.0
		glint.initial_velocity_max = 3.0
		glint.scale_amount_min = 0.9
		glint.scale_amount_max = 1.5
		glint.color = Color(1.0, 0.90, 0.42, 0.86)
		SparkleFx.style(glint, "glint")
		add_child(glint)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 16.0
		col.shape = shape
		col.position = Vector2(0.0, 8.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_t += delta
		if _trophy_spr != null:
			_trophy_spr.position.y = -45.0 + sin(_t * 2.4) * 0.65
		queue_redraw()

	func _draw() -> void:
		# Sparkling 4-point star glint around the golden trophy cup atop the velvet cushion
		for i in range(2):
			var fi: float = float(i)
			var p: float = fmod(_t * 0.8 + fi * 0.48, 1.0)
			var a: float = sin(p * PI)
			if a <= 0.16:
				continue
			var cx: float = floorf(-7.0 + fi * 14.0)
			var cy: float = floorf(-49.0 - fi * 3.0)
			var scol := Color(1.0, 0.95, 0.56, a * 0.94)
			draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), scol)
			draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), scol)

	func get_prompt() -> String:
		if not FluffSystem.is_feature_unlocked("almanac"):
			return "[E] Золотой кубок Летописи (ещё не время — откроется со временем)"
		if not FluffSystem.yearly_chronicles.is_empty():
			var latest: Dictionary = FluffSystem.yearly_chronicles[FluffSystem.yearly_chronicles.size() - 1]
			var yr_num: int = int(latest.get("year", FluffSystem.yearly_chronicles.size()))
			return "[E] Открыть Летопись года · Золотой кубок (%d-й год)" % yr_num
		return "[E] Открыть Летопись года · Золотой кубок"

	func interact(p: Node) -> void:
		if not FluffSystem.is_feature_unlocked("almanac"):
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("peek", 0.65, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("almanac"))
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.95, global_position)
		AudioSystem.play_celebrate_chord()
		if owner_scene != null:
			owner_scene._spawn_burst(global_position + Vector2(0.0, -44.0), Color(1.0, 0.90, 0.44, 0.98))
		EventBus.endless_hub_requested.emit(2)


class TreatPillBadge extends Node2D:
	var stars_text: String = "★★★"
	var servings_text: String = "3 порции"
	var badge_alpha: float = 0.0
	var _font: Font = null

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		scale = Vector2(0.25, 0.25)
		_font = PopuhovoTheme.get_bold_font()

	func set_badge(stars_count: int, servings_count: int) -> void:
		stars_text = "★".repeat(clampi(stars_count, 1, 3))
		servings_text = _format_servings(servings_count)
		queue_redraw()

	static func _format_servings(n: int) -> String:
		var m10: int = n % 10
		var m100: int = n % 100
		if m10 == 1 and m100 != 11:
			return "%d порция" % n
		if m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14):
			return "%d порции" % n
		return "%d порций" % n

	func _draw() -> void:
		if badge_alpha <= 0.02:
			return
		if _font == null:
			_font = PopuhovoTheme.get_bold_font()
		if _font == null:
			return
		var fsize: int = 18
		var sep_text: String = " · %s" % servings_text
		var stars_sz: Vector2 = _font.get_string_size(stars_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize)
		var sep_sz: Vector2 = _font.get_string_size(sep_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize)
		var total_w: float = stars_sz.x + sep_sz.x
		var pad_x: float = 14.0
		var box_w: float = total_w + pad_x * 2.0
		var box_h: float = 30.0
		var x0: float = -box_w * 0.5
		var y0: float = -box_h
		var a: float = clampf(badge_alpha, 0.0, 1.0)

		# Storybook dark walnut pill with antique gold rim
		draw_rect(Rect2(x0 + 2.0, y0 + 4.0, box_w, box_h), Color(0.10, 0.04, 0.02, 0.34 * a))
		draw_rect(Rect2(x0 + 4.0, y0, box_w - 8.0, box_h), Color(0.16, 0.08, 0.04, 0.94 * a))
		draw_rect(Rect2(x0, y0 + 4.0, box_w, box_h - 8.0), Color(0.16, 0.08, 0.04, 0.94 * a))
		draw_rect(Rect2(x0 + 4.0, y0 + 3.0, box_w - 8.0, box_h - 6.0), Color(0.24, 0.13, 0.07, 0.96 * a))
		draw_rect(Rect2(x0 + 3.0, y0 + 4.0, box_w - 6.0, box_h - 8.0), Color(0.24, 0.13, 0.07, 0.96 * a))
		draw_rect(Rect2(x0 + 6.0, y0 + 2.0, box_w - 12.0, 2.0), Color(0.96, 0.80, 0.34, 0.95 * a))
		draw_rect(Rect2(x0 + 6.0, y0 + box_h - 4.0, box_w - 12.0, 2.0), Color(0.76, 0.54, 0.20, 0.90 * a))
		draw_rect(Rect2(-4.0, y0 + box_h - 2.0, 8.0, 4.0), Color(0.16, 0.08, 0.04, 0.94 * a))
		draw_rect(Rect2(-2.0, y0 + box_h + 2.0, 4.0, 2.0), Color(0.16, 0.08, 0.04, 0.94 * a))

		var baseline_y: float = y0 + 21.0
		var tx: float = -total_w * 0.5
		draw_string(_font, Vector2(tx, baseline_y), stars_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, Color(1.0, 0.86, 0.34, a))
		draw_string(_font, Vector2(tx + stars_sz.x, baseline_y), sep_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, Color(1.0, 0.96, 0.86, a))


class NestTreatTableDisplay extends Node2D:
	var owner_scene: NestInteriorScene = null
	var _item_id: String = ""
	var _title: String = ""
	var _stars: int = 1
	var _servings: int = 0
	var _max_servings: int = 3
	var _custom_spec: Dictionary = {}
	var _t: float = 0.0
	var _interact_cd: float = 0.0
	var _table_spr: Sprite2D = null
	var _dish_spr: Sprite2D = null
	var _cake_spr: Sprite2D = null
	var _sparkle_fx: CPUParticles2D = null
	var _pill_badge: TreatPillBadge = null
	var _area: Area2D = null

	func _ready() -> void:
		name = "NestTreatTableDisplay"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var shadow := PropShadowOval.new()
		shadow.position = Vector2(0.0, -1.0)
		shadow.rx = 16.0
		shadow.ry = 5.0
		shadow.z_index = -1
		add_child(shadow)

		_table_spr = Sprite2D.new()
		_table_spr.texture = TEX_NEST_TREAT_TABLE
		_table_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if TEX_NEST_TREAT_TABLE != null:
			_table_spr.scale = Vector2(
				44.0 / maxf(1.0, float(TEX_NEST_TREAT_TABLE.get_width())),
				44.0 / maxf(1.0, float(TEX_NEST_TREAT_TABLE.get_height()))
			)
		_table_spr.position = Vector2(0.0, -22.0)
		add_child(_table_spr)

		_dish_spr = Sprite2D.new()
		_dish_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_dish_spr.scale = Vector2(0.58, 0.58)
		_dish_spr.position = Vector2(0.0, -34.0)
		_dish_spr.visible = false
		add_child(_dish_spr)

		_cake_spr = Sprite2D.new()
		_cake_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_cake_spr.position = Vector2(0.0, -39.0)
		_cake_spr.visible = false
		add_child(_cake_spr)

		_sparkle_fx = CPUParticles2D.new()
		_sparkle_fx.position = Vector2(0.0, -40.0)
		_sparkle_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_sparkle_fx.emission_sphere_radius = 9.0
		_sparkle_fx.amount = 6
		_sparkle_fx.lifetime = 1.45
		_sparkle_fx.gravity = Vector2(0.0, -8.0)
		_sparkle_fx.initial_velocity_min = 1.0
		_sparkle_fx.initial_velocity_max = 3.2
		_sparkle_fx.scale_amount_min = 0.85
		_sparkle_fx.scale_amount_max = 1.55
		_sparkle_fx.color = Color(1.0, 0.92, 0.44, 0.90)
		SparkleFx.style(_sparkle_fx, "sparkle")
		_sparkle_fx.emitting = false
		add_child(_sparkle_fx)

		_pill_badge = TreatPillBadge.new()
		_pill_badge.position = Vector2(0.0, -56.0)
		_pill_badge.z_index = 35
		add_child(_pill_badge)

		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 19.5
		col.shape = shape
		col.position = Vector2(0.0, 2.0)
		_area.add_child(col)
		add_child(_area)

		refresh_from_state()

	func _resolve_custom_cake_texture() -> Texture2D:
		var sid: String = str(_custom_spec.get("sponge", "honey"))
		match sid:
			"chocolate":
				return TEX_CAKE_ROYAL_CHOCO
			"berry":
				return TEX_CAKE_BERRY_CREAM
			_:
				return TEX_CAKE_HONEY_BERRY

	func refresh_from_state() -> void:
		var treat: Dictionary = FluffSystem.nest_treat_table
		if treat.is_empty() or int(treat.get("servings", 0)) <= 0:
			_item_id = ""
			_title = ""
			_stars = 1
			_servings = 0
			_max_servings = 3
			_custom_spec = {}
			if _dish_spr != null:
				_dish_spr.visible = false
			if _cake_spr != null:
				_cake_spr.visible = false
			if _sparkle_fx != null:
				_sparkle_fx.emitting = false
			if _area != null:
				_area.set_deferred("monitorable", false)
			visible = false
			return

		visible = true
		if _area != null:
			_area.set_deferred("monitorable", true)

		_item_id = str(treat.get("item_id", ""))
		_title = str(treat.get("title", "")).strip_edges()
		var idef: Dictionary = DataRegistry.get_item(_item_id)
		if _title.is_empty():
			_title = DataRegistry.loc(str(idef.get("name_key", _item_id)))
		_stars = clampi(int(treat.get("stars", 1)), 1, 3)
		_servings = maxi(1, int(treat.get("servings", 1)))
		_max_servings = maxi(_servings, int(treat.get("max_servings", _servings)))
		var spec_v: Variant = treat.get("custom_spec", {})
		_custom_spec = (spec_v as Dictionary).duplicate(true) if typeof(spec_v) == TYPE_DICTIONARY else {}

		if _item_id == "custom_royal_cake":
			if _dish_spr != null:
				_dish_spr.visible = false
				_dish_spr.texture = null
			if _cake_spr != null:
				var ctex: Texture2D = _resolve_custom_cake_texture()
				_cake_spr.texture = ctex
				if ctex != null:
					_cake_spr.scale = Vector2(
						26.0 / maxf(1.0, float(ctex.get_width())),
						26.0 / maxf(1.0, float(ctex.get_height()))
					)
				_cake_spr.visible = (ctex != null)
		else:
			if _cake_spr != null:
				_cake_spr.visible = false
				_cake_spr.texture = null
			if _dish_spr != null:
				var icon_path: String = str(idef.get("icon", ""))
				if icon_path.is_empty():
					icon_path = str(treat.get("icon", ""))
				if icon_path.is_empty():
					icon_path = "res://assets/original/icons/dish_berry_pie.png"
				var tex: Texture2D = owner_scene._load_texture_safe(icon_path) if owner_scene != null else (load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null)
				if tex == null:
					tex = owner_scene._load_texture_safe("res://assets/original/icons/dish_berry_pie.png") if owner_scene != null else null
				_dish_spr.texture = tex
				_dish_spr.visible = (tex != null)

		if _sparkle_fx != null:
			if _stars >= 3:
				_sparkle_fx.amount = 7
				_sparkle_fx.color = Color(1.0, 0.90, 0.42, 0.92)
				_sparkle_fx.emitting = true
			elif _stars == 2:
				_sparkle_fx.amount = 3
				_sparkle_fx.color = Color(1.0, 0.95, 0.72, 0.78)
				_sparkle_fx.emitting = true
			else:
				_sparkle_fx.emitting = false

		if _pill_badge != null:
			_pill_badge.set_badge(_stars, _servings)
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)

		if _pill_badge != null:
			var show_pill: bool = false
			if visible and owner_scene != null and owner_scene.player != null and is_instance_valid(owner_scene.player) and not owner_scene._ui_locked:
				show_pill = owner_scene.player.global_position.distance_to(global_position) <= 46.0
			var target_a: float = 1.0 if show_pill else 0.0
			_pill_badge.badge_alpha = move_toward(_pill_badge.badge_alpha, target_a, delta * 5.2)
			_pill_badge.position.y = -56.0 + sin(_t * 2.6) * 0.9
			_pill_badge.queue_redraw()

		queue_redraw()

	func _resolve_sponge_palette() -> Array[Color]:
		var sid: String = str(_custom_spec.get("sponge", "honey"))
		match sid:
			"chocolate":
				return [Color("#6B3A26"), Color("#91573E"), Color("#452113")]
			"berry":
				return [Color("#D46888"), Color("#F094AF"), Color("#9E3D5C")]
			"honey":
				return [Color("#E5A852"), Color("#F8CF82"), Color("#B67628")]
		var hex: String = str(_custom_spec.get("sponge_color", ""))
		if not hex.is_empty():
			var base_c: Color = Color.from_string(hex, Color("#E5A852"))
			return [base_c, base_c.lightened(0.24), base_c.darkened(0.26)]
		return [Color("#E5A852"), Color("#F8CF82"), Color("#B67628")]

	func _draw() -> void:
		if not visible or _servings <= 0:
			return
		# Subtle warm golden aura behind 3-star culinary masterpieces
		if _stars >= 3:
			var halo_a: float = 0.12 + 0.07 * sin(_t * 3.0)
			draw_circle(Vector2(0.0, -38.0), 14.0, Color(1.0, 0.90, 0.42, halo_a))

		# Subtle tasty crumbs on the lace doily once a slice has been nibbled
		if _servings < _max_servings:
			draw_rect(Rect2(-9.0, -30.0, 1.5, 1.5), Color("#D89640"))
			draw_rect(Rect2(8.0, -31.0, 1.5, 1.5), Color("#C67C32"))
			draw_rect(Rect2(6.0, -28.0, 1.5, 1.5), Color("#E6B05C"))

		# Gentle aroma steam curls (or cool frosty shimmer for ice cream / sundae)
		var is_chilled: bool = _item_id.contains("icecream") or _item_id.contains("sundae")
		var steam_count: int = 3 if _stars >= 3 else 2
		for k in range(steam_count):
			var fk: float = float(k)
			var p: float = fmod(_t * 0.58 + fk * (1.0 / float(steam_count)), 1.0)
			var a: float = sin(p * PI) * (0.64 if _stars >= 3 else 0.46)
			if a <= 0.08:
				continue
			var sx: float = floorf(-4.0 + fk * 4.0 + sin(p * TAU + fk * 1.4) * 1.8)
			var sy: float = floorf(-47.0 - p * 9.0)
			var st_col := Color(0.82, 0.96, 1.0, a) if is_chilled else Color(1.0, 0.97, 0.88, a)
			draw_rect(Rect2(sx, sy, 1.0, 2.0), st_col)
			draw_rect(Rect2(sx + 1.0, sy - 1.0, 1.0, 1.0), Color(st_col.r, st_col.g, st_col.b, a * 0.65))

		# Twinkling golden sparkles (3-star dishes get radiant golden crown sparkles!)
		var star_glints: int = 3 if _stars >= 3 else (2 if _stars == 2 else 1)
		for g in range(star_glints):
			var fg: float = float(g)
			var gp: float = fmod(_t * (0.95 if _stars >= 3 else 0.65) + fg * 0.37, 1.0)
			var ga: float = sin(gp * PI)
			if ga <= 0.16:
				continue
			var gx: float = floorf(-9.0 + fg * 9.0 + sin(_t * 1.8 + fg) * 1.5)
			var gy: float = floorf(-48.0 - (fg * 2.5) + cos(_t * 2.2 + fg) * 1.2)
			var gcol := Color(1.0, 0.93, 0.44, ga * 0.95) if _stars >= 3 else Color(1.0, 0.97, 0.76, ga * 0.80)
			draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), gcol)
			draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), gcol)
			if _stars >= 3 and ga > 0.72:
				draw_rect(Rect2(gx, gy, 1.0, 1.0), Color(1.0, 1.0, 0.92, ga))

	func get_prompt() -> String:
		if not visible or FluffSystem.nest_treat_table.is_empty() or _servings <= 0:
			return ""
		return "[E] Полакомиться: %s (%d порц.)" % [_title, _servings]

	func interact(p: Node) -> void:
		if _interact_cd > 0.0 or not visible or FluffSystem.nest_treat_table.is_empty():
			return
		_interact_cd = 0.45
		var world_pos: Vector2 = global_position
		var scene_ref: NestInteriorScene = owner_scene
		var crumb_col: Color = _resolve_sponge_palette()[0] if _item_id == "custom_royal_cake" else Color("#F4C464")
		var res: Dictionary = FluffSystem.nibble_nest_treat(false)
		if not bool(res.get("ok", false)):
			return

		var dish_title: String = str(res.get("title", _title))
		var dish_stars: int = clampi(int(res.get("stars", _stars)), 1, 3)
		var remaining: int = int(res.get("servings_left", res.get("remaining", 0)))
		var fluff_gain: int = int(res.get("fluff", 10))
		var stars_str: String = "★".repeat(dish_stars)

		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("eat", 1.1, world_pos)
		AudioSystem.play_belyash_bite()
		AudioSystem.play_chirp("player_baby")
		if dish_stars >= 3:
			AudioSystem.play_celebrate_chord()

		if scene_ref != null and is_instance_valid(scene_ref):
			var fx_pos: Vector2 = world_pos + Vector2(0.0, -18.0)
			scene_ref._spawn_burst(fx_pos, Color(1.0, 0.90, 0.44, 0.96) if dish_stars >= 3 else Color(1.0, 0.84, 0.62, 0.94))
			var nibble_fx := TreatNibbleBurstFx.new()
			nibble_fx.crumb_color = crumb_col
			nibble_fx.radiant_gold = (dish_stars >= 3)
			nibble_fx.position = fx_pos
			nibble_fx.z_index = 26
			scene_ref.add_child(nibble_fx)
			if scene_ref._nest_guest_npc != null and is_instance_valid(scene_ref._nest_guest_npc):
				scene_ref._nest_guest_npc.react_to_player_nibble()

		var tail_str: String = " (осталось %d порц.)" % remaining if remaining > 0 else " (до последней крошки!)"
		EventBus.toast_message.emit("Ммм! %s (%s) — +%d пушёности!%s" % [dish_title, stars_str, fluff_gain, tail_str])
		if p != null and p.has_method("_refresh_prompt"):
			p.call_deferred("_refresh_prompt")


static func get_furniture_scale(furn_id: String) -> float:
	return float(FURNITURE_SCALES.get(furn_id, 0.68))


func get_current_floor() -> int:
	return _current_floor


func _ready() -> void:
	var all_data := _load_interiors_data()
	_nest_cfg = all_data.get(nest_id, all_data.get("royal", {}))
	_snack_item = str(_nest_cfg.get("snack_item", "cloudberry"))
	_nest_title = DataRegistry.loc(str(_nest_cfg.get("title_key", "INT_ROYAL_TITLE")))
	if _nest_cfg.has("floors") and typeof(_nest_cfg.get("floors")) == TYPE_DICTIONARY:
		_all_floors = _nest_cfg.get("floors", {})
	else:
		_all_floors = {"1": {"name_key": "FLOOR_1", "props": _nest_cfg.get("props", [])}}

	_build_room_backdrop(_nest_cfg)
	_build_room_bounds(str(_all_floors.get("1", {}).get("room_shape", _nest_cfg.get("room_shape", "round"))))
	_build_lullaby_overlay()
	_build_nest_controls_hud()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_exit_mat()
	_spawn_player()
	_build_floor(1, initial_spawn_pos, false)
	if absf(initial_facing_x) > 0.05 and player != null and player.visual != null:
		player.visual.set_facing(initial_facing_x)

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.nest_decor_changed.connect(_on_nest_decor_changed)
	EventBus.nest_furniture_changed.connect(_on_nest_furniture_changed)
	EventBus.nest_theme_changed.connect(_on_nest_theme_changed)
	EventBus.companion_changed.connect(_on_companion_changed)
	EventBus.day_changed.connect(_on_day_changed)
	EventBus.year_ended.connect(_on_year_ended)
	EventBus.nest_guest_hosted.connect(_on_nest_guest_hosted)
	EventBus.nest_guest_invited.connect(_on_nest_guest_invited)
	EventBus.nest_treat_table_changed.connect(_on_nest_treat_table_changed)
	EventBus.wall_photo_changed.connect(_on_wall_photo_changed)
	EventBus.weather_changed.connect(_on_world_weather_changed)
	EventBus.season_changed.connect(_on_world_season_changed)
	EventBus.game_loaded.connect(_on_game_loaded)
	_sync_nest_controls_visibility()
	_refresh_nest_controls_ui()
	_update_lighting()


func _exit_tree() -> void:
	AudioSystem.stop_music_box(false)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.nest_decor_changed.is_connected(_on_nest_decor_changed):
		EventBus.nest_decor_changed.disconnect(_on_nest_decor_changed)
	if EventBus.nest_furniture_changed.is_connected(_on_nest_furniture_changed):
		EventBus.nest_furniture_changed.disconnect(_on_nest_furniture_changed)
	if EventBus.nest_theme_changed.is_connected(_on_nest_theme_changed):
		EventBus.nest_theme_changed.disconnect(_on_nest_theme_changed)
	if EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.disconnect(_on_companion_changed)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.year_ended.is_connected(_on_year_ended):
		EventBus.year_ended.disconnect(_on_year_ended)
	if EventBus.nest_guest_hosted.is_connected(_on_nest_guest_hosted):
		EventBus.nest_guest_hosted.disconnect(_on_nest_guest_hosted)
	if EventBus.nest_guest_invited.is_connected(_on_nest_guest_invited):
		EventBus.nest_guest_invited.disconnect(_on_nest_guest_invited)
	if EventBus.nest_treat_table_changed.is_connected(_on_nest_treat_table_changed):
		EventBus.nest_treat_table_changed.disconnect(_on_nest_treat_table_changed)
	if EventBus.wall_photo_changed.is_connected(_on_wall_photo_changed):
		EventBus.wall_photo_changed.disconnect(_on_wall_photo_changed)
	if EventBus.weather_changed.is_connected(_on_world_weather_changed):
		EventBus.weather_changed.disconnect(_on_world_weather_changed)
	if EventBus.season_changed.is_connected(_on_world_season_changed):
		EventBus.season_changed.disconnect(_on_world_season_changed)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)


func _on_companion_changed(_cid: String) -> void:
	_sync_interior_companion()


func _on_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	if nest_id == "royal" and _current_floor == 1:
		_spawn_royal_guest_and_trophy()
		_sync_interior_companion()
		_refresh_nest_controls_ui()
		_update_lighting()


func _on_year_ended(_completed_year: int) -> void:
	if nest_id == "royal" and _current_floor == 1:
		_spawn_royal_guest_and_trophy()
		_update_lighting()


func _on_nest_guest_hosted(_species_id: String) -> void:
	if _nest_guest_npc != null and is_instance_valid(_nest_guest_npc):
		_nest_guest_npc.tea_served = true
		if _nest_guest_npc._tea_badge != null:
			_nest_guest_npc._tea_badge.visible = false
	_refresh_nest_controls_ui()


func _on_nest_guest_invited(species_id: String) -> void:
	_refresh_nest_controls_ui()
	if nest_id != "royal":
		return
	var gname: String = _resolve_invite_guest_label(species_id)
	if _current_floor == 1:
		_spawn_royal_guest_and_trophy()
		_sync_interior_companion()
		AudioSystem.play_call_reply()
		if not (species_id in ["larn", "otsi", "swamp_master"]):
			AudioSystem.play_chirp(species_id)
		_spawn_burst(NEST_GUEST_POS + Vector2(0.0, -14.0), Color(1.0, 0.96, 0.86, 0.92))
		_spawn_burst(NEST_GUEST_POS + Vector2(0.0, -22.0), Color(1.0, 0.88, 0.46, 0.94))
		if _nest_guest_npc != null and is_instance_valid(_nest_guest_npc):
			_nest_guest_npc.play_arrival_welcome()
		EventBus.toast_message.emit("Гость пришёл на чай: %s! Подойди и нажми [E]." % gname)
	else:
		AudioSystem.play_flute_melody([659.25, 783.99, 987.77], 0.08)
		EventBus.toast_message.emit("%s ждёт тебя на чаепитие на 1-м этаже у очага!" % gname)


func _on_wall_photo_changed(_entry: Dictionary) -> void:
	if _wall_photo_frame != null and is_instance_valid(_wall_photo_frame):
		_wall_photo_frame.refresh_photo()
		_spawn_burst(NEST_WALL_PHOTO_POS, Color(1.0, 0.92, 0.56, 0.95))


func _get_treat_signature() -> String:
	var t: Dictionary = FluffSystem.nest_treat_table
	if t.is_empty() or int(t.get("servings", 0)) <= 0:
		return ""
	return "%s|%s|%d|%d" % [
		str(t.get("item_id", "")),
		str(t.get("title", "")),
		int(t.get("stars", 1)),
		int(t.get("placed_day", 0)),
	]


func _on_nest_treat_table_changed() -> void:
	var prev_sig: String = _last_treat_sig
	var new_sig: String = _get_treat_signature()
	if nest_id != "royal" or _current_floor != 1:
		_last_treat_sig = new_sig
		return
	var freshly_placed: bool = (not new_sig.is_empty()) and (new_sig != prev_sig)
	_spawn_royal_treat_table()
	_update_lighting()
	if freshly_placed:
		_spawn_burst(NEST_TREAT_TABLE_POS + Vector2(0.0, -18.0), Color(1.0, 0.90, 0.44, 0.96))
		if _nest_guest_npc != null and is_instance_valid(_nest_guest_npc):
			_nest_guest_npc.react_to_fresh_treat()
	if player != null and player.has_method("_refresh_prompt"):
		player.call_deferred("_refresh_prompt")


func _on_world_weather_changed(_weather_id: String) -> void:
	for win: NestWeatherWindow in _weather_windows:
		if is_instance_valid(win):
			win.queue_redraw()
	_update_lighting()


func _on_world_season_changed(_season_id: String) -> void:
	for win: NestWeatherWindow in _weather_windows:
		if is_instance_valid(win):
			win.queue_redraw()
	_update_lighting()


func _on_game_loaded() -> void:
	if nest_id == "royal":
		_apply_nest_theme()
		if _current_floor == 1:
			_spawn_royal_guest_and_trophy()
			_spawn_royal_treat_table()
			if _wall_photo_frame != null and is_instance_valid(_wall_photo_frame):
				_wall_photo_frame.refresh_photo()
			_sync_interior_companion()
		_refresh_nest_controls_ui()
		_update_lighting()


func _on_modal_changed(b: bool) -> void:
	_ui_locked = b
	if b:
		_close_nest_popovers()
	_sync_nest_controls_visibility()


func _on_dialogue_requested(_dialogue_id: String, _npc_ref: Node) -> void:
	_dialogue_open = true
	_close_nest_popovers()
	_sync_nest_controls_visibility()


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	_sync_nest_controls_visibility()


func _on_zoom_delta(d: float) -> void:
	_user_zoom_overridden = true
	_apply_zoom(_zoom_level + d)


func _load_interiors_data() -> Dictionary:
	if not FileAccess.file_exists(INTERIORS_JSON):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INTERIORS_JSON))
	if typeof(parsed) == TYPE_DICTIONARY:
		var dict := parsed as Dictionary
		if dict.has("interiors") and typeof(dict.get("interiors")) == TYPE_DICTIONARY:
			return dict.get("interiors", {})
		return dict
	return {}


func _load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	if _fallback_tex_cache.has(path):
		return _fallback_tex_cache[path] as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			var itex := ImageTexture.create_from_image(img)
			_fallback_tex_cache[path] = itex
			return itex
	return null


func _apply_room_texture(tex: Texture2D) -> void:
	if _room_sprite == null or tex == null:
		return
	_room_sprite.texture = tex
	var sz: Vector2 = tex.get_size()
	if sz.x > 0.0 and sz.y > 0.0:
		_room_sprite.scale = Vector2(ROOM_WORLD_W / sz.x, ROOM_WORLD_H / sz.y)
		_room_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if sz.x > 340.0 else CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		_room_sprite.scale = Vector2.ONE
		_room_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _sync_door_arch_modulate() -> void:
	if _door_arch_fg != null and is_instance_valid(_door_arch_fg) and _room_sprite != null and is_instance_valid(_room_sprite):
		_door_arch_fg.modulate = _room_sprite.modulate


func _update_door_arch_overlay(room_file: String, has_exit: bool) -> void:
	if _door_arch_fg == null or not is_instance_valid(_door_arch_fg):
		return
	if not has_exit:
		_door_arch_fg.visible = false
		return
	if room_file == "nest_interior_base.png":
		var nest_arch_tex: Texture2D = _load_texture_safe(PATH_NEST_ARCH_FG)
		if nest_arch_tex != null:
			_door_arch_fg.texture = nest_arch_tex
			_door_arch_fg.position = Vector2(132.0, 140.0)
			_door_arch_fg.scale = Vector2(1.0, 1.0)
			_door_arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_door_arch_fg.visible = true
		else:
			_door_arch_fg.visible = false
	elif room_file in RECT_GROUND_ROOM_SPRITES:
		var cottage_arch_tex: Texture2D = _load_texture_safe(PATH_COTTAGE_ARCH_FG)
		if cottage_arch_tex != null:
			_door_arch_fg.texture = cottage_arch_tex
			_door_arch_fg.position = Vector2(126.0, 148.0)
			_door_arch_fg.scale = Vector2(0.5, 0.5)
			_door_arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			_door_arch_fg.visible = true
		else:
			_door_arch_fg.visible = false
	else:
		_door_arch_fg.visible = false
	_sync_door_arch_modulate()


func _build_room_backdrop(cfg: Dictionary) -> void:
	# Wide warm dark void behind the nest/cottage room silhouette
	var void_rect := Polygon2D.new()
	void_rect.z_index = -30
	void_rect.color = Color(0.07, 0.04, 0.03, 1.0)
	void_rect.polygon = PackedVector2Array([
		Vector2(-640, -480),
		Vector2(960, -480),
		Vector2(960, 720),
		Vector2(-640, 720),
	])
	_void_rect = void_rect
	add_child(void_rect)

	var room := Sprite2D.new()
	room.name = "NestRoomBase"
	room.centered = false
	room.z_index = -15
	var tint_hex := str(cfg.get("room_tint", "#FFFFFF"))
	_room_base_tint = Color.from_string(tint_hex, Color.WHITE)
	room.modulate = _room_base_tint
	_room_sprite = room
	add_child(room)

	var init_room_file: String = str(_all_floors.get("1", {}).get("room_sprite", cfg.get("room_sprite", "nest_interior_base.png")))
	_current_room_file = init_room_file
	var init_tex: Texture2D = _load_texture_safe("%s%s" % [INT_DIR, init_room_file])
	if init_tex == null:
		init_tex = _load_texture_safe("%snest_interior_base.png" % INT_DIR)
	_apply_room_texture(init_tex)
	_sync_void_rect_color()

	# Walk-under south doorway arch foreground overlay (z_index = 8 ABOVE PlayerPopushok in _ysort, BELOW Lighting/UI CanvasLayers)
	var arch_fg := Sprite2D.new()
	arch_fg.name = "NestDoorArchForeground"
	arch_fg.centered = false
	arch_fg.z_index = 8
	arch_fg.visible = false
	arch_fg.modulate = _room_base_tint
	_door_arch_fg = arch_fg
	add_child(arch_fg)


func _build_lullaby_overlay() -> void:
	_lullaby_layer = CanvasLayer.new()
	_lullaby_layer.layer = 35
	_lullaby_layer.name = "NestTransitionOverlay"
	add_child(_lullaby_layer)

	_lullaby_rect = ColorRect.new()
	_lullaby_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lullaby_rect.color = Color(0.05, 0.04, 0.11, 0.0)
	_lullaby_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lullaby_layer.add_child(_lullaby_rect)

	_lullaby_lbl = PopuhovoTheme.make_label("", 24, Color("#F8EFE0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_lullaby_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_lullaby_lbl.offset_left = -360
	_lullaby_lbl.offset_right = 360
	_lullaby_lbl.offset_top = -60
	_lullaby_lbl.offset_bottom = 60
	_lullaby_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lullaby_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lullaby_lbl.modulate.a = 0.0
	_lullaby_layer.add_child(_lullaby_lbl)


func _resolve_invite_guest_label(species_id: String) -> String:
	for spec: Dictionary in NEST_INVITE_GUESTS:
		if str(spec.get("id", "")) == species_id:
			return str(spec.get("name", species_id))
	var pdef: Dictionary = DataRegistry.get_popushok(species_id)
	var nkey: String = str(pdef.get("name_key", ""))
	if not nkey.is_empty():
		var loc_n: String = DataRegistry.loc(nkey)
		if loc_n != nkey and not loc_n.is_empty():
			return loc_n
	return species_id


func _build_nest_controls_hud() -> void:
	_nest_hud_layer = CanvasLayer.new()
	_nest_hud_layer.layer = 9
	_nest_hud_layer.name = "NestCozyControlsLayer"
	add_child(_nest_hud_layer)

	_nest_hud_root = Control.new()
	_nest_hud_root.name = "NestCozyControlsRoot"
	_nest_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_nest_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nest_hud_layer.add_child(_nest_hud_root)

	# Compact bottom-left action pill bar tucked cleanly in the outer nest margin above the hotbar
	var btn_row := HBoxContainer.new()
	btn_row.name = "NestCozyMiniBar"
	btn_row.anchor_left = 0.0
	btn_row.anchor_right = 0.0
	btn_row.anchor_top = 1.0
	btn_row.anchor_bottom = 1.0
	btn_row.offset_left = 14.0
	btn_row.offset_top = -170.0
	btn_row.offset_right = 352.0
	btn_row.offset_bottom = -132.0
	btn_row.add_theme_constant_override("separation", 6)
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nest_hud_root.add_child(btn_row)

	_guest_btn = PopuhovoTheme.make_hud_pill_button(
		"Позвать в гости",
		ICON_NEST_GUEST_TEA_PATH,
		13,
		Vector2(160.0, 36.0),
		false,
		10
	)
	_guest_btn.tooltip_text = "Пригласить друга на чаепитие в гнёздышко"
	_guest_btn.pressed.connect(_toggle_guest_popover)
	btn_row.add_child(_guest_btn)

	_theme_btn = PopuhovoTheme.make_hud_pill_button(
		"Обои и уют",
		ICON_NEST_THEME_PATH,
		13,
		Vector2(138.0, 36.0),
		true,
		10
	)
	_theme_btn.tooltip_text = "Сменить стиль обоев, гирлянд и уюта комнаты"
	_theme_btn.pressed.connect(_toggle_theme_popover)
	btn_row.add_child(_theme_btn)

	# Popover 1: Compact wooden-parchment Guest Picker (8 beloved friends)
	_guest_popover = PanelContainer.new()
	_guest_popover.name = "NestGuestPickerPopover"
	_guest_popover.visible = false
	_guest_popover.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_guest_popover.mouse_filter = Control.MOUSE_FILTER_STOP
	_guest_popover.anchor_left = 0.0
	_guest_popover.anchor_right = 0.0
	_guest_popover.anchor_top = 1.0
	_guest_popover.anchor_bottom = 1.0
	_guest_popover.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_guest_popover.offset_left = 14.0
	_guest_popover.offset_top = -422.0
	_guest_popover.offset_right = 382.0
	_guest_popover.offset_bottom = -176.0
	_guest_popover.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(16, 12))
	_nest_hud_root.add_child(_guest_popover)

	var g_vbox := VBoxContainer.new()
	g_vbox.add_theme_constant_override("separation", 6)
	_guest_popover.add_child(g_vbox)

	var g_head := HBoxContainer.new()
	g_head.add_theme_constant_override("separation", 6)
	g_vbox.add_child(g_head)

	var g_title := PopuhovoTheme.make_label(
		"Позвать гостя на чай",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	g_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_head.add_child(g_title)

	var g_close := PopuhovoTheme.make_hud_pill_button("×", "", 14, Vector2(28.0, 26.0), true, 4)
	g_close.tooltip_text = "Закрыть список гостей"
	g_close.pressed.connect(_close_nest_popovers)
	g_head.add_child(g_close)

	var g_grid := GridContainer.new()
	g_grid.columns = 2
	g_grid.add_theme_constant_override("h_separation", 6)
	g_grid.add_theme_constant_override("v_separation", 6)
	g_vbox.add_child(g_grid)

	_guest_item_btns.clear()
	for spec: Dictionary in NEST_INVITE_GUESTS:
		var sp_id: String = str(spec.get("id", ""))
		var sp_name: String = str(spec.get("name", sp_id))
		var ppath: String = PopuhovoTheme.get_portrait_path(sp_id)
		var gbtn := PopuhovoTheme.make_hud_pill_button(
			sp_name,
			ppath,
			12,
			Vector2(146.0, 34.0),
			false,
			7,
			true
		)
		gbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if gbtn.has_meta("pill_icon"):
			var ico_v: Variant = gbtn.get_meta("pill_icon")
			if ico_v is TextureRect:
				(ico_v as TextureRect).custom_minimum_size = Vector2(22.0, 22.0)
		var captured_id: String = sp_id
		gbtn.pressed.connect(func() -> void:
			_close_nest_popovers()
			FluffSystem.invite_nest_guest(captured_id)
		)
		g_grid.add_child(gbtn)
		_guest_item_btns[sp_id] = gbtn

	# Popover 2: Compact wooden-parchment Room Theme Swatch Strip
	_theme_popover = PanelContainer.new()
	_theme_popover.name = "NestThemeSwatchPopover"
	_theme_popover.visible = false
	_theme_popover.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_theme_popover.mouse_filter = Control.MOUSE_FILTER_STOP
	_theme_popover.anchor_left = 0.0
	_theme_popover.anchor_right = 0.0
	_theme_popover.anchor_top = 1.0
	_theme_popover.anchor_bottom = 1.0
	_theme_popover.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_theme_popover.offset_left = 14.0
	_theme_popover.offset_top = -428.0
	_theme_popover.offset_right = 374.0
	_theme_popover.offset_bottom = -176.0
	_theme_popover.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(16, 12))
	_nest_hud_root.add_child(_theme_popover)

	var t_vbox := VBoxContainer.new()
	t_vbox.add_theme_constant_override("separation", 6)
	_theme_popover.add_child(t_vbox)

	var t_head := HBoxContainer.new()
	t_head.add_theme_constant_override("separation", 6)
	t_vbox.add_child(t_head)

	var t_title := PopuhovoTheme.make_label(
		"Уют и обои комнаты",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	t_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_head.add_child(t_title)

	var t_close := PopuhovoTheme.make_hud_pill_button("×", "", 14, Vector2(28.0, 26.0), true, 4)
	t_close.tooltip_text = "Закрыть выбор обоев"
	t_close.pressed.connect(_close_nest_popovers)
	t_head.add_child(t_close)

	_theme_item_btns.clear()
	_theme_name_lbls.clear()
	_theme_active_lbls.clear()
	for tdef: Dictionary in FluffSystem.NEST_THEMES:
		var tid: String = str(tdef.get("id", "classic_oak"))
		var tname: String = str(tdef.get("name", tid))
		var tdesc: String = str(tdef.get("desc", ""))
		var sw_v: Variant = tdef.get("swatch", Color("#d69a5c"))
		var sw_col: Color = sw_v as Color if sw_v is Color else Color("#d69a5c")

		var tbtn := Button.new()
		tbtn.text = ""
		tbtn.custom_minimum_size = Vector2(286.0, 36.0)
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.tooltip_text = tdesc
		tbtn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
		tbtn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
		tbtn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))

		var t_mc := MarginContainer.new()
		t_mc.set_anchors_preset(Control.PRESET_FULL_RECT)
		t_mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_mc.add_theme_constant_override("margin_left", 9)
		t_mc.add_theme_constant_override("margin_right", 10)
		t_mc.add_theme_constant_override("margin_top", 5)
		t_mc.add_theme_constant_override("margin_bottom", 5)
		tbtn.add_child(t_mc)

		var t_row := HBoxContainer.new()
		t_row.add_theme_constant_override("separation", 8)
		t_row.alignment = BoxContainer.ALIGNMENT_CENTER
		t_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_mc.add_child(t_row)

		var sw_panel := Panel.new()
		sw_panel.custom_minimum_size = Vector2(18.0, 18.0)
		sw_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sw_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sw_sb := StyleBoxFlat.new()
		sw_sb.bg_color = sw_col
		sw_sb.border_color = Color("#3D2212")
		sw_sb.set_border_width_all(2)
		sw_sb.set_corner_radius_all(4)
		sw_panel.add_theme_stylebox_override("panel", sw_sb)
		t_row.add_child(sw_panel)

		var name_lbl := PopuhovoTheme.make_label(tname, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_row.add_child(name_lbl)

		var act_lbl := PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		act_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_row.add_child(act_lbl)

		var captured_tid: String = tid
		var captured_tname: String = tname
		tbtn.pressed.connect(func() -> void:
			AudioSystem.play_flute_note(880.0, 0.16, 0.10)
			if FluffSystem.set_nest_theme(captured_tid):
				_spawn_burst(Vector2(160.0, 108.0), sw_col.lightened(0.25))
				EventBus.toast_message.emit("Уют комнаты обновлён: %s" % captured_tname)
			_refresh_nest_controls_ui()
		)
		t_vbox.add_child(tbtn)
		_theme_item_btns[tid] = tbtn
		_theme_name_lbls[tid] = name_lbl
		_theme_active_lbls[tid] = act_lbl


func _toggle_guest_popover() -> void:
	if _guest_popover == null:
		return
	var next_vis: bool = not _guest_popover.visible
	_close_nest_popovers()
	_guest_popover.visible = next_vis
	if next_vis:
		_refresh_nest_controls_ui()


func _toggle_theme_popover() -> void:
	if _theme_popover == null:
		return
	var next_vis: bool = not _theme_popover.visible
	_close_nest_popovers()
	_theme_popover.visible = next_vis
	if next_vis:
		_refresh_nest_controls_ui()


func _close_nest_popovers() -> void:
	if _guest_popover != null:
		_guest_popover.visible = false
	if _theme_popover != null:
		_theme_popover.visible = false


func _sync_nest_controls_visibility() -> void:
	if _nest_hud_root == null:
		return
	var show_hud: bool = (nest_id == "royal") and (not _ui_locked) and (not _dialogue_open) and (not _busy)
	_nest_hud_root.visible = show_hud
	if not show_hud:
		_close_nest_popovers()


func _refresh_nest_controls_ui() -> void:
	var active_guest: String = FluffSystem.get_today_nest_guest() if FluffSystem.has_method("get_today_nest_guest") else ""
	for sp_key in _guest_item_btns.keys():
		var sp_id: String = str(sp_key)
		var btn_v: Variant = _guest_item_btns[sp_key]
		if not (btn_v is Button):
			continue
		var btn: Button = btn_v as Button
		var is_cur: bool = (sp_id == active_guest)
		if is_cur:
			btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
			btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
			btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
		else:
			btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
			btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
			btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		if btn.has_meta("pill_label"):
			var lbl_v: Variant = btn.get_meta("pill_label")
			if lbl_v is Label:
				var lbl: Label = lbl_v as Label
				lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_cur else PopuhovoTheme.INK_DARK)
				lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.90) if is_cur else Color(1.0, 0.96, 0.86, 0.45))

	var active_theme: String = FluffSystem.nest_theme
	for tkey in _theme_item_btns.keys():
		var tid: String = str(tkey)
		var tbtn_v: Variant = _theme_item_btns[tkey]
		var is_cur_t: bool = (tid == active_theme)
		if tbtn_v is Button:
			var tb: Button = tbtn_v as Button
			if is_cur_t:
				tb.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
				tb.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
				tb.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
			else:
				tb.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
				tb.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
				tb.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		if _theme_active_lbls.has(tkey):
			var al_v: Variant = _theme_active_lbls[tkey]
			if al_v is Label:
				var al: Label = al_v as Label
				al.text = "Активно" if is_cur_t else ""
				al.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_cur_t else PopuhovoTheme.INK_MUTED)
		if _theme_name_lbls.has(tkey):
			var nl_v: Variant = _theme_name_lbls[tkey]
			if nl_v is Label:
				var nl: Label = nl_v as Label
				nl.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT if is_cur_t else PopuhovoTheme.INK_DARK)
				nl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.90) if is_cur_t else Color(1.0, 0.96, 0.86, 0.45))
				nl.add_theme_constant_override("outline_size", 1)


func _build_room_bounds(room_shape: String = "round") -> void:
	if _room_bounds == null or not is_instance_valid(_room_bounds):
		_room_bounds = StaticBody2D.new()
		_room_bounds.name = "RoomBounds"
		_room_bounds.collision_layer = 9
		_room_bounds.collision_mask = 0
		add_child(_room_bounds)
	else:
		for c in _room_bounds.get_children():
			_room_bounds.remove_child(c)
			c.queue_free()

	_current_room_shape = room_shape
	var rects: Array[Rect2] = []
	if room_shape == "rect":
		# Crisp rectangular perimeter walls matching cottage/salon/bakery/burrow bases
		rects = [
			Rect2(34, 48, 252, 34),    # Back wall
			Rect2(34, 78, 16, 98),     # Left wall
			Rect2(270, 78, 16, 98),    # Right wall
			Rect2(50, 166, 92, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 92, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	elif room_shape == "octagon":
		# Octagonal conservatory walls with 4 chamfered diagonal corner bolsters
		rects = [
			Rect2(34, 48, 252, 34),    # Back wall
			Rect2(34, 78, 16, 98),     # Left wall
			Rect2(270, 78, 16, 98),    # Right wall
			Rect2(46, 76, 18, 14),     # Top-left chamfer bolster
			Rect2(256, 76, 18, 14),    # Top-right chamfer bolster
			Rect2(46, 152, 20, 14),    # Bottom-left chamfer bolster
			Rect2(254, 152, 20, 14),   # Bottom-right chamfer bolster
			Rect2(50, 166, 92, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 92, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	else:
		# Tight inner perimeter walls + curved corner bolsters matching the 320x224 rounded room,
		# leaving a clear center doorway path [144..176, 160..192]
		rects = [
			Rect2(36, 48, 248, 34),    # Back straw wall
			Rect2(36, 78, 16, 94),     # Left wall
			Rect2(268, 78, 16, 94),    # Right wall
			Rect2(44, 74, 24, 18),     # Top-left curved curve bolster
			Rect2(252, 74, 24, 18),    # Top-right curved bolster
			Rect2(44, 154, 30, 18),    # Bottom-left curve bolster
			Rect2(246, 154, 30, 18),   # Bottom-right curve bolster
			Rect2(52, 166, 90, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 90, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	for rect: Rect2 in rects:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.position + rect.size * 0.5
		_room_bounds.add_child(col)

	_doorway_stopper = CollisionShape2D.new()
	var door_shape := RectangleShape2D.new()
	door_shape.size = Vector2(36.0, 22.0)
	_doorway_stopper.shape = door_shape
	_doorway_stopper.position = Vector2(160.0, 177.0)
	_doorway_stopper.set_deferred("disabled", _current_floor == 1)
	_room_bounds.add_child(_doorway_stopper)


func _rebuild_decor_lights() -> void:
	_decor_lights.clear()
	for tl: Array in _trophy_lights:
		_decor_lights.append(tl)
	for fl: Array in _furniture_lights:
		_decor_lights.append(fl)
	for al: Array in _annual_trophy_lights:
		_decor_lights.append(al)
	for ttl: Array in _treat_table_lights:
		_decor_lights.append(ttl)


func _clear_decor_nodes() -> void:
	for dn in _decor_nodes:
		if is_instance_valid(dn):
			if dn.get_parent() != null:
				dn.get_parent().remove_child(dn)
			dn.queue_free()
	_decor_nodes.clear()
	_trophy_lights.clear()
	_rebuild_decor_lights()


func _clear_furniture_nodes() -> void:
	for fn in _furniture_nodes:
		if is_instance_valid(fn):
			if fn.get_parent() != null:
				fn.get_parent().remove_child(fn)
			fn.queue_free()
	_furniture_nodes.clear()
	_furniture_lights.clear()
	_rebuild_decor_lights()


func _clear_floor_nodes() -> void:
	_clear_decor_nodes()
	_clear_furniture_nodes()
	for n in _floor_nodes:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	_floor_nodes.clear()
	_floor_rug_node = null
	_floor_rug_base_tint = Color.WHITE
	_weather_windows.clear()
	_live_hearth_fx = null
	_wall_photo_frame = null
	_theme_garland_node = null
	_rug_accent_border = null
	_gnezdyuh_npc = null
	_snezhinka_npc = null
	_companion_npc = null
	_nest_guest_npc = null
	_treat_table_node = null
	_annual_trophy_node = null
	_annual_trophy_lights.clear()
	_treat_table_lights.clear()
	_rebuild_decor_lights()
	_hearth_pos = Vector2(160.0, 95.0)
	_mirror_pos = Vector2.ZERO
	_tunnel_pos = Vector2.ZERO
	_lamp_pos = Vector2.ZERO
	_lamp_particles = null
	_lamp_sprite = null
	_bed_pos = Vector2.ZERO
	_in_bed = false
	_bed_rest_accum = 0.0
	if player != null:
		player.set_bed_mode(false)
		if player.visual != null:
			player.visual.set_sleeping(false)
	EventBus.interact_prompt_changed.emit("")


func _build_floor(floor_idx: int, spawn_pos: Vector2, show_floor_only: bool = true) -> void:
	_clear_floor_nodes()
	_current_floor = floor_idx
	var fkey := str(floor_idx)
	if not _all_floors.has(fkey):
		fkey = "1"
		_current_floor = 1
	var fcfg: Dictionary = _all_floors.get(fkey, {})

	var has_exit: bool = (_current_floor == 1)
	var was_rect: bool = _is_rect_room()
	var room_file: String = str(fcfg.get("room_sprite", "nest_interior_base.png"))
	_current_room_file = room_file
	if _room_sprite != null:
		var room_tex: Texture2D = _load_texture_safe("%s%s" % [INT_DIR, room_file])
		if room_tex != null:
			_apply_room_texture(room_tex)
		var base_tint := str(_nest_cfg.get("room_tint", "#FFFFFF"))
		var tint_hex := str(fcfg.get("room_tint", base_tint))
		_room_base_tint = Color.from_string(tint_hex, Color.WHITE)
		_room_sprite.modulate = _room_base_tint

	_update_door_arch_overlay(room_file, has_exit)

	var room_shape := str(fcfg.get("room_shape", _nest_cfg.get("room_shape", "round")))
	if room_shape != _current_room_shape:
		_build_room_bounds(room_shape)

	_sync_void_rect_color()

	if _doorway_stopper != null:
		_doorway_stopper.set_deferred("disabled", has_exit)

	if _exit_node != null:
		_exit_node.set_active(has_exit)

	_spawn_props(fcfg)
	_spawn_nest_atmosphere(room_file)
	_apply_nest_theme()
	_spawn_royal_decor(_current_floor)
	_spawn_royal_furniture(_current_floor)
	_spawn_interior_npcs()
	_spawn_royal_guest_and_trophy()
	_spawn_royal_treat_table()
	if player != null:
		var safe_spawn: Vector2 = spawn_pos
		if has_exit and room_file in RECT_GROUND_ROOM_SPRITES and safe_spawn.y > 154.0:
			safe_spawn.y = 152.0
		player.position = safe_spawn
	var now_rect: bool = _is_rect_room()
	if was_rect and not now_rect and not _user_zoom_overridden:
		_apply_zoom(3.2)
	else:
		_apply_zoom(_zoom_level)
	_sync_interior_companion()
	if AudioSystem.is_music_box_playing() and _music_box_fx_floor == _current_floor:
		_set_music_box_fx(true, _music_box_fx_pos)
	else:
		_music_box_fx = null
	_sync_nest_controls_visibility()
	_refresh_nest_controls_ui()

	var fname := DataRegistry.loc(str(fcfg.get("name_key", "FLOOR_1")))
	var msg := "%s — %s" % [_nest_title, fname] if not show_floor_only else "%s: %s" % [_nest_title, fname]
	EventBus.toast_message.emit(msg)


func _spawn_nest_atmosphere(room_file: String) -> void:
	# 1. Live weather-synced arched windows aligned cleanly to the round nest back wall windows
	if room_file == "nest_interior_base.png" or room_file == "nest_upper_base.png":
		var left_win := NestWeatherWindow.new()
		left_win.name = "NestWeatherWindow"
		left_win.position = NEST_LEFT_WINDOW_POS
		left_win.window_seed = 1
		left_win.is_right_window = false
		left_win.z_index = -12
		add_child(left_win)
		_floor_nodes.append(left_win)
		_weather_windows.append(left_win)

		var right_win := NestWeatherWindow.new()
		right_win.name = "NestWeatherWindowRight"
		right_win.position = NEST_RIGHT_WINDOW_POS
		right_win.window_seed = 2
		right_win.is_right_window = true
		right_win.z_index = -12
		add_child(right_win)
		_floor_nodes.append(right_win)
		_weather_windows.append(right_win)

	if nest_id != "royal":
		return

	# 2. Room-theme hanging wall garlands / fairy lights & woven rug accent border (floors 1 & 2)
	if _current_floor == 1 or _current_floor == 2:
		var garland := NestThemeGarlandNode.new()
		garland.name = "NestThemeGarlands"
		garland.theme_id = FluffSystem.nest_theme
		garland.z_index = -11
		add_child(garland)
		_floor_nodes.append(garland)
		_theme_garland_node = garland

		if _floor_rug_node != null and is_instance_valid(_floor_rug_node):
			var rug_border := NestRugAccentBorder.new()
			rug_border.name = "NestRugAccentBorder"
			rug_border.theme_id = FluffSystem.nest_theme
			rug_border.position = (_floor_rug_node as Node2D).position if _floor_rug_node is Node2D else Vector2(157.0, 118.0)
			if _floor_rug_node is Sprite2D:
				var r_spr: Sprite2D = _floor_rug_node as Sprite2D
				if r_spr.texture != null:
					rug_border.half_w = float(r_spr.texture.get_width()) * 0.5
					rug_border.half_h = float(r_spr.texture.get_height()) * 0.5
			rug_border.z_index = -13
			add_child(rug_border)
			_floor_nodes.append(rug_border)
			_rug_accent_border = rug_border

	# 3. Carved wooden wall photo frame on the upper-right wall of Royal Nest Floor 1
	if _current_floor == 1:
		var photo_frame := NestWallPhotoFrame.new()
		photo_frame.owner_scene = self
		photo_frame.position = NEST_WALL_PHOTO_POS
		photo_frame.z_index = -12
		add_child(photo_frame)
		_floor_nodes.append(photo_frame)
		_wall_photo_frame = photo_frame


func _spawn_interior_npcs() -> void:
	if nest_id != "kindergarten" or _current_floor != 1:
		return
	var g := NpcPopushok.new()
	g.name = "Npc_gnezdyuh"
	g.species_id = "gnezdyuh"
	g.dialogue_id = "gnezdyuh_kindergarten_greet"
	g.position = Vector2(142.0, 138.0)
	_ysort.add_child(g)
	_floor_nodes.append(g)
	_gnezdyuh_npc = g
	if g.visual != null:
		g.visual.set_facing(1.0)

	if FluffSystem.is_snezhinka_with_gnezdyuh():
		var sn := NpcPopushok.new()
		sn.name = "Npc_snezhinka_nursery"
		sn.species_id = "snezhik"
		sn.dialogue_id = "trepuh_clean"
		sn.is_washed = true
		sn.position = Vector2(120.0, 142.0)
		_ysort.add_child(sn)
		_floor_nodes.append(sn)
		_snezhinka_npc = sn
		if sn.visual != null:
			sn.visual.set_facing(1.0)
	elif FluffSystem.story_stage == 3:
		var sn := NpcPopushok.new()
		sn.name = "Npc_snezhinka_nursery"
		sn.species_id = "snezhik"
		sn.dialogue_id = "trepuh_clean"
		sn.is_washed = true
		sn.position = Vector2(176.0, 152.0)
		_ysort.add_child(sn)
		_floor_nodes.append(sn)
		_snezhinka_npc = sn
		if sn.visual != null:
			sn.visual.set_facing(-1.0)
		call_deferred("_play_snezhinka_arrival_cutscene")


func _should_show_annual_trophy() -> bool:
	if nest_id != "royal" or _current_floor != 1:
		return false
	if FluffSystem.is_nest_decor_placed("annual_year_trophy") or FluffSystem.is_nest_decor_unlocked("annual_year_trophy"):
		return true
	if FluffSystem.yearly_chronicles.size() > 0:
		return true
	return false


func _spawn_royal_guest_and_trophy() -> void:
	if _nest_guest_npc != null and is_instance_valid(_nest_guest_npc):
		_floor_nodes.erase(_nest_guest_npc)
		if _nest_guest_npc.get_parent() != null:
			_nest_guest_npc.get_parent().remove_child(_nest_guest_npc)
		_nest_guest_npc.queue_free()
	_nest_guest_npc = null

	if _annual_trophy_node != null and is_instance_valid(_annual_trophy_node):
		_floor_nodes.erase(_annual_trophy_node)
		if _annual_trophy_node.get_parent() != null:
			_annual_trophy_node.get_parent().remove_child(_annual_trophy_node)
		_annual_trophy_node.queue_free()
	_annual_trophy_node = null
	_annual_trophy_lights.clear()

	if nest_id != "royal" or _current_floor != 1 or _ysort == null:
		_rebuild_decor_lights()
		return

	# 1. Live Visiting Friend inside Royal Nest (Pillar 5)
	if FluffSystem.has_method("get_today_nest_guest"):
		var raw_guest: Variant = FluffSystem.call("get_today_nest_guest")
		var gdict: Dictionary = {}
		if raw_guest is String:
			var sp_id: String = str(raw_guest)
			if not sp_id.is_empty():
				var served_now: bool = FluffSystem.is_today_nest_guest_served() if FluffSystem.has_method("is_today_nest_guest_served") else false
				gdict = {"species_id": sp_id, "tea_served": served_now}
		elif typeof(raw_guest) == TYPE_DICTIONARY:
			gdict = raw_guest as Dictionary
		var gid: String = str(gdict.get("species_id", gdict.get("id", gdict.get("guest_id", ""))))
		if not gid.is_empty():
			var guest_npc := NestGuestNpc.new()
			guest_npc.setup(gdict, self)
			guest_npc.position = NEST_GUEST_POS
			_ysort.add_child(guest_npc)
			_floor_nodes.append(guest_npc)
			_nest_guest_npc = guest_npc

	# 2. Annual Golden Trophy pedestal on floor 1 (Pillar 7)
	if _should_show_annual_trophy():
		var trophy := AnnualTrophyPedestal.new()
		trophy.owner_scene = self
		trophy.position = ANNUAL_TROPHY_POS
		_ysort.add_child(trophy)
		_floor_nodes.append(trophy)
		_annual_trophy_node = trophy
		_annual_trophy_lights.append([
			ANNUAL_TROPHY_POS + Vector2(0.0, -16.0),
			50.0,
			0.82,
			Vector4(1.0, 0.88, 0.44, 1.0),
		])

	_rebuild_decor_lights()


func _spawn_royal_treat_table() -> void:
	_last_treat_sig = _get_treat_signature()
	_treat_table_lights.clear()
	var has_treat: bool = (
		nest_id == "royal"
		and _current_floor == 1
		and _ysort != null
		and not FluffSystem.nest_treat_table.is_empty()
		and int(FluffSystem.nest_treat_table.get("servings", 0)) > 0
	)
	if not has_treat:
		if _treat_table_node != null and is_instance_valid(_treat_table_node):
			if _treat_table_node._area != null:
				_treat_table_node._area.set_deferred("monitorable", false)
			_floor_nodes.erase(_treat_table_node)
			if _treat_table_node.get_parent() != null:
				_treat_table_node.get_parent().remove_child(_treat_table_node)
			_treat_table_node.queue_free()
		_treat_table_node = null
		_rebuild_decor_lights()
		return

	if _treat_table_node == null or not is_instance_valid(_treat_table_node):
		var display := NestTreatTableDisplay.new()
		display.owner_scene = self
		display.position = NEST_TREAT_TABLE_POS
		_ysort.add_child(display)
		_floor_nodes.append(display)
		_treat_table_node = display
	else:
		_treat_table_node.position = NEST_TREAT_TABLE_POS
		_treat_table_node.refresh_from_state()

	var stars: int = clampi(int(FluffSystem.nest_treat_table.get("stars", 1)), 1, 3)
	if stars >= 3:
		_treat_table_lights.append([
			NEST_TREAT_TABLE_POS + Vector2(0.0, -20.0),
			52.0,
			0.82,
			Vector4(1.0, 0.88, 0.44, 1.0),
		])
	elif stars == 2:
		_treat_table_lights.append([
			NEST_TREAT_TABLE_POS + Vector2(0.0, -20.0),
			38.0,
			0.56,
			Vector4(1.0, 0.90, 0.60, 1.0),
		])
	_rebuild_decor_lights()


func _sync_interior_companion() -> void:
	if _companion_npc != null and is_instance_valid(_companion_npc):
		_floor_nodes.erase(_companion_npc)
		_companion_npc.queue_free()
		_companion_npc = null
	var cid := FluffSystem.active_companion_id
	if cid.is_empty() or _ysort == null:
		return
	if _nest_guest_npc != null and is_instance_valid(_nest_guest_npc) and _nest_guest_npc.guest_id == cid:
		return
	if nest_id == "kindergarten" and _current_floor == 1:
		if cid == "gnezdyuh" and _gnezdyuh_npc != null:
			return
		if cid == "snezhik" and _snezhinka_npc != null:
			return
	var comp := NpcPopushok.new()
	comp.name = "Companion_%s" % cid
	comp.species_id = cid
	comp.dialogue_id = "gnezdyuh_sandbox_greet"
	comp.is_washed = true
	comp.is_following_player = true
	var ppos := player.position if player != null else Vector2(160.0, 148.0)
	comp.position = Vector2(clampf(ppos.x - 18.0, 62.0, 258.0), clampf(ppos.y + 2.0, 88.0, 160.0))
	_ysort.add_child(comp)
	_floor_nodes.append(comp)
	_companion_npc = comp


func _play_snezhinka_arrival_cutscene() -> void:
	if _gnezdyuh_npc == null or _snezhinka_npc == null or FluffSystem.story_stage != 3:
		return
	await get_tree().create_timer(0.32).timeout
	if not is_instance_valid(self) or not is_instance_valid(_snezhinka_npc) or not is_instance_valid(_gnezdyuh_npc):
		return
	var start_spot := _snezhinka_npc.position
	var safe_spot := Vector2(120.0, 142.0)
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		if not is_instance_valid(_snezhinka_npc):
			return
		var arc_y := -sin(p * PI) * 8.0
		_snezhinka_npc.position = start_spot.lerp(safe_spot, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if not is_instance_valid(self) or not is_instance_valid(_snezhinka_npc) or not is_instance_valid(_gnezdyuh_npc):
		return
	_snezhinka_npc.settle_at_home(safe_spot)
	if _snezhinka_npc.visual != null:
		_snezhinka_npc.visual.set_facing(1.0)
		_snezhinka_npc.visual.play_action("play", 1.1)
	FluffSystem.complete_snezhinka_escort()
	AudioSystem.play_celebrate_chord()
	_spawn_burst(Vector2(134.0, 126.0), Color(0.72, 0.94, 1.0, 0.96))
	if _gnezdyuh_npc.visual != null:
		_gnezdyuh_npc.visual.play_action("greet", 1.1)
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.95, _gnezdyuh_npc.global_position)
	EventBus.dialogue_requested.emit("snezhinka_arrived_gnezdyuh", _gnezdyuh_npc)


func _spawn_props(cfg: Dictionary) -> void:
	if cfg.has("rug_sprite"):
		var rug_path := "%s%s" % [INT_DIR, str(cfg.get("rug_sprite", ""))]
		var rtex: Texture2D = load(rug_path) if ResourceLoader.exists(rug_path) else null
		if rtex != null:
			var rug_sp := Sprite2D.new()
			rug_sp.texture = rtex
			rug_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rug_sp.position = Vector2(float(cfg.get("rug_x", 160.0)), float(cfg.get("rug_y", 124.0)))
			rug_sp.flip_h = bool(cfg.get("rug_flip_h", false))
			if cfg.has("rug_tint"):
				rug_sp.modulate = Color.from_string(str(cfg.get("rug_tint")), Color.WHITE)
			rug_sp.z_index = -13
			add_child(rug_sp)
			_floor_nodes.append(rug_sp)
			_floor_rug_node = rug_sp
			_floor_rug_base_tint = rug_sp.modulate
	elif cfg.has("rug") and typeof(cfg.get("rug")) == TYPE_DICTIONARY:
		var rcfg: Dictionary = cfg.get("rug", {})
		var rug := FloorRugDecor.new()
		rug.position = Vector2(float(rcfg.get("x", 160.0)), float(rcfg.get("y", 122.0)))
		rug.rx = float(rcfg.get("rx", 46.0))
		rug.ry = float(rcfg.get("ry", 26.0))
		rug.rug_style = str(rcfg.get("style", "royal_carpet"))
		rug.col_primary = Color.from_string(str(rcfg.get("primary", "#2B3E78")), Color("#2B3E78"))
		rug.col_secondary = Color.from_string(str(rcfg.get("secondary", "#41579A")), Color("#41579A"))
		rug.col_border = Color.from_string(str(rcfg.get("border", "#E5B94C")), Color("#E5B94C"))
		rug.col_accent = Color.from_string(str(rcfg.get("accent", "#FFF0A6")), Color("#FFF0A6"))
		rug.z_index = -13
		add_child(rug)
		_floor_nodes.append(rug)
		_floor_rug_node = rug
		_floor_rug_base_tint = rug.modulate

	for p_v in cfg.get("props", []):
		var p: Dictionary = p_v
		var sprite_name := str(p.get("sprite", "prop_hearth_kettle.png"))
		var sprite_path: String = sprite_name if sprite_name.begins_with("res://") else "%s%s" % [INT_DIR, sprite_name]
		var tex: Texture2D = load(sprite_path) as Texture2D if ResourceLoader.exists(sprite_path) else null
		if tex == null:
			continue

		var pos := Vector2(float(p["x"]), float(p["y"]))
		var decor_only := bool(p.get("decor_only", false))
		var is_hires_prop: bool = sprite_name in [
			"prop_royal_cushion_throne.png",
			"prop_spirit_totem_hearth.png",
			"prop_salon_vanity.png",
			"prop_burrow_root_study.png",
			"prop_pumpkin_tea_table.png",
			"prop_nursery_cradle_nest.png",
			"prop_greenhouse_berry_beds.png",
		]
		var sc := float(p.get("scale", 1.0)) * (0.5 if is_hires_prop else 1.0)
		if decor_only:
			var dec := Sprite2D.new()
			if sprite_name == "prop_wall_wreath.png":
				dec.name = "PropWallWreath"
			dec.texture = tex
			dec.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if is_hires_prop else CanvasItem.TEXTURE_FILTER_NEAREST
			dec.flip_h = bool(p.get("flip_h", false))
			dec.scale = Vector2(sc, sc)
			if p.has("tint"):
				dec.modulate = Color.from_string(str(p.get("tint")), Color.WHITE)
			dec.position = pos + Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
			dec.z_index = int(p.get("z_offset", -12))
			add_child(dec)
			_floor_nodes.append(dec)
			continue

		var act := str(p.get("action_override", p.get("action", "drink_tea")))
		if act == "drink_tea" or act == "bake_bakery_oven" or act == "admire_pumpkin_harvest" or act == "sip_pumpkin_tea" or act == "spirit_blessing":
			_hearth_pos = pos
		elif act == "watch_puhflix":
			_mirror_pos = pos
		elif act == "toggle_lamp":
			_lamp_pos = pos
		elif act == "enter_underground_dungeon":
			_tunnel_pos = pos
		elif act == "rest_bed" and _bed_pos == Vector2.ZERO:
			_bed_pos = pos

		var no_collision := bool(p.get("no_collision", false))
		var is_flat_floor_prop := sprite_name in ["prop_paw_slippers_rack.png", "prop_stairs_down.png", "prop_nursery_toys.png"]
		if not is_flat_floor_prop:
			var shadow := PropShadowOval.new()
			shadow.position = pos + Vector2(0.0, -2.0)
			shadow.rx = float(tex.get_width()) * sc * 0.44
			shadow.ry = 6.0
			shadow.z_index = -10
			add_child(shadow)
			_floor_nodes.append(shadow)

		var body: Node2D
		if no_collision:
			body = Node2D.new()
			body.position = pos
			if p.has("z_offset"):
				body.z_index = int(p.get("z_offset", -8))
		else:
			var sb := StaticBody2D.new()
			sb.position = pos
			sb.collision_layer = 1
			sb.collision_mask = 0
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(float(p.get("col_w", 30)), float(p.get("col_h", 14)))
			col.shape = shape
			col.position = Vector2(0.0, -shape.size.y * 0.5)
			sb.add_child(col)
			body = sb
			if sprite_name == "prop_stairs_down.png":
				body.z_index = -11
			elif p.has("z_offset"):
				body.z_index = int(p.get("z_offset", 0))

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if is_hires_prop else CanvasItem.TEXTURE_FILTER_NEAREST
		spr.flip_h = bool(p.get("flip_h", false))
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
		if act == "toggle_lamp":
			_lamp_sprite = spr
			spr.modulate = Color(1.0, 0.96, 0.84) if _lamp_lit else Color(0.68, 0.72, 0.86)
		elif p.has("tint"):
			spr.modulate = Color.from_string(str(p.get("tint")), Color.WHITE)
		body.add_child(spr)

		var inter := InteriorPropInteractable.new()
		inter.prompt_key = str(p.get("prompt_key", "PROMPT_TEA"))
		if nest_id == "stump_bakery":
			if act == "bake_bakery_oven":
				inter.prompt_text = "[E] Печка-дупло · Испечь торт и пироги"
			elif act == "knead_dough":
				inter.prompt_text = "[E] Стол для теста · Пекарня в дупле"
			elif act == "taste_jam":
				inter.prompt_text = "[E] Полка с баночками · Варенье и Сушка"
		inter.action = act
		inter.diary_id = str(p.get("diary_id", "nest_diary_%s" % nest_id))
		inter.target_floor = int(p.get("target_floor", 1))
		inter.spawn_pos = Vector2(float(p.get("spawn_x", 160)), float(p.get("spawn_y", 152)))
		inter.owner_scene = self
		inter.position = Vector2(0.0, 4.0)
		body.add_child(inter)

		# Cozy subtle steam / sparkle particles on hearth & magic mirror
		if act == "drink_tea":
			if sprite_name == "prop_hearth_kettle.png":
				var hearth_fx := NestLiveHearthFx.new()
				hearth_fx.name = "NestLiveHearthFx"
				hearth_fx.is_bakery_oven = false
				hearth_fx.z_index = 0
				body.add_child(hearth_fx)
				_live_hearth_fx = hearth_fx
				if nest_id == "kindergarten":
					var coffee_beacon := QuestBeacon.new()
					coffee_beacon.label_text = "Печка · Кофе [E]"
					coffee_beacon.base_y = -48.0
					coffee_beacon.only_when_arc = 2
					coffee_beacon.require_flag = "arc2_swamp_coffee_asked"
					coffee_beacon.hide_when_flag = "arc2_swamp_talked"
					coffee_beacon.hide_when_item = "mint_coffee"
					coffee_beacon.fill_color = Color(1.0, 0.88, 0.44, 0.98)
					coffee_beacon.glow_color = Color(0.72, 1.0, 0.78, 0.52)
					body.add_child(coffee_beacon)
			var steam := CPUParticles2D.new()
			steam.position = Vector2(-6.0, -34.0)
			steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			steam.emission_rect_extents = Vector2(5.0, 2.0)
			steam.amount = 6
			steam.lifetime = 1.4
			steam.gravity = Vector2(0.0, -10.0)
			steam.initial_velocity_min = 1.0
			steam.initial_velocity_max = 3.0
			steam.scale_amount_min = 1.0
			steam.scale_amount_max = 1.6
			steam.color = Color(1.0, 0.96, 0.88, 0.65)
			SparkleFx.style(steam, "steam")
			body.add_child(steam)
		elif act == "watch_puhflix":
			var glow := CPUParticles2D.new()
			glow.position = Vector2(0.0, -24.0)
			glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			glow.emission_sphere_radius = 9.0
			glow.amount = 5
			glow.lifetime = 1.5
			glow.gravity = Vector2(0.0, -3.0)
			glow.scale_amount_min = 0.8
			glow.scale_amount_max = 1.4
			glow.color = Color(0.68, 0.86, 1.0, 0.80)
			SparkleFx.style(glow, "orb")
			body.add_child(glow)
		elif act == "bake_bakery_oven":
			var oven_fx := NestLiveHearthFx.new()
			oven_fx.name = "NestLiveHearthFx"
			oven_fx.is_bakery_oven = true
			oven_fx.z_index = 0
			body.add_child(oven_fx)
			_live_hearth_fx = oven_fx
			var sparks := CPUParticles2D.new()
			sparks.position = Vector2(0.0, -18.0)
			sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			sparks.emission_rect_extents = Vector2(5.0, 2.0)
			sparks.amount = 6
			sparks.lifetime = 1.2
			sparks.gravity = Vector2(0.0, -12.0)
			sparks.initial_velocity_min = 1.0
			sparks.initial_velocity_max = 4.0
			sparks.scale_amount_min = 0.9
			sparks.scale_amount_max = 1.5
			sparks.color = Color(1.0, 0.78, 0.34, 0.85)
			SparkleFx.style(sparks, "ember")
			body.add_child(sparks)
		elif act == "knead_dough":
			var flour_fx := CPUParticles2D.new()
			flour_fx.position = Vector2(0.0, -20.0)
			flour_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			flour_fx.emission_rect_extents = Vector2(10.0, 3.0)
			flour_fx.amount = 4
			flour_fx.lifetime = 1.5
			flour_fx.gravity = Vector2(0.0, -4.5)
			flour_fx.initial_velocity_min = 0.6
			flour_fx.initial_velocity_max = 2.0
			flour_fx.scale_amount_min = 0.8
			flour_fx.scale_amount_max = 1.3
			flour_fx.color = Color(1.0, 0.96, 0.84, 0.72)
			SparkleFx.style(flour_fx, "steam")
			body.add_child(flour_fx)
		elif act == "taste_jam" and nest_id == "stump_bakery":
			var jam_fx := CPUParticles2D.new()
			jam_fx.position = Vector2(0.0, -24.0)
			jam_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			jam_fx.emission_rect_extents = Vector2(8.0, 4.0)
			jam_fx.amount = 4
			jam_fx.lifetime = 1.6
			jam_fx.gravity = Vector2(0.0, -5.0)
			jam_fx.scale_amount_min = 0.8
			jam_fx.scale_amount_max = 1.35
			jam_fx.color = Color(1.0, 0.74, 0.36, 0.78)
			SparkleFx.style(jam_fx, "glint")
			body.add_child(jam_fx)
		elif act == "brew_herbal_balm":
			var herbs := CPUParticles2D.new()
			herbs.position = Vector2(-4.0, -26.0)
			herbs.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			herbs.emission_sphere_radius = 6.0
			herbs.amount = 5
			herbs.lifetime = 1.5
			herbs.gravity = Vector2(0.0, -6.0)
			herbs.scale_amount_min = 0.8
			herbs.scale_amount_max = 1.4
			herbs.color = Color(0.54, 0.96, 0.72, 0.82)
			SparkleFx.style(herbs, "orb")
			body.add_child(herbs)
		elif act == "toggle_lamp":
			_lamp_particles = CPUParticles2D.new()
			_lamp_particles.position = Vector2(0.0, -20.0)
			_lamp_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			_lamp_particles.emission_sphere_radius = 6.0
			_lamp_particles.amount = 6
			_lamp_particles.lifetime = 1.4
			_lamp_particles.gravity = Vector2(0.0, -6.0)
			_lamp_particles.scale_amount_min = 0.8
			_lamp_particles.scale_amount_max = 1.5
			_lamp_particles.color = Color(1.0, 0.86, 0.42, 0.85)
			SparkleFx.style(_lamp_particles, "glint")
			_lamp_particles.emitting = _lamp_lit
			body.add_child(_lamp_particles)
		elif act == "sip_pumpkin_tea":
			var ptea := CPUParticles2D.new()
			ptea.position = Vector2(0.0, -26.0)
			ptea.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			ptea.emission_rect_extents = Vector2(5.0, 2.0)
			ptea.amount = 5
			ptea.lifetime = 1.4
			ptea.gravity = Vector2(0.0, -9.0)
			ptea.initial_velocity_min = 1.0
			ptea.initial_velocity_max = 3.0
			ptea.scale_amount_min = 0.9
			ptea.scale_amount_max = 1.5
			ptea.color = Color(1.0, 0.90, 0.66, 0.72)
			SparkleFx.style(ptea, "steam")
			body.add_child(ptea)
		elif act == "sit_royal_throne":
			var rglint := CPUParticles2D.new()
			rglint.position = Vector2(0.0, -24.0)
			rglint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			rglint.emission_sphere_radius = 9.0
			rglint.amount = 4
			rglint.lifetime = 1.6
			rglint.gravity = Vector2(0.0, -4.0)
			rglint.scale_amount_min = 0.8
			rglint.scale_amount_max = 1.3
			rglint.color = Color(1.0, 0.88, 0.44, 0.75)
			SparkleFx.style(rglint, "star")
			body.add_child(rglint)
		elif act == "inspect_herb_rack":
			var wsp := CPUParticles2D.new()
			wsp.position = Vector2(0.0, -24.0)
			wsp.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			wsp.emission_rect_extents = Vector2(10.0, 5.0)
			wsp.amount = 5
			wsp.lifetime = 1.6
			wsp.gravity = Vector2(1.0, -5.0)
			wsp.scale_amount_min = 0.8
			wsp.scale_amount_max = 1.4
			wsp.color = Color(0.76, 0.68, 0.98, 0.72)
			SparkleFx.style(wsp, "orb")
			body.add_child(wsp)
		elif act == "study_root_desk":
			var ffly := CPUParticles2D.new()
			ffly.position = Vector2(4.0, -22.0)
			ffly.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			ffly.emission_sphere_radius = 8.0
			ffly.amount = 5
			ffly.lifetime = 1.5
			ffly.gravity = Vector2(0.0, -5.0)
			ffly.scale_amount_min = 0.9
			ffly.scale_amount_max = 1.5
			ffly.color = Color(0.88, 0.98, 0.48, 0.82)
			SparkleFx.style(ffly, "orb")
			body.add_child(ffly)
		elif act == "salon_groom":
			var sglint := CPUParticles2D.new()
			sglint.position = Vector2(0.0, -24.0)
			sglint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			sglint.emission_sphere_radius = 8.0
			sglint.amount = 4
			sglint.lifetime = 1.5
			sglint.gravity = Vector2(0.0, -4.0)
			sglint.scale_amount_min = 0.8
			sglint.scale_amount_max = 1.3
			sglint.color = Color(1.0, 0.78, 0.88, 0.78)
			SparkleFx.style(sglint, "sparkle")
			body.add_child(sglint)
		elif act == "spirit_blessing":
			var swisp := CPUParticles2D.new()
			swisp.position = Vector2(0.0, -26.0)
			swisp.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			swisp.emission_sphere_radius = 8.0
			swisp.amount = 6
			swisp.lifetime = 1.4
			swisp.gravity = Vector2(0.0, -8.0)
			swisp.scale_amount_min = 0.9
			swisp.scale_amount_max = 1.5
			swisp.color = Color(0.62, 0.96, 0.92, 0.86)
			SparkleFx.style(swisp, "orb")
			body.add_child(swisp)
		elif act == "greenhouse_bed_harvest":
			var dew := CPUParticles2D.new()
			dew.position = Vector2(0.0, -20.0)
			dew.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			dew.emission_rect_extents = Vector2(14.0, 4.0)
			dew.amount = 5
			dew.lifetime = 1.5
			dew.gravity = Vector2(0.0, -5.0)
			dew.scale_amount_min = 0.8
			dew.scale_amount_max = 1.4
			dew.color = Color(0.86, 1.0, 0.62, 0.78)
			SparkleFx.style(dew, "glint")
			body.add_child(dew)
		elif act == "enter_underground_dungeon":
			var tunnel_spores := CPUParticles2D.new()
			tunnel_spores.position = Vector2(0.0, -18.0)
			tunnel_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			tunnel_spores.emission_rect_extents = Vector2(12.0, 6.0)
			tunnel_spores.amount = 8
			tunnel_spores.lifetime = 1.9
			tunnel_spores.gravity = Vector2(0.0, -5.5)
			tunnel_spores.initial_velocity_min = 1.0
			tunnel_spores.initial_velocity_max = 3.2
			tunnel_spores.scale_amount_min = 0.85
			tunnel_spores.scale_amount_max = 1.5
			SparkleFx.style(tunnel_spores, "orb")
			var spore_grad := Gradient.new()
			spore_grad.colors = PackedColorArray([
				Color(0.50, 0.96, 0.82, 0.0),
				Color(0.56, 0.98, 0.84, 0.88),
				Color(0.98, 0.90, 0.48, 0.82),
				Color(0.98, 0.90, 0.48, 0.0),
			])
			spore_grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
			tunnel_spores.color_ramp = spore_grad
			body.add_child(tunnel_spores)

		_ysort.add_child(body)
		_floor_nodes.append(body)


func _spawn_royal_decor(floor_idx: int) -> void:
	_clear_decor_nodes()
	if nest_id != "royal":
		return
	for n in _floor_nodes:
		if is_instance_valid(n) and n.name == "PropWallWreath":
			n.visible = not FluffSystem.is_nest_decor_placed("decor_wild_wreath")
	for d: Dictionary in DataRegistry.nest_decor:
		var did := str(d.get("id", ""))
		if did == "annual_year_trophy" and floor_idx == 1:
			continue
		if not FluffSystem.is_nest_decor_placed(did):
			continue
		var def_floor := int(d.get("floor", 1))
		var def_pos := Vector2(float(d.get("x", 160)), float(d.get("y", 110)))
		var placed_info := FluffSystem.get_nest_decor_pos(did, def_floor, def_pos)
		if int(placed_info.get("floor", def_floor)) != floor_idx:
			continue
		var raw_spr: String = str(d.get("sprite", ""))
		var spr_path: String = raw_spr if raw_spr.begins_with("res://") else ("%s%s" % [INT_DIR, raw_spr]).simplify_path()
		var tex: Texture2D = load(spr_path) as Texture2D if ResourceLoader.exists(spr_path) else null
		if tex == null:
			continue
		var pos: Vector2 = placed_info.get("pos", def_pos) as Vector2
		var is_wall := bool(d.get("wall", false)) and pos.y <= 82.0
		var is_hires_decor: bool = raw_spr.begins_with("decor_") and tex.get_width() >= 34
		var dsc: float = 0.5 if is_hires_decor else 1.0

		if not is_wall:
			var shadow := PropShadowOval.new()
			shadow.position = pos + Vector2(0.0, -2.0)
			shadow.rx = float(tex.get_width()) * dsc * 0.42
			shadow.ry = 4.5
			shadow.z_index = -10
			add_child(shadow)
			_decor_nodes.append(shadow)

		var holder := Node2D.new()
		holder.position = pos
		if is_wall:
			holder.z_index = -11
			add_child(holder)
		else:
			_ysort.add_child(holder)
		_decor_nodes.append(holder)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if is_hires_decor else CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(dsc, dsc)
		spr.position = Vector2(0.0, -float(tex.get_height()) * dsc * 0.48)
		holder.add_child(spr)

		var pcol := Color.from_string(str(d.get("particle_color", "#ffe896")), Color(1.0, 0.92, 0.62, 1.0))
		pcol.a = 0.72
		var fx := CPUParticles2D.new()
		fx.position = Vector2(0.0, -float(tex.get_height()) * dsc * 0.52)
		fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		fx.emission_sphere_radius = 6.0
		fx.amount = 3
		fx.lifetime = 1.65
		fx.gravity = Vector2(0.0, -6.0)
		fx.initial_velocity_min = 0.8
		fx.initial_velocity_max = 2.4
		fx.scale_amount_min = 0.8
		fx.scale_amount_max = 1.3
		fx.color = pcol
		SparkleFx.style(fx, "sparkle")
		holder.add_child(fx)

		var inter := InteriorPropInteractable.new()
		inter.prompt_key = "PROMPT_ADMIRE_DECOR"
		inter.action = "admire_decor"
		inter.diary_id = did
		inter.owner_scene = self
		inter.position = Vector2(0.0, 16.0 if is_wall else 3.0)
		holder.add_child(inter)

		if d.has("light_color") and typeof(d.get("light_color")) == TYPE_ARRAY:
			var lc: Array = d.get("light_color", [])
			if lc.size() >= 4:
				_trophy_lights.append([
					pos + Vector2(0.0, -10.0),
					float(d.get("light_radius", 54.0)),
					0.88,
					Vector4(float(lc[0]), float(lc[1]), float(lc[2]), float(lc[3])),
				])
	_rebuild_decor_lights()


func _apply_nest_theme() -> void:
	if nest_id != "royal":
		_sync_door_arch_modulate()
		return
	var tdef: Dictionary = FluffSystem.get_nest_theme_def()
	var wall_v: Variant = tdef.get("wall_tint", Color.WHITE)
	var wall_tint: Color = wall_v if wall_v is Color else Color.WHITE
	var rug_v: Variant = tdef.get("rug_tint", Color.WHITE)
	var rug_tint: Color = rug_v if rug_v is Color else Color.WHITE
	if _room_sprite != null and is_instance_valid(_room_sprite):
		_room_sprite.modulate = _room_base_tint * wall_tint
	_sync_door_arch_modulate()
	_sync_void_rect_color()
	if _floor_rug_node != null and is_instance_valid(_floor_rug_node):
		_floor_rug_node.modulate = _floor_rug_base_tint * rug_tint
	if _theme_garland_node != null and is_instance_valid(_theme_garland_node):
		_theme_garland_node.theme_id = FluffSystem.nest_theme
		_theme_garland_node.queue_redraw()
	if _rug_accent_border != null and is_instance_valid(_rug_accent_border):
		_rug_accent_border.theme_id = FluffSystem.nest_theme
		_rug_accent_border.queue_redraw()
	_refresh_nest_controls_ui()


func _spawn_royal_furniture(floor_idx: int) -> void:
	_clear_furniture_nodes()
	if nest_id != "royal":
		return
	for entry: Dictionary in FluffSystem.nest_furniture_placements:
		if int(entry.get("floor", 1)) != floor_idx:
			continue
		var fid: String = str(entry.get("id", ""))
		var fdef: Dictionary = FluffSystem.get_nest_furniture_def(fid)
		if fdef.is_empty():
			continue
		var spath: String = str(fdef.get("sprite", ""))
		if spath.is_empty() or not ResourceLoader.exists(spath):
			continue
		var tex: Texture2D = load(spath) as Texture2D
		if tex == null:
			continue
		var pos := Vector2(float(entry.get("x", 160.0)), float(entry.get("y", 112.0)))
		var is_rug: bool = bool(fdef.get("is_rug", false))
		var is_light: bool = bool(fdef.get("light", false))
		var ikind: String = str(fdef.get("interact_kind", ""))
		var sc: float = get_furniture_scale(fid)

		if is_rug:
			var rug_holder := Node2D.new()
			rug_holder.position = pos
			rug_holder.z_index = -12
			add_child(rug_holder)
			_furniture_nodes.append(rug_holder)

			var rug_spr := Sprite2D.new()
			rug_spr.texture = tex
			rug_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rug_spr.scale = Vector2(sc, sc)
			rug_spr.position = Vector2.ZERO
			rug_holder.add_child(rug_spr)
			continue

		var shadow := PropShadowOval.new()
		shadow.position = pos + Vector2(0.0, -2.0)
		shadow.rx = maxf(7.0, float(tex.get_width()) * sc * 0.42)
		shadow.ry = maxf(3.5, minf(6.0, float(tex.get_width()) * sc * 0.16))
		shadow.z_index = -10
		add_child(shadow)
		_furniture_nodes.append(shadow)

		var holder := Node2D.new()
		holder.position = pos
		_ysort.add_child(holder)
		_furniture_nodes.append(holder)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
		holder.add_child(spr)

		if is_light:
			var light_y: float = -float(tex.get_height()) * sc * 0.72
			var light_rad: float = 68.0 if fid == "furn_floor_lamp" else 54.0
			var light_pow: float = 0.92 if fid == "furn_floor_lamp" else 0.82
			var light_col := Vector4(1.0, 0.84, 0.42, 1.0) if fid == "furn_floor_lamp" else Vector4(1.0, 0.88, 0.54, 1.0)
			_furniture_lights.append([
				pos + Vector2(0.0, light_y),
				light_rad,
				light_pow,
				light_col,
			])
			var glow := CPUParticles2D.new()
			glow.position = Vector2(0.0, light_y)
			glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			glow.emission_sphere_radius = 6.0 if fid == "furn_floor_lamp" else 5.0
			glow.amount = 4 if fid == "furn_floor_lamp" else 3
			glow.lifetime = 1.55
			glow.gravity = Vector2(0.0, -5.0)
			glow.initial_velocity_min = 0.8
			glow.initial_velocity_max = 2.2
			glow.scale_amount_min = 0.8
			glow.scale_amount_max = 1.4
			glow.color = Color(1.0, 0.90, 0.50, 0.78)
			SparkleFx.style(glow, "glint")
			holder.add_child(glow)
		elif fid == "furn_tea_table":
			var steam := CPUParticles2D.new()
			steam.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.84)
			steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			steam.emission_rect_extents = Vector2(4.0, 1.5)
			steam.amount = 3
			steam.lifetime = 1.35
			steam.gravity = Vector2(0.0, -7.0)
			steam.initial_velocity_min = 0.6
			steam.initial_velocity_max = 2.0
			steam.scale_amount_min = 0.8
			steam.scale_amount_max = 1.3
			steam.color = Color(1.0, 0.97, 0.90, 0.62)
			SparkleFx.style(steam, "steam")
			holder.add_child(steam)

		var inter_action := ""
		var inter_prompt := ""
		match ikind:
			"music_box":
				inter_action = "furn_music_box"
				inter_prompt = "[E] Завести музыкальную шкатулку"
			"tea_table":
				inter_action = "furn_tea_table"
				inter_prompt = "[E] Выпить чаю за столиком"
			"armchair":
				inter_action = "furn_armchair"
				inter_prompt = "[E] Устроиться в мягком креслице"
			"cushion":
				inter_action = "furn_cat_cushion"
				inter_prompt = "[E] Прилечь на королевскую подушку"
			"bookshelf":
				inter_action = "furn_bookshelf"
				inter_prompt = "[E] Полистать сказки на стеллаже"
			"lamp":
				inter_action = "furn_lamp"
				inter_prompt = "[E] Погреться у грибного торшера"
			"fern":
				inter_action = "furn_fern"
				inter_prompt = "[E] Вдохнуть свежесть папоротника"

		if not inter_action.is_empty():
			var inter := InteriorPropInteractable.new()
			inter.prompt_text = inter_prompt
			inter.action = inter_action
			inter.diary_id = fid
			inter.radius = 16.0
			inter.owner_scene = self
			inter.position = Vector2(0.0, 3.0)
			holder.add_child(inter)

	_rebuild_decor_lights()


func _on_nest_furniture_changed() -> void:
	if nest_id != "royal":
		return
	_spawn_royal_furniture(_current_floor)
	_update_lighting()


func _on_nest_theme_changed(_theme_id: String) -> void:
	if nest_id != "royal":
		return
	_apply_nest_theme()
	_update_lighting()


func _on_nest_decor_changed(decor_id: String, placed: bool) -> void:
	if nest_id != "royal":
		return
	_spawn_royal_decor(_current_floor)
	if decor_id == "annual_year_trophy" and _current_floor == 1:
		_spawn_royal_guest_and_trophy()
	_update_lighting()
	if placed:
		var d := DataRegistry.get_nest_decor(decor_id)
		var def_floor := int(d.get("floor", 1))
		var def_pos := Vector2(float(d.get("x", 160)), float(d.get("y", 110)))
		var placed_info := FluffSystem.get_nest_decor_pos(decor_id, def_floor, def_pos)
		if int(placed_info.get("floor", def_floor)) == _current_floor:
			var bpos: Vector2 = (placed_info.get("pos", def_pos) as Vector2) + Vector2(0.0, -10.0)
			_spawn_burst(bpos, Color(1.0, 0.90, 0.48, 0.96))


func _spawn_exit_mat() -> void:
	_exit_node = NestExitInteractable.new()
	_exit_node.name = "NestDoorExit"
	_exit_node.position = Vector2(160.0, 174.0)
	add_child(_exit_node)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "IndoorPlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(160.0, 152.0)
	_ysort.add_child(player)

	var cam := Camera2D.new()
	cam.position = Vector2(ROOM_WORLD_W * 0.5, 114.0)
	cam.position_smoothing_enabled = false
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(cam)
	_cam = cam
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _is_rect_room() -> bool:
	return (
		_current_room_shape == "rect"
		or _current_room_shape == "octagon"
		or _current_room_file.find("_rect_") != -1
		or _current_room_file == "greenhouse_interior_base.png"
	)


func _sync_void_rect_color() -> void:
	if _void_rect == null or not is_instance_valid(_void_rect):
		return
	if _is_rect_room():
		var tint: Color = _room_sprite.modulate if (_room_sprite != null and is_instance_valid(_room_sprite)) else _room_base_tint
		var col := Color(20.0 / 255.0, 12.0 / 255.0, 9.0 / 255.0, 1.0) * tint
		col.a = 1.0
		_void_rect.color = col
	else:
		_void_rect.color = Color(0.07, 0.04, 0.03, 1.0)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var is_rect: bool = _is_rect_room()
	var min_z: float = 2.6 if is_rect else 2.8
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		if is_rect:
			min_z = maxf(2.6, maxf(vp_size.x / ROOM_WORLD_W, vp_size.y / ROOM_WORLD_H))
		else:
			min_z = maxf(2.8, vp_size.y / (ROOM_WORLD_H + 14.0))
	var max_z: float = maxf(5.5, min_z)
	_zoom_level = clampf(target_zoom, min_z, max_z)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	if is_rect:
		_cam.limit_left = 0
		_cam.limit_top = 0
		_cam.limit_right = int(ROOM_WORLD_W)
		_cam.limit_bottom = int(ROOM_WORLD_H)
	else:
		_cam.limit_left = -10000000
		_cam.limit_top = -10000000
		_cam.limit_right = 10000000
		_cam.limit_bottom = 10000000
	_update_camera_position(1.0)


func _update_camera_position(lerp_weight: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var half_w: float = (vp_size.x * 0.5) / maxf(0.5, _zoom_level)
	var half_h: float = (vp_size.y * 0.5) / maxf(0.5, _zoom_level)
	var is_rect: bool = _is_rect_room()
	var rest_y: float = ROOM_WORLD_H * 0.5 if is_rect else 114.0
	var target: Vector2 = player.global_position if (player != null and is_instance_valid(player)) else Vector2(ROOM_WORLD_W * 0.5, rest_y)

	var cx: float = ROOM_WORLD_W * 0.5
	if half_w < ROOM_WORLD_W * 0.5:
		cx = clampf(target.x, half_w, ROOM_WORLD_W - half_w)

	var cy: float = rest_y
	if half_h < ROOM_WORLD_H * 0.5:
		cy = clampf(target.y, half_h, ROOM_WORLD_H - half_h)

	var goal := Vector2(cx, cy)
	if lerp_weight >= 0.99:
		_cam.position = goal
	else:
		_cam.position = _cam.position.lerp(goal, lerp_weight)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if ((_guest_popover != null and _guest_popover.visible) or (_theme_popover != null and _theme_popover.visible)) and event.is_action_pressed("toggle_pause"):
		_close_nest_popovers()
		get_viewport().set_input_as_handled()
		return
	if _in_bed and not _busy:
		if event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			_play_sleep_sequence(_bed_pos + Vector2(0.0, -18.0))
			return
		elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("move_up") or event.is_action_pressed("move_down") or event.is_action_pressed("puff"):
			get_viewport().set_input_as_handled()
			_wake_up_from_bed()
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_user_zoom_overridden = true
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_user_zoom_overridden = true
				_apply_zoom(_zoom_level - 0.25)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_user_zoom_overridden = true
				_apply_zoom(_zoom_level + 0.25)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_user_zoom_overridden = true
				_apply_zoom(_zoom_level - 0.25)


func _emote_player(anim_name: String, duration: float, prop_pos: Vector2) -> void:
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote(anim_name, duration, prop_pos)


func _set_music_box_fx(active: bool, pos: Vector2 = Vector2.ZERO) -> void:
	if _music_box_fx != null and is_instance_valid(_music_box_fx):
		if _music_box_fx.get_parent() != null:
			_music_box_fx.get_parent().remove_child(_music_box_fx)
		_music_box_fx.queue_free()
	_music_box_fx = null
	if not active or _ysort == null:
		return
	var fx := MusicBoxNotesFx.new()
	fx.name = "MusicBoxNotesFx"
	fx.position = pos + Vector2(0.0, -14.0)
	_ysort.add_child(fx)
	_floor_nodes.append(fx)
	_music_box_fx = fx


func _toggle_tin_nyan_music_box(act: String, prop_pos: Vector2, burst_pos: Vector2) -> void:
	if not AudioSystem.is_music_box_playing():
		AudioSystem.start_music_box("tin_nyan", false)
		_emote_player("sing", 1.5, prop_pos)
		_music_box_fx_floor = _current_floor
		_music_box_fx_pos = prop_pos
		_set_music_box_fx(true, prop_pos)
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.96))
		if not _music_box_rewarded:
			_music_box_rewarded = true
			var bonus: int = 15 if act == "play_music_box" else 6
			FluffSystem.change_fluffiness(bonus)
			EventBus.toast_message.emit("♪ Шкатулка заиграла «Тинь-нянь»! (+%d%% пушёности)" % bonus)
	EventBus.music_box_modal_requested.emit()
	if player != null and player.has_method("_refresh_prompt"):
		player._refresh_prompt()


func _perform_prop_action(act: String, diary_id: String, target_floor: int, spawn_pos: Vector2, burst_pos: Vector2, prop_pos: Vector2 = Vector2.ZERO) -> void:
	if _busy:
		return
	if act == "change_floor":
		_change_floor(target_floor, spawn_pos)
	elif act == "enter_underground_dungeon":
		_busy = true
		if player != null:
			player.ui_locked = true
		_emote_player("greet", 0.45, prop_pos)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.56, 0.96, 0.80, 0.96))
		EventBus.interact_prompt_changed.emit("")
		EventBus.travel_requested.emit("underground_dungeon", Vector2(592.0, 332.0))
	elif act == "rest_bed":
		_enter_bed(prop_pos)
	elif act == "drink_tea":
		_emote_player("drink_tea", 1.2, prop_pos)
		FluffSystem.fruit_streak = 0
		FluffSystem.restore_hunger(18.0)
		FluffSystem.restore_energy(12.0)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_tea_pour()
		_spawn_burst(burst_pos, Color(0.92, 0.98, 0.76, 0.92))
		if FluffSystem.is_feature_unlocked("recipes"):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_DRANK_TEA"))
			EventBus.crafting_station_requested.emit("hearth")
		else:
			EventBus.toast_message.emit("Тёплый чай согрел лапки (+15% пушёности)! Готовка у печки — ещё не время, она откроется со временем после первых заданий.")
	elif act == "play_basket" or act == "groom_comb":
		_emote_player("groom", 1.05, prop_pos)
		FluffSystem.restore_groom(30.0)
		FluffSystem.change_fluffiness(15)
		if not _basket_rewarded:
			_basket_rewarded = true
			FluffSystem.award_crown_milestone("basket_groom_%s_%s" % [nest_id, str(_current_floor)], 2)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(0.84, 0.90, 1.0, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PLAYED_BASKET"))
	elif act == "taste_jam":
		_emote_player("eat", 1.05, prop_pos)
		FluffSystem.restore_hunger(24.0)
		FluffSystem.change_fluffiness(20)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.62, 0.36, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_TASTED_JAM"))
		if nest_id == "stump_bakery":
			EventBus.culinary_kitchen_requested.emit(2)
	elif act == "take_cellar_fruit":
		if _cellar_picks < 3:
			_emote_player("pick", 0.85, prop_pos)
			var f_idx := posmod(nest_id.hash() + _cellar_picks, CELLAR_FRUITS.size())
			var item_id: String = CELLAR_FRUITS[f_idx]
			_cellar_picks += 1
			FluffSystem.add_item(item_id, 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.95))
			var item_def := DataRegistry.get_item(item_id)
			var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_FRUIT_TAKEN") % item_name)
		else:
			_emote_player("eat", 1.0, prop_pos)
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(1.0, 0.90, 0.56, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_FRUIT_NIBBLE"))
	elif act == "check_supplies":
		_emote_player("treasure", 1.0, prop_pos)
		if not _cellar_supply_taken:
			_cellar_supply_taken = true
			FluffSystem.add_item("pea", 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(0.76, 0.96, 0.58, 0.95))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_SUPPLIES_PEA"))
		else:
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(0.96, 0.88, 0.66, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_SUPPLIES"))
	elif act == "toggle_lamp":
		_emote_player("lamp", 0.75, prop_pos)
		_lamp_lit = not _lamp_lit
		if _lamp_particles != null:
			_lamp_particles.emitting = _lamp_lit
		if _lamp_sprite != null:
			_lamp_sprite.modulate = Color(1.0, 0.96, 0.84) if _lamp_lit else Color(0.68, 0.72, 0.86)
		AudioSystem.play_lamp_click()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.44, 0.95) if _lamp_lit else Color(0.64, 0.78, 1.0, 0.90))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_LAMP_ON" if _lamp_lit else "TOAST_LAMP_OFF"))
		_update_lighting()
	elif act == "inspect_treasure":
		_emote_player("treasure", 1.1, prop_pos)
		var keys := ["TOAST_TREASURE_1", "TOAST_TREASURE_2", "TOAST_TREASURE_3"]
		var key: String = keys[_treasure_idx % keys.size()]
		_treasure_idx += 1
		FluffSystem.change_fluffiness(10)
		if not _treasure_rewarded:
			_treasure_rewarded = true
			FluffSystem.award_crown_milestone("treasure_%s" % nest_id, 2)
		AudioSystem.play_berry_pick()
		_spawn_burst(burst_pos, Color(0.88, 0.72, 1.0, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc(key))
	elif act == "play_music_box":
		_toggle_tin_nyan_music_box("play_music_box", prop_pos, burst_pos)
	elif act == "try_slippers":
		_emote_player("slippers", 1.15, prop_pos)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_nose_boop()
		_spawn_burst(burst_pos, Color(1.0, 0.90, 0.76, 0.94))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLIPPERS"))
	elif act == "smell_lavender":
		_emote_player("sniff", 1.15, prop_pos)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.82, 0.64, 0.98, 0.94))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_LAVENDER"))
	elif act == "watch_puhflix":
		_emote_player("greet", 0.65, prop_pos)
		FluffSystem.change_fluffiness(5)
		AudioSystem.play_ui_click()
		EventBus.puhflix_requested.emit()
	elif act == "read_diary":
		_emote_player("study", 1.05, prop_pos)
		AudioSystem.play_page_turn()
		EventBus.dialogue_requested.emit(diary_id, self)
	elif act == "play_nursery_toys":
		_emote_player("play", 1.25, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_baby_peep()
		_spawn_burst(burst_pos, Color(1.0, 0.82, 0.94, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NURSERY_TOYS"))
	elif act == "bake_bakery_oven":
		if not FluffSystem.is_feature_unlocked("culinary"):
			_emote_player("peek", 0.75, prop_pos)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit("Ещё не время — печка для готовки откроется со временем после выполнения первых заданий!")
			return
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.change_fluffiness(20)
		_spawn_burst(burst_pos, Color(1.0, 0.78, 0.34, 0.96))
		if not _oven_treated:
			_oven_treated = true
			FluffSystem.add_item("lingonberry", 1)
			AudioSystem.play_berry_pick()
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_OVEN_PIE"))
		else:
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_OVEN_WARM"))
		EventBus.culinary_kitchen_requested.emit(0)
	elif act == "inspect_bakery_counter":
		_emote_player("sniff", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.54, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_COUNTER"))
	elif act == "brew_herbal_balm":
		_emote_player("brew", 1.25, prop_pos)
		FluffSystem.fruit_streak = 0
		if FluffSystem.is_trepuh_state() or FluffSystem.fluffiness < 90:
			FluffSystem.wash_self()
		else:
			FluffSystem.change_fluffiness(25)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.56, 0.96, 0.74, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_HERBAL_BALM"))
		EventBus.crafting_station_requested.emit("herbalist")
	elif act == "sort_post_mail":
		_emote_player("study", 1.1, prop_pos)
		var mkeys := ["TOAST_POST_MAIL_1", "TOAST_POST_MAIL_2", "TOAST_POST_MAIL_3"]
		var mkey: String = mkeys[_mail_idx % mkeys.size()]
		_mail_idx += 1
		FluffSystem.change_fluffiness(10)
		if not _mail_rewarded:
			_mail_rewarded = true
			FluffSystem.award_crown_milestone("post_mail_%s" % nest_id, 2)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.96, 0.90, 0.74, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc(mkey))
		EventBus.mailbox_requested.emit()
	elif act == "admire_pumpkin_harvest":
		_emote_player("sniff", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.72, 0.28, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUMPKIN_HARVEST"))
	elif act == "study_chalkboard":
		_emote_player("study", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		if not _chalk_rewarded:
			_chalk_rewarded = true
			FluffSystem.award_crown_milestone("chalkboard_%s" % nest_id, 2)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.84, 0.98, 0.82, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_CHALKBOARD_STUDY"))
	elif act == "sit_royal_throne":
		_emote_player("greet", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ROYAL_THRONE"))
		if nest_id == "royal":
			EventBus.nest_decor_requested.emit()
	elif act == "admire_decor":
		var d := DataRegistry.get_nest_decor(diary_id)
		_emote_player("greet", 1.0, prop_pos)
		FluffSystem.change_fluffiness(8)
		AudioSystem.play_ui_click()
		var bcol := Color.from_string(str(d.get("particle_color", "#ffe896")), Color(1.0, 0.90, 0.56, 0.96))
		bcol.a = 0.95
		_spawn_burst(burst_pos, bcol)
		EventBus.toast_message.emit(DataRegistry.loc(str(d.get("toast_key", "TOAST_ADMIRE_DECOR_DEFAULT"))))
	elif act == "rock_nursery_cradle":
		_emote_player("play", 1.2, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_baby_peep()
		_spawn_burst(burst_pos, Color(0.76, 0.90, 1.0, 0.96))
		if FluffSystem.is_feature_unlocked("nursery"):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_NURSERY_CRADLE"))
		else:
			EventBus.toast_message.emit("Ты тихонько покачал колыбельку (+15% пушёности). Присмотр за малышами в Детсаду — ещё не время, откроется со временем!")
	elif act == "knead_dough":
		if not FluffSystem.is_feature_unlocked("culinary"):
			_emote_player("peek", 0.75, prop_pos)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit("Ещё не время — выпечка и рецепты откроются со временем после выполнения первых заданий!")
			return
		_emote_player("dig", 1.15, prop_pos)
		FluffSystem.restore_hunger(18.0)
		FluffSystem.restore_cleanliness(-6.0)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.95, 0.82, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_DOUGH"))
		EventBus.culinary_kitchen_requested.emit(0)
	elif act == "inspect_herb_rack":
		if not FluffSystem.is_feature_unlocked("culinary"):
			_emote_player("sniff", 0.85, prop_pos)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit("Вкусно пахнет мятой и ромашкой! Варить травяные отвары ещё не время — откроется со временем.")
			return
		_emote_player("sniff", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.78, 0.66, 0.98, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_HERB_RACK"))
		EventBus.crafting_station_requested.emit("herbalist")
	elif act == "check_parcels":
		_emote_player("study", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.98, 0.88, 0.68, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_POST_PARCELS"))
	elif act == "sip_pumpkin_tea":
		_emote_player("drink_tea", 1.25, prop_pos)
		FluffSystem.fruit_streak = 0
		FluffSystem.restore_hunger(22.0)
		FluffSystem.restore_energy(14.0)
		FluffSystem.change_fluffiness(20)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(1.0, 0.72, 0.32, 0.96))
		if FluffSystem.is_feature_unlocked("culinary"):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUMPKIN_TEA"))
			EventBus.crafting_station_requested.emit("hearth")
		else:
			EventBus.toast_message.emit("Тыквенный чай согрел душу! Готовка у очага — ещё не время, откроется со временем.")
	elif act == "study_root_desk":
		_emote_player("study", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.88, 0.98, 0.48, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ROOT_DESK"))
	elif act == "salon_groom":
		_emote_player("groom", 1.25, prop_pos)
		FluffSystem.restore_cleanliness(100.0)
		FluffSystem.restore_groom(100.0)
		FluffSystem.wash_self()
		if not _salon_rewarded:
			_salon_rewarded = true
			FluffSystem.award_crown_milestone("salon_groom", 4)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.80, 0.90, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SALON_GROOM"))
		EventBus.salon_wardrobe_requested.emit()
	elif act == "spirit_blessing":
		_emote_player("sing", 1.35, prop_pos)
		FluffSystem.well_rested_timer = maxf(FluffSystem.well_rested_timer, 150.0)
		FluffSystem.restore_energy(35.0)
		EventBus.well_rested_changed.emit(true, FluffSystem.well_rested_timer)
		FluffSystem.change_fluffiness(20)
		if not _spirit_rewarded:
			_spirit_rewarded = true
			FluffSystem.award_crown_milestone("spirit_blessing", 4)
		AudioSystem.play_oracle_chime()
		_spawn_burst(burst_pos, Color(0.64, 0.96, 0.92, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SPIRIT_BLESSING"))
	elif act == "greenhouse_bed_harvest":
		_emote_player("pick", 0.95, prop_pos)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.84, 1.0, 0.56, 0.96))
		EventBus.garden_requested.emit()
	elif act == "school_indoor_lesson":
		_emote_player("study", 1.2, prop_pos)
		var lkeys := ["TOAST_SCHOOL_LESSON_1", "TOAST_SCHOOL_LESSON_2", "TOAST_SCHOOL_LESSON_3"]
		var lkey: String = lkeys[_school_lesson_idx % lkeys.size()]
		_school_lesson_idx += 1
		FluffSystem.change_fluffiness(15)
		if not _chalk_rewarded:
			_chalk_rewarded = true
			FluffSystem.award_crown_milestone("school_indoor_chalk", 2)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.92, 0.98, 0.72, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc(lkey))
		EventBus.minigame_requested.emit("school_quiz")
	elif act == "eat_snack" or act == "take_snack":
		_emote_player("eat", 1.05, prop_pos)
		FluffSystem.restore_hunger(22.0)
		FluffSystem.change_fluffiness(12)
		if not _snack_taken:
			_snack_taken = true
			FluffSystem.add_item(_snack_item, 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(1.0, 0.88, 0.44, 0.95))
			var item_def := DataRegistry.get_item(_snack_item)
			var item_name := DataRegistry.loc(str(item_def.get("name_key", _snack_item)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNACK_TREATED") % item_name)
		else:
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(1.0, 0.90, 0.62, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNACK_CRUMB"))
	elif act == "furn_music_box":
		_toggle_tin_nyan_music_box("furn_music_box", prop_pos, burst_pos)
	elif act == "furn_tea_table":
		_emote_player("drink_tea", 1.15, prop_pos)
		FluffSystem.restore_energy(8.0)
		FluffSystem.change_fluffiness(8)
		AudioSystem.play_ui_click()
		AudioSystem.play_flute_note(659.25, 0.16, 0.11)
		_spawn_burst(burst_pos, Color(0.98, 0.94, 0.72, 0.94))
		EventBus.toast_message.emit("Чашечка душистого чая за уютным столиком! (+8 энергии, +8 пушёности)")
	elif act == "furn_armchair":
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.restore_energy(10.0)
		FluffSystem.change_fluffiness(6)
		AudioSystem.play_petting_purr()
		_spawn_burst(burst_pos, Color(1.0, 0.84, 0.68, 0.95))
		EventBus.toast_message.emit("Мур-р! Какое мягкое креслице — лапки сразу отдохнули (+10 энергии, +6 пушёности)")
	elif act == "furn_cat_cushion":
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.restore_energy(10.0)
		FluffSystem.change_fluffiness(6)
		AudioSystem.play_petting_purr()
		_spawn_burst(burst_pos, Color(1.0, 0.78, 0.86, 0.95))
		EventBus.toast_message.emit("Ты свернулся на королевской подушке и сладко замурлыкал (+10 энергии, +6 пушёности)")
	elif act == "furn_bookshelf":
		_emote_player("study", 1.15, prop_pos)
		var quote: String = FURNITURE_BOOK_QUOTES[_furn_book_idx % FURNITURE_BOOK_QUOTES.size()]
		_furn_book_idx += 1
		FluffSystem.change_fluffiness(5)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.98, 0.92, 0.66, 0.94))
		EventBus.toast_message.emit("Со сказочного стеллажа: %s" % quote)
	elif act == "furn_lamp":
		_emote_player("lamp", 0.95, prop_pos)
		FluffSystem.change_fluffiness(4)
		AudioSystem.play_lamp_click()
		_spawn_burst(burst_pos, Color(1.0, 0.86, 0.42, 0.96))
		EventBus.toast_message.emit("Грибной торшер разливает по комнате медовый сказочный свет (+4 пушёности)")
	elif act == "furn_fern":
		_emote_player("sniff", 1.05, prop_pos)
		FluffSystem.change_fluffiness(4)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.64, 0.96, 0.68, 0.94))
		EventBus.toast_message.emit("Папоротник тихо шелестит и пахнет утренней лесной росой (+4 пушёности)")


func _change_floor(target_floor: int, spawn_pos: Vector2) -> void:
	_busy = true
	_sync_nest_controls_visibility()
	if player != null:
		player.ui_locked = true
	AudioSystem.play_ui_click()
	if _lullaby_rect != null and _lullaby_lbl != null:
		_lullaby_lbl.text = ""
		_lullaby_lbl.modulate.a = 0.0
		var tw_in := create_tween()
		tw_in.tween_property(_lullaby_rect, "color:a", 0.78, 0.14)
		await tw_in.finished
	_build_floor(target_floor, spawn_pos, true)
	_update_lighting()
	if _lullaby_rect != null:
		var tw_out := create_tween()
		tw_out.tween_property(_lullaby_rect, "color:a", 0.0, 0.16)
		await tw_out.finished
	if player != null:
		player.ui_locked = _ui_locked
	_busy = false
	_sync_nest_controls_visibility()


func _enter_bed(target_bed: Vector2 = Vector2.ZERO) -> void:
	if _busy or _in_bed or player == null:
		return
	if FluffSystem.is_too_hungry_to_sleep():
		if player.visual != null:
			player.visual.play_action("tummy_ache", 1.1)
			player.visual.show_speech("Урр-пи! Животик голодный...", 2.4)
		AudioSystem.play_tummy_rumble()
		EventBus.toast_message.emit(
			"Попушочек слишком голоден, чтобы уснуть! Покорми его ягодкой или вкусняшкой (сытость %d%% / %d%%)." % [
				int(round(FluffSystem.hunger)),
				int(FluffSystem.SLEEP_MIN_HUNGER),
			]
		)
		return
	if target_bed != Vector2.ZERO:
		_bed_pos = target_bed
	_busy = true
	_bed_return_pos = player.position
	player.set_bed_mode(true)
	AudioSystem.play_nest_blanket()

	var from_pos := _bed_return_pos
	var pillow_target := _bed_pos + Vector2(0.0, -14.0)
	if player.visual != null:
		player.visual.is_moving = false
		player.visual.set_facing(pillow_target.x - from_pos.x)

	# Smooth single parabolic hop onto the center red pillow
	var tw_hop := create_tween()
	tw_hop.tween_method(func(p: float) -> void:
		if player == null:
			return
		var arc_y := -sin(p * PI) * 8.0
		player.position = from_pos.lerp(pillow_target, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_hop.finished

	# Smooth continuous nestling circle on the cushion (bell-curve radius so zero start/end snap)
	var circle_state := {"chirped": false}
	var tw_circle := create_tween()
	tw_circle.tween_method(func(p: float) -> void:
		if player == null:
			return
		var ang := p * TAU * 1.5
		var r := sin(p * PI)
		var off := Vector2(sin(ang) * 3.5 * r, (1.0 - cos(ang)) * 1.4 * r)
		player.position = pillow_target + off
		if player.visual != null and absf(cos(ang)) > 0.25:
			player.visual.set_facing(cos(ang))
		if not circle_state["chirped"] and p >= 0.48:
			circle_state["chirped"] = true
			AudioSystem.play_sleepy_snuffle()
	, 0.0, 1.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_circle.finished

	player.position = pillow_target
	if player.visual != null:
		player.visual.is_moving = false
		player.visual.set_facing(1.0)
		player.visual.set_sleeping(true)
	_in_bed = true
	_bed_rest_accum = 0.0
	_busy = false
	_update_lighting()
	EventBus.interact_prompt_changed.emit(DataRegistry.loc("PROMPT_IN_BED"))
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_CURLED_IN_BED"))


func _wake_up_from_bed() -> void:
	if _busy or not _in_bed or player == null:
		return
	_busy = true
	await _hop_out_of_bed()
	_busy = false
	_update_lighting()
	player._refresh_prompt()


func _hop_out_of_bed() -> void:
	_in_bed = false
	_bed_rest_accum = 0.0
	if player == null:
		return
	var start_pos := player.position
	if player.visual != null:
		player.visual.set_sleeping(false)
		player.visual.is_moving = false
		player.visual.set_facing(_bed_return_pos.x - start_pos.x)
	AudioSystem.play_chirp("player_baby")
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		if player == null:
			return
		var arc_y := -sin(p * PI) * 8.0
		player.position = start_pos.lerp(_bed_return_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	player.position = _bed_return_pos
	player.set_bed_mode(false)


func _play_sleep_sequence(burst_pos: Vector2) -> void:
	if FluffSystem.is_too_hungry_to_sleep():
		if player != null and player.visual != null:
			player.visual.play_action("tummy_ache", 1.1)
			player.visual.show_speech("Урр-пи! Животик голодный...", 2.4)
		AudioSystem.play_chirp("trepuh_state")
		EventBus.toast_message.emit(
			"Попушочек слишком голоден, чтобы уснуть! Покорми его ягодкой или вкусняшкой (сытость %d%% / %d%%)." % [
				int(round(FluffSystem.hunger)),
				int(FluffSystem.SLEEP_MIN_HUNGER),
			]
		)
		if _in_bed:
			_busy = true
			await _hop_out_of_bed()
			_busy = false
			_update_lighting()
			if player != null:
				player._refresh_prompt()
		return
	_busy = true
	_sync_nest_controls_visibility()
	if player != null:
		player.ui_locked = true
	AudioSystem.play_chirp("player_baby")
	if _lullaby_rect != null and _lullaby_lbl != null:
		_lullaby_lbl.text = DataRegistry.loc("DLG_SLEEP_LULLABY")
		var tw_in := create_tween()
		tw_in.set_parallel(true)
		tw_in.tween_property(_lullaby_rect, "color:a", 0.92, 0.42)
		tw_in.tween_property(_lullaby_lbl, "modulate:a", 1.0, 0.42)
		await tw_in.finished
	var pre_sleep_summary: Dictionary = FluffSystem.build_day_summary_snapshot()
	var sleep_kind := TimeSystem.sleep_rest()
	FluffSystem.apply_sleep_rest()
	_update_lighting()
	await get_tree().create_timer(0.48).timeout
	if _lullaby_rect != null and _lullaby_lbl != null:
		var tw_out := create_tween()
		tw_out.set_parallel(true)
		tw_out.tween_property(_lullaby_rect, "color:a", 0.0, 0.42)
		tw_out.tween_property(_lullaby_lbl, "modulate:a", 0.0, 0.36)
		await tw_out.finished
	_spawn_burst(burst_pos, Color(0.80, 0.94, 1.0, 0.98))
	AudioSystem.play_soft_wakeup()
	await get_tree().create_timer(0.32).timeout
	await _hop_out_of_bed()
	if player != null:
		player.ui_locked = _ui_locked
		player._refresh_prompt()
	_busy = false
	_sync_nest_controls_visibility()
	_update_lighting()
	if sleep_kind == "morning":
		# Refresh tomorrow hooks with the brand new morning state while keeping yesterday's tallies!
		var fresh_hooks: Dictionary = FluffSystem.build_day_summary_snapshot()
		pre_sleep_summary["tomorrow_hooks"] = fresh_hooks.get("tomorrow_hooks", pre_sleep_summary.get("tomorrow_hooks", []))
		pre_sleep_summary["rainbow_buttons"] = FluffSystem.rainbow_buttons
		EventBus.day_summary_requested.emit(pre_sleep_summary)
	elif nest_id == "royal" and FluffSystem.get_nest_rest_bonus_sec() > 0:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLEPT_COZY_BONUS") % [FluffSystem.get_nest_cozy_score(), FluffSystem.get_nest_rest_bonus_sec()])
	else:
		var toast_key := "TOAST_SLEPT_MORNING" if sleep_kind == "morning" else "TOAST_SLEPT_NAP"
		EventBus.toast_message.emit(DataRegistry.loc(toast_key))


func _spawn_burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 10
	p.lifetime = 0.65
	p.direction = Vector2.UP
	p.spread = 150.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 26.0
	p.gravity = Vector2(0.0, 12.0)
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.2
	p.color = col
	SparkleFx.style(p, "star")
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(0.9)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


func _process(delta: float) -> void:
	_clock += delta
	if _in_bed and not _busy:
		_bed_rest_accum += delta
		if _bed_rest_accum >= 1.8:
			_bed_rest_accum = 0.0
			if FluffSystem.fluffiness < 100:
				FluffSystem.change_fluffiness(3)
	_update_camera_position(minf(1.0, delta * 9.0))
	_update_lighting()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp := get_viewport().get_canvas_transform() * world_pos
	return vp / _zoom_level


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var night_mix := 0.28 if TimeSystem.is_night() else 0.0
	if nest_id == "royal":
		if FluffSystem.nest_theme == "starlight_loft":
			night_mix = maxf(night_mix, 0.22)
		elif FluffSystem.nest_theme == "dragon_velvet":
			night_mix = maxf(night_mix, 0.10)
	if _in_bed:
		night_mix = maxf(night_mix, 0.16)
	if _lamp_pos != Vector2.ZERO and not _lamp_lit:
		night_mix = maxf(night_mix, 0.22)
	var virtual_res := get_viewport_rect().size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick: float = 0.94 + 0.06 * sin(_clock * 4.5)
	var hearth_pulse: float = _live_hearth_fx.get_flicker() if (_live_hearth_fx != null and is_instance_valid(_live_hearth_fx)) else sin(_clock * 6.5)
	var hearth_rad: float = 84.0 + hearth_pulse * 6.5
	var hearth_pow: float = clampf(1.0 + hearth_pulse * 0.08, 0.88, 1.12)
	var win_tint: Vector4 = NestWeatherWindow.get_window_light_tint()
	var win_pow: float = 0.64 if TimeSystem.is_night() else (0.92 if NestWeatherWindow.is_golden_hour(TimeSystem.hour_48) else 0.85)
	var center_pow := 0.32 if (_lamp_pos != Vector2.ZERO and not _lamp_lit) else 0.55
	var lights: Array[Array] = []
	if _current_floor == 0:
		lights = [
			[Vector2(108.0, 74.0), 74.0, 0.90 * flick, Vector4(1.0, 0.78, 0.38, 1.0)],
			[Vector2(212.0, 74.0), 74.0, 0.90 * flick, Vector4(1.0, 0.78, 0.38, 1.0)],
			[Vector2(216.0, 90.0), 68.0, 0.85 * flick, Vector4(1.0, 0.76, 0.36, 1.0)],
			[Vector2(160.0, 134.0), 105.0, 0.50 if not _lamp_lit else 0.68, Vector4(1.0, 0.88, 0.62, 1.0)],
		]
	else:
		lights = [
			[_hearth_pos + Vector2(0.0, -14.0), hearth_rad, hearth_pow, Vector4(1.0, 0.75, 0.32, 1.0)],
			[Vector2(108.0, 74.0), 68.0, win_pow, win_tint],
			[Vector2(212.0, 74.0), 68.0, win_pow, win_tint],
			[Vector2(160.0, 134.0), 72.0, center_pow, Vector4(1.0, 0.88, 0.58, 1.0)],
		]
	if _mirror_pos != Vector2.ZERO:
		lights.append([_mirror_pos + Vector2(0.0, -22.0), 54.0, 0.80, Vector4(0.62, 0.86, 1.0, 1.0)])
	if _lamp_pos != Vector2.ZERO and _lamp_lit:
		lights.append([_lamp_pos + Vector2(0.0, -14.0), 76.0, 0.92 * flick, Vector4(1.0, 0.84, 0.42, 1.0)])
	if _tunnel_pos != Vector2.ZERO:
		lights.append([_tunnel_pos + Vector2(0.0, -14.0), 66.0, 0.90 * flick, Vector4(0.54, 0.94, 0.78, 1.0)])
	for dl in _decor_lights:
		lights.append([dl[0], dl[1], float(dl[2]) * flick, dl[3]])

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < lights.size():
			var item: Array = lights[i]
			var vp := _world_to_virtual(item[0] as Vector2)
			pos_rad.append(Vector4(vp.x, vp.y, float(item[1]), float(item[2])))
			cols.append(item[3] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", mini(lights.size(), MAX_LIGHTS))
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
