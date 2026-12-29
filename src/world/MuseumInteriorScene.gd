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
const PATH_HALL_BG: String = "res://assets/original/interior/museum_hall_bg.png"
const PATH_ARCH_OVERLAY: String = "res://assets/original/interior/museum_arch_overlay.png"
const PATH_TERRARIUM_BACK: String = "res://assets/original/interior/museum_terrarium_back.png"
const PATH_TERRARIUM_FRONT: String = "res://assets/original/interior/museum_terrarium_front.png"
const PATH_AQUARIUM_BACK: String = "res://assets/original/interior/museum_aquarium_back.png"
const PATH_AQUARIUM_FRONT: String = "res://assets/original/interior/museum_aquarium_front.png"
const PATH_PEDESTAL_RELIC: String = "res://assets/original/interior/museum_pedestal_relic.png"
const PATH_CASE_TROPHY_BASE: String = "res://assets/original/interior/museum_case_trophy_base.png"
const PATH_CASE_TROPHY_GLASS: String = "res://assets/original/interior/museum_case_trophy_glass.png"
const PATH_CURATOR_DESK: String = "res://assets/original/interior/museum_curator_desk.png"

const CURATOR_DESK_POS: Vector2 = Vector2(270.0, 98.0)
const CURATOR_INTERACT_POS: Vector2 = Vector2(270.0, 118.0)
const PLAYER_SPAWN_POS: Vector2 = Vector2(270.0, 218.0)
const EXIT_DOOR_POS: Vector2 = Vector2(270.0, 286.0)
const EXIT_WALKOUT_Y: float = 290.0

const TERRARIUM_CENTER: Vector2 = Vector2(130.0, 136.0)
const AQUARIUM_CENTER: Vector2 = Vector2(410.0, 136.0)
const RELICS_CENTER: Vector2 = Vector2(130.0, 234.0)
const TROPHIES_CENTER: Vector2 = Vector2(410.0, 234.0)

const EXHIBIT_ICON_FALLBACKS: Dictionary = {
	"moon_moth": "res://assets/original/ui/moth_luna_moth.png",
	"amber_firefly": "res://assets/original/ui/moth_amber_firefly.png",
	"berry_moth": "res://assets/original/ui/moth_berry_moth.png",
	"frost_moth": "res://assets/original/ui/moth_crystal_moth.png",
	"marsh_lantern_fly": "res://assets/original/ui/moth_marsh_wisp_moth.png",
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
var _zoom_level: float = 2.40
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
var _wing_sign_labels: Dictionary = {}  # wing_id -> {"panel": PanelContainer, "lbl": Label, "short": String, "pos": Vector2}
var _visitors: Array[MuseumVisitorNpc] = []
var _header_layer: CanvasLayer
var _header_pill: PanelContainer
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


static func load_texture_fresh(path: String) -> Texture2D:
	## Prefers the live PNG on disk when running unpacked so updated 2x art never renders
	## from a stale .godot/imported .ctex cache, falling back to ResourceLoader in exports.
	if path.is_empty():
		return null
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return load_texture_safe(path)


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


class MuseumSurroundBackdrop extends Node2D:
	## Seamless outer surround matching the dark navy-slate canvas margin (#191D28) of museum_hall_bg.png.
	func _draw() -> void:
		draw_rect(Rect2(-400.0, -300.0, ROOM_W + 800.0, ROOM_H + 600.0), Color("#191D28"))


class MuseumHallBackdrop extends Node2D:
	## Live stained-glass window shimmer, flickering gilded wall-sconce candlelight halos,
	## and nighttime moonlight threshold tint aligned to the bespoke 1080x680 Grand Hall art.
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()

		# 1. Soft live shimmer on central stained-glass rosette & flanking arched windows
		var win_pulse: float = 0.85 + 0.15 * sin(clock * 2.1)
		var rose_col: Color = Color(0.54, 0.78, 1.0, 0.20 * win_pulse) if is_night else Color(1.0, 0.92, 0.56, 0.15 * win_pulse)
		draw_circle(Vector2(270.0, 52.0), 23.0, rose_col)
		for wx: float in [82.0, 458.0]:
			draw_circle(Vector2(wx, 56.0), 15.0, rose_col)

		# 2. Warm flickering candlelight halos over the 6 gilded north-wall sconces
		for sx: float in [57.0, 216.5, 237.0, 303.0, 323.0, 482.0]:
			var flick: float = 0.84 + 0.16 * sin(clock * 6.2 + sx * 0.17)
			draw_circle(Vector2(sx, 60.0), 10.5, Color(1.0, 0.84, 0.42, 0.12 * flick))
			draw_circle(Vector2(sx, 60.0), 4.5, Color(1.0, 0.94, 0.62, 0.22 * flick))

		# 3. Nighttime cool moonlight overlay across the outer stone exit steps
		if is_night:
			draw_rect(Rect2(218.0, 302.0, 104.0, 26.0), Color(0.14, 0.22, 0.46, 0.42))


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
		SparkleFx.style(motes, "snowflake")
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
	## 16-bit carved dark-walnut Curator's Desk sprite with live pulsing emerald banker lamp glow.
	var _clock: float = 0.0
	var _tex_desk: Texture2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_desk = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_CURATOR_DESK)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		if _tex_desk != null:
			draw_texture_rect(_tex_desk, Rect2(-43.0, -24.0, 86.0, 44.0), false)
		var lamp_glow: float = 0.82 + 0.18 * sin(_clock * 4.2)
		var lg_pos := Vector2(-24.0, -14.0)
		draw_texture_rect(SparkleFx.TEX_ORB, Rect2(lg_pos - Vector2(15.0, 15.0), Vector2(30.0, 30.0)), false, Color(0.55, 0.98, 0.72, 0.30 * lamp_glow))
		draw_texture_rect(SparkleFx.TEX_ORB, Rect2(lg_pos - Vector2(7.0, 7.0), Vector2(14.0, 14.0)), false, Color(1.0, 0.98, 0.78, 0.32 * lamp_glow))


class CuratorAlertStar extends Node2D:
	## Golden floating exclamation star over Curator's Desk whenever new exhibits can be donated!
	var donatable_count: int = 0
	var _clock: float = 0.0
	var _count_lbl: Label

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_count_lbl = PopuhovoTheme.make_label("", 11, Color("#FFFDF0"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_count_lbl.scale = Vector2(0.46, 0.46)
		_count_lbl.position = Vector2(6.0, -7.0)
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
		position.y = 63.0 + sin(_clock * 3.8) * 1.8
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		if donatable_count <= 0:
			return
		var pulse: float = 0.5 + 0.5 * sin(_clock * 5.0)
		draw_circle(Vector2.ZERO, 9.0 + pulse * 1.8, Color(1.0, 0.88, 0.34, 0.22 + 0.12 * pulse))
		draw_circle(Vector2.ZERO, 6.2, Color("#4D260A"))
		draw_circle(Vector2.ZERO, 5.2, Color("#F6C438"))
		draw_arc(Vector2.ZERO, 5.2, 0.0, TAU, 16, Color("#FFF7BD"), 1.0)
		# Crisp 4-point star flare pixels outside medallion
		var spark := Color(1.0, 0.96, 0.68, 0.72 + 0.28 * pulse)
		_px(0.0, -8.0, 1.0, 2.0, spark)
		_px(0.0, 6.0, 1.0, 2.0, spark)
		_px(-8.0, 0.0, 2.0, 1.0, spark)
		_px(6.0, 0.0, 2.0, 1.0, spark)
		# Crisp exclamation mark inside jewel medallion
		var ink := Color("#4A2106")
		_px(-1.0, -3.5, 2.0, 4.0, ink)
		_px(-1.0, 2.0, 2.0, 1.5, ink)


class TerrariumWingDisplay extends Node2D:
	## North-West Wing: 16-bit wrought-brass domed botanical conservatory!
	## Live donated moths & fireflies flutter inside BETWEEN the mossy botanical back sprite
	## and the curved antique-brass glass dome overlay.
	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var _tex_back: Texture2D
	var _tex_front: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_back = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_TERRARIUM_BACK)
		_tex_front = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_TERRARIUM_FRONT)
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
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 2.8)
			draw_circle(Vector2(0.0, -12.0), 50.0, Color(0.65, 0.96, 0.60, 0.09 + 0.05 * gp))

		# 1. Back conservatory interior, mossy branches, ferns & carved walnut cabinet
		if _tex_back != null:
			draw_texture_rect(_tex_back, Rect2(-58.0, -50.0, 116.0, 78.0), false)

		# 2. Glowing golden status jewels inside the 5 recessed cabinet wells
		for si in range(5):
			var sx: float = -35.0 + float(si) * 16.0
			var filled: bool = false
			if si < catalog_entries.size():
				filled = donated_ids.has(str(catalog_entries[si].get("id", "")))
			if filled:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color("#F6CE52"))
				_px(sx + 2.0, 13.0, 6.0, 1.0, Color("#FFF7BE"))

		# 3. LIVE ANIMATED MOTHS & FIREFLIES fluttering in figure-8 paths with glowing trails!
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
			var cy_off: float = -16.0 - float(idx % 2) * 6.0
			var rx_p: float = 16.0 + float(idx % 3) * 4.0
			var ry_p: float = 8.0 + float(idx % 2) * 2.5

			for tr in range(6, 0, -1):
				var tt: float = clock - float(tr) * 0.10
				var tx: float = clampf(cx_off + sin(tt * freq + phase) * rx_p, -38.0, 38.0)
				var ty: float = clampf(cy_off + sin(tt * freq * 2.0 + phase) * ry_p, -30.0, -3.0)
				var ta: float = (1.0 - float(tr) / 7.0) * 0.65
				_px(tx, ty, 1.5, 1.5, Color(mcol.r, mcol.g, mcol.b, ta))

			var mx_p: float = clampf(cx_off + sin(clock * freq + phase) * rx_p, -38.0, 38.0)
			var my_p: float = clampf(cy_off + sin(clock * freq * 2.0 + phase) * ry_p, -30.0, -3.0)
			var wing_flap: float = sin(clock * (11.5 + f_idx * 1.1) + phase)
			var wing_h: float = 3.0 if wing_flap > 0.1 else (2.0 if wing_flap > -0.4 else 1.0)
			var wing_dy: float = -1.5 if wing_flap > 0.1 else 0.5
			draw_circle(Vector2(mx_p, my_p), 5.5, Color(mcol.r, mcol.g, mcol.b, 0.25))
			_px(mx_p - 4.0, my_p + wing_dy, 3.0, wing_h, mcol)
			_px(mx_p + 1.0, my_p + wing_dy, 3.0, wing_h, mcol)
			_px(mx_p - 3.0, my_p + wing_dy, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.88))
			_px(mx_p + 2.0, my_p + wing_dy, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.88))
			_px(mx_p - 1.0, my_p - 1.0, 2.0, 3.0, Color("#FFFCE0"))

		# 4. Front wrought-brass glass dome overlay, curved mullions & specular glare!
		if _tex_front != null:
			draw_texture_rect(_tex_front, Rect2(-58.0, -50.0, 116.0, 78.0), false)


class AquariumWingDisplay extends Node2D:
	## North-East Wing: 16-bit carved sandstone & antique-brass crystal aquarium!
	## Swaying kelp, rising bubbles, shimmering light shafts, minnows & donated water
	## treasures animate live INSIDE the glass between Back and Front sprites.
	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var _tex_back: Texture2D
	var _tex_front: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_back = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_AQUARIUM_BACK)
		_tex_front = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_AQUARIUM_FRONT)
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
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 2.6)
			draw_circle(Vector2(0.0, -12.0), 52.0, Color(0.42, 0.92, 1.0, 0.09 + 0.05 * gp))

		# 1. Back crystal ocean tank, sunken archway ruin, coral reef & carved walnut cabinet
		if _tex_back != null:
			draw_texture_rect(_tex_back, Rect2(-58.0, -50.0, 116.0, 78.0), false)

		# 2. Glowing turquoise status jewels inside the 5 recessed cabinet wells
		for si in range(5):
			var sx: float = -35.0 + float(si) * 16.0
			var filled: bool = false
			if si < catalog_entries.size():
				filled = donated_ids.has(str(catalog_entries[si].get("id", "")))
			if filled:
				_px(sx + 1.0, 13.0, 8.0, 3.0, Color("#66E6FF"))
				_px(sx + 2.0, 13.0, 6.0, 1.0, Color("#E4FCFF"))

		var ty0: float = -33.0
		var th: float = 34.0

		# 3. Shimmering animated underwater light shafts & rippling aqua surface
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

		for wx in range(-45, 45, 3):
			var wy: float = ty0 + 1.5 + sin(clock * 3.4 + float(wx) * 0.25) * 0.9
			_px(float(wx), wy, 3.0, 1.0, Color(0.84, 1.0, 1.0, 0.56))

		# Ambient swaying pixel kelp stalks
		var kelp_xs: Array[float] = [-40.0, -26.0, 26.0, 39.0]
		for ki in range(kelp_xs.size()):
			var kx: float = kelp_xs[ki]
			var k_h: int = 12 + (ki % 2) * 5
			for seg in range(k_h):
				var sway: float = sin(clock * 2.4 + float(ki) * 1.3 + float(seg) * 0.35) * (float(seg) * 0.16)
				var kc: Color = Color("#2C9A6E") if seg % 2 == 0 else Color("#48C48C")
				_px(kx + sway, -2.0 - float(seg), 2.0, 1.5, kc)

		# 4. LIVE DONATED AQUARIUM EXHIBITS swimming / glimmering inside the crystal water!
		if donated_ids.has("river_pearl"):
			var open_p: float = 0.5 + 0.5 * sin(clock * 2.1)
			var cx_c: float = -27.0
			_px(cx_c - 4.0, -4.0, 9.0, 3.0, Color("#D4B4C6"))
			_px(cx_c - 4.0, -6.0 - open_p * 1.5, 9.0, 2.0, Color("#F2D8E6"))
			var pg: float = 0.78 + 0.22 * sin(clock * 4.2)
			draw_circle(Vector2(cx_c, -5.5), 4.2, Color(1.0, 0.95, 0.80, 0.32 * pg))
			_px(cx_c - 1.0, -6.0, 3.0, 3.0, Color("#FFF7E4"))
			_px(cx_c, -6.0, 1.0, 1.0, Color("#FFFFFF"))

		if donated_ids.has("rainbow_pebble"):
			var hue: float = fmod(clock * 0.28, 1.0)
			var rc: Color = Color.from_hsv(hue, 0.55, 1.0)
			draw_circle(Vector2(-10.0, -4.0), 5.0, Color(rc.r, rc.g, rc.b, 0.28))
			_px(-13.0, -5.0, 6.0, 4.0, rc)
			_px(-12.0, -6.0, 4.0, 2.0, rc.lightened(0.32))
			var fx_1: float = -10.0 + sin(clock * 1.7) * 14.0
			var fy_1: float = -17.0 + cos(clock * 3.4) * 3.0
			var dir_1: float = 1.0 if cos(clock * 1.7) >= 0.0 else -1.0
			_draw_pixel_fish(Vector2(fx_1, fy_1), dir_1, Color("#88E6FF"), Color("#FFF4B8"))

		if donated_ids.has("sea_shell_pearl"):
			var sx_c: float = 8.0
			_px(sx_c - 4.0, -6.0, 8.0, 5.0, Color("#F4B8D4"))
			_px(sx_c - 2.0, -8.0, 5.0, 2.0, Color("#FFE2F0"))
			_px(sx_c + 2.0, -5.0, 3.0, 3.0, Color("#DC8CB2"))
			var glint_a: float = 0.5 + 0.5 * sin(clock * 4.5 + 1.1)
			_px(sx_c - 1.0, -9.0, 2.0, 2.0, Color(1.0, 0.96, 0.98, glint_a))

		if donated_ids.has("sea_kelp"):
			for strand in range(3):
				var bx: float = 24.0 + float(strand - 1) * 4.0
				for seg in range(18):
					var sw: float = sin(clock * 2.9 + float(strand) + float(seg) * 0.28) * (float(seg) * 0.20)
					var kc: Color = Color("#46E8B4") if (seg % 3 == 0) else Color("#28C294")
					_px(bx + sw, -3.0 - float(seg), 2.0, 1.5, kc)
			for sp_i in range(3):
				var sy: float = -9.0 - fmod(clock * 7.0 + float(sp_i) * 6.0, 16.0)
				_px(24.0 + sin(clock * 3.0 + float(sp_i)) * 5.0, sy, 1.5, 1.5, Color("#B8FFEE"))

		if donated_ids.has("ice_crystal"):
			var iy: float = -18.0 + sin(clock * 2.2) * 2.5
			var ix: float = 12.0 + cos(clock * 1.1) * 4.0
			draw_circle(Vector2(ix, iy), 6.5, Color(0.62, 0.94, 1.0, 0.26))
			_px(ix - 1.0, iy - 5.0, 3.0, 10.0, Color("#98ECFF"))
			_px(ix - 3.0, iy - 2.0, 7.0, 4.0, Color("#C6F6FF"))
			_px(ix, iy - 3.0, 1.0, 6.0, Color("#FFFFFF"))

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
			var fx: float = sin(clock * spd + ph) * 34.0
			var fy: float = -24.0 + ffi * 4.5 + sin(clock * 2.4 + ph) * 2.0
			var fdir: float = 1.0 if cos(clock * spd + ph) >= 0.0 else -1.0
			_draw_pixel_fish(Vector2(fx, fy), fdir, fish_cols[fi % fish_cols.size()], Color("#FFFFFF"))

		for bi in range(8):
			var fbi: float = float(bi)
			var bp: float = fmod(clock * (0.34 + fmod(fbi * 0.09, 0.22)) + fbi * 0.17, 1.0)
			var bx: float = -36.0 + fmod(fbi * 13.7, 72.0) + sin(clock * 3.0 + fbi) * 1.5
			var by: float = -3.0 - bp * 26.0
			var ba: float = sin(bp * PI) * 0.78
			_px(bx, by, 2.0, 2.0, Color(0.84, 0.99, 1.0, ba))
			_px(bx, by, 1.0, 1.0, Color(1.0, 1.0, 1.0, ba))

		# 5. Front carved antique-brass canopy, turned corner pillars & diagonal glass specular!
		if _tex_front != null:
			draw_texture_rect(_tex_front, Rect2(-58.0, -50.0, 116.0, 78.0), false)

	func _draw_pixel_fish(pos: Vector2, dir_x: float, body_col: Color, fin_col: Color) -> void:
		var fx: float = floorf(pos.x)
		var fy: float = floorf(pos.y)
		_px(fx - 2.0, fy - 1.0, 5.0, 3.0, body_col)
		_px(fx - 1.0, fy - 2.0, 3.0, 1.0, fin_col)
		var tail_x: float = fx - 4.0 if dir_x >= 0.0 else fx + 3.0
		_px(tail_x, fy - 1.0, 2.0, 3.0, fin_col)
		var eye_x: float = fx + 1.0 if dir_x >= 0.0 else fx - 1.0
		_px(eye_x, fy - 1.0, 1.0, 1.0, Color("#102838"))


class RelicsWingDisplay extends Node2D:
	## South-West Wing: 5 carved limestone-and-velvet museum pedestals on a Persian palace rug!
	## Donated gems & ancient burrow relics rest on the cushions with animated prism sparkle glints.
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
	var _tex_pedestal: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_pedestal = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_PEDESTAL_RELIC)
		for i in range(5):
			var spr := Sprite2D.new()
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.scale = Vector2(0.44, 0.44)
			spr.position = PEDESTAL_OFFSETS[i] + Vector2(0.0, -16.0)
			spr.visible = false
			spr.z_index = 2
			add_child(spr)
			_icon_sprites.append(spr)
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
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if spr.visible:
				spr.position = PEDESTAL_OFFSETS[i] + Vector2(0.0, -16.0 + sin(clock * 2.6 + float(i) * 1.1) * 1.1)
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 3.0)
			draw_rect(Rect2(-85.0, -26.0, 170.0, 54.0), Color(1.0, 0.88, 0.42, 0.18 + 0.12 * gp), false, 1.6)

		for i in range(5):
			var p: Vector2 = PEDESTAL_OFFSETS[i]
			var is_don: bool = false
			var pcol := Color("#E6C6FF")
			if i < catalog_entries.size():
				var ed: Dictionary = catalog_entries[i]
				is_don = donated_ids.has(str(ed.get("id", "")))
				pcol = Color(str(ed.get("color", "#e6c6ff")))

			var spot_a: float = 0.16 if is_don else 0.06
			var cone := PackedVector2Array([
				Vector2(p.x - 4.0, p.y - 35.0),
				Vector2(p.x + 4.0, p.y - 35.0),
				Vector2(p.x + 12.0, p.y - 4.0),
				Vector2(p.x - 12.0, p.y - 4.0),
			])
			draw_colored_polygon(cone, Color(1.0, 0.94, 0.68, spot_a))

			if _tex_pedestal != null:
				draw_texture_rect(_tex_pedestal, Rect2(p.x - 15.0, p.y - 17.0, 30.0, 30.0), false)

			if is_don:
				var sp: float = 0.5 + 0.5 * sin(clock * 4.4 + float(i) * 1.5)
				draw_circle(p + Vector2(0.0, -16.0), 8.5, Color(pcol.r, pcol.g, pcol.b, 0.22 + 0.14 * sp))
				var gx: float = floorf(p.x + cos(clock * 2.5 + float(i) * 1.9) * 6.5)
				var gy: float = floorf(p.y - 18.0 + sin(clock * 3.1 + float(i) * 1.4) * 4.5)
				var spark_c := Color(1.0, 0.98, 0.88, 0.48 + 0.52 * sp)
				_px(gx, gy - 2.0, 1.0, 5.0, spark_c)
				_px(gx - 2.0, gy, 5.0, 1.0, spark_c)
				var gx2: float = floorf(p.x - cos(clock * 2.1 + float(i)) * 5.0)
				var gy2: float = floorf(p.y - 14.0 - sin(clock * 2.8 + float(i)) * 3.5)
				_px(gx2, gy2, 2.0, 2.0, Color(pcol.r, pcol.g, pcol.b, 0.80 * (1.0 - sp * 0.4)))


class TrophiesGlassOverlay extends Node2D:
	## Drawn at z_index=3 over the trophy icons so each prize gleams INSIDE its arched bell jar!
	var host: TrophiesWingDisplay

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		z_index = 3

	func _draw() -> void:
		if host == null or host._tex_case_glass == null:
			return
		for i in range(5):
			var c: Vector2 = TrophiesWingDisplay.CASE_OFFSETS[i]
			draw_texture_rect(host._tex_case_glass, Rect2(c.x - 14.0, c.y - 26.0, 28.0, 38.0), false)
			var is_don: bool = false
			if i < host.catalog_entries.size():
				is_don = host.donated_ids.has(str(host.catalog_entries[i].get("id", "")))
			if is_don:
				for mi in range(3):
					var fm: float = float(mi)
					var mp: float = fmod(host.clock * 0.45 + fm * 0.33 + float(i) * 0.19, 1.0)
					var mx: float = floorf(c.x - 6.0 + fm * 6.0 + sin(host.clock * 3.0 + fm + float(i)) * 2.0)
					var my: float = floorf(c.y - 6.0 - mp * 18.0)
					var ma: float = sin(mp * PI) * 0.92
					draw_rect(Rect2(mx, my, 1.5, 1.5), Color(1.0, 0.93, 0.48, ma))


class TrophiesWingDisplay extends Node2D:
	## South-East Wing: 5 arched golden glass royal bell-jar display vitrines on a sapphire palace rug!
	const CASE_OFFSETS: Array[Vector2] = [
		Vector2(-36.0, -10.0),
		Vector2(0.0, -11.0),
		Vector2(36.0, -10.0),
		Vector2(-20.0, 12.0),
		Vector2(20.0, 12.0),
	]

	var clock: float = 0.0
	var donated_ids: Array[String] = []
	var catalog_entries: Array[Dictionary] = []
	var perk_unlocked: bool = false
	var owner_scene: Node2D
	var _icon_sprites: Array[Sprite2D] = []
	var _tex_case_base: Texture2D
	var _tex_case_glass: Texture2D
	var _glass_overlay: TrophiesGlassOverlay

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_case_base = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_CASE_TROPHY_BASE)
		_tex_case_glass = MuseumInteriorScene.load_texture_safe(MuseumInteriorScene.PATH_CASE_TROPHY_GLASS)
		for i in range(5):
			var spr := Sprite2D.new()
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr.scale = Vector2(0.42, 0.42)
			spr.position = CASE_OFFSETS[i] + Vector2(0.0, -11.0)
			spr.visible = false
			spr.z_index = 2
			add_child(spr)
			_icon_sprites.append(spr)

		_glass_overlay = TrophiesGlassOverlay.new()
		_glass_overlay.host = self
		add_child(_glass_overlay)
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
						var target_s: float = clampf(14.0 / max_dim, 0.25, 1.0)
						spr.scale = Vector2(target_s, target_s)
			else:
				spr.visible = false
		queue_redraw()
		if _glass_overlay != null:
			_glass_overlay.queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		for i in range(mini(5, _icon_sprites.size())):
			var spr: Sprite2D = _icon_sprites[i]
			if spr.visible:
				spr.position = CASE_OFFSETS[i] + Vector2(0.0, -11.0 + sin(clock * 2.2 + float(i) * 1.3) * 0.8)
		queue_redraw()
		if _glass_overlay != null:
			_glass_overlay.queue_redraw()

	func _draw() -> void:
		if perk_unlocked:
			var gp: float = 0.5 + 0.5 * sin(clock * 3.0)
			draw_rect(Rect2(-85.0, -26.0, 170.0, 54.0), Color(1.0, 0.92, 0.44, 0.20 + 0.14 * gp), false, 1.6)

		for i in range(5):
			var c: Vector2 = CASE_OFFSETS[i]
			var is_don: bool = false
			if i < catalog_entries.size():
				is_don = donated_ids.has(str(catalog_entries[i].get("id", "")))
			if _tex_case_base != null:
				draw_texture_rect(_tex_case_base, Rect2(c.x - 14.0, c.y - 26.0, 28.0, 38.0), false)
			if is_don:
				var gl: float = 0.5 + 0.5 * sin(clock * 3.2 + float(i) * 1.4)
				draw_circle(c + Vector2(0.0, -11.0), 8.0, Color(1.0, 0.88, 0.36, 0.18 + 0.10 * gl))


class MuseumAtmosphereLayer extends Node2D:
	## Soft sunbeams from the Stained-Glass Rosette & side arched windows, plus drifting dust motes.
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()
		var pulse: float = 0.88 + 0.12 * sin(clock * 1.3)
		# Stained-glass rosette light pool spilling across Curator's Desk & crimson runner
		var pool_col: Color = Color(0.46, 0.68, 1.0, 0.09 * pulse) if is_night else Color(1.0, 0.90, 0.56, 0.12 * pulse)
		var ray := PackedVector2Array([
			Vector2(250.0, 72.0),
			Vector2(290.0, 72.0),
			Vector2(314.0, 150.0),
			Vector2(226.0, 150.0),
		])
		draw_colored_polygon(ray, pool_col)

		# Subtle side arched-window sunbeams over NW Terrarium & NE Aquarium
		var side_col: Color = Color(0.46, 0.70, 1.0, 0.06 * pulse) if is_night else Color(1.0, 0.92, 0.62, 0.08 * pulse)
		for wx: float in [82.0, 458.0]:
			var sray := PackedVector2Array([
				Vector2(wx - 11.0, 72.0),
				Vector2(wx + 11.0, 72.0),
				Vector2(wx + 24.0, 146.0),
				Vector2(wx - 24.0, 146.0),
			])
			draw_colored_polygon(sray, side_col)

		# Delicate golden museum dust motes floating softly through the warm air
		for i in range(18):
			var fi: float = float(i)
			var mx: float = 48.0 + fmod(fi * 51.3 + clock * (2.2 + float(i % 3) * 0.9), 444.0)
			var my: float = 96.0 + float((i * 37) % 176) + sin(clock * 1.4 + fi) * 3.0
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
			if bool(wp.get("transit", false)):
				_wp_idx = (_wp_idx + 1) % waypoints.size()
				return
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

	var surround := MuseumSurroundBackdrop.new()
	surround.name = "MuseumSurround"
	surround.z_index = -30
	add_child(surround)

	var bg_sprite := Sprite2D.new()
	bg_sprite.name = "MuseumHallBackground"
	var bg_tex: Texture2D = load_texture_fresh(PATH_HALL_BG)
	bg_sprite.texture = bg_tex
	bg_sprite.centered = false
	bg_sprite.position = Vector2.ZERO
	if bg_tex != null and bg_tex.get_width() > 0 and bg_tex.get_height() > 0:
		bg_sprite.scale = Vector2(ROOM_W / float(bg_tex.get_width()), ROOM_H / float(bg_tex.get_height()))
	bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg_sprite.z_index = -20
	add_child(bg_sprite)

	_backdrop = MuseumHallBackdrop.new()
	_backdrop.name = "MuseumHallBackdrop"
	_backdrop.z_index = -15
	add_child(_backdrop)

	# Foreground carved golden south archway overlay so Popushok walks genuinely UNDERNEATH the arch!
	var arch_tex: Texture2D = load_texture_fresh(PATH_ARCH_OVERLAY)
	if arch_tex != null:
		var arch_fg := Sprite2D.new()
		arch_fg.name = "MuseumArchForeground"
		arch_fg.texture = arch_tex
		arch_fg.centered = false
		arch_fg.position = Vector2(208.0, 234.0)
		arch_fg.scale = Vector2(0.5, 0.5)
		arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		arch_fg.z_index = 8
		add_child(arch_fg)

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
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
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
	# Perimeter & exhibit furniture collisions on layer 9 (bits 1 + 8) matching museum_hall_bg.png:
	# walkable floor x = 24..516, y = 92..282 with open south archway doorway x = 248..292.
	var bounds := StaticBody2D.new()
	bounds.name = "MuseumBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		Rect2(0.0, 0.0, ROOM_W, 92.0),           # North wall (y <= 92)
		Rect2(0.0, 92.0, 24.0, ROOM_H - 92.0),   # West wall (x <= 24)
		Rect2(516.0, 92.0, 24.0, ROOM_H - 92.0), # East wall (x >= 516)
		Rect2(24.0, 282.0, 224.0, 58.0),         # South-West wall (x = 24..248, y >= 282)
		Rect2(292.0, 282.0, 224.0, 58.0),        # South-East wall (x = 292..516, y >= 282)
		Rect2(208.0, 252.0, 40.0, 58.0),         # South Archway West Pier (x = 208..248, y = 252..310)
		Rect2(292.0, 252.0, 40.0, 58.0),         # South Archway East Pier (x = 292..332, y = 252..310)
		Rect2(248.0, 304.0, 44.0, 36.0),         # South Archway outer stopper (below walk-out y >= 290)
		# 4 Built-in corner bronze fern urns
		Rect2(24.0, 92.0, 20.0, 18.0),           # NW corner fern urn
		Rect2(496.0, 92.0, 20.0, 18.0),          # NE corner fern urn
		Rect2(24.0, 256.0, 20.0, 26.0),          # SW corner fern urn
		Rect2(496.0, 256.0, 20.0, 26.0),         # SE corner fern urn
		# Curator's Desk compact footprint (allows walking close in front at y = 118)
		Rect2(236.0, 92.0, 68.0, 18.0),
		# 4 Physical Exhibition Wing footprints centered cleanly inside the inlaid gold frames
		Rect2(76.0, 122.0, 108.0, 36.0),         # NW Terrarium (inside x=44..216, y=112..163)
		Rect2(356.0, 122.0, 108.0, 36.0),        # NE Aquarium (inside x=324..496, y=112..163)
		Rect2(78.0, 218.0, 104.0, 36.0),         # SW Relics Gallery (inside x=44..216, y=207..263)
		Rect2(358.0, 218.0, 104.0, 36.0),        # SE Royal Trophies (inside x=324..496, y=207..263)
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_hall_decor_and_banner() -> void:
	# Clean HUD-safe Museum Hall Counter Pill on CanvasLayer 6 (above lighting, below UILayer modals)
	# Dynamically positioned between Left Vitals and Right Clock Dock, dodging the main HUD toast!
	_header_layer = CanvasLayer.new()
	_header_layer.name = "MuseumHeaderLayer"
	_header_layer.layer = 6
	add_child(_header_layer)

	_header_pill = PanelContainer.new()
	_header_pill.name = "MuseumHeaderPill"
	_header_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.18, 0.09, 0.07, 0.92)
	sb.border_color = Color("#E8BC52")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	_header_pill.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header_pill.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = TEX_STAR_TROPHY
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label("Зал Чудес:", 13, Color("#FFF4CE"), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(title_lbl)

	_hall_counter_lbl = PopuhovoTheme.make_label("0 / 20", 13, Color("#F9D85E"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_hall_counter_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_hall_counter_lbl)

	_header_layer.add_child(_header_pill)
	_sync_header_pill_pos()


func _sync_header_pill_pos() -> void:
	if _header_pill == null or not is_instance_valid(_header_pill):
		return
	if _ui_locked:
		_header_pill.visible = false
		return
	_header_pill.visible = true
	var psz: Vector2 = _header_pill.get_combined_minimum_size()
	_header_pill.size = psz

	var vp_w: float = get_viewport_rect().size.x
	var left_bound: float = 416.0
	var right_bound: float = vp_w - 486.0
	var toast_ctrl: Control = null
	var quest_ctrl: Control = null
	var buff_ctrl: Control = null

	var hud_node: Node = get_tree().root.get_node_or_null("Main/UILayer/Hud")
	if hud_node != null:
		var hero_v: Variant = hud_node.get("_hero_wrap")
		if hero_v is Control:
			var hc := hero_v as Control
			var hw: float = maxf(hc.size.x, hc.get_combined_minimum_size().x)
			left_bound = hc.position.x + hw + 14.0
		var clock_v: Variant = hud_node.get("_clock_card")
		if clock_v is Control:
			var cc := clock_v as Control
			var cw: float = maxf(cc.size.x, cc.get_combined_minimum_size().x)
			var clock_left: float = minf(cc.position.x, vp_w - 10.0 - cw)
			right_bound = clock_left - 14.0
		var toast_v: Variant = hud_node.get("_toast_panel")
		if toast_v is Control:
			toast_ctrl = toast_v as Control
		var quest_v: Variant = hud_node.get("_quest_panel")
		if quest_v is Control:
			quest_ctrl = quest_v as Control
		var buff_v: Variant = hud_node.get("_sandbox_buff_pill")
		if buff_v is Control:
			buff_ctrl = buff_v as Control

	var gap: float = right_bound - left_bound
	if gap >= psz.x + 12.0:
		var px: float = roundf(left_bound + (gap - psz.x) * 0.5)
		var py: float = 12.0
		if toast_ctrl != null and toast_ctrl.is_visible_in_tree():
			var tw: float = maxf(toast_ctrl.size.x, toast_ctrl.get_combined_minimum_size().x)
			var th: float = clampf(maxf(toast_ctrl.size.y, toast_ctrl.get_combined_minimum_size().y), 28.0, 120.0)
			var t_left: float = toast_ctrl.position.x
			var t_right: float = t_left + tw
			if px < t_right + 8.0 and (px + psz.x) > t_left - 8.0:
				py = maxf(py, roundf(toast_ctrl.position.y + th + 8.0))
		_header_pill.position = Vector2(px, clampf(py, 10.0, 146.0))
	else:
		# Narrow viewport fallback: tuck cleanly beneath left vitals / quest dock
		var py: float = 214.0
		if quest_ctrl != null and quest_ctrl.is_visible_in_tree():
			py = maxf(py, quest_ctrl.position.y + maxf(quest_ctrl.size.y, quest_ctrl.get_combined_minimum_size().y) + 8.0)
		if buff_ctrl != null and buff_ctrl.is_visible_in_tree():
			py = maxf(py, buff_ctrl.position.y + maxf(buff_ctrl.size.y, buff_ctrl.get_combined_minimum_size().y) + 8.0)
		_header_pill.position = Vector2(12.0, roundf(py))


func _build_curator_desk() -> void:
	var larn := CuratorLarnFigure.new()
	larn.name = "CuratorLarn"
	larn.position = Vector2(270.0, 94.0)
	_ysort.add_child(larn)

	var desk := CuratorDeskProp.new()
	desk.name = "CuratorDesk"
	desk.position = CURATOR_DESK_POS
	_ysort.add_child(desk)

	_curator_alert = CuratorAlertStar.new()
	_curator_alert.name = "CuratorAlertStar"
	_curator_alert.position = Vector2(294.0, 63.0)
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
		{"id": "terrarium", "pos": Vector2(130.0, 166.0), "short": "Террариум"},
		{"id": "aquarium", "pos": Vector2(410.0, 166.0), "short": "Аквариум"},
		{"id": "relics", "pos": Vector2(130.0, 266.0), "short": "Самоцветы"},
		{"id": "trophies", "pos": Vector2(410.0, 266.0), "short": "Награды"},
	]
	_wing_plaques.clear()
	_wing_sign_labels.clear()
	for pdef: Dictionary in plaque_defs:
		var wid: String = str(pdef.get("id", ""))
		var wpos: Vector2 = pdef.get("pos", Vector2.ZERO) as Vector2
		var wcat: Dictionary = cat.get(wid, {}) as Dictionary
		var wtitle: String = str(wcat.get("title", str(pdef.get("short", wid))))
		var short_name: String = str(pdef.get("short", wid))

		var plaque := WingPlaqueInteractable.new()
		plaque.name = "Plaque_%s" % wid
		plaque.wing_id = wid
		plaque.wing_title = wtitle
		plaque.owner_scene = self
		plaque.position = wpos
		add_child(plaque)
		_wing_plaques[wid] = plaque

		# Crisp carved walnut & antique-brass wing nameplate with live exhibit counter!
		var sign_panel := PanelContainer.new()
		sign_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_panel.z_index = 4
		sign_panel.scale = Vector2(0.46, 0.46)
		var ssb := StyleBoxFlat.new()
		ssb.bg_color = Color(0.20, 0.10, 0.06, 0.92)
		ssb.border_color = Color("#DFB24C")
		ssb.set_border_width_all(2)
		ssb.set_corner_radius_all(5)
		ssb.content_margin_left = 9
		ssb.content_margin_right = 9
		ssb.content_margin_top = 2
		ssb.content_margin_bottom = 2
		sign_panel.add_theme_stylebox_override("panel", ssb)

		var slbl := PopuhovoTheme.make_label("%s · 0/5" % short_name, 14, Color("#FFF6DE"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		slbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_panel.add_child(slbl)
		add_child(sign_panel)
		var ssz: Vector2 = sign_panel.get_combined_minimum_size()
		sign_panel.size = ssz
		sign_panel.position = Vector2(wpos.x - ssz.x * 0.23, wpos.y - 7.0)
		_wing_sign_labels[wid] = {"panel": sign_panel, "lbl": slbl, "short": short_name, "pos": wpos}


func _build_exit_door() -> void:
	_exit_interact = MuseumExitInteractable.new()
	_exit_interact.name = "MuseumExitDoor"
	_exit_interact.owner_scene = self
	_exit_interact.position = EXIT_DOOR_POS
	add_child(_exit_interact)


func _spawn_living_visitors() -> void:
	_visitors.clear()

	# Visitor 1: Mnemo Popushok (Мнемопух) strolling cleanly along the cross-aisle & center runner admiring all 4 wings
	var v1 := MuseumVisitorNpc.new()
	v1.name = "Visitor_mnemo_popuh"
	v1.species_id = "mnemo_popuh"
	v1.display_name = "Мнемопух"
	v1.owner_scene = self
	v1.stroll_speed = 23.0
	v1.position = Vector2(194.0, 180.0)
	v1.waypoints = [
		{"pos": Vector2(130.0, 180.0), "look_x": -1.0, "wing_id": "terrarium"},
		{"pos": Vector2(236.0, 180.0), "look_x": 1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(236.0, 138.0), "look_x": 1.0, "wing_id": ""},
		{"pos": Vector2(304.0, 138.0), "look_x": 1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(304.0, 180.0), "look_x": 1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(410.0, 180.0), "look_x": 1.0, "wing_id": "aquarium"},
		{"pos": Vector2(410.0, 198.0), "look_x": 1.0, "wing_id": "trophies"},
		{"pos": Vector2(130.0, 198.0), "look_x": -1.0, "wing_id": "relics"},
	]
	_ysort.add_child(v1)
	_visitors.append(v1)

	# Visitor 2: Krasotun (Красотун) strolling counter-clockwise along the inlaid carpet corridors
	var v2 := MuseumVisitorNpc.new()
	v2.name = "Visitor_krasotun"
	v2.species_id = "krasotun"
	v2.display_name = "Красотун"
	v2.owner_scene = self
	v2.stroll_speed = 25.0
	v2.position = Vector2(354.0, 196.0)
	v2.waypoints = [
		{"pos": Vector2(364.0, 180.0), "look_x": 1.0, "wing_id": "aquarium"},
		{"pos": Vector2(298.0, 180.0), "look_x": -1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(298.0, 146.0), "look_x": -1.0, "wing_id": ""},
		{"pos": Vector2(242.0, 146.0), "look_x": -1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(242.0, 196.0), "look_x": -1.0, "wing_id": "", "transit": true},
		{"pos": Vector2(174.0, 196.0), "look_x": -1.0, "wing_id": "relics"},
		{"pos": Vector2(174.0, 180.0), "look_x": -1.0, "wing_id": "terrarium"},
		{"pos": Vector2(364.0, 196.0), "look_x": 1.0, "wing_id": "trophies"},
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
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(ROOM_W)
	_cam.limit_bottom = int(ROOM_H)
	_cam.position_smoothing_enabled = false
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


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

	# Update each wing's brass nameplate badge cleanly with live count & golden star on perk!
	for wid_v in _wing_sign_labels.keys():
		var wid: String = str(wid_v)
		var info: Dictionary = _wing_sign_labels[wid] as Dictionary
		var slbl: Label = info.get("lbl") as Label
		var spanel: PanelContainer = info.get("panel") as PanelContainer
		var short_name: String = str(info.get("short", wid))
		var wpos: Vector2 = info.get("pos", Vector2.ZERO) as Vector2
		if slbl != null and spanel != null:
			var prog: Dictionary = FluffSystem.get_museum_wing_progress(wid)
			var d_cnt: int = int(prog.get("donated", 0))
			var t_cnt: int = int(prog.get("total", 5))
			var perk_ok: bool = bool(prog.get("perk_unlocked", false))
			if d_cnt >= t_cnt and t_cnt > 0:
				slbl.text = "%s · %d/%d ★" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#A4F8B4"))
			elif perk_ok:
				slbl.text = "%s · %d/%d ★" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#FFE882"))
			else:
				slbl.text = "%s · %d/%d" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#FFF6DE"))
			var ssz: Vector2 = spanel.get_combined_minimum_size()
			spanel.size = ssz
			spanel.position = Vector2(wpos.x - ssz.x * 0.23, wpos.y - 7.0)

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
		_sync_header_pill_pos()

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

	# Update each wing's brass nameplate badge cleanly with live count & golden star on perk!
	for wid_v in _wing_sign_labels.keys():
		var wid: String = str(wid_v)
		var info: Dictionary = _wing_sign_labels[wid] as Dictionary
		var slbl: Label = info.get("lbl") as Label
		var spanel: PanelContainer = info.get("panel") as PanelContainer
		var short_name: String = str(info.get("short", wid))
		var wpos: Vector2 = info.get("pos", Vector2.ZERO) as Vector2
		if slbl != null and spanel != null:
			var prog: Dictionary = FluffSystem.get_museum_wing_progress(wid)
			var d_cnt: int = int(prog.get("donated", 0))
			var t_cnt: int = int(prog.get("total", 5))
			var perk_ok: bool = bool(prog.get("perk_unlocked", false))
			if d_cnt >= t_cnt and t_cnt > 0:
				slbl.text = "%s · %d/%d ★" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#A4F8B4"))
			elif perk_ok:
				slbl.text = "%s · %d/%d ★" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#FFE882"))
			else:
				slbl.text = "%s · %d/%d" % [short_name, d_cnt, t_cnt]
				slbl.add_theme_color_override("font_color", Color("#FFF6DE"))
			var ssz: Vector2 = spanel.get_combined_minimum_size()
			spanel.size = ssz
			spanel.position = Vector2(wpos.x - ssz.x * 0.23, wpos.y - 7.0)


func _on_game_loaded() -> void:
	refresh_all_exhibits(false)


func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	_sync_header_pill_pos()


func _on_zoom_delta(delta_val: float) -> void:
	_apply_zoom(_zoom_level + delta_val)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var min_z: float = 1.8
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = maxf(1.8, maxf(vp_size.x / ROOM_W, vp_size.y / ROOM_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(target_zoom, min_z, max_z)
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
	if half_w < ROOM_W * 0.5:
		cx = clampf(target.x, half_w, ROOM_W - half_w)

	var cy: float = ROOM_H * 0.5
	if half_h < ROOM_H * 0.5:
		cy = clampf(target.y, half_h, ROOM_H - half_h)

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
	if Rect2(226.0, 58.0, 88.0, 62.0).has_point(world_pos):
		if _curator_desk_interact != null:
			_curator_desk_interact.interact(player)
		return true

	var wing_rects: Dictionary = {
		"terrarium": Rect2(44.0, 96.0, 172.0, 76.0),
		"aquarium": Rect2(324.0, 96.0, 172.0, 76.0),
		"relics": Rect2(44.0, 206.0, 172.0, 68.0),
		"trophies": Rect2(324.0, 206.0, 172.0, 68.0),
	}
	for wid_v in wing_rects.keys():
		var wid: String = str(wid_v)
		var r: Rect2 = wing_rects[wid] as Rect2
		if r.has_point(world_pos):
			var plaque_v: Variant = _wing_plaques.get(wid, null)
			if plaque_v is WingPlaqueInteractable:
				(plaque_v as WingPlaqueInteractable).interact(player)
				return true

	if Rect2(244.0, 246.0, 52.0, 62.0).has_point(world_pos):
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
	SparkleFx.style(p, "star")
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 1.0
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()


func _physics_process(_delta: float) -> void:
	if _exiting or _ui_locked or player == null or not is_instance_valid(player):
		return
	# Walk cleanly underneath the golden south archway (x = 248..292) to exit at y >= 290.0
	if player.position.y >= EXIT_WALKOUT_Y and player.position.x >= 248.0 and player.position.x <= 292.0:
		request_exit_to_village()


func _process(delta: float) -> void:
	_clock += delta
	if _backdrop != null:
		_backdrop.clock = _clock
		_backdrop.queue_redraw()
	if _atmosphere != null:
		_atmosphere.clock = _clock
		_atmosphere.queue_redraw()
	_sync_header_pill_pos()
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
		[Vector2(270.0, 52.0), 128.0, 0.92, rosette_col],
		[Vector2(82.0, 58.0), 86.0, 0.88 * flick, warm_sconce],
		[Vector2(458.0, 58.0), 86.0, 0.88 * flick, warm_sconce],
		[Vector2(57.0, 60.0), 64.0, 0.80 * flick, warm_sconce],
		[Vector2(226.0, 60.0), 76.0, 0.84 * flick, warm_sconce],
		[Vector2(314.0, 60.0), 76.0, 0.84 * flick, warm_sconce],
		[Vector2(482.0, 60.0), 64.0, 0.80 * flick, warm_sconce],
		[TERRARIUM_CENTER, 102.0, 0.84, Vector4(0.72, 1.0, 0.78, 1.0)],
		[AQUARIUM_CENTER, 104.0, 0.88, Vector4(0.52, 0.92, 1.0, 1.0)],
		[RELICS_CENTER, 98.0, 0.84, Vector4(1.0, 0.86, 0.66, 1.0)],
		[TROPHIES_CENTER, 98.0, 0.86, Vector4(1.0, 0.92, 0.56, 1.0)],
		[Vector2(270.0, 188.0), 158.0, 0.74, Vector4(1.0, 0.92, 0.74, 1.0)],
		[Vector2(270.0, 282.0), 88.0, 0.78, warm_sconce],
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
