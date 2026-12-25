class_name MuseumDonateModal
extends Control

## «Каталог Зала Чудес» — Royal Storybook Museum Collection & Donation Modal.
## Connects to EventBus.museum_donate_requested -> open_modal() and EventBus.museum_updated -> _refresh().
## Displays 4 Exhibition Wing tabs, passive Wing Perk progress banners, one-click
## «Подарить всё новое!» golden action with celebration banner, and a crisp 5-card showcase grid.

const PANEL_SIZE: Vector2 = Vector2(920.0, 600.0)
const WING_ORDER: Array[String] = ["terrarium", "aquarium", "relics", "trophies"]
const WING_TAB_LABELS: Dictionary = {
	"terrarium": "Террариум",
	"aquarium": "Аквариум",
	"relics": "Самоцветы",
	"trophies": "Награды",
}
const WING_HINT_TEXTS: Dictionary = {
	"terrarium": "Лови мотыльков и светлячков на опушках!",
	"aquarium": "Ищи на Хрустальном берегу и у пруда!",
	"relics": "Добывай в Бесконечных Корневых Норах!",
	"trophies": "Зарабатывай на праздниках, в школе и пекарне!",
}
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

const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")

var _panel: PanelContainer
var _total_progress_lbl: Label
var _donate_all_btn: Button
var _celebration_banner: PanelContainer
var _celebration_lbl: Label
var _tab_buttons: Dictionary = {}  # wing_id -> Button

var _wing_title_lbl: Label
var _wing_subtitle_lbl: Label
var _perk_banner: PanelContainer
var _perk_title_lbl: Label
var _perk_desc_lbl: Label
var _perk_status_badge: PanelContainer
var _perk_status_lbl: Label
var _perk_pips_lbl: Label

var _cards_scroll: ScrollContainer
var _cards_grid: GridContainer

var _active_wing_id: String = "terrarium"
var _moth_tex_cache: Dictionary = {}  # entry_id -> Texture2D


static func _load_texture_safe(path: String) -> Texture2D:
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


func _make_pixel_moth_texture(entry_id: String, color_hex: String) -> Texture2D:
	if _moth_tex_cache.has(entry_id):
		return _moth_tex_cache[entry_id] as Texture2D
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var base: Color = Color(color_hex)
	var hi: Color = base.lightened(0.42)
	var dk: Color = base.darkened(0.32)
	var ol := Color("#2B1A20")
	var body_c := Color("#FFF6D2")

	# Symmetric 16-bit pixel-art glowing moth / firefly silhouette
	var wing_pixels: Array[Vector2i] = [
		Vector2i(4, 7), Vector2i(5, 6), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 7), Vector2i(9, 8), Vector2i(10, 9),
		Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 8), Vector2i(9, 9),
		Vector2i(3, 9), Vector2i(4, 9), Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8), Vector2i(8, 9), Vector2i(9, 10),
		Vector2i(4, 10), Vector2i(5, 9), Vector2i(6, 9), Vector2i(7, 9), Vector2i(8, 10), Vector2i(9, 11), Vector2i(10, 11),
		Vector2i(5, 10), Vector2i(6, 10), Vector2i(7, 10), Vector2i(8, 11),
		Vector2i(6, 12), Vector2i(7, 12), Vector2i(8, 12), Vector2i(9, 12), Vector2i(10, 12),
		Vector2i(5, 13), Vector2i(6, 13), Vector2i(7, 13), Vector2i(8, 13), Vector2i(9, 13),
		Vector2i(6, 14), Vector2i(7, 14), Vector2i(8, 14), Vector2i(9, 14),
		Vector2i(7, 15), Vector2i(8, 15),
	]
	# Outline pass
	for pt: Vector2i in wing_pixels:
		for mir_x: int in [pt.x, 23 - pt.x]:
			for ox in range(-1, 2):
				for oy in range(-1, 2):
					var nx: int = clampi(mir_x + ox, 0, 23)
					var ny: int = clampi(pt.y + oy, 0, 23)
					if img.get_pixel(nx, ny).a < 0.1:
						img.set_pixel(nx, ny, ol)
	# Wing fill + shimmer highlight
	for pt: Vector2i in wing_pixels:
		var col: Color = base
		if pt.y <= 7 or pt.x <= 5:
			col = hi
		elif pt.y >= 13:
			col = dk
		img.set_pixel(pt.x, pt.y, col)
		img.set_pixel(23 - pt.x, pt.y, col)
	# Iridescent eye-spots on upper wings
	for spot: Vector2i in [Vector2i(6, 8), Vector2i(7, 8), Vector2i(6, 9)]:
		img.set_pixel(spot.x, spot.y, Color("#FFFDF4"))
		img.set_pixel(23 - spot.x, spot.y, Color("#FFFDF4"))
	# Thorax, glowing firefly tail & delicate antennae
	for by in range(7, 17):
		img.set_pixel(11, by, body_c if by >= 13 else ol)
		img.set_pixel(12, by, body_c if by >= 13 else ol)
	for by in range(8, 13):
		img.set_pixel(11, by, Color("#5A3E36"))
		img.set_pixel(12, by, Color("#7A584A"))
	# Antennae
	img.set_pixel(10, 6, ol)
	img.set_pixel(9, 5, ol)
	img.set_pixel(8, 4, hi)
	img.set_pixel(13, 6, ol)
	img.set_pixel(14, 5, ol)
	img.set_pixel(15, 4, hi)

	var tex: Texture2D = ImageTexture.create_from_image(img)
	_moth_tex_cache[entry_id] = tex
	return tex


func _resolve_entry_icon(entry: Dictionary) -> Texture2D:
	var eid: String = str(entry.get("id", ""))
	var src: String = str(entry.get("source", "item"))
	if src == "moth":
		return _make_pixel_moth_texture(eid, str(entry.get("color", "#ffe87a")))
	var item_def: Dictionary = DataRegistry.get_item(eid)
	var item_icon: String = str(item_def.get("icon", ""))
	if not item_icon.is_empty():
		var t_item: Texture2D = _load_texture_safe(item_icon)
		if t_item != null:
			return t_item
	var fb_path: String = str(EXHIBIT_ICON_FALLBACKS.get(eid, ""))
	if not fb_path.is_empty():
		var t_fb: Texture2D = _load_texture_safe(fb_path)
		if t_fb != null:
			return t_fb
	var cat_path: String = str(entry.get("icon", ""))
	var t_cat: Texture2D = _load_texture_safe(cat_path)
	if t_cat != null:
		return t_cat
	return TEX_STAR_TROPHY


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	EventBus.museum_donate_requested.connect(open_modal)
	EventBus.museum_updated.connect(_refresh)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(close_modal)


func _exit_tree() -> void:
	if EventBus.museum_donate_requested.is_connected(open_modal):
		EventBus.museum_donate_requested.disconnect(open_modal)
	if EventBus.museum_updated.is_connected(_refresh):
		EventBus.museum_updated.disconnect(_refresh)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(close_modal):
		EventBus.game_loaded.disconnect(close_modal)


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
		if _celebration_banner != null:
			_celebration_banner.visible = false
		# Smart initial tab: jump straight to the first wing that has a donatable item!
		var donatable: Array[Dictionary] = FluffSystem.get_museum_donatable_entries()
		if not donatable.is_empty():
			var first_wing: String = str(donatable[0].get("wing_id", "terrarium"))
			if WING_ORDER.has(first_wing):
				_active_wing_id = first_wing

	_sync_panel_size()
	_refresh()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		close_modal()
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			close_modal()
			return
	if _cards_scroll != null and PopuhovoTheme.handle_scroll_input(_cards_scroll, event):
		get_viewport().set_input_as_handled()


func _sync_panel_size() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var target_w: float = minf(PANEL_SIZE.x, maxf(760.0, vp.x - 44.0))
	var target_h: float = minf(PANEL_SIZE.y, maxf(500.0, vp.y - 40.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)
	if _cards_grid != null:
		_cards_grid.columns = 5 if target_w >= 840.0 else 3


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _make_golden_button_style(bg_col: Color, border_col: Color, pad_x: int = 16, pad_y: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_golden_cta_button(btn: Button, font_size: int = 15, min_sz: Vector2 = Vector2(140.0, 42.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.65))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", _make_golden_button_style(Color("#F6C94A"), Color("#8C5514"), 14, 7))
	btn.add_theme_stylebox_override("hover", _make_golden_button_style(Color("#FFE06A"), Color("#A66818"), 14, 7))
	btn.add_theme_stylebox_override("pressed", _make_golden_button_style(Color("#DDA832"), Color("#784610"), 14, 8))
	btn.add_theme_stylebox_override("disabled", _make_golden_button_style(Color("#C9B996"), Color("#8A7B5E"), 14, 7))


func _build_ui() -> void:
	# Warm royal dusk scrim — click outside panel closes modal cleanly
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.08, 0.04, 0.04, 0.68)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				close_modal()
	)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	# Main Centered Storybook Modal (~920x600)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(root_vbox)

	# ── 1. Header Bar ──
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	var title_ico := TextureRect.new()
	title_ico.texture = TEX_STAR_TROPHY
	title_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_ico.custom_minimum_size = Vector2(30.0, 30.0)
	title_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(title_ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Зал Чудес Попухово · Коллекция",
		21,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	# Total progress darkwood counter pill
	var prog_box := PanelContainer.new()
	prog_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prog_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header.add_child(prog_box)

	_total_progress_lbl = PopuhovoTheme.make_label(
		"0 / 20 экспонатов",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	prog_box.add_child(_total_progress_lbl)

	# Prominent Golden «Подарить всё новое! (+N)» button
	_donate_all_btn = Button.new()
	_donate_all_btn.text = "★ Подарить всё новое! (+0)"
	_style_golden_cta_button(_donate_all_btn, 14, Vector2(214.0, 40.0))
	_donate_all_btn.visible = false
	_donate_all_btn.pressed.connect(_on_donate_all_pressed)
	header.add_child(_donate_all_btn)

	# Close [Esc] button
	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(118.0, 40.0), 16, false)
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# ── 2. Celebration Banner (revealed after donating!) ──
	_celebration_banner = PanelContainer.new()
	_celebration_banner.visible = false
	var cel_sb := StyleBoxFlat.new()
	cel_sb.bg_color = Color("#245938")
	cel_sb.border_color = Color("#F8CF54")
	cel_sb.set_border_width_all(2)
	cel_sb.set_corner_radius_all(8)
	cel_sb.content_margin_left = 14
	cel_sb.content_margin_right = 14
	cel_sb.content_margin_top = 7
	cel_sb.content_margin_bottom = 7
	_celebration_banner.add_theme_stylebox_override("panel", cel_sb)
	root_vbox.add_child(_celebration_banner)

	var cel_row := HBoxContainer.new()
	cel_row.add_theme_constant_override("separation", 8)
	_celebration_banner.add_child(cel_row)

	var cel_ico := TextureRect.new()
	cel_ico.texture = TEX_RAINBOW_BTN
	cel_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cel_ico.custom_minimum_size = Vector2(22.0, 22.0)
	cel_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cel_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cel_row.add_child(cel_ico)

	_celebration_lbl = PopuhovoTheme.make_label("", 15, Color("#FFF9DF"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_celebration_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_celebration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cel_row.add_child(_celebration_lbl)

	# ── 3. 4 Wing Tabs Row ──
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tabs_row)

	_tab_buttons.clear()
	for wid: String in WING_ORDER:
		var tbtn := Button.new()
		tbtn.text = "%s (0/5)" % str(WING_TAB_LABELS.get(wid, wid))
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(150.0, 40.0)
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tbtn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		tbtn.add_theme_font_size_override("font_size", 15)
		var captured_wid: String = wid
		tbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_active_wing_id = captured_wid
			_refresh()
		)
		tabs_row.add_child(tbtn)
		_tab_buttons[wid] = tbtn

	# ── 4. Wing Perk Banner ──
	_perk_banner = PanelContainer.new()
	_perk_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_perk_banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 10))
	root_vbox.add_child(_perk_banner)

	var perk_hbox := HBoxContainer.new()
	perk_hbox.add_theme_constant_override("separation", 14)
	_perk_banner.add_child(perk_hbox)

	var wing_info_col := VBoxContainer.new()
	wing_info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wing_info_col.add_theme_constant_override("separation", 2)
	perk_hbox.add_child(wing_info_col)

	var title_line := HBoxContainer.new()
	title_line.add_theme_constant_override("separation", 10)
	wing_info_col.add_child(title_line)

	_wing_title_lbl = PopuhovoTheme.make_label("Светлячковый террариум", 17, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, true, false)
	title_line.add_child(_wing_title_lbl)

	_perk_pips_lbl = PopuhovoTheme.make_label("★ ★ ★ · ·", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	title_line.add_child(_perk_pips_lbl)

	_wing_subtitle_lbl = PopuhovoTheme.make_label("", 13, Color("#DFCBA8"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_wing_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wing_info_col.add_child(_wing_subtitle_lbl)

	var perk_line := HBoxContainer.new()
	perk_line.add_theme_constant_override("separation", 6)
	wing_info_col.add_child(perk_line)

	_perk_title_lbl = PopuhovoTheme.make_label("✦ Бонус зала:", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	perk_line.add_child(_perk_title_lbl)

	_perk_desc_lbl = PopuhovoTheme.make_label("", 13, Color("#FFF4D8"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_perk_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_perk_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	perk_line.add_child(_perk_desc_lbl)

	# Right-side glowing Perk Active / Progress Badge
	_perk_status_badge = PanelContainer.new()
	_perk_status_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	perk_hbox.add_child(_perk_status_badge)

	_perk_status_lbl = PopuhovoTheme.make_label(
		"Сдай ещё 3 экспоната для бонуса!",
		13,
		Color("#FFF8DF"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_perk_status_lbl.custom_minimum_size = Vector2(216.0, 0.0)
	_perk_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_status_badge.add_child(_perk_status_lbl)

	# ── 5. 5-Card Exhibit Showcase Grid ──
	_cards_scroll = ScrollContainer.new()
	_cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_cards_scroll, 8)
	root_vbox.add_child(_cards_scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_theme_constant_override("margin_right", 6)
	grid_margin.add_theme_constant_override("margin_top", 2)
	grid_margin.add_theme_constant_override("margin_bottom", 4)
	_cards_scroll.add_child(grid_margin)

	_cards_grid = GridContainer.new()
	_cards_grid.columns = 5
	_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_grid.add_theme_constant_override("h_separation", 8)
	_cards_grid.add_theme_constant_override("v_separation", 8)
	_cards_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_child(_cards_grid)


# ==============================================================================
# REFRESH & DONATION ACTIONS
# ==============================================================================

func _build_donatable_lookup() -> Dictionary:
	var lookup: Dictionary = {}
	var donatable: Array[Dictionary] = FluffSystem.get_museum_donatable_entries()
	for d_item: Dictionary in donatable:
		var wid: String = str(d_item.get("wing_id", ""))
		var eid: String = str(d_item.get("id", ""))
		lookup["%s:%s" % [wid, eid]] = true
		lookup["wing_count:%s" % wid] = int(lookup.get("wing_count:%s" % wid, 0)) + 1
	lookup["__total__"] = donatable.size()
	return lookup


func _refresh() -> void:
	if _panel == null:
		return

	var cat: Dictionary = FluffSystem.get_museum_catalog()
	var tot: Dictionary = FluffSystem.get_museum_total_counts()
	var d_tot: int = int(tot.get("donated", 0))
	var t_tot: int = int(tot.get("total", 20))
	var don_lookup: Dictionary = _build_donatable_lookup()
	var don_total: int = int(don_lookup.get("__total__", 0))

	# 1. Update header total progress & Donate All button
	if _total_progress_lbl != null:
		if d_tot >= t_tot and t_tot > 0:
			_total_progress_lbl.text = "★ %d / %d экспонатов!" % [d_tot, t_tot]
			_total_progress_lbl.add_theme_color_override("font_color", Color("#98F5A8"))
		else:
			_total_progress_lbl.text = "%d / %d экспонатов" % [d_tot, t_tot]
			_total_progress_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

	if _donate_all_btn != null:
		_donate_all_btn.visible = don_total > 0
		if don_total > 0:
			_donate_all_btn.text = "★ Подарить всё новое! (+%d)" % don_total

	# 2. Update 4 Wing Tabs styling & counts
	for wid: String in WING_ORDER:
		var btn_v: Variant = _tab_buttons.get(wid, null)
		if not (btn_v is Button):
			continue
		var btn: Button = btn_v as Button
		var prog: Dictionary = FluffSystem.get_museum_wing_progress(wid)
		var wd: int = int(prog.get("donated", 0))
		var wt: int = int(prog.get("total", 5))
		var w_ready: int = int(don_lookup.get("wing_count:%s" % wid, 0))
		var base_name: String = str(WING_TAB_LABELS.get(wid, wid))
		var mark: String = " ★" if w_ready > 0 else (" ✓" if wd >= wt and wt > 0 else "")
		btn.text = "%s (%d/%d)%s" % [base_name, wd, wt, mark]

		var is_active: bool = (wid == _active_wing_id)
		if is_active:
			btn.add_theme_color_override("font_color", Color("#FFF8E0"))
			btn.add_theme_color_override("font_hover_color", Color("#FFFDF0"))
			btn.add_theme_stylebox_override("normal", _make_golden_button_style(Color("#6A2838"), Color("#F4C84E"), 10, 7))
			btn.add_theme_stylebox_override("hover", _make_golden_button_style(Color("#7D3144"), Color("#FFE074"), 10, 7))
			btn.add_theme_stylebox_override("pressed", _make_golden_button_style(Color("#561E2C"), Color("#E6B84C"), 10, 7))
		else:
			var border_c: Color = Color("#D8A638") if w_ready > 0 else Color("#A8875B")
			btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color("#261004"))
			btn.add_theme_stylebox_override("normal", _make_golden_button_style(Color("#F0DFBD"), border_c, 10, 7))
			btn.add_theme_stylebox_override("hover", _make_golden_button_style(Color("#FAF0D6"), Color("#C99634"), 10, 7))
			btn.add_theme_stylebox_override("pressed", _make_golden_button_style(Color("#E2CE9E"), border_c, 10, 7))

	# 3. Update active Wing Perk Banner
	var wdef: Dictionary = cat.get(_active_wing_id, {}) as Dictionary
	var wprog: Dictionary = FluffSystem.get_museum_wing_progress(_active_wing_id)
	var cur_d: int = int(wprog.get("donated", 0))
	var cur_t: int = int(wprog.get("total", 5))
	var perk_unlocked: bool = bool(wprog.get("perk_unlocked", false))
	var perk_title: String = str(wprog.get("perk_title", ""))
	var perk_desc: String = str(wprog.get("perk_desc", ""))

	if _wing_title_lbl != null:
		_wing_title_lbl.text = str(wdef.get("title", _active_wing_id))
	if _wing_subtitle_lbl != null:
		_wing_subtitle_lbl.text = str(wdef.get("subtitle", ""))
	if _perk_title_lbl != null:
		_perk_title_lbl.text = "✦ %s:" % perk_title
	if _perk_desc_lbl != null:
		_perk_desc_lbl.text = perk_desc
	if _perk_pips_lbl != null:
		var pips: String = ""
		for pi in range(cur_t):
			if pi > 0:
				pips += " "
			pips += "★" if pi < cur_d else "·"
		_perk_pips_lbl.text = pips

	if _perk_status_badge != null and _perk_status_lbl != null:
		if perk_unlocked:
			_perk_status_lbl.text = "★ БОНУС АКТИВЕН!"
			_perk_status_lbl.add_theme_color_override("font_color", Color("#2E1604"))
			_perk_status_badge.add_theme_stylebox_override(
				"panel",
				_make_golden_button_style(Color("#F9D252"), Color("#FFF4B8"), 12, 8)
			)
		else:
			var remain: int = maxi(1, 3 - cur_d)
			var noun: String = "экспонат" if remain == 1 else "экспоната"
			_perk_status_lbl.text = "Сдай ещё %d %s для бонуса!" % [remain, noun]
			_perk_status_lbl.add_theme_color_override("font_color", Color("#F6E6C6"))
			_perk_status_badge.add_theme_stylebox_override(
				"panel",
				_make_golden_button_style(Color("#4E2C1B"), Color("#A67D46"), 12, 8)
			)

	# 4. Rebuild 5-Card Exhibit Grid
	_rebuild_exhibit_cards(wdef, don_lookup)


func _rebuild_exhibit_cards(wdef: Dictionary, don_lookup: Dictionary) -> void:
	if _cards_grid == null:
		return
	for ch in _cards_grid.get_children():
		ch.queue_free()

	var raw_entries: Array = wdef.get("entries", []) as Array
	var wing_hint: String = str(WING_HINT_TEXTS.get(_active_wing_id, "Ищи сокровища в мире Попухово!"))

	for e_v in raw_entries:
		if typeof(e_v) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = e_v as Dictionary
		var eid: String = str(entry.get("id", ""))
		var etitle: String = str(entry.get("title", eid))
		var ecolor: Color = Color(str(entry.get("color", "#f4d068")))
		var is_donated: bool = FluffSystem.is_museum_entry_donated(_active_wing_id, eid)
		var is_donatable: bool = bool(don_lookup.get("%s:%s" % [_active_wing_id, eid], false))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(148.0, 268.0)
		card.mouse_filter = Control.MOUSE_FILTER_PASS

		var csb := StyleBoxFlat.new()
		if is_donated:
			csb.bg_color = Color("#FCF4DC")
			csb.border_color = Color("#D8A638")
		elif is_donatable:
			csb.bg_color = Color("#FFF7DC")
			csb.border_color = Color("#E89E28")
		else:
			csb.bg_color = Color("#EADAC0")
			csb.border_color = Color("#B59872")
		csb.set_border_width_all(2)
		csb.set_corner_radius_all(10)
		csb.content_margin_left = 8
		csb.content_margin_right = 8
		csb.content_margin_top = 10
		csb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", csb)
		_cards_grid.add_child(card)

		var cvbox := VBoxContainer.new()
		cvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cvbox.add_theme_constant_override("separation", 8)
		cvbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(cvbox)

		# Top state ribbon pill
		var top_tag_txt: String = "✓ В ЗАЛЕ" if is_donated else ("★ ГОТОВ К СДАЧЕ" if is_donatable else "· НЕ НАЙДЕНО")
		var top_tag_col: Color = Color("#246E3E") if is_donated else (Color("#9E540C") if is_donatable else PopuhovoTheme.INK_MUTED)
		var top_lbl := PopuhovoTheme.make_label(top_tag_txt, 11, top_tag_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvbox.add_child(top_lbl)

		# Framed Pixel-Art Exhibit Icon Medallion
		var ico_center := CenterContainer.new()
		ico_center.mouse_filter = Control.MOUSE_FILTER_PASS
		cvbox.add_child(ico_center)

		var ico_frame := PanelContainer.new()
		ico_frame.custom_minimum_size = Vector2(72.0, 72.0)
		ico_frame.mouse_filter = Control.MOUSE_FILTER_PASS
		var isb := StyleBoxFlat.new()
		if is_donated:
			isb.bg_color = Color(ecolor.r * 0.24 + 0.16, ecolor.g * 0.24 + 0.14, ecolor.b * 0.24 + 0.12, 1.0)
			isb.border_color = Color("#E8BA46")
		elif is_donatable:
			isb.bg_color = Color("#543118")
			isb.border_color = Color("#F5C444")
		else:
			isb.bg_color = Color("#C8B392")
			isb.border_color = Color("#9B8260")
		isb.set_border_width_all(2)
		isb.set_corner_radius_all(12)
		isb.content_margin_left = 8
		isb.content_margin_right = 8
		isb.content_margin_top = 8
		isb.content_margin_bottom = 8
		ico_frame.add_theme_stylebox_override("panel", isb)
		ico_center.add_child(ico_frame)

		var ico_rect := TextureRect.new()
		ico_rect.texture = _resolve_entry_icon(entry)
		ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_rect.custom_minimum_size = Vector2(48.0, 48.0)
		ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not is_donated and not is_donatable:
			ico_rect.modulate = Color(0.24, 0.18, 0.14, 0.50)
		ico_frame.add_child(ico_rect)

		# Exhibit Title
		var name_lbl := PopuhovoTheme.make_label(
			etitle,
			14,
			PopuhovoTheme.INK_DARK if (is_donated or is_donatable) else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.custom_minimum_size = Vector2(0.0, 40.0)
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvbox.add_child(name_lbl)

		# Flexible spacer to pin bottom action block cleanly
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_PASS
		cvbox.add_child(spacer)

		# Bottom Status / Donate Action Block
		if is_donated:
			var done_panel := PanelContainer.new()
			done_panel.add_theme_stylebox_override(
				"panel",
				_make_golden_button_style(Color("#2B7D48"), Color("#E6BE52"), 8, 8)
			)
			var done_lbl := PopuhovoTheme.make_label(
				"✓ В зале!",
				14,
				Color("#FFFDF2"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			done_panel.add_child(done_lbl)
			cvbox.add_child(done_panel)
		elif is_donatable:
			var donate_btn := Button.new()
			donate_btn.text = "Подарить!\n(+5 пуговок)"
			_style_golden_cta_button(donate_btn, 13, Vector2(0.0, 48.0))
			donate_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var cap_wing: String = _active_wing_id
			var cap_eid: String = eid
			var cap_title: String = etitle
			donate_btn.pressed.connect(func() -> void:
				_on_donate_single_pressed(cap_wing, cap_eid, cap_title)
			)
			cvbox.add_child(donate_btn)
		else:
			var locked_panel := PanelContainer.new()
			locked_panel.add_theme_stylebox_override(
				"panel",
				_make_golden_button_style(Color("#DDD0B4"), Color("#B49E7C"), 6, 6)
			)
			var locked_lbl := PopuhovoTheme.make_label(
				"Ещё не найдено — ищи в мире!",
				11,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				false
			)
			locked_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			locked_lbl.tooltip_text = wing_hint
			locked_panel.add_child(locked_lbl)
			cvbox.add_child(locked_panel)

	PopuhovoTheme.set_scroll_children_pass(_cards_grid)


func _on_donate_single_pressed(wing_id: String, entry_id: String, entry_title: String) -> void:
	var res: Dictionary = FluffSystem.donate_museum_entry(wing_id, entry_id)
	if not bool(res.get("ok", false)):
		return
	AudioSystem.play_celebrate_chord()
	var msg: String = "★ Экспонат «%s» передан в Зал Чудес! +5 пуговок и +4 к Королевской славе!" % entry_title
	if bool(res.get("unlocked_perk", false)):
		msg += " ✦ Открыт бонус зала: «%s»!" % str(res.get("perk_title", ""))
	_show_celebration(msg)
	EventBus.toast_message.emit(msg)
	_refresh()


func _on_donate_all_pressed() -> void:
	var results: Array[Dictionary] = FluffSystem.donate_all_museum_entries()
	if results.is_empty():
		return
	AudioSystem.play_celebrate_chord()
	var cnt: int = results.size()
	var total_btns: int = cnt * 5
	var unlocked_perks: Array[String] = []
	for r: Dictionary in results:
		if bool(r.get("unlocked_perk", false)):
			var pt: String = str(r.get("perk_title", ""))
			if not pt.is_empty() and not unlocked_perks.has(pt):
				unlocked_perks.append(pt)
	var noun: String = "экспонат" if cnt == 1 else ("экспоната" if (cnt >= 2 and cnt <= 4) else "экспонатов")
	var msg: String = "★ Подарено %d %s! Награда: +%d радужных пуговок!" % [cnt, noun, total_btns]
	if not unlocked_perks.is_empty():
		msg += " ✦ Открыт бонус зала: %s!" % ", ".join(unlocked_perks)
	_show_celebration(msg)
	EventBus.toast_message.emit(msg)
	_refresh()


func _show_celebration(text: String) -> void:
	if _celebration_banner == null or _celebration_lbl == null:
		return
	_celebration_lbl.text = text
	_celebration_banner.visible = true
