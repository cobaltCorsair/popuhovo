class_name SpiritWitchModal
extends CanvasLayer

## «Вигвам Добрых Духов и Болотная ведьма» — Symmetrical storybook sanctuary modal.
## Layer 62, group "spirit_witch_modal", open_modal(initial_tab: String = "spirits").
## Tab 1: «Добрые Духи · Гадание и Чай» (8 Lorebook omens + 3 full-day blessings).
## Tab 2: «Болотная ведьма · Котёл и Пухстанция» (3 brewable witch concoctions).

const PANEL_SIZE: Vector2 = Vector2(900.0, 560.0)

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_PORTRAIT_WITCH: String = "res://assets/original/ui/portrait_swamp_witch.png"
const PATH_ICON_SPIRIT_TEA: String = "res://assets/original/icons/craft_aurora_tea.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"

const PATH_ICON_WIND: String = "res://assets/original/icons/crop_moon_clover.png"
const PATH_ICON_BERRY: String = "res://assets/original/icons/crop_golden_honeyberry.png"
const PATH_ICON_STAR: String = "res://assets/original/icons/treasure_star_dust.png"
const PATH_ICON_PUHSTANTSIYA: String = "res://assets/original/icons/craft_silk_shampoo.png"
const PATH_ICON_NECTAR: String = "res://assets/original/icons/icon_energy_bubble.png"
const PATH_ICON_BALM: String = "res://assets/original/icons/craft_mint_balm.png"

const SPIRIT_OMENS: Array[String] = [
	"«Когда золотая горошинка катится к тёплому крыльцу, день принесёт неожиданную находку и звонкий смех друзей.»",
	"«Веточка весенней сирени склоняется к доброму сердцу — кто делится ягодами, того пух сияет ярче солнца.»",
	"«Северный ветер Альтаира шепчет под звёздным окном: даже самый хрупкий кристалл памяти согревается верной дружбой.»",
	"«Зелёные фонарики Хозяина болот никогда не сбивают с тропы того, кто слушает тихий шорох кувшинок и варит кофе с душой.»",
	"«Если над замковой башней пахнет румяным пирогом Оци, значит, в Попухово вот-вот случится тёплый праздник.»",
	"«В хрустальной летописи Ларна уже сияет чистая страница — скоро ты впишешь туда подвиг, достойный Золотой Короны.»",
	"«Колесо водяной мельницы Дона крутится без устали: терпеливые лапки и капля выдумки творят настоящие чудеса.»",
	"«Капля мятной росы на краю чашки сулит лёгкий шаг, мягкие облака над головой и полную корзинку лесных даров.»",
]

const SPIRIT_BLESSINGS: Array[Dictionary] = [
	{
		"id": "wind_whisper",
		"title": "Шёпот ветра",
		"short_effect": "+10% скорости бега и полёта",
		"desc": "Ласковый ветерок вигвама подхватывает крылышки и лапки на весь день.",
		"icon": PATH_ICON_WIND,
		"accent": Color("#5EEAD4"),
	},
	{
		"id": "berry_luck",
		"title": "Щедрая корзинка",
		"short_effect": "Удача на ягодных и лесных тропах",
		"desc": "Добрые Духи подсказывают самые спелые кустики и тёплые полянки.",
		"icon": PATH_ICON_BERRY,
		"accent": Color("#F6C945"),
	},
	{
		"id": "star_calm",
		"title": "Звёздный покой",
		"short_effect": "Шёлковое спокойствие и свет пуха",
		"desc": "Лунное тепло вигвама бережёт настроение и наполняет Корону светом.",
		"icon": PATH_ICON_STAR,
		"accent": Color("#C79BFF"),
	},
]

const WITCH_GREETING_DEFAULT: String = "«Заглядывай поближе, пушистик! Я забрела с Магических болот проведать Добрых Духов — и заодно прихватила котёл. Сварим чудное, но доброе зелье?»"

const WITCH_CONCOCTIONS: Array[Dictionary] = [
	{
		"id": "puhstantsiya",
		"title": "Пухстанция",
		"subtitle": "Эликсир абсолютной пушистости",
		"desc": "Легендарное зелье ведьмы из мятной росы и сиреневого тумана — мгновенно возвращает облачную мягкость каждому пёрышку.",
		"effect": "★ Пушёность 100%, +16 пуха и +5 пуговок",
		"icon": PATH_ICON_PUHSTANTSIYA,
		"reaction": "«Бульк-пых! Вот она — настоящая Пухстанция! Погляди на свой пух, да им же можно облака полировать! Хи-хи!»",
	},
	{
		"id": "firefly_nectar",
		"title": "Светлячковый нектар бодрости",
		"subtitle": "Эликсир лёгких крылышек",
		"desc": "Искристый настой на светлячковой росе и золотой морошке — прогоняет дремоту и наполняет Корону тёплой силой.",
		"effect": "✦ Бодрость 100% и заряд Короны (+6)",
		"icon": PATH_ICON_NECTAR,
		"reaction": "«Ох, аж искорки из-под шляпы посыпались! Пей до дна — теперь хоть до самых звёзд долетишь без передышки!»",
	},
	{
		"id": "marsh_lilac_balm",
		"title": "Болотный бальзам от трепуховости",
		"subtitle": "Аромат мяты и сирени",
		"desc": "Нежный травяной бальзам вычёсывает все колючки и тревоги, снимает усталость и возвращает шёлковый блеск.",
		"effect": "♥ Чистота и уход 100%, без стресса",
		"icon": PATH_ICON_BALM,
		"reaction": "«Прочь, колючки и трепуховость! Ни один репейник на наших болотах не устоит против сирени и болотной мяты!»",
	},
]

var _root: Control
var _panel: PanelContainer
var _header_meta_lbl: Label
var _tab_spirits_btn: Button
var _tab_witch_btn: Button

var _spirits_view: VBoxContainer
var _witch_view: VBoxContainer

# Spirits tab widgets
var _tea_count_lbl: Label
var _active_blessing_title_lbl: Label
var _active_blessing_desc_lbl: Label
var _active_blessing_badge: PanelContainer
var _prophecy_lbl: Label
var _drink_tea_btn: Button
var _blessing_cards: Dictionary = {}  # id -> {"card": PanelContainer, "badge": Label}

# Witch tab widgets
var _witch_brewed_lbl: Label
var _witch_speech_lbl: Label
var _potion_cards: Dictionary = {}  # id -> {"card": PanelContainer, "badge": Label, "btn": Button}

var _active_tab: String = "spirits"
var _last_omen_idx: int = -1
var _last_blessing_idx: int = -1
var _current_omen_text: String = ""
var _current_witch_speech: String = WITCH_GREETING_DEFAULT
var _tex_cache: Dictionary = {}


func _init() -> void:
	name = "SpiritWitchModal"
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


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


func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex: Texture2D = _load_texture_safe(path)
	if tex != null:
		_tex_cache[path] = tex
	return tex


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


func _make_card_style(kind: String) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_tex(path)
	if tex != null:
		return _make_9slice(tex, 20, 20, 20, 20, 14, 14, 14, 14)
	return PopuhovoTheme.make_wood_box(14, 14)


func _style_button(btn: Button, is_gold: bool, font_size: int = 14, min_sz: Vector2 = Vector2(140.0, 38.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.80, 0.72))
	btn.add_theme_constant_override("outline_size", 1)

	var p_norm: String = PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL
	var p_hov: String = PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER
	var t_norm: Texture2D = _get_tex(p_norm)
	var t_hov: Texture2D = _get_tex(p_hov)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 12, 12, 5, 5))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 12, 12, 6, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 12, 12, 5, 5))


func _build_gold_portrait_box(art_tex: Texture2D, bg_col: Color, icon_size: Vector2) -> Control:
	# Symmetrical 90x70 gold portrait frame matching CompanionFlockModal's crisp medallion bezel.
	var outer := Control.new()
	outer.custom_minimum_size = Vector2(90.0, 70.0)
	outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg_rect := ColorRect.new()
	bg_rect.position = Vector2(5.0, 5.0)
	bg_rect.size = Vector2(80.0, 60.0)
	bg_rect.color = bg_col
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(bg_rect)

	var inner_clip := Control.new()
	inner_clip.position = Vector2(6.0, 6.0)
	inner_clip.size = Vector2(78.0, 58.0)
	inner_clip.clip_contents = true
	inner_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(inner_clip)

	var wrap := CenterContainer.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_clip.add_child(wrap)

	var pic := TextureRect.new()
	pic.texture = art_tex
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.custom_minimum_size = icon_size
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(pic)

	var frame_ov := TextureRect.new()
	frame_ov.texture = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
	frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(frame_ov)

	return outer


# ==============================================================================
# LIFECYCLE & PUBLIC API
# ==============================================================================

func _ready() -> void:
	layer = 62
	visible = false
	add_to_group("spirit_witch_modal")
	_build_ui()

	EventBus.canon_expansion_updated.connect(_refresh_all)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(close_modal)
	EventBus.wigwam_exit_requested.connect(close_modal)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_panel_size):
		vp.size_changed.connect(_sync_panel_size)


func _exit_tree() -> void:
	if EventBus.canon_expansion_updated.is_connected(_refresh_all):
		EventBus.canon_expansion_updated.disconnect(_refresh_all)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(close_modal):
		EventBus.game_loaded.disconnect(close_modal)
	if EventBus.wigwam_exit_requested.is_connected(close_modal):
		EventBus.wigwam_exit_requested.disconnect(close_modal)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_panel_size):
		vp.size_changed.disconnect(_sync_panel_size)


func is_modal_open() -> bool:
	return visible


func open_modal(initial_tab: String = "spirits") -> void:
	var was_open: bool = visible
	_active_tab = "witch" if initial_tab == "witch" else "spirits"
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
		_current_witch_speech = WITCH_GREETING_DEFAULT
	AudioSystem.set_music_override("snow_globe_oracle")
	AudioSystem.set_ambience_override("berry_cauldron" if _active_tab == "witch" else "spirit_wigwam")
	_sync_panel_size()
	_refresh_all()
	EventBus.ui_modal_changed.emit(true)


func switch_tab(tab_id: String) -> void:
	var next_tab: String = "witch" if tab_id == "witch" else "spirits"
	if _active_tab == next_tab:
		return
	_active_tab = next_tab
	AudioSystem.play_ui_click()
	AudioSystem.set_ambience_override("berry_cauldron" if _active_tab == "witch" else "spirit_wigwam")
	_refresh_all()


func refresh() -> void:
	_refresh_all()


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.set_music_override("")
	AudioSystem.clear_ambience_override()
	AudioSystem.play_ui_click()
	var ui_layer: Node = get_tree().root.get_node_or_null("Main/UILayer")
	if ui_layer != null:
		PopuhovoTheme.sync_modal_lock(ui_layer)
	else:
		EventBus.ui_modal_changed.emit(false)


func _sync_panel_size() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var target_w: float = minf(PANEL_SIZE.x, maxf(760.0, vp.x - 40.0))
	var target_h: float = minf(PANEL_SIZE.y, maxf(480.0, vp.y - 36.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION (900x560 SYMMETRICAL LAYOUT, ZERO OVERFLOW)
# ==============================================================================

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "SpiritWitchRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var scrim := ColorRect.new()
	scrim.name = "BackdropScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.08, 0.68)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				close_modal()
	)
	_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.name = "SpiritWitchPanel"
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(24, 18))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vbox)

	# ── 1. Ornate Sanctuary Header Banner ──
	var banner := PanelContainer.new()
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_banner: Texture2D = _get_tex(PATH_WING_BANNER_BG)
	if t_banner != null:
		banner.add_theme_stylebox_override("panel", _make_9slice(t_banner, 18, 18, 14, 14, 16, 16, 8, 8))
	else:
		banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 8))
	root_vbox.add_child(banner)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	banner.add_child(hdr_row)

	var hdr_ico := TextureRect.new()
	hdr_ico.texture = _get_tex(PATH_ICON_SPIRIT_TEA)
	hdr_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hdr_ico.custom_minimum_size = Vector2(28.0, 28.0)
	hdr_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hdr_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_row.add_child(hdr_ico)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"Вигвам Добрых Духов и Болотная ведьма",
		19,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(title_lbl)

	_header_meta_lbl = PopuhovoTheme.make_label(
		"✦ Чаепитий: 0 · Зелий: 0/3",
		13,
		Color("#FFE484"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_header_meta_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_row.add_child(_header_meta_lbl)

	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_button(close_btn, false, 13, Vector2(124.0, 34.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr_row.add_child(close_btn)

	# ── 2. Symmetrical Two-Tab Selector Row ──
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(tabs_row)

	_tab_spirits_btn = Button.new()
	_tab_spirits_btn.text = "✦ Добрые Духи · Гадание и Чай"
	_tab_spirits_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_tab_spirits_btn, true, 14, Vector2(260.0, 36.0))
	_tab_spirits_btn.pressed.connect(func() -> void: switch_tab("spirits"))
	tabs_row.add_child(_tab_spirits_btn)

	_tab_witch_btn = Button.new()
	_tab_witch_btn.text = "★ Болотная ведьма · Котёл и Пухстанция"
	_tab_witch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_tab_witch_btn, false, 14, Vector2(260.0, 36.0))
	_tab_witch_btn.pressed.connect(func() -> void: switch_tab("witch"))
	tabs_row.add_child(_tab_witch_btn)

	# ── 3. Tab Content Views ──
	_build_spirits_tab(root_vbox)
	_build_witch_tab(root_vbox)


func _build_spirits_tab(parent_box: VBoxContainer) -> void:
	_spirits_view = VBoxContainer.new()
	_spirits_view.name = "SpiritsTabView"
	_spirits_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_spirits_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_spirits_view.add_theme_constant_override("separation", 8)
	parent_box.add_child(_spirits_view)

	# Row A: Sanctuary Greeting + Today's Active Blessing Card (royal frame)
	var intro_card := PanelContainer.new()
	intro_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intro_card.add_theme_stylebox_override("panel", _make_card_style("royal"))
	_spirits_view.add_child(intro_card)

	var intro_row := HBoxContainer.new()
	intro_row.add_theme_constant_override("separation", 12)
	intro_card.add_child(intro_row)

	var spirit_portrait: Control = _build_gold_portrait_box(
		_get_tex(PATH_ICON_SPIRIT_TEA),
		Color("#1E3845"),
		Vector2(44.0, 44.0)
	)
	intro_row.add_child(spirit_portrait)

	var intro_col := VBoxContainer.new()
	intro_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	intro_col.add_theme_constant_override("separation", 3)
	intro_row.add_child(intro_col)

	var s_hdr := HBoxContainer.new()
	s_hdr.add_theme_constant_override("separation", 8)
	intro_col.add_child(s_hdr)

	var s_title: Label = PopuhovoTheme.make_label(
		"Добрые Духи Вигвама",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	s_hdr.add_child(s_title)

	_tea_count_lbl = PopuhovoTheme.make_label(
		"✦ Чаепитий: 0",
		13,
		Color("#7B4B12"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	s_hdr.add_child(_tea_count_lbl)

	var s_lore: Label = PopuhovoTheme.make_label(
		"Три тихих огонька берегут очаг Попухово. Угостись ароматным светлячковым чаем — духи прошепчут доброе пророчество и подарят благословение на весь день.",
		13,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	s_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_col.add_child(s_lore)

	# Right compact Today's Blessing Pill
	_active_blessing_badge = PanelContainer.new()
	_active_blessing_badge.custom_minimum_size = Vector2(224.0, 0.0)
	_active_blessing_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_active_blessing_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_active_blessing_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	intro_row.add_child(_active_blessing_badge)

	var b_col := VBoxContainer.new()
	b_col.add_theme_constant_override("separation", 2)
	_active_blessing_badge.add_child(b_col)

	var b_tag: Label = PopuhovoTheme.make_label(
		"✦ Благословение дня",
		12,
		Color("#FFE07A"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	b_col.add_child(b_tag)

	_active_blessing_title_lbl = PopuhovoTheme.make_label(
		"Ещё не выбрано",
		14,
		Color("#FFF8E6"),
		HORIZONTAL_ALIGNMENT_CENTER,
		true,
		false
	)
	b_col.add_child(_active_blessing_title_lbl)

	_active_blessing_desc_lbl = PopuhovoTheme.make_label(
		"Выпей чашку чая духов",
		11,
		Color("#D6DFD8"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	_active_blessing_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_col.add_child(_active_blessing_desc_lbl)

	# Row B: Prophecy Scroll + Primary Tea CTA (gold frame)
	var omen_card := PanelContainer.new()
	omen_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	omen_card.add_theme_stylebox_override("panel", _make_card_style("gold"))
	_spirits_view.add_child(omen_card)

	var omen_col := VBoxContainer.new()
	omen_col.add_theme_constant_override("separation", 7)
	omen_card.add_child(omen_col)

	var omen_hdr: Label = PopuhovoTheme.make_label(
		"✦ Пророчество светлячкового чая",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true,
		false
	)
	omen_col.add_child(omen_hdr)

	_prophecy_lbl = PopuhovoTheme.make_label(
		"«Над чашкой вьётся тёплый золотой пар — сделай глоток, и Добрые Духи откроют предсказание на сегодня.»",
		14,
		Color("#3A1F0D"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	_prophecy_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prophecy_lbl.custom_minimum_size = Vector2(0.0, 44.0)
	omen_col.add_child(_prophecy_lbl)

	var btn_center := CenterContainer.new()
	omen_col.add_child(btn_center)

	_drink_tea_btn = Button.new()
	_drink_tea_btn.text = "✦ Выпить светлячкового чаю и узнать пророчество"
	_style_button(_drink_tea_btn, true, 14, Vector2(430.0, 38.0))
	_drink_tea_btn.pressed.connect(_on_drink_spirit_tea_pressed)
	btn_center.add_child(_drink_tea_btn)

	# Row C: 3 Full-Day Spirit Blessings Cards (symmetrical 3-column row)
	var bless_row := HBoxContainer.new()
	bless_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bless_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bless_row.add_theme_constant_override("separation", 10)
	_spirits_view.add_child(bless_row)

	_blessing_cards.clear()
	for bdef: Dictionary in SPIRIT_BLESSINGS:
		var bid: String = str(bdef.get("id", ""))
		var btitle: String = str(bdef.get("title", ""))
		var bshort: String = str(bdef.get("short_effect", ""))
		var bdesc: String = str(bdef.get("desc", ""))
		var bico: String = str(bdef.get("icon", ""))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", _make_card_style("wood"))
		bless_row.add_child(card)

		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 7)
		cv.add_child(top_r)

		var icon_r := TextureRect.new()
		icon_r.texture = _get_tex(bico)
		icon_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_r.custom_minimum_size = Vector2(28.0, 28.0)
		icon_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top_r.add_child(icon_r)

		var t_lbl: Label = PopuhovoTheme.make_label(
			btitle,
			14,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true,
			false
		)
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_r.add_child(t_lbl)

		var status_lbl: Label = PopuhovoTheme.make_label(
			"✦ Дар духов",
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_RIGHT,
			false,
			true
		)
		top_r.add_child(status_lbl)

		var eff_lbl: Label = PopuhovoTheme.make_label(
			bshort,
			12,
			Color("#6D3D08"),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		eff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(eff_lbl)

		var d_lbl: Label = PopuhovoTheme.make_label(
			bdesc,
			12,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(d_lbl)

		_blessing_cards[bid] = {"card": card, "badge": status_lbl}


func _build_witch_tab(parent_box: VBoxContainer) -> void:
	_witch_view = VBoxContainer.new()
	_witch_view.name = "WitchTabView"
	_witch_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_witch_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_witch_view.add_theme_constant_override("separation", 9)
	_witch_view.visible = false
	parent_box.add_child(_witch_view)

	# Row A: Swamp Witch Portrait + Witty Greeting & Reaction Banner (royal frame)
	var witch_card := PanelContainer.new()
	witch_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	witch_card.add_theme_stylebox_override("panel", _make_card_style("royal"))
	_witch_view.add_child(witch_card)

	var w_row := HBoxContainer.new()
	w_row.add_theme_constant_override("separation", 14)
	witch_card.add_child(w_row)

	var witch_portrait: Control = _build_gold_portrait_box(
		_get_tex(PATH_PORTRAIT_WITCH),
		Color("#253D30"),
		Vector2(66.0, 58.0)
	)
	w_row.add_child(witch_portrait)

	var w_col := VBoxContainer.new()
	w_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	w_col.add_theme_constant_override("separation", 4)
	w_row.add_child(w_col)

	var w_hdr := HBoxContainer.new()
	w_hdr.add_theme_constant_override("separation", 10)
	w_col.add_child(w_hdr)

	var w_name: Label = PopuhovoTheme.make_label(
		"Болотная ведьма · Гостья с Магических болот",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	w_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_hdr.add_child(w_name)

	_witch_brewed_lbl = PopuhovoTheme.make_label(
		"★ Сварено зелий: 0 / 3",
		13,
		Color("#246338"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	w_hdr.add_child(_witch_brewed_lbl)

	_witch_speech_lbl = PopuhovoTheme.make_label(
		WITCH_GREETING_DEFAULT,
		13,
		Color("#2D1A12"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_witch_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	w_col.add_child(_witch_speech_lbl)

	# Row B: 3 Symmetrical Brewable Witch Concoction Cards
	var potions_row := HBoxContainer.new()
	potions_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	potions_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	potions_row.add_theme_constant_override("separation", 10)
	_witch_view.add_child(potions_row)

	_potion_cards.clear()
	for pdef: Dictionary in WITCH_CONCOCTIONS:
		var pid: String = str(pdef.get("id", ""))
		var ptitle: String = str(pdef.get("title", ""))
		var psub: String = str(pdef.get("subtitle", ""))
		var pdesc: String = str(pdef.get("desc", ""))
		var peff: String = str(pdef.get("effect", ""))
		var pico: String = str(pdef.get("icon", ""))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.add_theme_stylebox_override("panel", _make_card_style("wood"))
		potions_row.add_child(card)

		var cv := VBoxContainer.new()
		cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		# Top row: crisp 16-bit elixir icon + brewed status badge
		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 8)
		cv.add_child(top_r)

		var icon_bg := PanelContainer.new()
		icon_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_bg.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(6, 5))
		top_r.add_child(icon_bg)

		var icon_r := TextureRect.new()
		icon_r.texture = _get_tex(pico)
		icon_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_r.custom_minimum_size = Vector2(32.0, 32.0)
		icon_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_bg.add_child(icon_r)

		var title_col := VBoxContainer.new()
		title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		title_col.add_theme_constant_override("separation", 1)
		top_r.add_child(title_col)

		var badge_lbl: Label = PopuhovoTheme.make_label(
			"✦ Рецепт котла",
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		title_col.add_child(badge_lbl)

		var name_lbl: Label = PopuhovoTheme.make_label(
			ptitle,
			14,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true,
			false
		)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_col.add_child(name_lbl)

		var sub_lbl: Label = PopuhovoTheme.make_label(
			psub,
			12,
			Color("#5E3D1C"),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(sub_lbl)

		var desc_lbl: Label = PopuhovoTheme.make_label(
			pdesc,
			12,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cv.add_child(desc_lbl)

		var eff_panel := PanelContainer.new()
		eff_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		eff_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 5))
		cv.add_child(eff_panel)

		var eff_lbl: Label = PopuhovoTheme.make_label(
			peff,
			12,
			Color("#FFE89C"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		eff_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		eff_panel.add_child(eff_lbl)

		var brew_btn := Button.new()
		brew_btn.text = "Сварить в котле!"
		_style_button(brew_btn, true, 13, Vector2(0.0, 36.0))
		brew_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var captured_pid: String = pid
		brew_btn.pressed.connect(func() -> void: _on_brew_potion_pressed(captured_pid))
		cv.add_child(brew_btn)

		_potion_cards[pid] = {"card": card, "badge": badge_lbl, "btn": brew_btn}


# ==============================================================================
# INTERACTIVE ACTIONS & LIVE REFRESH
# ==============================================================================

func _find_blessing_def(blessing_id: String) -> Dictionary:
	for bdef: Dictionary in SPIRIT_BLESSINGS:
		if str(bdef.get("id", "")) == blessing_id:
			return bdef
	return {}


func _find_potion_def(potion_id: String) -> Dictionary:
	for pdef: Dictionary in WITCH_CONCOCTIONS:
		if str(pdef.get("id", "")) == potion_id:
			return pdef
	return {}


func _on_drink_spirit_tea_pressed() -> void:
	# Pick a fresh poetic Popuhovo Lorebook fortune without immediate repeat
	var omen_idx: int = randi() % SPIRIT_OMENS.size()
	if SPIRIT_OMENS.size() > 1 and omen_idx == _last_omen_idx:
		omen_idx = (omen_idx + 1) % SPIRIT_OMENS.size()
	_last_omen_idx = omen_idx
	_current_omen_text = SPIRIT_OMENS[omen_idx]

	# Rotate cleanly across the 3 full-day Good Spirit blessings without immediate repeat
	var bless_idx: int = randi() % SPIRIT_BLESSINGS.size()
	if SPIRIT_BLESSINGS.size() > 1 and bless_idx == _last_blessing_idx:
		bless_idx = (bless_idx + 1) % SPIRIT_BLESSINGS.size()
	_last_blessing_idx = bless_idx

	var bdef: Dictionary = SPIRIT_BLESSINGS[bless_idx]
	var bid: String = str(bdef.get("id", "wind_whisper"))
	var btitle: String = str(bdef.get("title", "Шёпот ветра"))
	var bshort: String = str(bdef.get("short_effect", ""))

	AudioSystem.play_oracle_chime()
	FluffSystem.apply_spirit_blessing(bid)

	EventBus.toast_message.emit("✦ Благословение Добрых Духов: «%s» (%s)!" % [btitle, bshort])
	_refresh_all()


func _on_brew_potion_pressed(potion_id: String) -> void:
	var pdef: Dictionary = _find_potion_def(potion_id)
	if pdef.is_empty():
		return

	FluffSystem.record_witch_potion(potion_id)

	match potion_id:
		"puhstantsiya":
			# Legendarily restores fluffiness all the way to 100%
			if FluffSystem.fluffiness < 100:
				FluffSystem.change_fluffiness(100 - FluffSystem.fluffiness)
			FluffSystem.restore_groom(40.0)
		"firefly_nectar":
			# Fills energy to 100% and charges the Crown further
			FluffSystem.restore_energy(100.0)
			FluffSystem.add_crown_progress(2)
		"marsh_lilac_balm":
			# Clears prickles, fluff stress, tiredness and restores cleanliness & grooming to 100%
			FluffSystem.restore_cleanliness(100.0)
			FluffSystem.restore_groom(100.0)
			FluffSystem.restore_energy(45.0)
			var cleared_bio: bool = FluffSystem.fluff_stress_timer > 0.0 or FluffSystem.bellyache_timer > 0.0
			FluffSystem.fluff_stress_timer = 0.0
			FluffSystem.bellyache_timer = 0.0
			if cleared_bio:
				EventBus.biology_status_changed.emit()

	AudioSystem.play_cauldron_bubble()
	AudioSystem.play_craft_done()

	var reaction: String = str(pdef.get("reaction", WITCH_GREETING_DEFAULT))
	_current_witch_speech = reaction
	var ptitle: String = str(pdef.get("title", "Зелье ведьмы"))
	EventBus.toast_message.emit("★ В котле сварено: «%s»!" % ptitle)
	_refresh_all()


func _refresh_all() -> void:
	var is_spirits: bool = (_active_tab != "witch")
	if _spirits_view != null:
		_spirits_view.visible = is_spirits
	if _witch_view != null:
		_witch_view.visible = not is_spirits

	if _tab_spirits_btn != null:
		_style_button(_tab_spirits_btn, is_spirits, 14, Vector2(260.0, 36.0))
	if _tab_witch_btn != null:
		_style_button(_tab_witch_btn, not is_spirits, 14, Vector2(260.0, 36.0))

	var brewed_count: int = 0
	for pdef: Dictionary in WITCH_CONCOCTIONS:
		var pid: String = str(pdef.get("id", ""))
		if FluffSystem.witch_potions_brewed.has(pid):
			brewed_count += 1

	if _header_meta_lbl != null:
		_header_meta_lbl.text = "✦ Чаепитий: %d · Зелий: %d/%d" % [
			FluffSystem.wigwam_tea_count,
			brewed_count,
			WITCH_CONCOCTIONS.size(),
		]

	# Refresh Spirits tab
	if _tea_count_lbl != null:
		_tea_count_lbl.text = "✦ Чаепитий в вигваме: %d" % FluffSystem.wigwam_tea_count

	var has_active: bool = FluffSystem.has_spirit_blessing()
	var active_id: String = FluffSystem.spirit_blessing_id if has_active else ""
	if has_active:
		var abdef: Dictionary = _find_blessing_def(active_id)
		if _active_blessing_title_lbl != null:
			_active_blessing_title_lbl.text = "✓ %s" % str(abdef.get("title", active_id))
			_active_blessing_title_lbl.add_theme_color_override("font_color", Color("#9CF7B6"))
		if _active_blessing_desc_lbl != null:
			_active_blessing_desc_lbl.text = str(abdef.get("short_effect", ""))
	else:
		if _active_blessing_title_lbl != null:
			_active_blessing_title_lbl.text = "Ещё не получено"
			_active_blessing_title_lbl.add_theme_color_override("font_color", Color("#FFF8E6"))
		if _active_blessing_desc_lbl != null:
			_active_blessing_desc_lbl.text = "Выпей чашку чая духов"

	if _prophecy_lbl != null and not _current_omen_text.is_empty():
		_prophecy_lbl.text = _current_omen_text

	for bdef: Dictionary in SPIRIT_BLESSINGS:
		var bid: String = str(bdef.get("id", ""))
		if not _blessing_cards.has(bid):
			continue
		var entry: Dictionary = _blessing_cards[bid] as Dictionary
		var card: PanelContainer = entry.get("card") as PanelContainer
		var badge: Label = entry.get("badge") as Label
		var is_cur: bool = has_active and active_id == bid
		if card != null:
			card.add_theme_stylebox_override("panel", _make_card_style("gold" if is_cur else "wood"))
		if badge != null:
			if is_cur:
				badge.text = "✓ АКТИВНО"
				badge.add_theme_color_override("font_color", Color("#1D6B36"))
			else:
				badge.text = "✦ Дар духов"
				badge.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)

	# Refresh Swamp Witch tab
	if _witch_brewed_lbl != null:
		_witch_brewed_lbl.text = "★ Сварено зелий: %d / %d" % [brewed_count, WITCH_CONCOCTIONS.size()]
	if _witch_speech_lbl != null:
		_witch_speech_lbl.text = _current_witch_speech

	for pdef: Dictionary in WITCH_CONCOCTIONS:
		var pid: String = str(pdef.get("id", ""))
		if not _potion_cards.has(pid):
			continue
		var pentry: Dictionary = _potion_cards[pid] as Dictionary
		var pcard: PanelContainer = pentry.get("card") as PanelContainer
		var pbadge: Label = pentry.get("badge") as Label
		var is_brewed: bool = FluffSystem.witch_potions_brewed.has(pid)
		if pcard != null:
			pcard.add_theme_stylebox_override("panel", _make_card_style("gold" if is_brewed else "wood"))
		if pbadge != null:
			if is_brewed:
				pbadge.text = "✓ Сварено в котле"
				pbadge.add_theme_color_override("font_color", Color("#1D6B36"))
			else:
				pbadge.text = "✦ Рецепт котла"
				pbadge.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
