class_name TitleMenu
extends Control

## Live-village Title Screen featuring the carved mossy signboard crest over Popuhovo,
## animated golden fireflies & drifting petals, and a live Save Preview Card.

const SEASON_ICONS: Dictionary = {
	"spring": preload("res://assets/original/ui/icon_season_spring.png"),
	"summer": preload("res://assets/original/ui/icon_season_summer.png"),
	"autumn": preload("res://assets/original/ui/icon_season_autumn.png"),
	"winter": preload("res://assets/original/ui/icon_season_winter.png"),
}

var _ambient_canvas: TitleAmbientCanvas
var _stack: VBoxContainer
var _save_preview_card: PanelContainer
var _preview_portrait: AnimatedPopushokPortrait
var _preview_title_lbl: Label
var _preview_stats_lbl: Label
var _preview_season_ico: TextureRect
var _preview_sub_lbl: Label
var _continue_btn: Button
var _sound_btn: Button
var _last_muted: bool = false


func _ready() -> void:
	AudioSystem.set_title_screen_active(true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	EventBus.return_to_title_requested.connect(_open_title)
	if not EventBus.game_saved.is_connected(_on_save_updated):
		EventBus.game_saved.connect(_on_save_updated)
	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	if _stack != null:
		_stack.resized.connect(_sync_layout)
	call_deferred("_on_shown_sync")
	call_deferred("_sync_layout")


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.08, 0.05, 0.34)
	add_child(scrim)

	_ambient_canvas = TitleAmbientCanvas.new()
	_ambient_canvas.name = "TitleAmbientCanvas"
	_ambient_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ambient_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ambient_canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_ambient_canvas)

	_stack = VBoxContainer.new()
	_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	_stack.add_theme_constant_override("separation", 8)
	add_child(_stack)

	# Carved mossy title crest with crisp engine text centered inside the scroll
	var crest_holder := Control.new()
	crest_holder.custom_minimum_size = Vector2(436, 226)
	_stack.add_child(crest_holder)

	var crest_tex := TextureRect.new()
	crest_tex.texture = load("%sui_title_crest.png" % PopuhovoTheme.UI_DIR)
	crest_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	crest_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_holder.add_child(crest_tex)

	var scroll_box := VBoxContainer.new()
	scroll_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll_box.offset_left = 82
	scroll_box.offset_right = -82
	scroll_box.offset_top = 64
	scroll_box.offset_bottom = -54
	scroll_box.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_box.add_theme_constant_override("separation", 4)
	crest_holder.add_child(scroll_box)

	var title_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_MAIN"), 40, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	title_lbl.add_theme_color_override("font_outline_color", PopuhovoTheme.GOLD_ACCENT)
	title_lbl.add_theme_constant_override("outline_size", 3)
	scroll_box.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_SUB"), 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	scroll_box.add_child(sub_lbl)

	# Button card
	var card_center := CenterContainer.new()
	_stack.add_child(card_center)

	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(396, 0)
	card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	card_center.add_child(card)

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 7)
	card.add_child(btns)

	var play_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_PLAY"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 20, Vector2(320, 45), 28
	)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.pressed.connect(_start_new_game)
	btns.add_child(play_btn)

	# Compact inset Save Preview Card directly above "Продолжить"
	_save_preview_card = _build_save_preview_card()
	_save_preview_card.visible = false
	btns.add_child(_save_preview_card)

	_continue_btn = PopuhovoTheme.make_button(
		DataRegistry.loc("UI_CONTINUE"), "%sicon_load.png" % PopuhovoTheme.UI_DIR, 19, Vector2(320, 43), 28
	)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue_btn.pressed.connect(func() -> void:
		SaveSystem.load_game()
		_close_title()
	)
	btns.add_child(_continue_btn)

	var journal_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("HUD_BTN_JOURNAL"), "%sicon_journal.png" % PopuhovoTheme.UI_DIR, 19, Vector2(320, 43), 28
	)
	journal_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	journal_btn.pressed.connect(func() -> void: EventBus.journal_toggle_requested.emit())
	btns.add_child(journal_btn)

	_sound_btn = PopuhovoTheme.make_button(
		_sound_label_text(), "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 18, Vector2(320, 43), 28
	)
	_sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_refresh_buttons()
	)
	btns.add_child(_sound_btn)

	var quit_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_QUIT"), "", 18, Vector2(320, 43), 28
	)
	quit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quit_btn.visible = not OS.has_feature("web")
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	btns.add_child(quit_btn)


func _build_save_preview_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(320, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FBF2DC")
	sb.border_color = Color("#9E734A")
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.content_margin_left = 11
	sb.content_margin_right = 11
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0.24, 0.14, 0.06, 0.12)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, 1)
	panel.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(hbox)

	# 72x72 warm portrait medallion hosting the live AnimatedPopushokPortrait
	var portrait_box := PanelContainer.new()
	portrait_box.custom_minimum_size = Vector2(72, 72)
	portrait_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_box.clip_contents = false
	var med_sb := StyleBoxFlat.new()
	med_sb.bg_color = Color("#F3E2BA")
	med_sb.border_color = Color("#B58652")
	med_sb.border_width_left = 1
	med_sb.border_width_right = 1
	med_sb.border_width_top = 1
	med_sb.border_width_bottom = 1
	med_sb.corner_radius_top_left = 10
	med_sb.corner_radius_top_right = 10
	med_sb.corner_radius_bottom_left = 10
	med_sb.corner_radius_bottom_right = 10
	med_sb.content_margin_left = 0
	med_sb.content_margin_right = 0
	med_sb.content_margin_top = 0
	med_sb.content_margin_bottom = 0
	portrait_box.add_theme_stylebox_override("panel", med_sb)
	hbox.add_child(portrait_box)

	var portrait_stage := Control.new()
	portrait_stage.custom_minimum_size = Vector2(72, 72)
	portrait_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_box.add_child(portrait_stage)

	_preview_portrait = AnimatedPopushokPortrait.new()
	_preview_portrait.pixel_scale = 1
	_preview_portrait.show_player_wardrobe = false
	_preview_portrait.align_bottom = true
	_preview_portrait.allow_pet_click = true
	_preview_portrait.react_hop_px = 3.0
	_preview_portrait.tooltip_text = "Погладить сохранённого попушочка"
	_preview_portrait.set_species("player_baby", "")
	_preview_portrait.position = Vector2(6.0, 14.0)
	portrait_stage.add_child(_preview_portrait)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.alignment = BoxContainer.ALIGNMENT_CENTER
	info_col.add_theme_constant_override("separation", 3)
	hbox.add_child(info_col)

	_preview_title_lbl = PopuhovoTheme.make_label(
		"Сохранённый попушочек", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true
	)
	_preview_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	info_col.add_child(_preview_title_lbl)

	_preview_stats_lbl = PopuhovoTheme.make_label(
		"Корона: 5% · Глава 1 · Лето", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false
	)
	_preview_stats_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_preview_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_col.add_child(_preview_stats_lbl)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 5)
	sub_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	info_col.add_child(sub_row)

	_preview_season_ico = TextureRect.new()
	_preview_season_ico.texture = SEASON_ICONS["summer"] as Texture2D
	_preview_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview_season_ico.custom_minimum_size = Vector2(18, 18)
	_preview_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sub_row.add_child(_preview_season_ico)

	_preview_sub_lbl = PopuhovoTheme.make_label(
		"Пушистость: 85%", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false
	)
	_preview_sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_preview_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_row.add_child(_preview_sub_lbl)

	return panel


func _refresh_save_preview() -> void:
	if _save_preview_card == null:
		return
	var meta: Dictionary = SaveSystem.peek_save_metadata()
	var exists: bool = bool(meta.get("exists", false))
	_save_preview_card.visible = exists
	if not exists:
		return

	var crown_progress: int = int(meta.get("crown_progress", 0))
	var fluffiness: int = int(meta.get("fluffiness", 85))
	var story_arc: int = int(meta.get("story_arc", 1))
	var is_gold_crown: bool = bool(meta.get("is_gold_crown", false))
	var is_coronated: bool = bool(meta.get("is_coronated", false))
	var season_id: String = str(meta.get("season_id", "summer"))
	var water_treasures: int = int(meta.get("caught_water_treasures", 0))
	var eq_raw: Variant = meta.get("equipped_wardrobe", {})
	var eq_wardrobe: Dictionary = (eq_raw as Dictionary).duplicate() if typeof(eq_raw) == TYPE_DICTIONARY else {}

	if _preview_portrait != null:
		_preview_portrait.show_player_wardrobe = false
		_preview_portrait.set_species("player_baby", "crown_gold" if is_gold_crown else "")
		_preview_portrait.position = Vector2(6.0, 14.0)
		var has_any_wardrobe: bool = false
		for slot_val: Variant in eq_wardrobe.values():
			if not str(slot_val).is_empty():
				has_any_wardrobe = true
				break
		var wlayer_var: Variant = _preview_portrait.get("_wardrobe_layer")
		if wlayer_var is Control:
			var wlayer: Control = wlayer_var as Control
			wlayer.set("active", has_any_wardrobe)
			wlayer.set("equipped", eq_wardrobe)
			wlayer.set("pixel_scale_val", float(_preview_portrait.pixel_scale))
			wlayer.set("x_offset_px", 0.0)
			wlayer.queue_redraw()

	if _preview_title_lbl != null:
		_preview_title_lbl.text = "★ Коронованный попушочек" if is_coronated else "Сохранённый попушочек"
		_preview_title_lbl.add_theme_color_override(
			"font_color", Color(0.54, 0.30, 0.04, 1.0) if is_coronated else PopuhovoTheme.INK_DARK
		)

	if _preview_stats_lbl != null:
		_preview_stats_lbl.text = "Корона: %d%% · Глава %d · %s" % [
			crown_progress, story_arc, TimeSystem.get_season_title(season_id)
		]

	if _preview_season_ico != null:
		var ico_var: Variant = SEASON_ICONS.get(season_id, SEASON_ICONS["summer"])
		_preview_season_ico.texture = ico_var as Texture2D

	if _preview_sub_lbl != null:
		if water_treasures > 0:
			_preview_sub_lbl.text = "Пушистость: %d%% · Находок: %d" % [fluffiness, water_treasures]
		else:
			_preview_sub_lbl.text = "Пушистость: %d%%" % fluffiness


func _on_save_updated() -> void:
	_refresh_buttons()
	_refresh_save_preview()
	call_deferred("_sync_layout")


func _sound_label_text() -> String:
	var state := "Выкл" if AudioSystem.muted else "Вкл"
	return "%s: %s" % [DataRegistry.loc("HUD_BTN_SOUND"), state]


func _refresh_buttons() -> void:
	if _continue_btn != null:
		_continue_btn.disabled = not SaveSystem.has_save()
	if _sound_btn != null:
		_last_muted = AudioSystem.muted
		_sound_btn.text = _sound_label_text()
		_sound_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_sound_off.png" if AudioSystem.muted else "icon_sound_on.png"])


func _sync_layout() -> void:
	if _stack == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var need := _stack.get_combined_minimum_size()
	if need.x <= 0.0 or need.y <= 0.0:
		return
	var s := clampf(minf((vp.x - 32.0) / need.x, (vp.y - 32.0) / need.y), 0.45, 1.0)
	_stack.size = need
	_stack.pivot_offset = need * 0.5
	_stack.scale = Vector2(s, s)
	_stack.position = (vp - need) * 0.5


func _open_title() -> void:
	visible = true
	_on_shown_sync()
	call_deferred("_sync_layout")


func _on_shown_sync() -> void:
	AudioSystem.set_title_screen_active(true)
	_refresh_buttons()
	_refresh_save_preview()
	PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_layout")


func _start_new_game() -> void:
	FluffSystem.reset_for_new_game()
	_close_title()
	EventBus.new_game_started.emit()


func _close_title() -> void:
	visible = false
	AudioSystem.set_title_screen_active(false)
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(_delta: float) -> void:
	if visible and AudioSystem.muted != _last_muted:
		_refresh_buttons()


class TitleAmbientCanvas:
	extends Control

	const FIREFLY_COUNT := 24
	const PETAL_COUNT := 20

	var _time: float = 0.0
	var _fireflies: Array[Dictionary] = []
	var _petals: Array[Dictionary] = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_init_particles(Vector2(1280.0, 720.0))

	func _init_particles(bounds: Vector2) -> void:
		var w := maxf(320.0, bounds.x)
		var h := maxf(240.0, bounds.y)
		var rng := RandomNumberGenerator.new()
		rng.seed = 0x5449544C  # "TITL"

		_fireflies.clear()
		for i in range(FIREFLY_COUNT):
			_fireflies.append({
				"pos": Vector2(rng.randf_range(0.0, w), rng.randf_range(0.0, h)),
				"vx": rng.randf_range(-12.0, 14.0),
				"vy": rng.randf_range(-10.0, -3.5),
				"phase": rng.randf_range(0.0, TAU),
				"pulse_speed": rng.randf_range(1.6, 3.4),
				"sway": rng.randf_range(8.0, 22.0),
				"radius": rng.randf_range(2.0, 3.6),
				"warm_gold": (i % 4 != 0),
			})

		var petal_palette: Array[Color] = [
			Color(1.0, 0.80, 0.88, 0.72),
			Color(1.0, 0.92, 0.82, 0.68),
			Color(0.98, 0.86, 0.68, 0.64),
			Color(1.0, 0.72, 0.82, 0.70),
		]
		_petals.clear()
		for i in range(PETAL_COUNT):
			_petals.append({
				"pos": Vector2(rng.randf_range(0.0, w), rng.randf_range(0.0, h)),
				"vx": rng.randf_range(14.0, 32.0),
				"vy": rng.randf_range(12.0, 26.0),
				"phase": rng.randf_range(0.0, TAU),
				"tumble": rng.randf_range(2.2, 4.4),
				"sway": rng.randf_range(10.0, 26.0),
				"size": rng.randf_range(3.0, 5.0),
				"color": petal_palette[i % petal_palette.size()],
			})

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		var bounds := size if (size.x > 64.0 and size.y > 64.0) else Vector2(1280.0, 720.0)
		if _fireflies.is_empty():
			_init_particles(bounds)
		_time += delta
		var w := bounds.x
		var h := bounds.y

		for ff: Dictionary in _fireflies:
			var pos: Vector2 = ff["pos"] as Vector2
			var vx: float = float(ff["vx"]) + sin(_time * 0.9 + float(ff["phase"])) * float(ff["sway"]) * 0.45
			var vy: float = float(ff["vy"]) + cos(_time * 1.1 + float(ff["phase"])) * 4.5
			pos.x = fposmod(pos.x + vx * delta + 24.0, w + 48.0) - 24.0
			pos.y = fposmod(pos.y + vy * delta + 24.0, h + 48.0) - 24.0
			ff["pos"] = pos

		for pt: Dictionary in _petals:
			var pos: Vector2 = pt["pos"] as Vector2
			var vx: float = float(pt["vx"]) + sin(_time * 1.3 + float(pt["phase"])) * float(pt["sway"])
			var vy: float = float(pt["vy"]) + cos(_time * 1.8 + float(pt["phase"])) * 5.0
			pos.x = fposmod(pos.x + vx * delta + 24.0, w + 48.0) - 24.0
			pos.y = fposmod(pos.y + vy * delta + 24.0, h + 48.0) - 24.0
			pt["pos"] = pos

		queue_redraw()

	func _draw() -> void:
		for pt: Dictionary in _petals:
			var pos: Vector2 = pt["pos"] as Vector2
			var col: Color = pt["color"] as Color
			var sz: float = float(pt["size"])
			var step: int = int(floorf(_time * float(pt["tumble"]) + float(pt["phase"]))) % 4
			var px: float = floorf(pos.x)
			var py: float = floorf(pos.y)
			var light_col := Color(1.0, 0.98, 0.94, col.a * 0.85)
			match step:
				0:
					draw_rect(Rect2(px, py, sz, maxf(2.0, sz * 0.65)), col)
					draw_rect(Rect2(px + 1.0, py, maxf(1.0, sz * 0.45), 1.5), light_col)
				1:
					draw_rect(Rect2(px, py, sz * 0.8, sz * 0.8), col)
					draw_rect(Rect2(px + sz * 0.4, py + sz * 0.4, sz * 0.55, sz * 0.55), col)
				2:
					draw_rect(Rect2(px, py, maxf(2.0, sz * 0.65), sz), col)
					draw_rect(Rect2(px, py + 1.0, 1.5, maxf(1.0, sz * 0.45)), light_col)
				_:
					draw_rect(Rect2(px + sz * 0.3, py, sz * 0.75, sz * 0.65), col)
					draw_rect(Rect2(px, py + sz * 0.35, sz * 0.65, sz * 0.6), col)

		for ff: Dictionary in _fireflies:
			var pos: Vector2 = ff["pos"] as Vector2
			var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(ff["pulse_speed"]) + float(ff["phase"])))
			var r: float = float(ff["radius"])
			var is_gold: bool = bool(ff["warm_gold"])
			var glow_col := Color(1.0, 0.86, 0.42, 0.24 * pulse) if is_gold else Color(0.88, 1.0, 0.64, 0.22 * pulse)
			var mid_col := Color(1.0, 0.92, 0.54, 0.58 * pulse) if is_gold else Color(0.92, 1.0, 0.74, 0.54 * pulse)
			var core_col := Color(1.0, 0.99, 0.88, 0.92 * pulse)
			draw_circle(pos, r * 2.4, glow_col)
			draw_circle(pos, r * 1.15, mid_col)
			var core_sz := maxf(2.0, floorf(r * 0.9))
			draw_rect(Rect2(floorf(pos.x - core_sz * 0.5), floorf(pos.y - core_sz * 0.5), core_sz, core_sz), core_col)
