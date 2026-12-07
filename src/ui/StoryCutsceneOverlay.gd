class_name StoryCutsceneOverlay
extends Control

## Chapter transition banner + animated 16-bit pixel-art storybook cutscene
## introducing the misty Magic Marshes in Chapter IV (replayable from Journal).

const CUTSCENE_MARSH := "magic_marshes_legend"
const SLIDE_DURATION := 7.5
const SLIDES := [
	{
		"title_key": "CUTSCENE_MARSH_S0_TITLE",
		"body_key": "CUTSCENE_MARSH_S0_BODY",
	},
	{
		"title_key": "CUTSCENE_MARSH_S1_TITLE",
		"body_key": "CUTSCENE_MARSH_S1_BODY",
	},
	{
		"title_key": "CUTSCENE_MARSH_S2_TITLE",
		"body_key": "CUTSCENE_MARSH_S2_BODY",
	},
	{
		"title_key": "CUTSCENE_MARSH_S3_TITLE",
		"body_key": "CUTSCENE_MARSH_S3_BODY",
	},
]


class MarshCutsceneCanvas extends Control:
	var slide_idx: int = 0
	var t: float = 0.0
	var trans_fx: float = 0.0

	var l0_sky: Texture2D
	var l1_peaks: Texture2D
	var l2_clouds: Texture2D
	var l3_hills: Texture2D
	var l4_trees: Texture2D
	var l5_ground: Texture2D
	var l6_canopy: Texture2D

	var tex_arch: Texture2D
	var tex_heart: Texture2D
	var tex_reeds: Texture2D
	var tex_mush: Texture2D
	var tex_cloudberry: Texture2D

	var anim_baby: Dictionary = {}
	var anim_gold: Dictionary = {}
	var anim_mint: Dictionary = {}
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var pm := "res://assets/original/parallax_marsh/"
		l0_sky = load("%slayer_0_sky.png" % pm)
		l1_peaks = load("%slayer_1_peaks.png" % pm)
		l2_clouds = load("%slayer_2_clouds.png" % pm)
		l3_hills = load("%slayer_3_hills.png" % pm)
		l4_trees = load("%slayer_4_trees.png" % pm)
		l5_ground = load("%slayer_5_ground.png" % pm)
		l6_canopy = load("%slayer_6_canopy.png" % pm)

		var gd := "res://assets/placeholder/glade_nest/"
		tex_arch = load("%svillage/landmark_marsh_arch.png" % gd)
		tex_heart = load("%svillage/prop_marsh_heart.png" % gd)
		tex_reeds = load("%sbushes/bush_bog_cotton_reeds.png" % gd)
		tex_mush = load("%sbushes/bush_bog_mushrooms.png" % gd)
		tex_cloudberry = load("%sbushes/bush_cloudberry_full.png" % gd)

		var pfx := "res://assets/original/puhflix/"
		anim_baby = _load_anim_set(pfx, "player_baby")
		anim_gold = _load_anim_set(pfx, "player_gold")
		anim_mint = _load_anim_set(pfx, "mint_popuh")

		var wl := "res://assets/original/wildlife/"
		tex_moth = [load("%smoth_luna_0.png" % wl), load("%smoth_luna_1.png" % wl)]
		tex_dragonfly = [load("%sdragonfly_0.png" % wl), load("%sdragonfly_1.png" % wl)]

	func _load_anim_set(dir: String, sp: String) -> Dictionary:
		var fly_frames: Array[Texture2D] = [
			load("%sanim_%s_fly_0.png" % [dir, sp]),
			load("%sanim_%s_fly_1.png" % [dir, sp]),
			load("%sanim_%s_fly_2.png" % [dir, sp]),
		]
		return {
			"idle": load("%sanim_%s_idle.png" % [dir, sp]),
			"blink": load("%sanim_%s_blink.png" % [dir, sp]),
			"talk": load("%sanim_%s_talk.png" % [dir, sp]),
			"sway": load("%sanim_%s_sway.png" % [dir, sp]),
			"fly": fly_frames,
		}

	func _pick_fly_tex(anim: Dictionary, clock: float, flap_hz: float = 5.6) -> Texture2D:
		var frames: Array[Texture2D] = anim.get("fly", [])
		if frames.is_empty():
			return anim.get("idle", null)
		var seq: Array[int] = [0, 1, 2, 1]
		return frames[seq[int(floor(clock * flap_hz)) % 4]]

	func _pick_calm_tex(anim: Dictionary, clock: float, talking: bool = false, blink_offset: float = 0.0) -> Texture2D:
		var cyc := fmod(clock + blink_offset, 3.3)
		if cyc < 0.17:
			return anim.get("blink", anim.get("idle", null))
		if talking:
			return anim.get("talk", anim.get("idle", null)) if fmod(clock * 2.4, 1.0) < 0.52 else anim.get("idle", null)
		return anim.get("sway", anim.get("idle", null)) if fmod(clock + blink_offset, 2.4) > 1.2 else anim.get("idle", null)

	func _draw_tiled(tex: Texture2D, w: float, h: float, scroll_x: float, tint: Color = Color.WHITE) -> void:
		if tex == null:
			return
		var aspect := w / 384.0
		var scaled_w := 384.0 * aspect
		var scaled_h := 216.0 * aspect
		var y_off := (h - scaled_h) * 0.5
		var shift := fmod(scroll_x, scaled_w)
		if shift > 0.0:
			shift -= scaled_w
		for k in range(3):
			var dx := shift + float(k) * scaled_w
			if dx + scaled_w >= -4.0 and dx <= w + 4.0:
				draw_texture_rect(tex, Rect2(dx, y_off, scaled_w, scaled_h), false, tint)

	func _draw_spr(tex: Texture2D, center: Vector2, scale_vec: Vector2, flip_x: bool = false, col: Color = Color.WHITE) -> void:
		if tex == null:
			return
		var sx := -scale_vec.x if flip_x else scale_vec.x
		var sy := scale_vec.y
		var tw := float(tex.get_width())
		var th := float(tex.get_height())
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		var s := size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w := s.x
		var h := s.y

		# Base misty marsh parallax backdrop with distinct pan speeds per slide
		var pan := t * (14.0 if slide_idx == 0 else (20.0 if slide_idx == 3 else 7.0))
		_draw_tiled(l0_sky, w, h, -pan * 0.05)
		_draw_tiled(l1_peaks, w, h, -pan * 0.14)
		_draw_tiled(l2_clouds, w, h, -pan * 0.28)
		_draw_tiled(l3_hills, w, h, -pan * 0.48)
		_draw_tiled(l4_trees, w, h, -pan * 0.72)
		_draw_tiled(l5_ground, w, h, -pan * 1.0)

		if slide_idx == 0:
			_draw_scene_horizon(w, h)
		elif slide_idx == 1:
			_draw_scene_wisps(w, h)
		elif slide_idx == 2:
			_draw_scene_willow_heart(w, h)
		else:
			_draw_scene_flight_gate(w, h)

		_draw_tiled(l6_canopy, w, h, -pan * 1.25, Color(0.95, 1.0, 0.96, 0.92))

		# Drifting emerald mist ribbons & glowing will-o'-wisps in every scene
		for m_i in range(4):
			var my := h * (0.62 + float(m_i) * 0.08) + sin(t * 0.8 + float(m_i)) * 4.0
			draw_rect(Rect2(0, my, w, 10.0), Color(0.58, 0.96, 0.84, 0.08))

		for w_i in range(14):
			var wx := fmod(float(w_i * 71) + t * 14.0 + sin(t * 1.1 + float(w_i)) * 18.0, w)
			var wy := h * 0.24 + fmod(float(w_i * 43), h * 0.56) + cos(t * 1.4 + float(w_i)) * 10.0
			var pulse := 0.35 + 0.65 * absf(sin(t * 2.3 + float(w_i) * 1.4))
			draw_circle(Vector2(wx, wy), 5.0, Color(0.56, 1.0, 0.84, 0.22 * pulse))
			draw_rect(Rect2(roundf(wx) - 1.0, roundf(wy) - 1.0, 2.5, 2.5), Color(0.90, 1.0, 0.88, pulse))

		# Soft storybook slide fade-flash
		if trans_fx > 0.0:
			draw_rect(Rect2(0, 0, w, h), Color(0.64, 0.98, 0.86, trans_fx * 0.35))

	func _draw_scene_horizon(w: float, h: float) -> void:
		_draw_spr(tex_reeds, Vector2(w * 0.20, h * 0.78), Vector2(1.4, 1.4))
		_draw_spr(tex_reeds, Vector2(w * 0.80, h * 0.78), Vector2(1.4, 1.4), true)
		var mint_tex := _pick_fly_tex(anim_mint, t, 4.6)
		var mx := w * 0.50 + sin(t * 0.9) * 34.0
		var my := h * 0.46 + cos(t * 1.7) * 9.0
		_draw_spr(mint_tex, Vector2(mx, my), Vector2(1.15, 1.15), cos(t * 0.9) < 0.0)
		var m_tex := tex_moth[int(t * 4.0) % tex_moth.size()]
		_draw_spr(m_tex, Vector2(w * 0.32 + cos(t * 1.3) * 18.0, h * 0.34 + sin(t * 1.8) * 8.0), Vector2(1.3, 1.3), false)

	func _draw_scene_wisps(w: float, h: float) -> void:
		_draw_spr(tex_cloudberry, Vector2(w * 0.22, h * 0.76), Vector2(1.45, 1.45))
		_draw_spr(tex_mush, Vector2(w * 0.78, h * 0.78), Vector2(1.5, 1.5))
		_draw_spr(tex_reeds, Vector2(w * 0.50, h * 0.80), Vector2(1.4, 1.4))
		var df_x := w * 0.50 + sin(t * 1.2) * (w * 0.26)
		var df_y := h * 0.56 + cos(t * 2.2) * 10.0
		var df_tex := tex_dragonfly[int(t * 8.0) % tex_dragonfly.size()]
		_draw_spr(df_tex, Vector2(df_x, df_y), Vector2(1.45, 1.45), cos(t * 1.2) < 0.0)
		for l_i in range(2):
			var lx := w * (0.28 + float(l_i) * 0.44) + cos(t * 1.4 + float(l_i) * 2.0) * 22.0
			var ly := h * 0.38 + sin(t * 1.9 + float(l_i)) * 12.0
			var moth_tex := tex_moth[int(t * 4.5 + float(l_i)) % tex_moth.size()]
			_draw_spr(moth_tex, Vector2(lx, ly), Vector2(1.5, 1.5), sin(t * 1.4 + float(l_i) * 2.0) > 0.0)

	func _draw_scene_willow_heart(w: float, h: float) -> void:
		_draw_spr(tex_mush, Vector2(w * 0.32, h * 0.79), Vector2(1.3, 1.3))
		_draw_spr(tex_reeds, Vector2(w * 0.72, h * 0.79), Vector2(1.3, 1.3))
		var pulse := 0.55 + 0.45 * sin(t * 2.4)
		draw_circle(Vector2(w * 0.52, h * 0.58), 32.0 + pulse * 8.0, Color(0.52, 1.0, 0.82, 0.16 * pulse))
		_draw_spr(tex_heart, Vector2(w * 0.52, h * 0.62), Vector2(1.55, 1.55))

		var hero_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var h_tex := _pick_calm_tex(hero_anim, t, true, 0.2)
		var breath := 1.0 + 0.025 * sin(t * 2.6)
		_draw_spr(h_tex, Vector2(w * 0.26, h * 0.74), Vector2(1.35 * breath, 1.35 * (2.0 - breath)), false)

	func _draw_scene_flight_gate(w: float, h: float) -> void:
		draw_circle(Vector2(w * 0.74, h * 0.60), 34.0 + sin(t * 3.0) * 5.0, Color(0.56, 1.0, 0.86, 0.18))
		_draw_spr(tex_arch, Vector2(w * 0.74, h * 0.64), Vector2(1.45, 1.45))
		_draw_spr(tex_cloudberry, Vector2(w * 0.18, h * 0.78), Vector2(1.35, 1.35))

		var hero_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var prog := fmod(t * 0.28, 1.0)
		var px := lerpf(w * 0.16, w * 0.72, prog)
		var py := h * 0.56 - sin(prog * PI) * 24.0
		var fly_tex := _pick_fly_tex(hero_anim, t, 6.2)
		_draw_spr(fly_tex, Vector2(px, py), Vector2(1.32, 1.32), false)


var _banner_panel: PanelContainer
var _banner_kicker: Label
var _banner_title: Label
var _banner_timer: float = 0.0

var _modal_root: Control
var _canvas: MarshCutsceneCanvas
var _header_lbl: Label
var _caption_lbl: Label
var _dots_lbl: Label
var _prog_bar: ProgressBar
var _next_btn: Button
var _prev_btn: Button
var _slide_idx: int = 0
var _slide_timer: float = 0.0
var _pending_cutscene_id: String = ""
var _dialogue_open: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_banner()
	_build_cutscene_modal()

	EventBus.story_arc_changed.connect(_on_story_arc_changed)
	EventBus.story_cutscene_requested.connect(play_cutscene)
	EventBus.dialogue_requested.connect(func(_id: String, _n: Node) -> void: _dialogue_open = true)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)


func is_modal_open() -> bool:
	return _modal_root != null and _modal_root.visible


func _build_banner() -> void:
	var banner_center := CenterContainer.new()
	banner_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	banner_center.offset_top = 82
	banner_center.offset_bottom = 176
	banner_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_center)

	_banner_panel = PanelContainer.new()
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_banner_panel.custom_minimum_size = Vector2(540, 0)
	_banner_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(24, 12))
	banner_center.add_child(_banner_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(vbox)

	_banner_kicker = PopuhovoTheme.make_label("", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_banner_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_banner_kicker)

	_banner_title = PopuhovoTheme.make_label("", 22, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, true)
	_banner_title.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.03, 0.96))
	_banner_title.add_theme_constant_override("outline_size", 2)
	_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_banner_title)


func _build_cutscene_modal() -> void:
	_modal_root = Control.new()
	_modal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_root.visible = false
	_modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.02, 0.05, 0.05, 0.72)
	_modal_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_root.add_child(center)

	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = Vector2(660, 0)
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(24, 18))
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	frame.add_child(vbox)

	var hdr_wrap := CenterContainer.new()
	vbox.add_child(hdr_wrap)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(22, 6))
	hdr_wrap.add_child(badge)
	_header_lbl = PopuhovoTheme.make_label("", 22, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	badge.add_child(_header_lbl)

	var screen_box := PanelContainer.new()
	screen_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	vbox.add_child(screen_box)

	_canvas = MarshCutsceneCanvas.new()
	_canvas.custom_minimum_size = Vector2(580, 276)
	screen_box.add_child(_canvas)

	_prog_bar = ProgressBar.new()
	_prog_bar.custom_minimum_size = Vector2(0, 8)
	_prog_bar.max_value = 100.0
	_prog_bar.show_percentage = false
	var bar_styles := PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	_prog_bar.add_theme_stylebox_override("background", bar_styles["bg"])
	_prog_bar.add_theme_stylebox_override("fill", bar_styles["fill"])
	vbox.add_child(_prog_bar)

	_caption_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_caption_lbl)

	_dots_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	vbox.add_child(_dots_lbl)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	_prev_btn = PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_PREV"), "", 17, Vector2(150, 48), 16)
	_prev_btn.pressed.connect(_prev_slide)
	btns.add_child(_prev_btn)

	_next_btn = PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_NEXT"), "", 17, Vector2(210, 48), 16)
	_next_btn.pressed.connect(_next_slide)
	btns.add_child(_next_btn)

	var close_btn := PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_CLOSE"), "", 17, Vector2(160, 48), 16)
	close_btn.pressed.connect(_close_cutscene)
	btns.add_child(close_btn)


func _on_story_arc_changed(current_arc: int, completed_arc: int) -> void:
	if completed_arc <= 0:
		return
	AudioSystem.play_celebrate_chord()
	_banner_kicker.text = DataRegistry.loc("ARC_COMPLETE_BADGE_%d" % completed_arc)
	if current_arc >= 5:
		_banner_title.text = DataRegistry.loc("ARC_UNLOCK_FINALE")
	else:
		_banner_title.text = DataRegistry.loc("ARC_UNLOCK_BANNER_%d" % current_arc)
	_banner_panel.visible = true
	_banner_panel.modulate.a = 0.0
	_banner_timer = 5.4
	var tw := create_tween()
	tw.tween_property(_banner_panel, "modulate:a", 1.0, 0.25)

	if completed_arc == 3 and current_arc == 4 and not FluffSystem.seen_cutscenes.has(CUTSCENE_MARSH):
		if _dialogue_open:
			_pending_cutscene_id = CUTSCENE_MARSH
		else:
			play_cutscene(CUTSCENE_MARSH)


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	if not _pending_cutscene_id.is_empty():
		var cid := _pending_cutscene_id
		_pending_cutscene_id = ""
		call_deferred("play_cutscene", cid)


func play_cutscene(cutscene_id: String = CUTSCENE_MARSH) -> void:
	if cutscene_id != CUTSCENE_MARSH and not cutscene_id.is_empty():
		return
	FluffSystem.mark_cutscene_seen(CUTSCENE_MARSH)
	_slide_idx = 0
	_slide_timer = 0.0
	_sync_slide()
	_modal_root.visible = true
	AudioSystem.play_chirp("mint_popuh")
	PopuhovoTheme.sync_modal_lock(get_parent())


func _sync_slide() -> void:
	var spec: Dictionary = SLIDES[_slide_idx]
	if _canvas != null:
		_canvas.slide_idx = _slide_idx
		_canvas.trans_fx = 1.0
		_canvas.queue_redraw()
	if _header_lbl != null:
		_header_lbl.text = "%s — %s" % [DataRegistry.loc("CUTSCENE_MARSH_HEADER"), DataRegistry.loc(str(spec["title_key"]))]
	if _caption_lbl != null:
		_caption_lbl.text = DataRegistry.loc(str(spec["body_key"]))
	if _dots_lbl != null:
		var dots := ""
		for i in range(SLIDES.size()):
			dots += ("● " if i == _slide_idx else "○ ")
		_dots_lbl.text = "%s (%d / %d)" % [dots.strip_edges(), _slide_idx + 1, SLIDES.size()]
	if _prev_btn != null:
		_prev_btn.disabled = (_slide_idx <= 0)
	if _next_btn != null:
		_next_btn.text = DataRegistry.loc("CUTSCENE_BTN_FINISH" if _slide_idx >= SLIDES.size() - 1 else "CUTSCENE_BTN_NEXT")


func _prev_slide() -> void:
	if _slide_idx > 0:
		_slide_idx -= 1
		_slide_timer = 0.0
		_sync_slide()


func _next_slide() -> void:
	if _slide_idx < SLIDES.size() - 1:
		_slide_idx += 1
		_slide_timer = 0.0
		AudioSystem.play_chirp("player_baby")
		_sync_slide()
	else:
		_close_cutscene()


func _close_cutscene() -> void:
	if _modal_root != null:
		_modal_root.visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if _banner_panel != null and _banner_panel.visible:
		_banner_timer -= delta
		if _banner_timer <= 0.45 and _banner_timer > 0.0:
			_banner_panel.modulate.a = clampf(_banner_timer / 0.45, 0.0, 1.0)
		elif _banner_timer <= 0.0:
			_banner_panel.visible = false

	if is_modal_open() and _canvas != null:
		_canvas.t += delta
		_canvas.trans_fx = maxf(0.0, _canvas.trans_fx - delta * 2.2)
		_canvas.queue_redraw()
		_slide_timer += delta
		if _prog_bar != null:
			_prog_bar.value = clampf((_slide_timer / SLIDE_DURATION) * 100.0, 0.0, 100.0)
		if _slide_timer >= SLIDE_DURATION:
			_slide_timer = 0.0
			if _slide_idx < SLIDES.size() - 1:
				_slide_idx += 1
				AudioSystem.play_chirp("player_baby")
				_sync_slide()


func _unhandled_input(event: InputEvent) -> void:
	if not is_modal_open():
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_cutscene()
	elif event.is_action_pressed("interact") or event.is_action_pressed("puff") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_next_slide()
	elif event.is_action_pressed("move_left"):
		get_viewport().set_input_as_handled()
		_prev_slide()
	elif event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
		_next_slide()
