class_name PuhflixOverlay
extends Control

## Animated Magic Mirror «Пухфликс» modal with 5 live 16-bit pixel-art broadcasts,
## an ornate carved oak-and-gold Magic Mirror bezel, HiDPI Cyrillic broadcast plaques,
## jeweled pixel note particles, and interactive mirror-glass click magic.

const MIRROR_FRAME_SIZE := Vector2(588.0, 318.0)
const MIRROR_SCREEN_POS := Vector2(24.0, 24.0)
const MIRROR_SCREEN_SIZE := Vector2(540.0, 270.0)

const PATH_MIRROR_FRAME := "res://assets/original/puhflix/puhflix_mirror_frame.png"
const PATH_NOTE_SPRITES: Array[String] = [
	"res://assets/original/ui/puhraoke_note_0.png",
	"res://assets/original/ui/puhraoke_note_1.png",
	"res://assets/original/ui/puhraoke_note_2.png",
	"res://assets/original/ui/puhraoke_note_3.png",
]

const TEX_OTSI_ANIM: Texture2D = preload("res://assets/original/sprites/species/otsi_anim_sheet.png")
const TEX_LARN_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const TEX_SWAMP_SHEET: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")

const CHANNELS: Array[Dictionary] = [
	{
		"title_key": "PUHFLIX_CH0_TITLE",
		"desc_key": "DLG_PUHFLIX_1",
		"pill_label": "1 · Балет",
	},
	{
		"title_key": "PUHFLIX_CH1_TITLE",
		"desc_key": "DLG_PUHFLIX_2",
		"pill_label": "2 · Новости",
	},
	{
		"title_key": "PUHFLIX_CH2_TITLE",
		"desc_key": "DLG_PUHFLIX_3",
		"pill_label": "3 · Пухраоке",
	},
	{
		"title_key": "PUHFLIX_CH3_TITLE",
		"desc_key": "DLG_PUHFLIX_4",
		"pill_label": "4 · Пекарня",
	},
	{
		"title_key": "PUHFLIX_CH4_TITLE",
		"desc_key": "DLG_PUHFLIX_5",
		"pill_label": "5 · Звездопад",
	},
]


# ==============================================================================
# SHARED 16-BIT SAFE TEXTURE LOADER & CARVED WALNUT-AND-GOLD PLAQUE HELPERS
# ==============================================================================

class PuhflixArt extends RefCounted:
	static var _tex_cache: Dictionary = {}

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null, expect_size: Vector2i = Vector2i.ZERO) -> Texture2D:
		if path.is_empty():
			return fallback_tex
		if _tex_cache.has(path):
			var cached_tex: Texture2D = _tex_cache.get(path, null) as Texture2D
			if cached_tex != null:
				return cached_tex
		var result: Texture2D = null
		if ResourceLoader.exists(path):
			var loaded: Resource = ResourceLoader.load(path)
			if loaded is Texture2D:
				var tex: Texture2D = loaded as Texture2D
				if expect_size == Vector2i.ZERO or (tex.get_width() == expect_size.x and tex.get_height() == expect_size.y):
					result = tex
		if result == null:
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img := Image.new()
				if img.load(abs_path) == OK and not img.is_empty():
					result = ImageTexture.create_from_image(img)
		if result == null and ResourceLoader.exists(path):
			var loaded_fb: Resource = ResourceLoader.load(path)
			if loaded_fb is Texture2D:
				result = loaded_fb as Texture2D
		if result != null:
			_tex_cache[path] = result
			return result
		return fallback_tex

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.165, 0.090, 0.052, 0.90),
		gold_col: Color = Color(0.865, 0.678, 0.282, 0.96),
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
		# Soft drop shadow
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.05, 0.025, 0.02, 0.42 * a))
		# Carved walnut body fill
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		# Top warm sheen & bottom bevel shade
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.93, 0.74, 0.16 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.04, 0.02, 0.02, 0.28 * a))
		# 2px dark walnut outer border + 1px inner gold trim
		ci.draw_rect(r, Color(0.231, 0.118, 0.052, 0.98 * a), false, 2.0)
		ci.draw_rect(
			Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)),
			Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a),
			false,
			1.0
		)
		# 4 corner gold studs with 1px shadow
		var stud_col := Color(
			minf(1.0, gold_col.r + 0.14),
			minf(1.0, gold_col.g + 0.14),
			minf(1.0, gold_col.b + 0.12),
			0.98 * a
		)
		var stud_sh := Color(0.14, 0.07, 0.03, 0.75 * a)
		for cp: Vector2 in [
			Vector2(x + 4.0, y + 4.0),
			Vector2(x + rw - 6.0, y + 4.0),
			Vector2(x + 4.0, y + rh - 6.0),
			Vector2(x + rw - 6.0, y + rh - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x + 1.0, cp.y + 1.0, 2.0, 2.0), stud_sh)
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_walnut_ribbon(
		ci: CanvasItem,
		w: float,
		h: float,
		ribbon_h: float,
		fill_col: Color,
		gold_col: Color
	) -> void:
		if ci == null or w < 16.0 or ribbon_h < 12.0:
			return
		var y0: float = floorf(h - ribbon_h)
		# Subtle upper shadow cast onto the broadcast scene
		ci.draw_rect(Rect2(0.0, y0 - 3.0, w, 3.0), Color(0.04, 0.02, 0.03, 0.34))
		# Main walnut ribbon body
		ci.draw_rect(Rect2(0.0, y0, w, ribbon_h), fill_col)
		# Inner top sheen and bottom shadow band
		ci.draw_rect(Rect2(0.0, y0 + 3.0, w, 2.0), Color(1.0, 0.93, 0.74, 0.12))
		ci.draw_rect(Rect2(0.0, h - 3.0, w, 3.0), Color(0.04, 0.02, 0.02, 0.36))
		# 2px dark walnut molding + 1.5px burnished gold rail along top edge
		ci.draw_rect(Rect2(0.0, y0 - 1.0, w, 2.0), Color(0.231, 0.118, 0.052, 0.98))
		ci.draw_rect(Rect2(0.0, y0 + 1.0, w, 1.5), gold_col)
		# End corner gold studs so the ribbon integrates cleanly with the mirror bezel
		var stud_col := Color(
			minf(1.0, gold_col.r + 0.14),
			minf(1.0, gold_col.g + 0.14),
			minf(1.0, gold_col.b + 0.12),
			0.95
		)
		for cp: Vector2 in [
			Vector2(4.0, y0 + 4.0),
			Vector2(w - 6.0, y0 + 4.0),
			Vector2(4.0, h - 6.0),
			Vector2(w - 6.0, h - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_crisp_text(
		ci: CanvasItem,
		font: Font,
		pos: Vector2,
		txt: String,
		fsz: int,
		col: Color,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
		max_w: float = -1.0
	) -> void:
		if ci == null or font == null or txt.is_empty():
			return
		var px: float = roundf(pos.x)
		var py: float = roundf(pos.y)
		var sh_a: float = clampf(col.a * 0.85, 0.0, 0.88)
		ci.draw_string(font, Vector2(px + 1.0, py + 1.0), txt, align, max_w, fsz, Color(0.05, 0.025, 0.03, sh_a))
		ci.draw_string(font, Vector2(px, py), txt, align, max_w, fsz, col)


# ==============================================================================
# PIXEL-ART 16-BIT BROADCAST STAGE CANVAS (TEXTURE_FILTER_NEAREST)
# ==============================================================================

class PuhflixScreenCanvas extends Control:
	signal mirror_tapped(local_pos: Vector2)

	var channel: int = 0
	var t: float = 0.0
	var switch_fx: float = 0.0

	var bg_ballet: Texture2D
	var bg_pond: Texture2D
	var bg_puhraoke: Texture2D
	var bg_kitchen: Texture2D
	var bg_cosmos: Texture2D

	var anim_snezhik: Dictionary = {}
	var anim_baby: Dictionary = {}
	var anim_gold: Dictionary = {}
	var anim_royal: Dictionary = {}
	var anim_mint: Dictionary = {}

	var portrait_snezhik: Dictionary = {}
	var portrait_aurora_snezhik: Dictionary = {}
	var portrait_pine_snezhik: Dictionary = {}
	var portrait_player_baby: Dictionary = {}
	var portrait_player_gold: Dictionary = {}
	var portrait_royal: Dictionary = {}
	var portrait_mint: Dictionary = {}
	var portrait_gnezdyuh: Dictionary = {}
	var portrait_strawberry: Dictionary = {}
	var portrait_suetun: Dictionary = {}

	var tex_otsi_sheet: Texture2D
	var tex_larn_sheet: Texture2D
	var tex_swamp_sheet: Texture2D
	var tex_gnezdyuh_idle: Texture2D
	var tex_gnezdyuh_blink: Texture2D
	var tex_gnezdyuh_talk: Texture2D
	var tex_berry_pie: Texture2D
	var tex_notes: Array[Texture2D] = []

	var tex_but_swallow: Array[Texture2D] = []
	var tex_but_blue: Array[Texture2D] = []
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []
	var tex_bullfinch: Array[Texture2D] = []
	var tex_seed: Texture2D

	# Persistent true-3D volumetric animation rigs across all 5 Puhflix channels
	var rig_ballet_bg: Popushok3DAnimator.TurnRig
	var rig_ballet_snezhik: Popushok3DAnimator.TurnRig
	var rig_ballet_player: Popushok3DAnimator.TurnRig

	var rig_news_anchor: Popushok3DAnimator.TurnRig
	var rig_news_mint: Popushok3DAnimator.TurnRig

	var rig_karaoke_lead: Popushok3DAnimator.TurnRig
	var rig_karaoke_aud_snezhik: Popushok3DAnimator.TurnRig
	var rig_karaoke_aud_player: Popushok3DAnimator.TurnRig
	var rig_karaoke_aud_berry: Popushok3DAnimator.TurnRig

	var rig_kitchen_otsi: Popushok3DAnimator.TurnRig
	var rig_kitchen_gnezdyuh: Popushok3DAnimator.TurnRig
	var rig_kitchen_helper: Popushok3DAnimator.TurnRig

	var rig_cosmos_swamp: Popushok3DAnimator.TurnRig
	var rig_cosmos_larn: Popushok3DAnimator.TurnRig
	var rig_cosmos_float: Popushok3DAnimator.TurnRig

	var _last_stepped_channel: int = -1
	var _ballet_spin_slot: int = -1
	var _ballet_land_cycle: int = -1
	var _news_mint_spin_slot: int = -1
	var _news_anchor_beat: int = -1
	var _karaoke_chorus_cycle: int = -1
	var _karaoke_beat_slot: int = -1
	var _karaoke_aud_spin_slots: Array[int] = [-1, -1, -1]
	var _kitchen_gnezdyuh_spin_slot: int = -1
	var _kitchen_helper_spin_slot: int = -1
	var _kitchen_taste_beat: int = -1

	var _magic_particles: Array[Dictionary] = []
	var _magic_ripples: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_rng.randomize()

		var pfx := "res://assets/original/puhflix/"
		var bg_sz := Vector2i(270, 135)
		bg_ballet = PuhflixArt.load_texture_safe("%sbg_ballet.png" % pfx, null, bg_sz)
		bg_pond = PuhflixArt.load_texture_safe("%sbg_pond.png" % pfx, null, bg_sz)
		bg_puhraoke = PuhflixArt.load_texture_safe("%sbg_puhraoke.png" % pfx, null, bg_sz)
		bg_kitchen = PuhflixArt.load_texture_safe("%sbg_kitchen.png" % pfx, null, bg_sz)
		bg_cosmos = PuhflixArt.load_texture_safe("%sbg_cosmos.png" % pfx, null, bg_sz)

		anim_snezhik = _load_anim_set(pfx, "snezhik")
		anim_baby = _load_anim_set(pfx, "player_baby")
		anim_gold = _load_anim_set(pfx, "player_gold")
		anim_royal = _load_anim_set(pfx, "royal_popuh")
		anim_mint = _load_anim_set(pfx, "mint_popuh")

		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		tex_swamp_sheet = TEX_SWAMP_SHEET

		var ui_dir := "res://assets/original/ui/"
		portrait_snezhik = _load_portrait_set(ui_dir, "snezhik")
		portrait_aurora_snezhik = _load_portrait_set(ui_dir, "aurora_snezhik")
		portrait_pine_snezhik = _load_portrait_set(ui_dir, "pine_snezhik")
		portrait_player_baby = _load_portrait_set(ui_dir, "player_baby")
		portrait_player_gold = _load_portrait_set(ui_dir, "player_gold")
		portrait_royal = _load_portrait_set(ui_dir, "royal_popuh")
		portrait_mint = _load_portrait_set(ui_dir, "mint_popuh")
		portrait_gnezdyuh = _load_portrait_set(ui_dir, "gnezdyuh")
		portrait_strawberry = _load_portrait_set(ui_dir, "strawberry_popuh")
		portrait_suetun = _load_portrait_set(ui_dir, "suetun")

		tex_gnezdyuh_idle = portrait_gnezdyuh.get("idle", null) as Texture2D
		tex_gnezdyuh_blink = portrait_gnezdyuh.get("blink", null) as Texture2D
		tex_gnezdyuh_talk = portrait_gnezdyuh.get("talk", null) as Texture2D
		tex_berry_pie = PuhflixArt.load_texture_safe("res://assets/original/icons/dish_berry_pie.png")

		_init_3d_rigs()

		tex_notes.clear()
		for note_path: String in PATH_NOTE_SPRITES:
			var ntex: Texture2D = PuhflixArt.load_texture_safe(note_path)
			if ntex != null:
				tex_notes.append(ntex)

		var wl := "res://assets/original/wildlife/"
		tex_but_swallow = [
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_0.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_1.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_2.png" % wl),
		]
		tex_but_blue = [
			PuhflixArt.load_texture_safe("%sbutterfly_blue_0.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_blue_1.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_blue_2.png" % wl),
		]
		tex_moth = [
			PuhflixArt.load_texture_safe("%smoth_luna_0.png" % wl),
			PuhflixArt.load_texture_safe("%smoth_luna_1.png" % wl),
		]
		tex_dragonfly = [
			PuhflixArt.load_texture_safe("%sdragonfly_0.png" % wl),
			PuhflixArt.load_texture_safe("%sdragonfly_1.png" % wl),
		]
		tex_bullfinch = [
			PuhflixArt.load_texture_safe("%sbird_bullfinch_fly0.png" % wl),
			PuhflixArt.load_texture_safe("%sbird_bullfinch_fly1.png" % wl),
		]
		tex_seed = PuhflixArt.load_texture_safe("%sdandelion_seed.png" % wl)

	func _init_3d_rigs() -> void:
		var player_sp: String = _player_species_id()

		# Channel 0: Ice Ballet
		rig_ballet_bg = Popushok3DAnimator.TurnRig.new("pine_snezhik", 1.0)
		rig_ballet_bg.auto_face_velocity = false
		rig_ballet_bg.set_yaw_direct(PI * 0.5)

		rig_ballet_snezhik = Popushok3DAnimator.TurnRig.new("snezhik", 1.0)
		rig_ballet_snezhik.auto_face_velocity = false
		rig_ballet_snezhik.yaw = 0.56
		rig_ballet_snezhik.target_yaw = 0.56

		rig_ballet_player = Popushok3DAnimator.TurnRig.new("aurora_snezhik", -1.0)
		rig_ballet_player.auto_face_velocity = false
		rig_ballet_player.yaw = -0.56
		rig_ballet_player.target_yaw = -0.56

		# Channel 1: News Broadcast (Suetun is the canonical Puh-News anchor!)
		rig_news_anchor = Popushok3DAnimator.TurnRig.new("suetun", 1.0)
		rig_news_anchor.auto_face_velocity = false
		rig_news_anchor.yaw = 0.0
		rig_news_anchor.target_yaw = 0.0

		rig_news_mint = Popushok3DAnimator.TurnRig.new("mint_popuh", 1.0)
		rig_news_mint.auto_face_velocity = false
		rig_news_mint.yaw = 1.48
		rig_news_mint.target_yaw = 1.48

		# Channel 2: Puhraoke Concert
		rig_karaoke_lead = Popushok3DAnimator.TurnRig.new("mint_popuh", 1.0)
		rig_karaoke_lead.auto_face_velocity = false
		rig_karaoke_lead.yaw = 0.0
		rig_karaoke_lead.target_yaw = 0.0

		rig_karaoke_aud_snezhik = Popushok3DAnimator.TurnRig.new("snezhik", 1.0)
		rig_karaoke_aud_snezhik.auto_face_velocity = false
		rig_karaoke_aud_snezhik.yaw = 0.45
		rig_karaoke_aud_snezhik.target_yaw = 0.45

		rig_karaoke_aud_player = Popushok3DAnimator.TurnRig.new(player_sp, 1.0)
		rig_karaoke_aud_player.auto_face_velocity = false
		rig_karaoke_aud_player.yaw = 0.30
		rig_karaoke_aud_player.target_yaw = 0.30

		rig_karaoke_aud_berry = Popushok3DAnimator.TurnRig.new("strawberry_popuh", -1.0)
		rig_karaoke_aud_berry.auto_face_velocity = false
		rig_karaoke_aud_berry.yaw = -0.48
		rig_karaoke_aud_berry.target_yaw = -0.48

		# Channel 3: Kitchen Show (Otsi faces steady front in crisp 2D without cylindrical warping)
		rig_kitchen_otsi = Popushok3DAnimator.TurnRig.new("otsi", 1.0)
		rig_kitchen_otsi.auto_face_velocity = false
		rig_kitchen_otsi.set_yaw_direct(0.0)

		rig_kitchen_gnezdyuh = Popushok3DAnimator.TurnRig.new("gnezdyuh", -1.0)
		rig_kitchen_gnezdyuh.auto_face_velocity = false
		rig_kitchen_gnezdyuh.yaw = -0.58
		rig_kitchen_gnezdyuh.target_yaw = -0.58

		rig_kitchen_helper = Popushok3DAnimator.TurnRig.new("strawberry_popuh", 1.0)
		rig_kitchen_helper.auto_face_velocity = false
		rig_kitchen_helper.yaw = 1.48
		rig_kitchen_helper.target_yaw = 1.48

		# Channel 4: Cosmos Documentary (Swamp Master & Larn stand steadily in crisp 2D)
		rig_cosmos_swamp = Popushok3DAnimator.TurnRig.new("swamp_master", 1.0)
		rig_cosmos_swamp.auto_face_velocity = false
		rig_cosmos_swamp.set_yaw_direct(0.0)

		rig_cosmos_larn = Popushok3DAnimator.TurnRig.new("larn", 1.0)
		rig_cosmos_larn.auto_face_velocity = false
		rig_cosmos_larn.set_yaw_direct(0.0)

		rig_cosmos_float = Popushok3DAnimator.TurnRig.new(player_sp, 1.0)
		rig_cosmos_float.auto_face_velocity = false
		rig_cosmos_float.set_yaw_direct(0.0)

	func _player_species_id() -> String:
		return "player_gold" if FluffSystem.is_gold_crown() else "player_baby"

	func _player_portrait_set() -> Dictionary:
		return portrait_player_gold if FluffSystem.is_gold_crown() else portrait_player_baby

	func _sync_player_rig_species() -> void:
		var player_sp: String = _player_species_id()
		for rig: Popushok3DAnimator.TurnRig in [
			rig_karaoke_aud_player,
			rig_cosmos_float,
		]:
			if rig != null and rig.species_id != player_sp:
				rig.apply_species_palette(player_sp)

	func get_channel_rigs(ch: int = -1) -> Array[Popushok3DAnimator.TurnRig]:
		var target_ch: int = channel if ch < 0 else ch
		match target_ch:
			0:
				return [rig_ballet_bg, rig_ballet_snezhik, rig_ballet_player]
			1:
				return [rig_news_anchor, rig_news_mint]
			2:
				return [rig_karaoke_lead, rig_karaoke_aud_snezhik, rig_karaoke_aud_player, rig_karaoke_aud_berry]
			3:
				return [rig_kitchen_otsi, rig_kitchen_gnezdyuh, rig_kitchen_helper]
			4:
				return [rig_cosmos_swamp, rig_cosmos_larn, rig_cosmos_float]
			_:
				return [rig_ballet_bg, rig_ballet_snezhik, rig_ballet_player]

	func _load_portrait_set(dir: String, sp: String) -> Dictionary:
		var idle_tex: Texture2D = PuhflixArt.load_texture_safe("%sportrait_%s.png" % [dir, sp])
		var blink_tex: Texture2D = PuhflixArt.load_texture_safe("%sportrait_%s_blink.png" % [dir, sp], idle_tex)
		var talk_tex: Texture2D = PuhflixArt.load_texture_safe("%sportrait_%s_talk.png" % [dir, sp], idle_tex)
		return {
			"idle": idle_tex,
			"blink": blink_tex,
			"talk": talk_tex,
		}

	func _draw_popushok_actor(
		portrait_set: Dictionary,
		center: Vector2,
		draw_size: Vector2,
		rig: Popushok3DAnimator.TurnRig,
		mode: String,
		opts: Dictionary = {}
	) -> void:
		var idle_tex: Texture2D = portrait_set.get("idle", null) as Texture2D
		var merged_opts: Dictionary = opts.duplicate()
		var blink_tex: Texture2D = portrait_set.get("blink", null) as Texture2D
		var talk_tex: Texture2D = portrait_set.get("talk", null) as Texture2D
		if blink_tex != null and not merged_opts.has("blink_tex"):
			merged_opts["blink_tex"] = blink_tex
		if talk_tex != null and not merged_opts.has("talk_tex"):
			merged_opts["talk_tex"] = talk_tex
		Popushok3DAnimator.draw_popushok_3d(self, idle_tex, center, draw_size, rig, mode, merged_opts)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				accept_event()
				spawn_magic_burst(mb.position)
				mirror_tapped.emit(mb.position)

	func spawn_magic_burst(origin: Vector2) -> void:
		var palette: Array[Color] = _get_channel_magic_palette()
		_magic_ripples.append({
			"pos": origin,
			"age": 0.0,
			"dur": 0.62,
			"col": palette[0],
		})
		var count: int = 16
		for i in range(count):
			var ang: float = (TAU * float(i) / float(count)) + _rng.randf_range(-0.22, 0.22)
			var spd: float = _rng.randf_range(26.0, 88.0)
			var kind: String = "star"
			if i % 4 == 0:
				kind = "heart"
			elif (channel == 0 or channel == 2) and i % 5 == 1 and not tex_notes.is_empty():
				kind = "note"
			elif i % 3 == 2:
				kind = "spark"
			var col: Color = palette[i % palette.size()]
			_magic_particles.append({
				"pos": origin + Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-4.0, 4.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - _rng.randf_range(16.0, 34.0)),
				"age": 0.0,
				"dur": _rng.randf_range(0.68, 1.18),
				"kind": kind,
				"col": col,
				"note_idx": i % maxi(1, tex_notes.size()),
				"phase": _rng.randf_range(0.0, TAU),
				"scale": _rng.randf_range(0.85, 1.25),
			})
		while _magic_particles.size() > 72:
			_magic_particles.pop_front()
		while _magic_ripples.size() > 6:
			_magic_ripples.pop_front()
		_react_rigs_to_magic_tap()

	func _react_rigs_to_magic_tap() -> void:
		match channel:
			0:
				if rig_ballet_snezhik != null and not rig_ballet_snezhik.is_spinning():
					rig_ballet_snezhik.trigger_spin(1.0, 1.0, 8.6)
				if rig_ballet_player != null and not rig_ballet_player.is_spinning():
					rig_ballet_player.trigger_spin(1.0, -1.0, 8.6)
			1:
				if rig_news_anchor != null:
					rig_news_anchor.trigger_hop_squash(0.88, 1.14)
				if rig_news_mint != null and not rig_news_mint.is_spinning():
					rig_news_mint.trigger_spin(1.0, 1.0, 8.4)
			2:
				if rig_karaoke_lead != null and not rig_karaoke_lead.is_spinning():
					rig_karaoke_lead.trigger_spin(1.0, 1.0, 8.2)
				for arig: Popushok3DAnimator.TurnRig in [rig_karaoke_aud_snezhik, rig_karaoke_aud_player, rig_karaoke_aud_berry]:
					if arig != null:
						arig.trigger_hop_squash(0.86, 1.16)
			3:
				if rig_kitchen_gnezdyuh != null and not rig_kitchen_gnezdyuh.is_spinning():
					rig_kitchen_gnezdyuh.trigger_spin(1.0, -1.0, 8.4)
				if rig_kitchen_helper != null and not rig_kitchen_helper.is_spinning():
					rig_kitchen_helper.trigger_spin(1.0, 1.0, 8.8)
				if rig_kitchen_otsi != null:
					rig_kitchen_otsi.trigger_hop_squash(0.94, 1.06)
			4:
				if rig_cosmos_swamp != null:
					rig_cosmos_swamp.trigger_hop_squash(0.94, 1.06)
				if rig_cosmos_larn != null:
					rig_cosmos_larn.trigger_hop_squash(0.94, 1.06)
				if rig_cosmos_float != null:
					rig_cosmos_float.trigger_hop_squash(0.85, 1.18)

	func _get_channel_magic_palette() -> Array[Color]:
		match channel:
			0:
				return [
					Color(0.56, 0.96, 1.0, 1.0),
					Color(1.0, 0.92, 0.56, 1.0),
					Color(0.86, 0.72, 1.0, 1.0),
					Color(1.0, 0.76, 0.88, 1.0),
				]
			1:
				return [
					Color(1.0, 0.90, 0.44, 1.0),
					Color(0.54, 0.96, 0.82, 1.0),
					Color(1.0, 0.68, 0.80, 1.0),
					Color(0.98, 0.98, 0.82, 1.0),
				]
			2:
				return [
					Color(1.0, 0.88, 0.38, 1.0),
					Color(1.0, 0.62, 0.84, 1.0),
					Color(0.58, 0.94, 1.0, 1.0),
					Color(0.68, 1.0, 0.78, 1.0),
				]
			3:
				return [
					Color(1.0, 0.84, 0.38, 1.0),
					Color(1.0, 0.64, 0.46, 1.0),
					Color(1.0, 0.72, 0.82, 1.0),
					Color(1.0, 0.96, 0.74, 1.0),
				]
			_:
				return [
					Color(0.52, 0.98, 0.88, 1.0),
					Color(0.82, 0.66, 1.0, 1.0),
					Color(1.0, 0.92, 0.50, 1.0),
					Color(0.94, 0.98, 1.0, 1.0),
				]

	func step_fx(delta: float) -> void:
		t += delta
		switch_fx = maxf(0.0, switch_fx - delta * 2.2)

		var keep_p: Array[Dictionary] = []
		for p: Dictionary in _magic_particles:
			var age: float = float(p.get("age", 0.0)) + delta
			var dur: float = float(p.get("dur", 1.0))
			if age < dur:
				var vel: Vector2 = p.get("vel", Vector2.ZERO) as Vector2
				var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
				vel *= pow(0.18, delta)
				vel.y -= 20.0 * delta
				pos += vel * delta
				p["age"] = age
				p["vel"] = vel
				p["pos"] = pos
				keep_p.append(p)
		_magic_particles = keep_p

		var keep_r: Array[Dictionary] = []
		for rp: Dictionary in _magic_ripples:
			var age: float = float(rp.get("age", 0.0)) + delta
			var dur: float = float(rp.get("dur", 0.6))
			if age < dur:
				rp["age"] = age
				keep_r.append(rp)
		_magic_ripples = keep_r

		_step_channel_rigs(delta)

	func _stage_dims() -> Vector2:
		if size.x > 4.0 and size.y > 4.0:
			return size
		return MIRROR_SCREEN_SIZE

	func _step_channel_rigs(delta: float) -> void:
		_sync_player_rig_species()
		if channel != _last_stepped_channel:
			_last_stepped_channel = channel
			_sync_spin_slots_to_clock()
			for r: Popushok3DAnimator.TurnRig in get_channel_rigs(channel):
				if r != null:
					r.last_pos = Vector2.INF
		var dims: Vector2 = _stage_dims()
		var w: float = dims.x
		var h: float = dims.y
		match channel:
			0:
				_step_rigs_ballet(delta, w, h)
			1:
				_step_rigs_pond(delta, w, h)
			2:
				_step_rigs_puhraoke(delta, w, h)
			3:
				_step_rigs_kitchen(delta, w, h)
			4:
				_step_rigs_cosmos(delta, w, h)
			_:
				_step_rigs_ballet(delta, w, h)

	func _sync_spin_slots_to_clock() -> void:
		var ballet_cycle: int = int(floor(t / 9.0))
		var ballet_phase: float = fmod(t, 9.0)
		_ballet_spin_slot = ballet_cycle * 2 + (1 if ballet_phase >= 5.0 else (0 if ballet_phase >= 2.0 else -1))
		_ballet_land_cycle = ballet_cycle if ballet_phase >= 6.8 else (ballet_cycle - 1)
		_news_mint_spin_slot = int(floor((t + 1.2) / 5.4))
		_news_anchor_beat = int(floor(t / 2.4))
		var kar_cycle: int = int(floor(t / 8.0))
		_karaoke_chorus_cycle = kar_cycle if fmod(t, 8.0) >= 4.75 else (kar_cycle - 1)
		_karaoke_beat_slot = int(floor(t * 1.4))
		var aud_offsets: Array[float] = [0.6, 2.3, 4.0]
		for a_idx: int in range(3):
			_karaoke_aud_spin_slots[a_idx] = int(floor((t + aud_offsets[a_idx]) / 5.4))
		_kitchen_gnezdyuh_spin_slot = int(floor((t + 0.8) / 6.2))
		_kitchen_helper_spin_slot = int(floor((t + 2.4) / 6.6))
		_kitchen_taste_beat = int(floor(t / 2.2))

	func _compute_ballet_state(w: float, h: float) -> Dictionary:
		# Background elliptical ice skater (Front -> Front-Right -> Side -> Fluffy Back -> Side -> Front)
		var bg_theta: float = t * 0.78
		var bg_foot := Vector2(
			w * 0.50 + sin(bg_theta) * (w * 0.30),
			h * 0.755 + cos(bg_theta) * (h * 0.045)
		)
		var bg_depth: float = (cos(bg_theta) + 1.0) * 0.5
		var bg_scale: float = lerpf(0.86, 1.06, bg_depth)
		var bg_size := Vector2(44.0 * bg_scale, 40.0 * bg_scale)
		var bg_center := Vector2(bg_foot.x, bg_foot.y - bg_size.y * 0.48)
		var bg_yaw: float = wrapf(PI * 0.5 + bg_theta, -PI, PI)

		# 9.0-second lead ballet duet: 0..4.2 skating figure-8 -> 4.2..6.8 soaring aerial leap -> 6.8..9.0 touchdown & encore
		var phase: float = fmod(t, 9.0)
		var skate_p: float = (phase / 4.2) * TAU if phase < 4.2 else TAU
		var leap_u: float = clampf((phase - 4.2) / 2.6, 0.0, 1.0)
		var in_leap: bool = phase >= 4.2 and phase < 6.8
		var in_encore: bool = phase >= 6.8
		var leap_arc: float = sin(leap_u * PI) if in_leap else 0.0

		var sn_foot_x: float
		var pl_foot_x: float
		var sn_ice_y: float
		var pl_ice_y: float
		var sn_vx_dir: float
		var pl_vx_dir: float

		if phase < 4.2:
			sn_foot_x = w * 0.35 + sin(skate_p) * (w * 0.145)
			pl_foot_x = w * 0.65 - sin(skate_p) * (w * 0.145)
			sn_ice_y = h * 0.815 + sin(skate_p * 2.0) * 8.0
			pl_ice_y = h * 0.830 - sin(skate_p * 2.0) * 8.0
			sn_vx_dir = cos(skate_p)
			pl_vx_dir = -cos(skate_p)
		elif in_leap:
			var arc_sway: float = sin(leap_u * TAU) * (w * 0.095)
			sn_foot_x = w * 0.36 + arc_sway
			pl_foot_x = w * 0.64 - arc_sway
			sn_ice_y = lerpf(h * 0.815, h * 0.822, leap_u)
			pl_ice_y = lerpf(h * 0.830, h * 0.826, leap_u)
			sn_vx_dir = cos(leap_u * TAU)
			pl_vx_dir = -cos(leap_u * TAU)
		else:
			var enc_u: float = (phase - 6.8) / 2.2
			sn_foot_x = lerpf(w * 0.36, w * 0.37, _smoothstep01(enc_u * 2.0))
			pl_foot_x = lerpf(w * 0.64, w * 0.63, _smoothstep01(enc_u * 2.0))
			sn_ice_y = h * 0.822
			pl_ice_y = h * 0.826
			sn_vx_dir = 1.0
			pl_vx_dir = -1.0

		var sn_alt: float = leap_arc * 68.0
		var pl_alt: float = leap_arc * 64.0
		var sn_size := Vector2(72.0, 66.0)
		var pl_size := Vector2(68.0, 62.0)
		var sn_center := Vector2(sn_foot_x, sn_ice_y - sn_size.y * 0.48 - sn_alt)
		var pl_center := Vector2(pl_foot_x, pl_ice_y - pl_size.y * 0.48 - pl_alt)

		var sn_mode: String = "skate"
		var pl_mode: String = "skate"
		if in_leap:
			# Outstretched flapping wings throughout the entire aerial ballet leap
			sn_mode = "fly"
			pl_mode = "fly"
		elif in_encore:
			sn_mode = "sing"
			pl_mode = "sing"

		return {
			"phase": phase,
			"in_leap": in_leap,
			"in_encore": in_encore,
			"bg_foot": bg_foot,
			"bg_center": bg_center,
			"bg_size": bg_size,
			"bg_yaw": bg_yaw,
			"sn_foot": Vector2(sn_foot_x, sn_ice_y),
			"pl_foot": Vector2(pl_foot_x, pl_ice_y),
			"sn_center": sn_center,
			"pl_center": pl_center,
			"sn_size": sn_size,
			"pl_size": pl_size,
			"sn_alt": sn_alt,
			"pl_alt": pl_alt,
			"sn_vx_dir": sn_vx_dir,
			"pl_vx_dir": pl_vx_dir,
			"sn_mode": sn_mode,
			"pl_mode": pl_mode,
		}

	func _step_rigs_ballet(delta: float, w: float, h: float) -> void:
		var st: Dictionary = _compute_ballet_state(w, h)
		var phase: float = float(st["phase"])
		var in_encore: bool = bool(st["in_encore"])
		var cycle_idx: int = int(floor(t / 9.0))

		# Background elliptical skater: continuous smooth squeeze-and-flip turns around the oval
		var bg_yaw_val: float = float(st["bg_yaw"])
		rig_ballet_bg.set_yaw_direct(bg_yaw_val)
		rig_ballet_bg.target_yaw = (PI * 0.5) if sin(bg_yaw_val) >= 0.0 else (-PI * 0.5)
		rig_ballet_bg.step(delta, st["bg_center"] as Vector2, "skate", 82.0)

		# Lead duet periodic full 360-degree ballet pirouettes (on ice at ~2.0s & at leap apex at ~5.0s)
		var desired_slot: int = -1
		if phase >= 5.0:
			desired_slot = cycle_idx * 2 + 1
		elif phase >= 2.0:
			desired_slot = cycle_idx * 2
		if desired_slot > _ballet_spin_slot:
			_ballet_spin_slot = desired_slot
			var is_leap_spin: bool = (desired_slot % 2 == 1)
			var spin_spd: float = 7.6 if is_leap_spin else 8.2
			var sn_dir: float = -1.0 if is_leap_spin else 1.0
			rig_ballet_snezhik.trigger_spin(1.0, sn_dir, spin_spd)
			rig_ballet_player.trigger_spin(1.0, -sn_dir, spin_spd)

		# Elastic landing squash upon touchdown at phase ~6.8s
		if in_encore and cycle_idx > _ballet_land_cycle:
			_ballet_land_cycle = cycle_idx
			rig_ballet_snezhik.trigger_hop_squash(1.16, 0.84)
			rig_ballet_player.trigger_hop_squash(1.16, 0.84)

		# Smooth 2D pirouette facing when not mid-spin (zero style swapping)
		if in_encore:
			if not rig_ballet_snezhik.is_spinning():
				rig_ballet_snezhik.target_yaw = 0.78 + sin(t * 2.2) * 0.08
				rig_ballet_snezhik.facing_sign = 1.0
			if not rig_ballet_player.is_spinning():
				rig_ballet_player.target_yaw = -0.78 - sin(t * 2.2) * 0.08
				rig_ballet_player.facing_sign = -1.0
		else:
			var sn_vx: float = float(st["sn_vx_dir"])
			var pl_vx: float = float(st["pl_vx_dir"])
			if not rig_ballet_snezhik.is_spinning() and absf(sn_vx) > 0.06:
				rig_ballet_snezhik.set_facing(sn_vx, 1.38)
			if not rig_ballet_player.is_spinning() and absf(pl_vx) > 0.06:
				rig_ballet_player.set_facing(pl_vx, 1.38)

		rig_ballet_snezhik.step(delta, st["sn_center"] as Vector2, str(st["sn_mode"]))
		rig_ballet_player.step(delta, st["pl_center"] as Vector2, str(st["pl_mode"]))

	func _compute_pond_state(w: float, h: float) -> Dictionary:
		var anchor_pos := Vector2(w * 0.21, h * 0.635)
		var mp_ang: float = t * 0.92
		var mx: float = w * 0.66 + sin(mp_ang) * (w * 0.17)
		var my: float = h * 0.41 + sin(mp_ang * 2.0) * 14.0
		var mint_vx_cos: float = cos(mp_ang)
		return {
			"anchor_pos": anchor_pos,
			"mint_pos": Vector2(mx, my),
			"mint_vx_cos": mint_vx_cos,
			"mp_ang": mp_ang,
		}

	func _step_rigs_pond(delta: float, w: float, h: float) -> void:
		var st: Dictionary = _compute_pond_state(w, h)
		var anchor_pos: Vector2 = st["anchor_pos"] as Vector2
		var mint_pos: Vector2 = st["mint_pos"] as Vector2
		var vx_cos: float = float(st["mint_vx_cos"])

		# News Anchor smooth 3D head/body turns between camera (0.0) & breaking-news side monitor (+/-0.62)
		var anchor_seg: int = int(floor(t / 2.4))
		var seg_mod: int = anchor_seg % 4
		var anchor_target: float = 0.0
		if seg_mod == 1:
			anchor_target = 0.62
		elif seg_mod == 3:
			anchor_target = -0.60
		rig_news_anchor.target_yaw = anchor_target + sin(t * 2.1) * 0.06
		if absf(anchor_target) > 0.1:
			rig_news_anchor.facing_sign = 1.0 if anchor_target >= 0.0 else -1.0
		if anchor_seg > _news_anchor_beat:
			_news_anchor_beat = anchor_seg
			rig_news_anchor.trigger_hop_squash(0.94, 1.07)
		rig_news_anchor.step(delta, anchor_pos, "sing", 0.0)

		# Flying Mint Correspondent: smooth Side Profile (+/-PI/2) across straightaways + periodic 360 loop-the-loop
		var spin_slot: int = int(floor((t + 1.2) / 5.4))
		if spin_slot > _news_mint_spin_slot and t > 0.4:
			_news_mint_spin_slot = spin_slot
			rig_news_mint.trigger_spin(1.0, 1.0 if vx_cos >= 0.0 else -1.0, 7.8)

		if not rig_news_mint.is_spinning():
			if absf(vx_cos) > 0.28:
				rig_news_mint.set_facing(vx_cos, 1.48)
			else:
				rig_news_mint.target_yaw = vx_cos * 2.4
		rig_news_mint.step(delta, mint_pos, "fly", 105.0)

	func _compute_puhraoke_state(w: float, h: float) -> Dictionary:
		var beat: float = t * 2.8
		var c_phase: float = fmod(t, 8.0)
		var hover_lift: float = 0.0
		var is_hovering: bool = false
		if c_phase >= 4.0 and c_phase <= 7.0:
			is_hovering = true
			hover_lift = sin(((c_phase - 4.0) / 3.0) * PI) * 26.0
		var sing_sway: float = sin(t * 1.7) * 16.0
		var lead_pos := Vector2(w * 0.50 + sing_sway, h * 0.50 - hover_lift)
		var aud_positions: Array[Vector2] = [
			Vector2(w * 0.17, h * 0.755),
			Vector2(w * 0.33, h * 0.770),
			Vector2(w * 0.82, h * 0.755),
		]
		return {
			"beat": beat,
			"c_phase": c_phase,
			"hover_lift": hover_lift,
			"is_hovering": is_hovering,
			"lead_pos": lead_pos,
			"aud_positions": aud_positions,
		}

	func _step_rigs_puhraoke(delta: float, w: float, h: float) -> void:
		var st: Dictionary = _compute_puhraoke_state(w, h)
		var c_phase: float = float(st["c_phase"])
		var is_hovering: bool = bool(st["is_hovering"])
		var lead_pos: Vector2 = st["lead_pos"] as Vector2
		var aud_positions: Array = st["aud_positions"] as Array

		# Celebratory 360 chorus twirl for Lead Singer Mint
		var chorus_cycle: int = int(floor(t / 8.0))
		if c_phase >= 4.75 and chorus_cycle > _karaoke_chorus_cycle:
			_karaoke_chorus_cycle = chorus_cycle
			rig_karaoke_lead.trigger_spin(1.0, 1.0 if chorus_cycle % 2 == 0 else -1.0, 7.6)

		# Rhythm hop-squash on musical beats
		var beat_slot: int = int(floor(t * 1.4))
		if beat_slot > _karaoke_beat_slot:
			_karaoke_beat_slot = beat_slot
			if not rig_karaoke_lead.is_spinning():
				rig_karaoke_lead.trigger_hop_squash(0.91, 1.10)

		if not rig_karaoke_lead.is_spinning():
			var sway_yaw: float = sin(t * 1.55) * 0.74
			rig_karaoke_lead.target_yaw = sway_yaw
			if absf(sway_yaw) > 0.1:
				rig_karaoke_lead.facing_sign = 1.0 if sway_yaw >= 0.0 else -1.0
		rig_karaoke_lead.step(delta, lead_pos, "fly" if is_hovering else "sing")

		# Cheering Audience rigs: beat bounce, wing flutter, 3D glances & staggered 360 dance spins
		var aud_rigs: Array[Popushok3DAnimator.TurnRig] = [
			rig_karaoke_aud_snezhik,
			rig_karaoke_aud_player,
			rig_karaoke_aud_berry,
		]
		var aud_base_yaws: Array[float] = [0.52, 0.28, -0.54]
		var aud_spin_offsets: Array[float] = [0.6, 2.3, 4.0]
		for a_idx: int in range(3):
			var arig: Popushok3DAnimator.TurnRig = aud_rigs[a_idx]
			var sp_slot: int = int(floor((t + aud_spin_offsets[a_idx]) / 5.4))
			if sp_slot > _karaoke_aud_spin_slots[a_idx] and t > 0.25:
				_karaoke_aud_spin_slots[a_idx] = sp_slot
				arig.trigger_spin(1.0, 1.0 if a_idx < 2 else -1.0, 8.4)
			if not arig.is_spinning():
				var glance: float = aud_base_yaws[a_idx] + sin(t * 1.85 + float(a_idx) * 2.1) * 0.36
				arig.target_yaw = glance
				if absf(glance) > 0.1:
					arig.facing_sign = 1.0 if glance >= 0.0 else -1.0
			arig.step(delta, aud_positions[a_idx] as Vector2, "sing", 0.0)

	func _compute_kitchen_state(w: float, h: float) -> Dictionary:
		var otsi_bob: float = sin(t * 2.8) * 1.2
		var otsi_pos := Vector2(w * 0.42, h * 0.680 + otsi_bob)
		var gn_pos := Vector2(w * 0.675, h * 0.828)
		var h_ang: float = t * 0.96
		var hx: float = w * 0.56 + sin(h_ang) * (w * 0.25)
		var hy: float = h * 0.295 + sin(h_ang * 2.0) * 10.0
		var helper_vx_cos: float = cos(h_ang)
		return {
			"otsi_pos": otsi_pos,
			"gn_pos": gn_pos,
			"helper_pos": Vector2(hx, hy),
			"helper_vx_cos": helper_vx_cos,
		}

	func _step_rigs_kitchen(delta: float, w: float, h: float) -> void:
		var st: Dictionary = _compute_kitchen_state(w, h)
		var otsi_pos: Vector2 = st["otsi_pos"] as Vector2
		var gn_pos: Vector2 = st["gn_pos"] as Vector2
		var helper_pos: Vector2 = st["helper_pos"] as Vector2
		var helper_vx_cos: float = float(st["helper_vx_cos"])

		# Chef Otsi: steady crisp 2D front-facing bakery host (zero cylindrical turn/slice warping)
		rig_kitchen_otsi.set_yaw_direct(0.0)
		rig_kitchen_otsi.step(delta, otsi_pos, "idle", 0.0)

		# Co-host Gnezdyuh: turns in 3D between Otsi/pie (-0.76) and viewers (+0.28) + joyful taste spin
		var gn_spin_slot: int = int(floor((t + 0.8) / 6.2))
		if gn_spin_slot > _kitchen_gnezdyuh_spin_slot and t > 0.5:
			_kitchen_gnezdyuh_spin_slot = gn_spin_slot
			rig_kitchen_gnezdyuh.trigger_spin(1.0, -1.0, 8.0)

		var taste_beat: int = int(floor(t / 2.2))
		if taste_beat > _kitchen_taste_beat:
			_kitchen_taste_beat = taste_beat
			if not rig_kitchen_gnezdyuh.is_spinning():
				rig_kitchen_gnezdyuh.trigger_hop_squash(0.90, 1.12)

		if not rig_kitchen_gnezdyuh.is_spinning():
			var gn_phase: float = fmod(t, 4.4)
			var gn_yaw: float = -0.76 if gn_phase < 2.2 else 0.28
			rig_kitchen_gnezdyuh.target_yaw = gn_yaw + sin(t * 2.2) * 0.08
			rig_kitchen_gnezdyuh.facing_sign = 1.0 if gn_yaw >= 0.0 else -1.0
		rig_kitchen_gnezdyuh.step(delta, gn_pos, "sing", 0.0)

		# Flying Kitchen Helper (Strawberry Popuh): banks smoothly into curves through Side Profile
		var h_spin_slot: int = int(floor((t + 2.4) / 6.6))
		if h_spin_slot > _kitchen_helper_spin_slot and t > 0.6:
			_kitchen_helper_spin_slot = h_spin_slot
			rig_kitchen_helper.trigger_spin(1.0, 1.0 if helper_vx_cos >= 0.0 else -1.0, 8.2)

		if not rig_kitchen_helper.is_spinning():
			if absf(helper_vx_cos) > 0.28:
				rig_kitchen_helper.set_facing(helper_vx_cos, 1.48)
			else:
				rig_kitchen_helper.target_yaw = helper_vx_cos * 2.4
		rig_kitchen_helper.step(delta, helper_pos, "fly", 112.0)

	func _compute_cosmos_state(w: float, h: float) -> Dictionary:
		var sm_pos := Vector2(w * 0.355, h * 0.615)
		var larn_pos := Vector2(w * 0.655, h * 0.615)
		var p_ang: float = t * 0.82
		var float_pos := Vector2(
			w * 0.505 + sin(p_ang) * 44.0,
			h * 0.390 + cos(p_ang * 1.5) * 15.0
		)
		return {
			"sm_pos": sm_pos,
			"larn_pos": larn_pos,
			"float_pos": float_pos,
			"p_ang": p_ang,
		}

	func _step_rigs_cosmos(delta: float, w: float, h: float) -> void:
		var st: Dictionary = _compute_cosmos_state(w, h)
		var sm_pos: Vector2 = st["sm_pos"] as Vector2
		var larn_pos: Vector2 = st["larn_pos"] as Vector2
		var float_pos: Vector2 = st["float_pos"] as Vector2

		# Swamp Master: steady crisp 2D observatory storyteller (zero cylindrical slice warping)
		rig_cosmos_swamp.set_yaw_direct(0.0)
		rig_cosmos_swamp.step(delta, sm_pos, "idle", 0.0)

		# Dragon Larn: steady crisp 2D starlight chronicler (zero cylindrical slice warping)
		rig_cosmos_larn.set_yaw_direct(0.0)
		rig_cosmos_larn.step(delta, larn_pos, "idle", 0.0)

		# Zero-Gravity Floating Crowned Popushok: serene continuous 3D orbital turns (Front -> Side -> Back -> Side -> Front)
		rig_cosmos_float.set_yaw_direct(wrapf(t * 1.35, -PI, PI))
		rig_cosmos_float.step(delta, float_pos, "fly", 64.0)

	func refresh_coronated_sprites() -> void:
		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		_sync_player_rig_species()
		queue_redraw()

	func _load_anim_set(dir: String, sp: String) -> Dictionary:
		var fly_frames: Array[Texture2D] = [
			PuhflixArt.load_texture_safe("%sanim_%s_fly_0.png" % [dir, sp]),
			PuhflixArt.load_texture_safe("%sanim_%s_fly_1.png" % [dir, sp]),
			PuhflixArt.load_texture_safe("%sanim_%s_fly_2.png" % [dir, sp]),
		]
		return {
			"idle": PuhflixArt.load_texture_safe("%sanim_%s_idle.png" % [dir, sp]),
			"blink": PuhflixArt.load_texture_safe("%sanim_%s_blink.png" % [dir, sp]),
			"talk": PuhflixArt.load_texture_safe("%sanim_%s_talk.png" % [dir, sp]),
			"sway": PuhflixArt.load_texture_safe("%sanim_%s_sway.png" % [dir, sp]),
			"fly": fly_frames,
		}

	func _pick_fly_tex(anim: Dictionary, clock: float, flap_hz: float = 5.6) -> Texture2D:
		var frames_var: Variant = anim.get("fly", [])
		var idle_tex: Texture2D = anim.get("idle", null) as Texture2D
		if not (frames_var is Array):
			return idle_tex
		var frames: Array = frames_var as Array
		if frames.is_empty():
			return idle_tex
		var seq: Array[int] = [0, 1, 2, 1]
		var idx: int = seq[int(floor(clock * flap_hz)) % 4]
		if idx >= 0 and idx < frames.size():
			var picked: Texture2D = frames[idx] as Texture2D
			if picked != null:
				return picked
		return idle_tex

	func _pick_calm_tex(anim: Dictionary, clock: float, talking: bool = false, blink_offset: float = 0.0) -> Texture2D:
		var idle_tex: Texture2D = anim.get("idle", null) as Texture2D
		var cyc: float = fmod(clock + blink_offset, 3.3)
		if cyc < 0.17:
			var blink_tex: Texture2D = anim.get("blink", idle_tex) as Texture2D
			return blink_tex if blink_tex != null else idle_tex
		if talking:
			if fmod(clock * 2.6, 1.0) < 0.52:
				var talk_tex: Texture2D = anim.get("talk", idle_tex) as Texture2D
				return talk_tex if talk_tex != null else idle_tex
			return idle_tex
		if fmod(clock + blink_offset, 2.4) > 1.2:
			var sway_tex: Texture2D = anim.get("sway", idle_tex) as Texture2D
			return sway_tex if sway_tex != null else idle_tex
		return idle_tex

	func _smoothstep01(x: float) -> float:
		var c: float = clampf(x, 0.0, 1.0)
		return c * c * (3.0 - 2.0 * c)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w: float = s.x
		var h: float = s.y

		match channel:
			0:
				_draw_channel_ballet(w, h)
			1:
				_draw_channel_pond(w, h)
			2:
				_draw_channel_puhraoke(w, h)
			3:
				_draw_channel_kitchen(w, h)
			4:
				_draw_channel_cosmos(w, h)
			_:
				_draw_channel_ballet(w, h)

		_draw_interactive_magic()
		_draw_mirror_polish(w, h)

	func _draw_channel_ballet(w: float, h: float) -> void:
		if bg_ballet != null:
			draw_texture_rect(bg_ballet, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.11, 0.16, 0.30, 1.0))

		# Subtle aurora ribbons swaying across the night sky
		for r_idx in range(2):
			var base_y: float = h * (0.14 + float(r_idx) * 0.09)
			var pts := PackedVector2Array()
			for step in range(9):
				var fx: float = w * (0.12 + float(step) * 0.095)
				var fy: float = base_y + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 9.0
				pts.append(Vector2(fx, fy))
			for step in range(8, -1, -1):
				var fx: float = w * (0.12 + float(step) * 0.095)
				var fy: float = base_y + 12.0 + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 7.0
				pts.append(Vector2(fx, fy))
			var col: Color = Color(0.30, 0.94, 0.82, 0.11) if r_idx == 0 else Color(0.72, 0.54, 0.98, 0.10)
			draw_polygon(pts, PackedColorArray([col]))

		# Warm pulsing lantern halos on left & right frosted boughs
		var lantern_flicker: float = 0.84 + 0.16 * sin(t * 3.8)
		for l_pos: Vector2 in [
			Vector2(w * 0.055, h * 0.19),
			Vector2(w * 0.125, h * 0.16),
			Vector2(w * 0.205, h * 0.12),
			Vector2(w * 0.795, h * 0.12),
			Vector2(w * 0.875, h * 0.16),
			Vector2(w * 0.945, h * 0.19),
		]:
			draw_circle(l_pos, 15.0 * lantern_flicker, Color(1.0, 0.78, 0.32, 0.12 * lantern_flicker))

		# Twinkling 4-point sky stars
		for st_i in range(8):
			var sx: float = w * (0.24 + float((st_i * 37) % 52) * 0.01)
			var sy: float = h * (0.07 + float((st_i * 23) % 24) * 0.01)
			var pulse: float = 0.35 + 0.65 * absf(sin(t * 2.1 + float(st_i) * 1.3))
			_draw_sparkle_star(Vector2(sx, sy), 2.5 + 1.5 * pulse, Color(0.92, 0.97, 1.0, 0.80 * pulse))

		var st: Dictionary = _compute_ballet_state(w, h)
		var phase: float = float(st["phase"])
		var in_encore: bool = bool(st["in_encore"])
		var bg_foot: Vector2 = st["bg_foot"] as Vector2
		var bg_center: Vector2 = st["bg_center"] as Vector2
		var bg_size: Vector2 = st["bg_size"] as Vector2
		var sn_foot: Vector2 = st["sn_foot"] as Vector2
		var pl_foot: Vector2 = st["pl_foot"] as Vector2
		var sn_center: Vector2 = st["sn_center"] as Vector2
		var pl_center: Vector2 = st["pl_center"] as Vector2
		var sn_size: Vector2 = st["sn_size"] as Vector2
		var pl_size: Vector2 = st["pl_size"] as Vector2
		var sn_alt: float = float(st["sn_alt"])
		var pl_alt: float = float(st["pl_alt"])
		var sn_mode: String = str(st["sn_mode"])
		var pl_mode: String = str(st["pl_mode"])

		# Theater spotlight beams tracking lead Snezhik dancers smoothly
		_draw_spotlight(Vector2(w * 0.22, 12.0), Vector2(sn_foot.x, sn_foot.y + 4.0), 34.0, Color(0.84, 0.95, 1.0, 0.11))
		_draw_spotlight(Vector2(w * 0.78, 12.0), Vector2(pl_foot.x, pl_foot.y + 4.0), 30.0, Color(0.84, 0.88, 1.0, 0.12))

		# Expanding icy landing rings after smooth touchdown from aerial ballet leap
		if phase >= 6.65 and phase <= 7.95:
			var ring_p: float = clampf((phase - 6.65) / 1.15, 0.0, 1.0)
			var ra: float = (1.0 - ring_p) * 0.76
			_draw_ellipse_ring(sn_foot, 14.0 + ring_p * 28.0, 4.0 + ring_p * 7.5, Color(0.82, 0.96, 1.0, ra))
			_draw_ellipse_ring(pl_foot, 12.0 + ring_p * 26.0, 4.0 + ring_p * 6.5, Color(0.82, 0.96, 1.0, ra))

		# Depth-sorted ice reflections + true 3D Snezhiki dancers (all 3 are Snezhiki!)
		var skaters: Array[Dictionary] = [
			{
				"foot": bg_foot,
				"center": bg_center,
				"size": bg_size,
				"alt": 0.0,
				"rig": rig_ballet_bg,
				"portraits": portrait_pine_snezhik,
				"mode": "skate",
				"talking": false,
				"modulate": Color(0.90, 0.96, 1.0, 0.94),
				"ref_alpha": 0.22,
			},
			{
				"foot": sn_foot,
				"center": sn_center,
				"size": sn_size,
				"alt": sn_alt,
				"rig": rig_ballet_snezhik,
				"portraits": portrait_snezhik,
				"mode": sn_mode,
				"talking": in_encore,
				"modulate": Color.WHITE,
				"ref_alpha": clampf(0.28 - sn_alt * 0.0024, 0.09, 0.28),
			},
			{
				"foot": pl_foot,
				"center": pl_center,
				"size": pl_size,
				"alt": pl_alt,
				"rig": rig_ballet_player,
				"portraits": portrait_aurora_snezhik,
				"mode": pl_mode,
				"talking": in_encore,
				"modulate": Color.WHITE,
				"ref_alpha": clampf(0.26 - pl_alt * 0.0024, 0.09, 0.26),
			},
		]
		skaters.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var fa: Vector2 = a["foot"] as Vector2
			var fb: Vector2 = b["foot"] as Vector2
			return fa.y < fb.y
		)

		# First draw mirrored ice reflections underneath all skaters
		for sk: Dictionary in skaters:
			var sk_foot: Vector2 = sk["foot"] as Vector2
			var sk_size: Vector2 = sk["size"] as Vector2
			var sk_alt: float = float(sk["alt"])
			var sk_rig: Popushok3DAnimator.TurnRig = sk["rig"] as Popushok3DAnimator.TurnRig
			var sk_ports: Dictionary = sk["portraits"] as Dictionary
			var sk_mode: String = str(sk["mode"])
			var ref_a: float = float(sk["ref_alpha"])
			var ref_size := Vector2(sk_size.x, sk_size.y * 0.46)
			var ref_center := Vector2(sk_foot.x, sk_foot.y + ref_size.y * 0.44 + sk_alt * 0.18)
			_draw_popushok_actor(
				sk_ports,
				ref_center,
				ref_size,
				sk_rig,
				sk_mode,
				{
					"lock_front_visual": true,
					"draw_wings": true,
					"draw_paws": true,
					"draw_shadow": false,
					"flip_y": true,
					"is_talking": bool(sk["talking"]),
					"modulate": Color(0.74, 0.92, 1.0, ref_a),
					"slices": 8,
				}
			)

		# Then draw all 3D skaters front-to-back with grounded contact shadows, wings, and skate blades
		for sk: Dictionary in skaters:
			var sk_center: Vector2 = sk["center"] as Vector2
			var sk_size: Vector2 = sk["size"] as Vector2
			var sk_alt: float = float(sk["alt"])
			var sk_rig: Popushok3DAnimator.TurnRig = sk["rig"] as Popushok3DAnimator.TurnRig
			var sk_ports: Dictionary = sk["portraits"] as Dictionary
			var sk_mode: String = str(sk["mode"])
			var sk_mod: Color = sk["modulate"] as Color
			_draw_popushok_actor(
				sk_ports,
				sk_center,
				sk_size,
				sk_rig,
				sk_mode,
				{
					"lock_front_visual": true,
					"draw_wings": true,
					"draw_paws": true,
					"draw_shadow": true,
					"altitude_px": sk_alt,
					"shadow_y_offset": sk_size.y * 0.48,
					"is_talking": bool(sk["talking"]),
					"modulate": sk_mod,
					"slices": 10,
				}
			)

		# Celebratory jeweled pixel notes & crystal stars rising during encore
		if in_encore:
			for n_i in range(4):
				var np: float = clampf((phase - 6.85 - float(n_i) * 0.26) / 1.8, 0.0, 1.0)
				if np > 0.0 and np < 1.0:
					var nx: float = (sn_center.x if n_i % 2 == 0 else pl_center.x) + sin(t * 2.8 + float(n_i) * 1.4) * 14.0
					var ny: float = h * 0.56 - np * 42.0
					var na: float = sin(np * PI)
					if n_i % 2 == 0 and not tex_notes.is_empty():
						var n_tex: Texture2D = tex_notes[(n_i + 1) % tex_notes.size()]
						var ns: float = 0.36 + 0.05 * sin(t * 4.5 + float(n_i))
						draw_circle(Vector2(nx, ny), 10.0, Color(0.84, 0.96, 1.0, 0.16 * na))
						_draw_spr_ex(n_tex, Vector2(nx, ny), Vector2(ns, ns), false, Color(1.0, 1.0, 1.0, na))
					else:
						_draw_pixel_star(Vector2(nx, ny), 2.0, Color(1.0, 0.94, 0.54, na))

		# 2 luna moths circling upper lanterns
		if not tex_moth.is_empty():
			for m_i in range(2):
				var cx: float = w * (0.18 if m_i == 0 else 0.82) + cos(t * 1.4 + float(m_i) * 2.1) * 18.0
				var cy: float = h * 0.24 + sin(t * 2.0 + float(m_i)) * 10.0
				var m_tex: Texture2D = tex_moth[int(t * 4.5 + float(m_i)) % tex_moth.size()]
				_draw_spr_ex(m_tex, Vector2(cx, cy), Vector2(1.4, 1.4), sin(t * 1.4 + float(m_i) * 2.1) > 0.0, Color(0.95, 1.0, 0.95, 0.94))

		# Multi-depth snowfall
		for i in range(22):
			var fx: float = fmod(float(i * 47) + t * 10.0 + sin(t + float(i)) * 7.0, w)
			var fy: float = fmod(float(i * 29) + t * (14.0 + float(i % 3) * 5.0), h)
			draw_rect(Rect2(roundf(fx), roundf(fy), 2.0, 2.0), Color(0.86, 0.95, 1.0, 0.62))
		for i in range(9):
			var fx: float = fmod(float(i * 73) + t * 15.0 + cos(t * 0.9 + float(i)) * 9.0, w)
			var fy: float = fmod(float(i * 41) + t * (21.0 + float(i % 2) * 7.0), h)
			_draw_sparkle_star(Vector2(fx, fy), 2.3, Color(0.95, 0.99, 1.0, 0.82))

	func _draw_channel_pond(w: float, h: float) -> void:
		if bg_pond != null:
			draw_texture_rect(bg_pond, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.42, 0.68, 0.32, 1.0))

		# Animated sunlit pond shimmer bars + concentric water ripples
		for sh_i in range(9):
			var shx: float = w * (0.36 + float((sh_i * 19) % 52) * 0.01) + sin(t * 1.4 + float(sh_i)) * 8.0
			var shy: float = h * (0.58 + float(sh_i % 5) * 0.05)
			var shw: float = 10.0 + sin(t * 2.5 + float(sh_i)) * 5.0
			var sha: float = 0.22 + 0.18 * sin(t * 2.8 + float(sh_i) * 1.2)
			draw_rect(Rect2(roundf(shx), roundf(shy), roundf(shw), 2.0), Color(0.90, 1.0, 0.96, maxf(0.05, sha)))

		var ripple_spots: Array[Vector2] = [Vector2(w * 0.62, h * 0.72), Vector2(w * 0.78, h * 0.66), Vector2(w * 0.50, h * 0.76)]
		for r_i in range(ripple_spots.size()):
			var rp: float = fmod(t * 0.55 + float(r_i) * 0.34, 1.0)
			var spot: Vector2 = ripple_spots[r_i]
			_draw_ellipse_ring(spot, 6.0 + rp * 20.0, 2.0 + rp * 6.0, Color(0.86, 0.98, 1.0, (1.0 - rp) * 0.45))

		# Bullfinch flying gracefully across the upper sky
		if not tex_bullfinch.is_empty():
			var bfx: float = w - fmod(t * 34.0, w + 56.0) + 28.0
			var bfy: float = h * 0.18 + sin(t * 2.2) * 7.0
			var bf_tex: Texture2D = tex_bullfinch[int(t * 6.0) % tex_bullfinch.size()]
			_draw_spr_ex(bf_tex, Vector2(bfx, bfy), Vector2(1.5, 1.5), true, Color.WHITE)

		var pond_st: Dictionary = _compute_pond_state(w, h)
		var roy_pos: Vector2 = pond_st["anchor_pos"] as Vector2
		var mint_pos: Vector2 = pond_st["mint_pos"] as Vector2

		# Anchor (Suetun) reporting lively Puh-News from left mossy bank with 3D anchor turns
		_draw_ground_shadow(Vector2(roy_pos.x, h * 0.76), 24.0, 5.5, 0.28)
		_draw_popushok_actor(
			portrait_suetun,
			roy_pos,
			Vector2(70.0, 66.0),
			rig_news_anchor,
			"sing",
			{
				"is_talking": true,
				"draw_wings": true,
				"draw_paws": false,
				"draw_shadow": false,
				"slices": 10,
			}
		)

		# Mint Popuh Correspondent flying smoothly in 3D figure-8 + occasional 360 loop-the-loop over pond
		var m_alt: float = maxf(0.0, h * 0.70 - mint_pos.y)
		_draw_ground_shadow(Vector2(mint_pos.x, h * 0.71), maxf(10.0, 20.0 - m_alt * 0.12), 4.5, 0.20)
		_draw_popushok_actor(
			portrait_mint,
			Vector2(mint_pos.x, h * 0.745),
			Vector2(60.0, 26.0),
			rig_news_mint,
			"fly",
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": false,
				"flip_y": true,
				"modulate": Color(0.75, 0.95, 1.0, 0.22),
				"slices": 8,
			}
		)
		_draw_popushok_actor(
			portrait_mint,
			mint_pos,
			Vector2(62.0, 54.0),
			rig_news_mint,
			"fly",
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": false,
				"slices": 10,
			}
		)

		# 2 calm butterflies gliding over water lilies
		var flap_seq: Array[int] = [0, 1, 2, 1]
		if tex_but_swallow.size() >= 3:
			var bx1: float = w * 0.56 + cos(t * 1.1) * 42.0
			var by1: float = h * 0.54 + sin(t * 2.0) * 12.0
			var f1: int = flap_seq[int(t * 3.6) % 4]
			_draw_spr_ex(tex_but_swallow[f1], Vector2(bx1, by1), Vector2(1.45, 1.45), sin(t * 1.1) > 0.0, Color.WHITE)

		if tex_but_blue.size() >= 3:
			var bx2: float = w * 0.74 + sin(t * 0.9 + 1.4) * 34.0
			var by2: float = h * 0.50 + cos(t * 1.7) * 10.0
			var f2: int = flap_seq[int(t * 3.2 + 2.0) % 4]
			_draw_spr_ex(tex_but_blue[f2], Vector2(bx2, by2), Vector2(1.4, 1.4), cos(t * 0.9 + 1.4) < 0.0, Color.WHITE)

		# Dragonfly hovering smoothly over pond
		if not tex_dragonfly.is_empty():
			var df_t: float = fmod(t, 5.2)
			var df_x: float = lerpf(w * 0.38, w * 0.84, _smoothstep01(df_t / 2.2)) if df_t < 2.2 else (w * 0.84 if df_t < 3.6 else lerpf(w * 0.84, w * 0.38, _smoothstep01((df_t - 3.6) / 1.6)))
			var df_y: float = h * 0.62 + sin(t * 4.0) * 3.0
			var df_tex: Texture2D = tex_dragonfly[int(t * 9.0) % tex_dragonfly.size()]
			_draw_spr_ex(df_tex, Vector2(df_x, df_y), Vector2(1.3, 1.3), df_t >= 3.6, Color.WHITE)

		# 8 drifting dandelion seeds
		if tex_seed != null:
			for ds_i in range(8):
				var dx: float = fmod(float(ds_i * 67) + t * (12.0 + float(ds_i % 3) * 3.0), w + 24.0) - 12.0
				var dy: float = fmod(float(ds_i * 31) + sin(t * 1.2 + float(ds_i)) * 14.0 + t * 5.0, h - 28.0)
				_draw_spr_ex(tex_seed, Vector2(dx, dy), Vector2(1.2, 1.2), false, Color(1.0, 1.0, 0.94, 0.82))

	func _draw_channel_puhraoke(w: float, h: float) -> void:
		if bg_puhraoke != null:
			draw_texture_rect(bg_puhraoke, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.18, 0.14, 0.30, 1.0))

		var beat: float = t * 2.8

		# 3 sweeping stage spotlights synchronized with melody
		var beam_starts: Array[Vector2] = [
			Vector2(w * 0.30, 22.0),
			Vector2(w * 0.50, 16.0),
			Vector2(w * 0.70, 22.0),
		]
		var beam_xs: Array[float] = [
			w * 0.46 + sin(t * 1.2) * 48.0,
			w * 0.50 + cos(t * 1.0) * 24.0,
			w * 0.54 - sin(t * 1.2) * 48.0,
		]
		var beam_cols: Array[Color] = [
			Color(1.0, 0.84, 0.38, 0.11),
			Color(1.0, 0.64, 0.82, 0.10),
			Color(0.56, 0.88, 1.0, 0.10),
		]
		for b_i in range(3):
			_draw_spotlight(beam_starts[b_i], Vector2(beam_xs[b_i], h * 0.66), 34.0, beam_cols[b_i])

		var kar_st: Dictionary = _compute_puhraoke_state(w, h)
		var hover_lift: float = float(kar_st["hover_lift"])
		var is_hovering: bool = bool(kar_st["is_hovering"])
		var lead_pos: Vector2 = kar_st["lead_pos"] as Vector2
		var aud_positions: Array = kar_st["aud_positions"] as Array
		var mx: float = lead_pos.x
		var my: float = lead_pos.y

		# Lead singer (Mint Popuh): expressive 3D verse singing -> celebratory hovering flight & 360 chorus twirl
		_draw_popushok_actor(
			portrait_mint,
			lead_pos,
			Vector2(72.0, 62.0),
			rig_karaoke_lead,
			"fly" if is_hovering else "sing",
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": hover_lift,
				"shadow_y_offset": 30.0,
				"is_talking": true,
				"slices": 10,
			}
		)

		# Expanding golden vocal sound rings
		var wave_p: float = fmod(t * 1.4, 1.0)
		draw_arc(Vector2(mx, my - 10.0), 18.0 + wave_p * 26.0, -PI * 0.85, -PI * 0.15, 16, Color(1.0, 0.90, 0.44, (1.0 - wave_p) * 0.52), 2.0)

		# Rising jeweled Popuhovo pixel note sprites (puhraoke_note_0..3.png)
		var glow_cols: Array[Color] = [
			Color(1.0, 0.62, 0.84, 0.22),
			Color(1.0, 0.88, 0.36, 0.22),
			Color(0.50, 0.96, 0.78, 0.22),
			Color(0.58, 0.82, 1.0, 0.22),
		]
		for i in range(6):
			var np: float = fmod(t * 0.38 + float(i) * 0.167, 1.0)
			var nx: float = w * 0.39 + float(i) * (w * 0.044) + sin(t * 2.2 + float(i) * 1.3) * 12.0
			var ny: float = h * 0.46 - np * (h * 0.36)
			var na: float = sin(np * PI)
			if not tex_notes.is_empty():
				var note_idx: int = i % tex_notes.size()
				var n_tex: Texture2D = tex_notes[note_idx]
				var n_scale: float = 0.40 + 0.06 * sin(beat + float(i))
				var gc: Color = glow_cols[note_idx % glow_cols.size()]
				draw_circle(Vector2(nx, ny), 10.5, Color(gc.r, gc.g, gc.b, gc.a * na))
				_draw_spr_ex(n_tex, Vector2(nx, ny), Vector2(n_scale, n_scale), false, Color(1.0, 1.0, 1.0, na * 0.96))
			else:
				_draw_pixel_star(Vector2(nx, ny), 2.0, Color(1.0, 0.90, 0.44, na))

		# Cheering 3D Popushok audience (Snezhinka, Player, Strawberry) bouncing, fluttering & spinning on the beat
		var aud_rigs: Array[Popushok3DAnimator.TurnRig] = [
			rig_karaoke_aud_snezhik,
			rig_karaoke_aud_player,
			rig_karaoke_aud_berry,
		]
		var aud_portraits: Array[Dictionary] = [
			portrait_snezhik,
			_player_portrait_set(),
			portrait_strawberry,
		]
		var aud_sizes: Array[Vector2] = [
			Vector2(54.0, 48.0),
			Vector2(54.0, 48.0),
			Vector2(56.0, 48.0),
		]
		var aud_ph: Array[float] = [0.0, 1.1, 2.2]
		for a_idx in range(3):
			var apos: Vector2 = aud_positions[a_idx] as Vector2
			var ph: float = aud_ph[a_idx]
			var arig: Popushok3DAnimator.TurnRig = aud_rigs[a_idx]
			var asz: Vector2 = aud_sizes[a_idx]
			_draw_popushok_actor(
				aud_portraits[a_idx],
				apos,
				asz,
				arig,
				"sing",
				{
					"draw_wings": true,
					"draw_paws": true,
					"draw_shadow": true,
					"shadow_y_offset": asz.y * 0.44,
					"is_talking": fmod(t + ph, 3.2) < 1.9,
					"slices": 10,
				}
			)
			var cp: float = fmod(t * 0.55 + ph * 0.3, 1.0)
			if cp < 0.58:
				var ca: float = sin((cp / 0.58) * PI)
				var cy: float = apos.y - 26.0 - cp * 22.0
				if a_idx % 2 == 0:
					_draw_pixel_star(Vector2(apos.x, cy), 1.8, Color(1.0, 0.88, 0.42, ca))
				else:
					_draw_pixel_heart(Vector2(apos.x, cy), 2.0, Color(1.0, 0.54, 0.70, ca))

		# Fireflies & luna moths
		if not tex_moth.is_empty():
			for m_i in range(2):
				var lx: float = w * (0.20 if m_i == 0 else 0.80) + cos(t * 1.4 + float(m_i) * 2.0) * 16.0
				var ly: float = h * 0.35 + sin(t * 2.0 + float(m_i)) * 8.0
				var moth_tex: Texture2D = tex_moth[int(t * 4.2 + float(m_i)) % tex_moth.size()]
				_draw_spr_ex(moth_tex, Vector2(lx, ly), Vector2(1.3, 1.3), sin(t * 1.4 + float(m_i) * 2.0) > 0.0, Color.WHITE)

		for j in range(14):
			var fx: float = fmod(float(j * 59) + sin(t * 0.9 + float(j)) * 22.0, w)
			var fy: float = h * 0.24 + fmod(float(j * 37), h * 0.54) + cos(t * 1.3 + float(j)) * 12.0
			var fa: float = 0.35 + 0.65 * absf(sin(t * 2.2 + float(j) * 1.7))
			draw_circle(Vector2(fx, fy), 4.0, Color(1.0, 0.86, 0.34, 0.20 * fa))
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), Color(1.0, 0.96, 0.68, fa))

	func _draw_channel_kitchen(w: float, h: float) -> void:
		if bg_kitchen != null:
			draw_texture_rect(bg_kitchen, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.28, 0.16, 0.09, 1.0))

		# Flickering warm brick-oven firelight on the left + cozy wall sconce halos
		var flicker: float = 0.72 + 0.28 * sin(t * 7.4) * cos(t * 4.9)
		var oven_pos := Vector2(w * 0.195, h * 0.575)
		draw_circle(oven_pos, 46.0 + flicker * 8.0, Color(1.0, 0.54, 0.16, 0.13 * flicker))
		draw_circle(oven_pos, 26.0 + flicker * 5.0, Color(1.0, 0.74, 0.26, 0.20 * flicker))
		draw_circle(oven_pos + Vector2(0.0, 4.0), 13.0 + flicker * 3.0, Color(1.0, 0.92, 0.56, 0.24 * flicker))
		for s_x: float in [w * 0.33, w * 0.67]:
			draw_circle(Vector2(s_x, h * 0.42), 14.0 + flicker * 3.0, Color(1.0, 0.80, 0.36, 0.14 * flicker))

		# Tiny glowing embers drifting gently upward from the brick oven
		for e_i in range(8):
			var ep: float = fmod(t * 0.55 + float(e_i) * 0.14, 1.0)
			var ex: float = oven_pos.x + sin(t * 2.8 + float(e_i) * 1.9) * 14.0 + (float(e_i % 3) - 1.0) * 6.0
			var ey: float = oven_pos.y + 8.0 - ep * 42.0
			var ea: float = sin(ep * PI) * 0.85
			draw_rect(Rect2(roundf(ex), roundf(ey), 2.0, 2.0), Color(1.0, 0.84, 0.34, ea))

		var kit_st: Dictionary = _compute_kitchen_state(w, h)
		var otsi_pos: Vector2 = kit_st["otsi_pos"] as Vector2
		var gn_pos: Vector2 = kit_st["gn_pos"] as Vector2
		var helper_pos: Vector2 = kit_st["helper_pos"] as Vector2

		# Chef Otsi standing behind the oak pastry counter — crisp 2D animation with natural blinks & joyful gestures
		var otsi_cyc: float = fmod(t, 8.8)
		var otsi_row: int = 2
		var otsi_col: int = 0
		if otsi_cyc < 1.35:
			otsi_row = 2
			otsi_col = 0
		elif otsi_cyc < 2.55:
			otsi_row = 2
			otsi_col = 1
		elif otsi_cyc < 3.65:
			otsi_row = 2
			otsi_col = 2
		elif otsi_cyc < 4.45:
			otsi_row = 2
			otsi_col = 3
		elif otsi_cyc < 5.75:
			otsi_row = 0
			if rig_kitchen_otsi.blink_timer > 0.0:
				otsi_col = 2
			else:
				otsi_col = 1 if otsi_cyc > 5.05 else 0
		elif otsi_cyc < 7.10:
			otsi_row = 3
			otsi_col = 2
		elif otsi_cyc < 8.15:
			otsi_row = 3
			otsi_col = 1
		else:
			otsi_row = 0
			otsi_col = 2 if rig_kitchen_otsi.blink_timer > 0.0 else 3
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			tex_otsi_sheet,
			otsi_col,
			otsi_row,
			4,
			4,
			otsi_pos,
			Vector2(102.0, 136.0),
			rig_kitchen_otsi,
			{
				"flat_2d": true,
				"crop_bottom_ratio": 0.0,
				"default_faces_right": true,
				"draw_shadow": false,
				"extra_rot": sin(t * 1.6) * 0.022,
				"slices": 1,
			}
		)

		# Foreground oak counter cutout masks Otsi's lower legs behind the solid wood bar (exact seam at y=0.800)
		if bg_kitchen != null:
			var tex_sz: Vector2 = bg_kitchen.get_size()
			var counter_ratio_y: float = 0.800
			var src_y: float = floorf(tex_sz.y * counter_ratio_y)
			var src_rect := Rect2(0.0, src_y, tex_sz.x, tex_sz.y - src_y)
			var dst_y: float = h * counter_ratio_y
			var dst_rect := Rect2(0.0, dst_y, w, h - dst_y)
			draw_texture_rect_region(bg_kitchen, dst_rect, src_rect)

		# Co-host Gnezdyuh seated solidly ON the right foreground oak tabletop (cat-sized guardian vs human Otsi)
		var gn_talk: bool = fmod(t, 4.0) < 2.6
		_draw_ground_shadow(Vector2(gn_pos.x, gn_pos.y + 1.0), 18.0, 4.0, 0.26)
		_draw_popushok_actor(
			portrait_gnezdyuh,
			gn_pos,
			Vector2(48.0, 40.0),
			rig_kitchen_gnezdyuh,
			"sing",
			{
				"draw_wings": true,
				"draw_paws": false,
				"draw_shadow": false,
				"is_talking": gn_talk,
				"slices": 10,
			}
		)

		# Flying Kitchen Helper (Strawberry Popuh, ~100g palm-sized!) swooping across rafters
		_draw_popushok_actor(
			portrait_strawberry,
			helper_pos,
			Vector2(26.0, 23.0),
			rig_kitchen_helper,
			"fly",
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": false,
				"slices": 10,
			}
		)

		# Steaming golden berry pie firmly grounded on the oak counter (no floating lift!)
		var pie_pos := Vector2(w * 0.545, h * 0.822)
		_draw_ground_shadow(Vector2(w * 0.545, h * 0.842), 23.0, 5.0, 0.30)
		draw_circle(pie_pos, 26.0, Color(1.0, 0.86, 0.42, 0.14 + 0.05 * sin(t * 3.0)))
		if tex_berry_pie != null:
			_draw_spr_ex(tex_berry_pie, pie_pos, Vector2(1.48, 1.48), false, Color.WHITE)

		# Rising golden aroma swirls above the fresh berry pie
		for sw_i in range(4):
			var sp_prog: float = fmod(t * 0.42 + float(sw_i) * 0.25, 1.0)
			var base_x: float = pie_pos.x + (float(sw_i) - 1.5) * 9.0
			var base_y: float = pie_pos.y - 12.0 - sp_prog * 34.0
			var swirl_pts := PackedVector2Array()
			for seg in range(7):
				var sy: float = base_y - float(seg) * 4.5
				var sx: float = base_x + sin(t * 3.2 + float(sw_i) * 1.4 + float(seg) * 0.85) * 5.0
				swirl_pts.append(Vector2(sx, sy))
			var sw_alpha: float = sin(sp_prog * PI) * 0.56
			draw_polyline(swirl_pts, Color(1.0, 0.93, 0.70, sw_alpha), 1.8)

		for sp_k in range(6):
			var kp: float = fmod(t * 0.48 + float(sp_k) * 0.17, 1.0)
			var kx: float = pie_pos.x + sin(t * 2.0 + float(sp_k) * 1.7) * 34.0
			var ky: float = pie_pos.y - 14.0 - kp * 46.0
			_draw_sparkle_star(Vector2(kx, ky), 2.5, Color(1.0, 0.92, 0.54, sin(kp * PI) * 0.85))

	func _draw_channel_cosmos(w: float, h: float) -> void:
		if bg_cosmos != null:
			draw_texture_rect(bg_cosmos, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.07, 0.10, 0.22, 1.0))

		# Gently shimmering translucent aurora wave overlay across the night sky
		for r_idx in range(2):
			var base_y: float = h * (0.13 + float(r_idx) * 0.095)
			var pts := PackedVector2Array()
			for step in range(10):
				var fx: float = w * (0.06 + float(step) * 0.098)
				var fy: float = base_y + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 8.5
				pts.append(Vector2(fx, fy))
			for step in range(9, -1, -1):
				var fx: float = w * (0.06 + float(step) * 0.098)
				var fy: float = base_y + 13.0 + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 6.5
				pts.append(Vector2(fx, fy))
			var pulse_a: float = 0.08 + 0.05 * sin(t * 1.2 + float(r_idx) * 1.5)
			var col: Color = Color(0.28, 0.96, 0.82, pulse_a) if r_idx == 0 else Color(0.68, 0.54, 1.0, pulse_a)
			draw_polygon(pts, PackedColorArray([col]))

		# Twinkling stars across the northern horizon
		for st_i in range(10):
			var sx: float = w * (0.14 + float((st_i * 41) % 74) * 0.01)
			var sy: float = h * (0.06 + float((st_i * 19) % 28) * 0.01)
			var sp: float = 0.35 + 0.65 * absf(sin(t * 2.0 + float(st_i) * 1.4))
			_draw_sparkle_star(Vector2(sx, sy), 2.0 + 1.5 * sp, Color(0.92, 0.97, 1.0, 0.80 * sp))

		# Animated streaking golden shooting stars across the night sky
		for m_i in range(3):
			var cyc: float = fmod(t * 0.34 + float(m_i) * 0.37, 1.0)
			if cyc < 0.38:
				var mp: float = cyc / 0.38
				var start_p := Vector2(w * (0.76 - float(m_i) * 0.16), h * (0.07 + float(m_i) * 0.04))
				var end_p := start_p + Vector2(-w * 0.34, h * 0.24)
				var head: Vector2 = start_p.lerp(end_p, mp)
				var tail: Vector2 = start_p.lerp(end_p, maxf(0.0, mp - 0.24))
				var ma: float = sin(mp * PI)
				draw_line(tail, head, Color(1.0, 0.88, 0.46, 0.42 * ma), 2.4)
				draw_line(tail.lerp(head, 0.55), head, Color(1.0, 0.97, 0.82, 0.88 * ma), 1.4)
				_draw_sparkle_star(head, 3.8 * ma, Color(1.0, 0.96, 0.72, ma))

		# Warm pulsing terrace lantern glow on the right pillar
		var lamp_pos := Vector2(w * 0.845, h * 0.505)
		var lamp_p: float = 0.82 + 0.18 * sin(t * 3.1)
		draw_circle(lamp_pos, 24.0 * lamp_p, Color(1.0, 0.78, 0.34, 0.14 * lamp_p))
		draw_circle(lamp_pos, 11.0 * lamp_p, Color(1.0, 0.92, 0.60, 0.22 * lamp_p))

		var cos_st: Dictionary = _compute_cosmos_state(w, h)
		var sm_pos: Vector2 = cos_st["sm_pos"] as Vector2
		var larn_pos: Vector2 = cos_st["larn_pos"] as Vector2
		var float_pos: Vector2 = cos_st["float_pos"] as Vector2

		# Swamp Master whispering starry tales on the left of the observatory terrace in crisp 2D
		var sm_frame: int = 0
		if rig_cosmos_swamp.blink_timer > 0.0:
			sm_frame = 2
		else:
			var sm_cyc: float = fmod(t, 4.8)
			if sm_cyc < 1.5:
				sm_frame = 0
			elif sm_cyc < 2.8:
				sm_frame = 1
			elif sm_cyc < 3.6:
				sm_frame = 0
			else:
				sm_frame = 3
		draw_circle(sm_pos + Vector2(14.0, 8.0), 16.0, Color(0.46, 0.98, 0.78, 0.14 + 0.06 * sin(t * 2.5)))
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			tex_swamp_sheet,
			sm_frame,
			0,
			4,
			1,
			sm_pos,
			Vector2(87.0, 116.0),
			rig_cosmos_swamp,
			{
				"flat_2d": true,
				"crop_bottom_ratio": 0.0,
				"default_faces_right": true,
				"draw_shadow": true,
				"shadow_y_offset": 56.0,
				"extra_rot": sin(t * 1.35) * 0.020,
				"slices": 1,
			}
		)

		# Dragon Larn alternating serene stargazing (+ natural blink), chronicle reading & frost magic in crisp 2D
		var larn_cyc: float = fmod(t, 10.5)
		var larn_row: int = 3
		var larn_col: int = 0
		var frost_boost: float = 0.0
		if larn_cyc < 2.8:
			larn_row = 0
			if rig_cosmos_larn.blink_timer > 0.0:
				larn_col = 2
			elif larn_cyc < 1.1:
				larn_col = 0
			elif larn_cyc < 2.0:
				larn_col = 1
			else:
				larn_col = 3
		elif larn_cyc < 6.8:
			larn_row = 3
			var r_t: float = larn_cyc - 2.8
			if r_t < 0.9:
				larn_col = 0
			elif r_t < 1.9:
				larn_col = 1
			elif r_t < 3.1:
				larn_col = 2
			else:
				larn_col = 3
		else:
			larn_row = 2
			var f_t: float = larn_cyc - 6.8
			if f_t < 0.8:
				larn_col = 0
			elif f_t < 1.65:
				larn_col = 1
				frost_boost = 0.08
			elif f_t < 2.9:
				larn_col = 2
				frost_boost = 0.16
			else:
				larn_col = 3
				frost_boost = 0.06
		draw_circle(larn_pos + Vector2(-18.0, -4.0), 13.0 + frost_boost * 42.0, Color(0.58, 0.88, 1.0, 0.16 + frost_boost + 0.06 * cos(t * 2.8)))
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			tex_larn_sheet,
			larn_col,
			larn_row,
			4,
			4,
			larn_pos,
			Vector2(87.0, 116.0),
			rig_cosmos_larn,
			{
				"flat_2d": true,
				"crop_bottom_ratio": 0.0,
				"default_faces_right": true,
				"draw_shadow": true,
				"shadow_y_offset": 56.0,
				"extra_rot": sin(t * 1.2 + 1.1) * 0.018,
				"slices": 1,
			}
		)

		# Zero-Gravity Floating Crowned Popushok (palm-sized canon scale vs Swamp Master & Larn!)
		var float_alt: float = maxf(0.0, h * 0.815 - float_pos.y - 14.0)
		draw_circle(float_pos + Vector2(0.0, -2.0), 15.0, Color(1.0, 0.90, 0.48, 0.14 + 0.05 * sin(t * 2.6)))
		_draw_popushok_actor(
			_player_portrait_set(),
			float_pos,
			Vector2(28.0, 25.0),
			rig_cosmos_float,
			"fly",
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": float_alt,
				"shadow_y_offset": 14.0,
				"extra_rot": sin(t * 1.15) * 0.16,
				"slices": 10,
			}
		)

		# Luna moth gently circling the warm observatory lantern
		if not tex_moth.is_empty():
			var mx: float = lamp_pos.x + cos(t * 1.5) * 18.0
			var my: float = lamp_pos.y - 6.0 + sin(t * 2.2) * 10.0
			var m_tex: Texture2D = tex_moth[int(t * 4.2) % tex_moth.size()]
			_draw_spr_ex(m_tex, Vector2(mx, my), Vector2(1.25, 1.25), sin(t * 1.5) > 0.0, Color(0.96, 1.0, 0.94, 0.92))

		# Soft glowing fireflies drifting across the night terrace
		for f_i in range(14):
			var fx: float = fmod(float(f_i * 63) + sin(t * 0.85 + float(f_i)) * 20.0 + t * 4.5, w)
			var fy: float = h * 0.28 + fmod(float(f_i * 39), h * 0.50) + cos(t * 1.2 + float(f_i)) * 10.0
			var fa: float = 0.30 + 0.70 * absf(sin(t * 2.1 + float(f_i) * 1.6))
			var f_col: Color = Color(0.56, 0.98, 0.86, 0.20 * fa) if f_i % 2 == 0 else Color(1.0, 0.88, 0.44, 0.20 * fa)
			var c_col: Color = Color(0.88, 1.0, 0.96, fa) if f_i % 2 == 0 else Color(1.0, 0.97, 0.76, fa)
			draw_circle(Vector2(fx, fy), 4.2, f_col)
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), c_col)

	func _draw_interactive_magic() -> void:
		for rp: Dictionary in _magic_ripples:
			var pos: Vector2 = rp.get("pos", Vector2.ZERO) as Vector2
			var age: float = float(rp.get("age", 0.0))
			var dur: float = maxf(0.05, float(rp.get("dur", 0.6)))
			var prog: float = clampf(age / dur, 0.0, 1.0)
			var base_col: Color = rp.get("col", Color(1.0, 0.92, 0.56, 1.0)) as Color
			var alpha: float = (1.0 - prog) * 0.78
			var rad: float = 6.0 + prog * 38.0
			draw_arc(pos, rad, 0.0, TAU, 24, Color(base_col.r, base_col.g, base_col.b, alpha), 2.0)
			draw_arc(pos, rad * 0.62, 0.0, TAU, 18, Color(1.0, 0.98, 0.86, alpha * 0.65), 1.0)

		for p: Dictionary in _magic_particles:
			var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
			var age: float = float(p.get("age", 0.0))
			var dur: float = maxf(0.05, float(p.get("dur", 1.0)))
			var prog: float = clampf(age / dur, 0.0, 1.0)
			var alpha: float = sin(prog * PI) if prog < 0.22 else clampf(1.0 - (prog - 0.22) / 0.78, 0.0, 1.0)
			var col: Color = p.get("col", Color(1.0, 0.92, 0.56, 1.0)) as Color
			var kind: String = str(p.get("kind", "star"))
			var sc: float = float(p.get("scale", 1.0))
			var ph: float = float(p.get("phase", 0.0))
			var draw_col := Color(col.r, col.g, col.b, alpha)
			if kind == "heart":
				_draw_pixel_heart(pos, 2.0 * sc, draw_col)
			elif kind == "note" and not tex_notes.is_empty():
				var n_idx: int = int(p.get("note_idx", 0)) % tex_notes.size()
				var n_sc: float = 0.34 * sc * (0.92 + 0.10 * sin(t * 7.0 + ph))
				draw_circle(pos, 8.0, Color(col.r, col.g, col.b, alpha * 0.20))
				_draw_spr_ex(tex_notes[n_idx], pos, Vector2(n_sc, n_sc), false, Color(1.0, 1.0, 1.0, alpha))
			elif kind == "spark":
				var px: float = roundf(pos.x)
				var py: float = roundf(pos.y)
				draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), draw_col)
				draw_rect(Rect2(px, py, 2.0, 2.0), Color(1.0, 1.0, 0.96, alpha * 0.9))
			else:
				_draw_pixel_star(pos, 1.8 * sc, draw_col)

	func _draw_mirror_polish(w: float, h: float) -> void:
		# Periodic silky glass sheen diagonal sweep
		var sheen_t: float = fmod(t, 6.2)
		if sheen_t < 1.15:
			var sx: float = lerpf(-84.0, w + 84.0, sheen_t / 1.15)
			var pts := PackedVector2Array([
				Vector2(sx, 0.0),
				Vector2(sx + 24.0, 0.0),
				Vector2(sx - 56.0, h),
				Vector2(sx - 80.0, h),
			])
			draw_polygon(pts, PackedColorArray([Color(1.0, 0.99, 0.94, 0.10)]))
		else:
			draw_line(Vector2(14.0, 6.0), Vector2(48.0, 40.0), Color(1.0, 0.98, 0.92, 0.09), 2.0)
			draw_line(Vector2(30.0, 6.0), Vector2(46.0, 22.0), Color(1.0, 0.98, 0.92, 0.07), 1.5)

		# Subtle enchanted inner glass corner shadow so the scene sits recessed inside the carved bezel
		draw_rect(Rect2(0.0, 0.0, w, 2.0), Color(0.04, 0.02, 0.06, 0.26))
		draw_rect(Rect2(0.0, 0.0, 2.0, h), Color(0.04, 0.02, 0.06, 0.22))
		draw_rect(Rect2(w - 2.0, 0.0, 2.0, h), Color(0.04, 0.02, 0.06, 0.22))
		draw_rect(Rect2(0.0, h - 2.0, w, 2.0), Color(0.04, 0.02, 0.06, 0.26))

		# Channel-switch enchanted crystal flash
		if switch_fx > 0.0:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.68, 0.92, 1.0, switch_fx * 0.30))
			for sp_i in range(9):
				var sp_x: float = w * (0.12 + float((sp_i * 29) % 76) * 0.01)
				var sp_y: float = h * (0.16 + float((sp_i * 41) % 66) * 0.01)
				_draw_pixel_star(Vector2(sp_x, sp_y), 2.4 * switch_fx, Color(1.0, 0.96, 0.72, switch_fx))

	func _draw_sheet_cell(
		sheet: Texture2D,
		col_idx: int,
		row_idx: int,
		cols: int,
		rows: int,
		center: Vector2,
		scale_vec: Vector2,
		flip_x: bool = false,
		col: Color = Color.WHITE,
		crop_bottom_ratio: float = 0.0
	) -> void:
		if sheet == null:
			return
		var c_cnt: int = maxi(1, cols)
		var r_cnt: int = maxi(1, rows)
		var fw: float = float(sheet.get_width()) / float(c_cnt)
		var fh: float = float(sheet.get_height()) / float(r_cnt)
		var keep_h: float = fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(posmod(col_idx, c_cnt)) * fw, float(clampi(row_idx, 0, r_cnt - 1)) * fh, fw, keep_h)
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = scale_vec.y
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect_region(sheet, Rect2(-fw * 0.5, -fh * 0.5, fw, keep_h), src, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_sheet_frame(
		sheet: Texture2D,
		frame_idx: int,
		hframes: int,
		center: Vector2,
		scale_vec: Vector2,
		flip_x: bool = false,
		col: Color = Color.WHITE,
		crop_bottom_ratio: float = 0.0
	) -> void:
		if sheet == null:
			return
		var cols: int = maxi(1, hframes)
		var fw: float = float(sheet.get_width()) / float(cols)
		var fh: float = float(sheet.get_height())
		var keep_h: float = fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(frame_idx % cols) * fw, 0.0, fw, keep_h)
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = scale_vec.y
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect_region(sheet, Rect2(-fw * 0.5, -fh * 0.5, fw, keep_h), src, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_spr_ex(tex: Texture2D, center: Vector2, scale_vec: Vector2, flip_x: bool, col: Color = Color.WHITE, flip_y: bool = false) -> void:
		if tex == null:
			return
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = -scale_vec.y if flip_y else scale_vec.y
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_ground_shadow(center: Vector2, rx: float, ry: float, alpha: float) -> void:
		var col := Color(0.05, 0.08, 0.14, alpha)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(roundf(center.x - half_w), roundf(center.y + float(dy)), half_w * 2.0, 1.0), col)

	func _draw_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(21):
			var ang: float = float(i) / 20.0 * TAU
			pts.append(Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry))
		draw_polyline(pts, col, 1.5)

	func _draw_spotlight(top_pos: Vector2, foot_pos: Vector2, half_w: float, col: Color) -> void:
		var pts := PackedVector2Array([
			top_pos + Vector2(-4.0, 0.0),
			top_pos + Vector2(4.0, 0.0),
			foot_pos + Vector2(half_w, 0.0),
			foot_pos + Vector2(-half_w, 0.0),
		])
		draw_polygon(pts, PackedColorArray([col]))

	func _draw_sparkle_star(pos: Vector2, radius: float, col: Color) -> void:
		var r: float = maxf(1.5, radius)
		SparkleFx.draw_star_glint(self, pos, maxf(6.5, r * 3.0), col, r >= 3.2)

	func _draw_pixel_star(pos: Vector2, unit: float, col: Color) -> void:
		var u: float = maxf(1.0, roundf(unit))
		var cx: float = roundf(pos.x)
		var cy: float = roundf(pos.y)
		draw_rect(Rect2(cx - u * 0.5, cy - u * 2.5, u, u * 5.0), col)
		draw_rect(Rect2(cx - u * 2.5, cy - u * 0.5, u * 5.0, u), col)
		draw_rect(Rect2(cx - u * 0.5, cy - u * 0.5, u, u), Color(1.0, 0.99, 0.94, col.a))

	func _draw_pixel_heart(pos: Vector2, unit: float, col: Color) -> void:
		var u: float = maxf(1.0, roundf(unit))
		var cx: float = roundf(pos.x)
		var cy: float = roundf(pos.y)
		var hi := Color(minf(1.0, col.r + 0.26), minf(1.0, col.g + 0.26), minf(1.0, col.b + 0.26), col.a)
		draw_rect(Rect2(cx - u * 2.0, cy - u * 2.0, u * 2.0, u), col)
		draw_rect(Rect2(cx + u * 1.0, cy - u * 2.0, u * 2.0, u), col)
		draw_rect(Rect2(cx - u * 3.0, cy - u * 1.0, u * 7.0, u * 2.0), col)
		draw_rect(Rect2(cx - u * 2.0, cy + u * 1.0, u * 5.0, u), col)
		draw_rect(Rect2(cx - u * 1.0, cy + u * 2.0, u * 3.0, u), col)
		draw_rect(Rect2(cx, cy + u * 3.0, u, u), col)
		draw_rect(Rect2(cx - u * 2.0, cy - u * 1.0, u, u), hi)


# ==============================================================================
# CRISP HiDPI BROADCAST TEXT & CARVED WALNUT-GOLD PLAQUE OVERLAY (LINEAR FILTER)
# ==============================================================================

class PuhflixBroadcastTextLayer extends Control:
	var screen_ref: PuhflixScreenCanvas

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		if screen_ref == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		var ch: int = screen_ref.channel
		var t: float = screen_ref.t
		var font: Font = PopuhovoTheme.get_bold_font()

		match ch:
			1:
				_draw_pond_overlay(w, h, t, font)
			2:
				_draw_puhraoke_overlay(w, h, t, font)
			3:
				_draw_kitchen_overlay(w, h, t, font)
			4:
				_draw_cosmos_overlay(w, h, t, font)

		_draw_channel_pips_plaque(w, ch, t)

	func _draw_pond_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Floating crisp speech cue above Royal Popushok anchor
		var pop_p: float = fmod(t, 3.6) / 3.6
		if pop_p < 0.46 and font != null:
			var qa: float = sin((pop_p / 0.46) * PI)
			var quote: String = "«Пи-пи!»" if int(t / 3.6) % 2 == 0 else "«Мух!»"
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(w * 0.165, h * 0.42 - pop_p * 14.0),
				quote,
				15,
				Color(1.0, 0.97, 0.80, qa)
			)

		# Top-left carved walnut-and-gold LIVE badge
		var badge_rect := Rect2(9.0, 9.0, 146.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.155, 0.088, 0.048, 0.90),
			Color(0.92, 0.74, 0.30, 0.96)
		)
		var rec_a: float = 0.48 + 0.52 * absf(sin(t * 2.8))
		draw_circle(Vector2(22.0, 22.0), 5.5, Color(0.98, 0.24, 0.20, 0.28 * rec_a))
		draw_circle(Vector2(22.0, 22.0), 3.6, Color(0.98, 0.28, 0.22, rec_a))
		draw_circle(Vector2(21.0, 21.0), 1.3, Color(1.0, 0.86, 0.80, rec_a))
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "ПРЯМОЙ ЭФИР", 13, Color(1.0, 0.96, 0.86, 1.0))

		# Bottom carved walnut-and-gold news ticker ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			26.0,
			Color(0.145, 0.082, 0.042, 0.92),
			Color(0.93, 0.76, 0.32, 0.95)
		)
		if font != null:
			var ticker := "ПУХ-НОВОСТИ: У Волшебного пруда распустились розовые кувшинки  •  В пекарне испекли свежий брусничный пирог  •  Вечером ждут лунных мотыльков  •  Погода в Попухово: пушисто и тепло!     "
			var tw: float = maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
			var offset: float = fmod(t * 48.0, tw)
			PuhflixArt.draw_crisp_text(self, font, Vector2(-offset, h - 7.0), ticker, 14, Color(1.0, 0.95, 0.78, 1.0))
			PuhflixArt.draw_crisp_text(self, font, Vector2(tw - offset, h - 7.0), ticker, 14, Color(1.0, 0.95, 0.78, 1.0))
			# Clean walnut marquee endcaps keeping scrolling letters clear of bottom corner mirror clasps
			draw_rect(Rect2(0.0, h - 24.0, 18.0, 24.0), Color(0.145, 0.082, 0.042, 0.98))
			draw_rect(Rect2(w - 18.0, h - 24.0, 18.0, 24.0), Color(0.145, 0.082, 0.042, 0.98))
			draw_rect(Rect2(17.0, h - 22.0, 1.0, 19.0), Color(0.93, 0.76, 0.32, 0.50))
			draw_rect(Rect2(w - 18.0, h - 22.0, 1.0, 19.0), Color(0.93, 0.76, 0.32, 0.50))

	func _draw_puhraoke_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Carved walnut-and-gold karaoke sing-along lyric ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			26.0,
			Color(0.125, 0.068, 0.145, 0.92),
			Color(0.93, 0.76, 0.34, 0.95)
		)
		if font != null:
			var lyric := "♪ Пиии-мух-мух, пушистый луг — поёт Попухово вокруг! ♪"
			var l_size: Vector2 = font.get_string_size(lyric, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			var lx: float = roundf((w - l_size.x) * 0.5)
			var ly: float = roundf(h - 7.0)
			PuhflixArt.draw_crisp_text(self, font, Vector2(lx, ly), lyric, 14, Color(0.90, 0.84, 0.74, 0.72))
			var kp: float = fmod(t * 0.16, 1.0)
			var k_count: int = int(roundf(kp * float(lyric.length())))
			if k_count > 0:
				draw_string(font, Vector2(lx, ly), lyric.substr(0, k_count), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.90, 0.42, 1.0))

	func _draw_kitchen_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Floating crisp culinary cues above counter
		var cue_p: float = fmod(t, 3.8) / 3.8
		if cue_p < 0.55 and font != null:
			var ca: float = sin((cue_p / 0.55) * PI)
			var cue_idx: int = int(t / 3.8) % 3
			var cue_txt: String = "✦ Мята!" if cue_idx == 0 else ("✦ Корица!" if cue_idx == 1 else "♪ Ммм, пирог!")
			var cue_x: float = w * 0.49 if cue_idx == 2 else w * 0.61
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(cue_x, h * 0.43 - cue_p * 18.0),
				cue_txt,
				14,
				Color(1.0, 0.95, 0.68, ca)
			)

		# Top-left carved walnut-and-gold bakery badge
		var badge_rect := Rect2(9.0, 9.0, 186.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.175, 0.088, 0.044, 0.90),
			Color(0.95, 0.75, 0.32, 0.96)
		)
		var live_a: float = 0.48 + 0.52 * absf(sin(t * 3.0))
		draw_circle(Vector2(22.0, 22.0), 5.5, Color(1.0, 0.38, 0.18, 0.30 * live_a))
		draw_circle(Vector2(22.0, 22.0), 3.6, Color(0.98, 0.34, 0.18, live_a))
		draw_circle(Vector2(21.0, 21.0), 1.3, Color(1.0, 0.90, 0.72, live_a))
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "В ЭФИРЕ · ПЕКАРНЯ", 13, Color(1.0, 0.96, 0.84, 1.0))

		# Bottom carved walnut-and-gold recipe ticker
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			25.0,
			Color(0.155, 0.078, 0.038, 0.92),
			Color(0.95, 0.76, 0.32, 0.95)
		)
		if font != null:
			var ticker: String = (
				"КУХНЯ ОЦИ И ГНЕЗДЮХА · ВЫПУСК КОРОНАЦИИ: Праздничный брусничный пирог для Золотого Короля и Снежинки  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
				if FluffSystem.is_coronated()
				else "КУХНЯ ОЦИ И ГНЕЗДЮХА: Свежий брусничный пирог из печи  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
			)
			var tw: float = maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
			var offset: float = fmod(t * 44.0, tw)
			PuhflixArt.draw_crisp_text(self, font, Vector2(-offset, h - 7.0), ticker, 13, Color(1.0, 0.94, 0.76, 1.0))
			PuhflixArt.draw_crisp_text(self, font, Vector2(tw - offset, h - 7.0), ticker, 13, Color(1.0, 0.94, 0.76, 1.0))
			# Clean walnut marquee endcaps keeping scrolling letters clear of bottom corner mirror clasps
			draw_rect(Rect2(0.0, h - 23.0, 18.0, 23.0), Color(0.155, 0.078, 0.038, 0.98))
			draw_rect(Rect2(w - 18.0, h - 23.0, 18.0, 23.0), Color(0.155, 0.078, 0.038, 0.98))
			draw_rect(Rect2(17.0, h - 21.0, 1.0, 18.0), Color(0.95, 0.76, 0.32, 0.50))
			draw_rect(Rect2(w - 18.0, h - 21.0, 1.0, 18.0), Color(0.95, 0.76, 0.32, 0.50))

	func _draw_cosmos_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Soft crisp whispered fairytale cue above Swamp Master
		var story_p: float = fmod(t, 4.8) / 4.8
		if story_p < 0.54 and font != null:
			var sa: float = sin((story_p / 0.54) * PI)
			var story_txt: String = "✦ Новые короны зажигаются..." if int(t / 4.8) % 2 == 0 else "✦ Загадай желание!"
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(w * 0.21, h * 0.36 - story_p * 14.0),
				story_txt,
				14,
				Color(0.88, 0.97, 1.0, sa)
			)

		# Top-left carved walnut-and-gold night observatory badge
		var badge_rect := Rect2(9.0, 9.0, 224.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.082, 0.095, 0.195, 0.90),
			Color(0.82, 0.78, 0.42, 0.94)
		)
		var star_a: float = 0.52 + 0.48 * absf(sin(t * 2.4))
		var sp := Vector2(22.0, 22.0)
		draw_circle(sp, 5.0, Color(0.56, 0.94, 1.0, 0.22 * star_a))
		draw_line(sp + Vector2(-4.2, 0.0), sp + Vector2(4.2, 0.0), Color(1.0, 0.93, 0.50, star_a), 1.6)
		draw_line(sp + Vector2(0.0, -4.2), sp + Vector2(0.0, 4.2), Color(1.0, 0.93, 0.50, star_a), 1.6)
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "НОЧНОЙ ЭФИР · ЗВЕЗДОПАД", 13, Color(0.92, 0.97, 1.0, 1.0))

		# Bottom carved starry night caption ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			25.0,
			Color(0.072, 0.085, 0.175, 0.92),
			Color(0.76, 0.84, 0.56, 0.92)
		)
		if font != null:
			var night_line := "✦ Ночная обсерватория · Сказки Хозяина болот и Ларна под звездопадом ✦"
			var n_size: Vector2 = font.get_string_size(night_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
			var nx: float = roundf((w - n_size.x) * 0.5)
			PuhflixArt.draw_crisp_text(self, font, Vector2(nx, h - 7.0), night_line, 13, Color(0.92, 0.97, 1.0, 0.98))

	func _draw_channel_pips_plaque(w: float, active_ch: int, t: float) -> void:
		var pip_count: int = CHANNELS.size()
		var pip_step: float = 12.0
		var box_w: float = float(pip_count) * pip_step + 22.0
		var box_h: float = 22.0
		var box_x: float = floorf(w - box_w - 9.0)
		var box_y: float = 9.0
		var fill_c: Color = Color(0.095, 0.105, 0.205, 0.88) if active_ch == 4 else Color(0.145, 0.085, 0.055, 0.88)
		PuhflixArt.draw_walnut_plaque(self, Rect2(box_x, box_y, box_w, box_h), fill_c, Color(0.90, 0.72, 0.30, 0.94))
		var pulse: float = 0.82 + 0.18 * sin(t * 3.6)
		for c_i in range(pip_count):
			var px: float = box_x + 17.0 + float(c_i) * pip_step
			var py: float = box_y + box_h * 0.5
			var active: bool = (c_i == active_ch)
			if active:
				draw_circle(Vector2(px, py), 5.0 * pulse, Color(1.0, 0.86, 0.34, 0.26 * pulse))
				draw_circle(Vector2(px, py), 3.3, Color(1.0, 0.88, 0.36, 0.98))
				draw_circle(Vector2(px - 0.8, py - 0.8), 1.1, Color(1.0, 0.99, 0.88, 0.96))
			else:
				draw_circle(Vector2(px, py), 2.3, Color(0.56, 0.44, 0.32, 0.65))
				draw_circle(Vector2(px - 0.5, py - 0.5), 0.9, Color(0.86, 0.78, 0.64, 0.45))


# ==============================================================================
# ANIMATED GOLDEN CRYSTAL SPARKLE PULSE AT THE 4 MIRROR CORNER GEMS & CREST
# ==============================================================================

class PuhflixFrameGemFx extends Control:
	var t: float = 0.0
	var boost: float = 0.0

	# Exact 2x integer coordinates of the 4 faceted corner gems & crescent star on puhflix_mirror_frame.png (294x159 -> 588x318)
	const GEM_POSITIONS: Array[Vector2] = [
		Vector2(13.0, 13.0),    # Top-Left Turquoise
		Vector2(575.0, 13.0),   # Top-Right Amethyst
		Vector2(13.0, 305.0),   # Bottom-Left Amethyst
		Vector2(575.0, 305.0),  # Bottom-Right Turquoise
	]
	const GEM_COLORS: Array[Color] = [
		Color(0.46, 0.96, 0.94, 1.0),
		Color(0.84, 0.60, 1.0, 1.0),
		Color(0.84, 0.60, 1.0, 1.0),
		Color(0.46, 0.96, 0.94, 1.0),
	]

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func trigger_pulse() -> void:
		boost = 1.0
		queue_redraw()

	func step_fx(delta: float) -> void:
		t += delta
		boost = maxf(0.0, boost - delta * 1.9)
		queue_redraw()

	func _draw() -> void:
		for i in range(GEM_POSITIONS.size()):
			var pos: Vector2 = GEM_POSITIONS[i]
			var base_col: Color = GEM_COLORS[i]
			var wave: float = 0.5 + 0.5 * sin(t * 2.3 + float(i) * 1.57)
			var glint: float = clampf(pow(wave, 3.0) * 0.78 + boost * 0.85, 0.0, 1.0)
			# Soft colored gem aura
			var aura_a: float = (0.14 + 0.14 * wave + 0.24 * boost)
			draw_circle(pos, 9.0 + boost * 4.0, Color(base_col.r, base_col.g, base_col.b, aura_a))
			# Golden crystal 4-point pixel sparkle cross
			if glint > 0.14:
				var arm: float = roundf(3.0 + glint * 5.0)
				var gx: float = roundf(pos.x)
				var gy: float = roundf(pos.y)
				var gold_glint := Color(1.0, 0.94, 0.62, glint * 0.92)
				draw_rect(Rect2(gx - 1.0, gy - arm, 2.0, arm * 2.0), gold_glint)
				draw_rect(Rect2(gx - arm, gy - 1.0, arm * 2.0, 2.0), gold_glint)
				draw_rect(Rect2(gx - 1.0, gy - 1.0, 2.0, 2.0), Color(1.0, 1.0, 0.98, glint))

		# Subtle twinkle on the top-center Crescent Moon star (pixel 149, 5.5 -> 298, 11 at 2x)
		var moon_star := Vector2(298.0, 11.0)
		var mw: float = 0.5 + 0.5 * sin(t * 1.9 + 0.8)
		var mg: float = clampf(pow(mw, 4.0) * 0.85 + boost * 0.75, 0.0, 1.0)
		draw_circle(moon_star, 6.0 + boost * 3.0, Color(0.56, 0.96, 1.0, 0.12 + 0.18 * mg))
		if mg > 0.20:
			var arm_m: float = roundf(2.0 + mg * 4.0)
			draw_rect(Rect2(moon_star.x - 1.0, moon_star.y - arm_m, 2.0, arm_m * 2.0), Color(1.0, 0.96, 0.76, mg))
			draw_rect(Rect2(moon_star.x - arm_m, moon_star.y - 1.0, arm_m * 2.0, 2.0), Color(1.0, 0.96, 0.76, mg))
			draw_rect(Rect2(moon_star.x - 1.0, moon_star.y - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, mg))

		# Brief shimmer on the mid-side clasps during channel switch / click magic
		if boost > 0.05:
			for sp: Vector2 in [Vector2(9.0, 159.0), Vector2(579.0, 159.0)]:
				draw_circle(sp, 6.0 + boost * 3.0, Color(1.0, 0.92, 0.58, boost * 0.34))
				draw_rect(Rect2(sp.x - 1.0, sp.y - 4.0, 2.0, 8.0), Color(1.0, 0.96, 0.78, boost * 0.85))
				draw_rect(Rect2(sp.x - 4.0, sp.y - 1.0, 8.0, 2.0), Color(1.0, 0.96, 0.78, boost * 0.85))


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _screen: PuhflixScreenCanvas
var _text_layer: PuhflixBroadcastTextLayer
var _frame_fx: PuhflixFrameGemFx
var _title_lbl: Label
var _desc_lbl: Label
var _channel_pills: Array[Button] = []
var _channel: int = 0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	if _screen != null:
		_screen.refresh_coronated_sprites()
	EventBus.puhflix_requested.connect(_open_puhflix)
	EventBus.coronation_state_changed.connect(_on_coronation_state_changed)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.04, 0.08, 0.62)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = Vector2(684.0, 0.0)
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 24))
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	frame.add_child(vbox)

	# Title Plaque
	var header_center := CenterContainer.new()
	vbox.add_child(header_center)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(26, 9))
	header_center.add_child(badge)
	_title_lbl = PopuhovoTheme.make_label("", 22, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	badge.add_child(_title_lbl)

	# Ornate 16-bit Magic Mirror Showcase (588x318 outer bezel around exact 2x 540x270 glass)
	var mirror_center := CenterContainer.new()
	vbox.add_child(mirror_center)

	var mirror_stage := Control.new()
	mirror_stage.custom_minimum_size = MIRROR_FRAME_SIZE
	mirror_stage.size = MIRROR_FRAME_SIZE
	mirror_center.add_child(mirror_stage)

	# Subtle warm shadow under the carved oak frame
	var mirror_shadow := ColorRect.new()
	mirror_shadow.position = Vector2(10.0, 12.0)
	mirror_shadow.size = MIRROR_FRAME_SIZE - Vector2(20.0, 18.0)
	mirror_shadow.color = Color(0.07, 0.04, 0.03, 0.34)
	mirror_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_stage.add_child(mirror_shadow)

	# Back dark mirror glass panel (540x270 at 24, 24)
	var glass_back := ColorRect.new()
	glass_back.position = MIRROR_SCREEN_POS
	glass_back.size = MIRROR_SCREEN_SIZE
	glass_back.color = Color(0.05, 0.06, 0.11, 1.0)
	glass_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_stage.add_child(glass_back)

	# Crisp 16-bit pixel broadcast canvas (540x270 at 24, 24, TEXTURE_FILTER_NEAREST)
	_screen = PuhflixScreenCanvas.new()
	_screen.position = MIRROR_SCREEN_POS
	_screen.size = MIRROR_SCREEN_SIZE
	_screen.custom_minimum_size = MIRROR_SCREEN_SIZE
	_screen.mirror_tapped.connect(_on_mirror_tapped)
	mirror_stage.add_child(_screen)

	# Crisp HiDPI Cyrillic broadcast text & walnut-gold plaque layer (540x270 at 24, 24, TEXTURE_FILTER_LINEAR)
	_text_layer = PuhflixBroadcastTextLayer.new()
	_text_layer.screen_ref = _screen
	_text_layer.position = MIRROR_SCREEN_POS
	_text_layer.size = MIRROR_SCREEN_SIZE
	mirror_stage.add_child(_text_layer)

	# Ornate 16-bit carved oak & gold Magic Mirror foreground bezel (294x159 -> exact 2x 588x318)
	var frame_tex: Texture2D = PuhflixArt.load_texture_safe(PATH_MIRROR_FRAME, null, Vector2i(294, 159))
	if frame_tex != null:
		var bezel_rect := TextureRect.new()
		bezel_rect.texture = frame_tex
		bezel_rect.position = Vector2.ZERO
		bezel_rect.size = MIRROR_FRAME_SIZE
		bezel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bezel_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bezel_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bezel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_stage.add_child(bezel_rect)

	# Animated golden crystal sparkle pulse on the 4 corner gems & crescent crest
	_frame_fx = PuhflixFrameGemFx.new()
	_frame_fx.position = Vector2.ZERO
	_frame_fx.size = MIRROR_FRAME_SIZE
	mirror_stage.add_child(_frame_fx)

	# 5 Channel Pill Buttons
	var pills_row := HBoxContainer.new()
	pills_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pills_row.add_theme_constant_override("separation", 6)
	vbox.add_child(pills_row)
	_channel_pills.clear()
	for ch_idx in range(CHANNELS.size()):
		var spec: Dictionary = CHANNELS[ch_idx]
		var pill_txt: String = str(spec.get("pill_label", "Канал %d" % (ch_idx + 1)))
		var pill_btn := PopuhovoTheme.make_hud_pill_button(pill_txt, "", 13, Vector2(108, 32), false, 8)
		var target_ch: int = ch_idx
		pill_btn.pressed.connect(func() -> void: _select_channel(target_ch))
		pills_row.add_child(pill_btn)
		_channel_pills.append(pill_btn)

	# Channel Description
	_desc_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_constant_override("line_spacing", 2)
	_desc_lbl.custom_minimum_size = Vector2(588.0, 48.0)
	vbox.add_child(_desc_lbl)

	# Prev / Next / Close Buttons
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	var prev_btn := PopuhovoTheme.make_button("◀ Канал", "", 17, Vector2(146, 46), 22)
	prev_btn.pressed.connect(_prev_channel)
	btns.add_child(prev_btn)

	var next_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_NEXT"), "", 17, Vector2(220, 46), 24)
	next_btn.pressed.connect(_next_channel)
	btns.add_child(next_btn)

	var close_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_CLOSE"), "", 17, Vector2(204, 46), 24)
	close_btn.pressed.connect(_close_puhflix)
	btns.add_child(close_btn)


func _open_puhflix() -> void:
	if _screen != null:
		_screen.refresh_coronated_sprites()
	visible = true
	_sync_channel()
	_play_channel_sound()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _on_coronation_state_changed(_is_coronated: bool) -> void:
	if _screen != null:
		_screen.refresh_coronated_sprites()
	if _text_layer != null:
		_text_layer.queue_redraw()


func _on_mirror_tapped(_local_pos: Vector2) -> void:
	if _frame_fx != null:
		_frame_fx.trigger_pulse()
	_play_mirror_tap_sound()


func _play_mirror_tap_sound() -> void:
	match _channel:
		0:
			AudioSystem.play_chirp("snezhik")
		1:
			AudioSystem.play_chirp("suetun")
		2:
			AudioSystem.play_chirp("veseluh")
		3:
			AudioSystem.play_chirp("gribunchik")
		4:
			AudioSystem.play_chirp("star_snezhik")
		_:
			AudioSystem.play_chirp("snezhik")


func _select_channel(idx: int) -> void:
	var target: int = clampi(idx, 0, CHANNELS.size() - 1)
	if target == _channel:
		return
	_channel = target
	_sync_channel()
	_play_channel_sound()


func _prev_channel() -> void:
	_channel = (_channel - 1 + CHANNELS.size()) % CHANNELS.size()
	_sync_channel()
	_play_channel_sound()


func _next_channel() -> void:
	_channel = (_channel + 1) % CHANNELS.size()
	_sync_channel()
	_play_channel_sound()


func _play_channel_sound() -> void:
	match _channel:
		0:
			AudioSystem.play_chirp("snezhik")
		1:
			AudioSystem.play_chirp("suetun")
		2:
			AudioSystem.play_celebrate_chord()
		3:
			AudioSystem.play_cauldron_bubble()
		4:
			AudioSystem.play_flute_melody([659.25, 783.99, 987.77, 1318.51], 0.085)
		_:
			AudioSystem.play_ui_click()


func _sync_channel() -> void:
	var spec: Dictionary = CHANNELS[_channel]
	if visible:
		var ch_bgm: Array[String] = [
			"new_year_horovod",
			"suetun_news",
			"puhraoke_stage",
			"salon_berry",
			"starry_flight",
		]
		if _channel >= 0 and _channel < ch_bgm.size():
			AudioSystem.set_music_override(ch_bgm[_channel])
	if _screen != null:
		_screen.channel = _channel
		_screen.switch_fx = 1.0
		_screen.queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()
	if _frame_fx != null:
		_frame_fx.trigger_pulse()
	if _title_lbl != null:
		_title_lbl.text = "%s — %s" % [DataRegistry.loc("CHAR_PUHFLIX"), DataRegistry.loc(str(spec.get("title_key", "")))]
	if _desc_lbl != null:
		_desc_lbl.text = DataRegistry.loc(str(spec.get("desc_key", "")))
	for i in range(_channel_pills.size()):
		var pill: Button = _channel_pills[i]
		if pill == null:
			continue
		var is_active: bool = (i == _channel)
		if is_active:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
		else:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		if pill.has_meta("pill_label"):
			var plbl: Label = pill.get_meta("pill_label") as Label
			if plbl != null:
				plbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_active else PopuhovoTheme.INK_DARK)
				plbl.add_theme_color_override(
					"font_outline_color",
					Color(0.12, 0.05, 0.02, 0.90) if is_active else Color(1.0, 0.96, 0.86, 0.45)
				)


func _close_puhflix() -> void:
	visible = false
	AudioSystem.set_music_override("")
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible:
		return
	if _screen != null:
		_screen.step_fx(delta)
		_screen.queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()
	if _frame_fx != null:
		_frame_fx.step_fx(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_close_puhflix()
	elif event.is_action_pressed("puff") or event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
		_next_channel()
	elif event.is_action_pressed("move_left"):
		get_viewport().set_input_as_handled()
		_prev_channel()
