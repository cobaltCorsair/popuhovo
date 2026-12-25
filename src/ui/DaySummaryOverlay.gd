class_name DaySummaryOverlay
extends Control

## «Итоги дня в Попухово» — cozy storybook end-of-day ledger with animated ticking tallies,
## golden «Завтра в Попухово...» preview card, and smooth morning wake-up handoff.

const CARD_SIZE := Vector2(760.0, 544.0)
const TICK_DURATION: float = 0.85
const TICK_SFX_COOLDOWN: float = 0.068
const OPEN_INPUT_GUARD: float = 0.24

const ICON_MORNING := "res://assets/original/ui/icon_morning.png"
const ICON_SLEEP := "res://assets/original/ui/icon_action_sleep.png"
const ICON_STRAWBERRY := "res://assets/original/icons/berry_strawberry.png"
const ICON_BERRY_PIE := "res://assets/original/icons/dish_berry_pie.png"
const ICON_BELYASH := "res://assets/original/icons/item_belyash_hot.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_hud_crown_gold.png"
const ICON_PUFF := "res://assets/original/ui/icon_action_puff.png"
const ICON_STAR_DUST := "res://assets/original/icons/treasure_star_dust.png"
const ICON_RAINBOW_BTN := "res://assets/original/icons/icon_rainbow_button.png"
const ICON_FLUFF := "res://assets/original/ui/icon_hud_fluff.png"

const NIGHT_QUOTES: Array[Dictionary] = [
	{
		"species": "gnezdyuh",
		"speaker": "Гнездюх",
		"text": "«Хороший день пахнет ягодным пирогом и тёплым пухом. Выспись как следует, малыш!»",
	},
	{
		"species": "larn",
		"speaker": "Дракон Ларн",
		"text": "«Каждая тихая победа сегодня вписана золотыми чернилами в летопись Попухово.»",
	},
	{
		"species": "gnezdyuh",
		"speaker": "Гнездюх",
		"text": "«Пусть ночью приснится мягкое облачко — а утром пекарня уже согреет чайник!»",
	},
	{
		"species": "larn",
		"speaker": "Дракон Ларн",
		"text": "«Звёзды берегут деревню до рассвета. Завтра крылья понесут тебя ещё дальше.»",
	},
]

var _backdrop: ColorRect
var _card: PanelContainer
var _header_icon: TextureRect
var _date_label: Label
var _tally_rows: Array[Dictionary] = []
var _hooks_list: VBoxContainer
var _tomorrow_card: PanelContainer
var _buttons_total_lbl: Label
var _fluff_total_lbl: Label
var _quote_portrait: TextureRect
var _quote_speaker_lbl: Label
var _quote_text_lbl: Label
var _wake_btn: Button

var _tick_active: bool = false
var _tick_elapsed: float = 0.0
var _tick_sfx_cd: float = 0.0
var _open_guard: float = 0.0
var _glow_clock: float = 0.0
var _celebrated: bool = false
var _closing: bool = false
var _tex_cache: Dictionary = {}
var _active_tween: Tween


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	if not EventBus.day_summary_requested.is_connected(open_summary):
		EventBus.day_summary_requested.connect(open_summary)
	if not EventBus.return_to_title_requested.is_connected(_on_return_to_title):
		EventBus.return_to_title_requested.connect(_on_return_to_title)


func _load_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		var cached: Variant = _tex_cache.get(path, null)
		if cached is Texture2D:
			return cached as Texture2D
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			var tex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = tex
			return tex
	return null


func _make_icon_rect(path: String, px: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _load_tex(path)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.custom_minimum_size = Vector2(float(px), float(px))
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.06, 0.03, 0.02, 0.72)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = CARD_SIZE
	_card.pivot_offset = CARD_SIZE * 0.5
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(_card)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_child(root_vb)

	# --- 1. Header Banner ---
	var header_panel := PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 8))
	header_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(header_panel)

	var header_hb := HBoxContainer.new()
	header_hb.add_theme_constant_override("separation", 10)
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_panel.add_child(header_hb)

	_header_icon = _make_icon_rect(ICON_SLEEP, 28)
	header_hb.add_child(_header_icon)

	var title_vb := VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 0)
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hb.add_child(title_vb)

	var title_lbl := PopuhovoTheme.make_label(
		"«Итоги дня в Попухово»",
		22,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.add_theme_color_override("font_outline_color", Color(0.11, 0.04, 0.01, 0.95))
	title_lbl.add_theme_constant_override("outline_size", 2)
	title_vb.add_child(title_lbl)

	_date_label = PopuhovoTheme.make_label(
		"Лето, день 1 · Год 1",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	title_vb.add_child(_date_label)

	var sun_icon := _make_icon_rect(ICON_MORNING, 26)
	header_hb.add_child(sun_icon)

	# --- 2. Two-Column Body ---
	var body_hb := HBoxContainer.new()
	body_hb.add_theme_constant_override("separation", 14)
	body_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(body_hb)

	# Left Column: Animated Ticking Daily Tallies
	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 6)
	left_col.custom_minimum_size = Vector2(372.0, 0.0)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_child(left_col)

	var left_hdr := PopuhovoTheme.make_label(
		"✦ Подвиги и сборы дня",
		14,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	left_col.add_child(left_hdr)

	var tally_defs: Array[Dictionary] = [
		{"id": "berries", "label": "Собрано ягод и находок", "icon": ICON_STRAWBERRY, "kind": "int"},
		{"id": "dishes", "label": "Испечено и приготовлено", "icon": ICON_BERRY_PIE, "kind": "int"},
		{"id": "fair", "label": "Обслужено на Пух-ярмарке", "icon": ICON_BELYASH, "kind": "fair"},
		{"id": "buttons", "label": "Получено радужных пуговок", "icon": ICON_CROWN_GOLD, "kind": "plus"},
		{"id": "combo", "label": "Рекорд «Пушистого потока»", "icon": ICON_PUFF, "kind": "combo"},
		{"id": "wonders", "label": "Зал Чудес и приключения", "icon": ICON_STAR_DUST, "kind": "int"},
	]

	_tally_rows.clear()
	for i: int in range(tally_defs.size()):
		var tdef: Dictionary = tally_defs[i]
		var row_card := PanelContainer.new()
		row_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_card.custom_minimum_size = Vector2(0.0, 46.0)
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.98, 0.93, 0.83, 0.92)
		rsb.border_color = Color(0.64, 0.46, 0.28, 0.72)
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(8)
		rsb.content_margin_left = 10
		rsb.content_margin_right = 12
		rsb.content_margin_top = 5
		rsb.content_margin_bottom = 5
		row_card.add_theme_stylebox_override("panel", rsb)
		left_col.add_child(row_card)

		var rhb := HBoxContainer.new()
		rhb.add_theme_constant_override("separation", 8)
		row_card.add_child(rhb)

		var rico := _make_icon_rect(str(tdef.get("icon", "")), 24)
		rhb.add_child(rico)

		var rname := PopuhovoTheme.make_label(
			str(tdef.get("label", "")),
			14,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		rname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rname.clip_text = true
		rhb.add_child(rname)

		var rval := PopuhovoTheme.make_label(
			"0",
			16,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_RIGHT,
			false,
			true
		)
		rval.custom_minimum_size = Vector2(78.0, 0.0)
		rhb.add_child(rval)

		_tally_rows.append({
			"id": str(tdef.get("id", "")),
			"kind": str(tdef.get("kind", "int")),
			"panel": row_card,
			"value_lbl": rval,
			"target_a": 0,
			"target_b": 0,
			"shown_a": 0,
			"shown_b": 0,
			"delay": float(i) * 0.055,
		})

	# Right Column: «Завтра в Попухово...» + Totals Badge + Cozy Quote
	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 8)
	right_col.custom_minimum_size = Vector2(302.0, 0.0)
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_child(right_col)

	# Glowing Golden Parchment Card
	_tomorrow_card = PanelContainer.new()
	_tomorrow_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tomorrow_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(1.0, 0.96, 0.82, 0.97)
	tsb.border_color = Color(0.88, 0.66, 0.18, 0.98)
	tsb.set_border_width_all(2)
	tsb.set_corner_radius_all(10)
	tsb.content_margin_left = 12
	tsb.content_margin_right = 12
	tsb.content_margin_top = 10
	tsb.content_margin_bottom = 10
	tsb.shadow_color = Color(0.98, 0.80, 0.28, 0.32)
	tsb.shadow_size = 6
	tsb.shadow_offset = Vector2(0.0, 1.0)
	_tomorrow_card.add_theme_stylebox_override("panel", tsb)
	right_col.add_child(_tomorrow_card)

	var tomorrow_vb := VBoxContainer.new()
	tomorrow_vb.add_theme_constant_override("separation", 7)
	tomorrow_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tomorrow_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tomorrow_card.add_child(tomorrow_vb)

	var tomorrow_hdr := HBoxContainer.new()
	tomorrow_hdr.add_theme_constant_override("separation", 6)
	tomorrow_vb.add_child(tomorrow_hdr)

	tomorrow_hdr.add_child(_make_icon_rect(ICON_MORNING, 20))
	var tomorrow_title := PopuhovoTheme.make_label(
		"Завтра в Попухово...",
		16,
		Color(0.44, 0.24, 0.04, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	tomorrow_hdr.add_child(tomorrow_title)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.84, 0.64, 0.24, 0.55)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tomorrow_vb.add_child(divider)

	var hooks_scroll := ScrollContainer.new()
	hooks_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hooks_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hooks_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(hooks_scroll, 6)
	tomorrow_vb.add_child(hooks_scroll)

	_hooks_list = VBoxContainer.new()
	_hooks_list.add_theme_constant_override("separation", 6)
	_hooks_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PopuhovoTheme.add_scroll_child(hooks_scroll, _hooks_list, 6)

	# Total Rainbow Buttons & Fluffiness Badge
	var totals_badge := PanelContainer.new()
	totals_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 7))
	totals_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_child(totals_badge)

	var totals_hb := HBoxContainer.new()
	totals_hb.add_theme_constant_override("separation", 10)
	totals_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_badge.add_child(totals_hb)

	var btn_stat_hb := HBoxContainer.new()
	btn_stat_hb.add_theme_constant_override("separation", 5)
	btn_stat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_stat_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_hb.add_child(btn_stat_hb)
	btn_stat_hb.add_child(_make_icon_rect(ICON_RAINBOW_BTN, 20))
	_buttons_total_lbl = PopuhovoTheme.make_label(
		"0 пуг.",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	btn_stat_hb.add_child(_buttons_total_lbl)

	var sep_dot := PopuhovoTheme.make_label("·", 14, Color(0.86, 0.74, 0.56, 0.7), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	totals_hb.add_child(sep_dot)

	var fluff_stat_hb := HBoxContainer.new()
	fluff_stat_hb.add_theme_constant_override("separation", 5)
	fluff_stat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fluff_stat_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_hb.add_child(fluff_stat_hb)
	fluff_stat_hb.add_child(_make_icon_rect(ICON_FLUFF, 20))
	_fluff_total_lbl = PopuhovoTheme.make_label(
		"Пух 85%",
		14,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	fluff_stat_hb.add_child(_fluff_total_lbl)

	# Cozy Quote Card from Gnezdyuh / Larn
	var quote_card := PanelContainer.new()
	quote_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var qsb := StyleBoxFlat.new()
	qsb.bg_color = Color(0.95, 0.89, 0.77, 0.90)
	qsb.border_color = Color(0.66, 0.50, 0.33, 0.65)
	qsb.set_border_width_all(1)
	qsb.set_corner_radius_all(8)
	qsb.content_margin_left = 10
	qsb.content_margin_right = 10
	qsb.content_margin_top = 7
	qsb.content_margin_bottom = 7
	quote_card.add_theme_stylebox_override("panel", qsb)
	right_col.add_child(quote_card)

	var quote_hb := HBoxContainer.new()
	quote_hb.add_theme_constant_override("separation", 8)
	quote_card.add_child(quote_hb)

	_quote_portrait = _make_icon_rect(PopuhovoTheme.get_portrait_path("gnezdyuh"), 36)
	quote_hb.add_child(_quote_portrait)

	var quote_vb := VBoxContainer.new()
	quote_vb.add_theme_constant_override("separation", 2)
	quote_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quote_hb.add_child(quote_vb)

	_quote_speaker_lbl = PopuhovoTheme.make_label(
		"Гнездюх",
		12,
		Color(0.45, 0.25, 0.08, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	quote_vb.add_child(_quote_speaker_lbl)

	_quote_text_lbl = PopuhovoTheme.make_label(
		"",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_quote_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote_vb.add_child(_quote_text_lbl)

	# --- 3. Bottom Wake-Up CTA ---
	var cta_row := HBoxContainer.new()
	cta_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cta_row.add_theme_constant_override("separation", 12)
	root_vb.add_child(cta_row)

	_wake_btn = PopuhovoTheme.make_button(
		"Проснуться в новое утро! ★",
		ICON_MORNING,
		18,
		Vector2(340.0, 48.0),
		24,
		true
	)
	_wake_btn.pressed.connect(close_summary)
	cta_row.add_child(_wake_btn)


func open_summary(summary: Dictionary = {}) -> void:
	var data: Dictionary = summary.duplicate(true) if not summary.is_empty() else FluffSystem.build_day_summary_snapshot()
	_closing = false
	_celebrated = false
	_tick_elapsed = 0.0
	_tick_sfx_cd = 0.0
	_open_guard = OPEN_INPUT_GUARD
	_glow_clock = 0.0

	var day_label: String = str(data.get("day_label", TimeSystem.get_date_label()))
	var year_num: int = maxi(1, int(data.get("year", TimeSystem.year)))
	_date_label.text = "%s · Год %d" % [day_label, year_num]
	_header_icon.texture = _load_tex(ICON_SLEEP if TimeSystem.is_night() else ICON_MORNING)

	var raw_stats: Variant = data.get("stats", {})
	var stats: Dictionary = raw_stats as Dictionary if raw_stats is Dictionary else {}
	var berries: int = maxi(0, int(stats.get("berries_gathered", 0)))
	var dishes: int = maxi(0, int(stats.get("dishes_crafted", 0)))
	var fair_served: int = maxi(0, int(stats.get("fair_served", 0)))
	var fair_earned: int = maxi(0, int(stats.get("fair_earned", 0)))
	var buttons_earned: int = maxi(0, int(stats.get("buttons_earned", 0)))
	var combo_best: int = maxi(1, int(stats.get("combo_best", 1)))
	var wonders: int = maxi(0, int(stats.get("museum_donated", 0))) + maxi(0, int(stats.get("adventures_done", 0)))

	for row: Dictionary in _tally_rows:
		var rid: String = str(row.get("id", ""))
		row["shown_a"] = 1 if rid == "combo" else 0
		row["shown_b"] = 0
		match rid:
			"berries":
				row["target_a"] = berries
				row["target_b"] = 0
			"dishes":
				row["target_a"] = dishes
				row["target_b"] = 0
			"fair":
				row["target_a"] = fair_served
				row["target_b"] = fair_earned
			"buttons":
				row["target_a"] = buttons_earned
				row["target_b"] = 0
			"combo":
				row["target_a"] = combo_best
				row["target_b"] = 0
			"wonders":
				row["target_a"] = wonders
				row["target_b"] = 0
		_render_tally_row(row, int(row["shown_a"]), int(row["shown_b"]), false)

	# Populate «Завтра в Попухово...» hooks
	for ch in _hooks_list.get_children():
		ch.queue_free()
	var raw_hooks: Variant = data.get("tomorrow_hooks", [])
	var hooks: Array[String] = []
	if typeof(raw_hooks) == TYPE_ARRAY:
		for hv in (raw_hooks as Array):
			var hs: String = str(hv).strip_edges()
			if not hs.is_empty():
				hooks.append(hs)
	if hooks.is_empty():
		hooks.append("Утром ждут новые поручения Вестника, свежая Пух-ярмарка и кольца ветра!")

	for hook_text: String in hooks:
		var clean_text: String = hook_text
		if clean_text.begins_with("★ "):
			clean_text = clean_text.substr(2).strip_edges()
		elif clean_text.begins_with("★"):
			clean_text = clean_text.substr(1).strip_edges()
		var item_hb := HBoxContainer.new()
		item_hb.add_theme_constant_override("separation", 6)
		item_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bullet := PopuhovoTheme.make_label("★", 13, Color(0.78, 0.50, 0.06, 1.0), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		bullet.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		bullet.custom_minimum_size = Vector2(14.0, 0.0)
		item_hb.add_child(bullet)
		var hlbl := PopuhovoTheme.make_label(clean_text, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
		hlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hlbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		item_hb.add_child(hlbl)
		_hooks_list.add_child(item_hb)

	# Populate current Rainbow Buttons & Fluffiness badge
	var total_buttons: int = int(data.get("rainbow_buttons", FluffSystem.rainbow_buttons))
	_buttons_total_lbl.text = "%d пуг." % total_buttons
	_fluff_total_lbl.text = "Пушёность %d%%" % FluffSystem.fluffiness

	# Pick rotating cozy quote from Gnezdyuh / Larn
	var q_idx: int = posmod(TimeSystem.total_days + year_num, NIGHT_QUOTES.size())
	var q_entry: Dictionary = NIGHT_QUOTES[q_idx]
	var q_species: String = str(q_entry.get("species", "gnezdyuh"))
	_quote_portrait.texture = _load_tex(PopuhovoTheme.get_portrait_path(q_species))
	_quote_speaker_lbl.text = "✦ %s" % str(q_entry.get("speaker", "Гнездюх"))
	_quote_text_lbl.text = str(q_entry.get("text", ""))

	visible = true
	_tick_active = true
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)

	# Gentle storybook open animation
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_backdrop.modulate.a = 0.0
	_card.modulate.a = 0.0
	_card.scale = Vector2(0.94, 0.94)
	_active_tween = create_tween()
	_active_tween.set_parallel(true)
	_active_tween.tween_property(_backdrop, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(_card, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func close_summary() -> void:
	if not visible or _closing:
		return
	_closing = true
	_tick_active = false
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	visible = false
	FluffSystem.reset_day_stats()
	PopuhovoTheme.sync_modal_lock(get_parent())
	var morning_date: String = TimeSystem.get_date_label()
	EventBus.toast_message.emit("★ Доброе утро в Попухово! %s — пусть день будет пушистым!" % morning_date)
	_closing = false


func _on_return_to_title() -> void:
	if not visible:
		return
	_tick_active = false
	_closing = false
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _render_tally_row(row: Dictionary, val_a: int, val_b: int, is_final: bool) -> void:
	var lbl := row.get("value_lbl", null) as Label
	if lbl == null:
		return
	var kind: String = str(row.get("kind", "int"))
	var active_highlight: bool = false
	match kind:
		"fair":
			if val_b > 0:
				lbl.text = "%d (%d пуг.)" % [val_a, val_b]
			else:
				lbl.text = str(val_a)
			active_highlight = (val_a > 0 or val_b > 0)
		"plus":
			lbl.text = "+%d" % val_a if val_a > 0 else "0"
			active_highlight = val_a > 0
		"combo":
			lbl.text = "×%d" % maxi(1, val_a)
			active_highlight = val_a >= 2
		_:
			lbl.text = str(val_a)
			active_highlight = val_a > 0

	if active_highlight:
		lbl.add_theme_color_override("font_color", Color(0.58, 0.29, 0.04, 1.0) if is_final else Color(0.42, 0.21, 0.06, 1.0))
	else:
		lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)


func _process(delta: float) -> void:
	if not visible:
		return
	if _open_guard > 0.0:
		_open_guard = maxf(0.0, _open_guard - delta)

	_glow_clock += delta
	if _tomorrow_card != null:
		var pulse: float = 0.97 + 0.03 * sin(_glow_clock * 2.8)
		_tomorrow_card.modulate = Color(1.0, pulse, 0.93 + 0.07 * pulse, 1.0)

	if not _tick_active:
		return

	_tick_elapsed += delta
	if _tick_sfx_cd > 0.0:
		_tick_sfx_cd = maxf(0.0, _tick_sfx_cd - delta)

	var any_incremented: bool = false
	var done_all: bool = _tick_elapsed >= TICK_DURATION
	for row: Dictionary in _tally_rows:
		var dly: float = float(row.get("delay", 0.0))
		var span: float = maxf(0.20, TICK_DURATION - dly)
		var local_t: float = clampf((_tick_elapsed - dly) / span, 0.0, 1.0)
		var eased: float = 1.0 - pow(1.0 - local_t, 3.0)
		var kind: String = str(row.get("kind", "int"))
		var start_a: int = 1 if kind == "combo" else 0
		var target_a: int = int(row.get("target_a", start_a))
		var target_b: int = int(row.get("target_b", 0))
		var next_a: int = target_a if done_all else int(round(lerpf(float(start_a), float(target_a), eased)))
		var next_b: int = target_b if done_all else int(round(lerpf(0.0, float(target_b), eased)))
		var prev_a: int = int(row.get("shown_a", start_a))
		var prev_b: int = int(row.get("shown_b", 0))
		if next_a != prev_a or next_b != prev_b or done_all:
			if next_a > prev_a or next_b > prev_b:
				any_incremented = true
			row["shown_a"] = next_a
			row["shown_b"] = next_b
			_render_tally_row(row, next_a, next_b, done_all)

	if any_incremented and _tick_sfx_cd <= 0.0 and not done_all:
		_tick_sfx_cd = TICK_SFX_COOLDOWN
		AudioSystem.play_ui_click()

	if done_all:
		_tick_active = false
		if not _celebrated:
			_celebrated = true
			AudioSystem.play_celebrate_chord()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER or ke.keycode == KEY_SPACE or ke.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				if _open_guard <= 0.0:
					AudioSystem.play_ui_click()
					close_summary()
