class_name SwampMasterModal
extends Control

## Interactive Swamp Master («Хозяин Болот · Избушка на мху») Royal Storybook modal
## with 4 canonical lore tabs:
## 0: Рога и Попуховедение (antler perch + 6-chapter encyclopedia)
## 1: Корыто и Купол (giant wash tub + warm dome + wooden comb collection)
## 2: Прятки с горошком (3-round, 5-cup animated shell game)
## 3: Болотный совет (3 canonical council quests & Warm Dome aura reward)

const BASE_MODAL_SIZE: Vector2 = Vector2(960.0, 602.0)

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_IN_HALL: String = "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED: String = "res://assets/original/ui/museum_badge_locked.png"

const PARCHMENT_BACKING: Color = Color("#F6EBD4")

const TAB_TITLES: Array[String] = [
	"Рога и Попуховедение",
	"Корыто и Купол",
	"Прятки с горошком",
	"Болотный совет",
]

const LORE_CHAPTERS: Array[Dictionary] = [
	{
		"id": "origins",
		"always": true,
		"title": "I. Бессмертный хранитель",
		"teaser": "Двухсотлетний страж болот с изумрудными волосами...",
		"body": "Хозяин Болот живёт на границе Попухово уже больше двух веков. Длинные зелёные кудри, рубиновые глаза, ветвистые рога и кружка крепкого кофе — его верные спутники. Он вегетарианец, защищает малышей и ведёт летопись «Попуховедение».",
	},
	{
		"id": "antler_nests",
		"always": true,
		"title": "II. Гнёздышки в рогах",
		"teaser": "Тёплые рога — любимое место для сна маленьких попушков...",
		"body": "В ветвях его тёплых оленьих рогов постоянно дремлют два-три разноцветных попушка. Когда на болотах опускается туман, малыши забираются повыше, сворачиваются комочком между веточками и сладко посапывают под запах кофе.",
	},
	{
		"id": "warm_dome",
		"always": false,
		"hint": "Искупайся в волшебном корыте",
		"title": "III. Тёплый купол",
		"teaser": "Магический купол от дождя, града и ледяного ветра...",
		"body": "Чтобы гроза не промочила пушистую шёрстку, Хозяин Болот накрывает гнёздышки мягким Тёплым куполом. Внутри него сухо, тепло и пахнет болотным мхом — даже если снаружи бушует осенний ливень.",
	},
	{
		"id": "wooden_combs",
		"always": false,
		"hint": "Подари деревянный гребешок",
		"title": "IV. Коллекция гребешков",
		"teaser": "Резные гребешки для самых колючих трепухов...",
		"body": "От долгого бега по терновнику попушки превращаются в косматых трепухов. Чтобы бережно распутывать колтуны и репьи, Хозяин Болот вырезает из болотного корня гладкие деревянные гребешки с широкими зубьями.",
	},
	{
		"id": "pea_game",
		"always": false,
		"hint": "Выиграй раунд «Пряток с горошком»",
		"title": "V. Прятки с горошком",
		"teaser": "Любимая игра избушки с пятью перевёрнутыми чашками...",
		"body": "По вечерам у порога избушки Хозяин Болот прячет зелёный горошек под одну из пяти деревянных чашек и ловко меняет их местами. Самые зоркие малыши получают горсть сладкого горошка и орешков к ужину.",
	},
	{
		"id": "mole_burrows",
		"always": false,
		"hint": "Успокой кротиков на Болотном совете",
		"title": "VI. Жалобы кротиков",
		"teaser": "Почему лесные кротики стучатся в дверь избушки...",
		"body": "Озорные трепухи так любят мягкие норки, что нередко забираются греться к подземным кротикам и щекочут их колючками. Хозяин Болот мирит соседей мягкими мятными подстилками и учит попушков не шуметь у чужих нор.",
	},
]

const PEA_CUP_COUNT := 5
const PEA_ROUND_SWAPS: Array[int] = [4, 6, 8]
const PEA_ROUND_DURATIONS: Array[float] = [0.24, 0.18, 0.13]
const PEA_CARD_W := 130.0
const PEA_CARD_H := 162.0
const PEA_CARD_SHADER := "res://shaders/holo_cup_card.gdshader"


class HoloPeaCard extends Control:
	signal picked(cup_id: int)

	var cup_id: int = 0
	var card_phase: float = 0.0
	var is_disabled: bool = false:
		set(v):
			is_disabled = v
			mouse_default_cursor_shape = Control.CURSOR_ARROW if v else Control.CURSOR_POINTING_HAND
			if _mat != null:
				_mat.set_shader_parameter("u_disabled", 1.0 if v else 0.0)
	var is_won: bool = false:
		set(v):
			is_won = v
			if _mat != null:
				_mat.set_shader_parameter("u_won", 1.0 if v else 0.0)

	var _tex: TextureRect
	var _mat: ShaderMaterial
	var _hovered: bool = false
	var _hover_blend: float = 0.0
	var _cur_tilt: Vector2 = Vector2.ZERO
	var _target_tilt: Vector2 = Vector2.ZERO
	var _cur_ptr: Vector2 = Vector2(0.5, 0.5)
	var _clock: float = 0.0
	var _demo_override: bool = false

	func setup(id: int, tex: Texture2D, phase_val: float) -> void:
		cup_id = id
		card_phase = phase_val
		custom_minimum_size = Vector2(PEA_CARD_W, PEA_CARD_H)
		size = Vector2(PEA_CARD_W, PEA_CARD_H)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_tex = TextureRect.new()
		_tex.texture = tex
		_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists(PEA_CARD_SHADER):
			_mat = ShaderMaterial.new()
			_mat.shader = load(PEA_CARD_SHADER)
			_mat.set_shader_parameter("u_phase", card_phase)
			_mat.set_shader_parameter("u_tilt", Vector2.ZERO)
			_mat.set_shader_parameter("u_pointer", Vector2(0.5, 0.5))
			_tex.material = _mat
		add_child(_tex)

		mouse_entered.connect(func() -> void:
			_hovered = true
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			if not _demo_override:
				_target_tilt = Vector2.ZERO
		)

	func set_demo_tilt(tilt: Vector2, ptr: Vector2 = Vector2(0.5, 0.5), hover_val: float = 0.0) -> void:
		_demo_override = true
		_cur_tilt = tilt
		_target_tilt = tilt
		_cur_ptr = ptr
		_hover_blend = hover_val
		if _mat != null:
			_mat.set_shader_parameter("u_tilt", tilt)
			_mat.set_shader_parameter("u_pointer", ptr)
			_mat.set_shader_parameter("u_hover", hover_val)

	func clear_demo_tilt() -> void:
		_demo_override = false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			if size.x > 4.0 and size.y > 4.0:
				var uv := Vector2(
					clampf(mm.position.x / size.x, 0.0, 1.0),
					clampf(mm.position.y / size.y, 0.0, 1.0)
				)
				_hovered = true
				_demo_override = false
				_cur_ptr = uv
				_target_tilt = Vector2(
					clampf((uv.x - 0.5) * 1.55, -0.82, 0.82),
					clampf((uv.y - 0.5) * 1.35, -0.72, 0.72)
				)
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and not is_disabled:
				picked.emit(cup_id)
				accept_event()

	func _process(delta: float) -> void:
		if _mat == null or not is_visible_in_tree():
			return
		_clock += delta
		_mat.set_shader_parameter("u_time", _clock)
		if _demo_override:
			return
		var goal_hover := 1.0 if (_hovered and not is_disabled) else 0.0
		_hover_blend = lerpf(_hover_blend, goal_hover, minf(1.0, delta * 10.0))
		var idle_tilt := Vector2(
			sin(_clock * 1.15 + card_phase * 6.283) * 0.14,
			cos(_clock * 0.90 + card_phase * 5.10) * 0.09
		)
		var goal_tilt := _target_tilt if _hovered else idle_tilt
		_cur_tilt = _cur_tilt.lerp(goal_tilt, minf(1.0, delta * 11.0))
		_mat.set_shader_parameter("u_tilt", _cur_tilt)
		_mat.set_shader_parameter("u_pointer", _cur_ptr)
		_mat.set_shader_parameter("u_hover", _hover_blend)


class PeaGlowBeacon extends Control:
	var pulse: float = 0.0
	var _tex_rect: TextureRect

	func setup(tex: Texture2D) -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(46.0, 46.0)
		size = Vector2(46.0, 46.0)
		_tex_rect = TextureRect.new()
		_tex_rect.texture = tex
		_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tex_rect)

	func _process(delta: float) -> void:
		if visible:
			pulse += delta
			queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r1 := 23.0 + sin(pulse * 4.0) * 3.0
		draw_circle(c, r1, Color(0.42, 0.96, 0.62, 0.28))
		draw_circle(c, 15.0, Color(1.0, 0.92, 0.54, 0.36))


var _tex_cache: Dictionary = {}
var _panel: PanelContainer
var _portrait: AnimatedPopushokPortrait
var _mood_label: Label
var _hearts_label: Label
var _tab_btns: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = 0

# Tab 0: Antlers & Lore
var _perch_btn: Button
var _lore_scroll: ScrollContainer
var _lore_list_vbox: VBoxContainer

# Tab 1: Wash tub & Comb
var _tub_status_lbl: Label
var _tub_btn: Button
var _comb_card: PanelContainer
var _comb_status_lbl: Label
var _comb_btn: Button

# Tab 2: Hide-the-Pea shell game
var _pea_round: int = 1
var _pea_true_slot: int = 2
var _pea_cup_at_slot: Array[int] = [0, 1, 2, 3, 4]
var _pea_stage: String = "ready"  # "ready" | "shuffling" | "guess" | "revealed"
var _pea_stage_area: Control
var _pea_icon: PeaGlowBeacon
var _pea_cups: Array[HoloPeaCard] = []
var _pea_info_lbl: Label
var _pea_score_lbl: Label
var _pea_start_btn: Button
var _pea_is_animating: bool = false

# Tab 3: Swamp Council
var _council_scroll: ScrollContainer
var _council_progress_lbl: Label
var _mole_card: PanelContainer
var _mole_status_lbl: Label
var _mole_btn: Button
var _coffee_card: PanelContainer
var _coffee_status_lbl: Label
var _coffee_btn: Button
var _blessing_card: PanelContainer
var _blessing_status_lbl: Label
var _blessing_btn: Button


func _init() -> void:
	name = "SwampMasterModal"


func _ready() -> void:
	name = "SwampMasterModal"
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.swamp_master_requested.is_connected(open_modal):
		EventBus.swamp_master_requested.connect(open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.swamp_master_requested.is_connected(open_modal):
		EventBus.swamp_master_requested.disconnect(open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# 9-SLICE STORYBOOK STYLE HELPERS
# ==============================================================================

func _get_cached_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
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


func _make_card_style(kind: String = "wood", pad_x: float = 14.0, pad_y: float = 12.0) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_cached_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_birch_box(int(pad_x), int(pad_y))


func _make_banner_style() -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 18.0, 18.0, 14.0, 14.0, 14.0, 14.0, 8.0, 8.0)
	return PopuhovoTheme.make_wood_box(14, 8)


func _make_parchment_inset(pad_x: int = 12, pad_y: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PARCHMENT_BACKING
	sb.border_color = Color("#C9A974")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_gold_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(210.0, 40.0), done_style: bool = false) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#FFF8DE") if done_style else Color("#6B5540"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL if done_style else PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 6.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 7.0, 5.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 6.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 6.0, 6.0))


func _style_parchment_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(124.0, 38.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#6B5540"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.55))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 4.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 5.0, 5.0))


func _make_card_box(kind: String = "wood", pad_x: float = 14.0, pad_y: float = 12.0) -> PanelContainer:
	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.add_theme_stylebox_override("panel", _make_card_style(kind, pad_x, pad_y))
	return card


static func _mk_lbl(txt: String, sz: int, col: Color, bold: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	return PopuhovoTheme.make_label(txt, sz, col, align, false, bold)


func _mk_gold_btn(txt: String, sz: int, w: float, h: float) -> Button:
	var b := Button.new()
	b.text = txt
	_style_gold_button(b, sz, Vector2(w, h), false)
	b.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return b


# ==============================================================================
# LAYOUT & INPUT
# ==============================================================================

func _sync_layout() -> void:
	if _panel == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)
	if _active_tab == 2:
		call_deferred("_layout_pea_cups")


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		var mouse_pos: Vector2 = get_viewport().get_mouse_position()
		if _active_tab == 0 and _lore_scroll != null and _lore_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_lore_scroll, event, 84.0, false):
				get_viewport().set_input_as_handled()
				return
		if _active_tab == 3 and _council_scroll != null and _council_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_council_scroll, event, 84.0, false):
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				close_modal()
				get_viewport().set_input_as_handled()
				return


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
			close_modal()
			get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.name = "BackdropScrim"
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.07, 0.05, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				close_modal()
	)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.name = "SwampMasterBook"
	_panel.custom_minimum_size = BASE_MODAL_SIZE
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(24, 18))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vbox)

	# --- ROYAL HEADER BANNER ---
	var header_banner := PanelContainer.new()
	header_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_banner.add_theme_stylebox_override("panel", _make_banner_style())
	root_vbox.add_child(header_banner)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 14)
	header_banner.add_child(hdr)

	var p_slot := PopuhovoTheme.make_bust_portrait_frame(
		"swamp_master",
		PARCHMENT_BACKING,
		Color(0.32, 0.46, 0.28, 0.95),
		Vector2(120.0, 114.0),
		2,
		true
	)
	var p_frame: Control = p_slot["frame"]
	p_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(p_frame)
	_portrait = p_slot["portrait"]

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_theme_constant_override("separation", 3)
	hdr.add_child(title_box)

	var title_lbl := PopuhovoTheme.make_label(
		"Хозяин Болот · Избушка на мху",
		21,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		true
	)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(title_lbl)

	var sub_lbl := _mk_lbl(
		"Хранитель болотных троп, Тёплого купола, большого корыта и книги «Попуховедение»",
		12,
		Color("#EEDBB8")
	)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(sub_lbl)

	_mood_label = _mk_lbl("Настроение: спокойное созерцание болот", 12, Color("#A7E8B4"), true)
	_mood_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(_mood_label)

	var hearts_row := HBoxContainer.new()
	hearts_row.add_theme_constant_override("separation", 8)
	title_box.add_child(hearts_row)

	var hearts_pill := PanelContainer.new()
	hearts_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 4))
	hearts_row.add_child(hearts_pill)

	_hearts_label = _mk_lbl("Дружба: 0 / 5 ♥ · Корона: 0%", 12, Color("#FFE070"), true)
	hearts_pill.add_child(_hearts_label)

	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(close_btn, 13, Vector2(124.0, 38.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		close_modal()
	)
	hdr.add_child(close_btn)

	# --- 4-TAB STORYBOOK BAR ---
	var tab_bar := HBoxContainer.new()
	tab_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_bar.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tab_bar)
	for i in range(TAB_TITLES.size()):
		var b := Button.new()
		b.text = TAB_TITLES[i]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_button(b, 13, Vector2(160.0, 36.0))
		var idx := i
		b.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			select_tab(idx)
		)
		tab_bar.add_child(b)
		_tab_btns.append(b)

	# --- TAB CONTENT HOST ---
	var content_host := Control.new()
	content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.mouse_filter = Control.MOUSE_FILTER_PASS
	root_vbox.add_child(content_host)

	_build_tab_antlers_and_lore(content_host)
	_build_tab_tub_and_dome(content_host)
	_build_tab_pea_game(content_host)
	_build_tab_council(content_host)


func _build_tab_antlers_and_lore(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var left := _make_card_box("royal", 16.0, 14.0)
	left.custom_minimum_size = Vector2(296.0, 0.0)
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(left)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)

	lv.add_child(PopuhovoTheme.make_label("Посидеть в рогах", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var l_desc := _mk_lbl(
		"В тёплых ветвях оленьих рогов всегда гостят крошки-попушки. Можно передохнуть там пару мгновений, подремать на высоте и восстановить силы.",
		14,
		PopuhovoTheme.INK_MUTED
	)
	l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l_desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(l_desc)

	var bonus_box := PanelContainer.new()
	bonus_box.add_theme_stylebox_override("panel", _make_parchment_inset(10, 8))
	lv.add_child(bonus_box)
	var bonus_lbl := _mk_lbl("★ Эффект отдыха:\n+15 энергии · +10 пушистости", 13, Color("#245C32"), true)
	bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bonus_box.add_child(bonus_lbl)

	_perch_btn = _mk_gold_btn("Забраться в рога", 14, 240.0, 40.0)
	_perch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_perch_btn.pressed.connect(_on_perch_pressed)
	lv.add_child(_perch_btn)

	var right := _make_card_box("wood", 16.0, 14.0)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(right)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 8)
	right.add_child(rv)

	rv.add_child(PopuhovoTheme.make_label("Книга «Попуховедение» · Заметки Хозяина", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	_lore_scroll = ScrollContainer.new()
	_lore_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lore_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lore_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(_lore_scroll)

	_lore_list_vbox = VBoxContainer.new()
	_lore_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lore_list_vbox.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(_lore_scroll, _lore_list_vbox, 12)


func _build_tab_tub_and_dome(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 12)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var left := _make_card_box("royal", 16.0, 14.0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(left)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)

	lv.add_child(PopuhovoTheme.make_label("Большое корыто и Тёплый купол", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
	var d1 := _mk_lbl(
		"Если даже самые чумазые трепухи не отмываются в пруду, у избушки стоит огромное тёплое корыто с мятной пеной. После купания Хозяин укрывает малыша Тёплым куполом на 3 минуты!",
		14,
		PopuhovoTheme.INK_MUTED
	)
	d1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d1.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	d1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(d1)

	var tub_inset := PanelContainer.new()
	tub_inset.add_theme_stylebox_override("panel", _make_parchment_inset(12, 9))
	lv.add_child(tub_inset)

	_tub_status_lbl = _mk_lbl("Пушистость: 100% · Чистота: 100%", 14, Color(0.14, 0.44, 0.34), true)
	_tub_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tub_inset.add_child(_tub_status_lbl)

	_tub_btn = _mk_gold_btn("Искупаться и укрыться Куполом", 14, 300.0, 42.0)
	_tub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tub_btn.pressed.connect(_on_wash_tub_pressed)
	lv.add_child(_tub_btn)

	_comb_card = _make_card_box("wood", 16.0, 14.0)
	_comb_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_comb_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_comb_card)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 10)
	_comb_card.add_child(rv)

	rv.add_child(PopuhovoTheme.make_label("Деревянные гребешки", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))
	var d2 := _mk_lbl(
		"Хозяин Болот собирает гладкие деревянные гребешки с широкими зубьями — ими он расчёсывает малышей в рогах и диких трепухов из чащи. Подари 1 Пухогребешок для коллекции!",
		14,
		PopuhovoTheme.INK_MUTED
	)
	d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d2.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	d2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(d2)

	var comb_inset := PanelContainer.new()
	comb_inset.add_theme_stylebox_override("panel", _make_parchment_inset(12, 9))
	rv.add_child(comb_inset)

	_comb_status_lbl = _mk_lbl("В сумочке: 0 × Пухогребешок", 14, PopuhovoTheme.INK_DARK, true)
	_comb_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comb_inset.add_child(_comb_status_lbl)

	_comb_btn = _mk_gold_btn("Подарить деревянный гребешок", 14, 300.0, 42.0)
	_comb_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_comb_btn.pressed.connect(_on_gift_comb_pressed)
	rv.add_child(_comb_btn)


func _build_tab_pea_game(parent: Control) -> void:
	var outer_card := _make_card_box("wood", 14.0, 11.0)
	outer_card.visible = false
	outer_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(outer_card)
	_tab_pages.append(outer_card)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 6)
	outer_card.add_child(page)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	page.add_child(top_bar)

	top_bar.add_child(PopuhovoTheme.make_label("Прятки с горошком · Волшебные карты болот", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(sp)

	var score_pill := PanelContainer.new()
	score_pill.add_theme_stylebox_override("panel", _make_parchment_inset(10, 3))
	top_bar.add_child(score_pill)

	_pea_score_lbl = _mk_lbl("Раунд: 1 / 3 · Побед: 0", 13, Color(0.16, 0.42, 0.22), true, HORIZONTAL_ALIGNMENT_CENTER)
	score_pill.add_child(_pea_score_lbl)

	_pea_info_lbl = _mk_lbl(
		"Нажми «Начать раунд»: Хозяин спрячет горошек под одной из пяти волшебных сияющих карт!",
		13,
		PopuhovoTheme.INK_MUTED,
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_pea_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_pea_info_lbl)

	# Deep midnight-emerald velvet card table mat with antique gold trim
	var stage_card := PanelContainer.new()
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.06, 0.14, 0.11, 0.98)
	s_sb.border_color = Color(0.76, 0.60, 0.28, 0.90)
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(8)
	s_sb.set_content_margin_all(5)
	stage_card.add_theme_stylebox_override("panel", s_sb)
	stage_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(stage_card)

	_pea_stage_area = Control.new()
	_pea_stage_area.clip_contents = true
	_pea_stage_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pea_stage_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pea_stage_area.custom_minimum_size = Vector2(760.0, 204.0)
	stage_card.add_child(_pea_stage_area)

	_pea_icon = PeaGlowBeacon.new()
	var pea_tex: Texture2D = _get_cached_tex("res://assets/original/icons/pea.png")
	_pea_icon.setup(pea_tex)
	_pea_icon.visible = false
	_pea_icon.z_index = 2
	_pea_stage_area.add_child(_pea_icon)

	for i in range(PEA_CUP_COUNT):
		var tex_path := "res://assets/original/ui/pea_holo_card_%d.png" % (i + 1)
		var card_tex: Texture2D = _get_cached_tex(tex_path)
		var card := HoloPeaCard.new()
		card.z_index = 3
		card.setup(i, card_tex, float(i) * 0.21)
		card.picked.connect(_on_pea_cup_picked)
		_pea_stage_area.add_child(card)
		_pea_cups.append(card)

	var btn_row := CenterContainer.new()
	page.add_child(btn_row)
	_pea_start_btn = _mk_gold_btn("★ Начать раунд 1", 14, 244.0, 38.0)
	_pea_start_btn.pressed.connect(_start_pea_round)
	btn_row.add_child(_pea_start_btn)


func _build_tab_council(parent: Control) -> void:
	var outer_card := _make_card_box("wood", 14.0, 12.0)
	outer_card.visible = false
	outer_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(outer_card)
	_tab_pages.append(outer_card)

	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	outer_card.add_child(page)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	page.add_child(hdr)

	hdr.add_child(PopuhovoTheme.make_label("Поручения Болотного совета", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true))

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	var prog_pill := PanelContainer.new()
	prog_pill.add_theme_stylebox_override("panel", _make_parchment_inset(10, 3))
	hdr.add_child(prog_pill)

	_council_progress_lbl = _mk_lbl("Выполнено: 0 / 3", 13, Color(0.16, 0.42, 0.22), true, HORIZONTAL_ALIGNMENT_CENTER)
	prog_pill.add_child(_council_progress_lbl)

	_council_scroll = ScrollContainer.new()
	_council_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_council_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_council_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(_council_scroll)

	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(_council_scroll, rows, 12)

	# 1. Mole burrows quest
	_mole_card = _make_card_box("wood", 14.0, 10.0)
	_mole_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_child(_mole_card)
	var h1 := HBoxContainer.new()
	h1.add_theme_constant_override("separation", 12)
	_mole_card.add_child(h1)
	var v1 := VBoxContainer.new()
	v1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v1.add_theme_constant_override("separation", 2)
	h1.add_child(v1)
	v1.add_child(_mk_lbl("1. Жалобы лесных кротиков", 15, PopuhovoTheme.INK_DARK, true))
	var q1_d := _mk_lbl("Кротики просят отвадить колючих трепухов от их нор. Нужны 1× Мята и 1× Болотная пушица для мягкой подстилки снаружи.", 13, PopuhovoTheme.INK_MUTED)
	q1_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(q1_d)
	_mole_status_lbl = _mk_lbl("", 13, PopuhovoTheme.INK_DARK, true)
	_mole_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(_mole_status_lbl)
	_mole_btn = _mk_gold_btn("Успокоить кротиков", 13, 212.0, 38.0)
	_mole_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mole_btn.pressed.connect(func() -> void:
		if FluffSystem.complete_swamp_mole_peace():
			_set_expression("swamp_master_happy", "Малыш успокоил кротиков!", true)
			_refresh_all()
	)
	h1.add_child(_mole_btn)

	# 2. Strong Coffee quest
	_coffee_card = _make_card_box("wood", 14.0, 10.0)
	_coffee_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_child(_coffee_card)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 12)
	_coffee_card.add_child(h2)
	var v2 := VBoxContainer.new()
	v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v2.add_theme_constant_override("separation", 2)
	h2.add_child(v2)
	v2.add_child(_mk_lbl("2. Крепкий вегетарианский кофе", 15, PopuhovoTheme.INK_DARK, true))
	var q2_d := _mk_lbl("У Хозяина остыл бодрящий напиток! Принеси 1× Лесной орех и 1× Морошку, чтобы заварить ароматный болотный кофе.", 13, PopuhovoTheme.INK_MUTED)
	q2_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(q2_d)
	_coffee_status_lbl = _mk_lbl("", 13, PopuhovoTheme.INK_DARK, true)
	_coffee_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(_coffee_status_lbl)
	_coffee_btn = _mk_gold_btn("Сварить кофе", 13, 212.0, 38.0)
	_coffee_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coffee_btn.pressed.connect(func() -> void:
		if FluffSystem.brew_swamp_coffee_cup():
			_set_expression("swamp_master_coffee", "М-м, свежий крепкий болотный кофе!", true)
			_refresh_all()
	)
	h2.add_child(_coffee_btn)

	# 3. Blessing of the Warm Dome
	_blessing_card = _make_card_box("royal", 14.0, 10.0)
	_blessing_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_child(_blessing_card)
	var h3 := HBoxContainer.new()
	h3.add_theme_constant_override("separation", 12)
	_blessing_card.add_child(h3)
	var v3 := VBoxContainer.new()
	v3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v3.add_theme_constant_override("separation", 2)
	h3.add_child(v3)
	v3.add_child(_mk_lbl("3. Благословение «Тёплый купол»", 15, PopuhovoTheme.INK_DARK, true))
	var q3_d := _mk_lbl("Помоги кротикам, свари кофе и выиграй хотя бы 1 раунд в горошек — получишь ауру «Тёплый купол Болот» в Гардероб и +5% Короны!", 13, PopuhovoTheme.INK_MUTED)
	q3_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(q3_d)
	_blessing_status_lbl = _mk_lbl("", 13, PopuhovoTheme.INK_DARK, true)
	_blessing_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(_blessing_status_lbl)
	_blessing_btn = _mk_gold_btn("★ Принять Купол", 13, 212.0, 38.0)
	_blessing_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_blessing_btn.pressed.connect(func() -> void:
		if FluffSystem.claim_swamp_master_blessing():
			_set_expression("swamp_master_happy", "Даровано благословение «Тёплого купола»!", true)
			_refresh_all()
	)
	h3.add_child(_blessing_btn)

	PopuhovoTheme.set_scroll_children_pass(rows)


# ==============================================================================
# PUBLIC API & REFRESH
# ==============================================================================

func is_modal_open() -> bool:
	return visible


func open_modal(tab_idx: int = 0) -> void:
	var was_open := visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	AudioSystem.set_music_override("swamp_master")
	select_tab(clampi(tab_idx, 0, TAB_TITLES.size() - 1))
	_refresh_all()
	PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.set_music_override("")
	_pea_is_animating = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _set_expression(species_key: String, mood_txt: String, react: bool = false) -> void:
	if _portrait != null:
		_portrait.set_species(species_key)
		if react:
			_portrait.trigger_react(0.75)
	if _mood_label != null and not mood_txt.is_empty():
		_mood_label.text = mood_txt


func _sync_portrait_for_tab() -> void:
	match _active_tab:
		0:
			_set_expression("swamp_master", "Настроение: тихий шелест мха и рожек")
		1:
			_set_expression("swamp_master_happy", "Настроение: радость от тёплого корыта и гребешков")
		2:
			_set_expression("swamp_master_mischief", "Настроение: озорная игра в прятки с горошком!")
		3:
			if FluffSystem.swamp_blessing_done:
				_set_expression("swamp_master_happy", "Настроение: счастлив и оберегает Тёплым куполом!")
			else:
				_set_expression("swamp_master_coffee", "Настроение: неспешные дела Болотного совета за кофе")


func select_tab(idx: int) -> void:
	_active_tab = clampi(idx, 0, _tab_pages.size() - 1)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
		if i == _active_tab:
			_style_gold_button(_tab_btns[i], 13, Vector2(160.0, 36.0), false)
		else:
			_style_parchment_button(_tab_btns[i], 13, Vector2(160.0, 36.0))
	_sync_portrait_for_tab()
	if _active_tab == 2:
		call_deferred("_layout_pea_cups")
	_refresh_all()


func _refresh_all() -> void:
	if not is_inside_tree():
		return
	var hearts := FluffSystem.get_villager_hearts("swamp_master")
	_hearts_label.text = "Дружба: %d / 5 ♥ · Корона: %d%%" % [hearts, FluffSystem.crown_progress]

	for ch in _lore_list_vbox.get_children():
		_lore_list_vbox.remove_child(ch)
		ch.queue_free()
	for entry in LORE_CHAPTERS:
		var cid := str(entry["id"])
		var unlocked := bool(entry.get("always", false)) or FluffSystem.swamp_lore_unlocked.has(cid)
		var card := _make_card_box("gold" if unlocked else "wood", 13.0, 10.0)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 8)
		cv.add_child(top_r)

		var hdr_l := _mk_lbl(str(entry["title"]), 14, PopuhovoTheme.INK_DARK, true)
		hdr_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top_r.add_child(hdr_l)

		var badge_pill := PanelContainer.new()
		badge_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var bp_sb := StyleBoxFlat.new()
		bp_sb.bg_color = Color("#24683C") if unlocked else Color("#DFD1B4")
		bp_sb.border_color = Color("#E8C050") if unlocked else Color("#A8926E")
		bp_sb.set_border_width_all(1)
		bp_sb.set_corner_radius_all(4)
		bp_sb.content_margin_left = 7
		bp_sb.content_margin_right = 7
		bp_sb.content_margin_top = 1
		bp_sb.content_margin_bottom = 1
		badge_pill.add_theme_stylebox_override("panel", bp_sb)
		top_r.add_child(badge_pill)

		var badge_txt := "✓ Открыто" if unlocked else ("◆ %s" % str(entry.get("hint", "")))
		var badge_lbl := _mk_lbl(badge_txt, 11, Color("#FFF9DF") if unlocked else PopuhovoTheme.INK_MUTED, true, HORIZONTAL_ALIGNMENT_CENTER)
		badge_pill.add_child(badge_lbl)

		var body_txt := str(entry["body"]) if unlocked else str(entry["teaser"])
		var bl := _mk_lbl(body_txt, 13, PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(bl)
		_lore_list_vbox.add_child(card)
	PopuhovoTheme.set_scroll_children_pass(_lore_list_vbox)

	var dome_str := "Тёплый купол активен ✦" if FluffSystem.is_swamp_dome_active() else "Купол пока спит"
	_tub_status_lbl.text = "Пушистость: %d%% · Чистота: %d%%\n%s" % [
		FluffSystem.fluffiness,
		int(round(FluffSystem.cleanliness)),
		dome_str,
	]
	var combs := FluffSystem.get_item_count("fluff_comb")
	if FluffSystem.swamp_comb_gifted:
		_comb_card.add_theme_stylebox_override("panel", _make_card_style("gold", 16.0, 14.0))
		_comb_status_lbl.text = "✓ Деревянный гребешок уже украшает полку избушки!"
		_style_gold_button(_comb_btn, 14, Vector2(300.0, 42.0), true)
		_comb_btn.text = "✓ В коллекции"
		_comb_btn.disabled = true
	else:
		_comb_card.add_theme_stylebox_override("panel", _make_card_style("wood", 16.0, 14.0))
		_comb_status_lbl.text = "В сумочке: %d × Пухогребешок" % combs
		_style_gold_button(_comb_btn, 14, Vector2(300.0, 42.0), false)
		_comb_btn.text = "Подарить деревянный гребешок"
		_comb_btn.disabled = combs < 1

	_pea_score_lbl.text = "Раунд: %d / 3 · Побед: %d" % [_pea_round, FluffSystem.swamp_pea_wins]
	if _pea_stage == "ready":
		_pea_start_btn.text = "★ Начать раунд %d" % _pea_round
		_pea_start_btn.disabled = false

	var prog := FluffSystem.get_swamp_council_progress()
	_council_progress_lbl.text = "Выполнено: %d / %d" % [int(prog["done"]), int(prog["total"])]

	var mint_n := FluffSystem.get_item_count("mint")
	var cotton_n := FluffSystem.get_item_count("bog_cotton")
	if FluffSystem.swamp_council_moles_done:
		_mole_card.add_theme_stylebox_override("panel", _make_card_style("gold", 14.0, 10.0))
		_mole_status_lbl.text = "✓ Кротики успокоены — норы укрыты мятой и пушицей!"
		_style_gold_button(_mole_btn, 13, Vector2(212.0, 38.0), true)
		_mole_btn.text = "✓ Выполнено"
		_mole_btn.disabled = true
	else:
		_mole_card.add_theme_stylebox_override("panel", _make_card_style("wood", 14.0, 10.0))
		_mole_status_lbl.text = "Мята: %d/1 · Болотная пушица: %d/1" % [mint_n, cotton_n]
		_style_gold_button(_mole_btn, 13, Vector2(212.0, 38.0), false)
		_mole_btn.text = "Успокоить кротиков"
		_mole_btn.disabled = mint_n < 1 or cotton_n < 1

	var nut_n := FluffSystem.get_item_count("hazelnut")
	var cloud_n := FluffSystem.get_item_count("cloudberry")
	if FluffSystem.swamp_council_coffee_done:
		_coffee_card.add_theme_stylebox_override("panel", _make_card_style("gold", 14.0, 10.0))
		_coffee_status_lbl.text = "✓ Крепкий болотный кофе дымится в любимой кружке!"
		_style_gold_button(_coffee_btn, 13, Vector2(212.0, 38.0), true)
		_coffee_btn.text = "✓ Выполнено"
		_coffee_btn.disabled = true
	else:
		_coffee_card.add_theme_stylebox_override("panel", _make_card_style("wood", 14.0, 10.0))
		_coffee_status_lbl.text = "Лесной орех: %d/1 · Морошка: %d/1" % [nut_n, cloud_n]
		_style_gold_button(_coffee_btn, 13, Vector2(212.0, 38.0), false)
		_coffee_btn.text = "Сварить кофе"
		_coffee_btn.disabled = nut_n < 1 or cloud_n < 1

	if FluffSystem.swamp_blessing_done:
		_blessing_card.add_theme_stylebox_override("panel", _make_card_style("gold", 14.0, 10.0))
		_blessing_status_lbl.text = "✓ Благословение получено! Аура «Тёплый купол Болот» в гардеробе."
		_style_gold_button(_blessing_btn, 13, Vector2(212.0, 38.0), true)
		_blessing_btn.text = "✓ Получено"
		_blessing_btn.disabled = true
	else:
		_blessing_card.add_theme_stylebox_override("panel", _make_card_style("royal", 14.0, 10.0))
		var ready_b := FluffSystem.swamp_council_moles_done and FluffSystem.swamp_council_coffee_done and FluffSystem.swamp_pea_wins >= 1
		_blessing_status_lbl.text = "Условия: Кротики (%s) · Кофе (%s) · Прятки с горошком (%s)" % [
			"✓" if FluffSystem.swamp_council_moles_done else "✗",
			"✓" if FluffSystem.swamp_council_coffee_done else "✗",
			"✓" if FluffSystem.swamp_pea_wins >= 1 else "✗",
		]
		_style_gold_button(_blessing_btn, 13, Vector2(212.0, 38.0), false)
		_blessing_btn.text = "★ Принять Купол"
		_blessing_btn.disabled = not ready_b

	call_deferred("_layout_pea_cups")


func _slot_pos(slot_idx: int) -> Vector2:
	var w := _pea_stage_area.size.x
	if w < 100.0:
		w = 820.0
	var h := _pea_stage_area.size.y
	if h < 80.0:
		h = 204.0
	var gap := 18.0
	var total_w := PEA_CUP_COUNT * PEA_CARD_W + (PEA_CUP_COUNT - 1) * gap
	var start_x := maxf(12.0, (w - total_w) * 0.5)
	var x := start_x + float(slot_idx) * (PEA_CARD_W + gap)
	var y := maxf(28.0, (h - PEA_CARD_H) * 0.5 + 8.0)
	return Vector2(x, y)


func _layout_pea_cups() -> void:
	if _pea_cups.size() != PEA_CUP_COUNT or _pea_is_animating:
		return
	for slot in range(PEA_CUP_COUNT):
		var cid := _pea_cup_at_slot[slot]
		_pea_cups[cid].position = _slot_pos(slot)
	var true_p := _slot_pos(_pea_true_slot)
	_pea_icon.position = true_p + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 52.0)


func _on_perch_pressed() -> void:
	close_modal()
	EventBus.swamp_master_perch_requested.emit()


func _on_wash_tub_pressed() -> void:
	FluffSystem.activate_swamp_wash_tub_and_dome()
	AudioSystem.play_wash_splash()
	_set_expression("swamp_master_happy", "Чистая шёрстка и Тёплый купол готовы!", true)
	_refresh_all()


func _on_gift_comb_pressed() -> void:
	if FluffSystem.gift_swamp_wooden_comb():
		AudioSystem.play_celebrate_chord()
		_set_expression("swamp_master_happy", "Новый деревянный гребешок — на почётную полку!", true)
		_refresh_all()


func _start_pea_round() -> void:
	if _pea_is_animating:
		return
	_pea_is_animating = true
	_pea_start_btn.disabled = true
	_pea_stage = "shuffling"
	_pea_cup_at_slot = [0, 1, 2, 3, 4]
	_pea_true_slot = randi() % PEA_CUP_COUNT
	_layout_pea_cups()

	for c: HoloPeaCard in _pea_cups:
		c.is_disabled = true
		c.is_won = false
		c.clear_demo_tilt()

	var true_cid := _pea_cup_at_slot[_pea_true_slot]
	var reveal_p := _slot_pos(_pea_true_slot)
	_pea_icon.position = reveal_p + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 52.0)
	_pea_icon.visible = true
	_pea_info_lbl.text = "Раунд %d: смотри внимательно, под какой картой спрятан горошек!" % _pea_round

	var tw_lift := create_tween()
	tw_lift.tween_property(_pea_cups[true_cid], "position:y", reveal_p.y - 26.0, 0.28).set_trans(Tween.TRANS_SINE)
	await tw_lift.finished
	if not visible or not is_instance_valid(self):
		_pea_is_animating = false
		return
	await get_tree().create_timer(0.55).timeout
	if not visible or not is_instance_valid(self):
		_pea_is_animating = false
		return

	var tw_drop := create_tween()
	tw_drop.tween_property(_pea_cups[true_cid], "position:y", reveal_p.y, 0.22).set_trans(Tween.TRANS_SINE)
	await tw_drop.finished
	if not visible or not is_instance_valid(self):
		_pea_is_animating = false
		return
	_pea_icon.visible = false
	_pea_info_lbl.text = "Перемешиваем карты..."

	var r_idx := clampi(_pea_round - 1, 0, 2)
	var swaps := PEA_ROUND_SWAPS[r_idx]
	var step_sec := PEA_ROUND_DURATIONS[r_idx]
	for _s in range(swaps):
		var a := randi() % PEA_CUP_COUNT
		var b := (a + 1 + randi() % (PEA_CUP_COUNT - 1)) % PEA_CUP_COUNT
		var cid_a := _pea_cup_at_slot[a]
		var cid_b := _pea_cup_at_slot[b]
		_pea_cup_at_slot[a] = cid_b
		_pea_cup_at_slot[b] = cid_a
		if _pea_true_slot == a:
			_pea_true_slot = b
		elif _pea_true_slot == b:
			_pea_true_slot = a

		var pa := _slot_pos(a)
		var pb := _slot_pos(b)
		var tw_sw := create_tween().set_parallel(true)
		tw_sw.tween_property(_pea_cups[cid_a], "position", pb + Vector2(0.0, -10.0), step_sec * 0.5)
		tw_sw.tween_property(_pea_cups[cid_b], "position", pa + Vector2(0.0, 10.0), step_sec * 0.5)
		await tw_sw.finished
		if not visible or not is_instance_valid(self):
			_pea_is_animating = false
			return
		var tw_st := create_tween().set_parallel(true)
		tw_st.tween_property(_pea_cups[cid_a], "position", pb, step_sec * 0.5)
		tw_st.tween_property(_pea_cups[cid_b], "position", pa, step_sec * 0.5)
		await tw_st.finished
		if not visible or not is_instance_valid(self):
			_pea_is_animating = false
			return

	_pea_is_animating = false
	_pea_stage = "guess"
	for c: HoloPeaCard in _pea_cups:
		c.is_disabled = false
	_pea_info_lbl.text = "Угадай, под какой картой сейчас спрятан зелёный горошек!"


func _on_pea_cup_picked(cup_id: int) -> void:
	if _pea_stage != "guess" or _pea_is_animating:
		return
	_pea_stage = "revealed"
	for c: HoloPeaCard in _pea_cups:
		c.is_disabled = true

	var picked_slot := _pea_cup_at_slot.find(cup_id)
	var true_cid := _pea_cup_at_slot[_pea_true_slot]
	var true_pos := _slot_pos(_pea_true_slot)
	_pea_icon.position = true_pos + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 52.0)
	_pea_icon.visible = true
	_pea_cups[true_cid].is_won = (picked_slot == _pea_true_slot)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(_pea_cups[true_cid], "position:y", true_pos.y - 26.0, 0.25)
	if picked_slot >= 0 and cup_id != true_cid:
		tw.tween_property(_pea_cups[cup_id], "position:y", _slot_pos(picked_slot).y - 20.0, 0.25)

	if picked_slot == _pea_true_slot:
		FluffSystem.record_swamp_pea_win(_pea_round)
		AudioSystem.play_celebrate_chord()
		_set_expression("swamp_master_happy", "Попался! Горошек найден!", true)
		if _pea_round < 3:
			_pea_info_lbl.text = "★ Верно! Горошек нашёлся! Готов к раунду %d?" % (_pea_round + 1)
			_pea_round += 1
			_pea_start_btn.text = "★ Раунд %d" % _pea_round
		else:
			_pea_info_lbl.text = "★ Блестяще! Ты прошёл все 3 раунда игры «Прятки с горошком»!"
			_pea_round = 1
			_pea_start_btn.text = "★ Сыграть ещё раз"
	else:
		_pea_info_lbl.text = "Ой, горошек хитро перекатился под карту %d! Попробуй ещё разок!" % (true_cid + 1)
		_pea_start_btn.text = "★ Повторить раунд %d" % _pea_round

	_pea_start_btn.disabled = false
	_pea_stage = "ready"
	_pea_score_lbl.text = "Раунд: %d / 3 · Побед: %d" % [_pea_round, FluffSystem.swamp_pea_wins]
