class_name RoseKingdomScene
extends Node2D

## «Северное Королевство Альтаира — Замок из розового камня» (Часть III Летописи).
## Walkable royal northern hall (640x360 world, 1280x720 2x art) featuring Prince Altair's
## 4-stage finale questline, bespoke Memory Crystal of Snezhinka, East Ice Crown Forge Altar
## with floating forged Ice Crown relic, ornate Y-sorted golden candelabras, walk-under
## carved rose-quartz south archway overlay, strolling Northern Snezhik guest, pastel aurora
## shafts, gentle snowfall, and a built-in storybook dialogue card.

signal exit_requested()

const ROOM_W: float = 640.0
const ROOM_H: float = 360.0
const MAX_LIGHTS: int = 32
const INTERACT_RANGE: float = 52.0

const PLAYER_SCRIPT_PATH: String = "res://src/entities/PlayerPopushok.gd"
const PATH_BG: String = "res://assets/original/interior/rose_castle_altair_bg.png"
const PATH_ARCH_FG: String = "res://assets/original/interior/rose_castle_arch_overlay.png"
const PATH_ALTAIR_NPC: String = "res://assets/original/props/mw8_altair_npc.png"
const PATH_CRYSTAL_PROP: String = "res://assets/original/props/mw8_rose_memory_crystal.png"
const PATH_ALTAR_PROP: String = "res://assets/original/props/mw8_rose_crown_altar.png"
const PATH_ICE_CROWN_RELIC: String = "res://assets/original/props/mw8_rose_ice_crown_relic.png"
const PATH_CANDELABRA_PROP: String = "res://assets/original/props/mw8_rose_candelabra.png"
const PATH_SNEZHIK_FRONT_ALT: String = "res://assets/original/ui/turn3d/snezhik_front34.png"
const PATH_SNEZHIK_FRONT: String = "res://assets/original/ui/turn3d/snezhik_front34.png"
const PATH_SNEZHIK_SIDE: String = "res://assets/original/ui/turn3d/snezhik_side.png"
const PATH_SNEZHIK_BACK: String = "res://assets/original/ui/turn3d/snezhik_back34.png"

const PATH_PORTRAIT_ALTAIR: String = "res://assets/original/ui/portrait_altair.png"
const PATH_PORTRAIT_SNEZHIK: String = "res://assets/original/ui/portrait_snezhik.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_ICON_ICE_CRYSTAL: String = "res://assets/original/icons/forage_ice_crystal.png"
const PATH_ICON_CROWN_GOLD: String = "res://assets/original/ui/icon_vital_crown_gold.png"
const PATH_ICON_RAINBOW_BTN: String = "res://assets/original/icons/icon_rainbow_button.png"
const PATH_MAP_VISION: String = "res://assets/original/ui/map_rose_kingdom_illustrated.png"

const PLAYER_SPAWN_POS: Vector2 = Vector2(320.0, 254.0)
const ALTAIR_POS: Vector2 = Vector2(320.0, 146.0)
const MEMORY_CRYSTAL_POS: Vector2 = Vector2(149.0, 224.0)
const ICE_CROWN_ALTAR_POS: Vector2 = Vector2(491.0, 226.0)
const SOUTH_ARCH_POS: Vector2 = Vector2(320.0, 314.0)
const SNEZHIK_SPAWN_POS: Vector2 = Vector2(266.0, 224.0)

const WEST_CRYSTAL_TIP: Vector2 = Vector2(149.0, 174.0)
const EAST_ALTAR_CREST: Vector2 = Vector2(491.0, 190.0)
const LEFT_CANDELABRA_POS: Vector2 = Vector2(260.0, 142.0)
const RIGHT_CANDELABRA_POS: Vector2 = Vector2(380.0, 142.0)
const NORTH_WINDOW_XS: Array[float] = [149.0, 320.0, 491.0]
const WALL_SCONCE_POSITIONS: Array[Vector2] = [
	Vector2(104.0, 84.0),
	Vector2(195.0, 84.0),
	Vector2(275.0, 84.0),
	Vector2(365.0, 84.0),
	Vector2(445.0, 84.0),
	Vector2(536.0, 84.0),
]

const ALTAIR_REPEAT_STORIES: Array[Dictionary] = [
	{
		"subtitle": "О Снежинке и северном ветре",
		"text": "«Порой я выхожу к северным окнам и слушаю перезвон инея. Когда ветер доносит смех Снежинки из Попухово, даже самые старые розовые камни замка теплеют. Ты подарил ей настоящий дом, малыш».",
	},
	{
		"subtitle": "О драконе Ларне и пирогах Оци",
		"text": "«Ларн недавно прислал с ледяной почтой новый том сказок — а Оци вложил между страниц записку с рецептом брусничной глазури. Говорят, в их замке теперь пахнет корицей чаще, чем морозной пылью!»",
	},
	{
		"subtitle": "О звёздах над Розовым Замком",
		"text": "«Наши предки сложили эти стены из розового кварца, чтобы отражать полярное сияние даже в самую долгую зиму. Теперь у северных звёзд есть ещё один огонёк — золотой свет твоей короны».",
	},
	{
		"subtitle": "О союзе Попухово и Севера",
		"text": "«Двери Замка из Розового Камня всегда открыты для тебя и всех попушков. Возвращайся, когда захочется послушать тихий снегопад, погреться у свечей или вновь взглянуть на Кристалл Памяти».",
	},
]

const SNEZHIK_GUEST_LINES: Array[String] = [
	"«Пиии-фрр! Добро пожаловать в Замок из Розового Камня! Снежинки здесь мягкие, словно сахарная пудра!»",
	"«Слышал, Снежинка в Попухово научилась кататься по пруду и обожает клубничные пироги! Передавай ей самый пушистый привет!»",
	"«Если долго смотреть на северные витражи, кажется, будто сияние тихо напевает колыбельную нашему двору!»",
	"«Принц Альтаир очень ждал гостя с южной опушки — загляни к нему у северной арки, он улыбается уже с самого утра!»",
]

var return_pos: Vector2 = Vector2.ZERO
var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.0
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _spawn_grace: float = 0.75
var _ui_locked: bool = false
var _story_card_open: bool = false
var _exiting: bool = false
var _altair_chat_idx: int = 0
var _snezhik_chat_idx: int = 0
var _altar_blessing_used: bool = false

var _backdrop: RoseCastleBackdrop
var _dais_aura_layer: RoseDaisAuraLayer
var _atmosphere: RoseAtmosphereLayer
var _altair_npc: PrinceAltairNpc
var _crystal_landmark: MemoryCrystalLandmark
var _altar_landmark: IceCrownAltarLandmark
var _snezhik_guest: NorthernSnezhikGuest
var _south_arch: SouthArchExitLandmark
var _landmarks: Array[Node2D] = []

# World-space floating [E] prompt pill
var _world_prompt_panel: PanelContainer
var _world_prompt_key_lbl: Label
var _world_prompt_text_lbl: Label
var _focused_landmark: Node2D

# Top-center compact stage banner & quick return button (CanvasLayer layer 9)
var _hud_layer: CanvasLayer
var _stage_banner_panel: PanelContainer
var _stage_banner_icon: TextureRect
var _stage_banner_lbl: Label
var _return_pill_btn: Button

# Built-in Royal Storybook Dialogue Card (CanvasLayer layer 12)
var _dialogue_layer: CanvasLayer
var _dialogue_scrim: ColorRect
var _dialogue_card: PanelContainer
var _dlg_portrait_rect: TextureRect
var _dlg_speaker_lbl: Label
var _dlg_subtitle_lbl: Label
var _dlg_vision_frame: PanelContainer
var _dlg_vision_rect: TextureRect
var _dlg_body_lbl: Label
var _dlg_reward_panel: PanelContainer
var _dlg_reward_icon: TextureRect
var _dlg_reward_lbl: Label
var _dlg_page_lbl: Label
var _dlg_action_btn: Button
var _dlg_pages: Array[Dictionary] = []
var _dlg_page_idx: int = 0
var _dlg_on_complete: Callable = Callable()

var _tex_cache: Dictionary = {}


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


func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t: Texture2D = load_texture_safe(path)
	if t != null:
		_tex_cache[path] = t
	return t


static func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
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


# ==============================================================================
# VISUAL LAYERS & INTERACTIVE LANDMARK HELPER CLASSES
# ==============================================================================

class GroundShadowOval extends Node2D:
	var rx: float = 12.0
	var ry: float = 4.0
	var alpha: float = 0.24

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var col := Color(0.18, 0.09, 0.16, alpha)
		var iry: int = int(ceilf(ry))
		for dy in range(-iry, iry + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy), hw * 2.0, 1.0), col)


class RoseCastleBackdrop extends Node2D:
	var bg_texture: Texture2D
	var _bg_sprite: Sprite2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		_bg_sprite = Sprite2D.new()
		_bg_sprite.name = "RoseCastleBgSprite"
		_bg_sprite.texture = bg_texture
		_bg_sprite.centered = false
		_bg_sprite.position = Vector2.ZERO
		if bg_texture != null:
			var sz: Vector2 = bg_texture.get_size()
			if sz.x > 0.0 and sz.y > 0.0:
				_bg_sprite.scale = Vector2(ROOM_W / sz.x, ROOM_H / sz.y)
		_bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_bg_sprite)

	func _draw() -> void:
		# Seamless northern twilight plum surround beyond the 640x360 palace hall
		draw_rect(Rect2(-480.0, -360.0, ROOM_W + 960.0, ROOM_H + 720.0), Color("#2F2234"))
		if _bg_sprite == null or _bg_sprite.texture == null:
			draw_rect(Rect2(0.0, 0.0, ROOM_W, ROOM_H), Color("#B88EA8"))


class RoseDaisAuraLayer extends Node2D:
	## Tasteful, soft floor-level luminous halos hugging the sculpted octagonal marble daises
	## and a gentle golden south-archway threshold invitation (no harsh flat vector rings).
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw_soft_glow(center: Vector2, radius: float, col: Color, steps: int = 5) -> void:
		for i in range(steps):
			var t: float = float(i + 1) / float(steps)
			var r: float = radius * t
			var a: float = col.a * (1.0 - t * 0.72) / float(steps) * 2.1
			draw_circle(center, r, Color(col.r, col.g, col.b, a))

	func _draw() -> void:
		var stage: int = FluffSystem.rose_kingdom_stage
		var has_crown: bool = FluffSystem.has_ice_crown or stage >= 3

		# 1. West Octagonal Frost-Marble Dais soft glacial radiance
		var west_center := Vector2(149.0, 214.0)
		var w_pulse: float = 0.5 + 0.5 * sin(clock * 2.1)
		var w_boost: float = 1.25 if stage == 1 else (1.08 if stage >= 2 else 0.78)
		_draw_soft_glow(west_center, 36.0 + w_pulse * 3.0, Color(0.56, 0.92, 1.0, (0.09 + 0.04 * w_pulse) * w_boost), 4)
		if stage >= 2:
			_draw_soft_glow(west_center, 22.0 + w_pulse * 2.0, Color(1.0, 0.76, 0.90, 0.09 + 0.04 * w_pulse), 3)

		# 2. East Octagonal Rose-Marble Dais soft golden / crystalline radiance
		var east_center := Vector2(491.0, 216.0)
		var e_pulse: float = 0.5 + 0.5 * sin(clock * 2.3 + 1.1)
		var e_ready: bool = stage == 2 and not has_crown
		var e_boost: float = 1.32 if e_ready else (1.18 if has_crown else 0.70)
		var e_col: Color = Color(0.66, 0.94, 1.0, 1.0) if has_crown else Color(1.0, 0.84, 0.48, 1.0)
		_draw_soft_glow(east_center, 38.0 + e_pulse * 3.5, Color(e_col.r, e_col.g, e_col.b, (0.09 + 0.04 * e_pulse) * e_boost), 4)

		# 3. Delicate Rose-Compass floor shimmer at hall center
		var m_pulse: float = 0.5 + 0.5 * sin(clock * 1.4)
		_draw_soft_glow(Vector2(320.0, 222.0), 42.0, Color(1.0, 0.88, 0.94, 0.05 + 0.03 * m_pulse), 3)

		# 4. South Archway subtle golden threshold shimmer & tiny downward chevron on carpet
		var arch_p: float = 0.5 + 0.5 * sin(clock * 2.8)
		_draw_soft_glow(Vector2(320.0, 306.0), 22.0, Color(1.0, 0.88, 0.56, 0.08 + 0.04 * arch_p), 3)
		var cy: float = floorf(301.0 + sin(clock * 3.4) * 1.6)
		var chev_col := Color(1.0, 0.94, 0.72, 0.54 + 0.28 * arch_p)
		draw_rect(Rect2(316.0, cy, 2.0, 2.0), chev_col)
		draw_rect(Rect2(322.0, cy, 2.0, 2.0), chev_col)
		draw_rect(Rect2(318.0, cy + 2.0, 4.0, 2.0), chev_col)
		draw_rect(Rect2(319.0, cy + 4.0, 2.0, 1.5), chev_col)


class RoyalCandelabraProp extends Node2D:
	## Ornate Y-sorted Baroque antique-gold palace floor candelabra flanking Prince Altair.
	var prop_texture: Texture2D
	var phase: float = 0.0
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		var shadow := GroundShadowOval.new()
		shadow.rx = 11.0
		shadow.ry = 3.5
		shadow.alpha = 0.26
		add_child(shadow)

		var sp := Sprite2D.new()
		sp.texture = prop_texture
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sp.scale = Vector2(0.45, 0.45)
		sp.position = Vector2(0.0, -28.0)
		add_child(sp)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var flick: float = 0.84 + 0.16 * sin(_clock * 6.8 + phase)
		# Soft warm candlelight aura centered on the 3 lit taper flames
		draw_circle(Vector2(0.0, -49.0), 17.0, Color(1.0, 0.84, 0.42, 0.12 * flick))
		draw_circle(Vector2(0.0, -50.0), 8.5, Color(1.0, 0.93, 0.64, 0.18 * flick))
		var tips: Array[Vector2] = [Vector2(-7.0, -49.0), Vector2(0.0, -54.0), Vector2(7.0, -49.0)]
		for idx in range(tips.size()):
			var tp: Vector2 = tips[idx]
			var tf: float = 0.80 + 0.20 * sin(_clock * 8.4 + float(idx) * 1.3 + phase)
			draw_circle(tp, 3.8, Color(1.0, 0.96, 0.72, 0.26 * tf))


class RoseAtmosphereLayer extends Node2D:
	## Northern atmospheric magic: pastel aurora light-shafts across the 3 gothic stained-glass
	## windows, soft flickering wall-sconce halos, pulsing crystal & crown glints, and snowfall.
	var clock: float = 0.0
	var _flakes: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for i in range(34):
			var fi: float = float(i)
			_flakes.append({
				"x": fmod(fi * 47.3 + 19.0, ROOM_W - 24.0) + 12.0,
				"y": fmod(fi * 31.7 + 11.0, ROOM_H - 16.0),
				"vy": 9.5 + fmod(fi * 3.5, 11.5),
				"vx": -3.5 + fmod(fi * 2.7, 7.0),
				"sway": 2.8 + fmod(fi * 2.1, 5.2),
				"freq": 0.9 + fmod(fi * 0.41, 1.25),
				"phase": fi * 1.13,
				"kind": i % 3,
			})

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw_sparkle_cross(pos: Vector2, r: float, col: Color) -> void:
		var cx: float = floorf(pos.x)
		var cy: float = floorf(pos.y)
		var ir: float = floorf(r)
		draw_rect(Rect2(cx, cy - ir, 1.0, ir * 2.0 + 1.0), col)
		draw_rect(Rect2(cx - ir, cy, ir * 2.0 + 1.0, 1.0), col)

	func _draw() -> void:
		var stage: int = FluffSystem.rose_kingdom_stage
		var has_crown: bool = FluffSystem.has_ice_crown or stage >= 3
		var is_night: bool = TimeSystem.is_night()
		var aurora_mult: float = 1.18 if is_night else 0.92

		# 1. Gentle pastel aurora light-shafts slanting from the 3 gothic lancet windows
		var shaft_colors: Array[Color] = [
			Color(0.60, 0.95, 1.0, 0.095 * aurora_mult),
			Color(1.0, 0.76, 0.92, 0.095 * aurora_mult),
			Color(0.76, 0.82, 1.0, 0.090 * aurora_mult),
		]
		for wi in range(NORTH_WINDOW_XS.size()):
			var wx: float = NORTH_WINDOW_XS[wi]
			var fwi: float = float(wi)
			var sway: float = sin(clock * 0.82 + fwi * 1.4) * 4.5
			var pulse: float = 0.78 + 0.22 * sin(clock * 1.55 + fwi * 1.9)
			var base_c: Color = shaft_colors[wi % shaft_colors.size()]
			var c_win := Color(base_c.r, base_c.g, base_c.b, base_c.a * pulse)

			var shaft := PackedVector2Array([
				Vector2(wx - 17.0, 96.0),
				Vector2(wx + 17.0, 96.0),
				Vector2(wx + 36.0 + sway, 198.0),
				Vector2(wx - 24.0 + sway, 198.0),
			])
			draw_colored_polygon(shaft, c_win)

			var streak_x: float = wx + sin(clock * 1.15 + fwi * 2.1) * 7.0
			var inner := PackedVector2Array([
				Vector2(streak_x - 5.5, 62.0),
				Vector2(streak_x + 5.5, 62.0),
				Vector2(streak_x + 14.0 + sway * 0.5, 178.0),
				Vector2(streak_x - 8.0 + sway * 0.5, 178.0),
			])
			var c_alt: Color = shaft_colors[(wi + 1) % shaft_colors.size()]
			draw_colored_polygon(inner, Color(c_alt.r, c_alt.g, c_alt.b, 0.075 * pulse * aurora_mult))

		# 2. Warm flickering candlelight halos on all 6 golden wall sconces
		for si in range(WALL_SCONCE_POSITIONS.size()):
			var sp: Vector2 = WALL_SCONCE_POSITIONS[si]
			var sf: float = 0.84 + 0.16 * sin(clock * 6.4 + float(si) * 1.7)
			draw_circle(sp, 14.0, Color(1.0, 0.82, 0.38, 0.10 * sf))
			draw_circle(sp, 6.5, Color(1.0, 0.93, 0.62, 0.18 * sf))

		# 3. Orbiting glacial sparkles around the West Memory Crystal spire
		var cp: float = 0.5 + 0.5 * sin(clock * 3.0)
		draw_circle(WEST_CRYSTAL_TIP, 15.0 + cp * 2.5, Color(0.58, 0.94, 1.0, 0.13 + 0.08 * cp))
		for gi in range(4):
			var ang: float = clock * 1.35 + float(gi) * (TAU * 0.25)
			var gx: float = WEST_CRYSTAL_TIP.x + cos(ang) * 15.0
			var gy: float = WEST_CRYSTAL_TIP.y + sin(ang) * 8.0
			var ga: float = 0.46 + 0.48 * sin(clock * 4.0 + float(gi) * 1.6)
			var gcol: Color = Color(1.0, 0.84, 0.94, ga) if (stage >= 2 and gi % 2 == 1) else Color(0.84, 0.98, 1.0, ga)
			_draw_sparkle_cross(Vector2(gx, gy), 2.0 if gi % 2 == 0 else 1.0, gcol)

		# 4. East Ice Crown Forge Altar shimmer sparkles
		var ap: float = 0.5 + 0.5 * sin(clock * 2.8 + 0.9)
		var altar_col: Color = Color(0.68, 0.95, 1.0, 1.0) if has_crown else Color(1.0, 0.84, 0.44, 1.0)
		draw_circle(EAST_ALTAR_CREST, 14.0 + ap * 2.5, Color(altar_col.r, altar_col.g, altar_col.b, 0.12 + 0.08 * ap))
		if stage == 2 and not has_crown:
			for ki in range(4):
				var sa: float = -clock * 1.55 + float(ki) * (TAU * 0.25)
				var sx: float = EAST_ALTAR_CREST.x + cos(sa) * 15.0
				var sy: float = EAST_ALTAR_CREST.y + sin(sa) * 7.5
				_draw_sparkle_cross(Vector2(sx, sy), 2.0, Color(1.0, 0.93, 0.58, 0.55 + 0.38 * ap))
		elif has_crown:
			_draw_sparkle_cross(Vector2(EAST_ALTAR_CREST.x - 13.0, EAST_ALTAR_CREST.y - 10.0), 1.0, Color(1.0, 0.98, 0.84, 0.62 + 0.34 * ap))
			_draw_sparkle_cross(Vector2(EAST_ALTAR_CREST.x + 13.0, EAST_ALTAR_CREST.y - 8.0), 1.0, Color(0.76, 0.98, 1.0, 0.62 + 0.34 * (1.0 - ap)))

		# 5. Softly drifting northern frostflakes across the rose-quartz hall
		for fl: Dictionary in _flakes:
			var bx: float = float(fl["x"])
			var by: float = float(fl["y"])
			var vy: float = float(fl["vy"])
			var vx: float = float(fl["vx"])
			var sway: float = float(fl["sway"])
			var freq: float = float(fl["freq"])
			var ph: float = float(fl["phase"])
			var kind: int = int(fl["kind"])

			var fy: float = fmod(by + clock * vy, ROOM_H - 12.0) + 6.0
			var fx: float = fposmod(bx + clock * vx + sin(clock * freq + ph) * sway, ROOM_W - 20.0) + 10.0
			var edge_fade: float = clampf(minf(fy / 24.0, (ROOM_H - fy) / 24.0), 0.15, 1.0)
			var tw: float = 0.68 + 0.32 * sin(clock * 2.8 + ph)

			if kind == 0:
				_px(fx, fy, 1.5, 1.5, Color(0.96, 0.99, 1.0, 0.72 * edge_fade * tw))
			elif kind == 1:
				_draw_sparkle_cross(Vector2(fx, fy), 1.0, Color(0.84, 0.96, 1.0, 0.64 * edge_fade * tw))
			else:
				_px(fx, fy, 1.5, 1.5, Color(1.0, 0.90, 0.96, 0.62 * edge_fade * tw))


class FloatingReactionFx extends Node2D:
	## Crisp pixel-art floating heart or frost star above a character when greeted.
	var is_heart: bool = true
	var _t: float = 0.0
	const DURATION: float = 1.55

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 16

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
		var alpha: float = sin(p * PI) * 0.95
		var cx: float = floorf(sin(_t * 4.0) * 2.5)
		var cy: float = floorf(-20.0 - p * 16.0)
		if is_heart:
			var col := Color(1.0, 0.56, 0.78, alpha)
			_px(cx - 2.0, cy - 1.0, 2.0, 1.0, col)
			_px(cx + 1.0, cy - 1.0, 2.0, 1.0, col)
			_px(cx - 2.0, cy, 5.0, 1.0, col)
			_px(cx - 1.0, cy + 1.0, 3.0, 1.0, col)
			_px(cx, cy + 2.0, 1.0, 1.0, col)
		else:
			var col := Color(0.72, 0.96, 1.0, alpha)
			var hi := Color(1.0, 1.0, 1.0, alpha)
			_px(cx, cy - 2.0, 1.0, 5.0, col)
			_px(cx - 2.0, cy, 5.0, 1.0, col)
			_px(cx - 1.0, cy - 1.0, 3.0, 3.0, col)
			_px(cx, cy, 1.0, 1.0, hi)


class PrinceAltairNpc extends Node2D:
	## Prince Altair of the Northern Rose Kingdom — gentle breathing bob, rose-petal & frost
	## sparkle aura, crisp royal nameplate, and 4-stage finale quest progression.
	var owner_scene: Node2D
	var npc_texture: Texture2D
	var _sprite: Sprite2D
	var _nameplate: PanelContainer
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		var shadow := GroundShadowOval.new()
		shadow.rx = 13.0
		shadow.ry = 4.2
		shadow.alpha = 0.28
		add_child(shadow)

		_sprite = Sprite2D.new()
		_sprite.texture = npc_texture
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_sprite.scale = Vector2(0.58, 0.58)
		_sprite.position = Vector2(0.0, -23.0)
		add_child(_sprite)

		var rose_petals := CPUParticles2D.new()
		rose_petals.position = Vector2(0.0, -22.0)
		rose_petals.amount = 6
		rose_petals.lifetime = 2.6
		rose_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		rose_petals.emission_sphere_radius = 15.0
		rose_petals.gravity = Vector2(1.5, -4.5)
		rose_petals.initial_velocity_min = 2.0
		rose_petals.initial_velocity_max = 5.5
		rose_petals.scale_amount_min = 1.1
		rose_petals.scale_amount_max = 1.9
		rose_petals.color = Color(1.0, 0.70, 0.86, 0.75)
		SparkleFx.style(rose_petals, "petal")
		add_child(rose_petals)

		var frost_sparkles := CPUParticles2D.new()
		frost_sparkles.position = Vector2(0.0, -20.0)
		frost_sparkles.amount = 5
		frost_sparkles.lifetime = 2.2
		frost_sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		frost_sparkles.emission_sphere_radius = 14.0
		frost_sparkles.gravity = Vector2(-1.0, -5.5)
		frost_sparkles.scale_amount_min = 0.9
		frost_sparkles.scale_amount_max = 1.6
		frost_sparkles.color = Color(0.76, 0.96, 1.0, 0.80)
		SparkleFx.style(frost_sparkles, "snowflake")
		add_child(frost_sparkles)

		_nameplate = PanelContainer.new()
		_nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.z_index = 6
		_nameplate.scale = Vector2(0.45, 0.45)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.24, 0.10, 0.18, 0.92)
		sb.border_color = Color("#F0C866")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_nameplate.add_theme_stylebox_override("panel", sb)

		var lbl := PopuhovoTheme.make_label("Принц Альтаир", 14, Color("#FFF6E6"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.add_child(lbl)
		add_child(_nameplate)
		var nsz: Vector2 = _nameplate.get_combined_minimum_size()
		_nameplate.size = nsz
		_nameplate.position = Vector2(-nsz.x * 0.225, -56.0)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 34.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _sprite != null:
			_sprite.position.y = -23.0 + sin(_clock * 2.2) * 1.0
			if owner_scene != null:
				var pl_v: Variant = owner_scene.get("player")
				if pl_v is Node2D and is_instance_valid(pl_v as Node2D):
					var pl_pos: Vector2 = (pl_v as Node2D).global_position
					var dx: float = pl_pos.x - global_position.x
					if absf(dx) > 12.0 and pl_pos.distance_to(global_position) < 92.0:
						_sprite.flip_h = dx < 0.0
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.6)
		draw_circle(Vector2(0.0, -20.0), 19.0 + pulse * 2.0, Color(1.0, 0.78, 0.90, 0.08 + 0.04 * pulse))
		var stage: int = FluffSystem.rose_kingdom_stage
		if stage == 0 or stage == 3:
			var sy: float = floorf(-63.0 + sin(_clock * 4.0) * 1.8)
			draw_circle(Vector2(0.0, sy), 5.0, Color(1.0, 0.88, 0.42, 0.28 + 0.14 * pulse))
			draw_rect(Rect2(-1.0, sy - 3.0, 2.0, 7.0), Color("#FFE97D"))
			draw_rect(Rect2(-3.0, sy - 1.0, 7.0, 2.0), Color("#FFE97D"))
			draw_rect(Rect2(-1.0, sy - 1.0, 2.0, 2.0), Color("#FFFFFF"))

	func get_prompt() -> String:
		var stage: int = FluffSystem.rose_kingdom_stage
		if stage == 0:
			return "[E] Приветствовать Принца Альтаира"
		if stage == 3:
			return "[E] Принц Альтаир — церемония дружбы ★"
		return "[E] Поговорить с Принцем Альтаиром"

	func get_floating_label() -> String:
		var stage: int = FluffSystem.rose_kingdom_stage
		if stage == 0:
			return "Принц Альтаир"
		if stage == 3:
			return "Церемония короны ★"
		return "Поговорить с Альтаиром"

	func get_prompt_offset() -> Vector2:
		return Vector2(0.0, -70.0)

	func interact(p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("interact_with_altair"):
			owner_scene.call("interact_with_altair", p)


class MemoryCrystalLandmark extends Node2D:
	## West Octagonal Frost-Marble Dais: bespoke 16-bit «Кристалл Памяти Снежинки».
	var owner_scene: Node2D
	var crystal_texture: Texture2D
	var _sprite: Sprite2D
	var _clock: float = 0.0
	var _nameplate: PanelContainer

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		var shadow := GroundShadowOval.new()
		shadow.rx = 16.0
		shadow.ry = 5.0
		shadow.alpha = 0.26
		add_child(shadow)

		_sprite = Sprite2D.new()
		_sprite.texture = crystal_texture
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_sprite.scale = Vector2(0.54, 0.54)
		_sprite.position = Vector2(0.0, -32.0)
		add_child(_sprite)

		var motes := CPUParticles2D.new()
		motes.position = Vector2(0.0, -46.0)
		motes.amount = 9
		motes.lifetime = 2.0
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		motes.emission_sphere_radius = 13.0
		motes.gravity = Vector2(0.0, -7.5)
		motes.scale_amount_min = 0.9
		motes.scale_amount_max = 1.7
		motes.color = Color(0.74, 0.96, 1.0, 0.84)
		SparkleFx.style(motes, "sparkle")
		add_child(motes)

		_nameplate = PanelContainer.new()
		_nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.z_index = 5
		_nameplate.scale = Vector2(0.43, 0.43)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.11, 0.20, 0.30, 0.90)
		sb.border_color = Color("#8CE6FF")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 9
		sb.content_margin_right = 9
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_nameplate.add_theme_stylebox_override("panel", sb)

		var lbl := PopuhovoTheme.make_label("Кристалл Памяти", 13, Color("#E8FAFF"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.add_child(lbl)
		add_child(_nameplate)
		var nsz: Vector2 = _nameplate.get_combined_minimum_size()
		_nameplate.size = nsz
		_nameplate.position = Vector2(-nsz.x * 0.215, -75.0)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 36.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _sprite != null:
			# Subtle breath of northern magic shimmer
			var glow: float = 0.98 + 0.04 * sin(_clock * 2.5)
			_sprite.modulate = Color(glow, glow, 1.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		if FluffSystem.rose_kingdom_stage == 1:
			var p: float = 0.5 + 0.5 * sin(_clock * 4.2)
			var sy: float = floorf(-82.0 + sin(_clock * 3.8) * 1.8)
			draw_circle(Vector2(0.0, sy), 5.0, Color(0.56, 0.94, 1.0, 0.30 + 0.16 * p))
			draw_rect(Rect2(-1.0, sy - 3.0, 2.0, 7.0), Color("#B8F6FF"))
			draw_rect(Rect2(-3.0, sy - 1.0, 7.0, 2.0), Color("#B8F6FF"))
			draw_rect(Rect2(-1.0, sy - 1.0, 2.0, 2.0), Color("#FFFFFF"))

	func get_prompt() -> String:
		if FluffSystem.rose_kingdom_stage < 2:
			return "[E] Коснуться Кристалла Памяти Снежинки"
		return "[E] Взглянуть в Кристалл Памяти Снежинки"

	func get_floating_label() -> String:
		return "Кристалл Памяти"

	func get_prompt_offset() -> Vector2:
		return Vector2(0.0, -88.0)

	func interact(p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("interact_with_memory_crystal"):
			owner_scene.call("interact_with_memory_crystal", p)


class IceCrownAltarLandmark extends Node2D:
	## East Octagonal Rose-Marble Dais: bespoke 16-bit «Алтарь Ледяной Короны»
	## plus floating crystalline Ice Crown relic once forged!
	var owner_scene: Node2D
	var altar_texture: Texture2D
	var crown_texture: Texture2D
	var _altar_sprite: Sprite2D
	var _crown_sprite: Sprite2D
	var _clock: float = 0.0
	var _nameplate: PanelContainer
	var _forge_motes: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		var shadow := GroundShadowOval.new()
		shadow.rx = 26.0
		shadow.ry = 6.5
		shadow.alpha = 0.25
		add_child(shadow)

		_altar_sprite = Sprite2D.new()
		_altar_sprite.texture = altar_texture
		_altar_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_altar_sprite.scale = Vector2(0.50, 0.50)
		_altar_sprite.position = Vector2(0.0, -23.0)
		add_child(_altar_sprite)

		_crown_sprite = Sprite2D.new()
		_crown_sprite.texture = crown_texture
		_crown_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_crown_sprite.scale = Vector2(0.42, 0.42)
		_crown_sprite.position = Vector2(0.0, -45.0)
		_crown_sprite.visible = false
		add_child(_crown_sprite)

		_forge_motes = CPUParticles2D.new()
		_forge_motes.position = Vector2(0.0, -36.0)
		_forge_motes.amount = 9
		_forge_motes.lifetime = 2.1
		_forge_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_forge_motes.emission_sphere_radius = 15.0
		_forge_motes.gravity = Vector2(0.0, -6.5)
		_forge_motes.scale_amount_min = 0.9
		_forge_motes.scale_amount_max = 1.7
		_forge_motes.color = Color(1.0, 0.88, 0.52, 0.84)
		SparkleFx.style(_forge_motes, "star")
		add_child(_forge_motes)

		_nameplate = PanelContainer.new()
		_nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.z_index = 5
		_nameplate.scale = Vector2(0.43, 0.43)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.28, 0.13, 0.14, 0.90)
		sb.border_color = Color("#F2C65C")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 9
		sb.content_margin_right = 9
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_nameplate.add_theme_stylebox_override("panel", sb)

		var lbl := PopuhovoTheme.make_label("Алтарь Короны", 13, Color("#FFF4D4"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.add_child(lbl)
		add_child(_nameplate)
		var nsz: Vector2 = _nameplate.get_combined_minimum_size()
		_nameplate.size = nsz
		_nameplate.position = Vector2(-nsz.x * 0.215, -67.0)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 38.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		var has_crown: bool = FluffSystem.has_ice_crown or FluffSystem.rose_kingdom_stage >= 3
		if _forge_motes != null:
			_forge_motes.emitting = FluffSystem.rose_kingdom_stage >= 2
		if _crown_sprite != null:
			_crown_sprite.visible = has_crown
			if has_crown:
				_crown_sprite.position.y = -46.0 + sin(_clock * 2.6) * 2.2
		queue_redraw()

	func _draw() -> void:
		var has_crown: bool = FluffSystem.has_ice_crown or FluffSystem.rose_kingdom_stage >= 3
		if has_crown:
			var gp: float = 0.5 + 0.5 * sin(_clock * 2.8)
			draw_circle(Vector2(0.0, -46.0), 15.0 + gp * 2.0, Color(0.68, 0.96, 1.0, 0.16 + 0.09 * gp))
		if FluffSystem.rose_kingdom_stage == 2 and not has_crown:
			var p: float = 0.5 + 0.5 * sin(_clock * 4.4)
			var sy: float = floorf(-74.0 + sin(_clock * 3.9) * 1.8)
			draw_circle(Vector2(0.0, sy), 5.0, Color(1.0, 0.86, 0.42, 0.34 + 0.16 * p))
			draw_rect(Rect2(-1.0, sy - 3.0, 2.0, 7.0), Color("#FFF08A"))
			draw_rect(Rect2(-3.0, sy - 1.0, 7.0, 2.0), Color("#FFF08A"))
			draw_rect(Rect2(-1.0, sy - 1.0, 2.0, 2.0), Color("#FFFFFF"))

	func get_prompt() -> String:
		if FluffSystem.rose_kingdom_stage >= 2 and not FluffSystem.has_ice_crown:
			return "[E] Выковать Ледяную Корону Севера ★"
		return "[E] Осмотреть Алтарь Ледяной Короны"

	func get_floating_label() -> String:
		if FluffSystem.rose_kingdom_stage >= 2 and not FluffSystem.has_ice_crown:
			return "Выковать Корону ★"
		return "Алтарь Короны"

	func get_prompt_offset() -> Vector2:
		return Vector2(0.0, -80.0)

	func interact(p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("interact_with_crown_altar"):
			owner_scene.call("interact_with_crown_altar", p)


class NorthernSnezhikGuest extends Node2D:
	## Charming frosty Snezhik companion strolling around the inlaid central Rose-Compass mosaic.
	var owner_scene: Node2D
	var tex_front: Texture2D
	var tex_side: Texture2D
	var tex_back: Texture2D
	var _sprite: Sprite2D
	var _waypoints: Array[Vector2] = [
		Vector2(266.0, 224.0),
		Vector2(286.0, 248.0),
		Vector2(354.0, 248.0),
		Vector2(374.0, 222.0),
		Vector2(352.0, 192.0),
		Vector2(288.0, 192.0),
	]
	var _wp_idx: int = 1
	var _pause_timer: float = 1.6
	var _hop_clock: float = 0.0
	var _react_timer: float = 2.2
	var _happy_jump: float = 0.0
	var _interact_cd: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		var shadow := GroundShadowOval.new()
		shadow.rx = 9.0
		shadow.ry = 3.0
		shadow.alpha = 0.22
		add_child(shadow)

		_sprite = Sprite2D.new()
		_sprite.texture = tex_front
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.46, 0.46)
		_sprite.position = Vector2(0.0, -11.0)
		add_child(_sprite)

		var frost_puff := CPUParticles2D.new()
		frost_puff.position = Vector2(0.0, -12.0)
		frost_puff.amount = 4
		frost_puff.lifetime = 1.9
		frost_puff.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		frost_puff.emission_sphere_radius = 9.0
		frost_puff.gravity = Vector2(0.0, -5.0)
		frost_puff.scale_amount_min = 0.9
		frost_puff.scale_amount_max = 1.5
		frost_puff.color = Color(0.80, 0.97, 1.0, 0.78)
		SparkleFx.style(frost_puff, "snowflake")
		add_child(frost_puff)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 34.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_hop_clock += delta
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)
		if _happy_jump > 0.0:
			_happy_jump = maxf(0.0, _happy_jump - delta)

		var paused_by_ui: bool = owner_scene != null and (bool(owner_scene.get("_ui_locked")) or bool(owner_scene.get("_story_card_open")))
		var target_pos: Vector2 = _waypoints[_wp_idx]
		var to_target: Vector2 = target_pos - position
		var dist: float = to_target.length()
		var bob_y: float = 0.0

		if not paused_by_ui and dist > 2.5 and _happy_jump <= 0.0:
			var step_speed: float = 20.0
			position += to_target.normalized() * minf(dist, step_speed * delta)
			bob_y = -absf(sin(_hop_clock * 7.0)) * 2.2
			if _sprite != null:
				if to_target.y < -6.0 and absf(to_target.y) > absf(to_target.x) and tex_back != null:
					_sprite.texture = tex_back
				elif absf(to_target.x) > absf(to_target.y) * 1.15 and tex_side != null:
					_sprite.texture = tex_side
				else:
					_sprite.texture = tex_front
				if absf(to_target.x) > 1.5:
					_sprite.flip_h = to_target.x < 0.0
		else:
			if _sprite != null and tex_front != null:
				_sprite.texture = tex_front
			bob_y = sin(_hop_clock * 2.6) * 0.8
			if not paused_by_ui:
				_pause_timer -= delta
				_react_timer -= delta
				if _react_timer <= 0.0:
					var fx := FloatingReactionFx.new()
					fx.is_heart = (_wp_idx % 2 == 0)
					add_child(fx)
					_react_timer = 3.2
				if _pause_timer <= 0.0:
					_wp_idx = (_wp_idx + 1) % _waypoints.size()
					_pause_timer = 2.8 + float(_wp_idx % 3) * 0.7

		if _happy_jump > 0.0:
			var jp: float = 1.0 - (_happy_jump / 0.55)
			bob_y = -sin(jp * PI) * 8.0

		if _sprite != null:
			_sprite.position.y = -11.0 + bob_y

	func play_happy_chirp(look_at_pos: Vector2) -> void:
		_happy_jump = 0.55
		if _sprite != null:
			if tex_front != null:
				_sprite.texture = tex_front
			_sprite.flip_h = (look_at_pos.x - global_position.x) < 0.0
		var fx := FloatingReactionFx.new()
		fx.is_heart = true
		add_child(fx)

	func get_prompt() -> String:
		return "[E] Поздороваться с Северным Снежиком"

	func get_floating_label() -> String:
		return "Северный Снежик"

	func get_prompt_offset() -> Vector2:
		return Vector2(0.0, -32.0)

	func interact(p: Node) -> void:
		if _interact_cd > 0.0:
			return
		_interact_cd = 0.45
		if owner_scene != null and owner_scene.has_method("interact_with_snezhik_guest"):
			owner_scene.call("interact_with_snezhik_guest", p)


class SouthArchExitLandmark extends Node2D:
	## South Exit Archway at Vector2(320, 314) returning cleanly to Popuhovo.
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
		return "[E] Южная арка — вернуться в Попухово"

	func get_floating_label() -> String:
		return "В Попухово"

	func get_prompt_offset() -> Vector2:
		return Vector2(0.0, -44.0)

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.5, global_position)
		if owner_scene != null and owner_scene.has_method("request_exit_to_popuhovo"):
			owner_scene.call("request_exit_to_popuhovo")


# ==============================================================================
# PUBLIC API & LIFECYCLE
# ==============================================================================

func setup_rose_kingdom(p_return_pos: Vector2 = Vector2.ZERO) -> void:
	if p_return_pos != Vector2.ZERO:
		return_pos = p_return_pos
	if is_inside_tree():
		AudioSystem.set_zone("rose_kingdom")
		_refresh_stage_banner()


func get_return_pos() -> Vector2:
	return return_pos


func request_exit_to_popuhovo() -> void:
	if _exiting:
		return
	_exiting = true
	if _story_card_open:
		close_story_card(false)
	EventBus.interact_prompt_changed.emit("")
	AudioSystem.play_ui_click()
	AudioSystem.set_zone("village")
	exit_requested.emit()
	EventBus.travel_requested.emit("village", return_pos)


func request_exit_to_village() -> void:
	request_exit_to_popuhovo()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	EventBus.zone_changed.emit("rose_kingdom")
	AudioSystem.set_zone("rose_kingdom")

	_backdrop = RoseCastleBackdrop.new()
	_backdrop.name = "RoseCastleBackdrop"
	_backdrop.bg_texture = _get_tex(PATH_BG)
	_backdrop.z_index = -20
	add_child(_backdrop)

	_dais_aura_layer = RoseDaisAuraLayer.new()
	_dais_aura_layer.name = "RoseDaisAuraLayer"
	_dais_aura_layer.z_index = -5
	add_child(_dais_aura_layer)

	_ysort = Node2D.new()
	_ysort.name = "RoseKingdomYSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	# Carved Rose-Quartz South Archway Foreground Overlay (z_index = 8 ABOVE PlayerPopushok)
	var arch_tex: Texture2D = _get_tex(PATH_ARCH_FG)
	if arch_tex != null:
		var arch_fg := Sprite2D.new()
		arch_fg.name = "RoseArchForeground"
		arch_fg.texture = arch_tex
		arch_fg.centered = false
		arch_fg.position = Vector2(234.0, 262.0)
		arch_fg.scale = Vector2(0.5, 0.5)
		arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		arch_fg.z_index = 8
		add_child(arch_fg)

	_atmosphere = RoseAtmosphereLayer.new()
	_atmosphere.name = "RoseAtmosphereLayer"
	_atmosphere.z_index = 12
	add_child(_atmosphere)

	_build_room_collisions()
	_build_landmarks()
	_build_world_prompt_pill()
	_spawn_player_and_camera()
	_build_top_stage_banner()
	_build_story_dialogue_card()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.canon_expansion_updated.connect(_refresh_stage_banner)
	EventBus.game_loaded.connect(_refresh_stage_banner)
	EventBus.return_to_title_requested.connect(_on_return_to_title)

	_refresh_stage_banner()
	_update_lighting()

	var st: int = clampi(FluffSystem.rose_kingdom_stage, 0, 4)
	if st == 0:
		EventBus.toast_message.emit("Северное Королевство Альтаира · Подойди к Принцу Альтаиру на северном подиуме!")
	elif st == 1:
		EventBus.toast_message.emit("Замок из Розового Камня · Коснись Кристалла Памяти Снежинки на западном подиуме!")
	elif st == 2:
		EventBus.toast_message.emit("Замок из Розового Камня · Выкуй Ледяную Корону на восточном алтаре!")
	elif st == 3:
		EventBus.toast_message.emit("Ледяная Корона готова! Вернись к Принцу Альтаиру для торжественной церемонии!")
	else:
		EventBus.toast_message.emit("Замок из Розового Камня · Добро пожаловать, Почётный Друг Севера!")


func _exit_tree() -> void:
	if _story_card_open:
		_story_card_open = false
		EventBus.ui_modal_changed.emit(false)
	if AudioSystem.get_current_zone() == "snow_peaks":
		AudioSystem.set_zone("village")
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.canon_expansion_updated.is_connected(_refresh_stage_banner):
		EventBus.canon_expansion_updated.disconnect(_refresh_stage_banner)
	if EventBus.game_loaded.is_connected(_refresh_stage_banner):
		EventBus.game_loaded.disconnect(_refresh_stage_banner)
	if EventBus.return_to_title_requested.is_connected(_on_return_to_title):
		EventBus.return_to_title_requested.disconnect(_on_return_to_title)


# ==============================================================================
# SCENE CONSTRUCTION — COLLISIONS, LANDMARKS, PLAYER & CAMERA
# ==============================================================================

func _build_room_collisions() -> void:
	# Layer 9 (bits 1 + 8) frames the walkable palace interior cleanly within (48..592, 134..304)
	# with the south exit archway cleanly open between x=294..346 and flanked by solid stone piers.
	var bounds := StaticBody2D.new()
	bounds.name = "RoseKingdomBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		# North walls (outer wings end at y=140, raised central dais allows walking up to y=132)
		Rect2(0.0, 0.0, 240.0, 140.0),         # NW wall
		Rect2(400.0, 0.0, 240.0, 140.0),       # NE wall
		Rect2(240.0, 0.0, 160.0, 132.0),       # North center dais back wall
		# West & East perimeter walls
		Rect2(0.0, 132.0, 48.0, 228.0),        # West wall
		Rect2(592.0, 132.0, 48.0, 228.0),      # East wall
		# South walls & carved archway wing piers leaving x=294..346 open to walk UNDER the arch
		Rect2(48.0, 304.0, 190.0, 56.0),       # SW main wall
		Rect2(402.0, 304.0, 190.0, 56.0),      # SE main wall
		Rect2(238.0, 274.0, 56.0, 74.0),       # Left carved archway stone pier
		Rect2(346.0, 274.0, 56.0, 74.0),       # Right carved archway stone pier
		Rect2(292.0, 336.0, 56.0, 24.0),       # South exit steps backstop
		# Compact solid footprints for royal props (easily reachable from every side!)
		Rect2(310.0, 138.0, 20.0, 12.0),       # Prince Altair stand base
		Rect2(134.0, 210.0, 30.0, 18.0),       # West Memory Crystal chalice base
		Rect2(464.0, 206.0, 54.0, 22.0),       # East Ice Crown Altar base
		Rect2(252.0, 136.0, 16.0, 10.0),       # Left royal candelabra base
		Rect2(372.0, 136.0, 16.0, 10.0),       # Right royal candelabra base
		# Four corner sculpted marble lilac-and-rose urns
		Rect2(46.0, 132.0, 36.0, 26.0),        # NW marble urn
		Rect2(558.0, 132.0, 36.0, 26.0),       # NE marble urn
		Rect2(46.0, 276.0, 36.0, 30.0),        # SW marble urn
		Rect2(558.0, 276.0, 36.0, 30.0),       # SE marble urn
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_landmarks() -> void:
	_landmarks.clear()

	# Two ornate Y-sorted Baroque gold candelabras flanking Prince Altair on the North Dais
	var cand_tex: Texture2D = _get_tex(PATH_CANDELABRA_PROP)
	if cand_tex != null:
		var left_cand := RoyalCandelabraProp.new()
		left_cand.name = "LeftRoyalCandelabra"
		left_cand.prop_texture = cand_tex
		left_cand.phase = 0.0
		left_cand.position = LEFT_CANDELABRA_POS
		_ysort.add_child(left_cand)

		var right_cand := RoyalCandelabraProp.new()
		right_cand.name = "RightRoyalCandelabra"
		right_cand.prop_texture = cand_tex
		right_cand.phase = 2.3
		right_cand.position = RIGHT_CANDELABRA_POS
		_ysort.add_child(right_cand)

	_altair_npc = PrinceAltairNpc.new()
	_altair_npc.name = "PrinceAltairNpc"
	_altair_npc.owner_scene = self
	_altair_npc.npc_texture = _get_tex(PATH_ALTAIR_NPC)
	_altair_npc.position = ALTAIR_POS
	_ysort.add_child(_altair_npc)
	_landmarks.append(_altair_npc)

	_crystal_landmark = MemoryCrystalLandmark.new()
	_crystal_landmark.name = "MemoryCrystalLandmark"
	_crystal_landmark.owner_scene = self
	_crystal_landmark.crystal_texture = _get_tex(PATH_CRYSTAL_PROP)
	_crystal_landmark.position = MEMORY_CRYSTAL_POS
	_ysort.add_child(_crystal_landmark)
	_landmarks.append(_crystal_landmark)

	_altar_landmark = IceCrownAltarLandmark.new()
	_altar_landmark.name = "IceCrownAltarLandmark"
	_altar_landmark.owner_scene = self
	_altar_landmark.altar_texture = _get_tex(PATH_ALTAR_PROP)
	_altar_landmark.crown_texture = _get_tex(PATH_ICE_CROWN_RELIC)
	_altar_landmark.position = ICE_CROWN_ALTAR_POS
	_ysort.add_child(_altar_landmark)
	_landmarks.append(_altar_landmark)

	_snezhik_guest = NorthernSnezhikGuest.new()
	_snezhik_guest.name = "NorthernSnezhikGuest"
	_snezhik_guest.owner_scene = self
	var snezh_front: Texture2D = _get_tex(PATH_SNEZHIK_FRONT_ALT)
	if snezh_front == null:
		snezh_front = _get_tex(PATH_SNEZHIK_FRONT)
	_snezhik_guest.tex_front = snezh_front
	_snezhik_guest.tex_side = _get_tex(PATH_SNEZHIK_SIDE)
	_snezhik_guest.tex_back = _get_tex(PATH_SNEZHIK_BACK)
	_snezhik_guest.position = SNEZHIK_SPAWN_POS
	_ysort.add_child(_snezhik_guest)
	_landmarks.append(_snezhik_guest)

	_south_arch = SouthArchExitLandmark.new()
	_south_arch.name = "SouthArchExitLandmark"
	_south_arch.owner_scene = self
	_south_arch.position = SOUTH_ARCH_POS
	add_child(_south_arch)
	_landmarks.append(_south_arch)


func _build_world_prompt_pill() -> void:
	_world_prompt_panel = PanelContainer.new()
	_world_prompt_panel.name = "WorldInteractPromptPill"
	_world_prompt_panel.visible = false
	_world_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_prompt_panel.z_index = 18
	_world_prompt_panel.scale = Vector2(0.46, 0.46)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.22, 0.10, 0.17, 0.94)
	sb.border_color = Color("#F2CB64")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 11
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	_world_prompt_panel.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 7)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_prompt_panel.add_child(hbox)

	var key_pill := PanelContainer.new()
	key_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ksb := StyleBoxFlat.new()
	ksb.bg_color = Color("#F3C95B")
	ksb.border_color = Color("#6A3D12")
	ksb.set_border_width_all(2)
	ksb.set_corner_radius_all(5)
	ksb.content_margin_left = 6
	ksb.content_margin_right = 6
	ksb.content_margin_top = 1
	ksb.content_margin_bottom = 1
	key_pill.add_theme_stylebox_override("panel", ksb)
	hbox.add_child(key_pill)

	_world_prompt_key_lbl = PopuhovoTheme.make_label("E", 14, Color("#2E1405"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_world_prompt_key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_pill.add_child(_world_prompt_key_lbl)

	_world_prompt_text_lbl = PopuhovoTheme.make_label("", 14, Color("#FFF7E8"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_world_prompt_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_world_prompt_text_lbl)

	add_child(_world_prompt_panel)


func _spawn_player_and_camera() -> void:
	var p_script: Script = load(PLAYER_SCRIPT_PATH) as Script
	if p_script != null:
		var p_inst: Variant = p_script.new()
		if p_inst is PlayerPopushok:
			player = p_inst as PlayerPopushok
	if player == null:
		player = PlayerPopushok.new()
	player.name = "RoseKingdomPlayerPopushok"
	player.indoor_mode = true
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "RoseKingdomCamera"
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
# TOP-CENTER STAGE BANNER & ROYAL STORYBOOK DIALOGUE CARD (CANVASLAYERS)
# ==============================================================================

func _build_top_stage_banner() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "RoseKingdomBannerLayer"
	_hud_layer.layer = 9
	add_child(_hud_layer)

	# Sleek compact badge sitting cleanly in the top-center corridor (x ~ 485..795, y = 66..98):
	# below any temporary HUD toast (y 12..60), well above Prince Altair's nameplate (y ~ 180),
	# and cleanly clear of both the left vitals dock and right clock dock.
	var top_bar := CenterContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	top_bar.offset_top = 78.0
	top_bar.offset_bottom = 112.0
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(top_bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(row)

	_stage_banner_panel = PanelContainer.new()
	_stage_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.22, 0.11, 0.18, 0.92)
	sb.border_color = Color("#E8BF5A")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 9
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	_stage_banner_panel.add_theme_stylebox_override("panel", sb)
	row.add_child(_stage_banner_panel)

	var b_hbox := HBoxContainer.new()
	b_hbox.add_theme_constant_override("separation", 6)
	b_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	b_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_banner_panel.add_child(b_hbox)

	_stage_banner_icon = TextureRect.new()
	_stage_banner_icon.texture = _get_tex(PATH_ICON_ICE_CRYSTAL)
	_stage_banner_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage_banner_icon.custom_minimum_size = Vector2(16.0, 16.0)
	_stage_banner_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_stage_banner_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_stage_banner_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_hbox.add_child(_stage_banner_icon)

	_stage_banner_lbl = PopuhovoTheme.make_label("Розовый Замок · Этап 0/4", 12, Color("#FFF4DE"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_stage_banner_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.05, 0.09, 0.94))
	_stage_banner_lbl.add_theme_constant_override("outline_size", 2)
	_stage_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_hbox.add_child(_stage_banner_lbl)

	_return_pill_btn = Button.new()
	_return_pill_btn.text = "В Попухово"
	_style_gilded_button(_return_pill_btn, 11, Vector2(94.0, 28.0))
	_return_pill_btn.pressed.connect(request_exit_to_popuhovo)
	row.add_child(_return_pill_btn)


func _style_gilded_button(btn: Button, font_size: int = 15, min_sz: Vector2 = Vector2(148.0, 38.0)) -> void:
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

	var t_norm: Texture2D = _get_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 5, 3))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 10, 10, 4, 4))


func _build_story_dialogue_card() -> void:
	_dialogue_layer = CanvasLayer.new()
	_dialogue_layer.name = "RoseKingdomStoryDialogueLayer"
	_dialogue_layer.layer = 12
	add_child(_dialogue_layer)

	_dialogue_scrim = ColorRect.new()
	_dialogue_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dialogue_scrim.color = Color(0.09, 0.04, 0.13, 0.62)
	_dialogue_scrim.visible = false
	_dialogue_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_dialogue_layer.add_child(_dialogue_scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_scrim.add_child(center)

	_dialogue_card = PanelContainer.new()
	_dialogue_card.custom_minimum_size = Vector2(690.0, 270.0)
	_dialogue_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var royal_tex: Texture2D = _get_tex(PATH_CARD_ROYAL)
	if royal_tex != null:
		_dialogue_card.add_theme_stylebox_override("panel", _make_9slice(royal_tex, 20, 20, 20, 20, 26, 26, 22, 22))
	else:
		_dialogue_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(28, 22))
	center.add_child(_dialogue_card)

	var main_hbox := HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 20)
	main_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_dialogue_card.add_child(main_hbox)

	var portrait_col := VBoxContainer.new()
	portrait_col.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_hbox.add_child(portrait_col)

	var portrait_holder := PanelContainer.new()
	portrait_holder.custom_minimum_size = Vector2(132.0, 132.0)
	portrait_holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pframe_tex: Texture2D = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	if pframe_tex != null:
		portrait_holder.add_theme_stylebox_override("panel", _make_9slice(pframe_tex, 12, 12, 12, 12, 10, 10, 10, 10))
	else:
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color("#2C1B2E")
		psb.border_color = Color("#E7BF58")
		psb.set_border_width_all(3)
		psb.set_corner_radius_all(8)
		portrait_holder.add_theme_stylebox_override("panel", psb)
	portrait_col.add_child(portrait_holder)

	var portrait_bg := PanelContainer.new()
	var pbg_sb := StyleBoxFlat.new()
	pbg_sb.bg_color = Color("#271934")
	pbg_sb.set_corner_radius_all(4)
	pbg_sb.content_margin_left = 4
	pbg_sb.content_margin_right = 4
	pbg_sb.content_margin_top = 4
	pbg_sb.content_margin_bottom = 4
	portrait_bg.add_theme_stylebox_override("panel", pbg_sb)
	portrait_holder.add_child(portrait_bg)

	_dlg_portrait_rect = TextureRect.new()
	_dlg_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_dlg_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_dlg_portrait_rect.custom_minimum_size = Vector2(104.0, 104.0)
	portrait_bg.add_child(_dlg_portrait_rect)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 10)
	main_hbox.add_child(text_col)

	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 10)
	head_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	text_col.add_child(head_row)

	_dlg_speaker_lbl = PopuhovoTheme.make_label("Принц Альтаир", 22, Color("#3A1624"), HORIZONTAL_ALIGNMENT_LEFT, true, false)
	head_row.add_child(_dlg_speaker_lbl)

	var sub_pill := PanelContainer.new()
	var sub_sb := StyleBoxFlat.new()
	sub_sb.bg_color = Color(0.92, 0.84, 0.72, 0.92)
	sub_sb.border_color = Color("#C99642")
	sub_sb.set_border_width_all(1)
	sub_sb.set_corner_radius_all(6)
	sub_sb.content_margin_left = 8
	sub_sb.content_margin_right = 8
	sub_sb.content_margin_top = 2
	sub_sb.content_margin_bottom = 2
	sub_pill.add_theme_stylebox_override("panel", sub_sb)
	sub_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_row.add_child(sub_pill)

	_dlg_subtitle_lbl = PopuhovoTheme.make_label("Замок из Розового Камня", 12, Color("#5E3522"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	sub_pill.add_child(_dlg_subtitle_lbl)

	_dlg_vision_frame = PanelContainer.new()
	_dlg_vision_frame.visible = false
	var vsb := StyleBoxFlat.new()
	vsb.bg_color = Color("#1B243A")
	vsb.border_color = Color("#92D8F2")
	vsb.set_border_width_all(2)
	vsb.set_corner_radius_all(6)
	vsb.content_margin_left = 4
	vsb.content_margin_right = 4
	vsb.content_margin_top = 4
	vsb.content_margin_bottom = 4
	_dlg_vision_frame.add_theme_stylebox_override("panel", vsb)
	text_col.add_child(_dlg_vision_frame)

	_dlg_vision_rect = TextureRect.new()
	_dlg_vision_rect.custom_minimum_size = Vector2(450.0, 118.0)
	_dlg_vision_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_vision_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_dlg_vision_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_dlg_vision_frame.add_child(_dlg_vision_rect)

	_dlg_body_lbl = PopuhovoTheme.make_label("", 17, Color("#29150E"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_dlg_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_body_lbl.custom_minimum_size = Vector2(460.0, 86.0)
	_dlg_body_lbl.add_theme_constant_override("line_spacing", 4)
	text_col.add_child(_dlg_body_lbl)

	_dlg_reward_panel = PanelContainer.new()
	_dlg_reward_panel.visible = false
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0.98, 0.91, 0.72, 0.96)
	rsb.border_color = Color("#D69E32")
	rsb.set_border_width_all(2)
	rsb.set_corner_radius_all(7)
	rsb.content_margin_left = 10
	rsb.content_margin_right = 12
	rsb.content_margin_top = 5
	rsb.content_margin_bottom = 5
	_dlg_reward_panel.add_theme_stylebox_override("panel", rsb)
	text_col.add_child(_dlg_reward_panel)

	var r_hbox := HBoxContainer.new()
	r_hbox.add_theme_constant_override("separation", 8)
	r_hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	_dlg_reward_panel.add_child(r_hbox)

	_dlg_reward_icon = TextureRect.new()
	_dlg_reward_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dlg_reward_icon.custom_minimum_size = Vector2(22.0, 22.0)
	_dlg_reward_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dlg_reward_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r_hbox.add_child(_dlg_reward_icon)

	_dlg_reward_lbl = PopuhovoTheme.make_label("", 14, Color("#4D2306"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_dlg_reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dlg_reward_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_hbox.add_child(_dlg_reward_lbl)

	var foot_row := HBoxContainer.new()
	foot_row.add_theme_constant_override("separation", 12)
	foot_row.alignment = BoxContainer.ALIGNMENT_END
	text_col.add_child(foot_row)

	_dlg_page_lbl = PopuhovoTheme.make_label("", 13, Color("#6D4A36"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_dlg_page_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot_row.add_child(_dlg_page_lbl)

	_dlg_action_btn = Button.new()
	_dlg_action_btn.text = "Далее"
	_style_gilded_button(_dlg_action_btn, 15, Vector2(158.0, 38.0))
	_dlg_action_btn.pressed.connect(_on_story_card_advance)
	foot_row.add_child(_dlg_action_btn)


func open_story_card(pages: Array[Dictionary], on_complete: Callable = Callable()) -> void:
	if pages.is_empty():
		return
	_dlg_pages = pages
	_dlg_page_idx = 0
	_dlg_on_complete = on_complete
	_story_card_open = true
	if _world_prompt_panel != null:
		_world_prompt_panel.visible = false
	if _dialogue_scrim != null:
		_dialogue_scrim.visible = true
	EventBus.interact_prompt_changed.emit("")
	EventBus.ui_modal_changed.emit(true)
	AudioSystem.play_page_turn()
	_render_story_card_page()


func close_story_card(invoke_callback: bool = true) -> void:
	if not _story_card_open:
		return
	_story_card_open = false
	if _dialogue_scrim != null:
		_dialogue_scrim.visible = false
	var cb: Callable = _dlg_on_complete
	_dlg_on_complete = Callable()
	_dlg_pages.clear()
	EventBus.ui_modal_changed.emit(false)
	if invoke_callback and cb.is_valid():
		cb.call()
	_refresh_stage_banner()
	if player != null and is_instance_valid(player) and player.has_method("_refresh_prompt"):
		player.call("_refresh_prompt")


func _render_story_card_page() -> void:
	if _dlg_page_idx < 0 or _dlg_page_idx >= _dlg_pages.size():
		close_story_card(true)
		return
	var page: Dictionary = _dlg_pages[_dlg_page_idx]
	var speaker: String = str(page.get("speaker", "Принц Альтаир"))
	var subtitle: String = str(page.get("subtitle", "Замок из Розового Камня"))
	var body_text: String = str(page.get("text", ""))
	var portrait_path: String = str(page.get("portrait", PATH_PORTRAIT_ALTAIR))
	var vision_path: String = str(page.get("vision", ""))
	var reward_text: String = str(page.get("reward", ""))
	var reward_icon_path: String = str(page.get("reward_icon", PATH_ICON_CROWN_GOLD))
	var btn_label: String = str(page.get("button", ""))

	if _dlg_speaker_lbl != null:
		_dlg_speaker_lbl.text = speaker
	if _dlg_subtitle_lbl != null:
		_dlg_subtitle_lbl.text = subtitle
	if _dlg_body_lbl != null:
		_dlg_body_lbl.text = body_text
	if _dlg_portrait_rect != null:
		_dlg_portrait_rect.texture = _get_tex(portrait_path)

	if _dlg_vision_frame != null and _dlg_vision_rect != null:
		var has_vision: bool = not vision_path.is_empty()
		_dlg_vision_frame.visible = has_vision
		if has_vision:
			_dlg_vision_rect.texture = _get_tex(vision_path)

	if _dlg_reward_panel != null and _dlg_reward_lbl != null and _dlg_reward_icon != null:
		var has_reward: bool = not reward_text.is_empty()
		_dlg_reward_panel.visible = has_reward
		if has_reward:
			_dlg_reward_lbl.text = reward_text
			_dlg_reward_icon.texture = _get_tex(reward_icon_path)

	var total_pages: int = _dlg_pages.size()
	var is_last: bool = _dlg_page_idx >= total_pages - 1
	if _dlg_page_lbl != null:
		_dlg_page_lbl.text = "Страница %d из %d · [E]" % [_dlg_page_idx + 1, total_pages] if total_pages > 1 else "Нажми [E] или кнопку, чтобы продолжить"
	if _dlg_action_btn != null:
		if not btn_label.is_empty():
			_dlg_action_btn.text = btn_label
		else:
			_dlg_action_btn.text = "Закрыть" if is_last else "Далее"


func _on_story_card_advance() -> void:
	if not _story_card_open:
		return
	AudioSystem.play_ui_click()
	if _dlg_page_idx + 1 < _dlg_pages.size():
		_dlg_page_idx += 1
		_render_story_card_page()
	else:
		close_story_card(true)


func _refresh_stage_banner() -> void:
	var st: int = clampi(FluffSystem.rose_kingdom_stage, 0, 4)
	if _stage_banner_lbl != null:
		if st >= 4:
			_stage_banner_lbl.text = "Розовый Замок · Этап 4/4 ★"
			_stage_banner_lbl.add_theme_color_override("font_color", Color("#FFE88A"))
		else:
			_stage_banner_lbl.text = "Розовый Замок · Этап %d/4" % st
			_stage_banner_lbl.add_theme_color_override("font_color", Color("#FFF4DE"))
	if _stage_banner_icon != null:
		var ico_path: String = PATH_ICON_CROWN_GOLD if (FluffSystem.has_ice_crown or st >= 3) else PATH_ICON_ICE_CRYSTAL
		_stage_banner_icon.texture = _get_tex(ico_path)


# ==============================================================================
# 4-STAGE NORTHERN FINALE QUESTLINE & LANDMARK INTERACTIONS
# ==============================================================================

func interact_with_altair(p: Node) -> void:
	if _story_card_open:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("greet", 0.75, ALTAIR_POS)

	var stage: int = clampi(FluffSystem.rose_kingdom_stage, 0, 4)
	AudioSystem.play_story_chime()
	_spawn_sparkle_burst(ALTAIR_POS + Vector2(0.0, -24.0), Color(1.0, 0.78, 0.90, 0.96), 16)

	if stage == 0:
		var pages_0: Array[Dictionary] = [
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Северное Королевство · Встреча",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Добро пожаловать в Замок из Розового Камня, маленький хранитель из Попухово! Я Принц Альтаир — и северные звёзды давно шептали, что однажды к нам прилетит добрый пушистый гость с южной опушки».",
				"button": "Слушать дальше",
			},
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Легенда о Снежинке · Этап 1/4",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Много зим назад ласковый морозный ветер подхватил крошечную Снежинку прямо от наших розовых башен и унёс её в тёплое Попухово. Прошу, подойди к Кристаллу Памяти Снежинки на западном подиуме и коснись его лапкой — он хранит её первую колыбельную».",
				"reward": "Этап 1/4: +8 радужных пуговок и +6% к сиянию Короны!",
				"reward_icon": PATH_ICON_RAINBOW_BTN,
				"button": "К Кристаллу Памяти",
			},
		]
		open_story_card(pages_0, func() -> void:
			FluffSystem.advance_rose_kingdom(1)
			AudioSystem.play_celebrate_chord()
			_spawn_sparkle_burst(WEST_CRYSTAL_TIP, Color(0.68, 0.96, 1.0, 0.96), 18)
			EventBus.toast_message.emit("Этап 1/4! Подойди к Кристаллу Памяти Снежинки на западном подиуме.")
		)
	elif stage == 1:
		var pages_1: Array[Dictionary] = [
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Путь к Западному Подиуму · Этап 1/4",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Кристалл Памяти Снежинки тихо светится на западном мраморном подиуме слева от розовой мозаики. Подойди к нему и нажми [E], чтобы пробудить тёплое воспоминание о том, как Снежинка появилась на свет под нашим полярным сиянием».",
				"button": "Пойду к кристаллу",
			},
		]
		open_story_card(pages_1)
	elif stage == 2:
		var pages_2: Array[Dictionary] = [
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Пробуждение Памяти · Этап 2/4",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Ты разбудил самую светлую мелодию нашего замка! Видишь, как заиграли искры полярного сияния над витражами? Сердце Снежинки навсегда связало морозный Север и ягодное Попухово».",
				"button": "Далее",
			},
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Кузница Ледяной Короны",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Теперь шаг за тобой: поднимись на восточный розовый подиум к Алтарю Ледяной Короны! Пробуждённый свет Кристалла позволит выковать Ледяную Корону Дружбы — знак вечного союза двух наших земель».",
				"button": "К Алтарю Короны",
			},
		]
		open_story_card(pages_2, func() -> void:
			_spawn_sparkle_burst(EAST_ALTAR_CREST, Color(1.0, 0.88, 0.48, 0.96), 18)
			EventBus.toast_message.emit("Подойди к Алтарю Ледяной Короны на восточном подиуме!")
		)
	elif stage == 3:
		var pages_3: Array[Dictionary] = [
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Торжественная Коронация · Этап 4/4",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Ледяная Корона Севера засияла в твоих лапках чище горного хрусталя! Её иней не холодит, а бережно хранит тепло каждого друга, с которым ты делил ягоды, песни и сказки в Попухово».",
				"button": "Принять титул",
			},
			{
				"speaker": "Принц Альтаир",
				"subtitle": "Почётный Друг Северного Королевства ★",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "«Именем Замка из Розового Камня и всех северных звёзд нарекаю тебя Почётным Другом Северного Королевства! Пусть Попухово и наш розовый замок всегда идут рука об руку, а пух твоих друзей остаётся самым мягким на свете!»",
				"reward": "Финал Севера 4/4 ★ · +8 радужных пуговок · +6% к Короне · Союз двух королевств!",
				"reward_icon": PATH_ICON_CROWN_GOLD,
				"button": "Ура! ★",
			},
		]
		open_story_card(pages_3, func() -> void:
			FluffSystem.advance_rose_kingdom(4)
			AudioSystem.play_coronation_fanfare()
			_spawn_celebration_snowburst(ALTAIR_POS + Vector2(0.0, -18.0))
			_spawn_sparkle_burst(Vector2(320.0, 210.0), Color(1.0, 0.90, 0.46, 0.98), 28)
			EventBus.toast_message.emit("Почётный Друг Северного Королевства! Финал Розового Замка пройден ★")
		)
	else:
		var entry: Dictionary = ALTAIR_REPEAT_STORIES[_altair_chat_idx % ALTAIR_REPEAT_STORIES.size()]
		_altair_chat_idx = (_altair_chat_idx + 1) % ALTAIR_REPEAT_STORIES.size()
		var pages_4: Array[Dictionary] = [
			{
				"speaker": "Принц Альтаир",
				"subtitle": str(entry.get("subtitle", "Беседа у северных окон")),
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": str(entry.get("text", "")),
				"button": "Спасибо, Альтаир",
			},
		]
		open_story_card(pages_4)


func interact_with_memory_crystal(p: Node) -> void:
	if _story_card_open:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("study", 0.85, MEMORY_CRYSTAL_POS)

	AudioSystem.play_flute_melody([659.25, 783.99, 987.77, 1046.5], 0.14)
	_spawn_sparkle_burst(WEST_CRYSTAL_TIP, Color(0.68, 0.96, 1.0, 0.98), 26)
	_spawn_sparkle_burst(MEMORY_CRYSTAL_POS + Vector2(0.0, -18.0), Color(1.0, 0.78, 0.92, 0.92), 16)

	var was_before_stage2: bool = FluffSystem.rose_kingdom_stage < 2
	var reward_line: String = "Память пробуждена (Этап 2/4)! +8 радужных пуговок · Алтарь Короны пробудился!" if was_before_stage2 else "Кристалл тихо поёт колыбельную полярного сияния."

	var pages: Array[Dictionary] = [
		{
			"speaker": "Кристалл Памяти Снежинки",
			"subtitle": "Видение Северного Сияния",
			"portrait": PATH_PORTRAIT_SNEZHIK,
			"vision": PATH_MAP_VISION,
			"text": "В глубине хрустальной грани вспыхивает нежное видение: под розово-лазурными лентами сияния из пушистого сугроба впервые выглядывает крошечная Снежинка с голубой звёздочкой на лбу.",
			"button": "Смотреть дальше",
		},
		{
			"speaker": "Кристалл Памяти Снежинки",
			"subtitle": "Первая снежинка на лапке",
			"portrait": PATH_PORTRAIT_SNEZHIK,
			"vision": PATH_MAP_VISION,
			"text": "Она смеётся, ловит падающую искру и на крыльях доброго северного ветра улетает далеко на юг — туда, где пахнет спелой земляникой, горячим чаем и ждёт верный друг из Попухово.",
			"reward": reward_line,
			"reward_icon": PATH_ICON_ICE_CRYSTAL,
			"button": "Сохранить в сердце",
		},
	]
	open_story_card(pages, func() -> void:
		if FluffSystem.rose_kingdom_stage < 2:
			FluffSystem.advance_rose_kingdom(2)
			_spawn_sparkle_burst(EAST_ALTAR_CREST, Color(1.0, 0.88, 0.50, 0.95), 20)
			EventBus.toast_message.emit("Кристалл Памяти пробуждён! Теперь выкуй Ледяную Корону на восточном алтаре ★")
	)


func interact_with_crown_altar(p: Node) -> void:
	if _story_card_open:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("greet", 0.85, ICE_CROWN_ALTAR_POS)

	var stage: int = FluffSystem.rose_kingdom_stage
	var already_forged: bool = FluffSystem.has_ice_crown or stage >= 3

	if stage < 2:
		AudioSystem.play_ui_click()
		_spawn_sparkle_burst(EAST_ALTAR_CREST, Color(1.0, 0.88, 0.68, 0.80), 10)
		var locked_pages: Array[Dictionary] = [
			{
				"speaker": "Алтарь Ледяной Короны",
				"subtitle": "Зачарованный покой",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "Розово-золотой алтарь мягко дремлет под тонким слоем инея. Чтобы разбудить его хрустальное пламя, сперва поприветствуй Принца Альтаира на северном подиуме и коснись Кристалла Памяти Снежинки на западном подиуме.",
				"button": "Понятно",
			},
		]
		open_story_card(locked_pages)
		return

	if not already_forged:
		AudioSystem.play_celebrate_chord()
		_spawn_celebration_snowburst(EAST_ALTAR_CREST)
		_spawn_sparkle_burst(ICE_CROWN_ALTAR_POS + Vector2(0.0, -24.0), Color(0.74, 0.97, 1.0, 0.98), 28)

		var forge_pages: Array[Dictionary] = [
			{
				"speaker": "Провозглашение Розового Замка",
				"subtitle": "Ковка Ледяной Короны Севера ★",
				"portrait": PATH_PORTRAIT_ALTAIR,
				"text": "Лучи полярного сияния сходятся над восточным подиумом! Розовый кварц, чистый северный хрусталь и тёплая память Снежинки сплетаются в сияющую Ледяную Корону Дружбы — она звенит, словно зимние колокольчики!",
				"reward": "Получена Ледяная Корона Севера! +8 пуговок · +16% к Короне · Вернись к Альтаиру!",
				"reward_icon": PATH_ICON_CROWN_GOLD,
				"button": "Принять Корону ★",
			},
		]
		open_story_card(forge_pages, func() -> void:
			FluffSystem.advance_rose_kingdom(3)
			_spawn_celebration_snowburst(ALTAIR_POS + Vector2(0.0, -18.0))
			EventBus.toast_message.emit("Ледяная Корона Севера выкована! Поговори с Принцем Альтаиром ★")
		)
		return

	AudioSystem.play_story_chime()
	_spawn_sparkle_burst(EAST_ALTAR_CREST, Color(0.76, 0.96, 1.0, 0.95), 18)
	var after_text: String = ""
	var after_reward: String = ""
	if stage == 3:
		after_text = "Ледяная Корона Севера мягко мерцает над розовым алтарём. Принц Альтаир уже ждёт тебя в центре северного зала, чтобы завершить торжественную церемонию дружбы!"
	else:
		after_text = "Ледяная Корона Дружбы хранит ровное северное сияние. Её кристальное тепло расправляет пушок и наполняет сердце спокойной радостью."
		if not _altar_blessing_used:
			_altar_blessing_used = true
			FluffSystem.change_fluffiness(5)
			after_reward = "Северное благословение алтаря: +5% Пушёности!"

	var done_pages: Array[Dictionary] = [
		{
			"speaker": "Алтарь Ледяной Короны",
			"subtitle": "Сияние Дружбы",
			"portrait": PATH_PORTRAIT_ALTAIR,
			"text": after_text,
			"reward": after_reward,
			"reward_icon": PATH_ICON_CROWN_GOLD,
			"button": "Чудесно",
		},
	]
	open_story_card(done_pages)


func interact_with_snezhik_guest(p: Node) -> void:
	if _story_card_open:
		return
	var p_pos: Vector2 = (p as Node2D).global_position if p is Node2D else PLAYER_SPAWN_POS
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("greet", 0.70, _snezhik_guest.global_position)
	if _snezhik_guest != null:
		_snezhik_guest.play_happy_chirp(p_pos)
		_spawn_sparkle_burst(_snezhik_guest.global_position + Vector2(0.0, -14.0), Color(0.80, 0.97, 1.0, 0.95), 14)
	AudioSystem.play_chirp("snezhik")

	var line: String = SNEZHIK_GUEST_LINES[_snezhik_chat_idx % SNEZHIK_GUEST_LINES.size()]
	_snezhik_chat_idx = (_snezhik_chat_idx + 1) % SNEZHIK_GUEST_LINES.size()
	var pages: Array[Dictionary] = [
		{
			"speaker": "Северный Снежик-гость",
			"subtitle": "Обитатель Розового Двора",
			"portrait": PATH_PORTRAIT_SNEZHIK,
			"text": line,
			"button": "Пиии-мух!",
		},
	]
	open_story_card(pages)


# ==============================================================================
# PARTICLES, CAMERA, INPUT, FLOATING PROMPT & LIGHTING
# ==============================================================================

func _spawn_sparkle_burst(pos: Vector2, col: Color, amount_cnt: int = 16) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = amount_cnt
	p.lifetime = 0.85
	p.direction = Vector2.UP
	p.spread = 170.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 36.0
	p.gravity = Vector2(0.0, 14.0)
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.5
	p.color = col
	SparkleFx.style(p, "star")
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 1.15
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()


func _spawn_celebration_snowburst(origin: Vector2) -> void:
	_spawn_sparkle_burst(origin, Color(0.84, 0.98, 1.0, 0.98), 32)
	_spawn_sparkle_burst(origin + Vector2(-18.0, -8.0), Color(1.0, 0.78, 0.92, 0.96), 22)
	_spawn_sparkle_burst(origin + Vector2(18.0, -8.0), Color(1.0, 0.92, 0.52, 0.96), 22)


func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	if _ui_locked and _world_prompt_panel != null:
		_world_prompt_panel.visible = false


func _on_return_to_title() -> void:
	if _story_card_open:
		close_story_card(false)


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


func _input(event: InputEvent) -> void:
	if not _story_card_open:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		AudioSystem.play_ui_click()
		close_story_card(true)
	elif event.is_action_pressed("interact") or event.is_action_pressed("puff"):
		get_viewport().set_input_as_handled()
		_on_story_card_advance()


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked or _story_card_open:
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
	if Rect2(294.0, 94.0, 52.0, 62.0).has_point(world_pos):
		interact_with_altair(player)
		return true
	if Rect2(118.0, 158.0, 62.0, 74.0).has_point(world_pos):
		interact_with_memory_crystal(player)
		return true
	if Rect2(456.0, 168.0, 72.0, 66.0).has_point(world_pos):
		interact_with_crown_altar(player)
		return true
	if _snezhik_guest != null and world_pos.distance_to(_snezhik_guest.global_position + Vector2(0.0, -10.0)) <= 24.0:
		interact_with_snezhik_guest(player)
		return true
	if Rect2(288.0, 276.0, 64.0, 58.0).has_point(world_pos):
		request_exit_to_popuhovo()
		return true
	return false


func _update_floating_prompt() -> void:
	if _world_prompt_panel == null or player == null or not is_instance_valid(player):
		return
	if _ui_locked or _story_card_open or _exiting:
		_world_prompt_panel.visible = false
		_focused_landmark = null
		return

	var best: Node2D = null
	var best_dist: float = INTERACT_RANGE
	for lm: Node2D in _landmarks:
		if lm == null or not is_instance_valid(lm):
			continue
		var d: float = player.global_position.distance_to(lm.global_position)
		if d <= best_dist:
			best_dist = d
			best = lm

	_focused_landmark = best
	if best == null:
		_world_prompt_panel.visible = false
		return

	var label_txt: String = str(best.call("get_floating_label")) if best.has_method("get_floating_label") else "Осмотреть"
	if _world_prompt_text_lbl != null and _world_prompt_text_lbl.text != label_txt:
		_world_prompt_text_lbl.text = label_txt
		_world_prompt_panel.reset_size()
	var psz: Vector2 = _world_prompt_panel.get_combined_minimum_size()
	_world_prompt_panel.size = psz

	var offset: Vector2 = best.call("get_prompt_offset") as Vector2 if best.has_method("get_prompt_offset") else Vector2(0.0, -40.0)
	var bob: float = sin(_clock * 4.2) * 1.4
	var px: float = clampf(best.global_position.x - psz.x * 0.23, 8.0, ROOM_W - psz.x * 0.46 - 8.0)
	var py: float = clampf(best.global_position.y + offset.y + bob, 14.0, ROOM_H - 24.0)
	_world_prompt_panel.position = Vector2(px, py)
	_world_prompt_panel.visible = true


func _check_south_doorway_walkout() -> void:
	if _exiting or _spawn_grace > 0.0 or _ui_locked or _story_card_open:
		return
	if player == null or not is_instance_valid(player):
		return
	if absf(player.position.x - 320.0) <= 30.0 and player.position.y >= 318.0:
		request_exit_to_popuhovo()


func _process(delta: float) -> void:
	_clock += delta
	if _spawn_grace > 0.0:
		_spawn_grace = maxf(0.0, _spawn_grace - delta)

	if _dais_aura_layer != null:
		_dais_aura_layer.clock = _clock
		_dais_aura_layer.queue_redraw()
	if _atmosphere != null:
		_atmosphere.clock = _clock
		_atmosphere.queue_redraw()

	_update_camera_position(minf(1.0, delta * 9.0))
	_update_floating_prompt()
	_check_south_doorway_walkout()
	_update_lighting()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp: Vector2 = get_viewport().get_canvas_transform() * world_pos
	return vp / maxf(0.5, _zoom_level)


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var is_night: bool = TimeSystem.is_night()
	var night_mix: float = 0.10 if is_night else 0.0
	var virtual_res: Vector2 = get_viewport_rect().size / maxf(0.5, _zoom_level)
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick: float = 0.93 + 0.07 * sin(_clock * 5.2)
	var aura_pulse: float = 0.90 + 0.10 * sin(_clock * 2.4)
	var warm_flame := Vector4(1.0, 0.85, 0.46, 1.0)
	var aurora_cyan := Vector4(0.68, 0.94, 1.0, 1.0)
	var aurora_rose := Vector4(1.0, 0.80, 0.92, 1.0)
	var altar_gold := Vector4(0.76, 0.96, 1.0, 1.0) if FluffSystem.has_ice_crown else Vector4(1.0, 0.86, 0.56, 1.0)

	var lights: Array[Array] = [
		[Vector2(149.0, 74.0), 110.0, 0.85 * aura_pulse, aurora_cyan],
		[Vector2(320.0, 74.0), 125.0, 0.90 * aura_pulse, aurora_rose],
		[Vector2(491.0, 74.0), 110.0, 0.85 * aura_pulse, aurora_cyan],
		[LEFT_CANDELABRA_POS + Vector2(0.0, -48.0), 86.0, 0.88 * flick, warm_flame],
		[RIGHT_CANDELABRA_POS + Vector2(0.0, -48.0), 86.0, 0.88 * flick, warm_flame],
		[WEST_CRYSTAL_TIP, 114.0, 0.92 * aura_pulse, aurora_cyan],
		[EAST_ALTAR_CREST, 112.0, 0.90 * aura_pulse, altar_gold],
		[Vector2(320.0, 222.0), 150.0, 0.72, aurora_rose],
		[SOUTH_ARCH_POS, 88.0, 0.76, warm_flame],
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
