class_name MuseumDonateModal
extends Control

## «Каталог Зала Чудес» — Illustrated 16-bit Royal Storybook Museum Encyclopedia & Donation Modal.
## Connects to EventBus.museum_donate_requested -> open_modal() and EventBus.museum_updated -> _refresh().
## Features 4 illustrated Wing tabs with real 16-bit emblems, baroque gold Wing Crest Banner,
## hand-painted 9-slice showcase frames, custom arched wing vignettes, genuine 56x46 / 32x32 16-bit
## specimen artwork, Curator Larn's lore notes & finding hints, and sculpted gilded CTA seals.

const PANEL_SIZE: Vector2 = Vector2(1068.0, 556.0)
const PANEL_SIZE_CELEBRATE: Vector2 = Vector2(1068.0, 602.0)
const WING_ORDER: Array[String] = ["terrarium", "aquarium", "relics", "trophies"]

const WING_TAB_LABELS: Dictionary = {
	"terrarium": "Террариум",
	"aquarium": "Аквариум",
	"relics": "Самоцветы",
	"trophies": "Награды",
}

const WING_TAB_ICONS: Dictionary = {
	"terrarium": "res://assets/original/ui/moth_luna_moth.png",
	"aquarium": "res://assets/original/icons/icon_sea_shell_pearl.png",
	"relics": "res://assets/original/icons/icon_amethyst_gem.png",
	"trophies": "res://assets/original/icons/icon_star_trophy.png",
}

const WING_VIGNETTE_PATHS: Dictionary = {
	"terrarium": "res://assets/original/ui/museum_vignette_terrarium.png",
	"aquarium": "res://assets/original/ui/museum_vignette_aquarium.png",
	"relics": "res://assets/original/ui/museum_vignette_relics.png",
	"trophies": "res://assets/original/ui/museum_vignette_trophies.png",
	"locked": "res://assets/original/ui/museum_vignette_locked.png",
}

const EXHIBIT_ICON_PATHS: Dictionary = {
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

## Curator Larn's curated encyclopedia notes, specimen tags & exact finding guides for all 20 exhibits
const EXHIBIT_META: Dictionary = {
	# ── Wing 1: Terrarium ──
	"moon_moth": {
		"tag": "Ночной вид · Редкий",
		"lore": "Сыплет серебристой пыльцой под луной и дремлет на ивовых ветках.",
		"hint": "Лови сачком на опушках Попухово вечером или при лунном свете.",
	},
	"amber_firefly": {
		"tag": "Огонёк заката",
		"lore": "Согревает купол мягким медовым светом в сумерках.",
		"hint": "Порхает у пруда и ягодных кустов ближе к вечеру.",
	},
	"berry_moth": {
		"tag": "Ягодный вид",
		"lore": "Пахнет земляникой — с её крылышек летят золотые искорки.",
		"hint": "Ищи возле садика Гнездюха и клубничных полян в тёплую погоду.",
	},
	"frost_moth": {
		"tag": "Хрустальный вид",
		"lore": "Гранёные крылышки звенят, как крошечные льдинки на ветру.",
		"hint": "Встречается на Снежных Пиках и в морозные вечера.",
	},
	"marsh_lantern_fly": {
		"tag": "Болотный дух",
		"lore": "Манит путников изумрудным светом над туманными кочками.",
		"hint": "Ищи на Магических болотах у фонариков Хозяина болот.",
	},
	# ── Wing 2: Aquarium ──
	"river_pearl": {
		"tag": "Речной перламутр",
		"lore": "Хранит в себе тёплое сияние рассвета над Тихим прудом.",
		"hint": "Вылавливается удочкой в деревенском пруду Попухово.",
	},
	"rainbow_pebble": {
		"tag": "Камень-призма",
		"lore": "Переливается всеми цветами радуги, стоит воде коснуться его.",
		"hint": "Находится на мелководье у пруда и Хрустального берега.",
	},
	"sea_shell_pearl": {
		"tag": "Дар моря",
		"lore": "Если приложить ушко, слышен далёкий шёпот морского грота.",
		"hint": "Ищи на Хрустальном берегу и в Морском гроте.",
	},
	"sea_kelp": {
		"tag": "Живой росток",
		"lore": "Мягко светится бирюзой и служит укрытием для рыбок в аквариуме.",
		"hint": "Добывается при рыбалке на Хрустальном берегу.",
	},
	"ice_crystal": {
		"tag": "Полярная грань",
		"lore": "Не тает даже в тёплой воде — личный дар земель Ларна.",
		"hint": "Ищи на Снежных Пиках или в ледяных ручьях.",
	},
	# ── Wing 3: Relics ──
	"amethyst_gem": {
		"tag": "Кристалл глубин",
		"lore": "Фиолетовые друзы поют тихую мелодию под землёй.",
		"hint": "Добывай в Бесконечных Корневых Норах под Попухово.",
	},
	"rock_crystal": {
		"tag": "Чистый кварц",
		"lore": "Прозрачный как слеза — усиливает свет музейных фонарей.",
		"hint": "Ищи в каменных жилах подземелья под деревней.",
	},
	"garnet_gem": {
		"tag": "Огненный камень",
		"lore": "Тёплый алый самоцвет, сверкающий словно уголёк в печи.",
		"hint": "Скрывается на глубоких ярусах Корневых Нор.",
	},
	"star_dust": {
		"tag": "Небесная крошка",
		"lore": "Осыпается с падающих звёзд и тихо звенит в лапках.",
		"hint": "Собирай во время Звездопада и из упавших метеоритов.",
	},
	"deep_relic_lantern": {
		"tag": "Древняя реликвия",
		"lore": "Старинный светильник первопопухов, горящий столетиями.",
		"hint": "Ищи в тайниках Бесконечных Корневых Нор.",
	},
	# ── Wing 4: Trophies ──
	"berry_pie": {
		"tag": "Кулинарный приз",
		"lore": "Румяный шедевр пекарни в дупле с ароматом лесных ягод.",
		"hint": "Испеки в пекарне или получи в награду на празднике.",
	},
	"belyash_hot": {
		"tag": "Легенда дупла",
		"lore": "Тот самый хрустящий беляш, от которого дрожит любой клювик!",
		"hint": "Заработай в испытании беляшами или у пекарни Гнездюха.",
	},
	"puhtestat_diploma": {
		"tag": "Диплом с отличием",
		"lore": "Почётная грамота Попушколы за блестящие знания и пушистость.",
		"hint": "Пройди уроки и экзамен в Попушколе Попухово.",
	},
	"theater_playbill": {
		"tag": "Памятная афиша",
		"lore": "Подписана труппой Театра Попухово после громкой премьеры.",
		"hint": "Участвуй в постановке Театра Попухово.",
	},
	"golden_honeyberry": {
		"tag": "Редкий урожай",
		"lore": "Янтарная ягода с медовым блеском — гордость садоводов.",
		"hint": "Вырасти в теплице или найди в заветных кустах Попухово.",
	},
}

const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_CROWN_GOLD: Texture2D = preload("res://assets/original/ui/icon_vital_crown_gold.png")
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const TEX_MEDALLION_BG: Texture2D = preload("res://assets/original/ui/ui_hero_medallion_bg.png")
const TEX_MEDALLION_FRAME: Texture2D = preload("res://assets/original/ui/ui_hero_medallion_frame.png")

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BADGE_IN_HALL: String = "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED: String = "res://assets/original/ui/museum_badge_locked.png"

var _why_banner: PanelContainer
var _panel: PanelContainer
var _total_progress_lbl: Label
var _donate_all_btn: Button
var _celebration_banner: PanelContainer
var _celebration_lbl: Label
var _tab_buttons: Dictionary = {}  # wing_id -> Button

var _wing_emblem_icon: TextureRect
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
var _tex_cache: Dictionary = {}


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


func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t: Texture2D = _load_texture_safe(path)
	if t != null:
		_tex_cache[path] = t
	return t


func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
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


func _make_card_frame_style(kind: String) -> StyleBoxTexture:
	var path: String = PATH_CARD_WOOD
	if kind == "donated":
		path = PATH_CARD_ROYAL
	elif kind == "ready":
		path = PATH_CARD_GOLD
	var tex: Texture2D = _get_cached_tex(path)
	return _make_9slice(tex, 20, 20, 20, 20, 12, 12, 10, 10)


func _style_gilded_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(140.0, 38.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.70))
	btn.add_theme_constant_override("outline_size", 1)

	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 5, 5))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 6, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 10, 10, 5, 5))


func _resolve_entry_icon(entry: Dictionary) -> Texture2D:
	var eid: String = str(entry.get("id", ""))
	var mapped_path: String = str(EXHIBIT_ICON_PATHS.get(eid, ""))
	if not mapped_path.is_empty():
		var t_map: Texture2D = _get_cached_tex(mapped_path)
		if t_map != null:
			return t_map
	var item_def: Dictionary = DataRegistry.get_item(eid)
	var item_icon: String = str(item_def.get("icon", ""))
	if not item_icon.is_empty():
		var t_item: Texture2D = _get_cached_tex(item_icon)
		if t_item != null:
			return t_item
	var cat_path: String = str(entry.get("icon", ""))
	var t_cat: Texture2D = _get_cached_tex(cat_path)
	if t_cat != null:
		return t_cat
	return TEX_STAR_TROPHY


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	EventBus.museum_donate_requested.connect(open_modal)
	EventBus.museum_updated.connect(_on_museum_updated)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(close_modal)


func _exit_tree() -> void:
	if EventBus.museum_donate_requested.is_connected(open_modal):
		EventBus.museum_donate_requested.disconnect(open_modal)
	if EventBus.museum_updated.is_connected(_on_museum_updated):
		EventBus.museum_updated.disconnect(_on_museum_updated)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(close_modal):
		EventBus.game_loaded.disconnect(close_modal)


func _on_museum_updated() -> void:
	if visible:
		_refresh()


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
		if _celebration_banner != null:
			_celebration_banner.visible = false
		var donatable: Array[Dictionary] = FluffSystem.get_museum_donatable_entries()
		if not donatable.is_empty():
			var first_wing: String = str(donatable[0].get("wing_id", "terrarium"))
			if WING_ORDER.has(first_wing):
				_active_wing_id = first_wing

	_sync_panel_size()
	PopuhovoTheme.sync_why_tip_banner(_why_banner, "why_museum")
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
	var base_sz: Vector2 = PANEL_SIZE_CELEBRATE if (_celebration_banner != null and _celebration_banner.visible) else PANEL_SIZE
	var target_w: float = minf(base_sz.x, maxf(780.0, vp.x - 40.0))
	var target_h: float = minf(base_sz.y, maxf(500.0, vp.y - 36.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)
	if _cards_grid != null:
		_cards_grid.columns = 5 if target_w >= 860.0 else 3


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.08, 0.04, 0.04, 0.70)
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

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(26, 20))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vbox)

	# ── 1. Royal Header Bar ──
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_museum",
		"Зал Чудес",
		"Сдавай редкие находки, сокровища и блюда в коллекцию музея — за витрины дают награды, наряды и славу деревне."
	)
	root_vbox.add_child(_why_banner)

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
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	var prog_box := PanelContainer.new()
	prog_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prog_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 5))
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

	_donate_all_btn = Button.new()
	_donate_all_btn.text = "★ Подарить всё (+0)"
	_style_gilded_button(_donate_all_btn, 14, Vector2(188.0, 38.0))
	_donate_all_btn.visible = false
	_donate_all_btn.pressed.connect(_on_donate_all_pressed)
	header.add_child(_donate_all_btn)

	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(116.0, 38.0), 14, false)
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# ── 2. Celebration Banner (revealed after donating!) ──
	_celebration_banner = PanelContainer.new()
	_celebration_banner.visible = false
	_celebration_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_cel: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL)
	if t_cel != null:
		_celebration_banner.add_theme_stylebox_override("panel", _make_9slice(t_cel, 10, 10, 8, 8, 14, 14, 7, 7))
	root_vbox.add_child(_celebration_banner)

	var cel_row := HBoxContainer.new()
	cel_row.add_theme_constant_override("separation", 8)
	_celebration_banner.add_child(cel_row)

	var cel_ico := TextureRect.new()
	cel_ico.texture = TEX_RAINBOW_BTN
	cel_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cel_ico.custom_minimum_size = Vector2(20.0, 20.0)
	cel_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cel_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cel_row.add_child(cel_ico)

	_celebration_lbl = PopuhovoTheme.make_label("", 14, Color("#FFF9DF"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_celebration_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_celebration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cel_row.add_child(_celebration_lbl)

	# ── 3. 4 Illustrated Wing Tabs Row (with real 16-bit wing icons!) ──
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tabs_row)

	_tab_buttons.clear()
	for wid: String in WING_ORDER:
		var tbtn := Button.new()
		tbtn.text = "%s (0/5)" % str(WING_TAB_LABELS.get(wid, wid))
		tbtn.icon = _get_cached_tex(str(WING_TAB_ICONS.get(wid, "")))
		tbtn.expand_icon = true
		tbtn.add_theme_constant_override("icon_max_width", 22)
		tbtn.add_theme_constant_override("h_separation", 6)
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(150.0, 40.0)
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tbtn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tbtn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		tbtn.add_theme_font_size_override("font_size", 14)
		var captured_wid: String = wid
		tbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_active_wing_id = captured_wid
			_refresh()
		)
		tabs_row.add_child(tbtn)
		_tab_buttons[wid] = tbtn

	# ── 4. Royal Velvet & Gold Wing Crest Banner ──
	_perk_banner = PanelContainer.new()
	_perk_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_wb: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if t_wb != null:
		_perk_banner.add_theme_stylebox_override("panel", _make_9slice(t_wb, 18, 18, 16, 16, 16, 16, 10, 10))
	else:
		_perk_banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 10))
	root_vbox.add_child(_perk_banner)

	var perk_hbox := HBoxContainer.new()
	perk_hbox.add_theme_constant_override("separation", 14)
	_perk_banner.add_child(perk_hbox)

	# Left circular gilded Wing Emblem Medallion (transparent cutout frame OVER glowing icon!)
	var med_holder := Control.new()
	med_holder.custom_minimum_size = Vector2(60.0, 56.0)
	med_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	med_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	perk_hbox.add_child(med_holder)

	var med_bg := TextureRect.new()
	med_bg.texture = TEX_MEDALLION_BG
	med_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	med_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	med_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	med_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	med_bg.modulate = Color(0.45, 0.34, 0.42, 0.92)
	med_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_holder.add_child(med_bg)

	_wing_emblem_icon = TextureRect.new()
	_wing_emblem_icon.texture = _get_cached_tex(str(WING_TAB_ICONS.get("terrarium", "")))
	_wing_emblem_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wing_emblem_icon.position = Vector2(12.0, 10.0)
	_wing_emblem_icon.size = Vector2(36.0, 36.0)
	_wing_emblem_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wing_emblem_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wing_emblem_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_holder.add_child(_wing_emblem_icon)

	var med_frame := TextureRect.new()
	med_frame.texture = TEX_MEDALLION_FRAME
	med_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	med_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	med_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	med_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	med_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med_holder.add_child(med_frame)

	var wing_info_col := VBoxContainer.new()
	wing_info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wing_info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wing_info_col.add_theme_constant_override("separation", 3)
	perk_hbox.add_child(wing_info_col)

	var title_line := HBoxContainer.new()
	title_line.add_theme_constant_override("separation", 10)
	wing_info_col.add_child(title_line)

	_wing_title_lbl = PopuhovoTheme.make_label("Светлячковый террариум", 17, Color("#FFF7DE"), HORIZONTAL_ALIGNMENT_LEFT, true, false)
	title_line.add_child(_wing_title_lbl)

	_perk_pips_lbl = PopuhovoTheme.make_label("★ ★ ★ ☆ ☆", 16, Color("#FFD85C"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	title_line.add_child(_perk_pips_lbl)

	_wing_subtitle_lbl = PopuhovoTheme.make_label("", 12, Color("#E5D0AC"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_wing_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wing_info_col.add_child(_wing_subtitle_lbl)

	var perk_line := HBoxContainer.new()
	perk_line.add_theme_constant_override("separation", 6)
	wing_info_col.add_child(perk_line)

	_perk_title_lbl = PopuhovoTheme.make_label("✦ Бонус:", 12, Color("#FFD966"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	perk_line.add_child(_perk_title_lbl)

	_perk_desc_lbl = PopuhovoTheme.make_label("", 12, Color("#FFF7E0"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_perk_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_perk_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	perk_line.add_child(_perk_desc_lbl)

	# Right-side Sculpted Perk Status Seal
	_perk_status_badge = PanelContainer.new()
	_perk_status_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_perk_status_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	perk_hbox.add_child(_perk_status_badge)

	_perk_status_lbl = PopuhovoTheme.make_label(
		"★ БОНУС АКТИВЕН!",
		13,
		Color("#2D1404"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_perk_status_lbl.custom_minimum_size = Vector2(172.0, 0.0)
	_perk_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_perk_status_badge.add_child(_perk_status_lbl)

	# ── 5. 5-Card Illustrated Museum Showcase Grid ──
	_cards_scroll = ScrollContainer.new()
	_cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_cards_scroll, 8)
	root_vbox.add_child(_cards_scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_FILL
	grid_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_theme_constant_override("margin_right", 2)
	grid_margin.add_theme_constant_override("margin_top", 2)
	grid_margin.add_theme_constant_override("margin_bottom", 2)
	_cards_scroll.add_child(grid_margin)

	_cards_grid = GridContainer.new()
	_cards_grid.columns = 5
	_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_grid.size_flags_vertical = Control.SIZE_FILL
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

	# 1. Header totals & Donate All CTA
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
			_donate_all_btn.text = "★ Подарить всё (+%d)" % don_total

	# 2. 4 Wing Tabs (carved parchment inactive + royal plum-and-gold storybook active tab!)
	var active_sb := StyleBoxFlat.new()
	active_sb.bg_color = Color("#5A2438")
	active_sb.border_color = Color("#E2B64E")
	active_sb.set_border_width_all(2)
	active_sb.set_corner_radius_all(6)
	active_sb.content_margin_left = 14
	active_sb.content_margin_right = 12
	active_sb.content_margin_top = 6
	active_sb.content_margin_bottom = 6
	active_sb.shadow_color = Color(0.14, 0.04, 0.06, 0.30)
	active_sb.shadow_size = 2
	active_sb.shadow_offset = Vector2(0, 1)

	var active_hov_sb: StyleBoxFlat = active_sb.duplicate() as StyleBoxFlat
	active_hov_sb.bg_color = Color("#6B2C44")
	active_hov_sb.border_color = Color("#F2C964")

	var pill_norm: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 12, 6)
	var pill_hov: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 12, 6)
	var pill_prs: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 12, 6)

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
			btn.add_theme_color_override("font_color", Color("#FFF8DC"))
			btn.add_theme_color_override("font_hover_color", Color("#FFFFFF"))
			btn.add_theme_color_override("font_pressed_color", Color("#FFF8DC"))
			btn.add_theme_color_override("font_outline_color", Color(0.22, 0.06, 0.08, 0.85))
			btn.add_theme_constant_override("outline_size", 2)
			btn.add_theme_stylebox_override("normal", active_sb)
			btn.add_theme_stylebox_override("hover", active_hov_sb)
			btn.add_theme_stylebox_override("pressed", active_sb)
		else:
			btn.add_theme_color_override("font_color", Color("#6A320C") if w_ready > 0 else PopuhovoTheme.INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color("#261004"))
			btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
			btn.add_theme_constant_override("outline_size", 0)
			btn.add_theme_stylebox_override("normal", pill_norm)
			btn.add_theme_stylebox_override("hover", pill_hov)
			btn.add_theme_stylebox_override("pressed", pill_prs)

	# 3. Wing Crest Banner
	var wdef: Dictionary = cat.get(_active_wing_id, {}) as Dictionary
	var wprog: Dictionary = FluffSystem.get_museum_wing_progress(_active_wing_id)
	var cur_d: int = int(wprog.get("donated", 0))
	var cur_t: int = int(wprog.get("total", 5))
	var perk_unlocked: bool = bool(wprog.get("perk_unlocked", false))
	var perk_title: String = str(wprog.get("perk_title", ""))
	var perk_desc: String = str(wprog.get("perk_desc", ""))

	if _wing_emblem_icon != null:
		_wing_emblem_icon.texture = _get_cached_tex(str(WING_TAB_ICONS.get(_active_wing_id, "")))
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
			pips += "★" if pi < cur_d else "☆"
		_perk_pips_lbl.text = pips

	if _perk_status_badge != null and _perk_status_lbl != null:
		if perk_unlocked:
			_perk_status_lbl.text = "★ БОНУС АКТИВЕН!"
			_perk_status_lbl.add_theme_color_override("font_color", Color("#2D1404"))
			var t_gold: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
			if t_gold != null:
				_perk_status_badge.add_theme_stylebox_override("panel", _make_9slice(t_gold, 10, 10, 8, 8, 12, 12, 8, 8))
		else:
			var remain: int = maxi(1, 3 - cur_d)
			var noun: String = "экспонат" if remain == 1 else "экспоната"
			_perk_status_lbl.text = "Ещё %d %s до бонуса (%d/3)" % [remain, noun, cur_d]
			_perk_status_lbl.add_theme_color_override("font_color", Color("#F8E8C8"))
			_perk_status_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 7))

	# 4. Rebuild 5 Illustrated Museum Specimen Cards
	_rebuild_exhibit_cards(wdef, don_lookup)


func _rebuild_exhibit_cards(wdef: Dictionary, don_lookup: Dictionary) -> void:
	if _cards_grid == null:
		return
	for ch in _cards_grid.get_children():
		ch.queue_free()

	var raw_entries: Array = wdef.get("entries", []) as Array
	var vig_active: Texture2D = _get_cached_tex(str(WING_VIGNETTE_PATHS.get(_active_wing_id, "")))
	var vig_locked: Texture2D = _get_cached_tex(str(WING_VIGNETTE_PATHS.get("locked", "")))
	var tex_in_hall: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL)
	var tex_locked_btn: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)

	for e_v in raw_entries:
		if typeof(e_v) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = e_v as Dictionary
		var eid: String = str(entry.get("id", ""))
		var etitle: String = str(entry.get("title", eid))
		var is_moth: bool = (str(entry.get("source", "")) == "moth")
		var is_donated: bool = FluffSystem.is_museum_entry_donated(_active_wing_id, eid)
		var is_donatable: bool = bool(don_lookup.get("%s:%s" % [_active_wing_id, eid], false))
		var meta: Dictionary = EXHIBIT_META.get(eid, {}) as Dictionary
		var tag_txt: String = str(meta.get("tag", "Редкий экспонат"))
		var lore_txt: String = str(meta.get("lore", "Ценное сокровище коллекции Зала Чудес Попухово."))
		var hint_txt: String = str(meta.get("hint", "Ищи сокровища в мире Попухово!"))

		# Hand-painted 9-slice Storybook Card Frame (cal_cell_festival / today / normal!)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_FILL
		card.custom_minimum_size = Vector2(170.0, 296.0)
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		var frame_kind: String = "donated" if is_donated else ("ready" if is_donatable else "locked")
		card.add_theme_stylebox_override("panel", _make_card_frame_style(frame_kind))
		_cards_grid.add_child(card)

		var cvbox := VBoxContainer.new()
		cvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cvbox.add_theme_constant_override("separation", 5)
		cvbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(cvbox)

		# ── Top Status Ribbon Pill ──
		var ribbon := PanelContainer.new()
		ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ribbon.mouse_filter = Control.MOUSE_FILTER_PASS
		var rsb := StyleBoxFlat.new()
		if is_donated:
			rsb.bg_color = Color("#24683C")
			rsb.border_color = Color("#E6BE52")
		elif is_donatable:
			rsb.bg_color = Color("#A8580C")
			rsb.border_color = Color("#FFE070")
		else:
			rsb.bg_color = Color("#C9B799")
			rsb.border_color = Color("#9B8464")
		rsb.set_border_width_all(1)
		rsb.set_corner_radius_all(5)
		rsb.content_margin_left = 8
		rsb.content_margin_right = 8
		rsb.content_margin_top = 1
		rsb.content_margin_bottom = 2
		ribbon.add_theme_stylebox_override("panel", rsb)
		cvbox.add_child(ribbon)

		var top_txt: String = "✓ В ЗАЛЕ" if is_donated else ("★ ГОТОВ К СДАЧЕ" if is_donatable else "НЕ НАЙДЕНО")
		var top_col: Color = Color("#FFF9E2") if (is_donated or is_donatable) else Color("#5A4632")
		var top_lbl := PopuhovoTheme.make_label(top_txt, 10, top_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		top_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ribbon.add_child(top_lbl)

		# ── 16-bit Arched Wing Showcase Vignette (1:1 native 116x84) + Crisp Specimen Art! ──
		var vig_center := CenterContainer.new()
		vig_center.mouse_filter = Control.MOUSE_FILTER_PASS
		cvbox.add_child(vig_center)

		var vig_box := Control.new()
		vig_box.custom_minimum_size = Vector2(116.0, 84.0)
		vig_box.mouse_filter = Control.MOUSE_FILTER_PASS
		vig_center.add_child(vig_box)

		var vig_bg := TextureRect.new()
		vig_bg.texture = vig_active if (is_donated or is_donatable) else vig_locked
		vig_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vig_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		vig_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		vig_bg.stretch_mode = TextureRect.STRETCH_SCALE
		vig_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vig_box.add_child(vig_bg)

		var ico_center := CenterContainer.new()
		ico_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ico_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vig_box.add_child(ico_center)

		var ico_rect := TextureRect.new()
		ico_rect.texture = _resolve_entry_icon(entry)
		ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico_rect.custom_minimum_size = Vector2(72.0, 58.0) if is_moth else Vector2(56.0, 56.0)
		ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not is_donated and not is_donatable:
			ico_rect.modulate = Color(0.24, 0.17, 0.12, 0.56)
		ico_center.add_child(ico_rect)

		# Subtle "?" mystery badge on unfound vignettes
		if not is_donated and not is_donatable:
			var q_lbl := PopuhovoTheme.make_label("?", 13, Color("#5A4128"), HORIZONTAL_ALIGNMENT_RIGHT, true, false)
			q_lbl.position = Vector2(88.0, 8.0)
			q_lbl.custom_minimum_size = Vector2(18.0, 18.0)
			q_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vig_box.add_child(q_lbl)

		# ── Specimen Title & Category Tag ──
		var title_block := VBoxContainer.new()
		title_block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_block.add_theme_constant_override("separation", 1)
		title_block.mouse_filter = Control.MOUSE_FILTER_PASS
		cvbox.add_child(title_block)

		var name_lbl := PopuhovoTheme.make_label(
			etitle,
			13,
			PopuhovoTheme.INK_DARK if (is_donated or is_donatable) else Color("#6B5540"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.custom_minimum_size = Vector2(1.0, 32.0)
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_block.add_child(name_lbl)

		var tag_lbl := PopuhovoTheme.make_label(
			"✦ %s" % tag_txt,
			10,
			Color("#8E5D20") if (is_donated or is_donatable) else Color("#8A7358"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			false
		)
		tag_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tag_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_block.add_child(tag_lbl)

		# ── Curator Larn's Illustrated Encyclopedia Note / Where-to-Find Inset ──
		var note_box := PanelContainer.new()
		note_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		note_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		note_box.custom_minimum_size = Vector2(0.0, 74.0)
		note_box.mouse_filter = Control.MOUSE_FILTER_PASS
		var nsb := StyleBoxFlat.new()
		if is_donated or is_donatable:
			nsb.bg_color = Color("#F5E7C4")
			nsb.border_color = Color("#CCA86C")
		else:
			nsb.bg_color = Color("#E7D8BA")
			nsb.border_color = Color("#BBA27A")
		nsb.set_border_width_all(1)
		nsb.set_corner_radius_all(6)
		nsb.content_margin_left = 7
		nsb.content_margin_right = 7
		nsb.content_margin_top = 5
		nsb.content_margin_bottom = 5
		note_box.add_theme_stylebox_override("panel", nsb)
		cvbox.add_child(note_box)

		var note_vbox := VBoxContainer.new()
		note_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		note_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		note_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		note_vbox.add_theme_constant_override("separation", 2)
		note_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		note_box.add_child(note_vbox)

		if is_donated or is_donatable:
			var note_hdr := PopuhovoTheme.make_label(
				"Заметка Ларна:",
				10,
				Color("#845322"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			note_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			note_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			note_vbox.add_child(note_hdr)

			var lore_lbl := PopuhovoTheme.make_label(
				lore_txt,
				11,
				Color("#462A14"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				false
			)
			lore_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lore_lbl.custom_minimum_size = Vector2(1.0, 0.0)
			lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lore_lbl.add_theme_constant_override("line_spacing", -1)
			lore_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			note_vbox.add_child(lore_lbl)
		else:
			var hint_hdr := PopuhovoTheme.make_label(
				"Где искать:",
				10,
				Color("#7A5834"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			hint_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hint_hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			note_vbox.add_child(hint_hdr)

			var hint_lbl := PopuhovoTheme.make_label(
				hint_txt,
				11,
				Color("#543D26"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				false
			)
			hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hint_lbl.custom_minimum_size = Vector2(1.0, 0.0)
			hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hint_lbl.add_theme_constant_override("line_spacing", -1)
			hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			note_vbox.add_child(hint_lbl)

		# ── Sculpted Bottom Action Button / Golden Seal ──
		if is_donated:
			var done_panel := PanelContainer.new()
			done_panel.custom_minimum_size = Vector2(0.0, 34.0)
			done_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			if tex_in_hall != null:
				done_panel.add_theme_stylebox_override("panel", _make_9slice(tex_in_hall, 10, 10, 8, 8, 6, 6, 5, 5))
			var done_lbl := PopuhovoTheme.make_label(
				"✓ В Зале Чудес",
				12,
				Color("#FFFDF2"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			done_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			done_panel.add_child(done_lbl)
			cvbox.add_child(done_panel)
		elif is_donatable:
			var donate_btn := Button.new()
			donate_btn.text = "Подарить · +5"
			donate_btn.icon = TEX_RAINBOW_BTN
			donate_btn.expand_icon = true
			donate_btn.add_theme_constant_override("icon_max_width", 16)
			donate_btn.add_theme_constant_override("h_separation", 5)
			_style_gilded_button(donate_btn, 12, Vector2(0.0, 36.0))
			donate_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var cap_wing: String = _active_wing_id
			var cap_eid: String = eid
			var cap_title: String = etitle
			donate_btn.pressed.connect(func() -> void:
				_on_donate_single_pressed(cap_wing, cap_eid, cap_title)
			)
			cvbox.add_child(donate_btn)
		else:
			var lock_panel := PanelContainer.new()
			lock_panel.custom_minimum_size = Vector2(0.0, 34.0)
			lock_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			if tex_locked_btn != null:
				lock_panel.add_theme_stylebox_override("panel", _make_9slice(tex_locked_btn, 10, 10, 8, 8, 6, 6, 5, 5))
			var rew_row := HBoxContainer.new()
			rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
			rew_row.add_theme_constant_override("separation", 4)
			rew_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock_panel.add_child(rew_row)

			var r_lbl := PopuhovoTheme.make_label("Награда: +5", 11, Color("#4A321C"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			r_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rew_row.add_child(r_lbl)

			var b_ico := TextureRect.new()
			b_ico.texture = TEX_RAINBOW_BTN
			b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			b_ico.custom_minimum_size = Vector2(14.0, 14.0)
			b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			b_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rew_row.add_child(b_ico)

			var c_ico := TextureRect.new()
			c_ico.texture = TEX_CROWN_GOLD
			c_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			c_ico.custom_minimum_size = Vector2(14.0, 14.0)
			c_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			c_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			c_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rew_row.add_child(c_ico)

			cvbox.add_child(lock_panel)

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
	_sync_panel_size()
