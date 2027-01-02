class_name MorningFairOverlay
extends Control

## «Утренняя пух-ярмарка у Пекарни Гнездюха»
## Cozy 45-second real-time bakery & tea counter rush minigame with 3D-animated Popushok guests,
## special VIP visitors (Оци, Дракон Ларн, Хозяин болот), real inventory ×2 tip synergy,
## «АНШЛАГ!» fever streaks, and village/flock/museum perk bonuses.

const PANEL_SIZE := Vector2(968.0, 614.0)
const STAGE_SIZE := Vector2(876.0, 290.0)
const SHIFT_DURATION := 45.0
const ANSHLAG_STREAK := 3
const COUNTER_TOP_Y := 214.0
const LANE_XS: Array[float] = [245.0, 438.0, 631.0]
const CUSTOMER_Y := 196.0

# Symmetrical 16-bit storybook UI assets
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_IN_HALL := "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED := "res://assets/original/ui/museum_badge_locked.png"

# Verified storybook counter & dish assets (loaded safely with runtime Image fallback)
const PATH_RAINBOW_BTN := "res://assets/original/icons/icon_rainbow_button.png"
const PATH_STAR_TROPHY := "res://assets/original/icons/icon_star_trophy.png"
const PATH_BELL_ICON := "res://assets/original/icons/icon_human_bell.png"
const PATH_HEADER_PIE := "res://assets/original/icons/dish_berry_pie.png"
const PATH_SKY_BG := "res://assets/original/ui/minigame_belyash_sky_bg.png"
const PATH_HILLS_MID := "res://assets/original/ui/minigame_belyash_hills_mid.png"
const PATH_BAKERY_OVEN := "res://assets/original/interior/prop_bakery_oven.png"
const PATH_BERRY_CRATES := "res://assets/original/interior/prop_fruit_berry_crates.png"
const PATH_MIDNIGHT_FRONT := "res://assets/original/ui/darkside_midnight_patrol.png"
const TEX_FAIR_SAMOVAR: Texture2D = preload("res://assets/original/props/mw12_fair_samovar.png")
const TEX_FAIR_AWNING_CAP_L: Texture2D = preload("res://assets/original/props/mw13_fair_awning_cap_l.png")
const TEX_FAIR_AWNING_TILE: Texture2D = preload("res://assets/original/props/mw13_fair_awning_tile.png")
const TEX_FAIR_AWNING_CAP_R: Texture2D = preload("res://assets/original/props/mw13_fair_awning_cap_r.png")

const TREE_PATHS: Array[String] = [
	"res://assets/placeholder/glade_nest/tree_blossom_elder.png",
	"res://assets/placeholder/glade_nest/tree_birch_tall.png",
	"res://assets/placeholder/glade_nest/tree_maple_amber.png",
	"res://assets/placeholder/glade_nest/tree_rowan_berries.png",
]

# 6 Signature Popuhovo Counter Treats (bound to hotkeys [1]–[6])
const MENU_DISHES: Array[Dictionary] = [
	{
		"id": "strawberry",
		"name": "Клубника свежая",
		"short": "Клубника",
		"icon": "res://assets/original/icons/berry_strawberry.png",
		"base_tips": 10,
		"accent": Color("#f06c86"),
	},
	{
		"id": "meadow_tea",
		"name": "Луговой чай",
		"short": "Луговой чай",
		"icon": "res://assets/original/icons/craft_meadow_tea.png",
		"base_tips": 12,
		"accent": Color("#78c98a"),
	},
	{
		"id": "warm_bun",
		"name": "Тёплая булочка",
		"short": "Булочка",
		"icon": "res://assets/original/icons/dish_warm_bun.png",
		"base_tips": 12,
		"accent": Color("#e8a852"),
	},
	{
		"id": "berry_pie",
		"name": "Ягодный пирог",
		"short": "Ягод. пирог",
		"icon": "res://assets/original/icons/dish_berry_pie.png",
		"base_tips": 15,
		"accent": Color("#c96ae0"),
	},
	{
		"id": "belyash_hot",
		"name": "Горячий беляш",
		"short": "Беляш",
		"icon": "res://assets/original/icons/item_belyash_hot.png",
		"base_tips": 16,
		"accent": Color("#e6853c"),
	},
	{
		"id": "aurora_tea",
		"name": "Чай сияния",
		"short": "Чай сияния",
		"icon": "res://assets/original/icons/craft_aurora_tea.png",
		"base_tips": 18,
		"accent": Color("#70d6f0"),
	},
]

const REGULAR_GUESTS: Array[Dictionary] = [
	{"species": "snezhik", "name": "Снежинка", "mode": "fly", "thanks": "Снежное спасибо!"},
	{"species": "mint_popuh", "name": "Мятный попух", "mode": "walk", "thanks": "Свежо и душисто!"},
	{"species": "strawberry_popuh", "name": "Клубничка", "mode": "walk", "thanks": "Сладенько-пресладенько!"},
	{"species": "blueberry_popuh", "name": "Черничный", "mode": "walk", "thanks": "Чудесный завтрак!"},
	{"species": "solar_popuh", "name": "Солнечный", "mode": "fly", "thanks": "Лучик радости!"},
	{"species": "midnight_popuh", "name": "Полуночный", "mode": "fly", "thanks": "Звёздный вкус!"},
	{"species": "gnezdyuh", "name": "Гнездюх", "mode": "walk", "thanks": "Пышнее не бывает!"},
]

const VIP_GUESTS: Array[Dictionary] = [
	{
		"id": "otsi",
		"name": "Оци",
		"badge": "★ ×2.5",
		"tip_mult": 2.5,
		"dishes": ["meadow_tea", "aurora_tea"],
		"order_lines": {
			"meadow_tea": "Двойной ароматный медовый чай!",
			"aurora_tea": "Кофе-чай с искрами сияния!",
		},
		"thanks": "Восхитительно! Аромат на всю поляну!",
		"portrait": "res://assets/original/ui/portrait_otsi.png",
		"fallback_portrait": "res://assets/original/ui/portrait_otsi.png",
		"happy_portrait": "res://assets/original/ui/portrait_otsi_happy.png",
		"blink_portrait": "res://assets/original/ui/portrait_otsi_blink.png",
		"frame": "res://assets/original/ui/ui_portrait_frame_otsi.png",
		"bg": "res://assets/original/ui/ui_portrait_bg_otsi.png",
		"aura": Color("#ff98a8"),
	},
	{
		"id": "larn",
		"name": "Дракон Ларн",
		"badge": "★ ×2.5",
		"tip_mult": 2.5,
		"dishes": ["berry_pie", "aurora_tea"],
		"order_lines": {
			"berry_pie": "Снежный ягодный пирог!",
			"aurora_tea": "Чай Северного сияния!",
		},
		"thanks": "Благороднейшее угощение! Благодарю!",
		"portrait": "res://assets/original/ui/portrait_larn.png",
		"fallback_portrait": "res://assets/original/ui/portrait_larn.png",
		"happy_portrait": "res://assets/original/ui/portrait_larn_happy.png",
		"blink_portrait": "res://assets/original/ui/portrait_larn_blink.png",
		"frame": "res://assets/original/ui/ui_portrait_frame_larn.png",
		"bg": "res://assets/original/ui/ui_portrait_bg_larn.png",
		"aura": Color("#8cd4ff"),
	},
	{
		"id": "swamp_master",
		"name": "Хозяин болот",
		"badge": "★ ×3",
		"tip_mult": 3.0,
		"dishes": ["belyash_hot"],
		"order_lines": {
			"belyash_hot": "Горячий беляш Гнездюха!",
		},
		"thanks": "Вот это жар и хруст! Щедрые чаевые!",
		"portrait": "res://assets/original/ui/portrait_swamp_master.png",
		"fallback_portrait": "res://assets/original/ui/portrait_swamp_master.png",
		"happy_portrait": "res://assets/original/ui/portrait_swamp_master_happy.png",
		"blink_portrait": "res://assets/original/ui/portrait_swamp_master_blink.png",
		"frame": "res://assets/original/ui/ui_portrait_frame_swamp.png",
		"bg": "res://assets/original/ui/ui_portrait_bg_swamp.png",
		"aura": Color("#86e8a6"),
	},
]

const MISS_QUOTES: Array[String] = [
	"Пока никто не просил!",
	"Гости ждут другое угощение!",
	"Глянь на облачка заказов!",
]


# ==============================================================================
# SHARED SAFE TEXTURE CACHE & 16-BIT PLAQUE DRAWING HELPERS
# ==============================================================================

class FairArt extends RefCounted:
	static var _cache: Dictionary = {}

	static func load_tex(path: String, fallback_path: String = "") -> Texture2D:
		var t: Texture2D = _load_one(path)
		if t != null:
			return t
		if not fallback_path.is_empty():
			return _load_one(fallback_path)
		return null

	static func _load_one(path: String) -> Texture2D:
		if path.is_empty():
			return null
		if _cache.has(path):
			var cached: Variant = _cache.get(path, null)
			return cached as Texture2D if cached is Texture2D else null
		var result: Texture2D = null
		if ResourceLoader.exists(path):
			var res: Resource = ResourceLoader.load(path)
			if res is Texture2D:
				result = res as Texture2D
		if result == null:
			var abs_p: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_p):
				var img: Image = Image.load_from_file(abs_p)
				if img != null and not img.is_empty():
					result = ImageTexture.create_from_image(img)
		_cache[path] = result
		return result

	static func get_dish_tex(dish_id: String) -> Texture2D:
		for d: Dictionary in MENU_DISHES:
			if str(d.get("id", "")) == dish_id:
				var primary: String = str(d.get("icon", ""))
				var alt: String = str(d.get("alt_icon", ""))
				var tex: Texture2D = load_tex(primary, alt)
				if tex != null:
					return tex
		var ml: MainLoop = Engine.get_main_loop()
		if ml is SceneTree:
			var tree: SceneTree = ml as SceneTree
			if tree.root != null and tree.root.has_node("DataRegistry"):
				var reg: Node = tree.root.get_node("DataRegistry")
				if reg != null and reg.has_method("get_item"):
					var item_v: Variant = reg.call("get_item", dish_id)
					if item_v is Dictionary:
						var ip: String = str((item_v as Dictionary).get("icon", ""))
						return load_tex(ip)
		return null

	static func get_dish_index(dish_id: String) -> int:
		for i: int in range(MENU_DISHES.size()):
			if str(MENU_DISHES[i].get("id", "")) == dish_id:
				return i
		return 0

	static func get_dish_meta(dish_id: String) -> Dictionary:
		for d: Dictionary in MENU_DISHES:
			if str(d.get("id", "")) == dish_id:
				return d
		return MENU_DISHES[0]

	static func get_species_front_tex(species_id: String) -> Texture2D:
		if species_id == "midnight_popuh":
			return load_tex(PATH_MIDNIGHT_FRONT, "res://assets/original/ui/turn3d/midnight_popuh_front34.png")
		var path: String = PopuhovoTheme.get_portrait_path(species_id, "")
		return load_tex(path)

	static func get_species_variant_tex(species_id: String, suffix: String) -> Texture2D:
		if species_id == "midnight_popuh":
			return null
		var base: String = PopuhovoTheme.get_portrait_path(species_id, "").trim_suffix(".png")
		return load_tex("%s_%s.png" % [base, suffix])

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.245, 0.135, 0.068, 0.94),
		gold_col: Color = Color(0.88, 0.70, 0.30, 0.96),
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
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.08, 0.04, 0.02, 0.34 * a))
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.95, 0.76, 0.22 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.09, 0.04, 0.02, 0.20 * a))
		ci.draw_rect(r, Color(0.24, 0.12, 0.05, 0.98 * a), false, 2.0)
		ci.draw_rect(Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a), false, 1.5)
		var stud := Color(minf(1.0, gold_col.r + 0.14), minf(1.0, gold_col.g + 0.14), minf(1.0, gold_col.b + 0.12), 0.96 * a)
		for cp: Vector2 in [
			Vector2(x + 4.0, y + 4.0),
			Vector2(x + rw - 6.0, y + 4.0),
			Vector2(x + 4.0, y + rh - 6.0),
			Vector2(x + rw - 6.0, y + rh - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud)

	static func draw_pixel_heart(ci: CanvasItem, center: Vector2, scale_px: float, col: Color, outline: Color = Color(0.28, 0.08, 0.10, 0.92)) -> void:
		var s: float = maxf(1.5, floorf(scale_px))
		var x: float = floorf(center.x)
		var y: float = floorf(center.y)
		if outline.a > 0.05:
			ci.draw_rect(Rect2(x - s * 2.5 - 1.0, y - s * 1.5 - 1.0, s * 2.0 + 2.0, s * 2.0 + 2.0), outline)
			ci.draw_rect(Rect2(x + s * 0.5 - 1.0, y - s * 1.5 - 1.0, s * 2.0 + 2.0, s * 2.0 + 2.0), outline)
			ci.draw_rect(Rect2(x - s * 2.0 - 1.0, y - s * 0.2, s * 4.0 + 2.0, s * 1.6 + 1.0), outline)
			ci.draw_rect(Rect2(x - s * 1.0 - 1.0, y + s * 1.1, s * 2.0 + 2.0, s * 1.3 + 1.0), outline)
		ci.draw_rect(Rect2(x - s * 2.5, y - s * 1.5, s * 2.0, s * 2.0), col)
		ci.draw_rect(Rect2(x + s * 0.5, y - s * 1.5, s * 2.0, s * 2.0), col)
		ci.draw_rect(Rect2(x - s * 2.0, y - s * 0.2, s * 4.0, s * 1.5), col)
		ci.draw_rect(Rect2(x - s * 1.0, y + s * 1.0, s * 2.0, s * 1.2), col)
		ci.draw_rect(Rect2(x - s * 1.8, y - s * 1.1, s * 0.9, s * 0.9), Color(1.0, 0.95, 0.96, 0.65 * col.a))


# ==============================================================================
# CRISP LINEAR CYRILLIC TEXT OVERLAY FOR THE BAKERY COUNTER STAGE
# ==============================================================================

class MorningFairStageTextLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as MorningFairStageCanvas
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
		var fbody: Font = body_font if body_font != null else bold_font

		# Fever banner ribbon at top-center beneath awning during АНШЛАГ!
		if st.phase == "running" and st.streak >= ANSHLAG_STREAK:
			var pulse: float = 0.5 + 0.5 * sin(st.clock * 7.5)
			var bw: float = 296.0
			var bh: float = 22.0
			var br := Rect2((w - bw) * 0.5, 30.0, bw, bh)
			FairArt.draw_walnut_plaque(
				self,
				br,
				Color(0.36, 0.14, 0.05, 0.94),
				Color("#ffe46b").lerp(Color("#ffb038"), pulse * 0.45),
				1.0
			)
			var ftxt: String = "★ АНШЛАГ! СЕРИЯ %d · ×2 ЧАЕВЫЕ! ★" % st.streak
			draw_string(bold_font, Vector2(br.position.x + 7.0, br.position.y + 16.0), ftxt, HORIZONTAL_ALIGNMENT_CENTER, bw - 14.0, 12, Color(0.10, 0.04, 0.01, 0.85))
			draw_string(bold_font, Vector2(br.position.x + 6.0, br.position.y + 15.0), ftxt, HORIZONTAL_ALIGNMENT_CENTER, bw - 14.0, 12, Color("#fff29c"))

		# Customer thought-bubble text, VIP tags, nameplates, and served thank-you quotes
		for lane_i: int in range(3):
			var c_v: Variant = st.lanes[lane_i]
			if not (c_v is Dictionary):
				continue
			var c: Dictionary = c_v as Dictionary
			if c.is_empty():
				continue
			var cstate: String = str(c.get("state", ""))
			var is_vip: bool = bool(c.get("is_vip", false))
			var cx: float = float(c.get("x", LANE_XS[lane_i]))
			var cname: String = str(c.get("name", ""))

			# Nameplate on the counter wood directly in front of each guest
			if cstate == "approaching" or cstate == "waiting" or cstate == "served":
				var np_w: float = 152.0 if is_vip else 132.0
				var np_h: float = 22.0
				var np_r := Rect2(LANE_XS[lane_i] - np_w * 0.5, COUNTER_TOP_Y + 26.0, np_w, np_h)
				var np_fill: Color = Color(0.32, 0.14, 0.07, 0.94) if is_vip else Color(0.24, 0.13, 0.065, 0.90)
				var np_border: Color = Color("#f8ce54") if is_vip else Color("#c99944")
				FairArt.draw_walnut_plaque(self, np_r, np_fill, np_border, 0.96)
				var tag_txt: String = "%s %s" % [str(c.get("vip_badge", "★")), cname] if is_vip else cname
				var tag_col: Color = Color("#ffeb8a") if is_vip else Color("#fff4d8")
				draw_string(bold_font, Vector2(np_r.position.x + 5.0, np_r.position.y + 15.0), tag_txt, HORIZONTAL_ALIGNMENT_CENTER, np_w - 10.0, 11, tag_col)

			if cstate == "waiting":
				var br: Rect2 = st.get_bubble_rect(lane_i)
				var dish_id: String = str(c.get("dish_id", "strawberry"))
				var dish_idx: int = FairArt.get_dish_index(dish_id)
				var dmeta: Dictionary = FairArt.get_dish_meta(dish_id)
				var dshort: String = str(dmeta.get("short", "Угощение"))
				var inv_cnt: int = FluffSystem.get_item_count(dish_id)

				# Hotkey pill [1]-[6] in top-right of bubble
				var hk_x: float = br.position.x + br.size.x - 28.0
				var hk_y: float = br.position.y + 17.0
				draw_string(bold_font, Vector2(hk_x, hk_y), "[%d]" % (dish_idx + 1), HORIZONTAL_ALIGNMENT_RIGHT, 22.0, 12, Color("#6b3812"))

				# Dish name right next to the 36x36 dish icon
				var text_x: float = br.position.x + 50.0
				var text_w: float = br.size.x - 76.0
				draw_string(bold_font, Vector2(text_x, br.position.y + 21.0), dshort, HORIZONTAL_ALIGNMENT_LEFT, text_w, 13, PopuhovoTheme.INK_DARK)

				# Second line: VIP order flavor or Inventory ×2 synergy tag!
				if is_vip:
					var order_note: String = str(c.get("vip_short_line", str(c.get("vip_badge", "★ Почётный гость"))))
					var sub_col: Color = Color("#8f2414") if inv_cnt <= 0 else Color("#9e4e06")
					if inv_cnt > 0:
						order_note = "★ Из корзинки ×2!"
					draw_string(fbody, Vector2(text_x, br.position.y + 38.0), order_note, HORIZONTAL_ALIGNMENT_LEFT, br.size.x - 58.0, 11, sub_col)
				elif inv_cnt > 0:
					draw_string(bold_font, Vector2(text_x, br.position.y + 38.0), "★ Из корзинки ×2!", HORIZONTAL_ALIGNMENT_LEFT, br.size.x - 58.0, 11, Color("#9e4e06"))
				else:
					var hover_note: String = "Нажми — подать!" if st.hovered_lane == lane_i else "Ждёт заказ · от Гнездюха"
					draw_string(fbody, Vector2(text_x, br.position.y + 38.0), hover_note, HORIZONTAL_ALIGNMENT_LEFT, br.size.x - 58.0, 10, Color("#5e3e24"))

			elif cstate == "served":
				var thanks: String = str(c.get("thanks", "Вкуснотища!"))
				var st_t: float = float(c.get("state_timer", 0.0))
				var alpha: float = clampf(1.0 - maxf(0.0, st_t - 0.55) / 0.40, 0.0, 1.0)
				var tw: float = clampf(float(thanks.length()) * 7.2 + 24.0, 134.0, 224.0)
				var tr := Rect2(clampf(cx - tw * 0.5, 16.0, w - tw - 16.0), 62.0 - st_t * 14.0, tw, 28.0)
				FairArt.draw_walnut_plaque(self, tr, Color(0.99, 0.96, 0.87, 0.96), Color("#d99a2e"), alpha)
				draw_string(bold_font, Vector2(tr.position.x + 8.0, tr.position.y + 18.0), thanks, HORIZONTAL_ALIGNMENT_CENTER, tw - 16.0, 12, Color(0.24, 0.11, 0.04, alpha))

			elif cstate == "leaving_sad":
				var sad_t: float = float(c.get("state_timer", 0.0))
				var alpha: float = clampf(1.0 - sad_t / 0.55, 0.0, 1.0)
				var sr := Rect2(clampf(cx - 78.0, 16.0, w - 172.0), 74.0, 156.0, 26.0)
				FairArt.draw_walnut_plaque(self, sr, Color(0.96, 0.91, 0.86, 0.92), Color("#a86250"), alpha)
				draw_string(fbody, Vector2(sr.position.x + 6.0, sr.position.y + 17.0), "Зайду попозже...", HORIZONTAL_ALIGNMENT_CENTER, 144.0, 11, Color(0.42, 0.18, 0.14, alpha))

		# Cozy side props labels (very subtle)
		var samovar_tag := Rect2(14.0, h - 26.0, 108.0, 20.0)
		FairArt.draw_walnut_plaque(self, samovar_tag, Color(0.22, 0.11, 0.05, 0.86), Color("#d6a244"), 0.92)
		draw_string(bold_font, Vector2(samovar_tag.position.x + 4.0, samovar_tag.position.y + 14.0), "Самовар и печь", HORIZONTAL_ALIGNMENT_CENTER, 100.0, 10, Color("#f7e3b2"))

		var bell_tag := Rect2(w - 122.0, h - 26.0, 108.0, 20.0)
		FairArt.draw_walnut_plaque(self, bell_tag, Color(0.22, 0.11, 0.05, 0.86), Color("#d6a244"), 0.92)
		draw_string(bold_font, Vector2(bell_tag.position.x + 4.0, bell_tag.position.y + 14.0), "Прилавок [1–6]", HORIZONTAL_ALIGNMENT_CENTER, 100.0, 10, Color("#f7e3b2"))

		# Floating score / tips / miss popups
		for pp: Dictionary in st.popups:
			var age: float = float(pp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pp.get("max_age", 1.1)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var px: float = float(pp.get("x", w * 0.5))
			var py: float = float(pp.get("y", 120.0)) - t * 38.0
			var txt: String = str(pp.get("text", ""))
			var col_v: Variant = pp.get("color", Color("#ffe878"))
			var col: Color = col_v as Color if col_v is Color else Color("#ffe878")
			var fsz: int = int(pp.get("size", 16))
			var alpha: float = 1.0 - pow(t, 1.65)
			draw_string(bold_font, Vector2(px - 139.0, py + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 280.0, fsz, Color(0.09, 0.04, 0.02, 0.88 * alpha))
			draw_string(bold_font, Vector2(px - 140.0, py), txt, HORIZONTAL_ALIGNMENT_CENTER, 280.0, fsz, Color(col.r, col.g, col.b, alpha))


# ==============================================================================
# INTERACTIVE PIXEL-ART BAKERY COUNTER STAGE CANVAS
# ==============================================================================

class MorningFairStageCanvas extends Control:
	signal hud_changed()
	signal dish_feedback(dish_id: String, matched: bool)
	signal shift_finished(stats: Dictionary)

	var phase: String = "ready"  # "ready" | "running" | "finished"
	var clock: float = 0.0
	var time_left: float = SHIFT_DURATION
	var score: int = 0
	var served_count: int = 0
	var vip_served_count: int = 0
	var inv_served_count: int = 0
	var missed_count: int = 0
	var streak: int = 0
	var max_streak: int = 0
	var hovered_lane: int = -1
	var highlight_dish_id: String = ""

	# 3 Customer lanes (each empty Dictionary or active customer Dictionary)
	var lanes: Array[Dictionary] = [{}, {}, {}]
	var particles: Array[Dictionary] = []
	var popups: Array[Dictionary] = []
	var clouds: Array[Dictionary] = []

	var _spawn_timer: float = 0.25
	var _spawned_total: int = 0
	var _vip_cycle_idx: int = 0
	var _regular_bag: Array[int] = []
	var _steam_cd: float = 0.0
	var _fever_spark_cd: float = 0.0
	var _bell_jingle: float = 0.0
	var _counter_shake: float = 0.0
	var _miss_quote_idx: int = 0
	var _served_coaster_dish: Array[String] = ["", "", ""]
	var _served_coaster_timer: Array[float] = [0.0, 0.0, 0.0]

	var _text_layer: MorningFairStageTextLayer

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_init_clouds()
		_text_layer = MorningFairStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _init_clouds() -> void:
		clouds.clear()
		for i: int in range(5):
			clouds.append({
				"x": 60.0 + float(i) * 190.0,
				"y": 48.0 + float(i % 2) * 18.0,
				"w": 64.0 + float(i % 3) * 18.0,
				"spd": 9.0 + float(i % 3) * 4.5,
			})

	func get_bubble_rect(lane_idx: int) -> Rect2:
		var lx: float = LANE_XS[clampi(lane_idx, 0, 2)]
		var bw: float = 172.0
		var bh: float = 68.0
		return Rect2(lx - bw * 0.5, 58.0, bw, bh)

	func get_lane_hit_rect(lane_idx: int) -> Rect2:
		var lx: float = LANE_XS[clampi(lane_idx, 0, 2)]
		return Rect2(lx - 92.0, 52.0, 184.0, 212.0)

	func get_waiting_dish_ids() -> Array[String]:
		var out: Array[String] = []
		for lane_i: int in range(3):
			var c: Dictionary = lanes[lane_i]
			if not c.is_empty() and str(c.get("state", "")) == "waiting":
				var did: String = str(c.get("dish_id", ""))
				if not did.is_empty() and not out.has(did):
					out.append(did)
		return out

	func reset_to_ready() -> void:
		phase = "ready"
		time_left = SHIFT_DURATION
		score = 0
		served_count = 0
		vip_served_count = 0
		inv_served_count = 0
		missed_count = 0
		streak = 0
		max_streak = 0
		hovered_lane = -1
		highlight_dish_id = ""
		lanes = [{}, {}, {}]
		_served_coaster_dish = ["", "", ""]
		_served_coaster_timer = [0.0, 0.0, 0.0]
		particles.clear()
		popups.clear()
		_spawn_timer = 0.25
		_spawned_total = 0
		_vip_cycle_idx = randi() % VIP_GUESTS.size()
		_regular_bag.clear()
		_bell_jingle = 0.0
		_counter_shake = 0.0
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()
		hud_changed.emit()

	func start_shift() -> void:
		reset_to_ready()
		phase = "running"
		_bell_jingle = 1.0
		AudioSystem.play_nest_guest_bell()
		# Immediately welcome two guests so the morning rush feels lively from second 1!
		_spawn_customer_in_lane(0, true)
		_spawn_customer_in_lane(1, false)
		_spawn_timer = 1.15
		_spawn_burst(Vector2(STAGE_SIZE.x - 66.0, 198.0), 14, "star", [Color("#ffe578"), Color("#fff7cf"), Color("#ffbe78")])
		add_popup(STAGE_SIZE.x * 0.5, 118.0, "★ Дзинь-дзинь! Ярмарка открыта! ★", Color("#ffe87a"), 17)
		hud_changed.emit()

	func _has_bakery_tip_bonus() -> bool:
		return FluffSystem.get_village_upgrade_level("bakery") >= 2

	func _has_bakery_vip_bonus() -> bool:
		return FluffSystem.get_village_upgrade_level("bakery") >= 3

	func _has_strawberry_companion() -> bool:
		return FluffSystem.has_flock_companion("strawberry_popuh")

	func _has_royal_feast_perk() -> bool:
		return FluffSystem.has_museum_perk("royal_feast")

	func get_tip_perk_multiplier() -> float:
		var mult: float = 1.0
		if _has_bakery_tip_bonus():
			mult += 0.25
		if _has_strawberry_companion():
			mult += 0.15
		if _has_royal_feast_perk():
			mult += 0.25
		return mult

	func _next_regular_index() -> int:
		if _regular_bag.is_empty():
			for i: int in range(REGULAR_GUESTS.size()):
				_regular_bag.append(i)
			_regular_bag.shuffle()
		var idx: int = int(_regular_bag.pop_back())
		return clampi(idx, 0, REGULAR_GUESTS.size() - 1)

	func _pick_free_lane() -> int:
		var free_lanes: Array[int] = []
		for i: int in range(3):
			if lanes[i].is_empty():
				free_lanes.append(i)
		if free_lanes.is_empty():
			return -1
		return free_lanes[randi() % free_lanes.size()]

	func _active_waiting_or_approaching_count() -> int:
		var cnt: int = 0
		for i: int in range(3):
			if not lanes[i].is_empty():
				var st: String = str(lanes[i].get("state", ""))
				if st == "approaching" or st == "waiting":
					cnt += 1
		return cnt

	func _spawn_customer_in_lane(lane_idx: int, allow_no_vip: bool = false) -> void:
		if lane_idx < 0 or lane_idx >= 3 or not lanes[lane_idx].is_empty():
			return
		_spawned_total += 1
		var vip_every: int = 2 if _has_bakery_vip_bonus() else 3
		var is_vip: bool = (not allow_no_vip) and (_spawned_total % vip_every == 0)

		var elapsed_ratio: float = clampf((SHIFT_DURATION - time_left) / SHIFT_DURATION, 0.0, 1.0)
		var patience_mult: float = 1.20 if _has_strawberry_companion() else 1.0
		var start_side: float = -1.0 if lane_idx == 0 else (1.0 if lane_idx == 2 else (-1.0 if randf() < 0.5 else 1.0))
		var target_x: float = LANE_XS[lane_idx]
		var start_x: float = target_x + start_side * 104.0
		var walk_dir_x: float = -start_side

		if is_vip:
			var vdef: Dictionary = VIP_GUESTS[_vip_cycle_idx % VIP_GUESTS.size()]
			_vip_cycle_idx += 1
			var vdishes_v: Variant = vdef.get("dishes", ["meadow_tea"])
			var vdishes: Array = vdishes_v as Array if vdishes_v is Array else ["meadow_tea"]
			var dish_id: String = str(vdishes[randi() % vdishes.size()])
			var olines_v: Variant = vdef.get("order_lines", {})
			var olines: Dictionary = olines_v as Dictionary if olines_v is Dictionary else {}
			var short_line: String = str(olines.get(dish_id, str(vdef.get("badge", "★ Почётный гость"))))
			var max_pat: float = lerpf(13.0, 10.2, elapsed_ratio) * patience_mult
			lanes[lane_idx] = {
				"lane": lane_idx,
				"is_vip": true,
				"vip_id": str(vdef.get("id", "otsi")),
				"name": str(vdef.get("name", "Гость")),
				"vip_badge": str(vdef.get("badge", "★ ×2.5")),
				"vip_short_line": short_line,
				"tip_mult": float(vdef.get("tip_mult", 2.5)),
				"thanks": str(vdef.get("thanks", "Превосходно!")),
				"portrait": str(vdef.get("portrait", "")),
				"fallback_portrait": str(vdef.get("fallback_portrait", "")),
				"happy_portrait": str(vdef.get("happy_portrait", "")),
				"blink_portrait": str(vdef.get("blink_portrait", "")),
				"frame": str(vdef.get("frame", "")),
				"bg": str(vdef.get("bg", "")),
				"aura": vdef.get("aura", Color("#ffe082")),
				"dish_id": dish_id,
				"state": "approaching",
				"state_timer": 0.0,
				"approach_dur": 0.72,
				"start_x": start_x,
				"target_x": target_x,
				"x": start_x,
				"y": CUSTOMER_Y - 12.0,
				"patience": max_pat,
				"max_patience": max_pat,
				"blink_cd": randf_range(1.6, 3.6),
				"blink_t": 0.0,
				"spin_t": 0.0,
			}
			_spawn_burst(Vector2(target_x, CUSTOMER_Y - 36.0), 10, "star", [Color("#ffe578"), Color("#fff7cf"), vdef.get("aura", Color("#ffd890")) as Color])
			AudioSystem.play_pickup()
		else:
			var rdef: Dictionary = REGULAR_GUESTS[_next_regular_index()]
			var species_id: String = str(rdef.get("species", "snezhik"))
			var move_mode: String = str(rdef.get("mode", "walk"))
			var dish_id: String = _pick_varied_dish_id()
			var max_pat: float = lerpf(13.8, 10.6, elapsed_ratio) * patience_mult
			var rig := Popushok3DAnimator.TurnRig.new(species_id, walk_dir_x)
			rig.auto_face_velocity = false
			rig.set_yaw_direct(1.38 * walk_dir_x)
			rig.last_pos = Vector2(start_x, CUSTOMER_Y - 10.0)
			lanes[lane_idx] = {
				"lane": lane_idx,
				"is_vip": false,
				"species": species_id,
				"name": str(rdef.get("name", "Попушок")),
				"move_mode": move_mode,
				"tip_mult": 1.0,
				"thanks": str(rdef.get("thanks", "Вкуснотища!")),
				"dish_id": dish_id,
				"state": "approaching",
				"state_timer": 0.0,
				"approach_dur": 0.76,
				"start_x": start_x,
				"target_x": target_x,
				"x": start_x,
				"y": CUSTOMER_Y - 10.0,
				"walk_dir": walk_dir_x,
				"patience": max_pat,
				"max_patience": max_pat,
				"rig": rig,
			}

	func _pick_varied_dish_id() -> String:
		# Prefer dishes not currently duplicated across all waiting guests so the tray feels lively
		var active_ids: Array[String] = get_waiting_dish_ids()
		var candidates: Array[String] = []
		for d: Dictionary in MENU_DISHES:
			var did: String = str(d.get("id", ""))
			if not active_ids.has(did):
				candidates.append(did)
		if not candidates.is_empty() and randf() < 0.78:
			return candidates[randi() % candidates.size()]
		var pick: Dictionary = MENU_DISHES[randi() % MENU_DISHES.size()]
		return str(pick.get("id", "strawberry"))

	func serve_by_dish(dish_id: String) -> bool:
		if phase != "running":
			return false
		# Find the most urgent (lowest patience ratio) waiting customer wanting dish_id
		var best_lane: int = -1
		var lowest_ratio: float = 999.0
		for i: int in range(3):
			var c: Dictionary = lanes[i]
			if c.is_empty():
				continue
			if str(c.get("state", "")) != "waiting":
				continue
			if str(c.get("dish_id", "")) == dish_id:
				var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
				var ratio: float = float(c.get("patience", 0.0)) / max_p
				if ratio < lowest_ratio:
					lowest_ratio = ratio
					best_lane = i
		if best_lane >= 0:
			_complete_serve_lane(best_lane)
			dish_feedback.emit(dish_id, true)
			return true

		# Nobody wants that dish right now -> playful gentle wobble + small combo reset
		if streak > 0:
			streak = 0
		_counter_shake = 0.24
		var q: String = MISS_QUOTES[_miss_quote_idx % MISS_QUOTES.size()]
		_miss_quote_idx += 1
		add_popup(STAGE_SIZE.x * 0.5, 162.0, q, Color("#ffbfa0"), 14)
		AudioSystem.play_boing()
		dish_feedback.emit(dish_id, false)
		hud_changed.emit()
		return false

	func serve_lane_direct(lane_idx: int) -> bool:
		if phase != "running" or lane_idx < 0 or lane_idx >= 3:
			return false
		var c: Dictionary = lanes[lane_idx]
		if c.is_empty() or str(c.get("state", "")) != "waiting":
			return false
		var dish_id: String = str(c.get("dish_id", "strawberry"))
		_complete_serve_lane(lane_idx)
		dish_feedback.emit(dish_id, true)
		return true

	func _complete_serve_lane(lane_idx: int) -> void:
		var c: Dictionary = lanes[lane_idx]
		if c.is_empty():
			return
		var dish_id: String = str(c.get("dish_id", "strawberry"))
		var dmeta: Dictionary = FairArt.get_dish_meta(dish_id)
		var base_tips: float = float(dmeta.get("base_tips", 12))
		var is_vip: bool = bool(c.get("is_vip", false))
		var vip_mult: float = float(c.get("tip_mult", 1.0))

		# Real Inventory Synergy: consume 1 from FluffSystem.inventory for DOUBLE tips!
		var used_inventory: bool = false
		if FluffSystem.get_item_count(dish_id) > 0:
			used_inventory = FluffSystem.remove_item(dish_id, 1)
		if used_inventory:
			inv_served_count += 1

		# Speed bonus based on remaining patience
		var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
		var pat_ratio: float = clampf(float(c.get("patience", 0.0)) / max_p, 0.0, 1.0)
		var speed_bonus: float = 6.0 if pat_ratio >= 0.65 else (3.0 if pat_ratio >= 0.35 else 0.0)

		# Combo Flame Streak
		var prev_streak: int = streak
		streak += 1
		if streak > max_streak:
			max_streak = streak
		var fever_mult: float = 2.0 if streak >= ANSHLAG_STREAK else 1.0
		var inv_mult: float = 2.0 if used_inventory else 1.0
		var perk_mult: float = get_tip_perk_multiplier()

		var earned_pts: int = maxi(5, int(round((base_tips + speed_bonus) * vip_mult * inv_mult * fever_mult * perk_mult)))
		score += earned_pts
		served_count += 1
		if is_vip:
			vip_served_count += 1

		c["state"] = "served"
		c["state_timer"] = 0.0
		c["spin_t"] = 0.0
		_served_coaster_dish[lane_idx] = dish_id
		_served_coaster_timer[lane_idx] = 0.92
		_bell_jingle = 0.85

		var lx: float = LANE_XS[lane_idx]
		if not is_vip:
			var rig_v: Variant = c.get("rig", null)
			if rig_v is Popushok3DAnimator.TurnRig:
				var rig: Popushok3DAnimator.TurnRig = rig_v as Popushok3DAnimator.TurnRig
				rig.trigger_spin(1.0, 1.0 if lane_idx != 2 else -1.0, 11.5)
				rig.trigger_hop_squash(0.92, 1.08)

		# Joyful floating hearts & golden sparkles
		var heart_cols: Array[Color] = [Color("#ff7ca2"), Color("#ffb4c8"), Color("#ffe470")]
		_spawn_burst(Vector2(lx, CUSTOMER_Y - 34.0), 10 if is_vip else 7, "heart", heart_cols, 35.0, 95.0)
		_spawn_burst(Vector2(lx, CUSTOMER_Y - 22.0), 14 if (is_vip or used_inventory) else 8, "star", [Color("#ffe570"), Color("#fff8d0"), Color("#a8f2ff")], 45.0, 130.0)

		# Crisp floating tip popups
		var main_col: Color = Color("#ffe86b") if (is_vip or streak >= ANSHLAG_STREAK) else Color("#b8f7b0")
		var main_txt: String = "+%d ★" % earned_pts
		if is_vip:
			main_txt = "+%d ★ ПОЧЁТ!" % earned_pts
		add_popup(lx, 114.0, main_txt, main_col, 18 if is_vip else 16)

		if used_inventory:
			add_popup(lx, 90.0, "♥ Из корзинки! ×2 чаевые", Color("#ffd65c"), 13)
		if prev_streak < ANSHLAG_STREAK and streak == ANSHLAG_STREAK:
			add_popup(STAGE_SIZE.x * 0.5, 86.0, "★ АНШЛАГ! ×2 ЧАЕВЫЕ! ★", Color("#ffe45c"), 18)
			AudioSystem.play_rhythm_combo()
			AudioSystem.play_celebrate_chord()
		elif is_vip:
			AudioSystem.play_celebrate_chord()
		else:
			var pitch: float = 523.25 * pow(1.06, float(mini(streak, 10)))
			AudioSystem.play_popushok_chirp_pitch(pitch)
			AudioSystem.play_chirp(str(c.get("species", "snezhik")))

		hud_changed.emit()

	func _finish_shift() -> void:
		if phase == "finished":
			return
		phase = "finished"
		hovered_lane = -1
		AudioSystem.play_celebrate_chord()
		AudioSystem.play_nest_guest_bell()
		for lx: float in LANE_XS:
			_spawn_burst(Vector2(lx, 130.0), 14, "star", [Color("#ffe870"), Color("#ff96b2"), Color("#8ee8ff"), Color("#c4f7a8")], 50.0, 150.0)
		var buttons_reward: int = 0
		if served_count > 0:
			buttons_reward = clampi(int(round(float(score) / 55.0)) + vip_served_count, 2, 28)
		var stats := {
			"served": served_count,
			"vip_served": vip_served_count,
			"inv_served": inv_served_count,
			"missed": missed_count,
			"max_streak": max_streak,
			"score": score,
			"buttons_reward": buttons_reward,
		}
		hud_changed.emit()
		shift_finished.emit(stats)

	func add_popup(x: float, y: float, txt: String, col: Color, fsz: int = 16) -> void:
		popups.append({
			"x": x,
			"y": y,
			"text": txt,
			"color": col,
			"age": 0.0,
			"max_age": 1.15,
			"size": fsz,
		})

	func _spawn_burst(origin: Vector2, count: int, kind: String, cols: Array[Color], spd_min: float = 40.0, spd_max: float = 120.0) -> void:
		for i: int in range(count):
			var ang: float = randf_range(-PI, 0.0) if kind == "heart" else randf_range(-PI, PI)
			var spd: float = randf_range(spd_min, spd_max)
			particles.append({
				"x": origin.x + randf_range(-14.0, 14.0),
				"y": origin.y + randf_range(-10.0, 10.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd - (32.0 if kind == "heart" else 22.0),
				"col": cols[i % cols.size()],
				"sz": randf_range(3.5, 6.0),
				"age": 0.0,
				"max_age": randf_range(0.65, 1.15),
				"kind": kind,
			})

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			_update_hover(mm.position)
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if phase == "running":
					_update_hover(mb.position)
					if hovered_lane >= 0:
						serve_lane_direct(hovered_lane)
						accept_event()

	func _update_hover(pos: Vector2) -> void:
		if phase != "running":
			hovered_lane = -1
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			return
		var found: int = -1
		for i: int in range(3):
			var c: Dictionary = lanes[i]
			if c.is_empty() or str(c.get("state", "")) != "waiting":
				continue
			if get_lane_hit_rect(i).has_point(pos):
				found = i
				break
		hovered_lane = found
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if found >= 0 else Control.CURSOR_ARROW

	func step(delta: float) -> void:
		var dt: float = clampf(delta, 0.0, 0.1)
		clock += dt
		if _bell_jingle > 0.0:
			_bell_jingle = maxf(0.0, _bell_jingle - dt * 2.6)
		if _counter_shake > 0.0:
			_counter_shake = maxf(0.0, _counter_shake - dt)

		for i: int in range(3):
			if _served_coaster_timer[i] > 0.0:
				_served_coaster_timer[i] = maxf(0.0, _served_coaster_timer[i] - dt)
				if _served_coaster_timer[i] <= 0.0:
					_served_coaster_dish[i] = ""

		# Drift gentle morning clouds
		for cl: Dictionary in clouds:
			var nx: float = float(cl.get("x", 0.0)) + float(cl.get("spd", 10.0)) * dt
			if nx > size.x + 70.0:
				nx = -80.0
			cl["x"] = nx

		# Rising cozy samovar teapot steam puffs
		_steam_cd -= dt
		if _steam_cd <= 0.0:
			_steam_cd = 0.28
			particles.append({
				"x": 56.0 + randf_range(-5.0, 5.0),
				"y": 124.0 + randf_range(-3.0, 3.0),
				"vx": randf_range(-6.0, 10.0),
				"vy": randf_range(-32.0, -18.0),
				"col": Color(1.0, 0.97, 0.90, 0.72),
				"sz": randf_range(4.5, 7.5),
				"age": 0.0,
				"max_age": 1.35,
				"kind": "steam",
			})

		# АНШЛАГ! golden rising fever sparks
		if phase == "running" and streak >= ANSHLAG_STREAK:
			_fever_spark_cd -= dt
			if _fever_spark_cd <= 0.0:
				_fever_spark_cd = 0.11
				particles.append({
					"x": randf_range(40.0, size.x - 40.0),
					"y": COUNTER_TOP_Y + randf_range(-10.0, 10.0),
					"vx": randf_range(-18.0, 18.0),
					"vy": randf_range(-78.0, -44.0),
					"col": Color("#ffe86e") if randf() < 0.65 else Color("#ffae52"),
					"sz": randf_range(2.5, 4.5),
					"age": 0.0,
					"max_age": 0.95,
					"kind": "fever",
				})

		# Step countdown & customer lanes during active rush
		if phase == "running":
			time_left = maxf(0.0, time_left - dt)
			if time_left <= 0.0:
				_finish_shift()
			else:
				_step_customers(dt)
				_step_spawner(dt)

		# Update particles
		for i: int in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			var age: float = float(p.get("age", 0.0)) + dt
			var max_age: float = float(p.get("max_age", 0.8))
			if age >= max_age:
				particles.remove_at(i)
				continue
			p["age"] = age
			var vx: float = float(p.get("vx", 0.0))
			var vy: float = float(p.get("vy", 0.0))
			var kind: String = str(p.get("kind", "star"))
			if kind == "star":
				vy += 120.0 * dt
			elif kind == "heart":
				vy -= 14.0 * dt
				vx *= (1.0 - dt * 1.6)
			elif kind == "steam":
				vx += sin(clock * 3.0 + float(i)) * 8.0 * dt
			p["x"] = float(p.get("x", 0.0)) + vx * dt
			p["y"] = float(p.get("y", 0.0)) + vy * dt
			p["vx"] = vx
			p["vy"] = vy

		# Update floating popups
		for i: int in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[i]
			var age: float = float(pp.get("age", 0.0)) + dt
			if age >= float(pp.get("max_age", 1.1)):
				popups.remove_at(i)
				continue
			pp["age"] = age

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _step_spawner(dt: float) -> void:
		var active_cnt: int = _active_waiting_or_approaching_count()
		_spawn_timer -= dt
		if active_cnt == 0 and _spawn_timer > 0.28:
			_spawn_timer = 0.28
		if _spawn_timer <= 0.0:
			var free_lane: int = _pick_free_lane()
			if free_lane >= 0:
				_spawn_customer_in_lane(free_lane, false)
				var elapsed_ratio: float = clampf((SHIFT_DURATION - time_left) / SHIFT_DURATION, 0.0, 1.0)
				_spawn_timer = lerpf(1.45, 0.68, elapsed_ratio)
				hud_changed.emit()
			else:
				_spawn_timer = 0.35

	func _step_customers(dt: float) -> void:
		var dirty_hud: bool = false
		for i: int in range(3):
			var c: Dictionary = lanes[i]
			if c.is_empty():
				continue
			var st: String = str(c.get("state", ""))
			var is_vip: bool = bool(c.get("is_vip", false))
			var st_timer: float = float(c.get("state_timer", 0.0)) + dt
			c["state_timer"] = st_timer

			if is_vip:
				var b_t: float = float(c.get("blink_t", 0.0))
				if b_t > 0.0:
					c["blink_t"] = maxf(0.0, b_t - dt)
				else:
					var b_cd: float = float(c.get("blink_cd", 2.0)) - dt
					if b_cd <= 0.0:
						c["blink_t"] = 0.14
						c["blink_cd"] = randf_range(2.2, 4.4)
					else:
						c["blink_cd"] = b_cd

			if st == "approaching":
				var dur: float = maxf(0.2, float(c.get("approach_dur", 0.72)))
				var t: float = clampf(st_timer / dur, 0.0, 1.0)
				var ease_t: float = 1.0 - pow(1.0 - t, 2.4)
				var nx: float = lerpf(float(c.get("start_x", LANE_XS[i])), float(c.get("target_x", LANE_XS[i])), ease_t)
				var ny: float = lerpf(CUSTOMER_Y - 14.0, CUSTOMER_Y, ease_t) - sin(t * PI) * 8.0
				c["x"] = nx
				c["y"] = ny
				if not is_vip:
					var rig_v: Variant = c.get("rig", null)
					if rig_v is Popushok3DAnimator.TurnRig:
						var rig: Popushok3DAnimator.TurnRig = rig_v as Popushok3DAnimator.TurnRig
						if t > 0.58:
							rig.target_yaw = 0.0
						rig.step(dt, Vector2(nx, ny), str(c.get("move_mode", "walk")), 95.0 * (1.0 - t * 0.6))
				if t >= 1.0:
					c["state"] = "waiting"
					c["state_timer"] = 0.0
					c["x"] = float(c.get("target_x", LANE_XS[i]))
					c["y"] = CUSTOMER_Y
					if not is_vip:
						var rig_v2: Variant = c.get("rig", null)
						if rig_v2 is Popushok3DAnimator.TurnRig:
							var rig2: Popushok3DAnimator.TurnRig = rig_v2 as Popushok3DAnimator.TurnRig
							rig2.target_yaw = 0.0
							rig2.trigger_hop_squash(1.06, 0.94)
					dirty_hud = true

			elif st == "waiting":
				var pat: float = maxf(0.0, float(c.get("patience", 10.0)) - dt)
				c["patience"] = pat
				var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
				var ratio: float = pat / max_p
				if not is_vip:
					var rig_v3: Variant = c.get("rig", null)
					if rig_v3 is Popushok3DAnimator.TurnRig:
						var rig3: Popushok3DAnimator.TurnRig = rig_v3 as Popushok3DAnimator.TurnRig
						rig3.target_yaw = sin(clock * (3.8 if ratio < 0.35 else 1.7) + float(i)) * (0.20 if ratio < 0.35 else 0.10)
						var wait_mode: String = "hop" if ratio < 0.32 else ("walk" if ratio < 0.55 else "idle")
						rig3.step(dt, Vector2(float(c.get("x", LANE_XS[i])), CUSTOMER_Y), wait_mode, 0.0)
				if pat <= 0.0:
					c["state"] = "leaving_sad"
					c["state_timer"] = 0.0
					missed_count += 1
					if streak > 0:
						streak = 0
					if not is_vip:
						var rig_v4: Variant = c.get("rig", null)
						if rig_v4 is Popushok3DAnimator.TurnRig:
							var rig4: Popushok3DAnimator.TurnRig = rig_v4 as Popushok3DAnimator.TurnRig
							rig4.target_yaw = 2.55 if i >= 1 else -2.55
					AudioSystem.play_boing()
					dirty_hud = true

			elif st == "served":
				if is_vip:
					c["spin_t"] = float(c.get("spin_t", 0.0)) + dt
				else:
					var rig_v5: Variant = c.get("rig", null)
					if rig_v5 is Popushok3DAnimator.TurnRig:
						var rig5: Popushok3DAnimator.TurnRig = rig_v5 as Popushok3DAnimator.TurnRig
						rig5.step(dt, Vector2(float(c.get("x", LANE_XS[i])), CUSTOMER_Y), "hop", 0.0)
				if st_timer >= 0.92:
					lanes[i] = {}
					dirty_hud = true

			elif st == "leaving_sad":
				var leave_dir: float = 1.0 if i >= 1 else -1.0
				var lx: float = float(c.get("x", LANE_XS[i])) + leave_dir * 135.0 * dt
				c["x"] = lx
				if not is_vip:
					var rig_v6: Variant = c.get("rig", null)
					if rig_v6 is Popushok3DAnimator.TurnRig:
						var rig6: Popushok3DAnimator.TurnRig = rig_v6 as Popushok3DAnimator.TurnRig
						rig6.step(dt, Vector2(lx, CUSTOMER_Y - 6.0), "walk", 95.0)
				if st_timer >= 0.56:
					lanes[i] = {}
					dirty_hud = true

		if dirty_hud:
			hud_changed.emit()

	# ==========================================================================
	# HAND-CRAFTED 16-BIT PIXEL-ART BAKERY STALL RENDERER
	# ==========================================================================

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 16.0:
			return
		var fever_on: bool = phase == "running" and streak >= ANSHLAG_STREAK
		var shake_x: float = sin(clock * 54.0) * 3.5 * (_counter_shake / 0.24) if _counter_shake > 0.0 else 0.0

		# 1. Warm Morning Sky & Golden Sunbeams
		_draw_morning_sky(w, h, fever_on)

		# 2. Golden Sunlit Village Hills, Wooden Fence & Fairytale Trees
		_draw_village_backdrop(w, h)

		# 3. Cozy Stall Wooden Pillars & Side Props (Behind Counter)
		_draw_stall_back_props(w, h, fever_on)

		# 4. Live Animated Customers in 3 Lanes (Behind Counter Top!)
		for lane_i: int in range(3):
			var c: Dictionary = lanes[lane_i]
			if not c.is_empty():
				_draw_customer(lane_i, c)

		# 5. Warm Carved Wooden Bakery Counter Foreground (with lane coasters + samovar + bell)
		_draw_wooden_counter(w, h, shake_x, fever_on)

		# 6. Red-and-Cream Striped 16-bit Market Awning Overhead + Glowing Paper Lanterns
		_draw_awning_and_lanterns(w, fever_on)

		# 7. Thought Bubbles & Smooth Color-Shifting Patience Heart Bars (crisp above awning)
		for lane_i: int in range(3):
			var c: Dictionary = lanes[lane_i]
			if not c.is_empty() and str(c.get("state", "")) == "waiting":
				_draw_thought_bubble(lane_i, c)

		# 8. Particles (steam, hearts, star confetti, fever sparks)
		_draw_particles()

		# 9. Inner Walnut-Gold Bezel Trim
		draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#3b2010", 0.94), false, 3.0)
		var trim_col: Color = Color("#ffd966", 0.92) if fever_on else Color("#c8973a", 0.62)
		draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), trim_col, false, 1.5)

	func _draw_morning_sky(w: float, h: float, fever_on: bool) -> void:
		var sky_tex: Texture2D = FairArt.load_tex(PATH_SKY_BG)
		if sky_tex != null:
			var tint: Color = Color(1.06, 0.98, 0.86, 1.0) if fever_on else Color(1.03, 0.96, 0.88, 1.0)
			var sky_dst := Rect2(0.0, 0.0, w, COUNTER_TOP_Y + 12.0)
			var tw: float = maxf(1.0, float(sky_tex.get_width()))
			var th: float = maxf(1.0, float(sky_tex.get_height()))
			var sc: float = maxf(sky_dst.size.x / tw, sky_dst.size.y / th)
			var src_w: float = sky_dst.size.x / sc
			var src_h: float = sky_dst.size.y / sc
			var src_rect := Rect2((tw - src_w) * 0.5, (th - src_h) * 0.5, src_w, src_h)
			draw_texture_rect_region(sky_tex, sky_dst, src_rect, tint)
		else:
			var bands: Array[Color] = [
				Color("#84b7de"),
				Color("#a6cde6"),
				Color("#d8e3d6"),
				Color("#f7dfb0"),
				Color("#ffcf8a"),
			]
			var bh: float = (COUNTER_TOP_Y + 10.0) / float(bands.size())
			for bi: int in range(bands.size()):
				draw_rect(Rect2(0.0, float(bi) * bh, w, bh + 1.0), bands[bi])

		# Warm golden sunrise glow on upper-left horizon
		var sun_pos := Vector2(128.0, 74.0)
		draw_circle(sun_pos, 64.0, Color(1.0, 0.92, 0.62, 0.16))
		draw_circle(sun_pos, 34.0, Color(1.0, 0.95, 0.74, 0.24))

		# Gentle diagonal morning sunbeams
		for r_i: int in range(3):
			var rx: float = 110.0 + float(r_i) * 265.0 + sin(clock * 0.4 + float(r_i)) * 12.0
			var beam := PackedVector2Array([
				Vector2(rx, 24.0),
				Vector2(rx + 56.0, 24.0),
				Vector2(rx + 148.0, COUNTER_TOP_Y),
				Vector2(rx + 82.0, COUNTER_TOP_Y),
			])
			var ba: float = 0.11 if fever_on else 0.065
			draw_colored_polygon(beam, Color(1.0, 0.94, 0.66, ba))

		# Soft pixel morning clouds
		for cl: Dictionary in clouds:
			var cx: float = floorf(float(cl.get("x", 0.0)))
			var cy: float = floorf(float(cl.get("y", 52.0)))
			var cw: float = floorf(float(cl.get("w", 68.0)))
			draw_rect(Rect2(cx, cy, cw, 12.0), Color(1.0, 0.97, 0.89, 0.74))
			draw_rect(Rect2(cx + 10.0, cy - 6.0, cw - 20.0, 8.0), Color(1.0, 0.99, 0.94, 0.82))
			draw_rect(Rect2(cx + 6.0, cy + 10.0, cw - 12.0, 3.0), Color(0.95, 0.83, 0.68, 0.45))

		# Warm fever golden aura veil when АНШЛАГ! is active
		if fever_on:
			var fa: float = 0.09 + 0.05 * sin(clock * 5.2)
			draw_rect(Rect2(0.0, 0.0, w, h), Color(1.0, 0.78, 0.28, fa))

	func _draw_village_backdrop(w: float, _h: float) -> void:
		# Soft sunlit distant hills
		var hills_tex: Texture2D = FairArt.load_tex(PATH_HILLS_MID)
		if hills_tex != null:
			var hills_tint := Color(1.02, 0.96, 0.84, 0.95)
			var tile_w: float = w * 0.5
			draw_texture_rect(hills_tex, Rect2(0.0, 108.0, tile_w, 114.0), false, hills_tint)
			draw_texture_rect(hills_tex, Rect2(tile_w, 108.0, w - tile_w, 114.0), false, hills_tint)
		else:
			draw_rect(Rect2(0.0, 154.0, w, 66.0), Color("#7eb064"))
			draw_rect(Rect2(0.0, 178.0, w, 42.0), Color("#6a9c52"))

		# Golden sunlit village trees framing the fairground
		var tree_spots: Array[Dictionary] = [
			{"x": 18.0, "y": 54.0, "sz": 134.0, "idx": 0},
			{"x": 132.0, "y": 72.0, "sz": 112.0, "idx": 1},
			{"x": 728.0, "y": 68.0, "sz": 118.0, "idx": 2},
			{"x": 814.0, "y": 52.0, "sz": 136.0, "idx": 3},
		]
		for ts: Dictionary in tree_spots:
			var tidx: int = int(ts.get("idx", 0)) % TREE_PATHS.size()
			var ttex: Texture2D = FairArt.load_tex(TREE_PATHS[tidx])
			var tx: float = float(ts.get("x", 0.0))
			var ty: float = float(ts.get("y", 60.0))
			var tsz: float = float(ts.get("sz", 120.0))
			var sway: float = sin(clock * 1.4 + float(tidx)) * 1.5
			if ttex != null:
				draw_texture_rect(ttex, Rect2(tx - tsz * 0.4 + sway, ty, tsz, tsz * 1.15), false, Color(1.03, 0.98, 0.88, 0.96))
			else:
				draw_rect(Rect2(tx - 6.0, ty + 68.0, 12.0, 52.0), Color("#6b4428"))
				draw_circle(Vector2(tx + sway, ty + 56.0), 34.0, Color("#6ea854"))
				draw_circle(Vector2(tx - 8.0 + sway, ty + 46.0), 22.0, Color("#96cc68"))

		# Sunlit cobblestone village lane behind the counter
		draw_rect(Rect2(0.0, 186.0, w, 34.0), Color("#c9b086"))
		draw_rect(Rect2(0.0, 186.0, w, 4.0), Color("#8c9e5c"))
		for sx: int in range(0, int(w), 36):
			draw_rect(Rect2(float(sx) + 4.0, 194.0, 22.0, 7.0), Color("#d8c298", 0.72))
			draw_rect(Rect2(float(sx) + 18.0, 204.0, 20.0, 7.0), Color("#bfa47a", 0.65))

		# Cozy carved wooden village fence along the lane
		var fy: float = 172.0
		draw_rect(Rect2(0.0, fy + 6.0, w, 4.0), Color("#8a5832"))
		draw_rect(Rect2(0.0, fy + 15.0, w, 4.0), Color("#704424"))
		for fx: int in range(12, int(w), 28):
			draw_rect(Rect2(float(fx), fy, 6.0, 24.0), Color("#9c673c"))
			draw_rect(Rect2(float(fx) + 1.0, fy, 4.0, 3.0), Color("#c28e5c"))

	func _draw_stall_back_props(w: float, _h: float, fever_on: bool) -> void:
		# Sturdy left & right timber awning support posts
		for px: float in [14.0, w - 30.0]:
			draw_rect(Rect2(px, 28.0, 16.0, COUNTER_TOP_Y - 22.0), Color("#5c3118"))
			draw_rect(Rect2(px + 2.0, 28.0, 4.0, COUNTER_TOP_Y - 22.0), Color("#854e28"))
			draw_rect(Rect2(px + 13.0, 28.0, 3.0, COUNTER_TOP_Y - 22.0), Color("#381c0c"))

		# Left Side: Cozy Bakery Hearth Oven behind left corner
		var oven_tex: Texture2D = FairArt.load_tex(PATH_BAKERY_OVEN)
		if oven_tex != null:
			draw_texture_rect(oven_tex, Rect2(26.0, 128.0, 88.0, 92.0), false)
		# Warm hearth ember flicker
		var ember_a: float = 0.24 + 0.12 * sin(clock * 7.0) + (0.10 if fever_on else 0.0)
		draw_circle(Vector2(68.0, 188.0), 22.0, Color(1.0, 0.62, 0.20, ember_a))

		# Right Side: Fresh Berry & Pastry Crates behind right corner
		var crate_tex: Texture2D = FairArt.load_tex(PATH_BERRY_CRATES)
		if crate_tex != null:
			draw_texture_rect(crate_tex, Rect2(w - 114.0, 142.0, 84.0, 78.0), false)

	func _draw_customer(lane_idx: int, c: Dictionary) -> void:
		var is_vip: bool = bool(c.get("is_vip", false))
		var st: String = str(c.get("state", "waiting"))
		var cx: float = float(c.get("x", LANE_XS[lane_idx]))
		var cy: float = float(c.get("y", CUSTOMER_Y))
		var is_hovered: bool = (hovered_lane == lane_idx and st == "waiting")
		var matches_hl: bool = (st == "waiting" and not highlight_dish_id.is_empty() and str(c.get("dish_id", "")) == highlight_dish_id)

		if is_hovered or matches_hl:
			var glow_a: float = 0.26 + 0.08 * sin(clock * 6.5)
			draw_circle(Vector2(cx, cy - 12.0), 46.0, Color("#ffe478", glow_a))

		if is_vip:
			_draw_vip_guest(c, cx, cy, st)
		else:
			_draw_popushok_guest(c, cx, cy, st)

	func _draw_popushok_guest(c: Dictionary, cx: float, cy: float, st: String) -> void:
		var species_id: String = str(c.get("species", "snezhik"))
		var front_tex: Texture2D = FairArt.get_species_front_tex(species_id)
		var blink_tex: Texture2D = FairArt.get_species_variant_tex(species_id, "blink")
		var talk_tex: Texture2D = FairArt.get_species_variant_tex(species_id, "talk")
		var rig_v: Variant = c.get("rig", null)
		var rig: Popushok3DAnimator.TurnRig = rig_v as Popushok3DAnimator.TurnRig if rig_v is Popushok3DAnimator.TurnRig else Popushok3DAnimator.TurnRig.new(species_id, 1.0)

		var draw_mode: String = "idle"
		if st == "approaching":
			draw_mode = str(c.get("move_mode", "walk"))
		elif st == "served":
			draw_mode = "hop"
		elif st == "leaving_sad":
			draw_mode = "walk"
		else:
			var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
			var ratio: float = float(c.get("patience", 10.0)) / max_p
			draw_mode = "hop" if ratio < 0.32 else "idle"

		var fade_a: float = 1.0
		if st == "served":
			var st_t: float = float(c.get("state_timer", 0.0))
			fade_a = clampf(1.0 - maxf(0.0, st_t - 0.62) / 0.30, 0.0, 1.0)
		elif st == "leaving_sad":
			var lt: float = float(c.get("state_timer", 0.0))
			fade_a = clampf(1.0 - lt / 0.56, 0.0, 1.0)

		var opts: Dictionary = {
			"blink_tex": blink_tex,
			"talk_tex": talk_tex,
			"is_talking": st == "served",
			"draw_wings": draw_mode == "fly" or st == "served",
			"draw_paws": true,
			"draw_shadow": true,
			"shadow_y_offset": 30.0,
			"modulate": Color(1.0, 1.0, 1.0, fade_a),
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, front_tex, Vector2(cx, cy - 12.0), Vector2(82.0, 82.0), rig, draw_mode, opts)

	func _draw_vip_guest(c: Dictionary, cx: float, cy: float, st: String) -> void:
		var aura_v: Variant = c.get("aura", Color("#ffe082"))
		var aura_col: Color = aura_v as Color if aura_v is Color else Color("#ffe082")
		var fade_a: float = 1.0
		var spin_sx: float = 1.0
		var bob_y: float = sin(clock * 3.0 + cx * 0.01) * 3.0

		if st == "served":
			var st_t: float = float(c.get("state_timer", 0.0))
			fade_a = clampf(1.0 - maxf(0.0, st_t - 0.65) / 0.28, 0.0, 1.0)
			# Joyful celebratory 3D medallion twirl & hop!
			var sp_phase: float = minf(st_t * 2.2, 1.0) * TAU
			spin_sx = maxf(0.26, absf(cos(sp_phase)))
			bob_y = -absf(sin(st_t * 9.0)) * 12.0
		elif st == "leaving_sad":
			var lt: float = float(c.get("state_timer", 0.0))
			fade_a = clampf(1.0 - lt / 0.56, 0.0, 1.0)
		elif st == "waiting":
			var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
			var ratio: float = float(c.get("patience", 10.0)) / max_p
			if ratio < 0.32:
				bob_y = -absf(sin(clock * 8.5)) * 5.0

		var center := Vector2(roundf(cx), roundf(cy - 18.0 + bob_y))

		# Radiant VIP halo + twinkling stars
		draw_circle(center, 46.0, Color(aura_col.r, aura_col.g, aura_col.b, 0.24 * fade_a))
		draw_arc(center, 44.0 + sin(clock * 4.2) * 2.0, 0.0, TAU, 24, Color("#ffe878", 0.65 * fade_a), 2.0)

		# Bespoke Ornate VIP Bust Badge (bg + portrait + royal character frame)
		var bg_tex: Texture2D = FairArt.load_tex(str(c.get("bg", "")))
		var frame_tex: Texture2D = FairArt.load_tex(str(c.get("frame", "")))
		var p_tex: Texture2D = null
		if st == "served":
			p_tex = FairArt.load_tex(str(c.get("happy_portrait", "")), str(c.get("fallback_portrait", "")))
		elif float(c.get("blink_t", 0.0)) > 0.0:
			p_tex = FairArt.load_tex(str(c.get("blink_portrait", "")), str(c.get("fallback_portrait", "")))
		if p_tex == null:
			p_tex = FairArt.load_tex(str(c.get("portrait", "")), str(c.get("fallback_portrait", "")))

		var bw: float = 84.0
		var bh: float = 82.0
		var mod := Color(1.0, 1.0, 1.0, fade_a)
		draw_set_transform(center, 0.0, Vector2(spin_sx, 1.0))
		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(-bw * 0.39, -bh * 0.38, bw * 0.78, bh * 0.76), false, mod)
		else:
			draw_rect(Rect2(-34.0, -34.0, 68.0, 68.0), Color(0.20, 0.14, 0.16, 0.94 * fade_a))
		if p_tex != null:
			draw_texture_rect(p_tex, Rect2(-32.0, -33.0, 64.0, 64.0), false, mod)
		if frame_tex != null:
			draw_texture_rect(frame_tex, Rect2(-bw * 0.5, -bh * 0.5, bw, bh), false, mod)
		else:
			draw_rect(Rect2(-36.0, -36.0, 72.0, 72.0), Color("#f0c44c", fade_a), false, 3.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_wooden_counter(w: float, h: float, shake_x: float, fever_on: bool) -> void:
		var cy: float = COUNTER_TOP_Y
		var ch: float = h - cy

		# Countertop overhang lip & cast shadow
		draw_rect(Rect2(0.0, cy + 12.0, w, 6.0), Color(0.10, 0.04, 0.02, 0.42))
		draw_rect(Rect2(shake_x, cy, w, 14.0), Color("#a86a38"))
		draw_rect(Rect2(shake_x, cy, w, 3.0), Color("#dca468"))
		draw_rect(Rect2(shake_x, cy + 11.0, w, 3.0), Color("#63371a"))
		draw_rect(Rect2(shake_x, cy, w, 14.0), Color("#381c0c"), false, 2.0)

		# Carved wooden counter apron front
		draw_rect(Rect2(0.0, cy + 14.0, w, ch - 14.0), Color("#754220"))
		# Subtle horizontal wood planks
		for py: float in [cy + 32.0, cy + 52.0, cy + 68.0]:
			draw_line(Vector2(0.0, py), Vector2(w, py), Color("#542c13", 0.72), 1.5)
		# Three decorative recessed wooden panels aligned with customer lanes
		for lane_i: int in range(3):
			var lx: float = LANE_XS[lane_i]
			var pan := Rect2(lx - 82.0, cy + 20.0, 164.0, 48.0)
			draw_rect(pan, Color("#633518"))
			var rim: Color = Color("#f6cc56") if (hovered_lane == lane_i or fever_on) else Color("#b6813e")
			draw_rect(pan, rim, false, 1.5)

			# Red-and-cream festive tablecloth runner peeking over the lip at each lane!
			var cloth_x: float = lx - 48.0 + shake_x
			draw_rect(Rect2(cloth_x, cy + 1.0, 96.0, 11.0), Color("#f6ebd0"))
			for ci: int in range(6):
				if ci % 2 == 0:
					draw_rect(Rect2(cloth_x + float(ci) * 16.0, cy + 1.0, 16.0, 11.0), Color("#c9423a"))
			draw_rect(Rect2(cloth_x, cy + 12.0, 96.0, 3.0), Color("#f8eed6"))

			# Served dish celebration plate sliding onto coaster!
			if _served_coaster_timer[lane_i] > 0.0 and not _served_coaster_dish[lane_i].is_empty():
				var st_rem: float = _served_coaster_timer[lane_i]
				var dtex: Texture2D = FairArt.get_dish_tex(_served_coaster_dish[lane_i])
				var slide_y: float = cy - 12.0 - (1.0 - st_rem) * 14.0
				draw_circle(Vector2(lx, slide_y + 16.0), 16.0, Color("#fff3d4", minf(1.0, st_rem * 2.0)))
				if dtex != null:
					draw_texture_rect(dtex, Rect2(lx - 15.0, slide_y - 2.0, 30.0, 30.0), false, Color(1.0, 1.0, 1.0, minf(1.0, st_rem * 2.2)))

		# Left Corner of Counter: Ornate 16-bit Golden Brass Samovar on Tray with Steaming Teapot!
		var sx: float = 74.0 + shake_x * 0.5
		var base_y: float = cy + 8.0
		var sam_w: float = 68.0
		var sam_h: float = 110.0
		# Soft grounded contact shadow beneath the brass tray
		draw_set_transform(Vector2(sx, base_y - 2.0), 0.0, Vector2(1.0, 0.22))
		draw_circle(Vector2.ZERO, 33.0, Color(0.14, 0.06, 0.02, 0.36))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Crisp 16-bit brass samovar & strawberry porcelain teapot
		if TEX_FAIR_SAMOVAR != null:
			draw_texture_rect(
				TEX_FAIR_SAMOVAR,
				Rect2(floorf(sx - sam_w * 0.5), floorf(base_y - sam_h), sam_w, sam_h),
				false
			)
		# Subtle warm coal-vent glow pulse in the samovar firebox
		var coal_a: float = 0.20 + 0.12 * sin(clock * 6.4) + (0.08 if fever_on else 0.0)
		draw_circle(Vector2(sx, base_y - 24.0), 10.0, Color(1.0, 0.45, 0.14, coal_a))
		# Gentle rising animated pixel steam curls above the porcelain teapot spout
		var spout_origin := Vector2(sx - 18.0, base_y - sam_h + 15.0)
		for curl_i: int in range(3):
			var cp: float = fmod(clock * 0.52 + float(curl_i) * 0.333, 1.0)
			var curl_x: float = spout_origin.x + sin(clock * 3.4 + float(curl_i) * 2.1 + cp * 4.5) * 4.5 - cp * 5.0
			var curl_y: float = spout_origin.y - cp * 24.0
			var curl_a: float = sin(cp * PI) * 0.62
			var curl_sz: float = 3.0 + cp * 3.0
			draw_rect(Rect2(floorf(curl_x - curl_sz * 0.5), floorf(curl_y - curl_sz * 0.5), floorf(curl_sz), floorf(curl_sz)), Color(1.0, 0.98, 0.92, curl_a))
			draw_rect(Rect2(floorf(curl_x - curl_sz * 0.25 + 1.0), floorf(curl_y - curl_sz * 0.8), maxf(2.0, floorf(curl_sz * 0.6)), maxf(2.0, floorf(curl_sz * 0.6))), Color(1.0, 1.0, 0.96, curl_a * 0.72))

		# Right Corner of Counter: Golden Service Bell (visibly jingles on start/serve!)
		var bx: float = w - 66.0 + shake_x * 0.5
		var by: float = cy - 4.0
		var bell_rot: float = sin(clock * 34.0) * 0.28 * _bell_jingle
		draw_set_transform(Vector2(bx, by - 10.0), bell_rot, Vector2.ONE)
		var bell_tex: Texture2D = FairArt.load_tex(PATH_BELL_ICON)
		if bell_tex != null:
			draw_texture_rect(bell_tex, Rect2(-18.0, -22.0, 36.0, 36.0), false)
		else:
			draw_circle(Vector2(0.0, -4.0), 14.0, Color("#f2c244"))
			draw_rect(Rect2(-16.0, 4.0, 32.0, 6.0), Color("#9c641c"))
		if _bell_jingle > 0.05:
			draw_arc(Vector2(0.0, -6.0), 20.0 + (1.0 - _bell_jingle) * 14.0, -PI * 0.85, -PI * 0.15, 10, Color("#fff29c", _bell_jingle), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_thought_bubble(lane_idx: int, c: Dictionary) -> void:
		var br: Rect2 = get_bubble_rect(lane_idx)
		var is_vip: bool = bool(c.get("is_vip", false))
		var dish_id: String = str(c.get("dish_id", "strawberry"))
		var inv_has: bool = FluffSystem.get_item_count(dish_id) > 0
		var is_hl: bool = (hovered_lane == lane_idx) or (not highlight_dish_id.is_empty() and highlight_dish_id == dish_id)

		var fill_c: Color = Color(1.0, 0.96, 0.84, 0.98) if (is_vip or inv_has) else Color(0.99, 0.96, 0.89, 0.97)
		var border_c: Color = Color("#f6c43c") if (is_hl or is_vip or inv_has) else Color("#c28e3e")
		FairArt.draw_walnut_plaque(self, br, fill_c, border_c, 1.0)
		# Symmetrical royal corner accents matching our 16-bit card frames
		var gem_col: Color = Color("#e4483a") if (is_vip or inv_has) else Color("#4fa85a")
		for gp: Vector2 in [
			Vector2(br.position.x + 3.0, br.position.y + 3.0),
			Vector2(br.position.x + br.size.x - 6.0, br.position.y + 3.0),
			Vector2(br.position.x + 3.0, br.position.y + br.size.y - 6.0),
			Vector2(br.position.x + br.size.x - 6.0, br.position.y + br.size.y - 6.0),
		]:
			draw_rect(Rect2(gp.x, gp.y, 3.0, 3.0), gem_col)
		if is_hl:
			draw_rect(Rect2(br.position.x - 2.0, br.position.y - 2.0, br.size.x + 4.0, br.size.y + 4.0), Color("#ffe86e", 0.82), false, 2.0)

		# Little downward speech tail pointing straight at customer
		var lx: float = LANE_XS[lane_idx]
		var tail_y: float = br.position.y + br.size.y
		var tail_ol := PackedVector2Array([
			Vector2(lx - 8.0, tail_y - 1.0),
			Vector2(lx + 8.0, tail_y - 1.0),
			Vector2(lx, tail_y + 10.0),
		])
		var tail_in := PackedVector2Array([
			Vector2(lx - 5.5, tail_y - 2.0),
			Vector2(lx + 5.5, tail_y - 2.0),
			Vector2(lx, tail_y + 7.0),
		])
		draw_colored_polygon(tail_ol, Color(0.24, 0.12, 0.05, 0.96))
		draw_colored_polygon(tail_in, fill_c)

		# Crisp 36x36 dish sprite inside symmetrical 1px-bordered warm cream medallion
		var ico_box := Rect2(br.position.x + 8.0, br.position.y + 7.0, 38.0, 38.0)
		var ico_bg: Color = Color("#fff3c6") if (inv_has or is_vip) else Color("#f4e8cd")
		draw_rect(ico_box, ico_bg)
		draw_rect(ico_box, Color("#d4962e") if (inv_has or is_vip) else Color("#a67840"), false, 1.0)
		var dtex: Texture2D = FairArt.get_dish_tex(dish_id)
		if dtex != null:
			draw_texture_rect(dtex, Rect2(ico_box.position.x + 1.0, ico_box.position.y + 1.0, 36.0, 36.0), false)

		# Smooth Color-Shifting Patience Heart Bar (green -> gold -> coral!)
		var max_p: float = maxf(0.1, float(c.get("max_patience", 12.0)))
		var ratio: float = clampf(float(c.get("patience", 0.0)) / max_p, 0.0, 1.0)
		var bar_col: Color
		if ratio > 0.55:
			var t_g: float = (ratio - 0.55) / 0.45
			bar_col = Color("#e8be3e").lerp(Color("#54c468"), t_g)
		elif ratio > 0.25:
			var t_y: float = (ratio - 0.25) / 0.30
			bar_col = Color("#e85b48").lerp(Color("#e8be3e"), t_y)
		else:
			var pulse_c: float = 0.5 + 0.5 * sin(clock * 12.0)
			bar_col = Color("#d94034").lerp(Color("#ff7b62"), pulse_c)

		var heart_pos := Vector2(br.position.x + 17.0, br.position.y + 55.0)
		FairArt.draw_pixel_heart(self, heart_pos, 2.2, bar_col)

		var track := Rect2(br.position.x + 28.0, br.position.y + 50.0, br.size.x - 36.0, 10.0)
		draw_rect(track, Color(0.18, 0.10, 0.06, 0.88))
		var fill_w: float = maxf(0.0, (track.size.x - 2.0) * ratio)
		if fill_w > 1.0:
			draw_rect(Rect2(track.position.x + 1.0, track.position.y + 1.0, fill_w, track.size.y - 2.0), bar_col)
			draw_rect(Rect2(track.position.x + 1.0, track.position.y + 1.0, fill_w, 3.0), Color(1.0, 0.98, 0.88, 0.45))
		draw_rect(track, Color("#6b3f1c"), false, 1.0)

	func _draw_awning_and_lanterns(w: float, fever_on: bool) -> void:
		var cap_w: float = 24.0
		var awn_h: float = 62.0
		var top_y: float = -2.0
		var span_w: float = maxf(1.0, w - cap_w * 2.0)

		# Warm crimson valance backing & soft drop shadow tucked cleanly between the scroll end-caps
		draw_rect(Rect2(cap_w, 0.0, span_w, 38.0), Color("#7a221e"))
		draw_rect(Rect2(cap_w, 38.0, span_w, 9.0), Color(0.12, 0.05, 0.02, 0.26))

		# Seamless continuous repeating tiles spanning x = 24 .. w - 24 (matching 44px cap -> 232px tile ratio)
		var tile_count: int = maxi(1, int(roundf(span_w / 126.5)))
		var tile_w: float = span_w / float(tile_count)
		var lantern_y: float = top_y + (173.0 / 195.0) * awn_h

		# Warm pulsing golden halos evenly spaced behind every hanging paper lantern (seams + tile centers)
		var lantern_total: int = tile_count * 2 + 1
		for li: int in range(lantern_total):
			var lx: float = cap_w + float(li) * (tile_w * 0.5)
			var lpos := Vector2(lx, lantern_y)
			var phase_off: float = float(li) * 0.85
			var glow_r: float = (15.5 if fever_on else 12.0) + sin(clock * 4.8 + phase_off) * 1.8
			draw_circle(lpos, glow_r, Color(1.0, 0.78, 0.30, 0.32 if fever_on else 0.20))
			draw_circle(lpos, glow_r * 0.58, Color(1.0, 0.93, 0.62, 0.28 if fever_on else 0.16))

		# Continuous 16-bit scalloped red-and-cream awning: left cap + seamless tiles + right cap
		var awn_tint: Color = Color(1.05, 1.01, 0.92, 1.0) if fever_on else Color.WHITE
		if TEX_FAIR_AWNING_TILE != null:
			for ti: int in range(tile_count):
				var x0: float = roundf(cap_w + float(ti) * tile_w)
				var x1: float = roundf(cap_w + float(ti + 1) * tile_w)
				draw_texture_rect(TEX_FAIR_AWNING_TILE, Rect2(x0, top_y, x1 - x0, awn_h), false, awn_tint)
		if TEX_FAIR_AWNING_CAP_L != null:
			draw_texture_rect(TEX_FAIR_AWNING_CAP_L, Rect2(0.0, top_y, cap_w, awn_h), false, awn_tint)
		if TEX_FAIR_AWNING_CAP_R != null:
			draw_texture_rect(TEX_FAIR_AWNING_CAP_R, Rect2(w - cap_w, top_y, cap_w, awn_h), false, awn_tint)

	func _draw_particles() -> void:
		for p: Dictionary in particles:
			var age: float = float(p.get("age", 0.0))
			var max_age: float = maxf(0.01, float(p.get("max_age", 0.8)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var alpha: float = 1.0 - t
			var px: float = float(p.get("x", 0.0))
			var py: float = float(p.get("y", 0.0))
			var sz: float = float(p.get("sz", 4.0))
			var col_v: Variant = p.get("col", Color.WHITE)
			var base_c: Color = col_v as Color if col_v is Color else Color.WHITE
			var col := Color(base_c.r, base_c.g, base_c.b, base_c.a * alpha)
			var kind: String = str(p.get("kind", "star"))
			if kind == "heart":
				FairArt.draw_pixel_heart(self, Vector2(px, py), maxf(1.5, sz * 0.42), col, Color(0.32, 0.08, 0.12, 0.65 * alpha))
			elif kind == "steam":
				draw_circle(Vector2(px, py), sz * (0.7 + t * 0.8), Color(col.r, col.g, col.b, col.a * 0.55))
			elif kind == "fever":
				draw_rect(Rect2(floorf(px - sz * 0.5), floorf(py - sz * 0.5), sz, sz), col)
				draw_rect(Rect2(floorf(px - 1.0), floorf(py - sz), 2.0, sz * 2.0), Color(1.0, 0.98, 0.82, alpha * 0.7))
			else:
				draw_rect(Rect2(floorf(px - sz * 0.5), floorf(py - sz * 0.5), sz, sz), col)
				draw_rect(Rect2(floorf(px - sz * 0.25), floorf(py - sz * 0.25), sz * 0.5, sz * 0.5), Color(1.0, 1.0, 0.92, alpha))


# ==============================================================================
# MODAL CONTROLLER & SYMMETRICAL 16-BIT STORYBOOK CHROME / COUNTER TRAY
# ==============================================================================

var _book: PanelContainer
var _stage: MorningFairStageCanvas

# Top Royal Banner Telemetry
var _timer_lbl: Label
var _timer_bar: ProgressBar
var _timer_fill_style: StyleBoxFlat
var _score_lbl: Label
var _combo_panel: PanelContainer
var _combo_lbl: Label
var _combo_was_fever: bool = false
var _perks_row: HBoxContainer
var _status_hint_lbl: Label

# Stage overlays (READY intro card & FINISHED summary card)
var _ready_overlay: CenterContainer
var _ready_record_lbl: Label
var _ready_perks_lbl: Label
var _start_bell_btn: Button

var _result_overlay: CenterContainer
var _result_title_lbl: Label
var _result_served_val: Label
var _result_streak_val: Label
var _result_score_val: Label
var _result_stats_lbl: Label
var _result_reward_panel: PanelContainer
var _result_reward_lbl: Label
var _result_replay_btn: Button

# Bottom 6-slot serving counter tray
var _tray_slots: Array[Dictionary] = []  # {btn, hk_lbl, demand_lbl, ico_box, name_lbl, tag_lbl, dish_id, wobble_t}
var _slot_style_parch_normal: StyleBox
var _slot_style_parch_hover: StyleBox
var _slot_style_gold_normal: StyleBox
var _slot_style_gold_hover: StyleBox
var _combo_style_normal: StyleBox
var _combo_style_fever: StyleBox


func _init() -> void:
	name = "MorningFairOverlay"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	if not EventBus.morning_fair_requested.is_connected(open_fair):
		EventBus.morning_fair_requested.connect(open_fair)
	if not EventBus.return_to_title_requested.is_connected(close_fair):
		EventBus.return_to_title_requested.connect(close_fair)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.morning_fair_requested.is_connected(open_fair):
		EventBus.morning_fair_requested.disconnect(open_fair)
	if EventBus.return_to_title_requested.is_connected(close_fair):
		EventBus.return_to_title_requested.disconnect(close_fair)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.disconnect(_on_state_reset)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


func _sync_layout() -> void:
	if _book == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(PANEL_SIZE.x, maxf(910.0, vp_size.x - 28.0))
	var target_h: float = minf(PANEL_SIZE.y, maxf(590.0, vp_size.y - 28.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _make_9slice(
	tex: Texture2D,
	ml: float,
	mr: float,
	mt: float,
	mb: float,
	cl: float,
	cr: float,
	ct: float,
	cb: float
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = ml
	s.texture_margin_right = mr
	s.texture_margin_top = mt
	s.texture_margin_bottom = mb
	s.content_margin_left = cl
	s.content_margin_right = cr
	s.content_margin_top = ct
	s.content_margin_bottom = cb
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return s


func _make_card_frame_style(kind: String, pad_x: float = 14.0, pad_y: float = 12.0) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "royal":
		path = PATH_CARD_ROYAL
	elif kind == "gold":
		path = PATH_CARD_GOLD
	var tex: Texture2D = FairArt.load_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(int(pad_x), int(pad_y))


func _make_banner_style(pad_x: float = 20.0, pad_y: float = 10.0) -> StyleBox:
	var tex: Texture2D = FairArt.load_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 16.0, 16.0, 16.0, 16.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(int(pad_x), int(pad_y))


func _make_badge_style(active: bool, pad_x: float = 11.0, pad_y: float = 4.0) -> StyleBox:
	var tex: Texture2D = FairArt.load_tex(PATH_BADGE_IN_HALL if active else PATH_BADGE_LOCKED)
	if tex != null:
		return _make_9slice(tex, 12.0, 12.0, 8.0, 8.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(int(pad_x), int(pad_y))


func _make_uniform_inset(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 5) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_gilded_button(
	btn: Button,
	icon_path: String = "",
	font_size: int = 14,
	min_sz: Vector2 = Vector2(220.0, 40.0)
) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_constant_override("h_separation", 7)
	var t_norm: Texture2D = FairArt.load_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = FairArt.load_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 14.0, 14.0, 8.0, 6.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
	if not icon_path.is_empty():
		var ico: Texture2D = FairArt.load_tex(icon_path)
		if ico != null:
			var label_txt: String = btn.text
			btn.text = ""
			var hb := HBoxContainer.new()
			hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			hb.alignment = BoxContainer.ALIGNMENT_CENTER
			hb.add_theme_constant_override("separation", 8)
			hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(hb)

			var ico_r := TextureRect.new()
			ico_r.texture = ico
			ico_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico_r.custom_minimum_size = Vector2(20.0, 20.0)
			ico_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ico_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_child(ico_r)

			var lbl: Label = PopuhovoTheme.make_label(label_txt, font_size, Color("#2D1404"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.74))
			lbl.add_theme_constant_override("outline_size", 1)
			lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hb.add_child(lbl)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())


func _style_parchment_button(
	btn: Button,
	font_size: int = 13,
	min_sz: Vector2 = Vector2(124.0, 36.0)
) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.55))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = FairArt.load_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = FairArt.load_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 8.0, 6.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())


func _on_state_reset() -> void:
	if _stage != null:
		_stage.reset_to_ready()
	if _ready_overlay != null:
		_ready_overlay.visible = true
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_perks_and_records()
	_refresh_hud()
	_refresh_tray_slots()


func open_modal() -> void:
	open_fair()


func open_fair() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	AudioSystem.set_music_override("festival_waltz")
	AudioSystem.set_ambience_override("morning_fair")
	if _stage != null:
		_stage.reset_to_ready()
	if _ready_overlay != null:
		_ready_overlay.visible = true
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_perks_and_records()
	_refresh_hud()
	_refresh_tray_slots()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_fair() -> void:
	if not visible:
		return
	if _stage != null:
		_stage.reset_to_ready()
	if _ready_overlay != null:
		_ready_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	visible = false
	AudioSystem.set_music_override("")
	AudioSystem.clear_ambience_override()
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible or _stage == null:
		return
	_stage.step(delta)
	_refresh_hud()
	_step_tray_wobble(delta)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.meta_pressed or kev.ctrl_pressed or kev.alt_pressed:
			return
		var phys: Key = kev.physical_keycode
		var logk: Key = kev.keycode
		if kev.pressed and not kev.echo:
			if event.is_action_pressed("toggle_pause") or phys == KEY_ESCAPE or logk == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				close_fair()
				return
			if event.is_action_pressed("toggle_mute"):
				return

			if _stage != null:
				if phys == KEY_SPACE or logk == KEY_SPACE or phys == KEY_ENTER or phys == KEY_KP_ENTER or logk == KEY_ENTER:
					if _stage.phase == "ready" or _stage.phase == "finished":
						_on_start_shift_pressed()
						get_viewport().set_input_as_handled()
						return

				if _stage.phase == "running":
					var slot_idx: int = _key_to_dish_slot(phys, logk)
					if slot_idx >= 0 and slot_idx < MENU_DISHES.size():
						var dish_id: String = str(MENU_DISHES[slot_idx].get("id", ""))
						_on_dish_slot_pressed(dish_id)
						get_viewport().set_input_as_handled()
						return

		# Consume all remaining keyboard events while modal is open
		get_viewport().set_input_as_handled()


func _key_to_dish_slot(phys: Key, logk: Key) -> int:
	if phys == KEY_1 or phys == KEY_KP_1 or logk == KEY_1:
		return 0
	if phys == KEY_2 or phys == KEY_KP_2 or logk == KEY_2:
		return 1
	if phys == KEY_3 or phys == KEY_KP_3 or logk == KEY_3:
		return 2
	if phys == KEY_4 or phys == KEY_KP_4 or logk == KEY_4:
		return 3
	if phys == KEY_5 or phys == KEY_KP_5 or logk == KEY_5:
		return 4
	if phys == KEY_6 or phys == KEY_KP_6 or logk == KEY_6:
		return 5
	return -1


# ==============================================================================
# UI CONSTRUCTION (SYMMETRICAL 16-BIT STORYBOOK LAYOUT INSIDE 1280x720)
# ==============================================================================

func _build_ui() -> void:
	# Warm sunrise dusk backdrop scrim
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.08, 0.04, 0.03, 0.66)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 24))
	center.add_child(_book)

	var root_vb := VBoxContainer.new()
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_theme_constant_override("separation", 7)
	_book.add_child(root_vb)

	# ── 1. Royal Velvet & Gold Header Strip with Clean Timer Bar & Score Cluster ──
	var hdr_banner := PanelContainer.new()
	hdr_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hdr_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_banner.add_theme_stylebox_override("panel", _make_banner_style(16.0, 8.0))
	root_vb.add_child(hdr_banner)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 10)
	hdr_banner.add_child(hdr)

	var pie_ico := TextureRect.new()
	pie_ico.texture = FairArt.load_tex(PATH_HEADER_PIE)
	pie_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pie_ico.custom_minimum_size = Vector2(28.0, 28.0)
	pie_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pie_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pie_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(pie_ico)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Утренняя пух-ярмарка»",
		18,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.add_theme_color_override("font_outline_color", Color(0.11, 0.04, 0.01, 0.92))
	title_lbl.add_theme_constant_override("outline_size", 1)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Symmetrical Timer & Smooth Progress Bar Capsule
	var timer_box := PanelContainer.new()
	timer_box.custom_minimum_size = Vector2(118.0, 36.0)
	timer_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	timer_box.add_theme_stylebox_override(
		"panel",
		_make_uniform_inset(Color(0.16, 0.08, 0.08, 0.90), Color("#C99944"), 9, 3)
	)
	hdr.add_child(timer_box)

	var timer_vb := VBoxContainer.new()
	timer_vb.add_theme_constant_override("separation", 2)
	timer_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_box.add_child(timer_vb)

	var timer_top := HBoxContainer.new()
	timer_top.alignment = BoxContainer.ALIGNMENT_CENTER
	timer_top.add_theme_constant_override("separation", 6)
	timer_vb.add_child(timer_top)

	var timer_cap: Label = PopuhovoTheme.make_label("Время", 10, Color("#E5D0AC"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	timer_top.add_child(timer_cap)

	_timer_lbl = PopuhovoTheme.make_label("45.0с", 12, Color("#FFF7DE"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_timer_lbl.custom_minimum_size = Vector2(42.0, 0.0)
	timer_top.add_child(_timer_lbl)

	_timer_bar = ProgressBar.new()
	_timer_bar.min_value = 0.0
	_timer_bar.max_value = SHIFT_DURATION
	_timer_bar.value = SHIFT_DURATION
	_timer_bar.show_percentage = false
	_timer_bar.custom_minimum_size = Vector2(96.0, 6.0)
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.09, 0.04, 0.04, 0.95)
	bar_bg.border_color = Color("#8C6232")
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(3)
	_timer_fill_style = StyleBoxFlat.new()
	_timer_fill_style.bg_color = Color("#58C96D")
	_timer_fill_style.set_corner_radius_all(2)
	_timer_bar.add_theme_stylebox_override("background", bar_bg)
	_timer_bar.add_theme_stylebox_override("fill", _timer_fill_style)
	timer_vb.add_child(_timer_bar)

	# Score & Guests Telemetry Pill
	var score_pill := PanelContainer.new()
	score_pill.custom_minimum_size = Vector2(0.0, 36.0)
	score_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	score_pill.add_theme_stylebox_override(
		"panel",
		_make_uniform_inset(Color(0.16, 0.08, 0.08, 0.90), Color("#C99944"), 10, 5)
	)
	hdr.add_child(score_pill)
	_score_lbl = PopuhovoTheme.make_label("Счёт: 0 · Гостей: 0", 13, Color("#FFE070"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	score_pill.add_child(_score_lbl)

	# Combo / АНШЛАГ! Status Badge (flips to gleaming gold during fever!)
	_combo_style_normal = _make_uniform_inset(Color(0.16, 0.08, 0.08, 0.90), Color("#9B7A52"), 10, 5)
	var t_gold_combo: Texture2D = FairArt.load_tex(PATH_BTN_GOLD_NORMAL)
	if t_gold_combo != null:
		_combo_style_fever = _make_9slice(t_gold_combo, 12.0, 12.0, 8.0, 8.0, 11.0, 11.0, 5.0, 5.0)
	else:
		_combo_style_fever = _make_uniform_inset(Color("#F0C244"), Color("#4A2504"), 10, 5)

	_combo_panel = PanelContainer.new()
	_combo_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_combo_panel.custom_minimum_size = Vector2(0.0, 36.0)
	_combo_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_combo_panel.add_theme_stylebox_override("panel", _combo_style_normal)
	hdr.add_child(_combo_panel)
	_combo_lbl = PopuhovoTheme.make_label("✦ ×1", 12, Color("#E5D4B8"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_combo_panel.add_child(_combo_lbl)

	# Secondary Parchment Close Button
	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_parchment_button(close_btn, 13, Vector2(118.0, 36.0))
	close_btn.pressed.connect(close_fair)
	hdr.add_child(close_btn)

	# ── 2. Active Upgrades & Flock Bonuses Bar (Symmetrical Emerald / Stone Badges) ──
	_perks_row = HBoxContainer.new()
	_perks_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_perks_row.add_theme_constant_override("separation", 7)
	_perks_row.custom_minimum_size = Vector2(0.0, 28.0)
	root_vb.add_child(_perks_row)

	# ── 3. Center Interactive Counter Stage (in Symmetrical Carved Bezel) ──
	var stage_center := CenterContainer.new()
	stage_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(stage_center)

	var stage_bezel := PanelContainer.new()
	stage_bezel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_bezel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 8))
	stage_center.add_child(stage_bezel)

	var stage_stack := Control.new()
	stage_stack.custom_minimum_size = STAGE_SIZE
	stage_stack.size = STAGE_SIZE
	stage_bezel.add_child(stage_stack)

	_stage = MorningFairStageCanvas.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.hud_changed.connect(_on_stage_hud_changed)
	_stage.dish_feedback.connect(_on_stage_dish_feedback)
	_stage.shift_finished.connect(_on_shift_finished)
	stage_stack.add_child(_stage)

	# ── 3A. READY State Royal Storybook Intro Card ──
	_ready_overlay = CenterContainer.new()
	_ready_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ready_overlay.visible = true
	_ready_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_ready_overlay)

	var ready_card := PanelContainer.new()
	ready_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ready_card.custom_minimum_size = Vector2(616.0, 232.0)
	ready_card.add_theme_stylebox_override("panel", _make_card_frame_style("royal", 16.0, 12.0))
	_ready_overlay.add_child(ready_card)

	var ready_vb := VBoxContainer.new()
	ready_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ready_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ready_vb.add_theme_constant_override("separation", 7)
	ready_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	ready_card.add_child(ready_vb)

	var ready_hdr_banner := PanelContainer.new()
	ready_hdr_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ready_hdr_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ready_hdr_banner.add_theme_stylebox_override("panel", _make_banner_style(16.0, 6.0))
	ready_vb.add_child(ready_hdr_banner)

	var r_title: Label = PopuhovoTheme.make_label(
		"★ Утренняя пух-ярмарка открывается! ★",
		17,
		Color("#FFE47A"),
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	r_title.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.95))
	r_title.add_theme_constant_override("outline_size", 2)
	ready_hdr_banner.add_child(r_title)

	var r_desc: Label = PopuhovoTheme.make_label(
		"Угощай попушков и почётных гостей 45 секунд! Жми [1]–[6], карточки или прямо на гостя.\nУгощения из корзинки дают ×2 чаевые · 3 гостя подряд включают ★ АНШЛАГ! ×2!",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	r_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ready_vb.add_child(r_desc)

	var ready_info_box := PanelContainer.new()
	ready_info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ready_info_box.add_theme_stylebox_override(
		"panel",
		_make_uniform_inset(Color("#FAF1DC"), Color("#C69B56"), 12, 6)
	)
	ready_vb.add_child(ready_info_box)

	var ready_info_vb := VBoxContainer.new()
	ready_info_vb.add_theme_constant_override("separation", 3)
	ready_info_box.add_child(ready_info_vb)

	_ready_record_lbl = PopuhovoTheme.make_label("Личный рекорд: 0 · Смен: 0", 12, Color("#613008"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	ready_info_vb.add_child(_ready_record_lbl)

	_ready_perks_lbl = PopuhovoTheme.make_label("", 11, Color("#1D5C27"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_ready_perks_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ready_info_vb.add_child(_ready_perks_lbl)

	var start_row := HBoxContainer.new()
	start_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ready_vb.add_child(start_row)

	_start_bell_btn = Button.new()
	_start_bell_btn.text = "★ Позвонить в колокольчик! [Space]"
	_style_gilded_button(_start_bell_btn, PATH_BELL_ICON, 14, Vector2(328.0, 40.0))
	_start_bell_btn.pressed.connect(_on_start_shift_pressed)
	start_row.add_child(_start_bell_btn)

	# ── 3B. FINISHED State Royal Completion Summary Card ──
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_result_overlay)

	var res_card := PanelContainer.new()
	res_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_card.custom_minimum_size = Vector2(610.0, 250.0)
	res_card.add_theme_stylebox_override("panel", _make_card_frame_style("royal", 16.0, 12.0))
	_result_overlay.add_child(res_card)

	var res_vb := VBoxContainer.new()
	res_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	res_vb.add_theme_constant_override("separation", 7)
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_card.add_child(res_vb)

	var res_hdr_banner := PanelContainer.new()
	res_hdr_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_hdr_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_hdr_banner.add_theme_stylebox_override("panel", _make_banner_style(16.0, 6.0))
	res_vb.add_child(res_hdr_banner)

	_result_title_lbl = PopuhovoTheme.make_label("★ Славная ярмарочная смена! ★", 18, Color("#FFE47A"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_result_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.95))
	_result_title_lbl.add_theme_constant_override("outline_size", 2)
	res_hdr_banner.add_child(_result_title_lbl)

	# Balanced 3-Column Completion Stat Cards
	var res_grid := GridContainer.new()
	res_grid.columns = 3
	res_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_grid.add_theme_constant_override("h_separation", 8)
	res_vb.add_child(res_grid)

	var stat_served_bundle: Dictionary = _make_result_stat_cell("Обслужено гостей")
	_result_served_val = stat_served_bundle.get("val", null) as Label
	res_grid.add_child(stat_served_bundle.get("panel", null) as PanelContainer)

	var stat_streak_bundle: Dictionary = _make_result_stat_cell("Макс. серия")
	_result_streak_val = stat_streak_bundle.get("val", null) as Label
	res_grid.add_child(stat_streak_bundle.get("panel", null) as PanelContainer)

	var stat_score_bundle: Dictionary = _make_result_stat_cell("Итоговый счёт")
	_result_score_val = stat_score_bundle.get("val", null) as Label
	res_grid.add_child(stat_score_bundle.get("panel", null) as PanelContainer)

	_result_stats_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_result_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_vb.add_child(_result_stats_lbl)

	_result_reward_panel = PanelContainer.new()
	_result_reward_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_result_reward_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_reward_panel.add_theme_stylebox_override("panel", _make_badge_style(true, 14.0, 5.0))
	res_vb.add_child(_result_reward_panel)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.add_theme_constant_override("separation", 8)
	_result_reward_panel.add_child(rew_row)

	var rew_ico := TextureRect.new()
	rew_ico.texture = FairArt.load_tex(PATH_RAINBOW_BTN)
	rew_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rew_ico.custom_minimum_size = Vector2(20.0, 20.0)
	rew_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rew_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(rew_ico)

	_result_reward_lbl = PopuhovoTheme.make_label("", 14, Color("#FFF9DF"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rew_row.add_child(_result_reward_lbl)

	var res_btns := HBoxContainer.new()
	res_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	res_btns.add_theme_constant_override("separation", 12)
	res_vb.add_child(res_btns)

	_result_replay_btn = Button.new()
	_result_replay_btn.text = "★ Ещё одна смена! [Space]"
	_style_gilded_button(_result_replay_btn, "", 14, Vector2(236.0, 38.0))
	_result_replay_btn.pressed.connect(_on_start_shift_pressed)
	res_btns.add_child(_result_replay_btn)

	var res_close_btn := Button.new()
	res_close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(res_close_btn, 14, Vector2(150.0, 38.0))
	res_close_btn.pressed.connect(close_fair)
	res_btns.add_child(res_close_btn)

	# ── 4. Bottom 6-Slot Symmetrical Serving Counter Tray ──
	var t_pn: Texture2D = FairArt.load_tex(PATH_BTN_PARCH_NORMAL)
	var t_ph: Texture2D = FairArt.load_tex(PATH_BTN_PARCH_HOVER)
	var t_gn: Texture2D = FairArt.load_tex(PATH_BTN_GOLD_NORMAL)
	var t_gh: Texture2D = FairArt.load_tex(PATH_BTN_GOLD_HOVER)
	_slot_style_parch_normal = _make_9slice(t_pn, 14.0, 14.0, 10.0, 10.0, 8.0, 8.0, 6.0, 6.0) if t_pn != null else PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 8, 6, true)
	_slot_style_parch_hover = _make_9slice(t_ph, 14.0, 14.0, 10.0, 10.0, 8.0, 8.0, 6.0, 6.0) if t_ph != null else PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 8, 6, true)
	_slot_style_gold_normal = _make_9slice(t_gn, 12.0, 12.0, 10.0, 10.0, 8.0, 8.0, 6.0, 6.0) if t_gn != null else PopuhovoTheme.make_slot_style(true)
	_slot_style_gold_hover = _make_9slice(t_gh, 12.0, 12.0, 10.0, 10.0, 8.0, 8.0, 6.0, 6.0) if t_gh != null else PopuhovoTheme.make_slot_style(true)

	var tray_panel := PanelContainer.new()
	tray_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tray_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_panel.add_theme_stylebox_override("panel", _make_banner_style(12.0, 8.0))
	root_vb.add_child(tray_panel)

	var tray_hbox := HBoxContainer.new()
	tray_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_hbox.add_theme_constant_override("separation", 8)
	tray_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_panel.add_child(tray_hbox)

	_tray_slots.clear()
	for i: int in range(MENU_DISHES.size()):
		var d: Dictionary = MENU_DISHES[i]
		var dish_id: String = str(d.get("id", ""))
		var dname: String = str(d.get("short", str(d.get("name", ""))))
		var slot_wrap := Control.new()
		slot_wrap.custom_minimum_size = Vector2(138.0, 110.0)
		slot_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tray_hbox.add_child(slot_wrap)

		var btn := Button.new()
		btn.text = ""
		btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_stylebox_override("normal", _slot_style_parch_normal)
		btn.add_theme_stylebox_override("hover", _slot_style_parch_hover)
		btn.add_theme_stylebox_override("pressed", _slot_style_parch_normal)
		btn.add_theme_stylebox_override("disabled", _slot_style_parch_normal)
		slot_wrap.add_child(btn)

		var inner_vb := VBoxContainer.new()
		inner_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_vb.offset_left = 10
		inner_vb.offset_right = -10
		inner_vb.offset_top = 7
		inner_vb.offset_bottom = -7
		inner_vb.add_theme_constant_override("separation", 2)
		inner_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		inner_vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(inner_vb)

		var top_row := HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_theme_constant_override("separation", 4)
		inner_vb.add_child(top_row)

		var hk_lbl: Label = PopuhovoTheme.make_label("[%d]" % (i + 1), 11, Color("#5E300E"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		hk_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_child(hk_lbl)

		var demand_lbl: Label = PopuhovoTheme.make_label("", 10, Color("#B52B14"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		demand_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		demand_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_child(demand_lbl)

		var ico_holder := CenterContainer.new()
		ico_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_vb.add_child(ico_holder)

		var ico_box := PanelContainer.new()
		ico_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_box.custom_minimum_size = Vector2(42.0, 42.0)
		ico_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_box.add_theme_stylebox_override("panel", _make_uniform_inset(Color("#FAF1DA"), Color("#A9814D"), 4, 4))
		ico_holder.add_child(ico_box)

		var ico := TextureRect.new()
		ico.texture = FairArt.get_dish_tex(dish_id)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(32.0, 32.0)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_box.add_child(ico)

		var name_lbl: Label = PopuhovoTheme.make_label(dname, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_vb.add_child(name_lbl)

		var tag_lbl: Label = PopuhovoTheme.make_label("От Гнездюха", 10, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_vb.add_child(tag_lbl)

		btn.pressed.connect(_on_dish_slot_pressed.bind(dish_id))
		btn.mouse_entered.connect(_on_dish_slot_hovered.bind(dish_id))
		btn.mouse_exited.connect(_on_dish_slot_unhovered)

		_tray_slots.append({
			"dish_id": dish_id,
			"btn": btn,
			"hk_lbl": hk_lbl,
			"demand_lbl": demand_lbl,
			"ico_box": ico_box,
			"name_lbl": name_lbl,
			"tag_lbl": tag_lbl,
			"wobble_t": 0.0,
		})

	# ── 5. Compact Bottom Hint Strip ──
	_status_hint_lbl = PopuhovoTheme.make_label(
		"[1]–[6] или нажатие на гостя подают угощение мгновенно · Золотые карточки берут блюдо из корзинки за ×2 чаевые!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	root_vb.add_child(_status_hint_lbl)


func _make_result_stat_cell(caption: String) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override(
		"panel",
		_make_uniform_inset(Color("#FAF1DC"), Color("#C69B56"), 10, 6)
	)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	panel.add_child(vb)

	var val_lbl: Label = PopuhovoTheme.make_label("0", 17, Color("#4D2404"), HORIZONTAL_ALIGNMENT_CENTER, true)
	vb.add_child(val_lbl)

	var cap_lbl: Label = PopuhovoTheme.make_label(caption, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	vb.add_child(cap_lbl)

	return {"panel": panel, "val": val_lbl}


func _make_perk_chip(text: String, active: bool) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pill.add_theme_stylebox_override("panel", _make_badge_style(active, 10.0, 4.0))
	var col: Color = Color("#FFF9DF") if active else Color("#5A422B")
	var lbl: Label = PopuhovoTheme.make_label(text, 11, col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pill.add_child(lbl)
	return pill


# ==============================================================================
# ACTIONS, PERK DISPLAY & TELEMETRY REFRESH
# ==============================================================================

func _on_start_shift_pressed() -> void:
	if _ready_overlay != null:
		_ready_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.start_shift()
	_refresh_perks_and_records()
	_refresh_hud()
	_refresh_tray_slots()


func _on_dish_slot_pressed(dish_id: String) -> void:
	if _stage == null:
		return
	if _stage.phase == "ready":
		_on_start_shift_pressed()
		return
	if _stage.phase != "running":
		return
	_stage.serve_by_dish(dish_id)
	_refresh_tray_slots()


func _on_dish_slot_hovered(dish_id: String) -> void:
	if _stage != null:
		_stage.highlight_dish_id = dish_id


func _on_dish_slot_unhovered() -> void:
	if _stage != null:
		_stage.highlight_dish_id = ""


func _on_stage_hud_changed() -> void:
	_refresh_hud()
	_refresh_tray_slots()


func _on_stage_dish_feedback(dish_id: String, matched: bool) -> void:
	if not matched:
		for slot: Dictionary in _tray_slots:
			if str(slot.get("dish_id", "")) == dish_id:
				slot["wobble_t"] = 0.34
				break
	_refresh_tray_slots()


func _step_tray_wobble(dt: float) -> void:
	for slot: Dictionary in _tray_slots:
		var wt: float = float(slot.get("wobble_t", 0.0))
		if wt > 0.0:
			wt = maxf(0.0, wt - dt)
			slot["wobble_t"] = wt
			var btn_v: Variant = slot.get("btn", null)
			if btn_v is Button:
				var btn: Button = btn_v as Button
				var dx: float = sin(wt * 42.0) * 5.0 * (wt / 0.34) if wt > 0.0 else 0.0
				btn.position.x = dx


func _refresh_perks_and_records() -> void:
	var bakery_lv: int = FluffSystem.get_village_upgrade_level("bakery")
	var has_strawberry: bool = FluffSystem.has_flock_companion("strawberry_popuh")
	var has_feast: bool = FluffSystem.has_museum_perk("royal_feast")

	if _perks_row != null:
		for ch: Node in _perks_row.get_children():
			ch.queue_free()

		var rec_chip: PanelContainer = _make_perk_chip("★ Рекорд: %d · Смен: %d" % [FluffSystem.morning_fair_best_score, FluffSystem.morning_fair_shifts_done], true)
		_perks_row.add_child(rec_chip)

		if bakery_lv >= 3:
			_perks_row.add_child(_make_perk_chip("✓ Пекарня III: +25% · почётные чаще", true))
		elif bakery_lv >= 2:
			_perks_row.add_child(_make_perk_chip("✓ Пекарня Ур. II: +25% чаевых", true))
		else:
			_perks_row.add_child(_make_perk_chip("✦ Пекарня Ур. II: +25% чаевых", false))

		if has_strawberry:
			_perks_row.add_child(_make_perk_chip("♥ Клубничка: +20% терп., +15% чаев.", true))
		else:
			_perks_row.add_child(_make_perk_chip("✦ Клубничка в стайке: +20% терп.", false))

		if has_feast:
			_perks_row.add_child(_make_perk_chip("✓ Королевский пир: +25% чаевых", true))
		else:
			_perks_row.add_child(_make_perk_chip("✦ Зал Чудес (Пир): +25% чаевых", false))

	if _ready_record_lbl != null:
		_ready_record_lbl.text = "Личный рекорд: %d · Смен: %d · Всего обслужено: %d" % [
			FluffSystem.morning_fair_best_score,
			FluffSystem.morning_fair_shifts_done,
			FluffSystem.morning_fair_total_served,
		]

	if _ready_perks_lbl != null:
		var active_notes: Array[String] = []
		if bakery_lv >= 2:
			active_notes.append("Пекарня (+25%% чаевых%s)" % (" и чаще почётные гости" if bakery_lv >= 3 else ""))
		if has_strawberry:
			active_notes.append("Клубничка (+20% терпения, +15% чаевых)")
		if has_feast:
			active_notes.append("Королевский пир (+25% чаевых)")
		if active_notes.is_empty():
			_ready_perks_lbl.text = "Совет: позови Клубничку в стайку или улучши Пекарню для бонусных чаевых!"
			_ready_perks_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		else:
			_ready_perks_lbl.text = "✓ Активные бонусы: %s" % " · ".join(active_notes)
			_ready_perks_lbl.add_theme_color_override("font_color", Color("#1D5C27"))


func _refresh_hud() -> void:
	if _stage == null:
		return
	if _timer_lbl != null:
		_timer_lbl.text = "%.1fс" % _stage.time_left
		if _stage.phase == "running" and _stage.time_left <= 8.0:
			_timer_lbl.add_theme_color_override("font_color", Color("#FF947A"))
		elif _stage.phase == "running" and _stage.time_left <= 15.0:
			_timer_lbl.add_theme_color_override("font_color", Color("#FFE070"))
		else:
			_timer_lbl.add_theme_color_override("font_color", Color("#FFF7DE"))

	if _timer_bar != null:
		_timer_bar.value = clampf(_stage.time_left, 0.0, SHIFT_DURATION)
		if _timer_fill_style != null:
			var ratio: float = clampf(_stage.time_left / SHIFT_DURATION, 0.0, 1.0)
			if ratio > 0.45:
				_timer_fill_style.bg_color = Color("#E8BE3E").lerp(Color("#58C96D"), (ratio - 0.45) / 0.55)
			elif ratio > 0.20:
				_timer_fill_style.bg_color = Color("#E86148").lerp(Color("#E8BE3E"), (ratio - 0.20) / 0.25)
			else:
				_timer_fill_style.bg_color = Color("#E8523E")

	if _score_lbl != null:
		_score_lbl.text = "Счёт: %d · Гостей: %d" % [_stage.score, _stage.served_count]

	var is_fever: bool = _stage.streak >= ANSHLAG_STREAK
	if _combo_panel != null and is_fever != _combo_was_fever:
		_combo_was_fever = is_fever
		_combo_panel.add_theme_stylebox_override("panel", _combo_style_fever if is_fever else _combo_style_normal)

	if _combo_lbl != null:
		if is_fever:
			_combo_lbl.text = "★ АНШЛАГ! ×2 (×%d)" % _stage.streak
			_combo_lbl.add_theme_color_override("font_color", Color("#2D1404"))
		elif _stage.streak > 0:
			_combo_lbl.text = "✦ Серия %d/%d" % [_stage.streak, ANSHLAG_STREAK]
			_combo_lbl.add_theme_color_override("font_color", Color("#FFE49A"))
		else:
			_combo_lbl.text = "✦ ×1"
			_combo_lbl.add_theme_color_override("font_color", Color("#E5D4B8"))


func _refresh_tray_slots() -> void:
	var waiting_ids: Array[String] = _stage.get_waiting_dish_ids() if _stage != null else []
	var running: bool = _stage != null and _stage.phase == "running"
	for slot: Dictionary in _tray_slots:
		var dish_id: String = str(slot.get("dish_id", ""))
		var inv_cnt: int = FluffSystem.get_item_count(dish_id)
		var has_inv: bool = inv_cnt > 0
		var is_wanted: bool = running and waiting_ids.has(dish_id)
		var btn_v: Variant = slot.get("btn", null)
		var hk_v: Variant = slot.get("hk_lbl", null)
		var demand_v: Variant = slot.get("demand_lbl", null)
		var ico_box_v: Variant = slot.get("ico_box", null)
		var tag_v: Variant = slot.get("tag_lbl", null)
		var name_v: Variant = slot.get("name_lbl", null)

		if btn_v is Button:
			var btn: Button = btn_v as Button
			btn.add_theme_stylebox_override("normal", _slot_style_gold_normal if has_inv else _slot_style_parch_normal)
			btn.add_theme_stylebox_override("hover", _slot_style_gold_hover if has_inv else _slot_style_parch_hover)
			btn.add_theme_stylebox_override("pressed", _slot_style_gold_normal if has_inv else _slot_style_parch_normal)
			if is_wanted:
				btn.modulate = Color(1.07, 1.04, 0.94, 1.0)
			else:
				btn.modulate = Color.WHITE

		if ico_box_v is PanelContainer:
			var ibox: PanelContainer = ico_box_v as PanelContainer
			ibox.add_theme_stylebox_override(
				"panel",
				_make_uniform_inset(
					Color("#FFF7DC") if (has_inv or is_wanted) else Color("#FAF1DA"),
					Color("#9C5808") if has_inv else (Color("#C8461C") if is_wanted else Color("#A9814D")),
					4,
					4
				)
			)

		if hk_v is Label:
			var hkl: Label = hk_v as Label
			hkl.add_theme_color_override("font_color", Color("#2D1404") if has_inv else Color("#5E300E"))

		if demand_v is Label:
			var dl: Label = demand_v as Label
			if is_wanted:
				dl.text = "★ Ждёт!"
				dl.add_theme_color_override("font_color", Color("#8A1A0A"))
			elif has_inv:
				dl.text = "×%d" % inv_cnt
				dl.add_theme_color_override("font_color", Color("#3B1C06"))
			else:
				dl.text = ""

		if name_v is Label:
			var nl: Label = name_v as Label
			nl.add_theme_color_override("font_color", Color("#2D1404") if has_inv else PopuhovoTheme.INK_DARK)

		if tag_v is Label:
			var tl: Label = tag_v as Label
			if has_inv:
				tl.text = "★ Из корзинки ×2"
				tl.add_theme_color_override("font_color", Color("#4A2004"))
			else:
				tl.text = "От Гнездюха"
				tl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)


func _on_shift_finished(stats: Dictionary) -> void:
	var served: int = int(stats.get("served", 0))
	var vip_served: int = int(stats.get("vip_served", 0))
	var inv_served: int = int(stats.get("inv_served", 0))
	var max_strk: int = int(stats.get("max_streak", 0))
	var final_score: int = int(stats.get("score", 0))
	var buttons_reward: int = int(stats.get("buttons_reward", 0))

	var is_new_best: bool = final_score > FluffSystem.morning_fair_best_score and final_score > 0
	FluffSystem.record_morning_fair_shift(served, final_score, buttons_reward, vip_served)
	var best_now: int = FluffSystem.morning_fair_best_score

	if _result_title_lbl != null:
		if served >= 15 or final_score >= 600:
			_result_title_lbl.text = "★ Легенда Утренней пух-ярмарки! ★"
			_result_title_lbl.add_theme_color_override("font_color", Color("#FFE868"))
		elif served >= 8:
			_result_title_lbl.text = "★ Славная смена у Пекарни Гнездюха! ★"
			_result_title_lbl.add_theme_color_override("font_color", Color("#C4F5A8"))
		else:
			_result_title_lbl.text = "♥ Уютное ярмарочное утро! ♥"
			_result_title_lbl.add_theme_color_override("font_color", Color("#FFD8A8"))

	if _result_served_val != null:
		_result_served_val.text = "%d" % served
	if _result_streak_val != null:
		_result_streak_val.text = "×%d" % max_strk
	if _result_score_val != null:
		_result_score_val.text = "%d" % final_score

	if _result_stats_lbl != null:
		var details: Array[String] = ["Почётных гостей: %d" % vip_served]
		if inv_served > 0:
			details.append("Из корзинки: %d" % inv_served)
		details.append("Личный рекорд: %d" % best_now)
		var best_tag: String = "  ★ НОВЫЙ РЕКОРД!" if is_new_best else ""
		_result_stats_lbl.text = "%s%s" % [" · ".join(details), best_tag]

	if _result_reward_panel != null:
		_result_reward_panel.add_theme_stylebox_override("panel", _make_badge_style(buttons_reward > 0, 14.0, 5.0))

	if _result_reward_lbl != null:
		if buttons_reward > 0:
			_result_reward_lbl.text = "★ Награда смены: +%d радужных пуговок!" % buttons_reward
			_result_reward_lbl.add_theme_color_override("font_color", Color("#FFF9DF"))
		else:
			_result_reward_lbl.text = "Гости уже выстроились к следующей смене — попробуй ещё раз!"
			_result_reward_lbl.add_theme_color_override("font_color", Color("#4A2F16"))

	if _result_overlay != null:
		_result_overlay.visible = true
	_refresh_perks_and_records()
	_refresh_hud()
	_refresh_tray_slots()
