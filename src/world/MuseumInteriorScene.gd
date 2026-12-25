class_name MuseumInteriorScene
extends Node2D

## «Зал Чудес Попухово» — Walkable 16-bit Royal Storybook Living Museum Interior (540x340).
## Features inlaid oak parquet, burgundy-and-gold woven center runner carpet, stained-glass
## rosette window, Curator's Desk of Larn with floating golden alert star, 4 physically
## animated exhibition wings reflecting FluffSystem.museum_donated live, 2 strolling
## Popushok NPC visitors with floating pixel reactions, and crisp 16-bit pixel lighting.

const ROOM_W: float = 540.0
const ROOM_H: float = 340.0
const MAX_LIGHTS: int = 32

const PLAYER_SCRIPT_PATH: String = "res://src/entities/PlayerPopushok.gd"
const TEX_LARN_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const PATH_CASTLE_BOOKSHELF: String = "res://assets/original/interior/prop_castle_bookshelf.png"
const PATH_POTTED_FERN: String = "res://assets/original/interior/furn_potted_fern.png"
const PATH_GLOW_LAMP: String = "res://assets/original/interior/prop_glow_stone_lamp.png"
const PATH_CANDELABRA: String = "res://assets/original/interior/prop_castle_candelabra.png"

const CURATOR_DESK_POS: Vector2 = Vector2(270.0, 96.0)
const CURATOR_INTERACT_POS: Vector2 = Vector2(270.0, 114.0)
const PLAYER_SPAWN_POS: Vector2 = Vector2(270.0, 272.0)
const EXIT_DOOR_POS: Vector2 = Vector2(270.0, 310.0)

const TERRARIUM_CENTER: Vector2 = Vector2(112.0, 130.0)
const AQUARIUM_CENTER: Vector2 = Vector2(428.0, 130.0)
const RELICS_CENTER: Vector2 = Vector2(112.0, 240.0)
const TROPHIES_CENTER: Vector2 = Vector2(428.0, 240.0)

const EXHIBIT_ICON_FALLBACKS: Dictionary = {
	"moon_moth": "res://assets/original/ui/icon_action_sleep.png",
	"amber_firefly": "res://assets/original/icons/treasure_star_dust.png",
	"berry_moth": "res://assets/original/icons/berry_strawberry.png",
	"frost_moth": "res://assets/original/icons/forage_ice_crystal.png",
	"marsh_lantern_fly": "res://assets/original/icons/treasure_rain_shroom.png",
	"river_pearl": "res://assets/original/icons/river_pearl.png",
	"rainbow_pebble": "res://assets/original/icons/rainbow_pebble.png",
	"sea_shell_pearl": "res://assets/original/icons/icon_sea_shell_pearl.png",
	"sea_kelp": "res://assets/original/icons/icon_sea_kelp.png",
	"ice_crystal": "res://assets/original/icons/forage_ice_crystal.png",
	"amethyst_gem": "res://assets/original/icons/icon_amethyst_gem.png",
	"rock_crystal": "res://assets/original/icons/icon_rock_crystal.png",
	"garnet_gem": "res://assets/original/icons/icon_garnet_gem.png",
	"star_dust": "res://assets/original/icons/treasure_star_dust.png",
	"deep_relic_lantern": "res://assets/original/icons/icon_deep_relic_lantern.png",
	"berry_pie": "res://assets/original/icons/dish_berry_pie.png",
	"belyash_hot": "res://assets/original/icons/item_belyash_hot.png",
	"puhtestat_diploma": "res://assets/original/icons/icon_puhtestat.png",
	"theater_playbill": "res://assets/original/icons/icon_theater_poster.png",
	"golden_honeyberry": "res://assets/original/icons/crop_golden_honeyberry.png",
}

var return_pos: Vector2 = Vector2(640.0, 420.0)
var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.6
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _exiting: bool = false

var _backdrop: MuseumHallBackdrop
var _atmosphere: MuseumAtmosphereLayer
var _terrarium_wing: TerrariumWingDisplay
var _aquarium_wing: AquariumWingDisplay
var _relics_wing: RelicsWingDisplay
var _trophies_wing: TrophiesWingDisplay
var _curator_alert: CuratorAlertStar
var _curator_desk_interact: CuratorDeskInteractable
var _exit_interact: MuseumExitInteractable
var _wing_plaques: Dictionary = {}  # wing_id -> WingPlaqueInteractable
var _visitors: Array[MuseumVisitorNpc] = []
var _hall_counter_lbl: Label
var _prev_donated_counts: Dictionary = {}


static func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null


func resolve_exhibit_texture(entry_id: String, catalog_icon: String = "") -> Texture2D:
	var item_def: Dictionary = DataRegistry.get_item(entry_id)
	var item_icon: String = str(item_def.get("icon", ""))
	if not item_icon.is_empty():
		var t_item: Texture2D = load_texture_safe(item_icon)
		if t_item != null:
			return t_item
	var fb_path: String = str(EXHIBIT_ICON_FALLBACKS.get(entry_id, ""))
	if not fb_path.is_empty():
		var t_fb: Texture2D = load_texture_safe(fb_path)
		if t_fb != null:
			return t_fb
	if not catalog_icon.is_empty():
		return load_texture_safe(catalog_icon)
	return null


func format_wing_status_toast(wing_id: String) -> String:
	var cat: Dictionary = FluffSystem.get_museum_catalog()
	var wdef: Dictionary = cat.get(wing_id, {}) as Dictionary
	var prog: Dictionary = FluffSystem.get_museum_wing_progress(wing_id)
	var title: String = str(wdef.get("title", wing_id))
	var donated: int = int(prog.get("donated", 0))
	var total: int = int(prog.get("total", 5))
	var perk_title: String = str(prog.get("perk_title", ""))
	var perk_unlocked: bool = bool(prog.get("perk_unlocked", false))
	var tail: String = ""
	if perk_unlocked:
		tail = "★ Бонус «%s» АКТИВЕН!" % perk_title
	else:
		var need: int = maxi(1, 3 - donated)
		var word: String = "экспонат" if need == 1 else "экспоната"
		tail = "Сдай ещё %d %s для бонуса «%s»!" % [need, word, perk_title]
	return "%s (%d/%d) · %s" % [title, donated, total, tail]


# ==============================================================================
# HELPER SUBCLASSES — ARCHITECTURE, WINGS, CURATOR, INTERACTABLES & VISITORS
# ==============================================================================

class PropShadowOval extends Node2D:
	var rx: float = 16.0
	var ry: float = 5.0
	var alpha: float = 0.24

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var col := Color(0.14, 0.07, 0.03, alpha)
		var iry: int = int(ceilf(ry))
		for dy in range(-iry, iry + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy), hw * 2.0, 1.0), col)


class MuseumHallBackdrop extends Node2D:
	## Crisp 16-bit Royal Storybook Museum Hall architecture:
	## inlaid oak parquet, royal burgundy-and-gold woven center runner carpet,
	## arched timber & carved limestone walls, tall stained-glass rosette window,
	## brass wall sconces, velvet stanchion railings, and recessed South Exit Arch.
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()

		# 1. Outer deep warm storybook surround
		_px(-400.0, -300.0, ROOM_W + 800.0, ROOM_H + 600.0, Color("#140B09"))

		# 2. Exterior carved timber & ashlar limestone shell frame
		_px(18.0, 14.0, 504.0, 314.0, Color("#24140C"))
		_px(20.0, 16.0, 500.0, 310.0, Color("#4D2D18"))
		_px(24.0, 20.0, 492.0, 302.0, Color("#6C4224"))

		# 3. North Carved Limestone & Arched Timber Upper Wall (y = 22..86)
		_px(30.0, 22.0, 480.0, 64.0, Color("#CBB89A"))
		# Subtle limestone ashlar brick courses
		var stone_line := Color("#B19B7C")
		var stone_hi := Color("#DECDB2")
		for row in range(4):
			var ry: float = 24.0 + float(row) * 11.0
			_px(32.0, ry, 476.0, 1.0, stone_line)
			var offset: float = 16.0 if (row % 2 == 1) else 0.0
			for bx in range(32, 506, 32):
				_px(float(bx) + offset, ry, 1.0, 11.0, stone_line)
				_px(float(bx) + offset + 1.0, ry + 1.0, 28.0, 1.0, stone_hi)

		# Recessed burgundy gallery wall alcoves flanking the center nave
		for alcove_x: float in [46.0, 368.0]:
			_px(alcove_x, 28.0, 126.0, 46.0, Color("#3B1E14"))
			_px(alcove_x + 2.0, 30.0, 122.0, 42.0, Color("#5A2432"))
			_px(alcove_x + 4.0, 32.0, 118.0, 38.0, Color("#6D2D3E"))
			# Damask gold vertical wallpaper stripes
			for sx in range(int(alcove_x) + 10, int(alcove_x) + 120, 14):
				_px(float(sx), 32.0, 2.0, 38.0, Color(0.86, 0.68, 0.34, 0.16))
			# Top arch timber trim
			_px(alcove_x, 28.0, 126.0, 3.0, Color("#8D5A30"))
			_px(alcove_x, 31.0, 126.0, 1.0, Color("#D8AA4C"))

		# Carved dark-oak wainscoting dado along lower north wall (y = 68..86)
		_px(30.0, 68.0, 480.0, 18.0, Color("#5E351A"))
		_px(30.0, 68.0, 480.0, 2.0, Color("#A46C3C"))
		_px(30.0, 70.0, 480.0, 1.0, Color("#D7A94E"))
		_px(30.0, 84.0, 480.0, 2.0, Color("#351B0C"))
		for wx in range(38, 496, 26):
			_px(float(wx), 72.0, 20.0, 10.0, Color("#4D2A13"))
			_px(float(wx) + 1.0, 73.0, 18.0, 8.0, Color("#734222"))
			_px(float(wx) + 2.0, 74.0, 16.0, 1.0, Color("#8E5730"))

		# Arched ceiling rafters & carved stone pilasters
		var pilaster_xs: Array[float] = [30.0, 174.0, 356.0, 500.0]
		for px_c: float in pilaster_xs:
			_px(px_c, 20.0, 10.0, 68.0, Color("#5A3319"))
			_px(px_c + 1.0, 22.0, 8.0, 64.0, Color("#85522C"))
			_px(px_c + 2.0, 22.0, 2.0, 64.0, Color("#A66F40"))
			# Brass capital & base plinth
			_px(px_c - 1.0, 21.0, 12.0, 4.0, Color("#DFB24C"))
			_px(px_c, 22.0, 10.0, 1.0, Color("#FFF0AA"))
			_px(px_c - 1.0, 82.0, 12.0, 5.0, Color("#3D2110"))
			_px(px_c, 83.0, 10.0, 2.0, Color("#C6963C"))

		# Overhead arched timber rib molding across top cornice
		_px(24.0, 18.0, 492.0, 5.0, Color("#4B2A14"))
		_px(26.0, 19.0, 488.0, 2.0, Color("#8C572E"))
		_px(28.0, 23.0, 484.0, 1.0, Color("#D6A84C"))

		# 4. Tall Stained-Glass Rosette Window behind Curator's Desk at (270, 48)
		_draw_stained_glass_rosette(Vector2(270.0, 48.0), is_night)

		# 5. Warm Inlaid Oak Parquet Floor (x = 34..506, y = 86..304)
		_draw_parquet_floor()

		# 6. West & East Timber Wall Trim / Side Molding
		_px(24.0, 86.0, 10.0, 222.0, Color("#4E2C16"))
		_px(32.0, 86.0, 2.0, 222.0, Color("#8B5830"))
		_px(506.0, 86.0, 10.0, 222.0, Color("#4E2C16"))
		_px(506.0, 86.0, 2.0, 222.0, Color("#8B5830"))

		# 7. Royal Burgundy-and-Gold Woven Center Runner Carpet & Wing Runners
		_draw_royal_carpets()

		# 8. Brass Gallery Stanchion Posts & Velvet Ropes framing wing alcoves
		_draw_gallery_brass_railings()

		# 9. South Wall & Carved Royal Exit Archway at (270, 308)
		_draw_south_wall_and_exit_arch(is_night)

		# 10. Warm Glowing Wall Sconces (6 brass sconces along north wall & side pillars)
		for sp: Vector2 in [
			Vector2(76.0, 50.0),
			Vector2(158.0, 50.0),
			Vector2(382.0, 50.0),
			Vector2(464.0, 50.0),
			Vector2(29.0, 188.0),
			Vector2(511.0, 188.0),
		]:
			_draw_wall_sconce(sp)

	func _draw_stained_glass_rosette(center: Vector2, is_night: bool) -> void:
		var cx: float = center.x
		var cy: float = center.y
		# Stone gothic outer arch frame
		draw_circle(Vector2(cx, cy - 2.0), 25.0, Color("#3A2112"))
		draw_circle(Vector2(cx, cy - 2.0), 23.0, Color("#9F8B6D"))
		_px(cx - 25.0, cy - 2.0, 50.0, 30.0, Color("#3A2112"))
		_px(cx - 23.0, cy - 2.0, 46.0, 28.0, Color("#9F8B6D"))
		# Dark leaded interior backing
		draw_circle(Vector2(cx, cy - 2.0), 19.0, Color("#1E1824"))
		_px(cx - 19.0, cy - 2.0, 38.0, 23.0, Color("#1E1824"))

		# Stained glass lower lancet panels (3 gothic bays)
		var lancet_cols: Array[Color] = [
			Color("#3A78D8") if is_night else Color("#529CE8"),
			Color("#D8A640") if is_night else Color("#FFE074"),
			Color("#3A9678") if is_night else Color("#56CC98"),
		]
		var shimmer: float = 0.88 + 0.12 * sin(clock * 1.9)
		for li in range(3):
			var lx: float = cx - 16.0 + float(li) * 11.0
			var lc: Color = lancet_cols[li]
			var glow_lc := Color(lc.r * shimmer, lc.g * shimmer, lc.b * shimmer, 0.94)
			_px(lx, cy + 4.0, 9.0, 15.0, glow_lc)
			_px(lx + 1.0, cy + 5.0, 3.0, 13.0, glow_lc.lightened(0.24))
			# Diamond lead lattice inside lancet
			_px(lx + 4.0, cy + 6.0, 1.0, 11.0, Color("#241820"))
			_px(lx, cy + 11.0, 9.0, 1.0, Color("#241820"))

		# Radial rosette petals (12 jewel-toned wedges)
		var petal_cols: Array[Color] = [
			Color("#E85C84"),
			Color("#F8CA4E"),
			Color("#4AC694"),
			Color("#529CE8"),
		]
		for pi in range(12):
			var a0: float = float(pi) * TAU / 12.0
			var a1: float = float(pi + 1) * TAU / 12.0
			var amid: float = (a0 + a1) * 0.5
			var pcol: Color = petal_cols[pi % petal_cols.size()]
			if is_night:
				pcol = pcol.lerp(Color("#4E6CC4"), 0.34)
			var p_glow: float = 0.86 + 0.14 * sin(clock * 2.3 + float(pi) * 0.6)
			pcol = Color(minf(1.0, pcol.r * p_glow), minf(1.0, pcol.g * p_glow), minf(1.0, pcol.b * p_glow), 1.0)
			var tri := PackedVector2Array([
				Vector2(cx, cy - 2.0),
				Vector2(cx + cos(a0 + 0.05) * 16.5, cy - 2.0 + sin(a0 + 0.05) * 16.5),
				Vector2(cx + cos(amid) * 18.0, cy - 2.0 + sin(amid) * 18.0),
				Vector2(cx + cos(a1 - 0.05) * 16.5, cy - 2.0 + sin(a1 - 0.05) * 16.5),
			])
			draw_colored_polygon(tri, pcol)

		# Lead rose-wheel rings & golden star medallion center
		draw_arc(Vector2(cx, cy - 2.0), 18.5, 0.0, TAU, 24, Color("#2B1C18"), 1.6)
		draw_arc(Vector2(cx, cy - 2.0), 11.0, 0.0, TAU, 18, Color("#2B1C18"), 1.2)
		draw_circle(Vector2(cx, cy - 2.0), 5.0, Color("#2B1C18"))
		draw_circle(Vector2(cx, cy - 2.0), 3.6, Color("#FFF4B2") if not is_night else Color("#C8E6FF"))
		# Carved stone sill shelf below window
		_px(cx - 27.0, cy + 20.0, 54.0, 4.0, Color("#3A2112"))
		_px(cx - 26.0, cy + 20.0, 52.0, 2.0, Color("#DCCAB0"))
		_px(cx - 26.0, cy + 22.0, 52.0, 1.0, Color("#9B8668"))

	func _draw_parquet_floor() -> void:
		var fx0: float = 34.0
		var fy0: float = 86.0
		var fw: float = 472.0
		var fh: float = 218.0
		_px(fx0, fy0, fw, fh, Color("#A86D38"))

		# Alternating inlaid oak parquet tiles (16x12 wood tiles with grain & bevel)
		var oak_a := Color("#BE834A")
		var oak_b := Color("#AF733D")
		var oak_c := Color("#C98F54")
		var seam := Color("#7C4C22")
		var hi := Color("#D8A064")
		var tile_w: int = 16
		var tile_h: int = 12
		var row_i: int = 0
		for py in range(int(fy0), int(fy0 + fh), tile_h):
			var col_i: int = 0
			var th: float = minf(float(tile_h), fy0 + fh - float(py))
			for px_i in range(int(fx0), int(fx0 + fw), tile_w):
				var tw: float = minf(float(tile_w), fx0 + fw - float(px_i))
				var checker: int = (row_i + col_i) % 3
				var base_c: Color = oak_a if checker == 0 else (oak_b if checker == 1 else oak_c)
				_px(float(px_i), float(py), tw, th, base_c)
				# Herringbone inner grain line
				if (row_i + col_i) % 2 == 0:
					_px(float(px_i) + 1.0, float(py) + 1.0, tw - 2.0, 1.0, hi)
					_px(float(px_i) + 2.0, float(py) + 5.0, tw - 4.0, 1.0, seam * Color(1, 1, 1, 0.35))
				else:
					_px(float(px_i) + 1.0, float(py) + 1.0, 1.0, th - 2.0, hi)
					_px(float(px_i) + 7.0, float(py) + 2.0, 1.0, th - 4.0, seam * Color(1, 1, 1, 0.35))
				_px(float(px_i), float(py) + th - 1.0, tw, 1.0, Color(0.45, 0.25, 0.10, 0.32))
				_px(float(px_i) + tw - 1.0, float(py), 1.0, th, Color(0.45, 0.25, 0.10, 0.28))
				col_i += 1
			row_i += 1

		# Decorative dark walnut & brass border inlay running around the room perimeter
		var brd := Rect2(fx0 + 6.0, fy0 + 6.0, fw - 12.0, fh - 12.0)
		draw_rect(brd, Color("#593218"), false, 2.0)
		draw_rect(brd.grow(-3.0), Color(0.88, 0.70, 0.34, 0.52), false, 1.0)
		# Soft wall cast shadow along north edge
		_px(fx0, fy0, fw, 6.0, Color(0.18, 0.08, 0.03, 0.26))
		_px(fx0, fy0 + 6.0, fw, 4.0, Color(0.18, 0.08, 0.03, 0.12))

	func _draw_royal_carpets() -> void:
		var burg_dk := Color("#5A1220")
		var burg_md := Color("#831C2E")
		var burg_hi := Color("#9E293E")
		var gold_dk := Color("#B8862C")
		var gold_lt := Color("#F2C956")
		var gold_hi := Color("#FFF0A6")
		var sh := Color(0.14, 0.06, 0.03, 0.26)

		# Horizontal wing promenade runner connecting West <-> Center <-> East (y = 179..203)
		_px(56.0, 181.0, 430.0, 24.0, sh)
		_px(54.0, 179.0, 432.0, 24.0, burg_dk)
		_px(56.0, 181.0, 428.0, 20.0, gold_lt)
		_px(58.0, 183.0, 424.0, 16.0, burg_md)
		_px(60.0, 185.0, 420.0, 12.0, burg_hi)
		for hx in range(66, 472, 22):
			_px(float(hx), 189.0, 6.0, 4.0, gold_dk)
			_px(float(hx) + 1.0, 190.0, 4.0, 2.0, gold_hi)
		# Fringe tassels at west/east carpet ends
		for fy in range(181, 202, 3):
			_px(51.0, float(fy), 3.0, 2.0, gold_hi)
			_px(486.0, float(fy), 3.0, 2.0, gold_hi)

		# Grand Central Royal Burgundy-and-Gold Woven Runner (x = 242..298, y = 98..308)
		var rx: float = 242.0
		var rw: float = 56.0
		var ry: float = 98.0
		var rh: float = 210.0
		_px(rx + 2.0, ry + 2.0, rw, rh, sh)
		_px(rx, ry, rw, rh, burg_dk)
		_px(rx + 2.0, ry + 2.0, rw - 4.0, rh - 4.0, gold_lt)
		_px(rx + 4.0, ry + 4.0, rw - 8.0, rh - 8.0, burg_dk)
		_px(rx + 6.0, ry + 6.0, rw - 12.0, rh - 12.0, burg_md)
		_px(rx + 10.0, ry + 10.0, rw - 20.0, rh - 20.0, burg_hi)
		# Double thin woven gold pin-stripes
		_px(rx + 8.0, ry + 6.0, 1.0, rh - 12.0, gold_hi)
		_px(rx + rw - 9.0, ry + 6.0, 1.0, rh - 12.0, gold_hi)

		# Royal woven diamond crest motifs down the central spine
		for my in range(114, 294, 24):
			var cy: float = float(my)
			_px(266.0, cy - 4.0, 8.0, 8.0, gold_dk)
			_px(267.0, cy - 3.0, 6.0, 6.0, gold_lt)
			_px(269.0, cy - 1.0, 2.0, 2.0, gold_hi)
			_px(263.0, cy - 1.0, 2.0, 2.0, gold_lt)
			_px(275.0, cy - 1.0, 2.0, 2.0, gold_lt)

		# Gold woven tassels at north & south carpet ends
		for tx in range(int(rx) + 3, int(rx + rw) - 3, 4):
			_px(float(tx), ry - 3.0, 2.0, 3.0, gold_hi)
			_px(float(tx), ry + rh, 2.0, 3.0, gold_hi)

	func _draw_gallery_brass_railings() -> void:
		# Neat brass stanchions with draped crimson velvet ropes flanking the 4 wings
		var rope_pairs: Array[Array] = [
			[Vector2(182.0, 108.0), Vector2(182.0, 152.0)],
			[Vector2(358.0, 108.0), Vector2(358.0, 152.0)],
			[Vector2(182.0, 218.0), Vector2(182.0, 262.0)],
			[Vector2(358.0, 218.0), Vector2(358.0, 262.0)],
		]
		for pair: Array in rope_pairs:
			var a: Vector2 = pair[0] as Vector2
			var b: Vector2 = pair[1] as Vector2
			# Catenary burgundy rope between two brass posts
			var steps: int = 8
			var prev_p: Vector2 = a + Vector2(0.0, -7.0)
			for s in range(1, steps + 1):
				var t: float = float(s) / float(steps)
				var cur_p: Vector2 = a.lerp(b, t) + Vector2(0.0, -7.0 + sin(t * PI) * 3.5)
				draw_line(prev_p, cur_p, Color("#7A192B"), 2.0)
				draw_line(prev_p + Vector2(0.0, -0.5), cur_p + Vector2(0.0, -0.5), Color("#B8324A"), 1.0)
				prev_p = cur_p
			for post: Vector2 in [a, b]:
				_px(post.x - 3.0, post.y - 1.0, 6.0, 3.0, Color(0.14, 0.07, 0.03, 0.30))
				_px(post.x - 2.0, post.y - 2.0, 4.0, 2.0, Color("#B6852E"))
				_px(post.x - 1.0, post.y - 10.0, 2.0, 9.0, Color("#E8BD52"))
				_px(post.x - 2.0, post.y - 12.0, 4.0, 3.0, Color("#DFAC3C"))
				_px(post.x - 1.0, post.y - 12.0, 2.0, 1.0, Color("#FFF4B0"))

	func _draw_south_wall_and_exit_arch(is_night: bool) -> void:
		# Lower timber border walls left & right of South Exit Arch (x = 24..238, 302..516)
		_px(24.0, 304.0, 216.0, 18.0, Color("#4D2B16"))
		_px(26.0, 304.0, 212.0, 3.0, Color("#966032"))
		_px(26.0, 307.0, 212.0, 1.0, Color("#D8AA4C"))

		_px(300.0, 304.0, 216.0, 18.0, Color("#4D2B16"))
		_px(302.0, 304.0, 212.0, 3.0, Color("#966032"))
		_px(302.0, 307.0, 212.0, 1.0, Color("#D8AA4C"))

		# Carved Limestone & Oak South Exit Archway (x = 238..302, y = 296..328)
		_px(236.0, 298.0, 10.0, 28.0, Color("#563018"))
		_px(238.0, 299.0, 6.0, 25.0, Color("#C4B092"))
		_px(237.0, 298.0, 8.0, 3.0, Color("#E5B94C"))

		_px(294.0, 298.0, 10.0, 28.0, Color("#563018"))
		_px(296.0, 299.0, 6.0, 25.0, Color("#C4B092"))
		_px(295.0, 298.0, 8.0, 3.0, Color("#E5B94C"))

		# Recessed outdoor threshold & light spill into Popuhovo village
		var outside_col: Color = Color("#2C3B6E") if is_night else Color("#7BBF6A")
		var spill_col: Color = Color(0.55, 0.72, 1.0, 0.16) if is_night else Color(1.0, 0.94, 0.68, 0.22)
		_px(246.0, 308.0, 48.0, 18.0, outside_col)
		_px(246.0, 308.0, 48.0, 3.0, Color("#8A6E50"))
		_px(248.0, 311.0, 44.0, 2.0, Color("#BCA684"))
		# Cozy gold-trimmed exit chevron arrows on doormat
		_px(266.0, 315.0, 8.0, 2.0, Color("#F4CC5C"))
		_px(268.0, 317.0, 4.0, 2.0, Color("#F4CC5C"))
		_px(269.0, 319.0, 2.0, 2.0, Color("#FFF3B0"))
		# Soft light trapezoid spilling inward onto the runner carpet
		var light_poly := PackedVector2Array([
			Vector2(248.0, 308.0),
			Vector2(292.0, 308.0),
			Vector2(302.0, 284.0),
			Vector2(238.0, 284.0),
		])
		draw_colored_polygon(light_poly, spill_col)

	func _draw_wall_sconce(pos: Vector2) -> void:
		var flick: float = 0.85 + 0.15 * sin(clock * 6.4 + pos.x * 0.13)
		var sway: float = sin(clock * 8.2 + pos.x) * 0.6
		# Warm ambient halo
		draw_circle(pos + Vector2(0.0, -3.0), 14.0, Color(1.0, 0.84, 0.42, 0.12 * flick))
		draw_circle(pos + Vector2(0.0, -3.0), 7.5, Color(1.0, 0.90, 0.56, 0.22 * flick))
		# Brass backplate & bracket
		_px(pos.x - 3.0, pos.y - 1.0, 6.0, 8.0, Color("#4D2A14"))
		_px(pos.x - 2.0, pos.y, 4.0, 6.0, Color("#D8A63C"))
		_px(pos.x - 1.0, pos.y + 1.0, 2.0, 2.0, Color("#FFF0A6"))
		# Candle & dancing pixel flame
		_px(pos.x - 1.0, pos.y - 4.0, 2.0, 4.0, Color("#FFF4DE"))
		_px(pos.x - 1.0 + sway * 0.5, pos.y - 7.0, 2.0, 3.0, Color("#FF9D38"))
		_px(pos.x + sway * 0.5, pos.y - 6.0, 1.0, 2.0, Color("#FFF9B8"))


class CuratorLarnFigure extends Node2D:
	## Curator Larn standing gracefully behind the Curator's Desk of Larn (animated 4x4 sheet).
	var _sprite: Sprite2D
	var _clock: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite = Sprite2D.new()
		_sprite.texture = TEX_LARN_ANIM
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.hframes = 4
		_sprite.vframes = 4
		_sprite.frame_coords = Vector2i(0, 0)
		_sprite.scale = Vector2(0.46, 0.46)
		_sprite.position = Vector2(0.0, -14.0)
		add_child(_sprite)

		# Soft crystalline frost motes around Curator Larn
		var motes := CPUParticles2D.new()
		motes.position = Vector2(0.0, -18.0)
		motes.amount = 5
		motes.lifetime = 2.0
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		motes.emission_sphere_radius = 12.0
		motes.gravity = Vector2(0.0, -6.0)
		motes.scale_amount_min = 0.9
		motes.scale_amount_max = 1.6
		motes.color = Color(0.76, 0.92, 1.0, 0.72)
		add_child(motes)

	func _process(delta: float) -> void:
		_clock += delta
		if _sprite != null:
			var cycle: float = fmod(_clock, 4.2)
			var frame_x: int = 0
			if cycle > 3.6 and cycle < 3.85:
				frame_x = 2  # blink frame
			elif int(floorf(_clock * 1.4)) % 2 == 1:
				frame_x = 1
			_sprite.frame_coords = Vector2i(frame_x, 0)
			_sprite.position.y = -14.0 + sin(_clock * 2.1) * 0.6


class CuratorDeskProp extends Node2D:
	## Carved dark-walnut Curator's Desk with gilded museum ledger, quill, & emerald banker lamp.
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Floor shadow
		_px(-33.0, 4.0, 68.0, 8.0, Color(0.12, 0.06, 0.02, 0.30))
		# Carved dark walnut desk body
		_px(-32.0, -10.0, 64.0, 18.0, Color("#2D160A"))
		_px(-31.0, -9.0, 62.0, 16.0, Color("#5E3418"))
		# Desktop polished oak top slab
		_px(-34.0, -14.0, 68.0, 7.0, Color("#3B1E0E"))
		_px(-33.0, -13.0, 66.0, 5.0, Color("#8C552B"))
		_px(-32.0, -13.0, 64.0, 1.0, Color("#BA814B"))
		# Front recessed golden museum emblem panel
		_px(-26.0, -5.0, 52.0, 10.0, Color("#462410"))
		_px(-25.0, -4.0, 50.0, 8.0, Color("#73411F"))
		_px(-25.0, -4.0, 50.0, 1.0, Color("#DFB14B"))
		_px(-25.0, 3.0, 50.0, 1.0, Color("#DFB14B"))
		# Center golden star crest on front panel
		_px(-3.0, -2.0, 6.0, 4.0, Color("#F2CA56"))
		_px(-1.0, -3.0, 2.0, 6.0, Color("#FFF2AD"))

		# Open Illustrated Museum Ledger Book on center-left of desk
		_px(-15.0, -17.0, 20.0, 7.0, Color("#4D2312"))
		_px(-14.0, -16.0, 8.0, 5.0, Color("#FFF4D8"))
		_px(-4.0, -16.0, 8.0, 5.0, Color("#F4E4BE"))
		_px(-5.0, -16.0, 1.0, 5.0, Color("#966E44"))
		_px(-13.0, -15.0, 5.0, 1.0, Color("#7A5838"))
		_px(-13.0, -13.0, 6.0, 1.0, Color("#7A5838"))
		_px(-3.0, -15.0, 5.0, 1.0, Color("#7A5838"))
		# Tiny snow-white feather quill standing in inkwell
		_px(7.0, -15.0, 3.0, 3.0, Color("#24243A"))
		_px(9.0, -20.0, 2.0, 5.0, Color("#F6FAFF"))
		_px(10.0, -22.0, 2.0, 3.0, Color("#C6E4FF"))

		# Cozy emerald banker's desk lamp on the right
		var lamp_glow: float = 0.85 + 0.15 * sin(_clock * 4.5)
		draw_circle(Vector2(22.0, -17.0), 10.0, Color(0.55, 0.96, 0.72, 0.18 * lamp_glow))
		_px(20.0, -14.0, 5.0, 2.0, Color("#D6A238"))
		_px(22.0, -19.0, 1.0, 5.0, Color("#F2C956"))
		_px(18.0, -22.0, 9.0, 4.0, Color("#1D6B48"))
		_px(19.0, -21.0, 7.0, 2.0, Color("#3DB47A"))
		_px(20.0, -18.0, 5.0, 1.0, Color("#FFF7B6"))

		# Velvet exhibit inspection cushion on left side
		_px(-28.0, -16.0, 10.0, 5.0, Color("#7B1B2E"))
		_px(-27.0, -15.0, 8.0, 3.0, Color("#A82B42"))
		_px(-27.0, -12.0, 8.0, 1.0, Color("#E8BD52"))


class CuratorAlertStar extends Node2D:
	## Golden floating exclamation star over Curator's Desk whenever new exhibits can be donated!
	var donatable_count: int = 0
	var _clock: float = 0.0
	var _count_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_count_lbl = PopuhovoTheme.make_label("", 12, Color("#FFFDF0"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_count_lbl.scale = Vector2(0.5, 0.5)
		_count_lbl.position = Vector2(5.0, -10.0)
		add_child(_count_lbl)

	func set_count(cnt: int) -> void:
		donatable_count = cnt
		visible = cnt > 0
		if _count_lbl != null:
			_count_lbl.text = "+%d" % cnt if cnt > 0 else ""
		queue_redraw()

	func _process(delta: float) -> void:
		if not visible:
			return
		_clock += delta
		position.y = 58.0 + sin(_clock * 3.8) * 2.5
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		if donatable_count <= 0:
			return
		var pulse: float = 0.5 + 0.5 * sin(_clock * 5.0)
		draw_circle(Vector2.ZERO, 13.0 + pulse * 2.5, Color(1.0, 0.88, 0.34, 0.24 + 0.14 * pulse))
		draw_circle(Vector2.ZERO, 9.0, Color("#4D260A"))
		draw_circle(Vector2.ZERO, 7.6, Color("#F8C83E"))
		draw_arc(Vector2.ZERO, 7.6, 0.0, TAU, 16, Color("#FFF7BD"), 1.0)
		# Crisp 4-point star flare pixels outside medallion
		var spark := Color(1.0, 0.96, 0.68, 0.75 + 0.25 * pulse)
		_px(0.0, -12.0, 1.0, 3.0, spark)
		_px(0.0, 9.0, 1.0, 3.0, spark)
		_px(-12.0, 0.0, 3.0, 1.0, spark)
		_px(9.0, 0.0, 3.0, 1.0, spark)
		# Bold exclamation mark inside golden star medallion
		var ink := Color("#4A2106")
		_px(-1.0, -5.0, 2.0, 6.0, ink)
		_px(-1.0, 3.0, 2.0, 2.0, ink)


class TerrariumWingDisplay extends Node2D:
	## North-West Wing: Giant domed glass botanical conservatory!
	## Every donated moth/firefly from FluffSystem.museum_donated["terrarium"] literally
	## flutters live in figure-8 flight paths with glowing wing trails inside the dome.
	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var _empty_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_empty_lbl = PopuhovoTheme.make_label("Ждёт экспонат...", 12, Color(0.95, 0.90, 0.74, 0.72), HORIZONTAL_ALIGNMENT_CENTER, false, false)
		_empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_empty_lbl.scale = Vector2(0.45, 0.45)
		_empty_lbl.position = Vector2(-34.0, 17.0)
		_empty_lbl.custom_minimum_size = Vector2(150.0, 18.0)
		add_child(_empty_lbl)
		refresh_data()

	func refresh_data() -> void:
		var cat: Dictionary = FluffSystem.get_museum_catalog()
		var wdef: Dictionary = cat.get("terrarium", {}) as Dictionary
		var raw_entries: Array = wdef.get("entries", []) as Array
		catalog_entries.clear()
		for e_v in raw_entries:
			if typeof(e_v) == TYPE_DICTIONARY:
				catalog_entries.append(e_v as Dictionary)
		donated_ids.clear()
		var arr: Array = FluffSystem.museum_donated.get("terrarium", []) as Array
		for id_v in arr:
			donated_ids.append(str(id_v))
		var prog: Dictionary = FluffSystem.get_museum_wing_progress("terrarium")
		perk_unlocked = bool(prog.get("perk_unlocked", false))
		if _empty_lbl != null:
			_empty_lbl.visible = donated_ids.size() < catalog_entries.size()
			if donated_ids.is_empty():
				_empty_lbl.text = "Ждёт экспонат..."
			else:
				_empty_lbl.text = "Свободно мест: %d" % maxi(0, catalog_entries.size() - donated_ids.size())
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Soft floor drop shadow
		_px(-50.0, 15.0, 102.0, 12.0, Color(0.12, 0.06, 0.02, 0.28))

		# Perk golden crown halo when >= 3/5 exhibits donated
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 2.8)
			draw_circle(Vector2(0.0, -10.0), 46.0, Color(0.65, 0.96, 0.60, 0.08 + 0.05 * gp))

		# Glass conservatory back interior (deep enchanted forest twilight dome)
		var dome_rx: float = 46.0
		var dome_ry: float = 34.0
		var dome_cy: float = 4.0
		for row_i in range(-33, 7):
			var fy: float = float(row_i)
			var norm: float = clampf((fy - 6.0) / (-dome_ry), 0.0, 1.0)
			var hw: float = floorf(dome_rx * sqrt(maxf(0.0, 1.0 - norm * norm)))
			if hw >= 2.0:
				var top_mix: float = clampf((fy + 33.0) / 38.0, 0.0, 1.0)
				var bg_c: Color = Color("#16382E").lerp(Color("#255844"), top_mix)
				_px(-hw, dome_cy + fy, hw * 2.0, 1.0, bg_c)

		# Lush mossy soil mound & gnarled mossy botanical branches inside dome
		_px(-44.0, 4.0, 88.0, 8.0, Color("#2E5C32"))
		_px(-40.0, 1.0, 80.0, 5.0, Color("#498444"))
		_px(-34.0, -1.0, 26.0, 3.0, Color("#66A856"))
		_px(10.0, -1.0, 24.0, 3.0, Color("#66A856"))
		# Gnarled oak branch arch inside conservatory
		draw_line(Vector2(-30.0, 4.0), Vector2(-12.0, -12.0), Color("#5E3A1E"), 3.0)
		draw_line(Vector2(-12.0, -12.0), Vector2(14.0, -15.0), Color("#734926"), 2.5)
		draw_line(Vector2(14.0, -15.0), Vector2(28.0, 4.0), Color("#5E3A1E"), 3.0)
		draw_line(Vector2(-6.0, -13.0), Vector2(4.0, -22.0), Color("#6B4220"), 2.0)
		# Tiny lush fern clusters & glowing moss mushrooms
		for fx: float in [-28.0, -8.0, 16.0, 30.0]:
			_px(fx - 2.0, -3.0, 5.0, 4.0, Color("#529E4E"))
			_px(fx - 1.0, -5.0, 3.0, 3.0, Color("#76C868"))
		for mx: float in [-20.0, 6.0, 24.0]:
			_px(mx, 0.0, 1.0, 3.0, Color("#E6DCC2"))
			_px(mx - 1.0, -2.0, 3.0, 2.0, Color("#98F4B4"))

		# LIVE ANIMATED MOTHS & FIREFLIES fluttering in figure-8 paths with glowing wing trails!
		for idx in range(catalog_entries.size()):
			var ed: Dictionary = catalog_entries[idx]
			var eid: String = str(ed.get("id", ""))
			if not donated_ids.has(eid):
				continue
			var col_hex: String = str(ed.get("color", "#ffe880"))
			var mcol: Color = Color(col_hex)
			var f_idx: float = float(idx)
			var freq: float = 0.85 + f_idx * 0.14
			var phase: float = f_idx * 1.37
			var cx_off: float = -22.0 + f_idx * 11.0
			var cy_off: float = -12.0 - float(idx % 2) * 5.0
			var rx_p: float = 16.0 + float(idx % 3) * 4.0
			var ry_p: float = 7.5 + float(idx % 2) * 2.5

			# Glowing luminescent figure-8 wing trail (6 trailing light motes)
			for tr in range(6, 0, -1):
				var tt: float = clock - float(tr) * 0.10
				var tx: float = cx_off + sin(tt * freq + phase) * rx_p
				var ty: float = cy_off + sin(tt * freq * 2.0 + phase) * ry_p
				tx = clampf(tx, -38.0, 38.0)
				ty = clampf(ty, -24.0, 0.0)
				var ta: float = (1.0 - float(tr) / 7.0) * 0.62
				_px(tx, ty, 1.5, 1.5, Color(mcol.r, mcol.g, mcol.b, ta))

			# Current moth/firefly figure-8 position
			var mx_p: float = clampf(cx_off + sin(clock * freq + phase) * rx_p, -38.0, 38.0)
			var my_p: float = clampf(cy_off + sin(clock * freq * 2.0 + phase) * ry_p, -24.0, 0.0)
			var wing_flap: float = sin(clock * (11.5 + f_idx * 1.1) + phase)
			var wing_h: float = 3.0 if wing_flap > 0.1 else (2.0 if wing_flap > -0.4 else 1.0)
			var wing_dy: float = -1.5 if wing_flap > 0.1 else 0.5
			# Soft glow aura
			draw_circle(Vector2(mx_p, my_p), 5.5, Color(mcol.r, mcol.g, mcol.b, 0.24))
			# Flapping double pixel wings
			_px(mx_p - 4.0, my_p + wing_dy, 3.0, wing_h, mcol)
			_px(mx_p + 1.0, my_p + wing_dy, 3.0, wing_h, mcol)
			_px(mx_p - 3.0, my_p + wing_dy, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.85))
			_px(mx_p + 2.0, my_p + wing_dy, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.85))
			# Glowing tiny thorax/tail core
			_px(mx_p - 1.0, my_p - 1.0, 2.0, 3.0, Color("#FFFCE0"))

		# Curved wrought-brass glass dome arch frame & glass sheen streaks
		draw_arc(Vector2(0.0, 6.0), 46.0, PI, TAU, 28, Color("#3B2210"), 2.4)
		draw_arc(Vector2(0.0, 6.0), 44.5, PI, TAU, 28, Color("#D8AA46"), 1.3)
		# Vertical conservatory mullions
		for rib_x: float in [-22.0, 0.0, 22.0]:
			var rib_h: float = sqrt(maxf(0.0, 44.0 * 44.0 - rib_x * rib_x)) * 0.72
			draw_line(Vector2(rib_x, 6.0), Vector2(rib_x * 0.55, 6.0 - rib_h), Color(0.84, 0.68, 0.34, 0.42), 1.0)
		# Translucent diagonal glass specular glint lines
		draw_line(Vector2(-32.0, -8.0), Vector2(-16.0, -24.0), Color(0.88, 1.0, 0.96, 0.28), 2.0)
		draw_line(Vector2(-24.0, -6.0), Vector2(-12.0, -18.0), Color(0.88, 1.0, 0.96, 0.18), 1.0)
		# Brass finial ornament at dome apex
		_px(-2.0, -32.0, 4.0, 4.0, Color("#E4B648"))
		_px(-1.0, -35.0, 2.0, 3.0, Color("#FFF0A6"))

		# Carved walnut conservatory pedestal base + 5 slot brass status pips
		_px(-50.0, 6.0, 100.0, 16.0, Color("#33190B"))
		_px(-49.0, 7.0, 98.0, 14.0, Color("#663A1D"))
		_px(-49.0, 7.0, 98.0, 2.0, Color("#A46D3A"))
		_px(-49.0, 9.0, 98.0, 1.0, Color("#DFB24C"))
		for si in range(5):
			var sx: float = -34.0 + float(si) * 16.0
			var filled: bool = false
			if si < catalog_entries.size():
				filled = donated_ids.has(str(catalog_entries[si].get("id", "")))
			_px(sx, 12.0, 10.0, 5.0, Color("#3E2110"))
			if filled:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color("#F6CE52"))
				_px(sx + 2.0, 13.0, 6.0, 1.0, Color("#FFF7BE"))
			else:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color(0.55, 0.44, 0.30, 0.45))


class AquariumWingDisplay extends Node2D:
	## North-East Wing: Illuminated crystal-teal panoramic water tank!
	## Features swaying pixel kelp, rising air bubbles, shimmering light shafts,
	## and every donated water treasure / pearl / shell swimming or glimmering live.
	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var _empty_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_empty_lbl = PopuhovoTheme.make_label("Ждёт экспонат...", 12, Color(0.84, 0.96, 1.0, 0.72), HORIZONTAL_ALIGNMENT_CENTER, false, false)
		_empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_empty_lbl.scale = Vector2(0.45, 0.45)
		_empty_lbl.position = Vector2(-34.0, 17.0)
		_empty_lbl.custom_minimum_size = Vector2(150.0, 18.0)
		add_child(_empty_lbl)
		refresh_data()

	func refresh_data() -> void:
		var cat: Dictionary = FluffSystem.get_museum_catalog()
		var wdef: Dictionary = cat.get("aquarium", {}) as Dictionary
		var raw_entries: Array = wdef.get("entries", []) as Array
		catalog_entries.clear()
		for e_v in raw_entries:
			if typeof(e_v) == TYPE_DICTIONARY:
				catalog_entries.append(e_v as Dictionary)
		donated_ids.clear()
		var arr: Array = FluffSystem.museum_donated.get("aquarium", []) as Array
		for id_v in arr:
			donated_ids.append(str(id_v))
		var prog: Dictionary = FluffSystem.get_museum_wing_progress("aquarium")
		perk_unlocked = bool(prog.get("perk_unlocked", false))
		if _empty_lbl != null:
			_empty_lbl.visible = donated_ids.size() < catalog_entries.size()
			if donated_ids.is_empty():
				_empty_lbl.text = "Ждёт экспонат..."
			else:
				_empty_lbl.text = "Свободно мест: %d" % maxi(0, catalog_entries.size() - donated_ids.size())
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Floor shadow
		_px(-50.0, 15.0, 102.0, 12.0, Color(0.10, 0.06, 0.04, 0.28))

		# Glowing cyan aura when wing perk unlocked
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 2.6)
			draw_circle(Vector2(0.0, -10.0), 48.0, Color(0.42, 0.92, 1.0, 0.08 + 0.05 * gp))

		# Outer carved walnut & brass panoramic tank frame
		_px(-50.0, -32.0, 100.0, 54.0, Color("#2E180B"))
		_px(-48.0, -30.0, 96.0, 50.0, Color("#5E351A"))
		# Top brass lighting canopy
		_px(-51.0, -34.0, 102.0, 6.0, Color("#3E2110"))
		_px(-50.0, -33.0, 100.0, 4.0, Color("#C69438"))
		_px(-48.0, -33.0, 96.0, 1.0, Color("#FFF2A8"))

		# Panoramic crystal-teal illuminated water tank glass (x: -45..45, y: -27..6)
		var tx0: float = -45.0
		var ty0: float = -27.0
		var tw: float = 90.0
		var th: float = 33.0
		for row in range(int(th)):
			var frac: float = float(row) / th
			var wc: Color = Color("#34B4CC").lerp(Color("#125A78"), frac)
			_px(tx0, ty0 + float(row), tw, 1.0, wc)

		# Shimmering animated underwater light shafts descending from top canopy
		for si in range(3):
			var fs: float = float(si)
			var sx: float = -30.0 + fs * 28.0 + sin(clock * 1.1 + fs * 1.7) * 3.0
			var sa: float = 0.10 + 0.06 * sin(clock * 2.0 + fs * 2.1)
			var shaft := PackedVector2Array([
				Vector2(sx - 5.0, ty0 + 1.0),
				Vector2(sx + 5.0, ty0 + 1.0),
				Vector2(sx + 13.0, ty0 + th - 4.0),
				Vector2(sx - 1.0, ty0 + th - 4.0),
			])
			draw_colored_polygon(shaft, Color(0.76, 0.98, 1.0, sa))

		# Rippling illuminated aqua surface line
		for wx in range(-45, 45, 3):
			var wy: float = ty0 + 1.5 + sin(clock * 3.4 + float(wx) * 0.25) * 0.9
			_px(float(wx), wy, 3.0, 1.0, Color(0.84, 1.0, 1.0, 0.62))

		# Golden sandbed & river pebbles
		_px(tx0, 1.0, tw, 5.0, Color("#C6A66E"))
		_px(tx0, 0.0, tw, 2.0, Color("#DFC48C"))
		for px_r: float in [-38.0, -14.0, 10.0, 32.0]:
			_px(px_r, 1.0, 4.0, 2.0, Color("#9C8258"))

		# Ambient swaying pixel kelp stalks along back edge
		var kelp_xs: Array[float] = [-38.0, -24.0, 24.0, 37.0]
		for ki in range(kelp_xs.size()):
			var kx: float = kelp_xs[ki]
			var k_h: int = 12 + (ki % 2) * 5
			for seg in range(k_h):
				var sway: float = sin(clock * 2.4 + float(ki) * 1.3 + float(seg) * 0.35) * (float(seg) * 0.16)
				var kc: Color = Color("#2C9A6E") if seg % 2 == 0 else Color("#48C48C")
				_px(kx + sway, 1.0 - float(seg), 2.0, 1.5, kc)

		# LIVE DONATED AQUARIUM EXHIBITS swimming / glimmering inside the crystal water!
		# 1. river_pearl: glowing open pearl clam on left-center sandbed
		if donated_ids.has("river_pearl"):
			var open_p: float = 0.5 + 0.5 * sin(clock * 2.1)
			var cx_c: float = -27.0
			_px(cx_c - 4.0, -1.0, 9.0, 3.0, Color("#D4B4C6"))
			_px(cx_c - 4.0, -3.0 - open_p * 1.5, 9.0, 2.0, Color("#F2D8E6"))
			var pg: float = 0.78 + 0.22 * sin(clock * 4.2)
			draw_circle(Vector2(cx_c, -2.5), 4.2, Color(1.0, 0.95, 0.80, 0.32 * pg))
			_px(cx_c - 1.0, -3.0, 3.0, 3.0, Color("#FFF7E4"))
			_px(cx_c, -3.0, 1.0, 1.0, Color("#FFFFFF"))

		# 2. rainbow_pebble: iridescent shimmering river gem + circling crystal fish
		if donated_ids.has("rainbow_pebble"):
			var hue: float = fmod(clock * 0.28, 1.0)
			var rc: Color = Color.from_hsv(hue, 0.55, 1.0)
			draw_circle(Vector2(-10.0, -1.0), 5.0, Color(rc.r, rc.g, rc.b, 0.28))
			_px(-13.0, -2.0, 6.0, 4.0, rc)
			_px(-12.0, -3.0, 4.0, 2.0, rc.lightened(0.32))
			# Tiny playful crystal fish swimming around above it
			var fx_1: float = -10.0 + sin(clock * 1.7) * 14.0
			var fy_1: float = -14.0 + cos(clock * 3.4) * 3.0
			var dir_1: float = 1.0 if cos(clock * 1.7) >= 0.0 else -1.0
			_draw_pixel_fish(Vector2(fx_1, fy_1), dir_1, Color("#88E6FF"), Color("#FFF4B8"))

		# 3. sea_shell_pearl: rose-gold spiraled conch shell releasing pearly glints
		if donated_ids.has("sea_shell_pearl"):
			var sx_c: float = 8.0
			_px(sx_c - 4.0, -3.0, 8.0, 5.0, Color("#F4B8D4"))
			_px(sx_c - 2.0, -5.0, 5.0, 2.0, Color("#FFE2F0"))
			_px(sx_c + 2.0, -2.0, 3.0, 3.0, Color("#DC8CB2"))
			var glint_a: float = 0.5 + 0.5 * sin(clock * 4.5 + 1.1)
			_px(sx_c - 1.0, -6.0, 2.0, 2.0, Color(1.0, 0.96, 0.98, glint_a))

		# 4. sea_kelp: lush bioluminescent azure-emerald enchanted sea-kelp plume
		if donated_ids.has("sea_kelp"):
			for strand in range(3):
				var bx: float = 24.0 + float(strand - 1) * 4.0
				for seg in range(18):
					var sw: float = sin(clock * 2.9 + float(strand) + float(seg) * 0.28) * (float(seg) * 0.20)
					var kc: Color = Color("#46E8B4") if (seg % 3 == 0) else Color("#28C294")
					_px(bx + sw, 0.0 - float(seg), 2.0, 1.5, kc)
			# Glowing sea-pollen sparkles
			for sp_i in range(3):
				var sy: float = -6.0 - fmod(clock * 7.0 + float(sp_i) * 6.0, 16.0)
				_px(24.0 + sin(clock * 3.0 + float(sp_i)) * 5.0, sy, 1.5, 1.5, Color("#B8FFEE"))

		# 5. ice_crystal: suspended crystalline prism gently bobbing & casting cyan frost glints
		if donated_ids.has("ice_crystal"):
			var iy: float = -15.0 + sin(clock * 2.2) * 2.5
			var ix: float = 12.0 + cos(clock * 1.1) * 4.0
			draw_circle(Vector2(ix, iy), 6.5, Color(0.62, 0.94, 1.0, 0.26))
			_px(ix - 1.0, iy - 5.0, 3.0, 10.0, Color("#98ECFF"))
			_px(ix - 3.0, iy - 2.0, 7.0, 4.0, Color("#C6F6FF"))
			_px(ix, iy - 3.0, 1.0, 6.0, Color("#FFFFFF"))

		# Ambient living minnows swimming smoothly across the crystal tank
		var fish_count: int = clampi(1 + donated_ids.size(), 1, 4)
		var fish_cols: Array[Color] = [
			Color("#7CEEFF"),
			Color("#FFD878"),
			Color("#FFA8C8"),
			Color("#94F8C4"),
		]
		for fi in range(fish_count):
			var ffi: float = float(fi)
			var spd: float = 0.72 + ffi * 0.21
			var ph: float = ffi * 1.9
			var fx: float = sin(clock * spd + ph) * 33.0
			var fy: float = -21.0 + ffi * 4.5 + sin(clock * 2.4 + ph) * 2.0
			var fdir: float = 1.0 if cos(clock * spd + ph) >= 0.0 else -1.0
			_draw_pixel_fish(Vector2(fx, fy), fdir, fish_cols[fi % fish_cols.size()], Color("#FFFFFF"))

		# Rising translucent pixel air bubbles
		for bi in range(8):
			var fbi: float = float(bi)
			var bp: float = fmod(clock * (0.34 + fmod(fbi * 0.09, 0.22)) + fbi * 0.17, 1.0)
			var bx: float = -36.0 + fmod(fbi * 13.7, 72.0) + sin(clock * 3.0 + fbi) * 1.5
			var by: float = 0.0 - bp * 26.0
			var ba: float = sin(bp * PI) * 0.78
			_px(bx, by, 2.0, 2.0, Color(0.84, 0.99, 1.0, ba))
			_px(bx, by, 1.0, 1.0, Color(1.0, 1.0, 1.0, ba))

		# Glass sheen reflection & brass corner trim
		draw_line(Vector2(-38.0, -23.0), Vector2(-24.0, -9.0), Color(0.92, 1.0, 1.0, 0.22), 2.0)
		draw_line(Vector2(22.0, -23.0), Vector2(34.0, -11.0), Color(0.92, 1.0, 1.0, 0.16), 1.5)
		draw_rect(Rect2(tx0, ty0, tw, th), Color("#D8AC48"), false, 1.2)

		# Lower walnut cabinet & 5 brass status pips
		_px(-49.0, 7.0, 98.0, 14.0, Color("#5E351A"))
		_px(-49.0, 7.0, 98.0, 2.0, Color("#A46D3A"))
		for si in range(5):
			var sx: float = -34.0 + float(si) * 16.0
			var filled: bool = false
			if si < catalog_entries.size():
				filled = donated_ids.has(str(catalog_entries[si].get("id", "")))
			_px(sx, 12.0, 10.0, 5.0, Color("#3E2110"))
			if filled:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color("#66E6FF"))
				_px(sx + 2.0, 13.0, 6.0, 1.0, Color("#E4FCFF"))
			else:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color(0.45, 0.56, 0.62, 0.40))

	func _draw_pixel_fish(pos: Vector2, dir_x: float, body_col: Color, fin_col: Color) -> void:
		var fx: float = floorf(pos.x)
		var fy: float = floorf(pos.y)
		_px(fx - 2.0, fy - 1.0, 5.0, 3.0, body_col)
		_px(fx - 1.0, fy - 2.0, 3.0, 1.0, fin_col)
		# Wagging tail pixel behind swimming direction
		var tail_x: float = fx - 4.0 if dir_x >= 0.0 else fx + 3.0
		_px(tail_x, fy - 1.0, 2.0, 3.0, fin_col)
		# Tiny dark eye
		var eye_x: float = fx + 1.0 if dir_x >= 0.0 else fx - 1.0
		_px(eye_x, fy - 1.0, 1.0, 1.0, Color("#102838"))


class RelicsWingDisplay extends Node2D:
	## South-West Wing: 5 velvet-draped carved walnut pedestals under warm spotlights!
	## Donated gems & ancient burrow relics rest on the pedestals with animated prism sparkle glints.
	const PEDESTAL_OFFSETS: Array[Vector2] = [
		Vector2(-24.0, -12.0),
		Vector2(24.0, -12.0),
		Vector2(-38.0, 10.0),
		Vector2(0.0, 12.0),
		Vector2(38.0, 10.0),
	]

	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var owner_scene: Node2D
	var _icon_sprites: Array[Sprite2D] = []
	var _empty_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for i in range(5):
			var spr := Sprite2D.new()
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.scale = Vector2(0.44, 0.44)
			spr.position = PEDESTAL_OFFSETS[i] + Vector2(0.0, -13.0)
			spr.visible = false
			spr.z_index = 2
			add_child(spr)
			_icon_sprites.append(spr)

		_empty_lbl = PopuhovoTheme.make_label("Ждёт экспонат...", 12, Color(0.95, 0.88, 0.72, 0.85), HORIZONTAL_ALIGNMENT_CENTER, false, false)
		_empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_empty_lbl.scale = Vector2(0.45, 0.45)
		_empty_lbl.position = Vector2(-34.0, 17.5)
		_empty_lbl.custom_minimum_size = Vector2(150.0, 18.0)
		add_child(_empty_lbl)
		refresh_data()

	func refresh_data() -> void:
		var cat: Dictionary = FluffSystem.get_museum_catalog()
		var wdef: Dictionary = cat.get("relics", {}) as Dictionary
		var raw_entries: Array = wdef.get("entries", []) as Array
		catalog_entries.clear()
		for e_v in raw_entries:
			if typeof(e_v) == TYPE_DICTIONARY:
				catalog_entries.append(e_v as Dictionary)
		donated_ids.clear()
		var arr: Array = FluffSystem.museum_donated.get("relics", []) as Array
		for id_v in arr:
			donated_ids.append(str(id_v))
		var prog: Dictionary = FluffSystem.get_museum_wing_progress("relics")
		perk_unlocked = bool(prog.get("perk_unlocked", false))

		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if i < catalog_entries.size():
				var ed: Dictionary = catalog_entries[i]
				var eid: String = str(ed.get("id", ""))
				var is_don: bool = donated_ids.has(eid)
				spr.visible = is_don
				if is_don and owner_scene != null and owner_scene.has_method("resolve_exhibit_texture"):
					var tex: Texture2D = owner_scene.call("resolve_exhibit_texture", eid, str(ed.get("icon", ""))) as Texture2D
					if tex != null:
						spr.texture = tex
						var max_dim: float = maxf(16.0, maxf(tex.get_width(), tex.get_height()))
						var target_s: float = clampf(16.0 / max_dim, 0.25, 1.0)
						spr.scale = Vector2(target_s, target_s)
			else:
				spr.visible = false

		if _empty_lbl != null:
			_empty_lbl.visible = donated_ids.size() < catalog_entries.size()
			if donated_ids.is_empty():
				_empty_lbl.text = "Ждёт экспонат..."
			else:
				_empty_lbl.text = "Свободно постаментов: %d" % maxi(0, catalog_entries.size() - donated_ids.size())
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if spr.visible:
				spr.position = PEDESTAL_OFFSETS[i] + Vector2(0.0, -13.0 + sin(clock * 2.6 + float(i) * 1.1) * 1.1)
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Gallery velvet carpet mat beneath the 5 pedestals
		_px(-54.0, -24.0, 108.0, 50.0, Color("#3E1420"))
		_px(-52.0, -22.0, 104.0, 46.0, Color("#C6963A"))
		_px(-50.0, -20.0, 100.0, 42.0, Color("#6D1B2D"))
		_px(-47.0, -17.0, 94.0, 36.0, Color("#822238"))

		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 3.0)
			draw_rect(Rect2(-52.0, -22.0, 104.0, 46.0), Color(1.0, 0.88, 0.42, 0.24 + 0.16 * gp), false, 2.0)

		# 5 Velvet-draped carved walnut pedestals + downward warm spotlight cones + prism glints
		for i in range(5):
			var p: Vector2 = PEDESTAL_OFFSETS[i]
			var is_don: bool = false
			var pcol := Color("#E6C6FF")
			if i < catalog_entries.size():
				var ed: Dictionary = catalog_entries[i]
				is_don = donated_ids.has(str(ed.get("id", "")))
				pcol = Color(str(ed.get("color", "#e6c6ff")))

			# Warm spotlight cone shining down onto pedestal
			var spot_a: float = 0.18 if is_don else 0.08
			var cone := PackedVector2Array([
				Vector2(p.x - 4.0, p.y - 34.0),
				Vector2(p.x + 4.0, p.y - 34.0),
				Vector2(p.x + 12.0, p.y - 2.0),
				Vector2(p.x - 12.0, p.y - 2.0),
			])
			draw_colored_polygon(cone, Color(1.0, 0.94, 0.68, spot_a))

			# Pedestal shadow & carved walnut column
			_px(p.x - 10.0, p.y + 4.0, 20.0, 5.0, Color(0.12, 0.05, 0.03, 0.34))
			_px(p.x - 9.0, p.y - 5.0, 18.0, 11.0, Color("#3A1D0D"))
			_px(p.x - 8.0, p.y - 4.0, 16.0, 9.0, Color("#6C3E1E"))
			_px(p.x - 6.0, p.y - 2.0, 12.0, 6.0, Color("#563016"))
			# Velvet top drape & golden tassel trim
			_px(p.x - 10.0, p.y - 8.0, 20.0, 5.0, Color("#8F1F36"))
			_px(p.x - 9.0, p.y - 8.0, 18.0, 3.0, Color("#B42C48"))
			_px(p.x - 9.0, p.y - 4.0, 18.0, 1.0, Color("#F2C956"))

			# Tiny brass plate on pedestal front
			_px(p.x - 4.0, p.y + 1.0, 8.0, 2.0, Color("#E4B648") if is_don else Color(0.55, 0.44, 0.28, 0.55))

			if is_don:
				# Radiant gem aura & animated prism sparkle glints!
				var sp: float = 0.5 + 0.5 * sin(clock * 4.4 + float(i) * 1.5)
				draw_circle(p + Vector2(0.0, -13.0), 8.5, Color(pcol.r, pcol.g, pcol.b, 0.20 + 0.14 * sp))
				var gx: float = floorf(p.x + cos(clock * 2.5 + float(i) * 1.9) * 6.5)
				var gy: float = floorf(p.y - 15.0 + sin(clock * 3.1 + float(i) * 1.4) * 4.5)
				var spark_c := Color(1.0, 0.98, 0.88, 0.45 + 0.55 * sp)
				_px(gx, gy - 2.0, 1.0, 5.0, spark_c)
				_px(gx - 2.0, gy, 5.0, 1.0, spark_c)
				# Secondary prism glint
				var gx2: float = floorf(p.x - cos(clock * 2.1 + float(i)) * 5.0)
				var gy2: float = floorf(p.y - 11.0 - sin(clock * 2.8 + float(i)) * 3.5)
				_px(gx2, gy2, 2.0, 2.0, Color(pcol.r, pcol.g, pcol.b, 0.80 * (1.0 - sp * 0.4)))


class TrophiesWingDisplay extends Node2D:
	## South-East Wing: Golden glass royal display cases!
	## Donated festival pies, belyash, diploma, playbill & golden berry gleam proudly
	## inside with floating golden star motes.
	const CASE_OFFSETS: Array[Vector2] = [
		Vector2(-32.0, -10.0),
		Vector2(0.0, -12.0),
		Vector2(32.0, -10.0),
		Vector2(-18.0, 12.0),
		Vector2(18.0, 12.0),
	]

	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var owner_scene: Node2D
	var _icon_sprites: Array[Sprite2D] = []
	var _empty_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for i in range(5):
			var spr := Sprite2D.new()
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.scale = Vector2(0.42, 0.42)
			spr.position = CASE_OFFSETS[i] + Vector2(0.0, -10.0)
			spr.visible = false
			spr.z_index = 2
			add_child(spr)
			_icon_sprites.append(spr)

		_empty_lbl = PopuhovoTheme.make_label("Ждёт экспонат...", 12, Color(0.98, 0.90, 0.68, 0.85), HORIZONTAL_ALIGNMENT_CENTER, false, false)
		_empty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_empty_lbl.scale = Vector2(0.45, 0.45)
		_empty_lbl.position = Vector2(-34.0, 17.5)
		_empty_lbl.custom_minimum_size = Vector2(150.0, 18.0)
		add_child(_empty_lbl)
		refresh_data()

	func refresh_data() -> void:
		var cat: Dictionary = FluffSystem.get_museum_catalog()
		var wdef: Dictionary = cat.get("trophies", {}) as Dictionary
		var raw_entries: Array = wdef.get("entries", []) as Array
		catalog_entries.clear()
		for e_v in raw_entries:
			if typeof(e_v) == TYPE_DICTIONARY:
				catalog_entries.append(e_v as Dictionary)
		donated_ids.clear()
		var arr: Array = FluffSystem.museum_donated.get("trophies", []) as Array
		for id_v in arr:
			donated_ids.append(str(id_v))
		var prog: Dictionary = FluffSystem.get_museum_wing_progress("trophies")
		perk_unlocked = bool(prog.get("perk_unlocked", false))

		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if i < catalog_entries.size():
				var ed: Dictionary = catalog_entries[i]
				var eid: String = str(ed.get("id", ""))
				var is_don: bool = donated_ids.has(eid)
				spr.visible = is_don
				if is_don and owner_scene != null and owner_scene.has_method("resolve_exhibit_texture"):
					var tex: Texture2D = owner_scene.call("resolve_exhibit_texture", eid, str(ed.get("icon", ""))) as Texture2D
					if tex != null:
						spr.texture = tex
						var max_dim: float = maxf(16.0, maxf(tex.get_width(), tex.get_height()))
						var target_s: float = clampf(15.0 / max_dim, 0.25, 1.0)
						spr.scale = Vector2(target_s, target_s)
			else:
				spr.visible = false

		if _empty_lbl != null:
			_empty_lbl.visible = donated_ids.size() < catalog_entries.size()
			if donated_ids.is_empty():
				_empty_lbl.text = "Ждёт экспонат..."
			else:
				_empty_lbl.text = "Свободно витрин: %d" % maxi(0, catalog_entries.size() - donated_ids.size())
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if spr.visible:
				spr.position = CASE_OFFSETS[i] + Vector2(0.0, -10.0 + sin(clock * 2.2 + float(i) * 1.3) * 0.9)
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Royal sapphire-and-gold woven gallery carpet
		_px(-54.0, -24.0, 108.0, 50.0, Color("#1A2346"))
		_px(-52.0, -22.0, 104.0, 46.0, Color("#E4B648"))
		_px(-50.0, -20.0, 100.0, 42.0, Color("#243568"))
		_px(-47.0, -17.0, 94.0, 36.0, Color("#304682"))

		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 3.0)
			draw_rect(Rect2(-52.0, -22.0, 104.0, 46.0), Color(1.0, 0.92, 0.44, 0.28 + 0.16 * gp), false, 2.0)

		# 5 Golden Glass Royal Display Cases
		for i in range(5):
			var c: Vector2 = CASE_OFFSETS[i]
			var is_don: bool = false
			if i < catalog_entries.size():
				is_don = donated_ids.has(str(catalog_entries[i].get("id", "")))

			# Plinth shadow + carved walnut & gold base
			_px(c.x - 11.0, c.y + 4.0, 22.0, 5.0, Color(0.10, 0.06, 0.04, 0.34))
			_px(c.x - 10.0, c.y - 3.0, 20.0, 8.0, Color("#42220E"))
			_px(c.x - 9.0, c.y - 2.0, 18.0, 6.0, Color("#7A4620"))
			_px(c.x - 9.0, c.y - 3.0, 18.0, 2.0, Color("#E6B84C"))
			# Velvet trophy shelf cushion
			_px(c.x - 7.0, c.y - 5.0, 14.0, 2.0, Color("#A4243B"))

			# Illuminated glass vitrine box
			var glass_bg: Color = Color(1.0, 0.92, 0.62, 0.20) if is_don else Color(0.76, 0.86, 0.96, 0.12)
			_px(c.x - 9.0, c.y - 20.0, 18.0, 16.0, glass_bg)
			draw_rect(Rect2(c.x - 9.0, c.y - 20.0, 18.0, 16.0), Color("#E6B84C") if is_don else Color("#A48442"), false, 1.2)
			# Golden crown finial at top of display case
			_px(c.x - 5.0, c.y - 22.0, 10.0, 2.0, Color("#DFB042"))
			_px(c.x - 1.0, c.y - 24.0, 2.0, 2.0, Color("#FFF4B2"))
			# Subtle diagonal glass sheen
			draw_line(Vector2(c.x - 7.0, c.y - 18.0), Vector2(c.x - 2.0, c.y - 13.0), Color(1.0, 1.0, 1.0, 0.26), 1.0)

			if is_don:
				# Floating golden star motes rising around the royal trophy case!
				for mi in range(3):
					var fm: float = float(mi)
					var mp: float = fmod(clock * 0.45 + fm * 0.33 + float(i) * 0.19, 1.0)
					var mx: float = floorf(c.x - 6.0 + fm * 6.0 + sin(clock * 3.0 + fm + float(i)) * 2.0)
					var my: float = floorf(c.y - 6.0 - mp * 18.0)
					var ma: float = sin(mp * PI) * 0.92
					_px(mx, my, 1.5, 1.5, Color(1.0, 0.93, 0.48, ma))
				# Warm golden trophy backlight glow
				var gl: float = 0.5 + 0.5 * sin(clock * 3.2 + float(i) * 1.4)
				draw_circle(c + Vector2(0.0, -11.0), 8.0, Color(1.0, 0.88, 0.36, 0.16 + 0.10 * gl))


class MuseumAtmosphereLayer extends Node2D:
	## Soft colored light pool from the Stained-Glass Rosette Window & gently drifting dust motes.
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()
		var pulse: float = 0.88 + 0.12 * sin(clock * 1.3)
		# Stained-glass rosette light pool spilling across Curator's Desk & carpet
		var pool_col: Color = Color(0.46, 0.68, 1.0, 0.10 * pulse) if is_night else Color(1.0, 0.90, 0.56, 0.13 * pulse)
		var ray := PackedVector2Array([
			Vector2(248.0, 68.0),
			Vector2(292.0, 68.0),
			Vector2(320.0, 148.0),
			Vector2(220.0, 148.0),
		])
		draw_colored_polygon(ray, pool_col)

		# Delicate golden museum dust motes floating softly through the warm air
		for i in range(18):
			var fi: float = float(i)
			var mx: float = 52.0 + fmod(fi * 51.3 + clock * (2.2 + float(i % 3) * 0.9), 436.0)
			var my: float = 96.0 + float((i * 37) % 192) + sin(clock * 1.4 + fi) * 3.0
			var ma: float = (0.26 + 0.24 * sin(clock * 2.2 + fi * 1.5)) * (0.65 if is_night else 1.0)
			draw_rect(Rect2(floorf(mx), floorf(my), 1.5, 1.5), Color(1.0, 0.95, 0.68, ma))


class CuratorDeskInteractable extends Node2D:
	var owner_scene: Node2D

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		var donatable: int = FluffSystem.get_museum_donatable_entries().size()
		if donatable > 0:
			return "[E] Стойка куратора — сдать экспонаты и награды ★ (+%d)" % donatable
		return "[E] Стойка куратора — сдать экспонаты и награды"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.65, CURATOR_DESK_POS)
		AudioSystem.play_page_turn()
		if owner_scene != null and owner_scene.has_method("_spawn_sparkle_burst"):
			owner_scene.call("_spawn_sparkle_burst", CURATOR_DESK_POS + Vector2(0.0, -10.0), Color(1.0, 0.90, 0.44, 0.95))
		EventBus.museum_donate_requested.emit()


class WingPlaqueInteractable extends Node2D:
	var wing_id: String = "terrarium"
	var wing_title: String = ""
	var owner_scene: Node2D

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 24.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		var prog: Dictionary = FluffSystem.get_museum_wing_progress(wing_id)
		var d_cnt: int = int(prog.get("donated", 0))
		var t_cnt: int = int(prog.get("total", 5))
		var star: String = " ★" if bool(prog.get("perk_unlocked", false)) else ""
		return "[E] Осмотреть зал «%s» (%d/%d)%s" % [wing_title, d_cnt, t_cnt, star]

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("study", 0.65, global_position + Vector2(0.0, -24.0))
		AudioSystem.play_story_chime()
		var toast_txt: String = str(owner_scene.call("format_wing_status_toast", wing_id)) if (owner_scene != null and owner_scene.has_method("format_wing_status_toast")) else wing_title
		EventBus.toast_message.emit(toast_txt)
		if owner_scene != null and owner_scene.has_method("_spawn_sparkle_burst"):
			var burst_col: Color = Color(0.68, 0.96, 0.78, 0.95)
			if wing_id == "aquarium":
				burst_col = Color(0.58, 0.92, 1.0, 0.95)
			elif wing_id == "relics":
				burst_col = Color(0.86, 0.72, 1.0, 0.95)
			elif wing_id == "trophies":
				burst_col = Color(1.0, 0.88, 0.42, 0.95)
			owner_scene.call("_spawn_sparkle_burst", global_position + Vector2(0.0, -24.0), burst_col)


class MuseumExitInteractable extends Node2D:
	var owner_scene: Node2D

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 22.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "[E] Выйти в деревню Попухово"

	func interact(_p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("request_exit_to_village"):
			owner_scene.call("request_exit_to_village")


class MuseumVisitorReactionFx extends Node2D:
	## Cute pixel-art floating heart or golden star emitted when a Popushok visitor admires a wing!
	var is_heart: bool = true
	var _t: float = 0.0
	const DURATION: float = 1.65

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 14

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		var p: float = clampf(_t / DURATION, 0.0, 1.0)
		var alpha: float = sin(p * PI) * 0.96
		var cx: float = floorf(sin(_t * 4.2) * 2.4)
		var cy: float = floorf(-18.0 - p * 16.0)
		if is_heart:
			var col := Color(1.0, 0.48, 0.68, alpha)
			_px(cx - 2.0, cy - 1.0, 2.0, 1.0, col)
			_px(cx + 1.0, cy - 1.0, 2.0, 1.0, col)
			_px(cx - 2.0, cy, 5.0, 1.0, col)
			_px(cx - 1.0, cy + 1.0, 3.0, 1.0, col)
			_px(cx, cy + 2.0, 1.0, 1.0, col)
		else:
			var col := Color(1.0, 0.90, 0.42, alpha)
			var hi := Color(1.0, 0.99, 0.84, alpha)
			_px(cx, cy - 2.0, 1.0, 5.0, col)
			_px(cx - 2.0, cy, 5.0, 1.0, col)
			_px(cx - 1.0, cy - 1.0, 3.0, 3.0, col)
			_px(cx, cy, 1.0, 1.0, hi)


class MuseumVisitorNpc extends Node2D:
	## Friendly Popushok visitor slowly strolling between the 4 exhibition wings,
	## pausing to admire exhibits, and showing cute floating pixel hearts & stars.
	var species_id: String = "mint_popuh"
	var display_name: String = "Мятный"
	var waypoints: Array[Dictionary] = []
	var stroll_speed: float = 24.0
	var owner_scene: Node2D

	var visual: PopushokVisual
	var _wp_idx: int = 0
	var _pause_timer: float = 2.0
	var _react_timer: float = 1.1
	var _interact_cd: float = 0.0

	func _ready() -> void:
		visual = PopushokVisual.new()
		visual.species_id = species_id
		add_child(visual)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 17.0
		col.shape = shape
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)
		if waypoints.is_empty():
			return

		var wp: Dictionary = waypoints[_wp_idx]
		var target_pos: Vector2 = wp.get("pos", position) as Vector2
		var to_target: Vector2 = target_pos - position
		var dist: float = to_target.length()

		if dist > 2.5:
			var step: Vector2 = to_target.normalized() * minf(dist, stroll_speed * delta)
			position += step
			if visual != null:
				visual.is_moving = true
				visual.set_move_vector(to_target.normalized() * stroll_speed)
				if absf(to_target.x) > 1.0:
					visual.set_facing(to_target.x)
		else:
			if visual != null:
				visual.is_moving = false
				visual.set_move_vector(Vector2.ZERO)
				var look_x: float = float(wp.get("look_x", 0.0))
				if absf(look_x) > 0.1:
					visual.set_facing(look_x)
			_pause_timer -= delta
			_react_timer -= delta
			if _react_timer <= 0.0:
				var wing_id: String = str(wp.get("wing_id", ""))
				var wing_cnt: int = 0
				if not wing_id.is_empty():
					wing_cnt = int(FluffSystem.get_museum_wing_progress(wing_id).get("donated", 0))
				var fx := MuseumVisitorReactionFx.new()
				fx.is_heart = (wing_cnt == 0 and (_wp_idx % 2 == 0)) or (wing_cnt > 0 and (_wp_idx % 2 == 1))
				add_child(fx)
				_react_timer = 2.1 if wing_cnt > 0 else 3.2
			if _pause_timer <= 0.0:
				_wp_idx = (_wp_idx + 1) % waypoints.size()
				_pause_timer = 3.0 + float(_wp_idx % 3) * 0.65
				_react_timer = 0.85

	func get_prompt() -> String:
		return "[E] Поболтать с гостем: %s ♥" % display_name

	func interact(p: Node) -> void:
		if _interact_cd > 0.0:
			return
		_interact_cd = 0.45
		if p is Node2D and visual != null:
			visual.set_facing((p as Node2D).global_position.x - global_position.x)
			visual.play_action("greet", 0.85, (p as Node2D).global_position.x - global_position.x)
		AudioSystem.play_chirp(species_id)
		var fx := MuseumVisitorReactionFx.new()
		fx.is_heart = true
		add_child(fx)
		var counts: Dictionary = FluffSystem.get_museum_total_counts()
		var d_tot: int = int(counts.get("donated", 0))
		if d_tot <= 0:
			EventBus.toast_message.emit("%s: «Зал Чудес такой красивый! Скорее бы увидеть первые экспонаты!»" % display_name)
		elif d_tot < 10:
			EventBus.toast_message.emit("%s: «Ого, уже %d экспонатов в Зале Чудес! Светлячки и витрины завораживают!»" % [display_name, d_tot])
		else:
			EventBus.toast_message.emit("%s: «Настоящее королевское чудо — %d / 20 сокровищ! Всей деревней ходим любоваться!»" % [display_name, d_tot])


# ==============================================================================
# LIFECYCLE & PUBLIC API
# ==============================================================================

func setup_museum(p_return_pos: Vector2 = Vector2.ZERO) -> void:
	if p_return_pos != Vector2.ZERO:
		return_pos = p_return_pos
	if is_inside_tree():
		AudioSystem.set_zone("interior")
		refresh_all_exhibits(false)


func get_return_pos() -> Vector2:
	return return_pos


func request_exit_to_village() -> void:
	if _exiting:
		return
	_exiting = true
	EventBus.interact_prompt_changed.emit("")
	AudioSystem.play_ui_click()
	AudioSystem.set_zone("village")
	EventBus.museum_exit_requested.emit()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioSystem.set_zone("interior")
	EventBus.zone_changed.emit("museum_interior")

	_backdrop = MuseumHallBackdrop.new()
	_backdrop.name = "MuseumHallBackdrop"
	_backdrop.z_index = -20
	add_child(_backdrop)

	_ysort = Node2D.new()
	_ysort.name = "MuseumYSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_atmosphere = MuseumAtmosphereLayer.new()
	_atmosphere.name = "MuseumAtmosphere"
	_atmosphere.z_index = 12
	add_child(_atmosphere)

	_build_room_collisions()
	_build_hall_decor_and_banner()
	_build_curator_desk()
	_build_four_exhibition_wings()
	_build_exit_door()
	_spawn_living_visitors()
	_spawn_player_and_camera()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.museum_updated.connect(_on_museum_updated)
	EventBus.item_collected.connect(_on_item_collected)
	EventBus.game_loaded.connect(_on_game_loaded)

	_snapshot_wing_counts()
	refresh_all_exhibits(false)
	_update_lighting()

	var tot: Dictionary = FluffSystem.get_museum_total_counts()
	EventBus.toast_message.emit(
		"Зал Чудес Попухово · Коллекция: %d / %d экспонатов ★" % [int(tot.get("donated", 0)), int(tot.get("total", 20))]
	)


func _exit_tree() -> void:
	if AudioSystem.get_current_zone() == "interior":
		AudioSystem.set_zone("village")
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.museum_updated.is_connected(_on_museum_updated):
		EventBus.museum_updated.disconnect(_on_museum_updated)
	if EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.disconnect(_on_item_collected)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)


# ==============================================================================
# SCENE CONSTRUCTION
# ==============================================================================

func _build_room_collisions() -> void:
	# Perimeter & exhibit furniture collisions on layer 9 (bits 1 + 8) so walking and
	# flying both stay smoothly inside the museum hall while walking freely around all 4 wings.
	var bounds := StaticBody2D.new()
	bounds.name = "MuseumBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		Rect2(16.0, 16.0, 508.0, 72.0),   # North wall
		Rect2(16.0, 84.0, 18.0, 236.0),   # West wall
		Rect2(506.0, 84.0, 18.0, 236.0),  # East wall
		Rect2(16.0, 304.0, 230.0, 22.0),  # South-West wall
		Rect2(294.0, 304.0, 230.0, 22.0), # South-East wall
		Rect2(236.0, 304.0, 10.0, 24.0),  # South Arch West jamb
		Rect2(294.0, 304.0, 10.0, 24.0),  # South Arch East jamb
		Rect2(242.0, 322.0, 56.0, 12.0),  # South Arch outer stopper
		# Curator's Desk compact footprint (allows walking close in front at y=114)
		Rect2(238.0, 86.0, 64.0, 18.0),
		# 4 Physical Exhibition Wing footprints (ample walkable corridors all around!)
		Rect2(66.0, 114.0, 92.0, 34.0),   # NW Terrarium
		Rect2(382.0, 114.0, 92.0, 34.0),  # NE Aquarium
		Rect2(64.0, 224.0, 96.0, 34.0),   # SW Relics Gallery
		Rect2(380.0, 224.0, 96.0, 34.0),  # SE Royal Trophies
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_hall_decor_and_banner() -> void:
	# Cozy wooden bookshelves flanking the Stained-Glass Rosette Window
	var shelf_tex: Texture2D = load_texture_safe(PATH_CASTLE_BOOKSHELF)
	if shelf_tex != null:
		for s_info: Array in [
			[Vector2(212.0, 88.0), false],
			[Vector2(328.0, 88.0), true],
		]:
			var holder := Node2D.new()
			holder.position = s_info[0] as Vector2
			_ysort.add_child(holder)
			var sh := PropShadowOval.new()
			sh.rx = 16.0
			sh.ry = 4.5
			holder.add_child(sh)
			var spr := Sprite2D.new()
			spr.texture = shelf_tex
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.scale = Vector2(0.56, 0.56)
			spr.flip_h = bool(s_info[1])
			spr.position = Vector2(0.0, -16.0)
			holder.add_child(spr)

	# Lush potted ferns tucked into the 4 corners of the museum hall
	var fern_tex: Texture2D = load_texture_safe(PATH_POTTED_FERN)
	if fern_tex != null:
		for fp: Vector2 in [
			Vector2(48.0, 98.0),
			Vector2(492.0, 98.0),
			Vector2(48.0, 294.0),
			Vector2(492.0, 294.0),
		]:
			var fnode := Node2D.new()
			fnode.position = fp
			_ysort.add_child(fnode)
			var fsh := PropShadowOval.new()
			fsh.rx = 10.0
			fsh.ry = 3.5
			fnode.add_child(fsh)
			var fspr := Sprite2D.new()
			fspr.texture = fern_tex
			fspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			fspr.scale = Vector2(0.54, 0.54)
			fspr.position = Vector2(0.0, -10.0)
			fnode.add_child(fspr)

	# Warm antique standing lamps flanking the South Exit Archway
	var lamp_tex: Texture2D = load_texture_safe(PATH_GLOW_LAMP)
	var cand_tex: Texture2D = load_texture_safe(PATH_CANDELABRA)
	var use_lamp: Texture2D = cand_tex if cand_tex != null else lamp_tex
	if use_lamp != null:
		for lp: Vector2 in [Vector2(226.0, 294.0), Vector2(314.0, 294.0)]:
			var lnode := Node2D.new()
			lnode.position = lp
			_ysort.add_child(lnode)
			var lsh := PropShadowOval.new()
			lsh.rx = 8.0
			lsh.ry = 3.0
			lnode.add_child(lsh)
			var lspr := Sprite2D.new()
			lspr.texture = use_lamp
			lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			lspr.scale = Vector2(0.56, 0.56)
			lspr.position = Vector2(0.0, -14.0)
			lnode.add_child(lspr)

	# HiDPI-crisp Museum Title Crest Pill mounted neatly along top north cornice
	var pill := PanelContainer.new()
	pill.name = "MuseumHeaderPill"
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.z_index = 6
	pill.scale = Vector2(0.5, 0.5)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.24, 0.11, 0.08, 0.92)
	sb.border_color = Color("#E8BC52")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = TEX_STAR_TROPHY
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label("Зал Чудес:", 15, Color("#FFF4CE"), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(title_lbl)

	_hall_counter_lbl = PopuhovoTheme.make_label("0 / 20", 15, Color("#F9D85E"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_hall_counter_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_hall_counter_lbl)

	add_child(pill)
	var psz: Vector2 = pill.get_combined_minimum_size()
	pill.size = psz
	pill.position = Vector2(ROOM_W * 0.5 - psz.x * 0.25, 22.0)


func _build_curator_desk() -> void:
	var larn := CuratorLarnFigure.new()
	larn.name = "CuratorLarn"
	larn.position = Vector2(270.0, 92.0)
	_ysort.add_child(larn)

	var desk := CuratorDeskProp.new()
	desk.name = "CuratorDesk"
	desk.position = CURATOR_DESK_POS
	_ysort.add_child(desk)

	_curator_alert = CuratorAlertStar.new()
	_curator_alert.name = "CuratorAlertStar"
	_curator_alert.position = Vector2(270.0, 58.0)
	_curator_alert.z_index = 15
	add_child(_curator_alert)

	_curator_desk_interact = CuratorDeskInteractable.new()
	_curator_desk_interact.name = "CuratorDeskInteractable"
	_curator_desk_interact.owner_scene = self
	_curator_desk_interact.position = CURATOR_INTERACT_POS
	add_child(_curator_desk_interact)


func _build_four_exhibition_wings() -> void:
	_terrarium_wing = TerrariumWingDisplay.new()
	_terrarium_wing.name = "WingTerrarium"
	_terrarium_wing.position = TERRARIUM_CENTER
	_ysort.add_child(_terrarium_wing)

	_aquarium_wing = AquariumWingDisplay.new()
	_aquarium_wing.name = "WingAquarium"
	_aquarium_wing.position = AQUARIUM_CENTER
	_ysort.add_child(_aquarium_wing)

	_relics_wing = RelicsWingDisplay.new()
	_relics_wing.name = "WingRelics"
	_relics_wing.owner_scene = self
	_relics_wing.position = RELICS_CENTER
	_ysort.add_child(_relics_wing)

	_trophies_wing = TrophiesWingDisplay.new()
	_trophies_wing.name = "WingTrophies"
	_trophies_wing.owner_scene = self
	_trophies_wing.position = TROPHIES_CENTER
	_ysort.add_child(_trophies_wing)

	var cat: Dictionary = FluffSystem.get_museum_catalog()
	var plaque_defs: Array[Dictionary] = [
		{"id": "terrarium", "pos": Vector2(112.0, 166.0), "short": "Террариум"},
		{"id": "aquarium", "pos": Vector2(428.0, 166.0), "short": "Аквариум"},
		{"id": "relics", "pos": Vector2(112.0, 276.0), "short": "Самоцветы"},
		{"id": "trophies", "pos": Vector2(428.0, 276.0), "short": "Награды"},
	]
	_wing_plaques.clear()
	for pdef: Dictionary in plaque_defs:
		var wid: String = str(pdef.get("id", ""))
		var wpos: Vector2 = pdef.get("pos", Vector2.ZERO) as Vector2
		var wcat: Dictionary = cat.get(wid, {}) as Dictionary
		var wtitle: String = str(wcat.get("title", str(pdef.get("short", wid))))

		var plaque := WingPlaqueInteractable.new()
		plaque.name = "Plaque_%s" % wid
		plaque.wing_id = wid
		plaque.wing_title = wtitle
		plaque.owner_scene = self
		plaque.position = wpos
		add_child(plaque)
		_wing_plaques[wid] = plaque

		# Compact brass wing nameplate right beneath each exhibition wing
		var sign_panel := PanelContainer.new()
		sign_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_panel.z_index = 4
		sign_panel.scale = Vector2(0.45, 0.45)
		var ssb := StyleBoxFlat.new()
		ssb.bg_color = Color(0.22, 0.11, 0.06, 0.88)
		ssb.border_color = Color("#DFB24C")
		ssb.set_border_width_all(2)
		ssb.set_corner_radius_all(5)
		ssb.content_margin_left = 8
		ssb.content_margin_right = 8
		ssb.content_margin_top = 1
		ssb.content_margin_bottom = 2
		sign_panel.add_theme_stylebox_override("panel", ssb)

		var slbl := PopuhovoTheme.make_label(str(pdef.get("short", wid)), 15, Color("#FFF6DE"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_panel.add_child(slbl)
		add_child(sign_panel)
		var ssz: Vector2 = sign_panel.get_combined_minimum_size()
		sign_panel.size = ssz
		sign_panel.position = Vector2(wpos.x - ssz.x * 0.225, wpos.y - 8.0)


func _build_exit_door() -> void:
	_exit_interact = MuseumExitInteractable.new()
	_exit_interact.name = "MuseumExitDoor"
	_exit_interact.owner_scene = self
	_exit_interact.position = EXIT_DOOR_POS
	add_child(_exit_interact)


func _spawn_living_visitors() -> void:
	_visitors.clear()

	# Visitor 1: Mint Popushok strolling clockwise across all 4 exhibition wings
	var v1 := MuseumVisitorNpc.new()
	v1.name = "Visitor_mint_popuh"
	v1.species_id = "mint_popuh"
	v1.display_name = "Мятный"
	v1.owner_scene = self
	v1.stroll_speed = 23.0
	v1.position = Vector2(188.0, 174.0)
	v1.waypoints = [
		{"pos": Vector2(138.0, 174.0), "look_x": -1.0, "wing_id": "terrarium"},
		{"pos": Vector2(228.0, 146.0), "look_x": 1.0, "wing_id": ""},
		{"pos": Vector2(364.0, 174.0), "look_x": 1.0, "wing_id": "aquarium"},
		{"pos": Vector2(364.0, 272.0), "look_x": 1.0, "wing_id": "trophies"},
		{"pos": Vector2(174.0, 272.0), "look_x": -1.0, "wing_id": "relics"},
	]
	_ysort.add_child(v1)
	_visitors.append(v1)

	# Visitor 2: Snezhinka strolling counter-clockwise admiring exhibits
	var v2 := MuseumVisitorNpc.new()
	v2.name = "Visitor_snezhik"
	v2.species_id = "snezhik"
	v2.display_name = "Снежинка"
	v2.owner_scene = self
	v2.stroll_speed = 25.0
	v2.position = Vector2(354.0, 198.0)
	v2.waypoints = [
		{"pos": Vector2(404.0, 174.0), "look_x": 1.0, "wing_id": "aquarium"},
		{"pos": Vector2(312.0, 146.0), "look_x": -1.0, "wing_id": ""},
		{"pos": Vector2(154.0, 192.0), "look_x": -1.0, "wing_id": "terrarium"},
		{"pos": Vector2(154.0, 286.0), "look_x": -1.0, "wing_id": "relics"},
		{"pos": Vector2(404.0, 286.0), "look_x": 1.0, "wing_id": "trophies"},
	]
	_ysort.add_child(v2)
	_visitors.append(v2)


func _spawn_player_and_camera() -> void:
	var p_script: Script = load(PLAYER_SCRIPT_PATH) as Script
	if p_script != null:
		var p_inst: Variant = p_script.new()
		if p_inst is PlayerPopushok:
			player = p_inst as PlayerPopushok
	if player == null:
		player = PlayerPopushok.new()
	player.name = "MuseumPlayerPopushok"
	player.indoor_mode = true
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "MuseumCamera"
	_cam.position = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
	_cam.position_smoothing_enabled = false
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)


# ==============================================================================
# LIVE REFRESH, CAMERA, INPUT & LIGHTING
# ==============================================================================

func _snapshot_wing_counts() -> void:
	_prev_donated_counts.clear()
	for wid: String in ["terrarium", "aquarium", "relics", "trophies"]:
		var prog: Dictionary = FluffSystem.get_museum_wing_progress(wid)
		_prev_donated_counts[wid] = int(prog.get("donated", 0))


func refresh_all_exhibits(celebrate_new: bool = false) -> void:
	if _terrarium_wing != null:
		_terrarium_wing.refresh_data()
	if _aquarium_wing != null:
		_aquarium_wing.refresh_data()
	if _relics_wing != null:
		_relics_wing.refresh_data()
	if _trophies_wing != null:
		_trophies_wing.refresh_data()

	if _curator_alert != null:
		_curator_alert.set_count(FluffSystem.get_museum_donatable_entries().size())

	var tot: Dictionary = FluffSystem.get_museum_total_counts()
	var d_tot: int = int(tot.get("donated", 0))
	var t_tot: int = int(tot.get("total", 20))
	if _hall_counter_lbl != null:
		if d_tot >= t_tot and t_tot > 0:
			_hall_counter_lbl.text = "%d / %d ★" % [d_tot, t_tot]
			_hall_counter_lbl.add_theme_color_override("font_color", Color("#98F5A8"))
		else:
			_hall_counter_lbl.text = "%d / %d" % [d_tot, t_tot]
			_hall_counter_lbl.add_theme_color_override("font_color", Color("#F9D85E"))

	if celebrate_new:
		var wing_centers: Dictionary = {
			"terrarium": TERRARIUM_CENTER,
			"aquarium": AQUARIUM_CENTER,
			"relics": RELICS_CENTER,
			"trophies": TROPHIES_CENTER,
		}
		var any_added: bool = false
		for wid: String in ["terrarium", "aquarium", "relics", "trophies"]:
			var now_cnt: int = int(FluffSystem.get_museum_wing_progress(wid).get("donated", 0))
			var old_cnt: int = int(_prev_donated_counts.get(wid, 0))
			if now_cnt > old_cnt:
				any_added = true
				var wc: Vector2 = wing_centers.get(wid, CURATOR_DESK_POS) as Vector2
				_spawn_sparkle_burst(wc + Vector2(0.0, -10.0), Color(1.0, 0.92, 0.46, 0.96))
		if any_added:
			_spawn_sparkle_burst(CURATOR_DESK_POS + Vector2(0.0, -14.0), Color(1.0, 0.96, 0.64, 0.96))
	_snapshot_wing_counts()

	if player != null and is_instance_valid(player) and player.has_method("_refresh_prompt"):
		player.call("_refresh_prompt")


func _on_museum_updated() -> void:
	refresh_all_exhibits(true)


func _on_item_collected(_item_id: String, _amount: int) -> void:
	if _curator_alert != null:
		_curator_alert.set_count(FluffSystem.get_museum_donatable_entries().size())


func _on_game_loaded() -> void:
	refresh_all_exhibits(false)


func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta(delta_val: float) -> void:
	_apply_zoom(_zoom_level + delta_val)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var min_z: float = 1.75
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = clampf(minf(vp_size.x / (ROOM_W + 90.0), vp_size.y / (ROOM_H + 64.0)), 1.55, 2.35)
	_zoom_level = clampf(target_zoom, min_z, 3.4)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_update_camera_position(1.0)


func _update_camera_position(lerp_weight: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var half_w: float = (vp_size.x * 0.5) / maxf(0.5, _zoom_level)
	var half_h: float = (vp_size.y * 0.5) / maxf(0.5, _zoom_level)
	var target: Vector2 = player.global_position if (player != null and is_instance_valid(player)) else Vector2(ROOM_W * 0.5, ROOM_H * 0.5)

	var cx: float = ROOM_W * 0.5
	if half_w < ROOM_W * 0.49:
		cx = clampf(target.x, half_w - 16.0, ROOM_W - half_w + 16.0)

	var cy: float = ROOM_H * 0.5
	if half_h < ROOM_H * 0.49:
		cy = clampf(target.y, half_h - 14.0, ROOM_H - half_h + 14.0)

	var goal := Vector2(cx, cy)
	if lerp_weight >= 0.99:
		_cam.position = goal
	else:
		_cam.position = _cam.position.lerp(goal, lerp_weight)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.16)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.16)
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				var world_pos: Vector2 = get_global_mouse_position()
				if _try_click_interact(world_pos):
					get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.16)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.16)


func _try_click_interact(world_pos: Vector2) -> bool:
	if Rect2(232.0, 56.0, 76.0, 62.0).has_point(world_pos):
		if _curator_desk_interact != null:
			_curator_desk_interact.interact(player)
		return true

	var wing_rects: Dictionary = {
		"terrarium": Rect2(60.0, 96.0, 104.0, 76.0),
		"aquarium": Rect2(376.0, 96.0, 104.0, 76.0),
		"relics": Rect2(58.0, 212.0, 108.0, 72.0),
		"trophies": Rect2(374.0, 212.0, 108.0, 72.0),
	}
	for wid_v in wing_rects.keys():
		var wid: String = str(wid_v)
		var r: Rect2 = wing_rects[wid] as Rect2
		if r.has_point(world_pos):
			var plaque_v: Variant = _wing_plaques.get(wid, null)
			if plaque_v is WingPlaqueInteractable:
				(plaque_v as WingPlaqueInteractable).interact(player)
				return true

	if Rect2(240.0, 294.0, 60.0, 38.0).has_point(world_pos):
		request_exit_to_village()
		return true

	return false


func _spawn_sparkle_burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = 16
	p.lifetime = 0.78
	p.direction = Vector2.UP
	p.spread = 165.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 32.0
	p.gravity = Vector2(0.0, 12.0)
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.4
	p.color = col
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 1.0
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()


func _process(delta: float) -> void:
	_clock += delta
	if _backdrop != null:
		_backdrop.clock = _clock
		_backdrop.queue_redraw()
	if _atmosphere != null:
		_atmosphere.clock = _clock
		_atmosphere.queue_redraw()
	_update_camera_position(minf(1.0, delta * 9.0))
	_update_lighting()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp: Vector2 = get_viewport().get_canvas_transform() * world_pos
	return vp / maxf(0.5, _zoom_level)


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var is_night: bool = TimeSystem.is_night()
	var night_mix: float = 0.14 if is_night else 0.0
	var virtual_res: Vector2 = get_viewport_rect().size / maxf(0.5, _zoom_level)
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick: float = 0.94 + 0.06 * sin(_clock * 4.5)
	var warm_sconce := Vector4(1.0, 0.85, 0.46, 1.0)
	var rosette_col := Vector4(0.66, 0.84, 1.0, 1.0) if is_night else Vector4(1.0, 0.94, 0.72, 1.0)
	var lights: Array[Array] = [
		[Vector2(270.0, 68.0), 120.0, 0.92, rosette_col],
		[Vector2(76.0, 50.0), 76.0, 0.86 * flick, warm_sconce],
		[Vector2(158.0, 50.0), 76.0, 0.86 * flick, warm_sconce],
		[Vector2(382.0, 50.0), 76.0, 0.86 * flick, warm_sconce],
		[Vector2(464.0, 50.0), 76.0, 0.86 * flick, warm_sconce],
		[TERRARIUM_CENTER, 98.0, 0.82, Vector4(0.72, 1.0, 0.78, 1.0)],
		[AQUARIUM_CENTER, 102.0, 0.86, Vector4(0.52, 0.92, 1.0, 1.0)],
		[RELICS_CENTER, 96.0, 0.84, Vector4(1.0, 0.86, 0.66, 1.0)],
		[TROPHIES_CENTER, 98.0, 0.86, Vector4(1.0, 0.92, 0.56, 1.0)],
		[Vector2(270.0, 196.0), 155.0, 0.74, Vector4(1.0, 0.92, 0.74, 1.0)],
		[Vector2(270.0, 304.0), 86.0, 0.78, warm_sconce],
	]

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < lights.size():
			var item: Array = lights[i]
			var vp: Vector2 = _world_to_virtual(item[0] as Vector2)
			pos_rad.append(Vector4(vp.x, vp.y, float(item[1]), float(item[2])))
			cols.append(item[3] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", lights.size())
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
