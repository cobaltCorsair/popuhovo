class_name HotSpringsScene
extends Node2D

## «Горячие источники и Пушистая сушилка» («Банный день») — Walkable 540x340 steaming
## cedar-and-stone bathhouse interior with two wadeable mineral pools (Mint & Chamomile),
## animated water ripples, rising steam clouds, 3 soaking village guests with rotating
## Popuhovo gossip bubbles, the North-Center «Пушистая сушилка» alcove granting the
## full-day «Шёлковый пух» buff, and South Exit arch back to the village.

const ROOM_W: float = 540.0
const ROOM_H: float = 340.0
const MAX_LIGHTS: int = 32

const PLAYER_SCRIPT_PATH: String = "res://src/entities/PlayerPopushok.gd"
const PATH_BG: String = "res://assets/original/interior/hot_springs_bg.png"
const PATH_STAR_ICON: String = "res://assets/original/icons/icon_star_trophy.png"

const PLAYER_SPAWN_POS: Vector2 = Vector2(270.0, 278.0)
const DRYER_POS: Vector2 = Vector2(270.0, 122.0)
const DRYER_INTERACT_RADIUS: float = 48.0
const EXIT_POS: Vector2 = Vector2(270.0, 312.0)
const EXIT_WALK_Y: float = 316.0
const EXIT_X_MIN: float = 236.0
const EXIT_X_MAX: float = 304.0

const MINT_POOL_RECT: Rect2 = Rect2(50.0, 124.0, 168.0, 146.0)
const CHAMOMILE_POOL_RECT: Rect2 = Rect2(322.0, 124.0, 168.0, 146.0)

const SOAKING_GUEST_DEFS: Array[Dictionary] = [
	{
		"id": "mint_popuh",
		"name": "Мятный",
		"sprite_file": "mint_popuh_40x40.png",
		"pos": Vector2(132.0, 206.0),
		"pool": "mint",
		"phase": 0.0,
		"flip_h": false,
		"gossip": [
			"Слышали? Дон снова пустил тыквенный паровозик!",
			"Мятный пар так нежит лапки, что хочется мурлыкать!",
			"Красотун говорит, что после баньки шёрстка сияет втрое ярче!",
		],
	},
	{
		"id": "strawberry_popuh",
		"name": "Клубничка",
		"sprite_file": "strawberry_popuh_40x40.png",
		"pos": Vector2(416.0, 188.0),
		"pool": "chamomile",
		"phase": 2.1,
		"flip_h": true,
		"gossip": [
			"А Принц Альтаир хранит хрустальную память о Снежинке…",
			"Ромашковый источник пахнет летом и тёплым мёдом ♥",
			"Говорят, Мнемопух на северной полянке помнит рождение Барьера…",
		],
	},
	{
		"id": "blueberry_popuh",
		"name": "Черничный",
		"sprite_file": "blueberry_popuh_40x40.png",
		"pos": Vector2(376.0, 234.0),
		"pool": "chamomile",
		"phase": 4.2,
		"flip_h": false,
		"gossip": [
			"После сушилки пух держится целый день!",
			"Кротик у южной опушки снова сердился на шаловливых трепухов!",
			"Главное после купания — заглянуть на подушку сушилки наверху ★",
		],
	},
]

var return_world_pos: Vector2 = Vector2.ZERO
var player: PlayerPopushok

var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.40
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _exiting: bool = false

var _backdrop: BathhouseBackdrop
var _ripples_layer: PoolRipplesLayer
var _steam_layer: BathhouseSteamLayer
var _dryer_aura: DryerAlcoveAura
var _dryer_interact: DryerAlcoveInteractable
var _exit_interact: BathhouseExitInteractable
var _guests: Array[SoakingGuestFigure] = []

var _status_pill: PanelContainer
var _status_pill_lbl: Label
var _status_pill_sb: StyleBoxFlat

var _soak_tag_panel: PanelContainer
var _soak_tag_lbl: Label
var _soak_tag_alpha: float = 0.0

var _gossip_panel: PanelContainer
var _gossip_lbl: Label
var _gossip_speaker_idx: int = 0
var _gossip_line_idx: int = 0
var _gossip_timer: float = 1.4
var _gossip_show_left: float = 0.0

var _active_pool: String = ""
var _ripple_cd: float = 0.0
var _soak_fluff_accum: float = 0.0
var _soak_needs_emit_accum: float = 0.0
var _dryer_busy: bool = false
var _why_layer: CanvasLayer
var _why_banner: PanelContainer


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


static func load_turn_sprite(filename: String) -> Texture2D:
	var candidates: Array[String] = [
		"res://assets/original/sprites/species/%s" % filename,
		"res://assets/original/sprites/turn3d/%s" % filename,
		"res://assets/original/ui/turn3d/%s" % filename,
	]
	for p: String in candidates:
		var t: Texture2D = load_texture_safe(p)
		if t != null:
			return t
	return null


# ==============================================================================
# HELPER SUBCLASSES — ARCHITECTURE, WATER RIPPLES, STEAM, GUESTS & FX
# ==============================================================================

class BathhouseBackdrop extends Node2D:
	var clock: float = 0.0
	var bg_tex: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()

		# Warm dark cedar surround outside the 540x340 room
		draw_rect(Rect2(-420.0, -320.0, ROOM_W + 840.0, ROOM_H + 640.0), Color("#170E0A"))

		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(0.0, 0.0, ROOM_W, ROOM_H), false)
		else:
			draw_rect(Rect2(0.0, 0.0, ROOM_W, ROOM_H), Color("#6D5540"))
			draw_rect(MINT_POOL_RECT, Color("#57CFC9"))
			draw_rect(CHAMOMILE_POOL_RECT, Color("#66D9C6"))

		# Animated mineral water shimmer glints across both pools
		for i in range(9):
			var fi: float = float(i)
			var shimmer_a: float = 0.14 + 0.14 * sin(clock * 2.4 + fi * 1.15)
			var mx: float = MINT_POOL_RECT.position.x + 18.0 + fmod(fi * 37.0, MINT_POOL_RECT.size.x - 36.0) + sin(clock * 1.3 + fi) * 4.0
			var my: float = MINT_POOL_RECT.position.y + 18.0 + fmod(fi * 29.0, MINT_POOL_RECT.size.y - 36.0)
			draw_rect(Rect2(floorf(mx), floorf(my), 8.0, 2.0), Color(0.86, 1.0, 0.98, shimmer_a))

			var cx: float = CHAMOMILE_POOL_RECT.position.x + 18.0 + fmod(fi * 41.0, CHAMOMILE_POOL_RECT.size.x - 36.0) + cos(clock * 1.2 + fi) * 4.0
			var cy: float = CHAMOMILE_POOL_RECT.position.y + 18.0 + fmod(fi * 31.0, CHAMOMILE_POOL_RECT.size.y - 36.0)
			draw_rect(Rect2(floorf(cx), floorf(cy), 8.0, 2.0), Color(0.96, 1.0, 0.88, shimmer_a))

		# Shoji circular window day/night glow matching our painted round shoji windows
		var win_pulse: float = 0.86 + 0.14 * sin(clock * 1.7)
		var win_col: Color = Color(0.54, 0.76, 1.0, 0.16 * win_pulse) if is_night else Color(1.0, 0.94, 0.68, 0.14 * win_pulse)
		draw_circle(Vector2(124.0, 56.0), 28.0, win_col)
		draw_circle(Vector2(416.0, 56.0), 28.0, win_col)

		# Warm flickering amber halos over the 4 bathhouse stone lamps & 2 dryer lamps
		for lp: Vector2 in [
			Vector2(54.0, 118.0),
			Vector2(486.0, 118.0),
			Vector2(48.0, 286.0),
			Vector2(492.0, 286.0),
		]:
			var flick: float = 0.84 + 0.16 * sin(clock * 5.6 + lp.x * 0.13)
			draw_circle(lp, 16.0, Color(1.0, 0.80, 0.36, 0.14 * flick))
			draw_circle(lp, 7.0, Color(1.0, 0.94, 0.64, 0.22 * flick))

		for dp: Vector2 in [Vector2(242.0, 100.0), Vector2(300.0, 100.0)]:
			var dpulse: float = 0.85 + 0.15 * sin(clock * 3.8 + dp.x * 0.1)
			draw_circle(dp, 13.0, Color(1.0, 0.88, 0.46, 0.18 * dpulse))

		# Subtle south exit welcome glow
		var exit_pulse: float = 0.72 + 0.28 * sin(clock * 2.6)
		var exit_col: Color = Color(0.32, 0.44, 0.72, 0.30) if is_night else Color(1.0, 0.92, 0.66, 0.18 * exit_pulse)
		draw_rect(Rect2(240.0, 320.0, 60.0, 18.0), exit_col)


class PoolRipplesLayer extends Node2D:
	## Animated expanding concentric water ripples + cozy wading waterline collar around the player.
	var ripples: Array[Dictionary] = []
	var player_wading: bool = false
	var player_pos: Vector2 = Vector2.ZERO
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 1

	func add_ripple(pos: Vector2, max_rx: float = 18.0, max_ry: float = 8.0, dur: float = 1.15, col: Color = Color(0.92, 1.0, 0.98, 0.72)) -> void:
		ripples.append({
			"pos": pos,
			"age": 0.0,
			"dur": dur,
			"max_rx": max_rx,
			"max_ry": max_ry,
			"col": col,
		})
		if ripples.size() > 42:
			ripples.pop_front()

	func _process(delta: float) -> void:
		clock += delta
		var i: int = ripples.size() - 1
		while i >= 0:
			var r: Dictionary = ripples[i]
			var next_age: float = float(r.get("age", 0.0)) + delta
			if next_age >= float(r.get("dur", 1.0)):
				ripples.remove_at(i)
			else:
				r["age"] = next_age
			i -= 1
		queue_redraw()

	func _draw_pixel_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var steps: int = maxi(16, int(roundf(maxf(rx, ry) * 2.2)))
		for s in range(steps):
			var ang: float = (float(s) / float(steps)) * TAU
			var px: float = floorf(center.x + cos(ang) * rx)
			var py: float = floorf(center.y + sin(ang) * ry)
			draw_rect(Rect2(px, py, 1.5, 1.5), col)

	func _draw() -> void:
		for r: Dictionary in ripples:
			var age: float = float(r.get("age", 0.0))
			var dur: float = maxf(0.1, float(r.get("dur", 1.0)))
			var t: float = clampf(age / dur, 0.0, 1.0)
			var ease_t: float = 1.0 - pow(1.0 - t, 2.0)
			var rx: float = lerpf(4.0, float(r.get("max_rx", 18.0)), ease_t)
			var ry: float = lerpf(2.0, float(r.get("max_ry", 8.0)), ease_t)
			var base_col: Color = r.get("col", Color(0.92, 1.0, 0.98, 0.72)) as Color
			var alpha: float = base_col.a * (1.0 - t) * sin(minf(t * 5.0, 1.0) * PI * 0.5)
			var col := Color(base_col.r, base_col.g, base_col.b, alpha)
			_draw_pixel_ellipse_ring(r.get("pos", Vector2.ZERO) as Vector2, rx, ry, col)

		if player_wading:
			var pulse: float = 1.0 + 0.14 * sin(clock * 4.2)
			var ring_col := Color(0.92, 1.0, 0.99, 0.56)
			_draw_pixel_ellipse_ring(player_pos + Vector2(0.0, 1.0), 8.5 * pulse, 3.6 * pulse, ring_col)


class BathhouseSteamLayer extends Node2D:
	## Soft curly pixel steam clouds drifting gently upward from both mineral pools.
	var clock: float = 0.0
	var _puffs: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 14
		var seed_idx: int = 0
		for pool_rect: Rect2 in [MINT_POOL_RECT, CHAMOMILE_POOL_RECT]:
			for k in range(11):
				seed_idx += 1
				var fx: float = float((seed_idx * 47 + k * 23) % 100) / 100.0
				var fy: float = float((seed_idx * 31 + k * 19) % 100) / 100.0
				_puffs.append({
					"base_x": pool_rect.position.x + 18.0 + fx * (pool_rect.size.x - 36.0),
					"base_y": pool_rect.position.y + 24.0 + fy * (pool_rect.size.y - 34.0),
					"phase": float(seed_idx) * 0.87,
					"speed": 9.0 + float(seed_idx % 4) * 2.6,
					"rise_h": 38.0 + float(seed_idx % 3) * 14.0,
					"size": 4.0 + float(seed_idx % 3) * 2.0,
					"tint": Color(0.92, 1.0, 0.98, 1.0) if pool_rect == MINT_POOL_RECT else Color(1.0, 0.99, 0.92, 1.0),
				})

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _draw() -> void:
		for p: Dictionary in _puffs:
			var rise_h: float = float(p.get("rise_h", 44.0))
			var spd: float = float(p.get("speed", 11.0))
			var ph: float = float(p.get("phase", 0.0))
			var progress: float = fmod((clock * spd + ph * 17.0) / rise_h, 1.0)
			var alpha: float = sin(progress * PI) * 0.28
			if alpha <= 0.01:
				continue
			var cx: float = float(p.get("base_x", 100.0)) + sin(clock * 1.45 + ph + progress * 4.2) * 6.5
			var cy: float = float(p.get("base_y", 180.0)) - progress * rise_h
			var sz: float = float(p.get("size", 5.0)) * (0.85 + 0.55 * progress)
			var tint: Color = p.get("tint", Color.WHITE) as Color
			var c_main := Color(tint.r, tint.g, tint.b, alpha)
			var c_curl := Color(tint.r, tint.g, tint.b, alpha * 0.68)

			# Soft organic steam cloudlets
			var w_main: float = sz * 2.3
			var h_main: float = sz * 1.8
			draw_texture_rect(
				SparkleFx.TEX_STEAM,
				Rect2(floorf(cx - w_main * 0.5), floorf(cy - h_main * 0.55), w_main, h_main),
				false,
				c_main
			)
			var w_curl: float = sz * 1.55
			var h_curl: float = sz * 1.25
			draw_texture_rect(
				SparkleFx.TEX_STEAM,
				Rect2(floorf(cx + sz * 0.25 - w_curl * 0.5), floorf(cy - sz * 0.65 - h_curl * 0.5), w_curl, h_curl),
				false,
				c_curl
			)


class DryerAlcoveAura extends Node2D:
	## Gentle golden shimmer circling the North-Center «Пушистая сушилка» cushion.
	var clock: float = 0.0
	var buff_active: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 2

	func _process(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.70 + 0.30 * sin(clock * 3.0)
		var ring_col: Color = Color(1.0, 0.92, 0.44, 0.24 * pulse) if buff_active else Color(1.0, 0.86, 0.52, 0.16 * pulse)
		draw_circle(Vector2(0.0, -4.0), 21.0 + 2.0 * pulse, ring_col)
		for i in range(6):
			var ang: float = clock * 1.25 + float(i) * (TAU / 6.0)
			var sx: float = floorf(cos(ang) * 18.0)
			var sy: float = floorf(-6.0 + sin(ang) * 7.5 - fmod(clock * 8.0 + float(i) * 5.0, 14.0))
			var sa: float = (0.45 + 0.35 * sin(clock * 4.2 + float(i))) * (1.0 if buff_active else 0.72)
			SparkleFx.draw_star_glint(
				self,
				Vector2(sx, sy),
				5.5 if (buff_active and i % 2 == 0) else 4.2,
				Color(1.0, 0.95, 0.62, sa),
				buff_active and i % 2 == 0
			)


class DryerBreezeFx extends Node2D:
	## Joyful 2-second swirling warm golden-feather breeze animation orbiting the player!
	const DURATION: float = 2.0
	var target_node: Node2D
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 18

	func _process(delta: float) -> void:
		_t += delta
		if target_node != null and is_instance_valid(target_node):
			global_position = target_node.global_position
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var p: float = clampf(_t / DURATION, 0.0, 1.0)
		var env: float = sin(p * PI)

		# Swirling golden warm breeze rings
		for r_idx in range(3):
			var fr: float = float(r_idx)
			var swirl_y: float = -4.0 - p * 18.0 + fr * 5.0
			var rad_x: float = 16.0 + 7.0 * sin(p * PI + fr * 0.9)
			var rad_y: float = 6.5 + 2.5 * sin(p * PI)
			var start_a: float = _t * (6.2 + fr * 1.4) + fr * 2.1
			for seg in range(10):
				var a: float = start_a + float(seg) * 0.24
				var px: float = floorf(cos(a) * rad_x)
				var py: float = floorf(swirl_y + sin(a) * rad_y)
				var seg_a: float = env * (1.0 - float(seg) / 10.0) * 0.72
				draw_rect(Rect2(px, py, 2.5, 1.5), Color(1.0, 0.92, 0.52, seg_a))

		# Swirling warm golden feathers & sparkles lifting skyward
		for i in range(14):
			var fi: float = float(i)
			var ang: float = _t * 5.2 + fi * (TAU / 14.0)
			var orbit: float = 10.0 + 14.0 * sin(p * PI * 0.85 + fi * 0.35)
			var fx: float = floorf(cos(ang) * orbit)
			var fy: float = floorf(-6.0 - p * 26.0 + sin(ang) * 7.0 - float(i % 3) * 4.0)
			var fa: float = env * (0.70 + 0.30 * sin(_t * 9.0 + fi))
			if i % 2 == 0:
				# Tiny golden pixel feather
				draw_rect(Rect2(fx - 1.0, fy, 3.0, 1.5), Color(1.0, 0.95, 0.68, fa))
				draw_rect(Rect2(fx, fy - 1.0, 1.5, 1.0), Color(1.0, 0.82, 0.34, fa))
			else:
				# Crisp luminous golden star glint
				SparkleFx.draw_star_glint(
					self,
					Vector2(fx, fy),
					6.0 if i % 4 == 1 else 4.8,
					Color(1.0, 0.95, 0.58, fa),
					i % 4 == 1
				)


class SoakingGuestFigure extends Node2D:
	## Blissfully soaking Popushok guest gently bobbing in the turquoise mineral pool.
	var species_id: String = "mint_popuh"
	var display_name: String = "Мятный"
	var sprite_file: String = "mint_popuh_front34.png"
	var pool_kind: String = "mint"
	var bob_phase: float = 0.0
	var flip_sprite: bool = false
	var gossip_lines: Array[String] = []
	var owner_scene: Node2D

	var sprite_tex: Texture2D
	var _tex: Texture2D
	var _clock: float = 0.0
	var _ripple_timer: float = 0.9

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = sprite_tex
		_ripple_timer = 0.4 + fmod(bob_phase, 1.2)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 18.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		_ripple_timer -= delta
		if _ripple_timer <= 0.0:
			_ripple_timer = 1.65 + fmod(bob_phase * 0.37, 0.75)
			if owner_scene != null and owner_scene.has_method("spawn_pool_ripple"):
				owner_scene.call("spawn_pool_ripple", global_position + Vector2(0.0, 2.0), 17.0, 7.0, 1.4)
		queue_redraw()

	func get_prompt() -> String:
		return "Поболтать: %s [E]" % display_name

	func interact(p: Node) -> void:
		AudioSystem.play_chirp(species_id)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.65, global_position)
		if owner_scene != null and owner_scene.has_method("show_guest_gossip_now"):
			owner_scene.call("show_guest_gossip_now", self)

	func _draw() -> void:
		var bob_y: float = sin(_clock * 2.1 + bob_phase) * 1.4

		# Soft underwater reflection oval
		draw_circle(Vector2(0.0, 2.0), 12.0, Color(0.18, 0.56, 0.58, 0.24))

		# Upper body of the cute chibi Popushok sitting comfortably in the mineral water
		if _tex != null:
			var tw: float = float(_tex.get_width())
			var th: float = float(_tex.get_height())
			var is_strip4: bool = (th > 0.0 and tw >= th * 3.5)
			var frame_w: float = (tw * 0.25) if is_strip4 else tw
			var draw_scale: float = 0.86 if is_strip4 else 0.44
			# Clip bottom ~24% so the guest looks genuinely submerged up to the tummy!
			var visible_h: float = th * 0.76
			var dst_w: float = frame_w * draw_scale
			var dst_h: float = visible_h * draw_scale
			var src := Rect2(0.0, 0.0, frame_w, visible_h)
			var dst := Rect2(-dst_w * 0.5, -dst_h + 2.0 + bob_y, dst_w, dst_h)
			if flip_sprite:
				dst = Rect2(dst_w * 0.5, -dst_h + 2.0 + bob_y, -dst_w, dst_h)
			draw_texture_rect_region(_tex, dst, src)
		else:
			draw_circle(Vector2(0.0, -7.0 + bob_y), 9.0, Color("#B4F4E4"))

		# Turquoise water surface & gentle white foam collar right along the waterline
		var water_tint: Color = Color(0.36, 0.84, 0.82, 0.62) if pool_kind == "mint" else Color(0.46, 0.88, 0.80, 0.62)
		draw_rect(Rect2(-13.0, 1.0, 26.0, 4.0), water_tint)
		var foam_shift: float = floorf(sin(_clock * 3.0 + bob_phase) * 1.5)
		draw_rect(Rect2(-11.0 + foam_shift, 0.0, 7.0, 1.5), Color(0.94, 1.0, 0.99, 0.74))
		draw_rect(Rect2(3.0 - foam_shift, 0.0, 8.0, 1.5), Color(0.94, 1.0, 0.99, 0.74))
		draw_rect(Rect2(-6.0, 2.0, 12.0, 1.0), Color(0.90, 1.0, 0.98, 0.45))


class DryerAlcoveInteractable extends Node2D:
	var owner_scene: Node2D

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		# 30.0 + PlayerPopushok sensor radius (18.0) = 48.0 px exact!
		shape.radius = 30.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "Пушистая сушилка · Шёлковый пух [E]"

	func interact(_p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("trigger_fluff_dryer"):
			owner_scene.call("trigger_fluff_dryer")


class BathhouseExitInteractable extends Node2D:
	var owner_scene: Node2D

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 20.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "Выйти в деревню Попухово [E]"

	func interact(_p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("request_exit_to_village"):
			owner_scene.call("request_exit_to_village")


# ==============================================================================
# LIFECYCLE & PUBLIC API
# ==============================================================================

func setup_hot_springs(p_return_pos: Vector2 = Vector2.ZERO) -> void:
	if p_return_pos != Vector2.ZERO:
		return_world_pos = p_return_pos
	if is_inside_tree():
		AudioSystem.set_zone("hot_springs")
		_refresh_status_pill()


func get_return_pos() -> Vector2:
	return return_world_pos


func is_player_in_mint_pool() -> bool:
	return _active_pool == "mint"


func is_player_in_chamomile_pool() -> bool:
	return _active_pool == "chamomile"


func get_active_pool_name() -> String:
	return _active_pool


func spawn_pool_ripple(pos: Vector2, max_rx: float = 18.0, max_ry: float = 8.0, dur: float = 1.15) -> void:
	if _ripples_layer != null:
		_ripples_layer.add_ripple(pos, max_rx, max_ry, dur)


func request_exit_to_village() -> void:
	if _exiting:
		return
	_exiting = true
	EventBus.interact_prompt_changed.emit("")
	AudioSystem.play_ui_click()
	AudioSystem.set_zone("village")
	EventBus.hot_springs_exit_requested.emit()


func trigger_fluff_dryer() -> void:
	if _dryer_busy or _exiting:
		return
	_dryer_busy = true

	FluffSystem.apply_bathhouse_silk_buff()
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(
		"Шёлковый пух на весь день! Шёрстка сияет и почти не теряет пушёность!"
	)
	_refresh_status_pill()

	var fx := DryerBreezeFx.new()
	fx.name = "DryerBreezeFx"
	if player != null and is_instance_valid(player):
		fx.target_node = player
		fx.global_position = player.global_position
		if player.has_method("play_interaction_emote"):
			player.play_interaction_emote("groom", 1.8, DRYER_POS)
		if player.visual != null and player.visual.has_method("trigger_puff"):
			player.visual.trigger_puff("Пух сияет ★")
	else:
		fx.global_position = DRYER_POS
	add_child(fx)

	_spawn_golden_feather_burst(DRYER_POS + Vector2(0.0, -8.0))

	var unlock_timer := Timer.new()
	unlock_timer.one_shot = true
	unlock_timer.wait_time = DryerBreezeFx.DURATION
	add_child(unlock_timer)
	unlock_timer.timeout.connect(func() -> void:
		_dryer_busy = false
		if is_instance_valid(unlock_timer):
			unlock_timer.queue_free()
	)
	unlock_timer.start()


func show_guest_gossip_now(guest: SoakingGuestFigure) -> void:
	var idx: int = _guests.find(guest)
	if idx < 0:
		return
	_gossip_speaker_idx = idx
	if not guest.gossip_lines.is_empty():
		var line: String = guest.gossip_lines[_gossip_line_idx % guest.gossip_lines.size()]
		_gossip_line_idx += 1
		_display_gossip_bubble(guest, line, 4.6)
		_gossip_timer = 5.4


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioSystem.set_zone("hot_springs")
	EventBus.zone_changed.emit("hot_springs")

	_backdrop = BathhouseBackdrop.new()
	_backdrop.name = "BathhouseBackdrop"
	_backdrop.bg_tex = load_texture_safe(PATH_BG)
	_backdrop.z_index = -20
	add_child(_backdrop)

	_ripples_layer = PoolRipplesLayer.new()
	_ripples_layer.name = "PoolRipplesLayer"
	add_child(_ripples_layer)

	_ysort = Node2D.new()
	_ysort.name = "HotSpringsYSort"
	_ysort.y_sort_enabled = true
	_ysort.z_index = 2
	add_child(_ysort)

	_steam_layer = BathhouseSteamLayer.new()
	_steam_layer.name = "BathhouseSteamLayer"
	add_child(_steam_layer)

	_build_room_collisions()
	_build_dryer_alcove()
	_build_exit_arch()
	_spawn_soaking_guests()
	_spawn_player_and_camera()
	_build_status_pill()
	_build_floating_tags()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.canon_expansion_updated.connect(_refresh_status_pill)
	EventBus.day_changed.connect(_on_day_changed)
	EventBus.game_loaded.connect(_refresh_status_pill)

	_refresh_status_pill()
	_build_why_banner()
	_update_lighting()

	EventBus.toast_message.emit(
		"Горячие источники Попухово · Заходи прямо в воду или в Пушистую сушилку!"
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
	if EventBus.canon_expansion_updated.is_connected(_refresh_status_pill):
		EventBus.canon_expansion_updated.disconnect(_refresh_status_pill)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.game_loaded.is_connected(_refresh_status_pill):
		EventBus.game_loaded.disconnect(_refresh_status_pill)


# ==============================================================================
# SCENE CONSTRUCTION
# ==============================================================================

func _build_room_collisions() -> void:
	# Perimeter walls keeping x in 24..516 and y in 88..318, with South Exit opening x: 236..304.
	# Neither mineral pool has collision so the player can wade freely into both springs!
	var bounds := StaticBody2D.new()
	bounds.name = "HotSpringsBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		Rect2(0.0, 0.0, 540.0, 88.0),      # North cedar wall (y >= 88)
		Rect2(0.0, 88.0, 24.0, 252.0),     # West stone wall (x >= 24)
		Rect2(516.0, 88.0, 24.0, 252.0),   # East stone wall (x <= 516)
		Rect2(24.0, 314.0, 212.0, 26.0),   # South-West parapet wall (x: 24..236, y <= 314)
		Rect2(304.0, 314.0, 212.0, 26.0),  # South-East parapet wall (x: 304..516, y <= 314)
		Rect2(236.0, 328.0, 68.0, 14.0),   # South Exit outer stopper (allows crossing y > 316)
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_dryer_alcove() -> void:
	_dryer_aura = DryerAlcoveAura.new()
	_dryer_aura.name = "DryerAlcoveAura"
	_dryer_aura.position = DRYER_POS
	add_child(_dryer_aura)

	_dryer_interact = DryerAlcoveInteractable.new()
	_dryer_interact.name = "DryerAlcoveInteractable"
	_dryer_interact.owner_scene = self
	_dryer_interact.position = DRYER_POS
	add_child(_dryer_interact)

	# Twin side-post StaticBody2D colliders framing the North «Пушистая сушилка» alcove
	var post_body := StaticBody2D.new()
	post_body.name = "DryerAlcoveSidePosts"
	post_body.collision_layer = 1
	post_body.collision_mask = 0
	for post_r: Rect2 in [
		Rect2(208.0, 92.0, 13.0, 30.0),
		Rect2(319.0, 92.0, 13.0, 30.0),
	]:
		var pcol := CollisionShape2D.new()
		var psh := RectangleShape2D.new()
		psh.size = post_r.size
		pcol.shape = psh
		pcol.position = post_r.position + post_r.size * 0.5
		post_body.add_child(pcol)
	add_child(post_body)

	# Foreground walk-under carved cedar lattice canopy overlay (hot_springs_bg.png is 1080x680 -> 0.5x scale)
	var bg_tex: Texture2D = _backdrop.bg_tex if _backdrop != null else load_texture_safe(PATH_BG)
	if bg_tex != null:
		var canopy := Sprite2D.new()
		canopy.name = "DryerAlcoveCanopyOverlay"
		canopy.texture = bg_tex
		canopy.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		canopy.centered = false
		canopy.region_enabled = true
		canopy.region_rect = Rect2(416.0, 28.0, 248.0, 72.0)
		canopy.position = Vector2(208.0, 14.0)
		canopy.scale = Vector2(0.5, 0.5)
		canopy.z_as_relative = false
		canopy.z_index = 8
		add_child(canopy)


func _build_exit_arch() -> void:
	_exit_interact = BathhouseExitInteractable.new()
	_exit_interact.name = "HotSpringsExitArch"
	_exit_interact.owner_scene = self
	_exit_interact.position = EXIT_POS
	add_child(_exit_interact)

	# Foreground south-parapet flanking strips framing the open exit walkway (x: 248..292)
	var bg_tex: Texture2D = _backdrop.bg_tex if _backdrop != null else load_texture_safe(PATH_BG)
	if bg_tex != null:
		for strip_spec: Array in [
			["SouthParapetOverlayLeft", Rect2(0.0, 620.0, 496.0, 60.0), Vector2(0.0, 310.0)],
			["SouthParapetOverlayRight", Rect2(584.0, 620.0, 496.0, 60.0), Vector2(292.0, 310.0)],
		]:
			var strip := Sprite2D.new()
			strip.name = str(strip_spec[0])
			strip.texture = bg_tex
			strip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			strip.centered = false
			strip.region_enabled = true
			strip.region_rect = strip_spec[1] as Rect2
			strip.position = strip_spec[2] as Vector2
			strip.scale = Vector2(0.5, 0.5)
			strip.z_as_relative = false
			strip.z_index = 8
			add_child(strip)


func _spawn_soaking_guests() -> void:
	_guests.clear()
	for gdef: Dictionary in SOAKING_GUEST_DEFS:
		var guest := SoakingGuestFigure.new()
		guest.name = "Guest_%s" % str(gdef.get("id", "popuh"))
		guest.species_id = str(gdef.get("id", "mint_popuh"))
		guest.display_name = str(gdef.get("name", "Гость"))
		guest.sprite_file = str(gdef.get("sprite_file", "mint_popuh_front34.png"))
		guest.sprite_tex = load_turn_sprite(guest.sprite_file)
		guest.pool_kind = str(gdef.get("pool", "mint"))
		guest.bob_phase = float(gdef.get("phase", 0.0))
		guest.flip_sprite = bool(gdef.get("flip_h", false))
		guest.owner_scene = self
		var raw_lines: Variant = gdef.get("gossip", [])
		var typed_lines: Array[String] = []
		if raw_lines is Array:
			for ln: Variant in (raw_lines as Array):
				typed_lines.append(str(ln))
		guest.gossip_lines = typed_lines
		guest.position = gdef.get("pos", Vector2(100.0, 170.0)) as Vector2
		_ysort.add_child(guest)
		_guests.append(guest)


func _spawn_player_and_camera() -> void:
	var p_script: Script = load(PLAYER_SCRIPT_PATH) as Script
	if p_script != null:
		var p_inst: Variant = p_script.new()
		if p_inst is PlayerPopushok:
			player = p_inst as PlayerPopushok
	if player == null:
		player = PlayerPopushok.new()
	player.name = "HotSpringsPlayerPopushok"
	player.indoor_mode = true
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "HotSpringsCamera"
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


func _build_why_banner() -> void:
	_why_layer = CanvasLayer.new()
	_why_layer.name = "HotSpringsWhyLayer"
	_why_layer.layer = 12
	add_child(_why_layer)

	var wrap := CenterContainer.new()
	wrap.anchor_left = 0.0
	wrap.anchor_right = 1.0
	wrap.anchor_top = 0.0
	wrap.anchor_bottom = 0.0
	wrap.offset_top = 18.0
	wrap.offset_left = 290.0
	wrap.offset_right = -290.0
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_why_layer.add_child(wrap)

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_hot_springs",
		"Горячие источники",
		"Искупайся в мятном или ромашковом источнике, чтобы стать идеально чистым, а потом загляни на «Пушистую сушилку» наверху ради бонуса на весь день!"
	)
	_why_banner.custom_minimum_size = Vector2(460.0, 0.0)
	wrap.add_child(_why_banner)


func _build_status_pill() -> void:
	_status_pill = PanelContainer.new()
	_status_pill.name = "BathhouseStatusPill"
	_status_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_pill.z_index = 22
	_status_pill.scale = Vector2(0.5, 0.5)

	_status_pill_sb = StyleBoxFlat.new()
	_status_pill_sb.bg_color = Color(0.24, 0.13, 0.08, 0.92)
	_status_pill_sb.border_color = Color("#E8BC52")
	_status_pill_sb.set_border_width_all(2)
	_status_pill_sb.set_corner_radius_all(8)
	_status_pill_sb.content_margin_left = 12
	_status_pill_sb.content_margin_right = 12
	_status_pill_sb.content_margin_top = 3
	_status_pill_sb.content_margin_bottom = 4
	_status_pill.add_theme_stylebox_override("panel", _status_pill_sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_pill.add_child(hbox)

	var star_tex: Texture2D = load_texture_safe(PATH_STAR_ICON)
	if star_tex != null:
		var ico := TextureRect.new()
		ico.texture = star_tex
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(16.0, 16.0)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(ico)

	_status_pill_lbl = PopuhovoTheme.make_label(
		"Загляни в Пушистую сушилку наверху!",
		14,
		Color("#FFF5DA"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_status_pill_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_status_pill_lbl)

	add_child(_status_pill)
	_position_status_pill()


func _position_status_pill() -> void:
	if _status_pill == null:
		return
	var psz: Vector2 = _status_pill.get_combined_minimum_size()
	_status_pill.size = psz
	_status_pill.position = Vector2(ROOM_W * 0.5 - psz.x * 0.25, 8.0)


func _refresh_status_pill() -> void:
	var has_buff: bool = FluffSystem.has_bathhouse_silk_buff()
	if _dryer_aura != null:
		_dryer_aura.buff_active = has_buff
	if _status_pill_lbl == null or _status_pill_sb == null:
		return
	if has_buff:
		_status_pill_lbl.text = "Шёлковый пух активен ★"
		_status_pill_lbl.add_theme_color_override("font_color", Color("#FFE87A"))
		_status_pill_sb.bg_color = Color(0.28, 0.16, 0.06, 0.95)
		_status_pill_sb.border_color = Color("#FFD85C")
	else:
		_status_pill_lbl.text = "Загляни в Пушистую сушилку наверху!"
		_status_pill_lbl.add_theme_color_override("font_color", Color("#FFF4DA"))
		_status_pill_sb.bg_color = Color(0.22, 0.12, 0.08, 0.92)
		_status_pill_sb.border_color = Color("#D9A84E")
	_position_status_pill()


func _build_floating_tags() -> void:
	# Cozy soaking status tag floating gently above the player while wading in a spring
	_soak_tag_panel = PanelContainer.new()
	_soak_tag_panel.name = "SoakingStatusTag"
	_soak_tag_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_soak_tag_panel.z_index = 24
	_soak_tag_panel.scale = Vector2(0.46, 0.46)
	_soak_tag_panel.visible = false

	var tag_sb := StyleBoxFlat.new()
	tag_sb.bg_color = Color(0.11, 0.28, 0.30, 0.90)
	tag_sb.border_color = Color("#9CF2E6")
	tag_sb.set_border_width_all(2)
	tag_sb.set_corner_radius_all(8)
	tag_sb.content_margin_left = 10
	tag_sb.content_margin_right = 10
	tag_sb.content_margin_top = 3
	tag_sb.content_margin_bottom = 4
	_soak_tag_panel.add_theme_stylebox_override("panel", tag_sb)

	_soak_tag_lbl = PopuhovoTheme.make_label(
		"Мятный источник · Шёрстка нежится в тепле",
		13,
		Color("#EFFFFC"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_soak_tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_soak_tag_panel.add_child(_soak_tag_lbl)
	add_child(_soak_tag_panel)

	# Rotating warm parchment gossip speech bubble above soaking village guests
	_gossip_panel = PanelContainer.new()
	_gossip_panel.name = "GuestGossipBubble"
	_gossip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gossip_panel.z_index = 23
	_gossip_panel.scale = Vector2(0.45, 0.45)
	_gossip_panel.visible = false

	var g_sb := StyleBoxFlat.new()
	g_sb.bg_color = Color(1.0, 0.97, 0.89, 0.96)
	g_sb.border_color = Color("#B57B3A")
	g_sb.set_border_width_all(2)
	g_sb.set_corner_radius_all(8)
	g_sb.content_margin_left = 10
	g_sb.content_margin_right = 10
	g_sb.content_margin_top = 4
	g_sb.content_margin_bottom = 5
	_gossip_panel.add_theme_stylebox_override("panel", g_sb)

	_gossip_lbl = PopuhovoTheme.make_label(
		"",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	_gossip_lbl.custom_minimum_size = Vector2(180.0, 0.0)
	_gossip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_gossip_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gossip_panel.add_child(_gossip_lbl)
	add_child(_gossip_panel)


# ==============================================================================
# LOOP — POOLS, GOSSIP BUBBLES, EXIT TRIGGER, CAMERA & LIGHTING
# ==============================================================================

func _process(delta: float) -> void:
	_clock += delta
	if _backdrop != null:
		_backdrop.clock = _clock
		_backdrop.queue_redraw()
	_update_soaking_state(delta)
	_update_gossip_bubbles(delta)
	_check_walk_exit()
	_update_camera_position(minf(1.0, delta * 9.0))
	_update_lighting()


func _update_soaking_state(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return

	var ppos: Vector2 = player.position
	var new_pool: String = ""
	if MINT_POOL_RECT.has_point(ppos):
		new_pool = "mint"
	elif CHAMOMILE_POOL_RECT.has_point(ppos):
		new_pool = "chamomile"

	if new_pool != _active_pool:
		var was_empty: bool = _active_pool.is_empty()
		_active_pool = new_pool
		if not _active_pool.is_empty() and was_empty:
			AudioSystem.play_wash_splash()
			spawn_pool_ripple(ppos + Vector2(0.0, 1.0), 22.0, 9.5, 0.95)
			spawn_pool_ripple(ppos + Vector2(0.0, 1.0), 14.0, 6.0, 0.65)
			_ripple_cd = 0.25

	var in_pool: bool = not _active_pool.is_empty()
	if _ripples_layer != null:
		_ripples_layer.player_wading = in_pool
		_ripples_layer.player_pos = ppos

	if in_pool:
		_ripple_cd -= delta
		var moving: bool = player.velocity.length() > 6.0
		if _ripple_cd <= 0.0:
			spawn_pool_ripple(ppos + Vector2(0.0, 1.0), 19.0 if moving else 16.0, 8.0 if moving else 6.8, 1.1)
			_ripple_cd = 0.24 if moving else 0.56

		# Gently restore cleanliness, groom, energy & fluffiness while soaking
		FluffSystem.cleanliness = clampf(FluffSystem.cleanliness + 6.5 * delta, 0.0, 100.0)
		FluffSystem.groom = clampf(FluffSystem.groom + 3.5 * delta, 0.0, 100.0)
		FluffSystem.energy = clampf(FluffSystem.energy + 3.0 * delta, 0.0, 100.0)

		_soak_fluff_accum += delta
		if _soak_fluff_accum >= 1.25:
			_soak_fluff_accum -= 1.25
			if FluffSystem.fluffiness < 100:
				FluffSystem.change_fluffiness(1)

		_soak_needs_emit_accum += delta
		if _soak_needs_emit_accum >= 0.45:
			_soak_needs_emit_accum = 0.0
			EventBus.needs_changed.emit(
				int(roundf(FluffSystem.hunger)),
				int(roundf(FluffSystem.groom)),
				int(roundf(FluffSystem.cleanliness)),
				int(roundf(FluffSystem.energy))
			)

		if _soak_tag_lbl != null:
			if _active_pool == "mint":
				_soak_tag_lbl.text = "Мятный источник · Шёрстка нежится в тепле"
			else:
				_soak_tag_lbl.text = "Ромашковый источник · Шёрстка нежится в тепле"

		_soak_tag_alpha = move_toward(_soak_tag_alpha, 1.0, delta * 4.5)
	else:
		_soak_fluff_accum = 0.0
		_soak_needs_emit_accum = 0.0
		_soak_tag_alpha = move_toward(_soak_tag_alpha, 0.0, delta * 5.0)

	if _soak_tag_panel != null:
		_soak_tag_panel.visible = _soak_tag_alpha > 0.02
		if _soak_tag_panel.visible:
			_soak_tag_panel.modulate.a = _soak_tag_alpha
			var tsz: Vector2 = _soak_tag_panel.get_combined_minimum_size()
			_soak_tag_panel.size = tsz
			var half_w: float = tsz.x * 0.23
			var tx: float = clampf(ppos.x - half_w, 12.0, ROOM_W - tsz.x * 0.46 - 12.0)
			var ty: float = clampf(ppos.y - 34.0 + sin(_clock * 2.6) * 1.2, 28.0, ROOM_H - 36.0)
			_soak_tag_panel.position = Vector2(tx, ty)


func _update_gossip_bubbles(delta: float) -> void:
	if _guests.is_empty() or _gossip_panel == null:
		return

	if _gossip_show_left > 0.0:
		_gossip_show_left = maxf(0.0, _gossip_show_left - delta)
		var alpha: float = clampf(_gossip_show_left * 2.5, 0.0, 1.0)
		_gossip_panel.modulate.a = alpha
		if _gossip_show_left <= 0.0:
			_gossip_panel.visible = false
	else:
		_gossip_timer -= delta
		if _gossip_timer <= 0.0:
			var guest: SoakingGuestFigure = _guests[_gossip_speaker_idx % _guests.size()]
			if not guest.gossip_lines.is_empty():
				var line_i: int = int(floori(float(_gossip_line_idx) / float(_guests.size()))) % guest.gossip_lines.size()
				var line: String = guest.gossip_lines[line_i]
				_display_gossip_bubble(guest, line, 4.4)
			_gossip_speaker_idx = (_gossip_speaker_idx + 1) % _guests.size()
			_gossip_line_idx += 1
			_gossip_timer = 5.6


func _display_gossip_bubble(guest: SoakingGuestFigure, text: String, duration: float) -> void:
	if _gossip_panel == null or _gossip_lbl == null or guest == null:
		return
	_gossip_lbl.text = "%s: «%s»" % [guest.display_name, text]
	_gossip_panel.visible = true
	_gossip_panel.modulate.a = 1.0
	_gossip_show_left = duration
	var gsz: Vector2 = _gossip_panel.get_combined_minimum_size()
	_gossip_panel.size = gsz
	var draw_w: float = gsz.x * 0.45
	var draw_h: float = gsz.y * 0.45
	var gx: float = clampf(guest.position.x - draw_w * 0.5, 10.0, ROOM_W - draw_w - 10.0)
	var gy: float = clampf(guest.position.y - 24.0 - draw_h, 28.0, ROOM_H - draw_h - 14.0)
	_gossip_panel.position = Vector2(gx, gy)


func _check_walk_exit() -> void:
	if _exiting or _ui_locked or player == null or not is_instance_valid(player):
		return
	var ppos: Vector2 = player.position
	if ppos.y > EXIT_WALK_Y and ppos.x >= EXIT_X_MIN and ppos.x <= EXIT_X_MAX:
		request_exit_to_village()


func _spawn_golden_feather_burst(pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 20
	p.lifetime = 0.95
	p.direction = Vector2.UP
	p.spread = 175.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 36.0
	p.gravity = Vector2(0.0, 10.0)
	p.scale_amount_min = 1.3
	p.scale_amount_max = 2.6
	p.color = Color(1.0, 0.92, 0.48, 0.96)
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


func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_day_changed(_day_of_season: int, _season_id: String, _total_days: int, _year: int) -> void:
	_refresh_status_pill()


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
		var mb: InputEventMouseButton = event as InputEventMouseButton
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
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.16)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.16)


func _try_click_interact(world_pos: Vector2) -> bool:
	if Rect2(216.0, 80.0, 108.0, 66.0).has_point(world_pos):
		trigger_fluff_dryer()
		return true

	if Rect2(236.0, 294.0, 68.0, 44.0).has_point(world_pos):
		request_exit_to_village()
		return true

	for guest: SoakingGuestFigure in _guests:
		if world_pos.distance_to(guest.position + Vector2(0.0, -8.0)) <= 22.0:
			guest.interact(player)
			return true

	return false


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

	var flick: float = 0.94 + 0.06 * sin(_clock * 4.4)
	var warm_lamp := Vector4(1.0, 0.84, 0.44, 1.0)
	var win_col := Vector4(0.66, 0.84, 1.0, 1.0) if is_night else Vector4(1.0, 0.94, 0.76, 1.0)
	var lights: Array[Array] = [
		[Vector2(115.0, 46.0), 96.0, 0.84, win_col],
		[Vector2(425.0, 46.0), 96.0, 0.84, win_col],
		[DRYER_POS + Vector2(0.0, -10.0), 124.0, 0.94, Vector4(1.0, 0.90, 0.52, 1.0)],
		[MINT_POOL_RECT.get_center(), 132.0, 0.80, Vector4(0.56, 0.98, 0.92, 1.0)],
		[CHAMOMILE_POOL_RECT.get_center(), 132.0, 0.80, Vector4(0.76, 0.98, 0.84, 1.0)],
		[Vector2(54.0, 118.0), 78.0, 0.88 * flick, warm_lamp],
		[Vector2(486.0, 118.0), 78.0, 0.88 * flick, warm_lamp],
		[Vector2(48.0, 286.0), 82.0, 0.90 * flick, warm_lamp],
		[Vector2(492.0, 286.0), 82.0, 0.90 * flick, warm_lamp],
		[Vector2(270.0, 224.0), 140.0, 0.72, Vector4(1.0, 0.92, 0.78, 1.0)],
		[EXIT_POS, 76.0, 0.76, warm_lamp],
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
