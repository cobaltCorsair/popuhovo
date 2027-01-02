class_name DaySummaryOverlay
extends Control

## «Итоги дня в Попухово» — Illustrated 16-bit Royal Chronicle End-of-Day Ledger
## with symmetrical velvet banner, balanced 2x3 framed stat cards with ticking tallies,
## featured royal «Завтра в Попухово...» preview, morning passive income callout,
## gilded portrait quote, and «Новый рассвет!» CTA seal.

const CARD_SIZE := Vector2(896.0, 624.0)
const TICK_DURATION: float = 0.85
const TICK_SFX_COOLDOWN: float = 0.068
const OPEN_INPUT_GUARD: float = 0.24

const ICON_MORNING := "res://assets/original/ui/icon_morning.png"
const ICON_SLEEP := "res://assets/original/ui/icon_action_sleep.png"
const ICON_STRAWBERRY := "res://assets/original/icons/berry_strawberry.png"
const ICON_BERRY_PIE := "res://assets/original/icons/dish_berry_pie.png"
const ICON_BELYASH := "res://assets/original/icons/item_belyash_hot.png"
const ICON_PUFF := "res://assets/original/ui/icon_action_puff.png"
const ICON_STAR_DUST := "res://assets/original/icons/treasure_star_dust.png"
const ICON_RAINBOW_BTN := "res://assets/original/icons/icon_rainbow_button.png"
const ICON_FLUFF := "res://assets/original/ui/icon_hud_fluff.png"
const ICON_HEART := "res://assets/original/icons/heart_candied_berry.png"

const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BADGE_IN_HALL := "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED := "res://assets/original/ui/museum_badge_locked.png"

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
var _passive_callout_panel: PanelContainer
var _passive_callout_lbl: Label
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

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.day_summary_requested.is_connected(open_summary):
		EventBus.day_summary_requested.disconnect(open_summary)
	if EventBus.return_to_title_requested.is_connected(_on_return_to_title):
		EventBus.return_to_title_requested.disconnect(_on_return_to_title)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


func _sync_layout() -> void:
	if _card == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(CARD_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(CARD_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_card.custom_minimum_size = Vector2(target_w, target_h)
	_card.size = Vector2(target_w, target_h)
	_card.pivot_offset = Vector2(target_w, target_h) * 0.5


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
	var tex: Texture2D = _load_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(int(pad_x), int(pad_y))


func _make_banner_style(pad_x: float = 20.0, pad_y: float = 10.0) -> StyleBox:
	var tex: Texture2D = _load_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 16.0, 16.0, 16.0, 16.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(int(pad_x), int(pad_y))


func _make_badge_style(active: bool) -> StyleBox:
	var tex: Texture2D = _load_tex(PATH_BADGE_IN_HALL if active else PATH_BADGE_LOCKED)
	if tex != null:
		return _make_9slice(tex, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 6.0, 6.0)
	return PopuhovoTheme.make_wood_box(12, 6)


func _make_uniform_inset(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 8) -> StyleBoxFlat:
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


func _style_gilded_cta(btn: Button, label_text: String, icon_path: String, font_size: int = 17, min_sz: Vector2 = Vector2(316.0, 44.0)) -> void:
	btn.text = ""
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_norm: Texture2D = _load_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _load_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 16.0, 16.0, 8.0, 8.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 16.0, 16.0, 9.0, 7.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 10.0, 10.0, 16.0, 16.0, 8.0, 8.0))

	var content_hb := HBoxContainer.new()
	content_hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	content_hb.add_theme_constant_override("separation", 8)
	content_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(content_hb)

	var ico: Texture2D = _load_tex(icon_path)
	if ico != null:
		var ico_rect := TextureRect.new()
		ico_rect.texture = ico
		ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_rect.custom_minimum_size = Vector2(22.0, 22.0)
		ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content_hb.add_child(ico_rect)

	var lbl: Label = PopuhovoTheme.make_label(
		label_text,
		font_size,
		Color("#2D1404"),
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.78))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_hb.add_child(lbl)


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
	_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_card.custom_minimum_size = CARD_SIZE
	_card.pivot_offset = CARD_SIZE * 0.5
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 24))
	center.add_child(_card)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 10)
	root_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_child(root_vb)

	# --- 1. Symmetrical Royal Chronicle Header Banner ---
	var header_panel := PanelContainer.new()
	header_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_panel.add_theme_stylebox_override("panel", _make_banner_style(20.0, 10.0))
	header_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vb.add_child(header_panel)

	var header_hb := HBoxContainer.new()
	header_hb.add_theme_constant_override("separation", 12)
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_panel.add_child(header_hb)

	_header_icon = _make_icon_rect(ICON_SLEEP, 30)
	header_hb.add_child(_header_icon)

	var title_vb := VBoxContainer.new()
	title_vb.add_theme_constant_override("separation", 1)
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_hb.add_child(title_vb)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Итоги дня в Попухово»",
		21,
		Color("#FFE47A"),
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	title_lbl.add_theme_color_override("font_outline_color", Color(0.11, 0.04, 0.01, 0.95))
	title_lbl.add_theme_constant_override("outline_size", 2)
	title_vb.add_child(title_lbl)

	_date_label = PopuhovoTheme.make_label(
		"✦ Лето, день 1 · Год 1 ✦",
		13,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	title_vb.add_child(_date_label)

	var sun_icon: TextureRect = _make_icon_rect(ICON_MORNING, 30)
	header_hb.add_child(sun_icon)

	# --- 2. Balanced Two-Column Chronicle Body ---
	var body_hb := HBoxContainer.new()
	body_hb.add_theme_constant_override("separation", 14)
	body_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vb.add_child(body_hb)

	# Left Column: Balanced 2x3 Grid of Illustrated 16-bit Stat Cards
	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 7)
	left_col.custom_minimum_size = Vector2(436.0, 0.0)
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_child(left_col)

	var left_hdr: Label = PopuhovoTheme.make_label(
		"✦ Летопись подвигов и сборов дня",
		14,
		Color("#4A2508"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	left_col.add_child(left_hdr)

	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stats_grid.add_theme_constant_override("h_separation", 10)
	stats_grid.add_theme_constant_override("v_separation", 10)
	left_col.add_child(stats_grid)

	var tally_defs: Array[Dictionary] = [
		{"id": "berries", "label": "Собрано ягод и находок", "icon": ICON_STRAWBERRY, "kind": "int"},
		{"id": "buttons", "label": "Получено радужных пуговок", "icon": ICON_RAINBOW_BTN, "kind": "plus"},
		{"id": "kind_deeds", "label": "Добрые дела и дружба", "icon": ICON_HEART, "kind": "hearts"},
		{"id": "fluff", "label": "Пушёность и отдых", "icon": ICON_FLUFF, "kind": "pct"},
		{"id": "dishes", "label": "Испечено и приготовлено", "icon": ICON_BERRY_PIE, "kind": "int"},
		{"id": "fair", "label": "Гостей на Пух-ярмарке", "icon": ICON_BELYASH, "kind": "fair"},
		{"id": "combo", "label": "Рекорд «Пушистого потока»", "icon": ICON_PUFF, "kind": "combo"},
		{"id": "wonders", "label": "Зал Чудес и приключения", "icon": ICON_STAR_DUST, "kind": "int"},
	]

	_tally_rows.clear()
	for i: int in range(tally_defs.size()):
		var tdef: Dictionary = tally_defs[i]
		var stat_card := PanelContainer.new()
		stat_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		stat_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stat_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		stat_card.custom_minimum_size = Vector2(204.0, 114.0)
		stat_card.add_theme_stylebox_override("panel", _make_card_frame_style("wood", 14.0, 12.0))
		stats_grid.add_child(stat_card)

		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cvb.alignment = BoxContainer.ALIGNMENT_CENTER
		cvb.add_theme_constant_override("separation", 6)
		stat_card.add_child(cvb)

		var ctop := HBoxContainer.new()
		ctop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ctop.add_theme_constant_override("separation", 8)
		cvb.add_child(ctop)

		var ico_box := PanelContainer.new()
		ico_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_box.custom_minimum_size = Vector2(42.0, 42.0)
		ico_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico_box.add_theme_stylebox_override("panel", _make_uniform_inset(Color("#FAF0D6"), Color("#A88250"), 7, 7))
		ctop.add_child(ico_box)

		var rico: TextureRect = _make_icon_rect(str(tdef.get("icon", "")), 26)
		rico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ico_box.add_child(rico)

		var rval: Label = PopuhovoTheme.make_label(
			"0",
			19,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_RIGHT,
			true
		)
		rval.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rval.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ctop.add_child(rval)

		var rname: Label = PopuhovoTheme.make_label(
			str(tdef.get("label", "")),
			12,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		rname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rname.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cvb.add_child(rname)

		_tally_rows.append({
			"id": str(tdef.get("id", "")),
			"kind": str(tdef.get("kind", "int")),
			"panel": stat_card,
			"ico_box": ico_box,
			"value_lbl": rval,
			"target_a": 0,
			"target_b": 0,
			"shown_a": 0,
			"shown_b": 0,
			"delay": float(i) * 0.055,
			"visible": true,
		})

	# Right Column: Royal «Завтра в Попухово...» + Treasury Strip + Gilded Quote Card
	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 8)
	right_col.custom_minimum_size = Vector2(368.0, 0.0)
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hb.add_child(right_col)

	# Featured Royal Tomorrow Chronicle Card
	_tomorrow_card = PanelContainer.new()
	_tomorrow_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tomorrow_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tomorrow_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tomorrow_card.add_theme_stylebox_override("panel", _make_card_frame_style("royal", 14.0, 12.0))
	right_col.add_child(_tomorrow_card)

	var tomorrow_vb := VBoxContainer.new()
	tomorrow_vb.add_theme_constant_override("separation", 7)
	tomorrow_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tomorrow_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tomorrow_card.add_child(tomorrow_vb)

	var tomorrow_hdr := HBoxContainer.new()
	tomorrow_hdr.add_theme_constant_override("separation", 6)
	tomorrow_vb.add_child(tomorrow_hdr)

	tomorrow_hdr.add_child(_make_icon_rect(ICON_MORNING, 22))
	var tomorrow_title: Label = PopuhovoTheme.make_label(
		"Завтра в Попухово...",
		16,
		Color("#4A2406"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	tomorrow_hdr.add_child(tomorrow_title)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 1.0)
	divider.color = Color(0.80, 0.60, 0.24, 0.58)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tomorrow_vb.add_child(divider)

	# Dedicated Morning Passive Income Callout
	_passive_callout_panel = PanelContainer.new()
	_passive_callout_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_passive_callout_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_passive_callout_panel.add_theme_stylebox_override("panel", _make_badge_style(false))
	tomorrow_vb.add_child(_passive_callout_panel)

	var passive_hb := HBoxContainer.new()
	passive_hb.add_theme_constant_override("separation", 7)
	_passive_callout_panel.add_child(passive_hb)

	passive_hb.add_child(_make_icon_rect(ICON_RAINBOW_BTN, 20))

	_passive_callout_lbl = PopuhovoTheme.make_label(
		"",
		11,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_passive_callout_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_passive_callout_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	passive_hb.add_child(_passive_callout_lbl)

	var hooks_scroll := ScrollContainer.new()
	hooks_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hooks_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hooks_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(hooks_scroll, 4)
	tomorrow_vb.add_child(hooks_scroll)

	_hooks_list = VBoxContainer.new()
	_hooks_list.add_theme_constant_override("separation", 6)
	_hooks_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	PopuhovoTheme.add_scroll_child(hooks_scroll, _hooks_list, 4)

	# Symmetrical Royal Velvet Treasury & Fluffiness Strip
	var totals_badge := PanelContainer.new()
	totals_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	totals_badge.add_theme_stylebox_override("panel", _make_banner_style(16.0, 8.0))
	totals_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_child(totals_badge)

	var totals_hb := HBoxContainer.new()
	totals_hb.add_theme_constant_override("separation", 10)
	totals_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_badge.add_child(totals_hb)

	var btn_stat_hb := HBoxContainer.new()
	btn_stat_hb.add_theme_constant_override("separation", 6)
	btn_stat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_stat_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_hb.add_child(btn_stat_hb)
	btn_stat_hb.add_child(_make_icon_rect(ICON_RAINBOW_BTN, 20))
	_buttons_total_lbl = PopuhovoTheme.make_label(
		"0 пуг.",
		14,
		Color("#FFE070"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	btn_stat_hb.add_child(_buttons_total_lbl)

	var sep_dot: Label = PopuhovoTheme.make_label("·", 14, Color(0.90, 0.78, 0.56, 0.75), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	totals_hb.add_child(sep_dot)

	var fluff_stat_hb := HBoxContainer.new()
	fluff_stat_hb.add_theme_constant_override("separation", 6)
	fluff_stat_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fluff_stat_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	totals_hb.add_child(fluff_stat_hb)
	fluff_stat_hb.add_child(_make_icon_rect(ICON_FLUFF, 20))
	_fluff_total_lbl = PopuhovoTheme.make_label(
		"Пушёность 85%",
		14,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	fluff_stat_hb.add_child(_fluff_total_lbl)

	# Warm Story Quote Card with Native 90x70 Framed Portrait
	var quote_card := PanelContainer.new()
	quote_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	quote_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quote_card.add_theme_stylebox_override("panel", _make_card_frame_style("wood", 14.0, 10.0))
	right_col.add_child(quote_card)

	var quote_hb := HBoxContainer.new()
	quote_hb.add_theme_constant_override("separation", 10)
	quote_card.add_child(quote_hb)

	# Native 90x70 gilded portrait medallion (zero clipping!)
	var port_outer := Control.new()
	port_outer.custom_minimum_size = Vector2(90.0, 70.0)
	port_outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quote_hb.add_child(port_outer)

	var port_bg := ColorRect.new()
	port_bg.position = Vector2(5.0, 5.0)
	port_bg.size = Vector2(80.0, 60.0)
	port_bg.color = Color("#F5E7C8")
	port_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_outer.add_child(port_bg)

	var port_clip := Control.new()
	port_clip.position = Vector2(6.0, 6.0)
	port_clip.size = Vector2(78.0, 58.0)
	port_clip.clip_contents = true
	port_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_outer.add_child(port_clip)

	var port_center := CenterContainer.new()
	port_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_clip.add_child(port_center)

	_quote_portrait = _make_icon_rect(PopuhovoTheme.get_portrait_path("gnezdyuh"), 54)
	port_center.add_child(_quote_portrait)

	var port_frame := TextureRect.new()
	port_frame.texture = _load_tex(PATH_PORTRAIT_FRAME_GOLD)
	port_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	port_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port_frame.stretch_mode = TextureRect.STRETCH_SCALE
	port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_outer.add_child(port_frame)

	var quote_vb := VBoxContainer.new()
	quote_vb.add_theme_constant_override("separation", 3)
	quote_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quote_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	quote_hb.add_child(quote_vb)

	_quote_speaker_lbl = PopuhovoTheme.make_label(
		"✦ Гнездюх",
		13,
		Color("#5C2D08"),
		HORIZONTAL_ALIGNMENT_LEFT,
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

	# --- 3. Bottom Gilded «Новый рассвет!» CTA Seal ---
	var cta_row := HBoxContainer.new()
	cta_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cta_row.add_theme_constant_override("separation", 12)
	root_vb.add_child(cta_row)

	_wake_btn = Button.new()
	_style_gilded_cta(_wake_btn, "★ Новый рассвет! ★", ICON_MORNING, 17, Vector2(316.0, 44.0))
	_wake_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		close_summary()
	)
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
	_date_label.text = "✦ %s · Год %d ✦" % [day_label, year_num]
	_header_icon.texture = _load_tex(ICON_SLEEP if TimeSystem.is_night() else ICON_MORNING)

	var raw_stats: Variant = data.get("stats", {})
	var stats: Dictionary = raw_stats as Dictionary if raw_stats is Dictionary else {}
	var berries: int = maxi(0, int(stats.get("berries_gathered", 0)))
	var dishes: int = maxi(0, int(stats.get("dishes_crafted", 0)))
	var fair_served: int = maxi(0, int(stats.get("fair_served", 0)))
	var fair_earned: int = maxi(0, int(stats.get("fair_earned", 0)))
	var buttons_earned: int = maxi(0, int(stats.get("buttons_earned", 0)))
	var hearts_gained: int = maxi(0, int(stats.get("hearts_gained", 0)))
	var fluff_val: int = clampi(FluffSystem.fluffiness, 0, 100)
	var combo_best: int = maxi(1, int(stats.get("combo_best", 1)))
	var wonders: int = maxi(0, int(stats.get("museum_donated", 0))) + maxi(0, int(stats.get("adventures_done", 0)))
	var passive_today: int = maxi(0, int(stats.get("morning_passive_buttons", 0)))

	# Progressive visibility: start with clean 2x2 basics on Day 1, grow smoothly into 2x3
	var show_dishes: bool = FluffSystem.is_feature_unlocked("recipes") or FluffSystem.is_feature_unlocked("culinary") or dishes > 0
	var show_fair: bool = FluffSystem.is_feature_unlocked("fair") or fair_served > 0
	var show_combo: bool = FluffSystem.story_arc >= 3 or combo_best > 1
	var show_wonders: bool = FluffSystem.is_feature_unlocked("museum") or wonders > 0
	var prog_cnt: int = (1 if show_dishes else 0) + (1 if show_fair else 0) + (1 if show_combo else 0) + (1 if show_wonders else 0)
	# Always show Kind Deeds when hearts_gained > 0; otherwise keep 2-column grid balanced (4 or 6 cards)
	var show_kind_deeds: bool = hearts_gained > 0 or (prog_cnt == 0 or prog_cnt == 1 or prog_cnt == 3)
	var show_fluff: bool = (prog_cnt == 0)

	var vis_idx: int = 0
	for row: Dictionary in _tally_rows:
		var rid: String = str(row.get("id", ""))
		var row_vis: bool = true
		row["shown_a"] = 1 if rid == "combo" else 0
		row["shown_b"] = 0
		match rid:
			"berries":
				row["target_a"] = berries
				row["target_b"] = 0
				row_vis = true
			"buttons":
				row["target_a"] = buttons_earned
				row["target_b"] = 0
				row_vis = true
			"kind_deeds":
				row["target_a"] = hearts_gained
				row["target_b"] = 0
				row_vis = show_kind_deeds
			"fluff":
				row["target_a"] = fluff_val
				row["target_b"] = 0
				row_vis = show_fluff
			"dishes":
				row["target_a"] = dishes
				row["target_b"] = 0
				row_vis = show_dishes
			"fair":
				row["target_a"] = fair_served
				row["target_b"] = fair_earned
				row_vis = show_fair
			"combo":
				row["target_a"] = combo_best
				row["target_b"] = 0
				row_vis = show_combo
			"wonders":
				row["target_a"] = wonders
				row["target_b"] = 0
				row_vis = show_wonders
		row["visible"] = row_vis
		var stat_panel: PanelContainer = row.get("panel", null) as PanelContainer
		if stat_panel != null:
			stat_panel.visible = row_vis
		if row_vis:
			row["delay"] = float(vis_idx) * 0.06
			vis_idx += 1
			_render_tally_row(row, int(row["shown_a"]), int(row["shown_b"]), false)

	var card_min_h: float = 84.0 if vis_idx > 6 else 114.0
	for row: Dictionary in _tally_rows:
		var stat_panel: PanelContainer = row.get("panel", null) as PanelContainer
		if stat_panel != null:
			stat_panel.custom_minimum_size = Vector2(204.0, card_min_h)

	# Update dedicated Morning Passive Income Callout
	_update_passive_income_callout(passive_today)

	# Populate progressive «Завтра в Попухово...» hooks (never spoiler locked features!)
	for ch: Node in _hooks_list.get_children():
		ch.queue_free()
	var gazette_open: bool = FluffSystem.is_feature_unlocked("gazette")
	var fair_open: bool = FluffSystem.is_feature_unlocked("fair")
	var wind_open: bool = FluffSystem.is_feature_unlocked("wind_rings")
	var museum_open: bool = FluffSystem.is_feature_unlocked("museum")
	var calendar_open: bool = FluffSystem.is_feature_unlocked("calendar")
	var greenhouse_open: bool = FluffSystem.is_feature_unlocked("greenhouse")
	var upgrades_open: bool = FluffSystem.is_feature_unlocked("upgrades")

	var raw_hooks: Variant = data.get("tomorrow_hooks", [])
	var hooks: Array[String] = []
	if typeof(raw_hooks) == TYPE_ARRAY:
		for hv: Variant in (raw_hooks as Array):
			var hs: String = str(hv).strip_edges()
			if hs.is_empty():
				continue
			if hs.find("Зал Чудес") != -1 and not museum_open:
				continue
			if hs.find("Вестник") != -1 and not gazette_open:
				continue
			if hs.find("Пух-ярмарк") != -1 and not fair_open:
				continue
			if hs.find("кольца ветра") != -1 and not wind_open:
				continue
			if (hs.find("Уже на пороге:") != -1 or hs.find("Через ") != -1) and not calendar_open:
				continue
			if hs.find("Оранжерее") != -1 and not greenhouse_open:
				continue
			if hs.find("Пекарни принесёт") != -1 and not upgrades_open:
				continue
			hooks.append(hs)

	if hooks.is_empty():
		var morning_parts: Array[String] = []
		if gazette_open:
			morning_parts.append("новые поручения Вестника")
		if fair_open:
			morning_parts.append("свежая Пух-ярмарка")
		if wind_open:
			morning_parts.append("кольца ветра над долиной")
		if not morning_parts.is_empty():
			var joined: String = morning_parts[0]
			if morning_parts.size() == 2:
				joined = "%s и %s" % [morning_parts[0], morning_parts[1]]
			elif morning_parts.size() >= 3:
				joined = "%s, %s и %s" % [morning_parts[0], morning_parts[1], morning_parts[2]]
			hooks.append("Утром ждут %s!" % joined)
		elif FluffSystem.story_arc <= 1:
			hooks.append("Утром на полянке поспеют свежие ягодки — загляни к Гнездюху и послушай, не нужна ли кому-то помощь!")
			hooks.append("Новый день в Попухово принесёт новые знакомства и добрые дела!")
		else:
			if not FluffSystem.has_arc_flag("arc2_swamp_talked"):
				hooks.append("Утром на полянке поспеют свежие ягодки и душистая мята — загляни к Гнездюху и Хозяину Болот!")
			else:
				hooks.append("Новый день в Попухово принесёт новые знакомства, добрые дела и прогулки по долине!")
			if FluffSystem.is_feature_unlocked("valley_map"):
				hooks.append("Открой Карту в Мухвнике — на ней ждут неизведанные уголки долины!")
			elif FluffSystem.is_feature_unlocked("recipes"):
				hooks.append("На тёплом очаге можно сварить душистый чай или угощение для соседей.")

	for hook_text: String in hooks:
		var clean_text: String = hook_text
		if clean_text.begins_with("★ "):
			clean_text = clean_text.substr(2).strip_edges()
		elif clean_text.begins_with("★"):
			clean_text = clean_text.substr(1).strip_edges()
		var item_hb := HBoxContainer.new()
		item_hb.add_theme_constant_override("separation", 6)
		item_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bullet: Label = PopuhovoTheme.make_label("★", 13, Color(0.76, 0.48, 0.06, 1.0), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		bullet.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		bullet.custom_minimum_size = Vector2(14.0, 0.0)
		item_hb.add_child(bullet)
		var hlbl: Label = PopuhovoTheme.make_label(clean_text, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
		hlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hlbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		item_hb.add_child(hlbl)
		_hooks_list.add_child(item_hb)

	# Populate current Rainbow Buttons & Fluffiness badge
	var total_buttons: int = int(data.get("rainbow_buttons", FluffSystem.rainbow_buttons))
	_buttons_total_lbl.text = "%d пуг." % total_buttons
	_fluff_total_lbl.text = "Пушёность %d%%" % FluffSystem.fluffiness

	# Pick rotating cozy quote (keep Gnezdyuh early so Dragon Larn isn't spoiled before Chapter VI)
	var avail_quotes: Array[Dictionary] = []
	for qe: Dictionary in NIGHT_QUOTES:
		if str(qe.get("species", "")) == "larn" and FluffSystem.story_arc < 6 and not FluffSystem.seen_cutscenes.has("royal_coronation"):
			continue
		avail_quotes.append(qe)
	if avail_quotes.is_empty():
		avail_quotes.append(NIGHT_QUOTES[0])
	var q_idx: int = posmod(TimeSystem.total_days + year_num, avail_quotes.size())
	var q_entry: Dictionary = avail_quotes[q_idx]
	var q_species: String = str(q_entry.get("species", "gnezdyuh"))
	_quote_portrait.texture = _load_tex(PopuhovoTheme.get_portrait_path(q_species))
	_quote_speaker_lbl.text = "✦ %s" % str(q_entry.get("speaker", "Гнездюх"))
	_quote_text_lbl.text = str(q_entry.get("text", ""))

	visible = true
	_tick_active = true
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")

	# Gentle storybook open animation
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
	_backdrop.modulate.a = 0.0
	_card.modulate.a = 0.0
	_card.scale = Vector2(0.95, 0.95)
	_active_tween = create_tween()
	_active_tween.set_parallel(true)
	_active_tween.tween_property(_backdrop, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(_card, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_active_tween.tween_property(_card, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _update_passive_income_callout(passive_today: int) -> void:
	if _passive_callout_panel == null or _passive_callout_lbl == null:
		return
	var bakery_lv: int = FluffSystem.get_village_upgrade_level("bakery")
	var green_lv: int = FluffSystem.get_village_upgrade_level("greenhouse")
	var perks: Array[String] = []
	if bakery_lv >= 3:
		perks.append("+8 пуг. от Пекарни")
	if green_lv >= 2:
		perks.append("росяной полив Оранжереи")

	var upgrades_open: bool = FluffSystem.is_feature_unlocked("upgrades") or FluffSystem.is_feature_unlocked("fair")
	if not perks.is_empty():
		_passive_callout_panel.visible = true
		_passive_callout_panel.add_theme_stylebox_override("panel", _make_badge_style(true))
		var today_note: String = " · сегодня +%d" % passive_today if passive_today > 0 else ""
		_passive_callout_lbl.text = "✓ Утром: %s%s" % [" · ".join(perks), today_note]
		_passive_callout_lbl.add_theme_color_override("font_color", Color("#FFF9DF"))
	elif passive_today > 0:
		_passive_callout_panel.visible = true
		_passive_callout_panel.add_theme_stylebox_override("panel", _make_badge_style(true))
		_passive_callout_lbl.text = "✓ Утренний доход деревни сегодня: +%d пуг." % passive_today
		_passive_callout_lbl.add_theme_color_override("font_color", Color("#FFF9DF"))
	elif upgrades_open:
		_passive_callout_panel.visible = true
		_passive_callout_panel.add_theme_stylebox_override("panel", _make_badge_style(false))
		_passive_callout_lbl.text = "✦ Утренний доход: улучши Пекарню (Ур. III) для +8 пуг. каждое утро!"
		_passive_callout_lbl.add_theme_color_override("font_color", Color("#4A2F16"))
	else:
		_passive_callout_panel.visible = false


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
	var lbl: Label = row.get("value_lbl", null) as Label
	if lbl == null:
		return
	var kind: String = str(row.get("kind", "int"))
	var active_highlight: bool = false
	match kind:
		"fair":
			if val_b > 0:
				lbl.text = "%d (+%d)" % [val_a, val_b]
			else:
				lbl.text = str(val_a)
			active_highlight = (val_a > 0 or val_b > 0)
		"plus":
			lbl.text = "+%d" % val_a if val_a > 0 else "0"
			active_highlight = val_a > 0
		"hearts":
			lbl.text = "+%d ♥" % val_a if val_a > 0 else "0 ♥"
			active_highlight = val_a > 0
		"pct":
			lbl.text = "%d%%" % val_a
			active_highlight = val_a >= 75
		"combo":
			lbl.text = "×%d" % maxi(1, val_a)
			active_highlight = val_a >= 2
		_:
			lbl.text = str(val_a)
			active_highlight = val_a > 0

	if active_highlight:
		lbl.add_theme_color_override("font_color", Color("#8C4206") if is_final else Color("#5C2D0A"))
	else:
		lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)

	var stat_panel: PanelContainer = row.get("panel", null) as PanelContainer
	var ico_box: PanelContainer = row.get("ico_box", null) as PanelContainer
	if stat_panel != null:
		stat_panel.add_theme_stylebox_override(
			"panel",
			_make_card_frame_style("gold" if (is_final and active_highlight) else "wood", 14.0, 12.0)
		)
	if ico_box != null:
		var use_gold: bool = is_final and active_highlight
		ico_box.add_theme_stylebox_override(
			"panel",
			_make_uniform_inset(
				Color("#FFF3C8") if use_gold else Color("#FAF0D6"),
				Color("#D4962A") if use_gold else Color("#A88250"),
				7,
				7
			)
		)


func _process(delta: float) -> void:
	if not visible:
		return
	if _open_guard > 0.0:
		_open_guard = maxf(0.0, _open_guard - delta)

	_glow_clock += delta
	if _tomorrow_card != null:
		var pulse: float = 0.985 + 0.015 * sin(_glow_clock * 2.6)
		_tomorrow_card.modulate = Color(1.0, pulse, 0.96 + 0.04 * pulse, 1.0)

	if not _tick_active:
		return

	_tick_elapsed += delta
	if _tick_sfx_cd > 0.0:
		_tick_sfx_cd = maxf(0.0, _tick_sfx_cd - delta)

	var any_incremented: bool = false
	var done_all: bool = _tick_elapsed >= TICK_DURATION
	for row: Dictionary in _tally_rows:
		if not bool(row.get("visible", true)):
			continue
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
