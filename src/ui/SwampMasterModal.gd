class_name SwampMasterModal
extends Control

## Interactive Swamp Master (Хозяин Болот) modal with 4 canonical lore tabs:
## 0: Рога и Попуховедение (antler perch + 6-chapter encyclopedia)
## 1: Корыто и Купол (giant wash tub + warm dome + wooden comb collection)
## 2: Прятки с горошком (3-round, 5-cup animated shell game)
## 3: Болотный совет (3 canonical council quests & Warm Dome aura reward)

const TAB_TITLES: Array[String] = [
	"🦌 Рога и Попуховедение",
	"🫧 Корыто и Купол",
	"🫛 Прятки с горошком",
	"⚖️ Болотный совет",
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
const PEA_CARD_W := 138.0
const PEA_CARD_H := 174.0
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
		custom_minimum_size = Vector2(48.0, 48.0)
		size = Vector2(48.0, 48.0)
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
		var r1 := 24.0 + sin(pulse * 4.0) * 3.0
		draw_circle(c, r1, Color(0.42, 0.96, 0.62, 0.28))
		draw_circle(c, 15.0, Color(1.0, 0.92, 0.54, 0.36))

var _panel: PanelContainer
var _portrait: AnimatedPopushokPortrait
var _mood_label: Label
var _hearts_label: Label
var _tab_btns: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = 0

# Tab 0: Antlers & Lore
var _perch_btn: Button
var _lore_list_vbox: VBoxContainer

# Tab 1: Wash tub & Comb
var _tub_status_lbl: Label
var _tub_btn: Button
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
var _council_progress_lbl: Label
var _mole_status_lbl: Label
var _mole_btn: Button
var _coffee_status_lbl: Label
var _coffee_btn: Button
var _blessing_status_lbl: Label
var _blessing_btn: Button


func _ready() -> void:
	name = "SwampMasterModal"
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	EventBus.swamp_master_requested.connect(open_modal)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close_modal()
			get_viewport().set_input_as_handled()


static func _mk_lbl(txt: String, sz: int, col: Color, bold: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	return PopuhovoTheme.make_label(txt, sz, col, align, false, bold)


static func _mk_btn(txt: String, sz: int, w: float, h: float) -> Button:
	return PopuhovoTheme.make_button(txt, "", sz, Vector2(w, h), 28, false)


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.08, 0.06, 0.66)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(1010.0, 672.0)
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(root_vbox)

	# --- HEADER ---
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 14)
	root_vbox.add_child(hdr)

	var p_slot := PopuhovoTheme.make_bust_portrait_frame(
		"swamp_master",
		Color(0.86, 0.92, 0.82, 0.95),
		Color(0.32, 0.46, 0.28, 0.95),
		Vector2(144.0, 140.0),
		2,
		true
	)
	var p_frame: Control = p_slot["frame"]
	hdr.add_child(p_frame)
	_portrait = p_slot["portrait"]

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 4)
	hdr.add_child(title_box)

	var title_lbl := PopuhovoTheme.make_label("Хозяин Болот · Избушка на мху", 24, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(title_lbl)
	var sub_lbl := _mk_lbl("Хранитель болотных троп, Тёплого купола, большого корыта и книги «Попуховедение»", 14, PopuhovoTheme.INK_MUTED)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(sub_lbl)
	_mood_label = _mk_lbl("Настроение: спокойное созерцание болот", 14, Color(0.20, 0.44, 0.26), true)
	_mood_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(_mood_label)
	_hearts_label = _mk_lbl("Дружба: 0 / 5 ♥", 15, Color("#8c2a3a"), true)
	title_box.add_child(_hearts_label)

	var close_btn := _mk_btn("✕ [Esc]", 15, 124.0, 42.0)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# --- TAB BAR ---
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tab_bar)
	for i in range(TAB_TITLES.size()):
		var b := _mk_btn(TAB_TITLES[i], 13, 224.0, 40.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		b.pressed.connect(func() -> void: select_tab(idx))
		tab_bar.add_child(b)
		_tab_btns.append(b)

	# --- TAB CONTENT CONTAINER ---
	var content_wrap := PanelContainer.new()
	content_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(0.96, 0.92, 0.80, 0.92)
	c_sb.border_color = Color(0.46, 0.34, 0.22, 0.55)
	c_sb.set_border_width_all(2)
	c_sb.set_corner_radius_all(8)
	c_sb.set_content_margin_all(12)
	content_wrap.add_theme_stylebox_override("panel", c_sb)
	root_vbox.add_child(content_wrap)

	_build_tab_antlers_and_lore(content_wrap)
	_build_tab_tub_and_dome(content_wrap)
	_build_tab_pea_game(content_wrap)
	_build_tab_council(content_wrap)


func _make_card_box(bg_col: Color = Color(1.0, 0.98, 0.91, 0.96)) -> PanelContainer:
	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = Color(0.44, 0.36, 0.22, 0.52)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(11)
	card.add_theme_stylebox_override("panel", sb)
	return card


func _build_tab_antlers_and_lore(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var left := _make_card_box(Color(0.92, 0.96, 0.88, 0.96))
	left.custom_minimum_size = Vector2(310.0, 0.0)
	page.add_child(left)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)
	lv.add_child(_mk_lbl("🦌 Посидеть в рогах", 20, PopuhovoTheme.INK_DARK, true))
	var l_desc := _mk_lbl(
		"В тёплых ветвях оленьих рогов всегда гостят крошки-попушки. Можно передохнуть там пару мгновений, подремать на высоте и восстановить силы (+15 энергии, +10 пушистости).",
		15,
		PopuhovoTheme.INK_MUTED
	)
	l_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l_desc.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	l_desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(l_desc)

	_perch_btn = _mk_btn("🦌 Забраться в рога", 16, 260.0, 44.0)
	_perch_btn.pressed.connect(_on_perch_pressed)
	lv.add_child(_perch_btn)

	var right := _make_card_box()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(right)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right.add_child(rv)
	rv.add_child(_mk_lbl("📖 Книга «Попуховедение» (заметки Хозяина)", 19, PopuhovoTheme.INK_DARK, true))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(scroll)

	_lore_list_vbox = VBoxContainer.new()
	_lore_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lore_list_vbox.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(scroll, _lore_list_vbox, 10)


func _build_tab_tub_and_dome(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 14)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var left := _make_card_box(Color(0.91, 0.96, 0.95, 0.96))
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(left)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)
	lv.add_child(_mk_lbl("🫧 Большое корыто и Тёплый купол", 20, PopuhovoTheme.INK_DARK, true))
	var d1 := _mk_lbl(
		"Если даже самые чумазые трепухи не отмываются в пруду, у избушки стоит огромное тёплое корыто с мятной пеной. После купания Хозяин укрывает малыша Тёплым куполом на 3 минуты!",
		15,
		PopuhovoTheme.INK_MUTED
	)
	d1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d1.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	d1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(d1)

	_tub_status_lbl = _mk_lbl("Пушистость: 100% · Чистота: 100%", 15, Color(0.14, 0.44, 0.34), true)
	_tub_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.add_child(_tub_status_lbl)

	_tub_btn = _mk_btn("🫧 Искупаться и укрыться Куполом", 16, 360.0, 44.0)
	_tub_btn.pressed.connect(_on_wash_tub_pressed)
	lv.add_child(_tub_btn)

	var right := _make_card_box(Color(0.98, 0.94, 0.87, 0.96))
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(right)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	right.add_child(rv)
	rv.add_child(_mk_lbl("🪵 Деревянные гребешки", 20, PopuhovoTheme.INK_DARK, true))
	var d2 := _mk_lbl(
		"Хозяин Болот собирает гладкие деревянные гребешки с широкими зубьями — ими он расчёсывает малышей в рогах и диких трепухов из чащи. Подари 1 Пухогребешок для коллекции!",
		15,
		PopuhovoTheme.INK_MUTED
	)
	d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d2.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	d2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(d2)

	_comb_status_lbl = _mk_lbl("В сумочке: 0 × Пухогребешок", 15, PopuhovoTheme.INK_DARK, true)
	_comb_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_comb_status_lbl)

	_comb_btn = _mk_btn("🪵 Подарить деревянный гребешок", 15, 340.0, 44.0)
	_comb_btn.pressed.connect(_on_gift_comb_pressed)
	rv.add_child(_comb_btn)


func _build_tab_pea_game(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 6)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	page.add_child(top_bar)
	top_bar.add_child(_mk_lbl("🫛 Прятки с горошком · Волшебные карты болот", 20, PopuhovoTheme.INK_DARK, true))
	_pea_score_lbl = _mk_lbl("Раунд: 1 / 3 · Побед: 0", 16, Color(0.18, 0.45, 0.24), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_pea_score_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_pea_score_lbl)

	_pea_info_lbl = _mk_lbl(
		"Нажми «Начать раунд»: Хозяин спрячет горошек под одной из пяти голографических карт!",
		14,
		PopuhovoTheme.INK_MUTED,
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_pea_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_pea_info_lbl)

	# Deep midnight-emerald velvet card table mat with antique gold border
	var stage_card := PanelContainer.new()
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.06, 0.14, 0.11, 0.98)
	s_sb.border_color = Color(0.76, 0.60, 0.28, 0.88)
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(10)
	s_sb.set_content_margin_all(6)
	stage_card.add_theme_stylebox_override("panel", s_sb)
	stage_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(stage_card)

	_pea_stage_area = Control.new()
	_pea_stage_area.clip_contents = true
	_pea_stage_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pea_stage_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pea_stage_area.custom_minimum_size = Vector2(820.0, 224.0)
	stage_card.add_child(_pea_stage_area)

	_pea_icon = PeaGlowBeacon.new()
	var pea_tex: Texture2D = load("res://assets/original/icons/pea.png") if ResourceLoader.exists("res://assets/original/icons/pea.png") else null
	_pea_icon.setup(pea_tex)
	_pea_icon.visible = false
	_pea_icon.z_index = 2
	_pea_stage_area.add_child(_pea_icon)

	for i in range(PEA_CUP_COUNT):
		var tex_path := "res://assets/original/ui/pea_holo_card_%d.png" % (i + 1)
		var card_tex: Texture2D = load(tex_path) if ResourceLoader.exists(tex_path) else null
		var card := HoloPeaCard.new()
		card.z_index = 3
		card.setup(i, card_tex, float(i) * 0.21)
		card.picked.connect(_on_pea_cup_picked)
		_pea_stage_area.add_child(card)
		_pea_cups.append(card)

	var btn_row := CenterContainer.new()
	page.add_child(btn_row)
	_pea_start_btn = _mk_btn("🫛 Начать раунд 1", 16, 260.0, 40.0)
	_pea_start_btn.pressed.connect(_start_pea_round)
	btn_row.add_child(_pea_start_btn)


func _build_tab_council(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 10)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var hdr := HBoxContainer.new()
	page.add_child(hdr)
	hdr.add_child(_mk_lbl("⚖️ Поручения Болотного совета", 20, PopuhovoTheme.INK_DARK, true))
	_council_progress_lbl = _mk_lbl("Выполнено: 0 / 3", 16, Color(0.18, 0.45, 0.24), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_council_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_council_progress_lbl)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 7)
	rows.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(rows)

	# 1. Mole burrows quest
	var c1 := _make_card_box()
	rows.add_child(c1)
	var h1 := HBoxContainer.new()
	h1.add_theme_constant_override("separation", 12)
	c1.add_child(h1)
	var v1 := VBoxContainer.new()
	v1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h1.add_child(v1)
	v1.add_child(_mk_lbl("1. Жалобы лесных кротиков", 17, PopuhovoTheme.INK_DARK, true))
	var q1_d := _mk_lbl("Кротики просят отвадить колючих трепухов от их нор. Нужны 1× Мята и 1× Болотная пушица для мягкой подстилки снаружи.", 14, PopuhovoTheme.INK_MUTED)
	q1_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(q1_d)
	_mole_status_lbl = _mk_lbl("", 14, PopuhovoTheme.INK_DARK, true)
	_mole_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(_mole_status_lbl)
	_mole_btn = _mk_btn("🌿 Успокоить кротиков", 14, 236.0, 42.0)
	_mole_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mole_btn.pressed.connect(func() -> void:
		if FluffSystem.complete_swamp_mole_peace():
			_set_expression("swamp_master_happy", "Малыш успокоил кротиков!", true)
			_refresh_all()
	)
	h1.add_child(_mole_btn)

	# 2. Strong Coffee quest
	var c2 := _make_card_box()
	rows.add_child(c2)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 12)
	c2.add_child(h2)
	var v2 := VBoxContainer.new()
	v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h2.add_child(v2)
	v2.add_child(_mk_lbl("2. Крепкий вегетарианский кофе", 17, PopuhovoTheme.INK_DARK, true))
	var q2_d := _mk_lbl("У Хозяина остыл бодрящий напиток! Принеси 1× Лесной орех и 1× Морошку, чтобы заварить ароматный болотный кофе.", 14, PopuhovoTheme.INK_MUTED)
	q2_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(q2_d)
	_coffee_status_lbl = _mk_lbl("", 14, PopuhovoTheme.INK_DARK, true)
	_coffee_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(_coffee_status_lbl)
	_coffee_btn = _mk_btn("☕ Сварить кофе", 14, 236.0, 42.0)
	_coffee_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coffee_btn.pressed.connect(func() -> void:
		if FluffSystem.brew_swamp_coffee_cup():
			_set_expression("swamp_master_coffee", "М-м, свежий крепкий болотный кофе!", true)
			_refresh_all()
	)
	h2.add_child(_coffee_btn)

	# 3. Blessing of the Warm Dome
	var c3 := _make_card_box(Color(0.92, 0.97, 0.89, 0.96))
	rows.add_child(c3)
	var h3 := HBoxContainer.new()
	h3.add_theme_constant_override("separation", 12)
	c3.add_child(h3)
	var v3 := VBoxContainer.new()
	v3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h3.add_child(v3)
	v3.add_child(_mk_lbl("3. Благословение «Тёплый купол»", 17, PopuhovoTheme.INK_DARK, true))
	var q3_d := _mk_lbl("Помоги кротикам, свари кофе и выиграй хотя бы 1 раунд в горошек — получишь ауру «Тёплый купол Болот» в Гардероб и +5% Короны!", 14, PopuhovoTheme.INK_MUTED)
	q3_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(q3_d)
	_blessing_status_lbl = _mk_lbl("", 14, PopuhovoTheme.INK_DARK, true)
	_blessing_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(_blessing_status_lbl)
	_blessing_btn = _mk_btn("✨ Принять Купол", 14, 236.0, 42.0)
	_blessing_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_blessing_btn.pressed.connect(func() -> void:
		if FluffSystem.claim_swamp_master_blessing():
			_set_expression("swamp_master_happy", "Даровано благословение «Тёплого купола»!", true)
			_refresh_all()
	)
	h3.add_child(_blessing_btn)


func open_modal(tab_idx: int = 0) -> void:
	visible = true
	select_tab(clampi(tab_idx, 0, TAB_TITLES.size() - 1))
	_refresh_all()
	PopuhovoTheme.sync_modal_lock(get_parent())


func close_modal() -> void:
	if not visible:
		return
	visible = false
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
		_tab_btns[i].modulate = Color(1.06, 0.98, 0.78, 1.0) if i == _active_tab else Color(0.84, 0.80, 0.74, 1.0)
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
		ch.queue_free()
	for entry in LORE_CHAPTERS:
		var cid := str(entry["id"])
		var unlocked := bool(entry.get("always", false)) or FluffSystem.swamp_lore_unlocked.has(cid)
		var card := _make_card_box(Color(1.0, 0.98, 0.92, 0.95) if unlocked else Color(0.90, 0.87, 0.79, 0.85))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)
		var badge := "✅ Открыто" if unlocked else ("🔒 %s" % str(entry.get("hint", "")))
		var hdr_l := _mk_lbl("%s  [%s]" % [str(entry["title"]), badge], 15, PopuhovoTheme.INK_DARK, true)
		hdr_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(hdr_l)
		var body_txt := str(entry["body"]) if unlocked else str(entry["teaser"])
		var bl := _mk_lbl(body_txt, 14, PopuhovoTheme.INK_MUTED)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(bl)
		_lore_list_vbox.add_child(card)

	var dome_str := "Тёплый купол активен ✨" if FluffSystem.is_swamp_dome_active() else "Купол пока спит"
	_tub_status_lbl.text = "Пушистость: %d%% · Чистота: %d%% · %s" % [
		FluffSystem.fluffiness,
		int(round(FluffSystem.cleanliness)),
		dome_str,
	]
	var combs := FluffSystem.get_item_count("fluff_comb")
	if FluffSystem.swamp_comb_gifted:
		_comb_status_lbl.text = "✓ Деревянный гребешок уже украшает полку избушки!"
		_comb_btn.text = "✓ В коллекции"
		_comb_btn.disabled = true
	else:
		_comb_status_lbl.text = "В сумочке: %d × Пухогребешок" % combs
		_comb_btn.text = "🪵 Подарить деревянный гребешок"
		_comb_btn.disabled = combs < 1

	_pea_score_lbl.text = "Раунд: %d / 3 · Побед: %d" % [_pea_round, FluffSystem.swamp_pea_wins]
	if _pea_stage == "ready":
		_pea_start_btn.text = "🫛 Начать раунд %d" % _pea_round
		_pea_start_btn.disabled = false

	var prog := FluffSystem.get_swamp_council_progress()
	_council_progress_lbl.text = "Выполнено: %d / %d" % [int(prog["done"]), int(prog["total"])]

	var mint_n := FluffSystem.get_item_count("mint")
	var cotton_n := FluffSystem.get_item_count("bog_cotton")
	if FluffSystem.swamp_council_moles_done:
		_mole_status_lbl.text = "✓ Кротики успокоены — норы укрыты мятой и пушицей!"
		_mole_btn.text = "✓ Выполнено"
		_mole_btn.disabled = true
	else:
		_mole_status_lbl.text = "Мята: %d/1 · Болотная пушица: %d/1" % [mint_n, cotton_n]
		_mole_btn.text = "🌿 Успокоить кротиков"
		_mole_btn.disabled = mint_n < 1 or cotton_n < 1

	var nut_n := FluffSystem.get_item_count("hazelnut")
	var cloud_n := FluffSystem.get_item_count("cloudberry")
	if FluffSystem.swamp_council_coffee_done:
		_coffee_status_lbl.text = "✓ Крепкий болотный кофе дымится в любимой кружке!"
		_coffee_btn.text = "✓ Выполнено"
		_coffee_btn.disabled = true
	else:
		_coffee_status_lbl.text = "Лесной орех: %d/1 · Морошка: %d/1" % [nut_n, cloud_n]
		_coffee_btn.text = "☕ Сварить кофе"
		_coffee_btn.disabled = nut_n < 1 or cloud_n < 1

	if FluffSystem.swamp_blessing_done:
		_blessing_status_lbl.text = "✓ Благословение получено! Аура «Тёплый купол Болот» в гардеробе."
		_blessing_btn.text = "✓ Получено"
		_blessing_btn.disabled = true
	else:
		var ready_b := FluffSystem.swamp_council_moles_done and FluffSystem.swamp_council_coffee_done and FluffSystem.swamp_pea_wins >= 1
		_blessing_status_lbl.text = "Условия: Кротики (%s) · Кофе (%s) · Прятки с горошком (%s)" % [
			"✓" if FluffSystem.swamp_council_moles_done else "✗",
			"✓" if FluffSystem.swamp_council_coffee_done else "✗",
			"✓" if FluffSystem.swamp_pea_wins >= 1 else "✗",
		]
		_blessing_btn.text = "✨ Принять Купол"
		_blessing_btn.disabled = not ready_b

	call_deferred("_layout_pea_cups")


func _slot_pos(slot_idx: int) -> Vector2:
	var w := _pea_stage_area.size.x
	if w < 100.0:
		w = 880.0
	var h := _pea_stage_area.size.y
	if h < 80.0:
		h = 224.0
	var gap := 22.0
	var total_w := PEA_CUP_COUNT * PEA_CARD_W + (PEA_CUP_COUNT - 1) * gap
	var start_x := maxf(14.0, (w - total_w) * 0.5)
	var x := start_x + float(slot_idx) * (PEA_CARD_W + gap)
	var y := maxf(32.0, (h - PEA_CARD_H) * 0.5 + 10.0)
	return Vector2(x, y)


func _layout_pea_cups() -> void:
	if _pea_cups.size() != PEA_CUP_COUNT or _pea_is_animating:
		return
	for slot in range(PEA_CUP_COUNT):
		var cid := _pea_cup_at_slot[slot]
		_pea_cups[cid].position = _slot_pos(slot)
	var true_p := _slot_pos(_pea_true_slot)
	_pea_icon.position = true_p + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 54.0)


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
	_pea_icon.position = reveal_p + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 54.0)
	_pea_icon.visible = true
	_pea_info_lbl.text = "Раунд %d: смотри внимательно, под какой картой спрятан горошек!" % _pea_round

	var tw_lift := create_tween()
	tw_lift.tween_property(_pea_cups[true_cid], "position:y", reveal_p.y - 30.0, 0.28).set_trans(Tween.TRANS_SINE)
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
	_pea_icon.position = true_pos + Vector2((PEA_CARD_W - 46.0) * 0.5, PEA_CARD_H - 54.0)
	_pea_icon.visible = true
	_pea_cups[true_cid].is_won = (picked_slot == _pea_true_slot)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(_pea_cups[true_cid], "position:y", true_pos.y - 30.0, 0.25)
	if picked_slot >= 0 and cup_id != true_cid:
		tw.tween_property(_pea_cups[cup_id], "position:y", _slot_pos(picked_slot).y - 24.0, 0.25)

	if picked_slot == _pea_true_slot:
		FluffSystem.record_swamp_pea_win(_pea_round)
		AudioSystem.play_celebrate_chord()
		_set_expression("swamp_master_happy", "Попался! Горошек найден!", true)
		if _pea_round < 3:
			_pea_info_lbl.text = "🎉 Верно! Горошек нашёлся! Готов к раунду %d?" % (_pea_round + 1)
			_pea_round += 1
			_pea_start_btn.text = "🫛 Раунд %d" % _pea_round
		else:
			_pea_info_lbl.text = "🏆 Блестяще! Ты прошёл все 3 раунда игры «Прятки с горошком»!"
			_pea_round = 1
			_pea_start_btn.text = "🫛 Сыграть ещё раз"
	else:
		_pea_info_lbl.text = "Ой, горошек хитро перекатился под карту %d! Попробуй ещё разок!" % (true_cid + 1)
		_pea_start_btn.text = "🫛 Повторить раунд %d" % _pea_round

	_pea_start_btn.disabled = false
	_pea_stage = "ready"
	_pea_score_lbl.text = "Раунд: %d / 3 · Побед: %d" % [_pea_round, FluffSystem.swamp_pea_wins]
