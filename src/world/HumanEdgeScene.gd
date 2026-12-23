class_name HumanEdgeScene
extends Node2D

## Playable 16-bit twilight forest clearing just beyond the Magic Barrier
## ("Окраина за Барьером · Тропа к Деревне людей"), 1440×900 walkable biome.
##
## Features:
## - West shimmering emerald-cyan Magic Barrier & Mossy Arch return portal to Popuhovo
## - North-Center: Гнездо Сороки-модницы + built-in 16-bit Magpie Barter Overlay (5 trades)
## - Center-South: Древний Пух-пух with sleepy breathing/Zzz/tail animations + 3-choice popup
## - North-East: Ловушка деревенского парня со сладким горошком (animated disarm + victory ribbon)
## - East: Деревянный забор Деревни людей with glowing cottages, chimneys, lanterns & Night Gift Basket
## - 5 forageable shiny pebbles / cheese crumbs / clover / sweet pea pickups + companion following

const MAP_W: float = 1440.0
const MAP_H: float = 900.0
const BARRIER_X: float = 112.0
const FENCE_X: float = 1218.0
const MAX_LIGHTS: int = 32

const GLADE_DIR: String = "res://assets/placeholder/glade_nest/"
const VILLAGE_DIR: String = "res://assets/placeholder/glade_nest/village/"
const ICON_DIR: String = "res://assets/original/icons/"

const PATH_MAGPIE_SPRITE: String = "res://assets/original/popushki/magpie_fashionista.png"
const PATH_MAGPIE_PORTRAIT: String = "res://assets/original/ui/portrait_magpie_fashionista.png"
const PATH_PUHPUH_SLEEP: String = "res://assets/original/popushki/ancient_puhpuh_sleeping.png"
const PATH_PUHPUH_STARTLED: String = "res://assets/original/popushki/ancient_puhpuh_startled.png"
const PATH_PEA_TRAP_ARMED: String = "res://assets/original/ui/prop_pea_trap.png"
const PATH_PEA_TRAP_DISARMED: String = "res://assets/original/ui/prop_pea_trap_disarmed.png"

const PATH_ICON_BUTTON: String = "res://assets/original/icons/icon_rainbow_button.png"
const PATH_ICON_CHEESE: String = "res://assets/original/icons/item_cheese_wedge.png"
const PATH_ICON_PEBBLE: String = "res://assets/original/icons/rainbow_pebble.png"
const PATH_ICON_PEA_POD: String = "res://assets/original/icons/item_sweet_pea_pod.png"
const PATH_ICON_CLOVER: String = "res://assets/original/icons/forage_clover.png"
const PATH_ICON_BEADS: String = "res://assets/original/icons/icon_magpie_beads.png"
const PATH_ICON_BROOCH: String = "res://assets/original/icons/icon_magpie_brooch.png"
const PATH_ICON_BERRY_FALLBACK: String = "res://assets/original/icons/berry_strawberry.png"

const EXIT_PORTAL_POS: Vector2 = Vector2(128.0, 456.0)
const PLAYER_SPAWN_POS: Vector2 = Vector2(214.0, 462.0)
const MAGPIE_POS: Vector2 = Vector2(680.0, 246.0)
const PUHPUH_POS: Vector2 = Vector2(664.0, 648.0)
const TRAP_POS: Vector2 = Vector2(1072.0, 250.0)
const FENCE_GIFT_POS: Vector2 = Vector2(1190.0, 468.0)

const MAGPIE_GREETINGS: Array[String] = [
	"«Карр-блеск! Залетай поближе, пушистик — у меня брошки, бусы и отборный деревенский сыр!»",
	"«Ничего в лесу не сверкает ярче моих бусин... кроме, пожалуй, парочки радужных камушков!»",
	"«Только честный сорочий бартер! Ягодки и блестяшки — на наряды, сыр и пуговки!»",
]

const BERRY_OFFERING_IDS: Array[String] = [
	"strawberry", "blueberry", "cloudberry", "lingonberry", "raspberry", "sweet_pea_pod",
]

static var _tex_cache: Dictionary = {}

var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.4
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _external_ui_locked: bool = false
var _local_overlay_open: bool = false
var _greeting_idx: int = 0
var _sneak_bonus_uses: int = 0
var _fence_gift_cd: float = 0.0
var _dynamic_drop_counter: int = 0

var _terrain_layer: HumanEdgeTerrainLayer
var _barrier_fx: BarrierCurtainFx
var _shadow_entries: Array[Vector3] = []
var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []

var _exit_portal: BarrierExitPortal
var _magpie_landmark: MagpieNestLandmark
var _puhpuh_landmark: AncientPuhpuhLandmark
var _trap_landmark: PeaTrapLandmark
var _fence_landmark: FenceGiftLanternLandmark
var _pickups: Array[EdgeForagePickup] = []
var _firefly_layer: TwilightFireflyLayer

var _hud_layer: CanvasLayer
var _hud_panel: PanelContainer
var _hud_status_label: Label

var _modal_layer: CanvasLayer
var _magpie_root: Control
var _magpie_quote_lbl: Label
var _magpie_buttons_lbl: Label
var _magpie_trades_lbl: Label
var _magpie_scroll: ScrollContainer
var _magpie_list_vbox: VBoxContainer

var _puhpuh_root: Control
var _puhpuh_status_lbl: Label
var _puhpuh_btn_sneak: Button
var _puhpuh_btn_tail: Button
var _puhpuh_btn_hiss: Button

var _fence_root: Control
var _fence_subtitle_lbl: Label
var _fence_berry_btn: Button
var _fence_free_btn: Button


# === Safe Asset Loader & Procedural 16-Bit Fallbacks ===

func _load_texture_safe(res_path: String, fallback_builder: Callable = Callable()) -> Texture2D:
	if _tex_cache.has(res_path):
		var cached_v: Variant = _tex_cache[res_path]
		if cached_v is Texture2D:
			return cached_v as Texture2D
	var tex: Texture2D = null
	if not res_path.is_empty():
		if ResourceLoader.exists(res_path):
			var res: Resource = ResourceLoader.load(res_path)
			if res is Texture2D:
				tex = res as Texture2D
		if tex == null and FileAccess.file_exists(res_path):
			var abs_path: String = ProjectSettings.globalize_path(res_path)
			var img: Image = Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	if tex == null and fallback_builder.is_valid():
		var fb_v: Variant = fallback_builder.call()
		if fb_v is Texture2D:
			tex = fb_v as Texture2D
	if tex != null:
		_tex_cache[res_path] = tex
	return tex


func _px_rect(img: Image, x0: int, y0: int, w: int, h: int, col: Color) -> void:
	var iw: int = img.get_width()
	var ih: int = img.get_height()
	for yy: int in range(maxi(0, y0), mini(ih, y0 + h)):
		for xx: int in range(maxi(0, x0), mini(iw, x0 + w)):
			img.set_pixel(xx, yy, col)


func _px_ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	var iw: int = img.get_width()
	var ih: int = img.get_height()
	var x_min: int = maxi(0, int(floorf(cx - rx - 1.0)))
	var x_max: int = mini(iw - 1, int(ceilf(cx + rx + 1.0)))
	var y_min: int = maxi(0, int(floorf(cy - ry - 1.0)))
	var y_max: int = mini(ih - 1, int(ceilf(cy + ry + 1.0)))
	for yy: int in range(y_min, y_max + 1):
		for xx: int in range(x_min, x_max + 1):
			var dx: float = (float(xx) - cx) / maxf(1.0, rx)
			var dy: float = (float(yy) - cy) / maxf(1.0, ry)
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(xx, yy, col)


func _make_fallback_magpie_tex() -> Texture2D:
	var img: Image = Image.create(96, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var ol := Color("#1a1924")
	var ink := Color("#232738")
	var teal := Color("#2e7d82")
	var cream := Color("#f5f1e6")
	var gold := Color("#f5cb4f")
	var pearl := Color("#f6e5ff")
	var ruby := Color("#de4a68")
	# Long angled magpie tail
	for i: int in range(28):
		var tx: int = 58 + i
		var ty: int = 56 + int(roundf(float(i) * 0.62))
		_px_rect(img, tx, ty - 4, 4, 8, ol)
		_px_rect(img, tx, ty - 2, 3, 5, teal if (i % 4 < 2) else ink)
	# Plump body & glossy wing
	_px_ellipse(img, 46.0, 56.0, 19.0, 15.0, ol)
	_px_ellipse(img, 46.0, 56.0, 16.0, 12.0, ink)
	_px_ellipse(img, 43.0, 60.0, 11.0, 7.0, cream)
	_px_ellipse(img, 51.0, 54.0, 11.0, 6.0, teal)
	# Head & jaunty crest
	_px_ellipse(img, 36.0, 36.0, 12.0, 11.0, ol)
	_px_ellipse(img, 36.0, 36.0, 10.0, 9.0, ink)
	_px_rect(img, 38, 22, 6, 4, teal)
	# Sharp beak holding a sparkling pearl
	_px_rect(img, 18, 35, 9, 4, ol)
	_px_rect(img, 19, 36, 7, 2, Color("#60677a"))
	# Bright eye + white specular glint
	_px_rect(img, 31, 33, 4, 4, gold)
	_px_rect(img, 32, 34, 2, 2, ol)
	_px_rect(img, 31, 33, 1, 1, Color.WHITE)
	# Pearl necklace & ruby brooch
	for b: int in range(5):
		_px_rect(img, 30 + b * 4, 45 + (1 if b % 2 == 0 else 2), 3, 3, pearl)
	_px_rect(img, 38, 49, 6, 6, gold)
	_px_rect(img, 39, 50, 4, 4, ruby)
	# Feet perched on branch
	_px_rect(img, 40, 70, 3, 10, ol)
	_px_rect(img, 49, 70, 3, 10, ol)
	_px_rect(img, 36, 79, 10, 3, ol)
	_px_rect(img, 46, 79, 10, 3, ol)
	return ImageTexture.create_from_image(img)


func _make_fallback_magpie_portrait() -> Texture2D:
	var img: Image = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color("#2d3c47"))
	_px_ellipse(img, 64.0, 64.0, 56.0, 56.0, Color("#3a4e5b"))
	var ol := Color("#171923")
	var ink := Color("#23293a")
	var teal := Color("#368d94")
	var cream := Color("#f7f2e4")
	var gold := Color("#f8d256")
	var ruby := Color("#e44d6e")
	_px_ellipse(img, 68.0, 96.0, 34.0, 28.0, ol)
	_px_ellipse(img, 68.0, 96.0, 30.0, 24.0, ink)
	_px_ellipse(img, 60.0, 102.0, 20.0, 16.0, cream)
	_px_ellipse(img, 62.0, 54.0, 24.0, 22.0, ol)
	_px_ellipse(img, 62.0, 54.0, 20.0, 18.0, ink)
	_px_ellipse(img, 74.0, 44.0, 10.0, 6.0, teal)
	_px_rect(img, 24, 52, 20, 8, ol)
	_px_rect(img, 26, 54, 16, 4, Color("#687084"))
	_px_rect(img, 50, 48, 8, 8, gold)
	_px_rect(img, 52, 50, 4, 4, ol)
	_px_rect(img, 51, 49, 2, 2, Color.WHITE)
	for i: int in range(6):
		_px_ellipse(img, 46.0 + float(i) * 7.0, 79.0 + sin(float(i) * 0.6) * 4.0, 3.0, 3.0, Color("#f8ecff"))
	_px_ellipse(img, 64.0, 88.0, 7.0, 7.0, gold)
	_px_ellipse(img, 64.0, 88.0, 4.0, 4.0, ruby)
	return ImageTexture.create_from_image(img)


func _make_fallback_puhpuh_tex(startled: bool) -> Texture2D:
	var img: Image = Image.create(128, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var ol := Color("#3d2214")
	var fur_base := Color("#d89452")
	var fur_hi := Color("#f2c282")
	var fur_stripe := Color("#8e4c24")
	var cream := Color("#fff2d6")
	var heart_pink := Color("#f57da4")
	var heart_hi := Color("#ffb8d0")

	var cy: float = 46.0 if startled else 56.0
	var rx: float = 42.0 if startled else 44.0
	var ry: float = 31.0 if startled else 27.0
	# Plump giant round tabby body
	_px_ellipse(img, 62.0, cy, rx + 3.0, ry + 3.0, ol)
	_px_ellipse(img, 62.0, cy, rx, ry, fur_base)
	_px_ellipse(img, 58.0, cy - 6.0, rx * 0.72, ry * 0.62, fur_hi)
	# Tabby back stripes
	for s: int in range(4):
		var sx: int = 44 + s * 11
		_px_rect(img, sx, int(cy - ry) + 4, 5, 14, fur_stripe)
	# Cute triangular ears
	var ear_y: int = int(cy - ry) - 2
	_px_ellipse(img, 36.0, float(ear_y + 4), 8.0, 10.0, ol)
	_px_ellipse(img, 36.0, float(ear_y + 4), 6.0, 8.0, fur_base)
	_px_ellipse(img, 36.0, float(ear_y + 5), 3.0, 4.0, heart_pink)
	_px_ellipse(img, 54.0, float(ear_y + 2), 8.0, 10.0, ol)
	_px_ellipse(img, 54.0, float(ear_y + 2), 6.0, 8.0, fur_base)
	_px_ellipse(img, 54.0, float(ear_y + 3), 3.0, 4.0, heart_pink)
	# Face muzzle & eyes
	_px_ellipse(img, 42.0, cy + 4.0, 15.0, 11.0, cream)
	if startled:
		_px_ellipse(img, 35.0, cy - 2.0, 5.0, 6.0, Color.WHITE)
		_px_ellipse(img, 49.0, cy - 2.0, 5.0, 6.0, Color.WHITE)
		_px_rect(img, 34, int(cy - 3.0), 3, 3, ol)
		_px_rect(img, 48, int(cy - 3.0), 3, 3, ol)
		_px_ellipse(img, 42.0, cy + 8.0, 5.0, 4.0, Color("#a33548"))
		# Bristled fluff tufts when startled
		for t: int in range(6):
			var ang: float = -PI * 0.85 + float(t) * 0.55
			var tx: int = int(62.0 + cos(ang) * (rx + 5.0))
			var ty: int = int(cy + sin(ang) * (ry + 5.0))
			_px_rect(img, tx - 2, ty - 2, 5, 5, fur_hi)
	else:
		# Cozy closed sleeping eyes & gentle smile
		_px_rect(img, 31, int(cy), 8, 2, ol)
		_px_rect(img, 45, int(cy), 8, 2, ol)
		_px_rect(img, 40, int(cy + 4.0), 4, 2, heart_pink)
	# Canonical small pink heart mark on his plump rump!
	var hx: int = 84
	var hy: int = int(cy + 2.0)
	_px_rect(img, hx - 4, hy - 3, 4, 4, heart_pink)
	_px_rect(img, hx + 1, hy - 3, 4, 4, heart_pink)
	_px_rect(img, hx - 5, hy - 1, 11, 4, heart_pink)
	_px_rect(img, hx - 3, hy + 3, 7, 2, heart_pink)
	_px_rect(img, hx - 1, hy + 5, 3, 2, heart_pink)
	_px_rect(img, hx - 3, hy - 2, 2, 2, heart_hi)
	return ImageTexture.create_from_image(img)


func _make_fallback_pea_trap_tex(disarmed: bool) -> Texture2D:
	var img: Image = Image.create(80, 80, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var ol := Color("#352012")
	var wood := Color("#9d673a")
	var wood_lt := Color("#c68e55")
	var wood_dk := Color("#6f4422")
	var pea_lt := Color("#7ef27a")
	var pea_dk := Color("#2e9e44")
	var ribbon := Color("#e8485a")
	var ribbon_gold := Color("#f8d557")

	if disarmed:
		# Crate flat and harmless on the grass
		_px_rect(img, 14, 34, 52, 34, ol)
		_px_rect(img, 17, 37, 46, 28, wood)
		_px_rect(img, 17, 37, 46, 5, wood_lt)
		_px_rect(img, 17, 49, 46, 3, wood_dk)
		_px_rect(img, 17, 60, 46, 5, wood_dk)
		# Fallen prop stick beside crate
		_px_rect(img, 62, 64, 14, 4, ol)
		_px_rect(img, 63, 65, 12, 2, wood_lt)
		# Victory ribbon bow tied neatly on top!
		_px_rect(img, 36, 34, 8, 34, ribbon)
		_px_rect(img, 38, 34, 4, 34, ribbon_gold)
		_px_ellipse(img, 31.0, 31.0, 8.0, 5.0, ribbon)
		_px_ellipse(img, 49.0, 31.0, 8.0, 5.0, ribbon)
		_px_ellipse(img, 40.0, 32.0, 5.0, 5.0, ribbon_gold)
	else:
		# Glowing sweet peas underneath the propped crate
		_px_ellipse(img, 36.0, 64.0, 12.0, 6.0, pea_dk)
		_px_ellipse(img, 31.0, 63.0, 4.0, 4.0, pea_lt)
		_px_ellipse(img, 38.0, 61.0, 4.0, 4.0, pea_lt)
		_px_ellipse(img, 44.0, 64.0, 4.0, 4.0, pea_lt)
		# Diagonal prop stick
		for i: int in range(26):
			_px_rect(img, 54 - int(float(i) * 0.15), 42 + i, 4, 3, ol)
			_px_rect(img, 55 - int(float(i) * 0.15), 43 + i, 2, 2, wood_lt)
		# Tilted wooden crate balanced on the stick
		for row: int in range(30):
			var shift: int = int(roundf(float(row) * 0.22))
			_px_rect(img, 16 + shift, 18 + row, 44, 3, ol)
			if row >= 3 and row < 27:
				var col_r: Color = wood_lt if row < 8 else (wood_dk if (row % 8 == 0) else wood)
				_px_rect(img, 19 + shift, 18 + row, 38, 2, col_r)
	return ImageTexture.create_from_image(img)


func _make_fallback_icon_tex(tint: Color) -> Texture2D:
	var img: Image = Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	_px_ellipse(img, 12.0, 12.0, 9.0, 9.0, Color("#241712"))
	_px_ellipse(img, 12.0, 12.0, 7.0, 7.0, tint)
	_px_rect(img, 9, 8, 3, 3, Color(1.0, 1.0, 1.0, 0.90))
	return ImageTexture.create_from_image(img)


func _loc_or(key: String, fallback: String) -> String:
	var val: String = DataRegistry.loc(key)
	if val.is_empty() or val == key:
		return fallback
	return val


func _item_display_name(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		var nk: String = str(idef.get("name_key", item_id))
		var loc_v: String = DataRegistry.loc(nk)
		if not loc_v.is_empty() and loc_v != nk:
			return loc_v
	match item_id:
		"rainbow_pebble":
			return "Радужный камушек"
		"cheese_wedge":
			return "Сырный ломтик Сороки"
		"sweet_pea_pod":
			return "Сладкий горошек"
		"clover":
			return "Клевер"
		"river_pearl":
			return "Речная жемчужина"
		"strawberry":
			return "Клубника"
		"holiday_honey":
			return "Праздничный мёд"
		"star_golden_berry":
			return "Золотая Звёздная ягода"
	return item_id


func _item_icon_path(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		var ip: String = str(idef.get("icon", ""))
		if not ip.is_empty():
			return ip
	match item_id:
		"rainbow_pebble":
			return PATH_ICON_PEBBLE
		"cheese_wedge":
			return PATH_ICON_CHEESE
		"sweet_pea_pod":
			return PATH_ICON_PEA_POD
		"clover":
			return PATH_ICON_CLOVER
	return PATH_ICON_BERRY_FALLBACK


# === Visual & Environment Inner Classes ===

class EdgeShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var col := Color(0.05, 0.11, 0.09, 0.30)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx: float = maxf(2.0, e.z)
			var ry: float = maxf(1.5, rx * 0.36)
			var pts := PackedVector2Array()
			for i: int in range(16):
				var a: float = TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class HumanEdgeTerrainLayer extends Node2D:
	var clock: float = 0.0
	var _flower_dots: Array[Dictionary] = []
	var _leaf_dots: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Deterministic wildflower clusters & fallen twilight oak leaves
		var flower_cols: Array[Color] = [
			Color("#fff2b2"), Color("#f8a4c4"), Color("#9ee2ff"), Color("#e8c8ff"), Color("#ffd382"),
		]
		var spots: Array[Vector2] = [
			Vector2(284, 342), Vector2(318, 560), Vector2(442, 312), Vector2(496, 514),
			Vector2(548, 368), Vector2(598, 728), Vector2(746, 566), Vector2(812, 364),
			Vector2(868, 536), Vector2(936, 408), Vector2(986, 616), Vector2(1092, 376),
			Vector2(1118, 594), Vector2(412, 742), Vector2(782, 742), Vector2(534, 198),
			Vector2(842, 212), Vector2(1012, 184), Vector2(276, 654), Vector2(1136, 724),
		]
		for i: int in range(spots.size()):
			var base: Vector2 = spots[i]
			for j: int in range(5):
				var ang: float = float(i * 5 + j) * 2.13
				var rad: float = 8.0 + float((i + j * 3) % 5) * 6.5
				_flower_dots.append({
					"pos": base + Vector2(cos(ang) * rad, sin(ang) * rad * 0.72),
					"col": flower_cols[(i + j) % flower_cols.size()],
					"phase": float(i + j) * 0.7,
				})
		for k: int in range(42):
			var lx: float = 175.0 + fmod(float(k * 97 + 31), 1010.0)
			var ly: float = 96.0 + fmod(float(k * 131 + 19), 710.0)
			_leaf_dots.append({
				"pos": Vector2(lx, ly),
				"col": Color("#8b5a2e", 0.55) if (k % 2 == 0) else Color("#b67a34", 0.48),
			})

	func _draw_trail_ribbon(pts: Array[Vector2], half_w: float) -> void:
		if pts.size() < 2:
			return
		var border_col := Color(0.24, 0.31, 0.21, 0.42)
		var dirt_outer := Color(0.49, 0.38, 0.26, 0.96)
		var dirt_inner := Color(0.63, 0.51, 0.36, 0.96)
		var pebble_col := Color(0.76, 0.68, 0.54, 0.70)
		var poly := PackedVector2Array(pts)
		# Pass 1: smooth soft mossy-earth edge
		draw_polyline(poly, border_col, (half_w + 5.0) * 2.0, false)
		for p_end: Vector2 in pts:
			draw_circle(p_end, half_w + 5.0, border_col)
		# Pass 2: continuous outer warm dirt path (zero ring artifacts!)
		draw_polyline(poly, dirt_outer, half_w * 2.0, false)
		for p_end: Vector2 in pts:
			draw_circle(p_end, half_w, dirt_outer)
		# Pass 3: smooth sunlit inner footpath + tiny scattered pebbles
		var inner_pts := PackedVector2Array()
		for pt: Vector2 in pts:
			inner_pts.append(pt + Vector2(0.0, -1.5))
		draw_polyline(inner_pts, dirt_inner, half_w * 1.34, false)
		for p_in: Vector2 in inner_pts:
			draw_circle(p_in, half_w * 0.67, dirt_inner)
		for i: int in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var seg_len: float = a.distance_to(b)
			var steps: int = maxi(2, int(ceilf(seg_len / 26.0)))
			for s: int in range(1, steps):
				var p: Vector2 = a.lerp(b, float(s) / float(steps))
				var ox: float = float(((i * 19 + s * 11) % 13) - 6)
				var oy: float = float(((i * 7 + s * 13) % 9) - 4)
				draw_rect(Rect2(floorf(p.x + ox), floorf(p.y + oy), 3.0, 2.0), pebble_col)

	func _draw_human_cottage(origin: Vector2, roof_col: Color, phase_off: float) -> void:
		var x: float = floorf(origin.x)
		var y: float = floorf(origin.y)
		# Soft twilight yard glow behind cottage
		draw_circle(Vector2(x + 56.0, y + 60.0), 58.0, Color(1.0, 0.78, 0.36, 0.11))
		# Stone chimney on the roof
		draw_rect(Rect2(x + 76.0, y - 16.0, 14.0, 34.0), Color("#362b2b"))
		draw_rect(Rect2(x + 78.0, y - 14.0, 10.0, 30.0), Color("#635758"))
		draw_rect(Rect2(x + 75.0, y - 18.0, 16.0, 4.0), Color("#7d6e6d"))
		# Curling chimney smoke puffs
		for s: int in range(4):
			var sp: float = fmod(clock * 0.24 + phase_off + float(s) * 0.25, 1.0)
			var sx: float = x + 83.0 + sin(clock * 1.4 + float(s) * 1.7 + phase_off) * 7.0 + sp * 10.0
			var sy: float = y - 22.0 - sp * 38.0
			var sr: float = 4.0 + sp * 7.0
			var sa: float = sin(sp * PI) * 0.40
			draw_circle(Vector2(sx, sy), sr, Color(0.86, 0.89, 0.95, sa))
		# Warm plaster cottage walls & timber beams
		draw_rect(Rect2(x + 12.0, y + 32.0, 92.0, 56.0), Color("#2f231e"))
		draw_rect(Rect2(x + 15.0, y + 35.0, 86.0, 50.0), Color("#cbb48d"))
		draw_rect(Rect2(x + 15.0, y + 76.0, 86.0, 9.0), Color("#746358"))
		# Timber struts
		draw_rect(Rect2(x + 15.0, y + 35.0, 5.0, 50.0), Color("#593a24"))
		draw_rect(Rect2(x + 96.0, y + 35.0, 5.0, 50.0), Color("#593a24"))
		draw_rect(Rect2(x + 56.0, y + 35.0, 4.0, 50.0), Color("#593a24"))
		# Steep cozy pitched roof
		var roof_ol := PackedVector2Array([
			Vector2(x + 2.0, y + 38.0),
			Vector2(x + 58.0, y - 6.0),
			Vector2(x + 114.0, y + 38.0),
		])
		var roof_fill := PackedVector2Array([
			Vector2(x + 8.0, y + 35.0),
			Vector2(x + 58.0, y - 1.0),
			Vector2(x + 108.0, y + 35.0),
		])
		draw_colored_polygon(roof_ol, Color("#2a1918"))
		draw_colored_polygon(roof_fill, roof_col)
		# Shingle highlight rows
		for row: int in range(4):
			var ry: float = y + 8.0 + float(row) * 7.0
			var rw: float = 24.0 + float(row) * 19.0
			draw_rect(Rect2(x + 58.0 - rw * 0.5, ry, rw, 2.0), roof_col.lightened(0.18))
		# Warm glowing cottage windows with flickering hearth light
		var win_flicker: float = 0.88 + 0.12 * sin(clock * 3.1 + phase_off * 4.0)
		var win_glow := Color(1.0, 0.84, 0.42, win_flicker)
		for wx: float in [x + 27.0, x + 70.0]:
			draw_rect(Rect2(wx - 2.0, y + 46.0, 20.0, 20.0), Color("#3c2416"))
			draw_rect(Rect2(wx, y + 48.0, 16.0, 16.0), win_glow)
			draw_rect(Rect2(wx + 2.0, y + 50.0, 12.0, 6.0), Color(1.0, 0.95, 0.76, win_flicker))
			# Window mullions
			draw_rect(Rect2(wx + 7.0, y + 48.0, 2.0, 16.0), Color("#4a2d1b"))
			draw_rect(Rect2(wx, y + 55.0, 16.0, 2.0), Color("#4a2d1b"))
		# Small golden attic round window
		draw_circle(Vector2(x + 58.0, y + 20.0), 6.0, Color("#3a2315"))
		draw_circle(Vector2(x + 58.0, y + 20.0), 4.0, win_glow)

	func _draw() -> void:
		# 1. Soft twilight woodland shade border along north & south canopy lines
		draw_rect(Rect2(0.0, 0.0, MAP_W, 84.0), Color(0.08, 0.16, 0.17, 0.44))
		draw_rect(Rect2(0.0, MAP_H - 76.0, MAP_W, 76.0), Color(0.08, 0.16, 0.17, 0.44))

		# 2. East Village Hillside beyond the Wooden Fence
		draw_rect(Rect2(FENCE_X + 6.0, -40.0, MAP_W - FENCE_X + 120.0, MAP_H + 80.0), Color("#3d5846"))
		draw_rect(Rect2(FENCE_X + 40.0, -40.0, MAP_W - FENCE_X + 80.0, MAP_H + 80.0), Color("#344c44"))
		# Cozy twilight vegetable garden furrows & warm cottage roofs beyond fence
		for gy: int in range(6):
			draw_rect(Rect2(FENCE_X + 26.0, 276.0 + float(gy) * 14.0, 44.0, 6.0), Color("#594332", 0.72))
			draw_rect(Rect2(FENCE_X + 26.0, 560.0 + float(gy) * 14.0, 44.0, 6.0), Color("#594332", 0.72))
		_draw_human_cottage(Vector2(FENCE_X + 76.0, 128.0), Color("#9d4c3e"), 0.0)
		_draw_human_cottage(Vector2(FENCE_X + 84.0, 398.0), Color("#8c573c"), 1.7)
		_draw_human_cottage(Vector2(FENCE_X + 72.0, 668.0), Color("#7d4842"), 3.3)

		# 3. Winding forest dirt trails linking Barrier Portal -> Landmarks -> East Fence
		_draw_trail_ribbon([
			Vector2(118.0, 456.0),
			Vector2(280.0, 456.0),
			Vector2(476.0, 434.0),
			Vector2(680.0, 444.0),
			Vector2(920.0, 458.0),
			Vector2(1188.0, 468.0),
		], 25.0)
		# North fork up to Magpie's Oak
		_draw_trail_ribbon([
			Vector2(648.0, 440.0),
			Vector2(666.0, 344.0),
			Vector2(680.0, 272.0),
		], 20.0)
		# South fork down to Ancient Puh-puh's Sunny Mossy Clearing
		_draw_trail_ribbon([
			Vector2(662.0, 448.0),
			Vector2(664.0, 540.0),
			Vector2(664.0, 616.0),
		], 20.0)
		# North-East woodland spur to the Village Boy's Pea Trap
		_draw_trail_ribbon([
			Vector2(904.0, 452.0),
			Vector2(984.0, 356.0),
			Vector2(1056.0, 274.0),
		], 17.0)

		# 4. Warm sunlit mossy clearing beneath Древний Пух-пух
		draw_set_transform(PUHPUH_POS + Vector2(0.0, 8.0), 0.0, Vector2(1.0, 0.64))
		draw_circle(Vector2.ZERO, 96.0, Color(0.32, 0.56, 0.34, 0.34))
		draw_circle(Vector2.ZERO, 72.0, Color(0.56, 0.72, 0.38, 0.30))
		draw_circle(Vector2.ZERO, 48.0, Color(0.95, 0.84, 0.48, 0.16))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 5. Soft mossy clearing beneath Magpie's Oak Pedestal
		draw_set_transform(MAGPIE_POS + Vector2(0.0, 10.0), 0.0, Vector2(1.0, 0.60))
		draw_circle(Vector2.ZERO, 78.0, Color(0.24, 0.44, 0.36, 0.32))
		draw_circle(Vector2.ZERO, 52.0, Color(0.42, 0.62, 0.48, 0.24))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 6. Fallen twilight leaves & animated wildflower dots
		for ld: Dictionary in _leaf_dots:
			var lp: Vector2 = ld["pos"] as Vector2
			var lc: Color = ld["col"] as Color
			draw_rect(Rect2(floorf(lp.x), floorf(lp.y), 3.0, 2.0), lc)
		for fd: Dictionary in _flower_dots:
			var fp: Vector2 = fd["pos"] as Vector2
			var fc: Color = fd["col"] as Color
			var sway: float = sin(clock * 1.9 + float(fd["phase"])) * 0.8
			draw_rect(Rect2(floorf(fp.x + sway), floorf(fp.y), 2.0, 2.0), fc)
			draw_rect(Rect2(floorf(fp.x + sway), floorf(fp.y + 2.0), 1.0, 2.0), Color("#386a42"))

		# 7. Rustic Wooden Plank Fence of the Human Village along FENCE_X
		var fx: float = FENCE_X
		var plank_ol := Color("#2a1b12")
		var plank_mid := Color("#7d5637")
		var plank_lt := Color("#a5764d")
		var plank_dk := Color("#543822")
		var moss_cap := Color("#4f7e49")
		# Horizontal wooden rails
		draw_rect(Rect2(fx - 2.0, 56.0, 8.0, MAP_H - 112.0), plank_ol)
		draw_rect(Rect2(fx, 58.0, 4.0, MAP_H - 116.0), plank_dk)
		# Vertical posts spaced cleanly every 34px
		var py: float = 58.0
		while py <= MAP_H - 64.0:
			draw_rect(Rect2(fx - 6.0, py - 2.0, 16.0, 28.0), plank_ol)
			draw_rect(Rect2(fx - 4.0, py, 12.0, 24.0), plank_mid)
			draw_rect(Rect2(fx - 4.0, py, 4.0, 24.0), plank_lt)
			draw_rect(Rect2(fx - 4.0, py, 12.0, 3.0), moss_cap if int(py) % 68 == 0 else plank_lt)
			py += 34.0


class BarrierCurtainFx extends Node2D:
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 14

	func _draw() -> void:
		# Translucent emerald-cyan shimmering Magic Barrier curtain along the west boundary
		var base_col := Color(0.24, 0.88, 0.78, 0.14)
		draw_rect(Rect2(0.0, 0.0, BARRIER_X - 18.0, MAP_H), base_col)
		for i: int in range(6):
			var bx: float = 28.0 + float(i) * 14.0
			var wave: float = sin(clock * 1.45 + float(i) * 1.1) * 5.0
			var alpha: float = (0.12 + 0.07 * (0.5 + 0.5 * sin(clock * 2.1 + float(i) * 0.9)))
			var col := Color(0.32, 0.95, 0.84, alpha) if (i % 2 == 0) else Color(0.54, 0.98, 0.96, alpha * 0.85)
			var pts := PackedVector2Array([
				Vector2(bx - 5.0 + wave, 18.0),
				Vector2(bx + 5.0 + wave, 18.0),
				Vector2(bx + 7.0 - wave, MAP_H - 18.0),
				Vector2(bx - 7.0 - wave, MAP_H - 18.0),
			])
			draw_colored_polygon(pts, col)
		# Floating emerald-cyan Barrier motes & rune sparks
		for m: int in range(28):
			var mp: float = fmod(clock * (0.14 + float(m % 4) * 0.03) + float(m) * 0.19, 1.0)
			var mx: float = 26.0 + float((m * 19) % 78) + sin(clock * 2.3 + float(m)) * 6.0
			var my: float = 48.0 + float((m * 67) % 804) - mp * 32.0
			var ma: float = sin(mp * PI) * 0.78
			if ma > 0.04:
				var sc: Color = Color(0.68, 1.0, 0.92, ma) if (m % 2 == 0) else Color(0.95, 1.0, 0.86, ma * 0.85)
				draw_rect(Rect2(floorf(mx), floorf(my), 2.0, 2.0), sc)


class TwilightFireflyLayer extends Node2D:
	var clock: float = 0.0
	var _flies: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 15
		for i: int in range(36):
			_flies.append({
				"base": Vector2(
					160.0 + fmod(float(i * 173 + 53), 1020.0),
					96.0 + fmod(float(i * 109 + 41), 710.0)
				),
				"spd": 0.65 + float(i % 5) * 0.18,
				"phase": float(i) * 0.83,
				"amp": Vector2(14.0 + float(i % 4) * 6.0, 9.0 + float(i % 3) * 5.0),
				"warm": (i % 3 != 0),
			})

	func _draw() -> void:
		for f: Dictionary in _flies:
			var b: Vector2 = f["base"] as Vector2
			var spd: float = float(f["spd"])
			var ph: float = float(f["phase"])
			var amp: Vector2 = f["amp"] as Vector2
			var p: Vector2 = b + Vector2(sin(clock * spd + ph) * amp.x, cos(clock * spd * 0.78 + ph * 1.3) * amp.y)
			var glow: float = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(clock * 2.8 + ph * 2.1), 2.0)
			var col: Color = Color(1.0, 0.94, 0.52, glow) if bool(f["warm"]) else Color(0.56, 0.98, 0.88, glow)
			draw_circle(p, 4.5, Color(col.r, col.g, col.b, glow * 0.22))
			draw_rect(Rect2(floorf(p.x - 1.0), floorf(p.y - 1.0), 2.0, 2.0), col)


class MossyLogProp extends StaticBody2D:
	var log_length: float = 52.0
	var flip_dir: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

	func _ready() -> void:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(log_length - 4.0, 12.0)
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

	func _draw() -> void:
		var hw: float = log_length * 0.5
		var ol := Color("#261910")
		var bark := Color("#66442a")
		var bark_lt := Color("#885d3b")
		var moss := Color("#4c8549")
		var moss_hi := Color("#74b362")
		draw_rect(Rect2(-hw, -11.0, log_length, 15.0), ol)
		draw_rect(Rect2(-hw + 2.0, -9.0, log_length - 4.0, 11.0), bark)
		draw_rect(Rect2(-hw + 3.0, -8.0, log_length - 6.0, 3.0), bark_lt)
		# Cut wooden end cap
		var cap_x: float = (-hw + 2.0) if not flip_dir else (hw - 8.0)
		draw_rect(Rect2(cap_x, -8.0, 6.0, 9.0), Color("#cfa774"))
		draw_rect(Rect2(cap_x + 2.0, -6.0, 2.0, 5.0), Color("#9d7348"))
		# Cushiony moss patches & tiny twilight mushrooms
		draw_rect(Rect2(-hw * 0.35, -11.0, hw * 0.72, 4.0), moss)
		draw_rect(Rect2(-hw * 0.22, -11.0, hw * 0.42, 2.0), moss_hi)
		draw_rect(Rect2(hw * 0.16, -15.0, 4.0, 3.0), Color("#f2d084"))
		draw_rect(Rect2(hw * 0.16 + 1.0, -12.0, 2.0, 3.0), Color("#f5efe0"))


class FloatingWorldTag extends Node2D:
	var tag_text: String = ""
	var accent_color: Color = Color(0.84, 1.0, 0.90)
	var base_y: float = -54.0
	var _clock: float = 0.0
	var _lbl: Label

	func _ready() -> void:
		position = Vector2(0.0, base_y)
		z_index = 18
		_lbl = PopuhovoTheme.make_label(tag_text, 9, accent_color, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_lbl.add_theme_constant_override("outline_size", 3)
		_lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.10, 0.09, 0.96))
		_lbl.custom_minimum_size = Vector2(168.0, 16.0)
		_lbl.position = Vector2(-84.0, -18.0)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)

	func set_tag_text(new_text: String) -> void:
		tag_text = new_text
		if _lbl != null:
			_lbl.text = new_text

	func _process(delta: float) -> void:
		_clock += delta
		position.y = base_y + sin(_clock * 2.8) * 2.2
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 3.6)
		draw_circle(Vector2.ZERO, 4.5 + pulse * 1.4, Color(accent_color.r, accent_color.g, accent_color.b, 0.34))
		var pts := PackedVector2Array([
			Vector2(0.0, -3.5), Vector2(3.0, 0.0), Vector2(0.0, 3.5), Vector2(-3.0, 0.0),
		])
		draw_colored_polygon(pts, accent_color)


# === Interactive World Landmarks ===

class BarrierExitPortal extends Node2D:
	var owner_edge: HumanEdgeScene
	var _clock: float = 0.0
	var _returning: bool = false
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		var arch_tex: Texture2D = owner_edge._load_texture_safe(VILLAGE_DIR + "landmark_marsh_arch.png") if owner_edge != null else null
		if arch_tex == null and owner_edge != null:
			arch_tex = owner_edge._load_texture_safe(VILLAGE_DIR + "landmark_crystal_arch.png")
		if arch_tex != null:
			var spr := Sprite2D.new()
			spr.texture = arch_tex
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.position = Vector2(0.0, -34.0)
			spr.modulate = Color(0.90, 1.0, 0.96, 1.0)
			add_child(spr)

		var tag := FloatingWorldTag.new()
		tag.tag_text = "Барьер Попухово [E]"
		tag.accent_color = Color(0.60, 1.0, 0.88)
		tag.base_y = -74.0
		add_child(tag)

		var wisps := CPUParticles2D.new()
		wisps.position = Vector2(0.0, -24.0)
		wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		wisps.emission_sphere_radius = 22.0
		wisps.amount = 14
		wisps.lifetime = 2.1
		wisps.gravity = Vector2(6.0, -10.0)
		wisps.initial_velocity_min = 3.0
		wisps.initial_velocity_max = 9.0
		wisps.scale_amount_min = 1.2
		wisps.scale_amount_max = 2.2
		wisps.color = Color(0.56, 1.0, 0.88, 0.86)
		wisps.emitting = true
		add_child(wisps)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -22.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.92
		_burst.amount = 24
		_burst.lifetime = 0.85
		_burst.spread = 180.0
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 44.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		_burst.color = Color(0.68, 1.0, 0.92, 0.95)
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 34.0
		col.shape = sh
		col.position = Vector2(6.0, -8.0)
		area.add_child(col)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_edge != null and owner_edge.is_interaction_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.6)
		# Shimmering emerald-cyan portal doorway veil
		draw_set_transform(Vector2(0.0, -24.0), 0.0, Vector2(0.76, 1.15))
		draw_circle(Vector2.ZERO, 24.0 + pulse * 3.0, Color(0.32, 0.95, 0.84, 0.16 + 0.08 * pulse))
		draw_arc(Vector2.ZERO, 20.0 + pulse * 2.0, 0.0, TAU, 24, Color(0.66, 1.0, 0.92, 0.54 + 0.24 * pulse), 1.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Mossy floor rune threshold
		draw_set_transform(Vector2(0.0, 4.0), 0.0, Vector2(1.0, 0.44))
		draw_arc(Vector2.ZERO, 26.0 + pulse * 2.5, 0.0, TAU, 24, Color(0.56, 0.98, 0.86, 0.36 + 0.16 * pulse), 1.3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "Вернуться за Барьер в Попухово [E]"

	func interact(p: Node) -> void:
		if _returning:
			return
		_returning = true
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_flute_note(659.25, 0.28, 0.16)
		AudioSystem.play_pickup()
		EventBus.toast_message.emit("Мерцающий Барьер мягко пропускает тебя домой в Попухово!")
		EventBus.travel_requested.emit("village", Vector2.ZERO)


class MagpieNestLandmark extends StaticBody2D:
	var owner_edge: HumanEdgeScene
	var _bird_spr: Sprite2D
	var _bubble: SpeechBubbleOverlay
	var _sparkle_burst: CPUParticles2D
	var _clock: float = 0.0
	var _chatter_cd: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

	func _ready() -> void:
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 20.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var tex: Texture2D = owner_edge._load_texture_safe(
			PATH_MAGPIE_SPRITE,
			Callable(owner_edge, "_make_fallback_magpie_tex")
		) if owner_edge != null else null
		_bird_spr = Sprite2D.new()
		_bird_spr.texture = tex
		_bird_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sc: float = 54.0 / maxf(32.0, float(tex.get_width())) if tex != null else 0.56
		_bird_spr.scale = Vector2(sc, sc)
		_bird_spr.position = Vector2(2.0, -34.0)
		add_child(_bird_spr)

		var twinkles := CPUParticles2D.new()
		twinkles.position = Vector2(0.0, -24.0)
		twinkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		twinkles.emission_sphere_radius = 24.0
		twinkles.amount = 10
		twinkles.lifetime = 1.9
		twinkles.gravity = Vector2(0.0, -5.0)
		twinkles.initial_velocity_min = 2.0
		twinkles.initial_velocity_max = 6.0
		twinkles.scale_amount_min = 1.0
		twinkles.scale_amount_max = 1.8
		twinkles.color = Color(1.0, 0.94, 0.58, 0.90)
		twinkles.emitting = true
		add_child(twinkles)

		_sparkle_burst = CPUParticles2D.new()
		_sparkle_burst.position = Vector2(0.0, -32.0)
		_sparkle_burst.one_shot = true
		_sparkle_burst.emitting = false
		_sparkle_burst.explosiveness = 0.90
		_sparkle_burst.amount = 22
		_sparkle_burst.lifetime = 0.95
		_sparkle_burst.spread = 180.0
		_sparkle_burst.initial_velocity_min = 18.0
		_sparkle_burst.initial_velocity_max = 44.0
		_sparkle_burst.gravity = Vector2(0.0, 12.0)
		_sparkle_burst.scale_amount_min = 1.3
		_sparkle_burst.scale_amount_max = 2.5
		_sparkle_burst.color = Color(1.0, 0.90, 0.44, 0.98)
		add_child(_sparkle_burst)

		var tag := FloatingWorldTag.new()
		tag.tag_text = "Гнездо Сороки-модницы [E]"
		tag.accent_color = Color(1.0, 0.92, 0.54)
		tag.base_y = -68.0
		add_child(tag)

		_bubble = SpeechBubbleOverlay.new()
		_bubble.visible = false
		_bubble.z_index = 40
		add_child(_bubble)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 44.0
		acol.shape = ash
		acol.position = Vector2(0.0, -10.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_edge != null and owner_edge.is_interaction_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func show_chatter(text: String, duration: float = 2.8) -> void:
		if _bubble != null:
			_bubble.show_bubble(text, duration, "royal")

	func celebrate_trade(reply_text: String) -> void:
		if _sparkle_burst != null:
			_sparkle_burst.restart()
			_sparkle_burst.emitting = true
		show_chatter(reply_text, 3.4)

	func _process(delta: float) -> void:
		_clock += delta
		if _chatter_cd > 0.0:
			_chatter_cd = maxf(0.0, _chatter_cd - delta)
		if _bird_spr != null:
			# Gentle head-tilt & tail-bob animation
			var bob: float = sin(_clock * 3.1) * 1.6
			var tilt: float = sin(_clock * 1.7) * 0.065 + (0.08 if fmod(_clock, 5.2) < 0.7 else 0.0)
			_bird_spr.position.y = -34.0 + bob
			_bird_spr.rotation = tilt
		if _bubble != null and _bubble.visible:
			_bubble.update_bubble(delta, Vector2(0.0, -70.0), Vector2.ONE)
		# Periodic ambient greeting when player walks nearby
		if _chatter_cd <= 0.0 and owner_edge != null and owner_edge.player != null and not owner_edge.is_interaction_blocked():
			if global_position.distance_to(owner_edge.player.global_position) < 92.0:
				_chatter_cd = 14.0
				show_chatter("Карр-блеск! Принёс сырок или радужный камушек?", 2.6)
		queue_redraw()

	func _draw() -> void:
		# Mossy oak stump pedestal
		var ol := Color("#2a1a10")
		var bark := Color("#6b4528")
		var bark_lt := Color("#91623d")
		var ring_col := Color("#d8b582")
		var moss := Color("#4c844a")
		draw_rect(Rect2(-24.0, -18.0, 48.0, 22.0), ol)
		draw_rect(Rect2(-21.0, -15.0, 42.0, 17.0), bark)
		draw_rect(Rect2(-18.0, -15.0, 12.0, 17.0), bark_lt)
		# Stump roots gripping the clearing
		draw_rect(Rect2(-30.0, -4.0, 10.0, 6.0), ol)
		draw_rect(Rect2(20.0, -4.0, 10.0, 6.0), ol)
		draw_rect(Rect2(-28.0, -2.0, 8.0, 4.0), bark)
		draw_rect(Rect2(20.0, -2.0, 8.0, 4.0), bark)
		draw_set_transform(Vector2(0.0, -16.0), 0.0, Vector2(1.0, 0.42))
		draw_circle(Vector2.ZERO, 22.0, ring_col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Woven twig nest atop the stump
		draw_set_transform(Vector2(0.0, -20.0), 0.0, Vector2(1.0, 0.46))
		draw_circle(Vector2.ZERO, 25.0, Color("#3a2414"))
		draw_circle(Vector2.ZERO, 21.0, Color("#7d522f"))
		draw_circle(Vector2.ZERO, 15.0, Color("#a27146"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_rect(Rect2(-20.0, -8.0, 14.0, 4.0), moss)
		# Twinkling shiny trinkets scattered around the nest rim
		var trinkets: Array[Vector2] = [
			Vector2(-24.0, 4.0), Vector2(22.0, 3.0), Vector2(-13.0, -16.0),
			Vector2(15.0, -15.0), Vector2(4.0, 7.0), Vector2(-6.0, -12.0),
		]
		var tcols: Array[Color] = [
			Color("#ffe46e"), Color("#a6f2ff"), Color("#f898c8"),
			Color("#ffffff"), Color("#d2b4ff"), Color("#ffd262"),
		]
		for i: int in range(trinkets.size()):
			var tp: Vector2 = trinkets[i]
			var tc: Color = tcols[i]
			var gl: float = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(_clock * 4.4 + float(i) * 1.4), 2.0)
			draw_rect(Rect2(floorf(tp.x - 1.0), floorf(tp.y - 1.0), 3.0, 3.0), tc)
			if gl > 0.72:
				draw_rect(Rect2(floorf(tp.x), floorf(tp.y - 3.0), 1.0, 7.0), Color(1.0, 1.0, 1.0, gl))
				draw_rect(Rect2(floorf(tp.x - 3.0), floorf(tp.y), 7.0, 1.0), Color(1.0, 1.0, 1.0, gl))

	func get_prompt() -> String:
		return "[E] Поторговаться с Сорокой-модницей"

	func interact(p: Node) -> void:
		if owner_edge == null:
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_chirp("solar_popuh")
		owner_edge.open_magpie_overlay()


class AncientPuhpuhLandmark extends StaticBody2D:
	var owner_edge: HumanEdgeScene
	var _sleep_tex: Texture2D
	var _startled_tex: Texture2D
	var _body_spr: Sprite2D
	var _base_scale: float = 0.68
	var _bubble: SpeechBubbleOverlay
	var _giggle_bubble: SpeechBubbleOverlay
	var _poof_burst: CPUParticles2D
	var _stealth_burst: CPUParticles2D
	var _clock: float = 0.0
	var _is_startled: bool = false
	var _startled_timer: float = 0.0
	var _jump_progress: float = 0.0
	var _tail_swish_timer: float = 0.0
	var _trepuh_peek_timer: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

	func _ready() -> void:
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 28.0
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		add_child(col)

		if owner_edge != null:
			_sleep_tex = owner_edge._load_texture_safe(
				PATH_PUHPUH_SLEEP,
				Callable(owner_edge, "_make_fallback_puhpuh_tex").bind(false)
			)
			_startled_tex = owner_edge._load_texture_safe(
				PATH_PUHPUH_STARTLED,
				Callable(owner_edge, "_make_fallback_puhpuh_tex").bind(true)
			)
		if _sleep_tex != null:
			_base_scale = 88.0 / maxf(48.0, float(_sleep_tex.get_width()))

		_body_spr = Sprite2D.new()
		_body_spr.texture = _sleep_tex
		_body_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_body_spr.scale = Vector2(_base_scale, _base_scale)
		_body_spr.position = Vector2(0.0, -24.0)
		add_child(_body_spr)

		_poof_burst = CPUParticles2D.new()
		_poof_burst.position = Vector2(0.0, -24.0)
		_poof_burst.one_shot = true
		_poof_burst.emitting = false
		_poof_burst.explosiveness = 0.94
		_poof_burst.amount = 32
		_poof_burst.lifetime = 0.95
		_poof_burst.spread = 180.0
		_poof_burst.initial_velocity_min = 24.0
		_poof_burst.initial_velocity_max = 62.0
		_poof_burst.gravity = Vector2(0.0, 14.0)
		_poof_burst.scale_amount_min = 2.0
		_poof_burst.scale_amount_max = 4.2
		_poof_burst.color = Color(1.0, 0.94, 0.80, 0.94)
		add_child(_poof_burst)

		_stealth_burst = CPUParticles2D.new()
		_stealth_burst.position = Vector2(0.0, -14.0)
		_stealth_burst.one_shot = true
		_stealth_burst.emitting = false
		_stealth_burst.explosiveness = 0.85
		_stealth_burst.amount = 18
		_stealth_burst.lifetime = 0.90
		_stealth_burst.spread = 180.0
		_stealth_burst.initial_velocity_min = 14.0
		_stealth_burst.initial_velocity_max = 32.0
		_stealth_burst.gravity = Vector2(0.0, -8.0)
		_stealth_burst.scale_amount_min = 1.3
		_stealth_burst.scale_amount_max = 2.4
		_stealth_burst.color = Color(0.82, 0.98, 1.0, 0.95)
		add_child(_stealth_burst)

		var tag := FloatingWorldTag.new()
		tag.tag_text = "Древний Пух-пух [E]"
		tag.accent_color = Color(1.0, 0.86, 0.78)
		tag.base_y = -66.0
		add_child(tag)

		_bubble = SpeechBubbleOverlay.new()
		_bubble.visible = false
		_bubble.z_index = 42
		add_child(_bubble)

		_giggle_bubble = SpeechBubbleOverlay.new()
		_giggle_bubble.visible = false
		_giggle_bubble.z_index = 43
		add_child(_giggle_bubble)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 52.0
		acol.shape = ash
		acol.position = Vector2(0.0, -8.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_edge != null and owner_edge.is_interaction_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func play_sneak_reaction() -> void:
		if _stealth_burst != null:
			_stealth_burst.restart()
			_stealth_burst.emitting = true
		if _bubble != null:
			_bubble.show_bubble("Хррр-мурр... сырок... пуговки... хррр...", 2.8, "forest")

	func play_tail_prank_reaction() -> void:
		_tail_swish_timer = 1.8
		_trepuh_peek_timer = 2.6
		if _stealth_burst != null:
			_stealth_burst.restart()
			_stealth_burst.emitting = true
		if _bubble != null:
			_bubble.show_bubble("Фырр-мурр! Опять озорные трепухи щекочут мой хвост?!", 2.9, "trepuh")
		if _giggle_bubble != null:
			_giggle_bubble.show_bubble("Хи-хи-хи! Как хвост подпрыгнул!", 2.5, "forest")

	func play_hiss_startle_reaction() -> void:
		_is_startled = true
		_startled_timer = 2.6
		_jump_progress = 0.0
		_tail_swish_timer = 2.2
		if _body_spr != null and _startled_tex != null:
			_body_spr.texture = _startled_tex
		if _poof_burst != null:
			_poof_burst.restart()
			_poof_burst.emitting = true
		if _bubble != null:
			_bubble.show_bubble("Ш-Ш-Ш!! Ой-ёй! Ну чисто воинственный Снежик!", 2.5, "fire")

	func _process(delta: float) -> void:
		_clock += delta
		if _tail_swish_timer > 0.0:
			_tail_swish_timer = maxf(0.0, _tail_swish_timer - delta)
		if _trepuh_peek_timer > 0.0:
			_trepuh_peek_timer = maxf(0.0, _trepuh_peek_timer - delta)

		if _is_startled:
			_startled_timer -= delta
			_jump_progress = minf(1.0, _jump_progress + delta * 1.9)
			var hop_y: float = -sin(minf(_jump_progress * 1.5, 1.0) * PI) * 24.0
			var shake_x: float = sin(_clock * 46.0) * (3.5 * clampf(_startled_timer / 2.6, 0.0, 1.0))
			if _body_spr != null:
				_body_spr.position = Vector2(shake_x, -24.0 + hop_y)
				var poof_sc: float = 1.0 + sin(minf(_jump_progress * 1.4, 1.0) * PI) * 0.16
				_body_spr.scale = Vector2(_base_scale * poof_sc, _base_scale * poof_sc)
			if _startled_timer <= 0.0:
				_is_startled = false
				if _body_spr != null:
					_body_spr.texture = _sleep_tex
					_body_spr.position = Vector2(0.0, -24.0)
				if _bubble != null:
					_bubble.show_bubble("Кхм... ладно-ладно, ты храбрый... пойду дальше дремать...", 2.8, "forest")
		else:
			# Lazy rhythmic breathing scale pulse + tiny tickle wiggle
			var breath: float = sin(_clock * 1.9)
			var swish_wiggle: float = sin(_clock * 28.0) * 1.8 if _tail_swish_timer > 0.0 else 0.0
			if _body_spr != null:
				_body_spr.position = Vector2(swish_wiggle, -24.0)
				_body_spr.scale = Vector2(
					_base_scale * (1.0 + breath * 0.032),
					_base_scale * (1.0 - breath * 0.026)
				)

		if _bubble != null and _bubble.visible:
			_bubble.update_bubble(delta, Vector2(0.0, -68.0), Vector2.ONE)
		if _giggle_bubble != null and _giggle_bubble.visible:
			_giggle_bubble.update_bubble(delta, Vector2(-56.0, -26.0), Vector2.ONE)
		queue_redraw()

	func _draw() -> void:
		# 1. Scattered stray rolled rainbow buttons glinting in the clover around him
		var btns: Array[Vector2] = [Vector2(-46.0, 14.0), Vector2(44.0, 10.0), Vector2(-32.0, 22.0), Vector2(26.0, 20.0)]
		var bcols: Array[Color] = [Color("#ffd859"), Color("#ff8ec4"), Color("#7ce8ff"), Color("#c39bff")]
		for i: int in range(btns.size()):
			var bp: Vector2 = btns[i]
			var shine: float = 0.5 + 0.5 * sin(_clock * 3.8 + float(i) * 1.7)
			draw_circle(bp, 3.0, Color("#2a1912"))
			draw_circle(bp, 2.0, bcols[i])
			if shine > 0.7:
				draw_rect(Rect2(floorf(bp.x - 1.0), floorf(bp.y - 1.0), 1.0, 1.0), Color.WHITE)

		# 2. Subtle sparkle glint over canonical heart mark on his rump
		var heart_pos := Vector2(18.0, -24.0 + (sin(_clock * 1.9) * 0.6))
		var hp_a: float = 0.25 + 0.45 * (0.5 + 0.5 * sin(_clock * 2.8))
		draw_rect(Rect2(floorf(heart_pos.x), floorf(heart_pos.y), 2.0, 2.0), Color(1.0, 0.85, 0.92, hp_a))

		# 4. Rising floating Zzz notes while curled up asleep
		if not _is_startled:
			var font: Font = PopuhovoTheme.get_bold_font()
			if font != null:
				var glyphs: Array[String] = ["z", "z", "Z"]
				for i: int in range(3):
					var p: float = fmod(_clock * 0.36 + float(i) * 0.33, 1.0)
					var gx: float = -12.0 + float(i) * 4.0 + sin(_clock * 2.0 + float(i) * 1.5) * 3.5 + p * 8.0
					var gy: float = -34.0 - p * 26.0
					var a: float = sin(p * PI)
					var zcol: Color = Color(0.86, 0.95, 1.0, a * 0.92) if i < 2 else Color(1.0, 0.90, 0.56, a * 0.92)
					draw_set_transform(Vector2(gx, gy), 0.0, Vector2(0.55, 0.55))
					draw_string(font, Vector2.ZERO, glyphs[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if i < 2 else 16, zcol)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 5. Tiny giggling peeking trepuhi silhouettes during tail prank!
		if _trepuh_peek_timer > 0.0:
			var pop_a: float = clampf(_trepuh_peek_timer * 1.2, 0.0, 1.0)
			for k: int in range(2):
				var bounce_y: float = -absf(sin(_clock * 11.0 + float(k) * 1.8)) * 5.0
				var px: float = -58.0 + float(k) * 14.0
				var py: float = -6.0 + bounce_y
				draw_circle(Vector2(px, py), 6.0, Color(0.28, 0.22, 0.20, pop_a))
				draw_circle(Vector2(px, py), 4.6, Color(0.55, 0.44, 0.36, pop_a))
				draw_rect(Rect2(floorf(px - 2.0), floorf(py - 1.0), 1.0, 1.0), Color(1.0, 0.96, 0.82, pop_a))
				draw_rect(Rect2(floorf(px + 1.0), floorf(py - 1.0), 1.0, 1.0), Color(1.0, 0.96, 0.82, pop_a))

	func get_prompt() -> String:
		return "[E] Подойти к Древнему Пух-пуху"

	func interact(p: Node) -> void:
		if owner_edge == null:
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("peek", 0.50, global_position)
		owner_edge.open_puhpuh_popup()


class PeaTrapLandmark extends StaticBody2D:
	var owner_edge: HumanEdgeScene
	var is_disarmed: bool = false
	var _armed_tex: Texture2D
	var _disarmed_tex: Texture2D
	var _spr: Sprite2D
	var _base_scale: float = 0.62
	var _tag: FloatingWorldTag
	var _pea_glints: CPUParticles2D
	var _victory_burst: CPUParticles2D
	var _bubble: SpeechBubbleOverlay
	var _clock: float = 0.0
	var _disarm_animating: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

	func _ready() -> void:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(36.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		if owner_edge != null:
			_armed_tex = owner_edge._load_texture_safe(
				PATH_PEA_TRAP_ARMED,
				Callable(owner_edge, "_make_fallback_pea_trap_tex").bind(false)
			)
			_disarmed_tex = owner_edge._load_texture_safe(
				PATH_PEA_TRAP_DISARMED,
				Callable(owner_edge, "_make_fallback_pea_trap_tex").bind(true)
			)
		if _armed_tex != null:
			_base_scale = 50.0 / maxf(32.0, float(_armed_tex.get_width()))

		is_disarmed = bool(FluffSystem.human_edge_state.get("trap_disarmed", false))

		_spr = Sprite2D.new()
		_spr.texture = _disarmed_tex if is_disarmed else _armed_tex
		_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_spr.scale = Vector2(_base_scale, _base_scale)
		_spr.position = Vector2(0.0, -22.0)
		add_child(_spr)

		_pea_glints = CPUParticles2D.new()
		_pea_glints.position = Vector2(-2.0, -8.0)
		_pea_glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_pea_glints.emission_sphere_radius = 16.0
		_pea_glints.amount = 10
		_pea_glints.lifetime = 1.8
		_pea_glints.gravity = Vector2(0.0, -7.0)
		_pea_glints.initial_velocity_min = 2.0
		_pea_glints.initial_velocity_max = 6.0
		_pea_glints.scale_amount_min = 1.2
		_pea_glints.scale_amount_max = 2.0
		_pea_glints.color = Color(0.56, 1.0, 0.62, 0.92)
		_pea_glints.emitting = not is_disarmed
		add_child(_pea_glints)

		_victory_burst = CPUParticles2D.new()
		_victory_burst.position = Vector2(0.0, -20.0)
		_victory_burst.one_shot = true
		_victory_burst.emitting = false
		_victory_burst.explosiveness = 0.92
		_victory_burst.amount = 26
		_victory_burst.lifetime = 1.0
		_victory_burst.spread = 180.0
		_victory_burst.initial_velocity_min = 20.0
		_victory_burst.initial_velocity_max = 52.0
		_victory_burst.gravity = Vector2(0.0, 24.0)
		_victory_burst.scale_amount_min = 1.5
		_victory_burst.scale_amount_max = 2.8
		_victory_burst.color = Color(1.0, 0.86, 0.36, 0.98)
		add_child(_victory_burst)

		_tag = FloatingWorldTag.new()
		_tag.tag_text = "Обезвреженная ловушка [E]" if is_disarmed else "Ловушка с горошком [E]"
		_tag.accent_color = Color(1.0, 0.90, 0.56) if is_disarmed else Color(0.64, 1.0, 0.66)
		_tag.base_y = -58.0
		add_child(_tag)

		_bubble = SpeechBubbleOverlay.new()
		_bubble.visible = false
		_bubble.z_index = 42
		add_child(_bubble)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 40.0
		acol.shape = ash
		acol.position = Vector2(0.0, -8.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_edge != null and owner_edge.is_interaction_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func sync_from_state() -> void:
		is_disarmed = bool(FluffSystem.human_edge_state.get("trap_disarmed", false))
		if _spr != null:
			_spr.texture = _disarmed_tex if is_disarmed else _armed_tex
		if _pea_glints != null:
			_pea_glints.emitting = not is_disarmed
		if _tag != null:
			_tag.set_tag_text("Обезвреженная ловушка [E]" if is_disarmed else "Ловушка с горошком [E]")

	func _process(delta: float) -> void:
		_clock += delta
		if _bubble != null and _bubble.visible:
			_bubble.update_bubble(delta, Vector2(0.0, -56.0), Vector2.ONE)
		queue_redraw()

	func _draw() -> void:
		if not is_disarmed:
			# Glowing green sweet peas shimmering beneath the propped crate
			var pulse: float = 0.5 + 0.5 * sin(_clock * 3.9)
			draw_set_transform(Vector2(-2.0, -2.0), 0.0, Vector2(1.0, 0.48))
			draw_circle(Vector2.ZERO, 17.0 + pulse * 3.0, Color(0.42, 0.98, 0.54, 0.22 + 0.14 * pulse))
			draw_arc(Vector2.ZERO, 15.0 + pulse * 2.0, 0.0, TAU, 20, Color(0.68, 1.0, 0.70, 0.56 + 0.24 * pulse), 1.3)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			# Subtle fluttering celebratory victory ribbon tails atop the shut crate
			var flutter: float = sin(_clock * 4.2) * 2.5
			draw_line(Vector2(2.0, -34.0), Vector2(12.0, -39.0 + flutter), Color("#eb4d60"), 2.2)
			draw_line(Vector2(-2.0, -34.0), Vector2(-12.0, -38.0 - flutter), Color("#f8d254"), 2.2)

	func get_prompt() -> String:
		if is_disarmed:
			return "[E] Осмотреть обезвреженную ловушку с бантиком"
		return "[E] Ловко обезвредить ловушку со сладким горошком"

	func interact(p: Node) -> void:
		if _disarm_animating or owner_edge == null:
			return
		if is_disarmed:
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("greet", 0.55, global_position)
			if _bubble != null:
				_bubble.show_bubble("Смешной парнишка! Попушок ведь просто исчезнет в облачке пуха, если его держать против воли!", 3.5, "royal")
			EventBus.toast_message.emit("Ловушка украшена победной лентой — деревенский парень и не знал, что попушка не удержать в ящике!")
			return

		_disarm_animating = true
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("pick", 0.85, global_position)
		AudioSystem.play_boing()

		if _spr != null:
			var tw := create_tween()
			tw.tween_property(_spr, "position:y", -34.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(_spr, "rotation", 0.18, 0.14)
			tw.tween_property(_spr, "position:y", -20.0, 0.16).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(_spr, "rotation", 0.0, 0.16)
			await tw.finished
			if not is_instance_valid(self):
				return

		is_disarmed = true
		_disarm_animating = false
		if _spr != null:
			_spr.texture = _disarmed_tex
			_spr.position = Vector2(0.0, -22.0)
			_spr.rotation = 0.0
		if _pea_glints != null:
			_pea_glints.emitting = false
		if _victory_burst != null:
			_victory_burst.restart()
			_victory_burst.emitting = true
		if _tag != null:
			_tag.set_tag_text("Обезвреженная ловушка [E]")

		var res: Dictionary = FluffSystem.record_human_edge_action("disarm_trap")
		var already_done: bool = bool(res.get("already_done", false))
		if not already_done:
			FluffSystem.add_item("sweet_pea_pod", 2, true)
			FluffSystem.check_achievements()
		AudioSystem.play_celebrate_chord()
		AudioSystem.play_pickup()
		if owner_edge != null and owner_edge._ysort != null:
			ForageNode.spawn_floating_pickup(owner_edge._ysort, global_position + Vector2(0.0, -34.0), "★ +2 Сладкий горошек и +3 пуг.!", true)
		if _bubble != null:
			_bubble.show_bubble("Хлоп — и победный бантик! Глупый парнишка не знал, что попушка не удержать против воли!", 4.2, "royal")
		EventBus.toast_message.emit("✓ Ловушка обезврежена! +2 Сладкий горошек, +2 сыр, +3 пуговки — попушка не удержать в неволе!")
		if owner_edge != null:
			owner_edge._update_edge_hud()


class FenceGiftLanternLandmark extends StaticBody2D:
	var owner_edge: HumanEdgeScene
	var _clock: float = 0.0
	var _heart_burst: CPUParticles2D
	var _bubble: SpeechBubbleOverlay

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

	func _ready() -> void:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(28.0, 22.0)
		col.shape = sh
		col.position = Vector2(4.0, -4.0)
		add_child(col)

		var lantern_tex: Texture2D = owner_edge._load_texture_safe(VILLAGE_DIR + "lantern_post.png") if owner_edge != null else null
		if lantern_tex != null:
			var lspr := Sprite2D.new()
			lspr.texture = lantern_tex
			lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			lspr.position = Vector2(10.0, -30.0)
			add_child(lspr)

		_heart_burst = CPUParticles2D.new()
		_heart_burst.position = Vector2(-2.0, -22.0)
		_heart_burst.one_shot = true
		_heart_burst.emitting = false
		_heart_burst.explosiveness = 0.88
		_heart_burst.amount = 20
		_heart_burst.lifetime = 0.95
		_heart_burst.spread = 160.0
		_heart_burst.initial_velocity_min = 14.0
		_heart_burst.initial_velocity_max = 36.0
		_heart_burst.gravity = Vector2(0.0, -10.0)
		_heart_burst.scale_amount_min = 1.4
		_heart_burst.scale_amount_max = 2.4
		_heart_burst.color = Color(1.0, 0.86, 0.44, 0.95)
		add_child(_heart_burst)

		var tag := FloatingWorldTag.new()
		tag.tag_text = "Ночной обмен дарами [E]"
		tag.accent_color = Color(1.0, 0.88, 0.56)
		tag.base_y = -66.0
		add_child(tag)

		_bubble = SpeechBubbleOverlay.new()
		_bubble.visible = false
		_bubble.z_index = 42
		add_child(_bubble)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 40.0
		acol.shape = ash
		acol.position = Vector2(-6.0, -8.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_edge != null and owner_edge.is_interaction_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func play_gift_fx(line: String) -> void:
		if _heart_burst != null:
			_heart_burst.restart()
			_heart_burst.emitting = true
		if _bubble != null:
			_bubble.show_bubble(line, 3.2, "forest")

	func _process(delta: float) -> void:
		_clock += delta
		if _bubble != null and _bubble.visible:
			_bubble.update_bubble(delta, Vector2(-12.0, -64.0), Vector2.ONE)
		queue_redraw()

	func _draw() -> void:
		var glow: float = 0.72 + 0.28 * sin(_clock * 3.1)
		# Warm lantern halo
		draw_circle(Vector2(10.0, -40.0), 22.0 + glow * 4.0, Color(1.0, 0.82, 0.42, 0.16 * glow))
		# Wooden shelf mounted on the east village fence
		draw_rect(Rect2(-16.0, -14.0, 28.0, 6.0), Color("#301d12"))
		draw_rect(Rect2(-14.0, -13.0, 24.0, 4.0), Color("#8c5e38"))
		# Cozy woven wooden gift basket with golden cheese & ribbon cloth
		draw_rect(Rect2(-12.0, -25.0, 20.0, 12.0), Color("#341f12"))
		draw_rect(Rect2(-10.0, -23.0, 16.0, 9.0), Color("#c2894a"))
		draw_rect(Rect2(-10.0, -20.0, 16.0, 2.0), Color("#925f2d"))
		draw_rect(Rect2(-10.0, -17.0, 16.0, 2.0), Color("#925f2d"))
		# Checkered cloth + warm cheese wedge peeking out of basket
		draw_rect(Rect2(-8.0, -26.0, 12.0, 4.0), Color("#f6e7c4"))
		draw_rect(Rect2(-5.0, -28.0, 7.0, 4.0), Color("#ffd54f"))
		# Subtle inviting sparkle when exchange is ready
		if owner_edge == null or owner_edge._fence_gift_cd <= 0.0:
			var sy: float = -34.0 + sin(_clock * 3.8) * 2.5
			draw_rect(Rect2(-2.0, floorf(sy - 2.0), 1.0, 5.0), Color(1.0, 0.96, 0.72, glow))
			draw_rect(Rect2(-4.0, floorf(sy), 5.0, 1.0), Color(1.0, 0.96, 0.72, glow))

	func get_prompt() -> String:
		return "[E] Заглянуть в корзинку обмена у забора людей"

	func interact(p: Node) -> void:
		if owner_edge == null:
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.50, global_position)
		owner_edge.open_fence_popup()


class EdgeForagePickup extends Node2D:
	var owner_edge: HumanEdgeScene
	var item_id: String = "rainbow_pebble"
	var glow_color: Color = Color(0.96, 0.88, 1.0)
	var collected: bool = false
	var _spr: Sprite2D
	var _burst: CPUParticles2D
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		var tex: Texture2D = owner_edge._load_texture_safe(
			owner_edge._item_icon_path(item_id),
			Callable(owner_edge, "_make_fallback_icon_tex").bind(glow_color)
		) if owner_edge != null else null
		_spr = Sprite2D.new()
		_spr.texture = tex
		_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sc: float = 18.0 / maxf(16.0, float(tex.get_width())) if tex != null else 0.55
		_spr.scale = Vector2(sc, sc)
		_spr.position = Vector2(0.0, -10.0)
		add_child(_spr)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -10.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.92
		_burst.amount = 14
		_burst.lifetime = 0.75
		_burst.spread = 180.0
		_burst.initial_velocity_min = 12.0
		_burst.initial_velocity_max = 30.0
		_burst.scale_amount_min = 1.2
		_burst.scale_amount_max = 2.0
		_burst.color = glow_color
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 22.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if collected or (owner_edge != null and owner_edge.is_interaction_blocked()):
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_edge.player if owner_edge != null else null)

	func mark_collected() -> void:
		if collected:
			return
		collected = true
		if _spr != null:
			_spr.visible = false
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		for ch: Node in get_children():
			if ch is Area2D:
				(ch as Area2D).set_deferred("monitoring", false)
				(ch as Area2D).set_deferred("monitorable", false)
				(ch as Area2D).input_pickable = false
		queue_redraw()

	func _process(delta: float) -> void:
		if collected:
			return
		_clock += delta
		if _spr != null:
			_spr.position.y = -10.0 + sin(_clock * 3.2 + position.x * 0.04) * 2.2
		queue_redraw()

	func _draw() -> void:
		if collected:
			return
		var pulse: float = 0.5 + 0.5 * sin(_clock * 3.8 + position.y * 0.03)
		draw_set_transform(Vector2(0.0, 2.0), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 9.5, Color(0.06, 0.14, 0.10, 0.30))
		draw_arc(Vector2.ZERO, 10.5 + pulse * 2.2, 0.0, TAU, 18, Color(glow_color.r, glow_color.g, glow_color.b, 0.42 + 0.28 * pulse), 1.3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		if collected:
			return ""
		var dname: String = owner_edge._item_display_name(item_id) if owner_edge != null else item_id
		return "[E] Подобрать: %s" % dname

	func interact(p: Node) -> void:
		if collected or owner_edge == null:
			return
		owner_edge.collect_edge_pickup(self, p)


# === Scene Lifecycle ===

func _ready() -> void:
	AudioSystem.set_zone("human_edge")

	_build_ground_and_backdrop()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.name = "YSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_landmarks_and_scenery()
	_finalize_shadows()
	_spawn_player_and_companion()
	_build_foreground_fx()
	_build_edge_hud()
	_build_local_overlays()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.item_collected.connect(_on_inventory_changed)
	EventBus.rainbow_buttons_changed.connect(_on_buttons_changed)
	EventBus.human_edge_changed.connect(_on_human_edge_changed)
	EventBus.companion_changed.connect(_on_companion_changed)
	EventBus.game_loaded.connect(_on_game_loaded)

	_update_edge_hud()
	_update_lighting_shader()
	EventBus.toast_message.emit(_loc_or("ZONE_HUMAN_EDGE", "Окраина за Барьером · Лесная опушка у Деревни людей"))


func _exit_tree() -> void:
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.item_collected.is_connected(_on_inventory_changed):
		EventBus.item_collected.disconnect(_on_inventory_changed)
	if EventBus.rainbow_buttons_changed.is_connected(_on_buttons_changed):
		EventBus.rainbow_buttons_changed.disconnect(_on_buttons_changed)
	if EventBus.human_edge_changed.is_connected(_on_human_edge_changed):
		EventBus.human_edge_changed.disconnect(_on_human_edge_changed)
	if EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.disconnect(_on_companion_changed)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if _local_overlay_open:
		_local_overlay_open = false
		_sync_overlay_modal_lock()
	EventBus.interact_prompt_changed.emit("")


func is_interaction_blocked() -> bool:
	return _external_ui_locked or _local_overlay_open


func _on_ui_modal_changed(is_blocking: bool) -> void:
	if _local_overlay_open:
		# Keep external lock false while our own overlay is driving the lock
		_external_ui_locked = false
	else:
		_external_ui_locked = is_blocking
	_update_edge_hud()


func _sync_overlay_modal_lock() -> void:
	if _local_overlay_open:
		EventBus.ui_modal_changed.emit(true)
	else:
		var ui_layer: Node = get_tree().root.get_node_or_null("Main/UILayer")
		if ui_layer != null:
			PopuhovoTheme.sync_modal_lock(ui_layer)
		else:
			EventBus.ui_modal_changed.emit(false)
	_update_edge_hud()


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _on_inventory_changed(_item_id: String, _amount: int) -> void:
	if _magpie_root != null and _magpie_root.visible:
		_refresh_magpie_trades()
	if _fence_root != null and _fence_root.visible:
		_refresh_fence_popup()
	_update_edge_hud()


func _on_buttons_changed(_amount: int) -> void:
	if _magpie_root != null and _magpie_root.visible:
		_refresh_magpie_trades()
	_update_edge_hud()


func _on_human_edge_changed() -> void:
	if _trap_landmark != null:
		_trap_landmark.sync_from_state()
	if _magpie_root != null and _magpie_root.visible:
		_refresh_magpie_trades()
	if _puhpuh_root != null and _puhpuh_root.visible:
		_refresh_puhpuh_popup()
	_update_edge_hud()


func _on_companion_changed(_species_id: String) -> void:
	_sync_local_companion()


func _on_game_loaded() -> void:
	if _trap_landmark != null:
		_trap_landmark.sync_from_state()
	_sync_local_companion()
	_update_edge_hud()
	_update_lighting_shader()


# === Environment Construction ===

func _build_ground_and_backdrop() -> void:
	var deep_bg := ColorRect.new()
	deep_bg.name = "TwilightForestBackdrop"
	deep_bg.color = Color("#182c26")
	deep_bg.position = Vector2(-280.0, -220.0)
	deep_bg.size = Vector2(MAP_W + 560.0, MAP_H + 440.0)
	deep_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deep_bg.z_index = -32
	add_child(deep_bg)

	var meadow_tex: Texture2D = _load_texture_safe(GLADE_DIR + "glade_meadow_tiles.png")
	if meadow_tex != null:
		var ts := TileSet.new()
		ts.tile_size = Vector2i(16, 16)
		var atlas := TileSetAtlasSource.new()
		atlas.texture = meadow_tex
		atlas.texture_region_size = Vector2i(16, 16)
		for ty: int in range(6):
			for tx: int in range(6):
				atlas.create_tile(Vector2i(tx, ty))
		ts.add_source(atlas, 0)

		var meadow := TileMapLayer.new()
		meadow.name = "TwilightMeadowLayer"
		meadow.tile_set = ts
		meadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		meadow.modulate = Color(0.83, 0.91, 0.87, 1.0)
		meadow.z_index = -30
		for y: int in range(-8, 64):
			for x: int in range(-10, 98):
				meadow.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 6), posmod(y, 6)))
		add_child(meadow)

	_terrain_layer = HumanEdgeTerrainLayer.new()
	_terrain_layer.name = "HumanEdgeTerrainLayer"
	_terrain_layer.z_index = -24
	add_child(_terrain_layer)


func _build_bounds() -> void:
	# Layer 9 blocks both walking (mask 1) and flying (mask 8) at world borders & human village fence
	var outer := StaticBody2D.new()
	outer.name = "HumanEdgeWorldBounds"
	outer.collision_layer = 9
	outer.collision_mask = 0
	var rects: Array[Rect2] = [
		Rect2(-32.0, -32.0, MAP_W + 64.0, 96.0),        # North forest edge (y >= 64)
		Rect2(-32.0, MAP_H - 64.0, MAP_W + 64.0, 96.0), # South forest edge (y <= 836)
		Rect2(-32.0, 0.0, 128.0, MAP_H),                # West Magic Barrier curtain (x >= 96)
		Rect2(FENCE_X - 10.0, -32.0, MAP_W - FENCE_X + 64.0, MAP_H + 64.0), # East Wooden Fence (x <= 1208)
	]
	for r: Rect2 in rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		outer.add_child(col)
	add_child(outer)


func _spawn_static_prop(
	tex_path: String,
	pos: Vector2,
	col_radius: float = 0.0,
	shadow_r: float = 12.0,
	anchor_y: float = 0.88,
	scale_val: float = 1.0,
	tint: Color = Color.WHITE
) -> Sprite2D:
	var tex: Texture2D = _load_texture_safe(tex_path)
	if tex == null:
		return null
	var host: Node2D
	if col_radius > 0.0:
		var sb := StaticBody2D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = col_radius
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		sb.add_child(col)
		host = sb
	else:
		host = Node2D.new()
	host.position = pos

	var spr := Sprite2D.new()
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.scale = Vector2(scale_val, scale_val)
	spr.modulate = tint
	spr.position = Vector2(0.0, float(tex.get_height()) * scale_val * (0.5 - anchor_y))
	host.add_child(spr)
	_ysort.add_child(host)

	if shadow_r > 0.0:
		_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, shadow_r))
	return spr


func _spawn_landmarks_and_scenery() -> void:
	# 1. West Shimmering Barrier Mossy Arch Return Portal
	_exit_portal = BarrierExitPortal.new()
	_exit_portal.name = "BarrierExitPortal"
	_exit_portal.owner_edge = self
	_exit_portal.position = EXIT_PORTAL_POS
	_ysort.add_child(_exit_portal)
	_shadow_entries.append(Vector3(EXIT_PORTAL_POS.x, EXIT_PORTAL_POS.y + 2.0, 28.0))
	_add_static_light(EXIT_PORTAL_POS + Vector2(6.0, -24.0), 124.0, 1.0, Vector4(0.42, 0.98, 0.86, 1.0), true)
	# Barrier curtain glow anchors along west edge
	_add_static_light(Vector2(104.0, 224.0), 96.0, 0.82, Vector4(0.36, 0.94, 0.84, 1.0), true)
	_add_static_light(Vector2(104.0, 692.0), 96.0, 0.82, Vector4(0.36, 0.94, 0.84, 1.0), true)

	# 2. Landmark A — Гнездо Сороки-модницы (North-Center)
	_magpie_landmark = MagpieNestLandmark.new()
	_magpie_landmark.name = "MagpieNestLandmark"
	_magpie_landmark.owner_edge = self
	_magpie_landmark.position = MAGPIE_POS
	_ysort.add_child(_magpie_landmark)
	_shadow_entries.append(Vector3(MAGPIE_POS.x, MAGPIE_POS.y + 2.0, 28.0))
	_add_static_light(MAGPIE_POS + Vector2(0.0, -26.0), 110.0, 0.92, Vector4(1.0, 0.92, 0.62, 1.0), true)
	# Grand twilight oak framing Magpie's nest from just behind
	_spawn_static_prop(GLADE_DIR + "tree_blossom_elder.png", MAGPIE_POS + Vector2(-46.0, -22.0), 10.0, 26.0, 0.90, 0.72, Color(0.84, 0.92, 0.90))
	_spawn_static_prop(GLADE_DIR + "tree_maple_amber.png", MAGPIE_POS + Vector2(54.0, -20.0), 10.0, 24.0, 0.90, 0.68, Color(0.90, 0.92, 0.88))

	# 3. Landmark B — Древний Пух-пух (Center-South sunny mossy clearing)
	_puhpuh_landmark = AncientPuhpuhLandmark.new()
	_puhpuh_landmark.name = "AncientPuhpuhLandmark"
	_puhpuh_landmark.owner_edge = self
	_puhpuh_landmark.position = PUHPUH_POS
	_ysort.add_child(_puhpuh_landmark)
	_shadow_entries.append(Vector3(PUHPUH_POS.x, PUHPUH_POS.y + 4.0, 38.0))
	_add_static_light(PUHPUH_POS + Vector2(0.0, -14.0), 116.0, 0.88, Vector4(1.0, 0.86, 0.56, 1.0), true)

	# 4. Landmark C — Ловушка деревенского парня со сладким горошком (North-East near fence)
	_trap_landmark = PeaTrapLandmark.new()
	_trap_landmark.name = "PeaTrapLandmark"
	_trap_landmark.owner_edge = self
	_trap_landmark.position = TRAP_POS
	_ysort.add_child(_trap_landmark)
	_shadow_entries.append(Vector3(TRAP_POS.x, TRAP_POS.y + 2.0, 22.0))
	_add_static_light(TRAP_POS + Vector2(0.0, -10.0), 86.0, 0.86, Vector4(0.56, 1.0, 0.64, 1.0), true)

	# 5. Landmark D — Забор Деревни людей — Ночной обмен дарами (East fence lantern)
	_fence_landmark = FenceGiftLanternLandmark.new()
	_fence_landmark.name = "FenceGiftLanternLandmark"
	_fence_landmark.owner_edge = self
	_fence_landmark.position = FENCE_GIFT_POS
	_ysort.add_child(_fence_landmark)
	_shadow_entries.append(Vector3(FENCE_GIFT_POS.x, FENCE_GIFT_POS.y + 2.0, 16.0))
	_add_static_light(FENCE_GIFT_POS + Vector2(6.0, -34.0), 118.0, 1.0, Vector4(1.0, 0.82, 0.44, 1.0), true)

	# 6. Warm Glowing Lantern Posts along the East Human Village Fence & Trail Junction
	for lpos: Vector2 in [
		Vector2(1196.0, 212.0),
		Vector2(1196.0, 718.0),
		Vector2(548.0, 412.0),
		Vector2(198.0, 408.0),
	]:
		_spawn_static_prop(VILLAGE_DIR + "lantern_post.png", lpos, 6.0, 9.0, 0.90)
		_add_static_light(lpos + Vector2(0.0, -28.0), 92.0, 0.94, Vector4(1.0, 0.82, 0.44, 1.0), true)

	# Warm cottage hearth glow lights spilling over the east wooden fence
	_add_static_light(Vector2(FENCE_X + 116.0, 184.0), 130.0, 0.92, Vector4(1.0, 0.78, 0.36, 1.0), true)
	_add_static_light(Vector2(FENCE_X + 124.0, 456.0), 140.0, 0.96, Vector4(1.0, 0.80, 0.38, 1.0), true)
	_add_static_light(Vector2(FENCE_X + 112.0, 724.0), 130.0, 0.92, Vector4(1.0, 0.78, 0.36, 1.0), true)

	# 7. Five Forageable Shiny Pebbles / Cheese Crumbs / Clover / Sweet Pea Pickups
	_spawn_edge_pickup("EdgePickup_PebbleNW", "rainbow_pebble", Vector2(374.0, 294.0), Color(0.92, 0.82, 1.0))
	_spawn_edge_pickup("EdgePickup_PebbleSW", "rainbow_pebble", Vector2(362.0, 684.0), Color(0.76, 0.96, 1.0))
	_spawn_edge_pickup("EdgePickup_CheeseSE", "cheese_wedge", Vector2(1044.0, 682.0), Color(1.0, 0.88, 0.44))
	_spawn_edge_pickup("EdgePickup_CloverMid", "clover", Vector2(476.0, 506.0), Color(0.64, 0.98, 0.68))
	_spawn_edge_pickup("EdgePickup_PeaNE", "sweet_pea_pod", Vector2(898.0, 314.0), Color(0.60, 1.0, 0.62))

	# 8. Mossy Fallen Logs across the Twilight Clearing
	for log_spec: Dictionary in [
		{"pos": Vector2(356.0, 260.0), "len": 56.0, "flip": false},
		{"pos": Vector2(436.0, 696.0), "len": 52.0, "flip": true},
		{"pos": Vector2(932.0, 616.0), "len": 58.0, "flip": false},
		{"pos": Vector2(834.0, 256.0), "len": 48.0, "flip": true},
	]:
		var mlog := MossyLogProp.new()
		mlog.position = log_spec["pos"] as Vector2
		mlog.log_length = float(log_spec["len"])
		mlog.flip_dir = bool(log_spec["flip"])
		_ysort.add_child(mlog)
		_shadow_entries.append(Vector3(mlog.position.x, mlog.position.y + 3.0, float(log_spec["len"]) * 0.45))

	# 9. Cozy Soft Moss Bed & Natural Woodland Berry / Herb Nodes
	var moss_bed := SoftMossBed.new()
	moss_bed.position = Vector2(310.0, 520.0)
	_ysort.add_child(moss_bed)

	for bspec: Array in [
		[Vector2(292.0, 246.0), "strawberry"],
		[Vector2(288.0, 618.0), "blueberry"],
		[Vector2(1002.0, 742.0), "lingonberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = str(bspec[1])
		bush.position = bspec[0] as Vector2
		_ysort.add_child(bush)
		_shadow_entries.append(Vector3(bush.position.x, bush.position.y + 1.0, 13.0))

	for fspec: Array in [
		[Vector2(506.0, 612.0), "clover"],
		[Vector2(836.0, 562.0), "mint"],
		[Vector2(986.0, 392.0), "clover"],
	]:
		var fnode := ForageNode.new()
		fnode.item_id = str(fspec[1])
		fnode.position = fspec[0] as Vector2
		_ysort.add_child(fnode)
		_shadow_entries.append(Vector3(fnode.position.x, fnode.position.y + 1.0, 11.0))

	# 10. Trail Signpost, Mossy Boulders, Stepping Stones, Ferns & Wildflowers
	_spawn_static_prop(VILLAGE_DIR + "street_signpost.png", Vector2(246.0, 412.0), 6.0, 8.0, 0.88)
	for bpos: Vector2 in [
		Vector2(218.0, 314.0), Vector2(546.0, 294.0), Vector2(822.0, 698.0), Vector2(1112.0, 344.0),
	]:
		_spawn_static_prop(GLADE_DIR + "mossy_boulder.png", bpos, 10.0, 12.0, 0.85, 1.0, Color(0.88, 0.95, 0.92))
	for rpos: Vector2 in [
		Vector2(382.0, 418.0), Vector2(778.0, 424.0), Vector2(1018.0, 520.0), Vector2(562.0, 742.0),
	]:
		_spawn_static_prop(GLADE_DIR + "mossy_rock_small.png", rpos, 7.0, 8.0, 0.85, 1.0, Color(0.88, 0.95, 0.92))

	var stone_tex: Texture2D = _load_texture_safe(GLADE_DIR + "stepping_stones.png")
	if stone_tex != null:
		for spos: Vector2 in [
			Vector2(332.0, 452.0), Vector2(584.0, 440.0), Vector2(666.0, 354.0),
			Vector2(664.0, 540.0), Vector2(842.0, 454.0), Vector2(1088.0, 466.0),
		]:
			var st := Sprite2D.new()
			st.texture = stone_tex
			st.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			st.scale = Vector2(0.88, 0.88)
			st.position = spos
			st.z_index = -15
			add_child(st)

	for fpos: Vector2 in [
		Vector2(236.0, 536.0), Vector2(448.0, 232.0), Vector2(568.0, 542.0),
		Vector2(764.0, 628.0), Vector2(902.0, 232.0), Vector2(1134.0, 578.0), Vector2(1124.0, 738.0),
	]:
		_spawn_static_prop(GLADE_DIR + "fern.png", fpos, 0.0, 7.0, 0.85, 1.0, Color(0.86, 0.94, 0.90))

	for wpos: Vector2 in [
		Vector2(304.0, 396.0), Vector2(492.0, 366.0), Vector2(598.0, 672.0),
		Vector2(752.0, 526.0), Vector2(968.0, 488.0), Vector2(1098.0, 422.0),
	]:
		_spawn_static_prop(GLADE_DIR + "wildflowers.png", wpos, 0.0, 0.0, 0.85)

	# 11. Lush Twilight Oak Canopies Framing the Clearing Borders (clear of trails & landmarks)
	var tree_tint := Color(0.84, 0.91, 0.90, 1.0)
	var tree_specs: Array[Array] = [
		# North canopy wall
		["tree_pine_ancient.png", Vector2(174.0, 124.0), 0.68],
		["tree_blossom_elder.png", Vector2(294.0, 108.0), 0.66],
		["tree_willow_mossy.png", Vector2(422.0, 118.0), 0.68],
		["tree_birch_tall.png", Vector2(544.0, 112.0), 0.66],
		["tree_pine_ancient.png", Vector2(822.0, 112.0), 0.66],
		["tree_maple_amber.png", Vector2(948.0, 120.0), 0.68],
		["tree_rowan_berries.png", Vector2(1118.0, 118.0), 0.66],
		# West barrier grove
		["tree_willow_mossy.png", Vector2(166.0, 268.0), 0.62],
		["tree_gnarled_leaning.png", Vector2(178.0, 620.0), 0.64],
		["tree_pine_ancient.png", Vector2(182.0, 796.0), 0.66],
		# South twilight woodland border
		["tree_blossom_elder.png", Vector2(314.0, 816.0), 0.68],
		["tree_maple_amber.png", Vector2(464.0, 824.0), 0.66],
		["tree_willow_mossy.png", Vector2(612.0, 830.0), 0.66],
		["tree_birch_tall.png", Vector2(768.0, 828.0), 0.66],
		["tree_pine_ancient.png", Vector2(912.0, 818.0), 0.68],
		["tree_rowan_berries.png", Vector2(1078.0, 816.0), 0.66],
		# Scenic mid-clearing accent oaks (spaced widely for clean navigation)
		["tree_gnarled_leaning.png", Vector2(416.0, 356.0), 0.62],
		["tree_birch_tall.png", Vector2(868.0, 368.0), 0.60],
		["tree_maple_amber.png", Vector2(942.0, 706.0), 0.62],
	]
	for tspec: Array in tree_specs:
		var sc: float = float(tspec[2])
		_spawn_static_prop(GLADE_DIR + str(tspec[0]), tspec[1] as Vector2, 9.0 * sc, 28.0 * sc, 0.90, sc, tree_tint)


func _spawn_edge_pickup(node_name: String, item_id: String, pos: Vector2, col: Color) -> EdgeForagePickup:
	var pk := EdgeForagePickup.new()
	pk.name = node_name
	pk.owner_edge = self
	pk.item_id = item_id
	pk.glow_color = col
	pk.position = pos
	_ysort.add_child(pk)
	_pickups.append(pk)
	return pk


func _finalize_shadows() -> void:
	var sh := EdgeShadowLayer.new()
	sh.name = "EdgeShadowLayer"
	sh.z_index = -18
	sh.entries = _shadow_entries
	add_child(sh)


func _spawn_player_and_companion() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = false
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)
	if player.visual != null:
		player.visual.set_facing(1.0)

	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MAP_W)
	_cam.limit_bottom = int(MAP_H)
	player.add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)

	_sync_local_companion()


func _sync_local_companion() -> void:
	if _ysort == null:
		return
	for ch: Node in _ysort.get_children():
		if ch is NpcPopushok and ch.name.begins_with("Companion_"):
			ch.queue_free()
	var cid: String = FluffSystem.active_companion_id
	if cid.is_empty():
		return
	var comp := NpcPopushok.new()
	comp.name = "Companion_%s" % cid
	comp.species_id = cid
	comp.dialogue_id = "gnezdyuh_sandbox_greet"
	comp.is_washed = true
	comp.is_following_player = true
	comp.position = (player.position + Vector2(-24.0, 12.0)) if player != null else (PLAYER_SPAWN_POS + Vector2(-24.0, 12.0))
	_ysort.add_child(comp)


func _build_foreground_fx() -> void:
	_barrier_fx = BarrierCurtainFx.new()
	_barrier_fx.name = "BarrierCurtainFx"
	add_child(_barrier_fx)

	_firefly_layer = TwilightFireflyLayer.new()
	_firefly_layer.name = "TwilightFireflyLayer"
	add_child(_firefly_layer)

	var motes := CPUParticles2D.new()
	motes.name = "TwilightPollenMotes"
	motes.z_index = 15
	motes.position = Vector2(MAP_W * 0.45, MAP_H * 0.5)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(520.0, 360.0)
	motes.amount = 26
	motes.lifetime = 4.2
	motes.gravity = Vector2(2.0, -3.5)
	motes.initial_velocity_min = 1.5
	motes.initial_velocity_max = 4.5
	motes.spread = 180.0
	motes.scale_amount_min = 1.1
	motes.scale_amount_max = 2.0
	motes.color = Color(0.84, 0.98, 0.78, 0.58)
	motes.emitting = true
	add_child(motes)


# === Zone HUD Pill (Layer 6) ===

func _build_edge_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "HumanEdgeHudLayer"
	_hud_layer.layer = 6
	add_child(_hud_layer)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "HumanEdgeHudPill"
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hud_panel.position = Vector2(16.0, 212.0)
	_hud_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 7))
	_hud_layer.add_child(_hud_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	_hud_panel.add_child(vbox)

	var title_lbl := PopuhovoTheme.make_label(
		"Окраина за Барьером · Лесная опушка",
		12,
		Color(0.76, 0.98, 0.88, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.14, 0.10, 0.94))
	title_lbl.add_theme_constant_override("outline_size", 1)
	vbox.add_child(title_lbl)

	_hud_status_label = PopuhovoTheme.make_label(
		"",
		12,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_hud_status_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_status_label.add_theme_color_override("font_outline_color", Color(0.05, 0.14, 0.10, 0.92))
	_hud_status_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_hud_status_label)


func _compute_banner_y() -> float:
	var target_y: float = 212.0
	var hud_node: Node = get_tree().root.get_node_or_null("Main/UILayer/Hud")
	if hud_node != null:
		var q_var: Variant = hud_node.get("_quest_panel")
		if q_var is Control:
			var q_ctrl := q_var as Control
			if q_ctrl.visible:
				var q_h: float = maxf(q_ctrl.size.y, q_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, q_ctrl.position.y + q_h + 6.0)
		var b_var: Variant = hud_node.get("_sandbox_buff_pill")
		if b_var is Control:
			var b_ctrl := b_var as Control
			if b_ctrl.visible:
				var b_h: float = maxf(b_ctrl.size.y, b_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, b_ctrl.position.y + b_h + 6.0)
	return roundf(target_y)


func _update_edge_hud() -> void:
	if _hud_panel == null:
		return
	var trades_raw: Variant = FluffSystem.human_edge_state.get("magpie_trades_done", [])
	var trades_done: int = (trades_raw as Array).size() if typeof(trades_raw) == TYPE_ARRAY else 0
	var total_trades: int = maxi(5, DataRegistry.get_magpie_trades().size())
	var trap_ok: bool = bool(FluffSystem.human_edge_state.get("trap_disarmed", false))
	var gifts: int = int(FluffSystem.human_edge_state.get("fence_gifts", 0))
	if _hud_status_label != null:
		var trap_mark: String = "✓" if trap_ok else "·"
		_hud_status_label.text = "Сорока: %d/%d  ·  Ловушка: %s  ·  Дары забора: %d" % [trades_done, total_trades, trap_mark, gifts]
	var dialogue_busy: bool = player != null and player.dialogue_open
	if is_interaction_blocked() or dialogue_busy:
		_hud_panel.visible = false
		return
	_hud_panel.visible = true
	_hud_panel.position = Vector2(16.0, _compute_banner_y())
	_hud_panel.reset_size()


# === Built-in 16-Bit Local Overlays (CanvasLayer Layer 12) ===

func _build_local_overlays() -> void:
	_modal_layer = CanvasLayer.new()
	_modal_layer.name = "HumanEdgeOverlaysLayer"
	_modal_layer.layer = 12
	add_child(_modal_layer)

	_build_magpie_barter_overlay()
	_build_puhpuh_choice_popup()
	_build_fence_gift_popup()


func _make_chip_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 7
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_trade_card_style(done_one_time: bool, affordable: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if done_one_time:
		sb.bg_color = Color(0.995, 0.965, 0.855, 0.98)
		sb.border_color = Color("#cfa03c")
	elif affordable:
		sb.bg_color = Color(0.975, 0.955, 0.895, 1.0)
		sb.border_color = Color("#769e5d")
	else:
		sb.bg_color = Color(0.960, 0.935, 0.880, 0.95)
		sb.border_color = Color("#cab38e")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb


func _build_magpie_barter_overlay() -> void:
	_magpie_root = Control.new()
	_magpie_root.name = "MagpieBarterOverlay"
	_magpie_root.visible = false
	_magpie_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(_magpie_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.06, 0.08, 0.62)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				close_all_local_overlays()
	)
	_magpie_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_magpie_root.add_child(center)

	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.custom_minimum_size = Vector2(724.0, 548.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	panel.add_child(root_vbox)

	# Header Row: Portrait + Title/Dialogue/Balance + Close Button
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var portrait_frame := PanelContainer.new()
	portrait_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_frame.custom_minimum_size = Vector2(88.0, 88.0)
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr.add_child(portrait_frame)

	var portrait_rect := TextureRect.new()
	portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.custom_minimum_size = Vector2(72.0, 72.0)
	portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_rect.texture = _load_texture_safe(
		PATH_MAGPIE_PORTRAIT,
		Callable(self, "_make_fallback_magpie_portrait")
	)
	portrait_frame.add_child(portrait_rect)

	var hdr_col := VBoxContainer.new()
	hdr_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_col.add_theme_constant_override("separation", 4)
	hdr.add_child(hdr_col)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	hdr_col.add_child(title_row)

	var title_lbl := PopuhovoTheme.make_label(
		"Сорока-модница · Блестящий бартер",
		19,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(106.0, 38.0), 16)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.pressed.connect(close_all_local_overlays)
	title_row.add_child(close_btn)

	_magpie_quote_lbl = PopuhovoTheme.make_label(
		MAGPIE_GREETINGS[0],
		13,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_magpie_quote_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_magpie_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_col.add_child(_magpie_quote_lbl)

	var status_row := HFlowContainer.new()
	status_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_theme_constant_override("h_separation", 8)
	status_row.add_theme_constant_override("v_separation", 4)
	hdr_col.add_child(status_row)

	var btn_pill := PanelContainer.new()
	btn_pill.add_theme_stylebox_override("panel", _make_chip_style(Color(0.97, 0.92, 1.0, 0.98), Color("#9f6cc8")))
	status_row.add_child(btn_pill)

	var btn_hb := HBoxContainer.new()
	btn_hb.add_theme_constant_override("separation", 5)
	btn_pill.add_child(btn_hb)

	var btn_ico := TextureRect.new()
	btn_ico.texture = _load_texture_safe(PATH_ICON_BUTTON, Callable(self, "_make_fallback_icon_tex").bind(Color("#f0b8ff")))
	btn_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_ico.custom_minimum_size = Vector2(18.0, 18.0)
	btn_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	btn_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	btn_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_hb.add_child(btn_ico)

	_magpie_buttons_lbl = PopuhovoTheme.make_label("Радужные пуговки: 0", 12, Color("#5b2c6f"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_magpie_buttons_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn_hb.add_child(_magpie_buttons_lbl)

	var trades_pill := PanelContainer.new()
	trades_pill.add_theme_stylebox_override("panel", _make_chip_style(Color(0.99, 0.95, 0.84, 0.96), Color("#c29338")))
	status_row.add_child(trades_pill)

	_magpie_trades_lbl = PopuhovoTheme.make_label("Обменов открыто: 0/5", 12, Color("#5a3b14"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_magpie_trades_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	trades_pill.add_child(_magpie_trades_lbl)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.color = Color(0.75, 0.62, 0.44, 0.58)
	root_vbox.add_child(divider)

	_magpie_scroll = ScrollContainer.new()
	_magpie_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_magpie_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_magpie_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(_magpie_scroll)

	_magpie_list_vbox = VBoxContainer.new()
	_magpie_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_magpie_list_vbox.add_theme_constant_override("separation", 9)
	PopuhovoTheme.add_scroll_child(_magpie_scroll, _magpie_list_vbox, 10)


func _trade_reward_icon_path(trade: Dictionary) -> String:
	var rew_wardrobe: String = str(trade.get("reward_wardrobe", ""))
	if rew_wardrobe == "magpie_beads":
		return PATH_ICON_BEADS
	if rew_wardrobe == "magpie_brooch":
		return PATH_ICON_BROOCH
	var rew_item: String = str(trade.get("reward_item", ""))
	if not rew_item.is_empty():
		return _item_icon_path(rew_item)
	return PATH_ICON_BUTTON


func _can_afford_magpie_trade(trade: Dictionary) -> bool:
	var cost_raw: Variant = trade.get("cost", {})
	var cost_dict: Dictionary = cost_raw as Dictionary if typeof(cost_raw) == TYPE_DICTIONARY else {}
	var alt_item: String = str(trade.get("alt_cost_item", ""))
	for ck_v: Variant in cost_dict.keys():
		var item_key: String = str(ck_v)
		var qty: int = maxi(1, int(cost_dict[ck_v]))
		if FluffSystem.has_item(item_key, qty):
			continue
		if not alt_item.is_empty() and cost_dict.size() == 1 and FluffSystem.has_item(alt_item, qty):
			continue
		return false
	return true


func _refresh_magpie_trades() -> void:
	if _magpie_list_vbox == null:
		return
	var done_raw: Variant = FluffSystem.human_edge_state.get("magpie_trades_done", [])
	var done_arr: Array = done_raw as Array if typeof(done_raw) == TYPE_ARRAY else []
	var trades: Array[Dictionary] = DataRegistry.get_magpie_trades()

	if _magpie_buttons_lbl != null:
		_magpie_buttons_lbl.text = "Радужные пуговки: %d" % FluffSystem.rainbow_buttons
	if _magpie_trades_lbl != null:
		_magpie_trades_lbl.text = "Сделок выполнено: %d/%d" % [done_arr.size(), maxi(5, trades.size())]

	for ch: Node in _magpie_list_vbox.get_children():
		ch.queue_free()

	for trade: Dictionary in trades:
		var tid: String = str(trade.get("id", ""))
		var title: String = str(trade.get("title", tid))
		var desc: String = str(trade.get("desc", ""))
		var one_time: bool = bool(trade.get("one_time", false))
		var is_done: bool = done_arr.has(tid)
		var done_locked: bool = one_time and is_done
		var affordable: bool = (not done_locked) and _can_afford_magpie_trade(trade)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_trade_card_style(done_locked, affordable))
		_magpie_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		# Pixel Reward Icon Slot
		var ico_slot := PanelContainer.new()
		ico_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_slot.custom_minimum_size = Vector2(56.0, 56.0)
		ico_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(done_locked or affordable))
		row.add_child(ico_slot)

		var ico_rect := TextureRect.new()
		ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico_rect.custom_minimum_size = Vector2(40.0, 40.0)
		ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_rect.texture = _load_texture_safe(
			_trade_reward_icon_path(trade),
			Callable(self, "_make_fallback_icon_tex").bind(Color("#ffe278"))
		)
		ico_slot.add_child(ico_rect)

		# Middle Info Column
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 4)
		row.add_child(info)

		var title_line := PopuhovoTheme.make_label(title, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		title_line.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		title_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(title_line)

		var desc_line := PopuhovoTheme.make_label(desc, 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
		desc_line.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		desc_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(desc_line)

		var chips_row := HFlowContainer.new()
		chips_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chips_row.add_theme_constant_override("h_separation", 6)
		chips_row.add_theme_constant_override("v_separation", 4)
		info.add_child(chips_row)

		# Live Cost Chips
		var cost_raw: Variant = trade.get("cost", {})
		var cost_dict: Dictionary = cost_raw as Dictionary if typeof(cost_raw) == TYPE_DICTIONARY else {}
		var alt_item: String = str(trade.get("alt_cost_item", ""))
		for ck_v: Variant in cost_dict.keys():
			var item_key: String = str(ck_v)
			var need_qty: int = maxi(1, int(cost_dict[ck_v]))
			var have_qty: int = FluffSystem.get_item_count(item_key)
			var ok_main: bool = have_qty >= need_qty
			var ok_alt: bool = (not alt_item.is_empty()) and cost_dict.size() == 1 and FluffSystem.has_item(alt_item, need_qty)
			var satisfied: bool = ok_main or ok_alt

			var cost_text: String = "%s: %d/%d" % [_item_display_name(item_key), have_qty, need_qty]
			if not alt_item.is_empty() and cost_dict.size() == 1:
				var alt_have: int = FluffSystem.get_item_count(alt_item)
				cost_text = "%s (%d/%d) или %s (%d/%d)" % [
					_item_display_name(item_key), have_qty, need_qty,
					_item_display_name(alt_item), alt_have, need_qty,
				]

			var chip := PanelContainer.new()
			chip.add_theme_stylebox_override("panel", _make_chip_style(
				Color(0.89, 0.96, 0.89, 0.96) if satisfied else Color(0.98, 0.91, 0.89, 0.96),
				Color("#6ba676") if satisfied else Color("#cc8b82")
			))
			chips_row.add_child(chip)

			var ch_hb := HBoxContainer.new()
			ch_hb.add_theme_constant_override("separation", 4)
			chip.add_child(ch_hb)

			var ch_ico := TextureRect.new()
			ch_ico.texture = _load_texture_safe(_item_icon_path(item_key))
			ch_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ch_ico.custom_minimum_size = Vector2(15.0, 15.0)
			ch_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ch_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ch_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ch_hb.add_child(ch_ico)

			var ch_lbl := PopuhovoTheme.make_label(
				cost_text,
				11,
				Color("#1f542a") if satisfied else Color("#7d2e24"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			ch_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			ch_hb.add_child(ch_lbl)

		# Reward Summary Chip
		var reward_parts: Array[String] = []
		var rew_wardrobe: String = str(trade.get("reward_wardrobe", ""))
		if not rew_wardrobe.is_empty():
			reward_parts.append("★ Наряд")
		var rew_item: String = str(trade.get("reward_item", ""))
		var rew_qty: int = int(trade.get("reward_item_qty", 0))
		if not rew_item.is_empty() and rew_qty > 0:
			reward_parts.append("+%d %s" % [rew_qty, _item_display_name(rew_item)])
		var rew_btns: int = int(trade.get("reward_buttons", 0))
		if rew_btns > 0:
			reward_parts.append("+%d пуг." % rew_btns)
		var rew_crown: int = int(trade.get("reward_crown", 0))
		if rew_crown > 0:
			reward_parts.append("+%d%% Короны" % rew_crown)

		if not reward_parts.is_empty():
			var rew_chip := PanelContainer.new()
			rew_chip.add_theme_stylebox_override("panel", _make_chip_style(Color(0.99, 0.95, 0.82, 0.98), Color("#c8932c")))
			chips_row.add_child(rew_chip)
			var rew_lbl := PopuhovoTheme.make_label(
				"✦ " + " · ".join(reward_parts),
				11,
				Color("#6a420d"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			rew_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			rew_chip.add_child(rew_lbl)

		# Right Action Column
		var right_col := VBoxContainer.new()
		right_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		right_col.alignment = BoxContainer.ALIGNMENT_CENTER
		right_col.add_theme_constant_override("separation", 4)
		row.add_child(right_col)

		if done_locked:
			var badge := PanelContainer.new()
			badge.add_theme_stylebox_override("panel", _make_chip_style(Color(1.0, 0.94, 0.72, 1.0), Color("#cc8e22")))
			right_col.add_child(badge)
			var badge_lbl := PopuhovoTheme.make_label("✓ Получено", 13, Color("#6a4208"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			badge.add_child(badge_lbl)
		else:
			var trade_btn := PopuhovoTheme.make_button("Обменять", "", 14, Vector2(124.0, 42.0), 16)
			trade_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			trade_btn.disabled = not affordable
			var captured_id: String = tid
			trade_btn.pressed.connect(func() -> void: _execute_magpie_trade(captured_id))
			right_col.add_child(trade_btn)
			if is_done:
				var rep_lbl := PopuhovoTheme.make_label("✓ Можно снова", 10, Color("#5f7448"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
				rep_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				right_col.add_child(rep_lbl)

	PopuhovoTheme.set_scroll_children_pass(_magpie_list_vbox)


func _execute_magpie_trade(trade_id: String) -> void:
	var res: Dictionary = FluffSystem.do_magpie_trade(trade_id)
	var ok: bool = bool(res.get("ok", false))
	if ok:
		var reply: String = str(res.get("reply", "Карр-блеск! Отличная сделка, пушистик!"))
		if _magpie_quote_lbl != null:
			_magpie_quote_lbl.text = "«%s»" % reply
		AudioSystem.play_celebrate_chord()
		AudioSystem.play_pickup()
		if _magpie_landmark != null:
			_magpie_landmark.celebrate_trade(reply)
	else:
		var msg: String = str(res.get("msg", "Не хватает предметов для обмена!"))
		if _magpie_quote_lbl != null:
			_magpie_quote_lbl.text = "«%s»" % msg
	_refresh_magpie_trades()
	_update_edge_hud()


func _build_puhpuh_choice_popup() -> void:
	_puhpuh_root = Control.new()
	_puhpuh_root.name = "AncientPuhpuhPopup"
	_puhpuh_root.visible = false
	_puhpuh_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(_puhpuh_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.06, 0.08, 0.54)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				close_all_local_overlays()
	)
	_puhpuh_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_puhpuh_root.add_child(center)

	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.custom_minimum_size = Vector2(548.0, 0.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(28, 22))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vbox.add_child(hdr)

	var ico_frame := PanelContainer.new()
	ico_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico_frame.custom_minimum_size = Vector2(68.0, 56.0)
	ico_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr.add_child(ico_frame)

	var ico_rect := TextureRect.new()
	ico_rect.texture = _load_texture_safe(PATH_PUHPUH_SLEEP, Callable(self, "_make_fallback_puhpuh_tex").bind(false))
	ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_rect.custom_minimum_size = Vector2(54.0, 42.0)
	ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_frame.add_child(ico_rect)

	var hcol := VBoxContainer.new()
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcol.add_theme_constant_override("separation", 3)
	hdr.add_child(hcol)

	var ttl := PopuhovoTheme.make_label("Древний Пух-пух на мшистой полянке", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	ttl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(ttl)

	_puhpuh_status_lbl = PopuhovoTheme.make_label(
		"Огромный полосатый Пух-пух с маленьким розовым сердечком сладко похрапывает, свернувшись калачиком...",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_puhpuh_status_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_puhpuh_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hcol.add_child(_puhpuh_status_lbl)

	_puhpuh_btn_sneak = PopuhovoTheme.make_button("✦ Прокрасться за закатившимися пуговками", "", 14, Vector2(460.0, 46.0), 18)
	_puhpuh_btn_sneak.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_puhpuh_btn_sneak.pressed.connect(func() -> void: _handle_puhpuh_choice("puhpuh_sneak"))
	vbox.add_child(_puhpuh_btn_sneak)

	_puhpuh_btn_tail = PopuhovoTheme.make_button("★ Пощекотать длинный хвост (как трепухи!)", "", 14, Vector2(460.0, 46.0), 18)
	_puhpuh_btn_tail.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_puhpuh_btn_tail.pressed.connect(func() -> void: _handle_puhpuh_choice("puhpuh_tail_prank"))
	vbox.add_child(_puhpuh_btn_tail)

	_puhpuh_btn_hiss = PopuhovoTheme.make_button("✦ Пошипеть как воинственный Снежик! (Ш-ш-ш!)", "", 14, Vector2(460.0, 46.0), 18)
	_puhpuh_btn_hiss.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_puhpuh_btn_hiss.pressed.connect(func() -> void: _handle_puhpuh_choice("puhpuh_hiss"))
	vbox.add_child(_puhpuh_btn_hiss)

	var cancel_row := HBoxContainer.new()
	cancel_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(cancel_row)

	var cancel_btn := PopuhovoTheme.make_button("Отойти тихонько [Esc]", "", 13, Vector2(176.0, 38.0), 16)
	cancel_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	cancel_btn.pressed.connect(close_all_local_overlays)
	cancel_row.add_child(cancel_btn)


func _refresh_puhpuh_popup() -> void:
	if _puhpuh_status_lbl == null:
		return
	var sneaks: int = int(FluffSystem.human_edge_state.get("puhpuh_sneaks", 0))
	var hissed: bool = bool(FluffSystem.human_edge_state.get("puhpuh_hissed", false))
	var suffix: String = "Разведок: %d · Снежик-шипение: %s" % [sneaks, "✓" if hissed else "ещё не пробовал"]
	_puhpuh_status_lbl.text = "Огромный полосатый Пух-пух с розовым сердечком мирно похрапывает рядом с россыпью пуговок.\n%s" % suffix


func _handle_puhpuh_choice(action_id: String) -> void:
	close_all_local_overlays()
	if _puhpuh_landmark == null:
		return
	match action_id:
		"puhpuh_sneak":
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("pick", 0.70, _puhpuh_landmark.global_position)
			FluffSystem.record_human_edge_action("puhpuh_sneak")
			var extra_btns: int = 2
			if _sneak_bonus_uses < 3:
				_sneak_bonus_uses += 1
				FluffSystem.add_rainbow_buttons(extra_btns)
				ForageNode.spawn_floating_pickup(_ysort, _puhpuh_landmark.global_position + Vector2(0.0, -34.0), "✦ +3 Радужных пуговки!", true)
				EventBus.toast_message.emit("✦ Тихо подобрал закатившиеся пуговки (+3 Радужных пуговки) — Пух-пух даже не проснулся!")
			else:
				ForageNode.spawn_floating_pickup(_ysort, _puhpuh_landmark.global_position + Vector2(0.0, -34.0), "✦ +1 Радужная пуговка!", false)
			AudioSystem.play_purr()
			AudioSystem.play_pickup()
			_puhpuh_landmark.play_sneak_reaction()
		"puhpuh_tail_prank":
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("greet", 0.75, _puhpuh_landmark.global_position)
			FluffSystem.record_human_edge_action("puhpuh_tail_prank")
			AudioSystem.play_boing()
			AudioSystem.play_chirp("wild_trepuh")
			ForageNode.spawn_floating_pickup(_ysort, _puhpuh_landmark.global_position + Vector2(24.0, -30.0), "★ Хвостик щёлк! +2 пуг.", true)
			_puhpuh_landmark.play_tail_prank_reaction()
		"puhpuh_hiss":
			if player != null:
				if player.visual != null:
					player.visual.trigger_puff("Ш-ш-ш! Как Снежик!")
				if player.has_method("play_interaction_emote"):
					player.play_interaction_emote("sing", 0.80, _puhpuh_landmark.global_position)
			FluffSystem.record_human_edge_action("puhpuh_hiss")
			AudioSystem.play_chirp("trepuh_state")
			AudioSystem.play_boing()
			_puhpuh_landmark.play_hiss_startle_reaction()
			_spawn_puhpuh_startle_drop()
	_update_edge_hud()


func _spawn_puhpuh_startle_drop() -> void:
	if _puhpuh_landmark == null or _ysort == null:
		return
	# Cap active dynamic drops to keep clearing tidy
	if _dynamic_drop_counter >= 4:
		return
	_dynamic_drop_counter += 1
	var drop_id: String = "cheese_wedge" if (_dynamic_drop_counter % 2 == 1) else "rainbow_pebble"
	var drop_col: Color = Color(1.0, 0.88, 0.44) if drop_id == "cheese_wedge" else Color(0.86, 0.90, 1.0)
	var offset := Vector2(-62.0 if (_dynamic_drop_counter % 2 == 1) else 66.0, 26.0 + float(_dynamic_drop_counter % 2) * 10.0)
	var start_pos: Vector2 = _puhpuh_landmark.position + Vector2(0.0, -24.0)
	var end_pos: Vector2 = _puhpuh_landmark.position + offset
	var pk: EdgeForagePickup = _spawn_edge_pickup("PuhpuhDrop_%d" % _dynamic_drop_counter, drop_id, start_pos, drop_col)
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		if is_instance_valid(pk):
			var arc_y: float = -sin(t * PI) * 28.0
			pk.position = start_pos.lerp(end_pos, t) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ForageNode.spawn_floating_pickup(_ysort, end_pos + Vector2(0.0, -18.0), "★ Выронил %s!" % _item_display_name(drop_id), true)


func _build_fence_gift_popup() -> void:
	_fence_root = Control.new()
	_fence_root.name = "FenceGiftPopup"
	_fence_root.visible = false
	_fence_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_layer.add_child(_fence_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.06, 0.08, 0.52)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				close_all_local_overlays()
	)
	_fence_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fence_root.add_child(center)

	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.custom_minimum_size = Vector2(520.0, 0.0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(28, 22))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vbox.add_child(hdr)

	var ico_slot := PanelContainer.new()
	ico_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico_slot.custom_minimum_size = Vector2(56.0, 56.0)
	ico_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr.add_child(ico_slot)

	var ico_rect := TextureRect.new()
	ico_rect.texture = _load_texture_safe(PATH_ICON_CHEESE, Callable(self, "_make_fallback_icon_tex").bind(Color("#ffd954")))
	ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_rect.custom_minimum_size = Vector2(38.0, 38.0)
	ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_slot.add_child(ico_rect)

	var hcol := VBoxContainer.new()
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcol.add_theme_constant_override("separation", 3)
	hdr.add_child(hcol)

	var ttl := PopuhovoTheme.make_label("Забор Деревни людей · Ночной обмен дарами", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	ttl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(ttl)

	_fence_subtitle_lbl = PopuhovoTheme.make_label(
		"За деревянным забором светится тёплое окошко избы. Добрые жители оставили в корзинке сырный ломтик и пуговки для лесных друзей!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_fence_subtitle_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fence_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hcol.add_child(_fence_subtitle_lbl)

	_fence_berry_btn = PopuhovoTheme.make_button("♥ Оставить ягодку и принять гостинец (+1 бонус пуг.)", "", 14, Vector2(440.0, 44.0), 16)
	_fence_berry_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fence_berry_btn.pressed.connect(func() -> void: _do_fence_gift(true))
	vbox.add_child(_fence_berry_btn)

	_fence_free_btn = PopuhovoTheme.make_button("✦ Оставить тёплую пушинку и забрать дар людей", "", 14, Vector2(440.0, 44.0), 16)
	_fence_free_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fence_free_btn.pressed.connect(func() -> void: _do_fence_gift(false))
	vbox.add_child(_fence_free_btn)

	var cancel_row := HBoxContainer.new()
	cancel_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(cancel_row)

	var close_btn := PopuhovoTheme.make_button("Закрыть [Esc]", "", 13, Vector2(138.0, 38.0), 16)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.pressed.connect(close_all_local_overlays)
	cancel_row.add_child(close_btn)


func _find_first_berry_in_inventory() -> String:
	for bid: String in BERRY_OFFERING_IDS:
		if FluffSystem.has_item(bid, 1):
			return bid
	return ""


func _refresh_fence_popup() -> void:
	var gifts: int = int(FluffSystem.human_edge_state.get("fence_gifts", 0))
	var berry_id: String = _find_first_berry_in_inventory()
	if _fence_subtitle_lbl != null:
		if _fence_gift_cd > 0.0:
			_fence_subtitle_lbl.text = "В окошке избы мелькнула добрая улыбка — жители скоро снова наполнят корзинку (осталось %d с). Обменов: %d" % [ceili(_fence_gift_cd), gifts]
		else:
			_fence_subtitle_lbl.text = "За деревянным забором тепло светятся окна деревенских изб. Можно положить в корзинку ягодку или пушинку в ответ на добрый дар! (Обменов: %d)" % gifts
	if _fence_berry_btn != null:
		if berry_id.is_empty():
			_fence_berry_btn.text = "♥ Оставить ягодку (в корзинке нет ягод)"
			_fence_berry_btn.disabled = true
		else:
			_fence_berry_btn.text = "♥ Оставить 1× %s и принять дар (+3 пуг., сыр)" % _item_display_name(berry_id)
			_fence_berry_btn.disabled = _fence_gift_cd > 0.0
	if _fence_free_btn != null:
		_fence_free_btn.disabled = _fence_gift_cd > 0.0


func _do_fence_gift(with_berry: bool) -> void:
	if _fence_gift_cd > 0.0:
		close_all_local_overlays()
		return
	var used_berry: String = ""
	if with_berry:
		used_berry = _find_first_berry_in_inventory()
		if not used_berry.is_empty():
			FluffSystem.remove_item(used_berry, 1)
	close_all_local_overlays()

	FluffSystem.record_human_edge_action("fence_gift")
	_fence_gift_cd = 16.0
	if not used_berry.is_empty():
		FluffSystem.add_rainbow_buttons(1)
		ForageNode.spawn_floating_pickup(_ysort, FENCE_GIFT_POS + Vector2(-8.0, -34.0), "♥ +1 Сыр и +3 пуговки!", true)
		if _fence_landmark != null:
			_fence_landmark.play_gift_fx("Тёплое «спасибо!» донеслось из избы за %s!" % _item_display_name(used_berry))
	else:
		ForageNode.spawn_floating_pickup(_ysort, FENCE_GIFT_POS + Vector2(-8.0, -34.0), "♥ +1 Сыр и +2 пуговки!", true)
		if _fence_landmark != null:
			_fence_landmark.play_gift_fx("В корзинке у фонаря ждал свежий ломтик сыра от добрых соседей!")
	AudioSystem.play_celebrate_chord()
	AudioSystem.play_pickup()
	_update_edge_hud()


# === Overlay Open / Close ===

func open_magpie_overlay() -> void:
	if _magpie_root == null:
		return
	_close_overlay_nodes_only()
	_magpie_root.visible = true
	_local_overlay_open = true
	if _magpie_quote_lbl != null:
		_magpie_quote_lbl.text = MAGPIE_GREETINGS[_greeting_idx % MAGPIE_GREETINGS.size()]
		_greeting_idx += 1
	_refresh_magpie_trades()
	AudioSystem.play_page_turn()
	_sync_overlay_modal_lock()


func open_puhpuh_popup() -> void:
	if _puhpuh_root == null:
		return
	_close_overlay_nodes_only()
	_puhpuh_root.visible = true
	_local_overlay_open = true
	_refresh_puhpuh_popup()
	AudioSystem.play_ui_click()
	_sync_overlay_modal_lock()


func open_fence_popup() -> void:
	if _fence_root == null:
		return
	_close_overlay_nodes_only()
	_fence_root.visible = true
	_local_overlay_open = true
	_refresh_fence_popup()
	AudioSystem.play_ui_click()
	_sync_overlay_modal_lock()


func _close_overlay_nodes_only() -> void:
	if _magpie_root != null:
		_magpie_root.visible = false
	if _puhpuh_root != null:
		_puhpuh_root.visible = false
	if _fence_root != null:
		_fence_root.visible = false


func close_all_local_overlays() -> void:
	if not _local_overlay_open:
		return
	_close_overlay_nodes_only()
	_local_overlay_open = false
	_sync_overlay_modal_lock()


# === Forageable Pickup Collection ===

func collect_edge_pickup(pickup: EdgeForagePickup, p: Node) -> void:
	if pickup == null or pickup.collected:
		return
	pickup.mark_collected()
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("pick", 0.72, pickup.global_position)
	FluffSystem.add_item(pickup.item_id, 1, true)
	AudioSystem.play_pickup()
	var iname: String = _item_display_name(pickup.item_id)
	ForageNode.spawn_floating_pickup(_ysort, pickup.global_position + Vector2(0.0, -18.0), "✦ +1 %s" % iname, true)
	EventBus.toast_message.emit("✦ Подобрано на опушке: %s!" % iname)
	_update_edge_hud()


# === Input, Zoom, Process & Dynamic Twilight Lighting ===

func _apply_zoom(z: float) -> void:
	var vp: Vector2 = get_viewport_rect().size
	var min_z: float = 1.6
	if vp.x > 0.0 and vp.y > 0.0:
		min_z = maxf(min_z, maxf(vp.x / MAP_W, vp.y / MAP_H))
	_zoom_level = clampf(z, min_z, 3.6)
	if _cam != null:
		_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _unhandled_input(event: InputEvent) -> void:
	if _local_overlay_open:
		if _magpie_root != null and _magpie_root.visible and _magpie_scroll != null:
			if PopuhovoTheme.handle_scroll_input(_magpie_scroll, event, 96.0, false):
				get_viewport().set_input_as_handled()
				return
		var is_esc: bool = event.is_action_pressed("toggle_pause")
		if not is_esc and event is InputEventKey:
			var ke := event as InputEventKey
			if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
				is_esc = true
		if is_esc:
			get_viewport().set_input_as_handled()
			close_all_local_overlays()
		return

	if _external_ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)


func _process(delta: float) -> void:
	_clock += delta
	if _fence_gift_cd > 0.0:
		_fence_gift_cd = maxf(0.0, _fence_gift_cd - delta)
		if _fence_root != null and _fence_root.visible:
			_refresh_fence_popup()
	if _terrain_layer != null:
		_terrain_layer.clock = _clock
		_terrain_layer.queue_redraw()
	if _barrier_fx != null:
		_barrier_fx.clock = _clock
		_barrier_fx.queue_redraw()
	if _firefly_layer != null:
		_firefly_layer.clock = _clock
		_firefly_layer.queue_redraw()
	_update_edge_hud()
	_update_lighting_shader()


func _add_static_light(wpos: Vector2, rad: float, inten: float, col: Vector4, flickers: bool = false) -> void:
	_static_lights_pr.append(Vector4(wpos.x, wpos.y, rad, inten))
	_static_lights_col.append(col)
	_static_lights_flicker.append(flickers)


func _append_light(
	bucket: Array[Dictionary],
	wpos: Vector2,
	rad: float,
	inten: float,
	col: Vector4,
	cam_center: Vector2,
	flickers: bool = false,
	phase_off: float = 0.0
) -> void:
	var flk: float = (0.93 + 0.07 * sin(_clock * 3.6 + phase_off)) if flickers else 1.0
	bucket.append({
		"pos": wpos,
		"rad": rad,
		"inten": inten * flk,
		"col": col,
		"dist2": wpos.distance_squared_to(cam_center),
	})


func _sort_lights_by_dist(a: Dictionary, b: Dictionary) -> bool:
	return float(a["dist2"]) < float(b["dist2"])


func _update_lighting_shader() -> void:
	if _light_mat == null or _cam == null:
		return

	# Enchanted twilight forest edge: always warm dusk atmosphere, deeper at night
	var phase: String = TimeSystem.get_phase()
	var night_mix: float = 0.86 if TimeSystem.is_night() else (0.48 if phase == "evening" else 0.28)
	var dusk_mix: float = 0.64 if TimeSystem.is_night() else (0.92 if phase == "evening" else 0.68)
	var vp_size: Vector2 = get_viewport_rect().size
	var virtual_res: Vector2 = vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center: Vector2 = _cam.get_screen_center_position()
	var candidates: Array[Dictionary] = []

	for i: int in range(_static_lights_pr.size()):
		var pr: Vector4 = _static_lights_pr[i]
		_append_light(
			candidates,
			Vector2(pr.x, pr.y),
			pr.z,
			pr.w,
			_static_lights_col[i],
			cam_center,
			_static_lights_flicker[i],
			float(i) * 1.37
		)

	# Shimmering glows for uncollected forageable pickups
	for p_i: int in range(_pickups.size()):
		var pk: EdgeForagePickup = _pickups[p_i]
		if not is_instance_valid(pk) or pk.collected:
			continue
		var gc: Color = pk.glow_color
		_append_light(candidates, pk.global_position + Vector2(0.0, -8.0), 54.0, 0.72, Vector4(gc.r, gc.g, gc.b, 1.0), cam_center, true, 5.2 + float(p_i) * 1.1)

	candidates.sort_custom(_sort_lights_by_dist)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	var used: int = 0

	# Reserve slot 0 for a warm gentle lantern-aura around the player
	if player != null and is_instance_valid(player):
		var p_vpos: Vector2 = (player.global_position - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 10.0, 74.0, 0.86))
		cols.append(Vector4(1.0, 0.94, 0.78, 1.0))
		used = 1

	var max_extra: int = mini(candidates.size(), MAX_LIGHTS - used)
	for i: int in range(max_extra):
		var ld: Dictionary = candidates[i]
		var wpos: Vector2 = ld["pos"] as Vector2
		var vpos: Vector2 = (wpos - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(vpos.x, vpos.y, float(ld["rad"]), float(ld["inten"])))
		cols.append(ld["col"] as Vector4)
		used += 1

	while pos_rad.size() < MAX_LIGHTS:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", used)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
