class_name ItemGuidePopup
extends CanvasLayer

## Cozy storybook right-click (ПКМ) reference card explaining what an item,
## remedy, drink, dish, or recipe helps with — without needing to open Мухвник.

const NODE_NAME := "__PopuhovoItemGuidePopup"
const CARD_WIDTH := 352.0

var _backdrop: Control
var _card: PanelContainer
var _icon_rect: TextureRect
var _title_lbl: Label
var _badge_panel: PanelContainer
var _badge_lbl: Label
var _helps_panel: PanelContainer
var _helps_lbl: Label
var _stats_lbl: Label
var _owned_lbl: Label
var _caution_panel: PanelContainer
var _caution_lbl: Label
var _recipe_lbl: Label
var _use_btn: Button

var _current_item_id: String = ""
var _on_use_cb: Callable = Callable()


static func _get_or_create(host: Node) -> ItemGuidePopup:
	if host == null:
		return null
	var tree: SceneTree = host.get_tree()
	if tree == null or tree.root == null:
		return null
	var existing: Node = tree.root.get_node_or_null(NODE_NAME)
	if existing is ItemGuidePopup:
		return existing as ItemGuidePopup
	var popup := ItemGuidePopup.new()
	popup.name = NODE_NAME
	tree.root.add_child(popup)
	return popup


static func show_for_item(host: Node, item_id: String, anchor_global_pos: Vector2, opts: Dictionary = {}) -> void:
	if item_id.is_empty():
		return
	var popup: ItemGuidePopup = _get_or_create(host)
	if popup == null:
		return
	var recipe_id: String = str(opts.get("recipe_id", ""))
	if popup.visible and popup._current_item_id == item_id and bool(opts.get("toggle_same", true)):
		popup.close_popup()
		return
	popup._open(item_id, anchor_global_pos, recipe_id, opts)


static func hide_popup(host: Node) -> void:
	if host == null:
		return
	var tree: SceneTree = host.get_tree()
	if tree == null or tree.root == null:
		return
	var existing: Node = tree.root.get_node_or_null(NODE_NAME)
	if existing is ItemGuidePopup:
		(existing as ItemGuidePopup).close_popup()


static func is_open(host: Node) -> bool:
	if host == null:
		return false
	var tree: SceneTree = host.get_tree()
	if tree == null or tree.root == null:
		return false
	var existing: Node = tree.root.get_node_or_null(NODE_NAME)
	return existing is ItemGuidePopup and (existing as ItemGuidePopup).visible


func _init() -> void:
	layer = 68
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	layer = 68
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if EventBus != null:
		if not EventBus.return_to_title_requested.is_connected(close_popup):
			EventBus.return_to_title_requested.connect(close_popup)
		if not EventBus.game_loaded.is_connected(close_popup):
			EventBus.game_loaded.connect(close_popup)
		if not EventBus.ui_modal_changed.is_connected(_on_modal_changed):
			EventBus.ui_modal_changed.connect(_on_modal_changed)


func _exit_tree() -> void:
	if EventBus != null:
		if EventBus.return_to_title_requested.is_connected(close_popup):
			EventBus.return_to_title_requested.disconnect(close_popup)
		if EventBus.game_loaded.is_connected(close_popup):
			EventBus.game_loaded.disconnect(close_popup)
		if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
			EventBus.ui_modal_changed.disconnect(_on_modal_changed)


func _on_modal_changed(_locked: bool) -> void:
	close_popup()


func _build_ui() -> void:
	_backdrop = Control.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			close_popup()
			_backdrop.accept_event()
	)
	add_child(_backdrop)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(CARD_WIDTH, 0.0)
	_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color("#FCF5E3")
	card_sb.border_color = Color("#8C5A2B")
	card_sb.set_border_width_all(3)
	card_sb.set_corner_radius_all(12)
	card_sb.shadow_color = Color(0.12, 0.06, 0.02, 0.42)
	card_sb.shadow_size = 10
	card_sb.shadow_offset = Vector2(0, 4)
	card_sb.content_margin_left = 14
	card_sb.content_margin_right = 14
	card_sb.content_margin_top = 12
	card_sb.content_margin_bottom = 12
	_card.add_theme_stylebox_override("panel", card_sb)
	_backdrop.add_child(_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_card.add_child(vbox)

	# Header row: icon slot + title/badge + close X
	var head := HBoxContainer.new()
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 10)
	vbox.add_child(head)

	var slot := PanelContainer.new()
	slot.custom_minimum_size = Vector2(46, 46)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	head.add_child(slot)

	_icon_rect = TextureRect.new()
	_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icon_rect.custom_minimum_size = Vector2(32, 32)
	_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slot.add_child(_icon_rect)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 4)
	head.add_child(title_col)

	_title_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_title_lbl)

	var pill_row := HBoxContainer.new()
	pill_row.add_theme_constant_override("separation", 6)
	title_col.add_child(pill_row)

	_badge_panel = PanelContainer.new()
	_badge_panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	pill_row.add_child(_badge_panel)

	_badge_lbl = PopuhovoTheme.make_label("", 11, Color("#FFFDF5"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_badge_panel.add_child(_badge_lbl)

	_owned_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_owned_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill_row.add_child(_owned_lbl)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(28, 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	close_btn.add_theme_font_size_override("font_size", 13)
	close_btn.add_theme_color_override("font_color", Color("#5B3416"))
	close_btn.add_theme_color_override("font_hover_color", Color("#2A1304"))
	var cb_norm := StyleBoxFlat.new()
	cb_norm.bg_color = Color("#EFE0BE")
	cb_norm.border_color = Color("#A87942")
	cb_norm.set_border_width_all(1)
	cb_norm.set_corner_radius_all(6)
	var cb_hov := cb_norm.duplicate() as StyleBoxFlat
	cb_hov.bg_color = Color("#F8EACC")
	close_btn.add_theme_stylebox_override("normal", cb_norm)
	close_btn.add_theme_stylebox_override("hover", cb_hov)
	close_btn.add_theme_stylebox_override("pressed", cb_norm)
	close_btn.pressed.connect(close_popup)
	head.add_child(close_btn)

	# «От чего помогает» box
	_helps_panel = PanelContainer.new()
	_helps_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_helps_panel)

	var helps_v := VBoxContainer.new()
	helps_v.add_theme_constant_override("separation", 3)
	_helps_panel.add_child(helps_v)

	var helps_head := PopuhovoTheme.make_label("✦ От чего помогает:", 12, Color("#5A3615"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	helps_v.add_child(helps_head)

	_helps_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	_helps_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	helps_v.add_child(_helps_lbl)

	# Numeric stats summary
	_stats_lbl = PopuhovoTheme.make_label("", 12, Color("#6A431B"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_stats_lbl)

	# Caution strip (raw berries)
	_caution_panel = PanelContainer.new()
	_caution_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var caut_sb := StyleBoxFlat.new()
	caut_sb.bg_color = Color("#FBE7D3")
	caut_sb.border_color = Color("#C87236")
	caut_sb.set_border_width_all(1)
	caut_sb.set_corner_radius_all(7)
	caut_sb.content_margin_left = 9
	caut_sb.content_margin_right = 9
	caut_sb.content_margin_top = 6
	caut_sb.content_margin_bottom = 6
	_caution_panel.add_theme_stylebox_override("panel", caut_sb)
	vbox.add_child(_caution_panel)

	_caution_lbl = PopuhovoTheme.make_label("", 12, Color("#7A3112"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_caution_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caution_panel.add_child(_caution_lbl)

	# Recipe hint (ingredients or used-in)
	_recipe_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_recipe_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_recipe_lbl)

	# Footer row
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	foot.add_theme_constant_override("separation", 8)
	vbox.add_child(foot)

	var hint_lbl := PopuhovoTheme.make_label("ПКМ или клик мимо — закрыть", 11, Color("#7E6548"), HORIZONTAL_ALIGNMENT_LEFT)
	hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(hint_lbl)

	_use_btn = Button.new()
	_use_btn.text = "Съесть"
	_use_btn.visible = false
	_use_btn.custom_minimum_size = Vector2(104, 30)
	_use_btn.focus_mode = Control.FOCUS_NONE
	_use_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_use_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	_use_btn.add_theme_font_size_override("font_size", 12)
	_use_btn.add_theme_color_override("font_color", Color("#3D2209"))
	_use_btn.add_theme_color_override("font_hover_color", Color("#221002"))
	var ub_norm := StyleBoxFlat.new()
	ub_norm.bg_color = Color("#F3DC9B")
	ub_norm.border_color = Color("#AD7726")
	ub_norm.set_border_width_all(2)
	ub_norm.set_corner_radius_all(7)
	ub_norm.content_margin_left = 10
	ub_norm.content_margin_right = 10
	ub_norm.content_margin_top = 4
	ub_norm.content_margin_bottom = 4
	var ub_hov := ub_norm.duplicate() as StyleBoxFlat
	ub_hov.bg_color = Color("#FCE8AF")
	ub_hov.border_color = Color("#C98E2D")
	_use_btn.add_theme_stylebox_override("normal", ub_norm)
	_use_btn.add_theme_stylebox_override("hover", ub_hov)
	_use_btn.add_theme_stylebox_override("pressed", ub_norm)
	_use_btn.pressed.connect(func() -> void:
		var cb := _on_use_cb
		close_popup()
		if cb.is_valid():
			cb.call()
	)
	foot.add_child(_use_btn)


func _open(item_id: String, anchor_global_pos: Vector2, recipe_id: String, opts: Dictionary) -> void:
	_current_item_id = item_id
	_on_use_cb = opts.get("on_use", Callable()) if opts.get("on_use", null) is Callable else Callable()

	var info: Dictionary = PopuhovoTheme.build_item_guide_info(item_id, recipe_id)
	_title_lbl.text = str(info.get("title", item_id))
	var ip: String = str(info.get("icon", ""))
	if not ip.is_empty() and ResourceLoader.exists(ip):
		_icon_rect.texture = load(ip)
	else:
		_icon_rect.texture = null

	var badge_col: Color = info.get("badge_color", Color("#7E5120"))
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = badge_col
	bsb.set_corner_radius_all(5)
	bsb.content_margin_left = 7
	bsb.content_margin_right = 7
	bsb.content_margin_top = 2
	bsb.content_margin_bottom = 2
	_badge_panel.add_theme_stylebox_override("panel", bsb)
	_badge_lbl.text = str(info.get("badge", ""))

	var owned: int = int(FluffSystem.inventory.get(item_id, 0)) if FluffSystem != null else 0
	_owned_lbl.text = "в корзинке: ×%d" % owned if owned > 0 else "пока нет в корзинке"

	var is_remedy: bool = bool(info.get("is_remedy", false))
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color("#E7F3E3") if is_remedy else Color("#F4E9CE")
	hsb.border_color = Color("#5A9B5F") if is_remedy else Color("#C8A367")
	hsb.set_border_width_all(1)
	hsb.set_corner_radius_all(8)
	hsb.content_margin_left = 10
	hsb.content_margin_right = 10
	hsb.content_margin_top = 7
	hsb.content_margin_bottom = 7
	_helps_panel.add_theme_stylebox_override("panel", hsb)
	_helps_lbl.text = str(info.get("helps_with", ""))

	var stats_s: String = str(info.get("stats_line", ""))
	_stats_lbl.visible = not stats_s.is_empty()
	_stats_lbl.text = "Эффекты: %s" % stats_s

	var caut_s: String = str(info.get("caution", ""))
	_caution_panel.visible = not caut_s.is_empty()
	_caution_lbl.text = caut_s

	var rec_s: String = str(info.get("recipes_hint", ""))
	_recipe_lbl.visible = not rec_s.is_empty()
	_recipe_lbl.text = rec_s

	var can_use: bool = _on_use_cb.is_valid() and bool(info.get("usable", false)) and owned > 0
	_use_btn.visible = can_use
	if can_use:
		var cat: String = str(info.get("category", ""))
		_use_btn.text = "Применить" if cat == "craft" else ("Выпить" if item_id in ["mint_coffee", "meadow_tea", "aurora_tea", "tummy_broth", "sweet_coconut_water", "fizzy_lemonade"] else "Съесть")

	visible = true
	if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
		AudioSystem.play_ui_click()

	_card.reset_size()
	call_deferred("_position_card", anchor_global_pos)
	_position_card(anchor_global_pos)


func _position_card(anchor: Vector2) -> void:
	if _card == null or not visible:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_sz: Vector2 = vp.get_visible_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		return
	var c_sz: Vector2 = _card.get_combined_minimum_size()
	c_sz.x = maxf(c_sz.x, CARD_WIDTH)
	_card.size = c_sz

	var margin: float = 14.0
	var x: float = anchor.x - c_sz.x * 0.5
	var y: float
	if anchor.y > vp_sz.y * 0.52:
		# Bottom half (e.g. hotbar): open cleanly ABOVE the clicked slot
		y = anchor.y - c_sz.y - 16.0
	else:
		# Upper half: open neatly BELOW/beside the cursor
		y = anchor.y + 18.0
		if y + c_sz.y > vp_sz.y - margin:
			y = anchor.y - c_sz.y - 14.0

	x = clampf(x, margin, maxf(margin, vp_sz.x - c_sz.x - margin))
	y = clampf(y, margin, maxf(margin, vp_sz.y - c_sz.y - margin))
	_card.position = Vector2(roundf(x), roundf(y))


func close_popup() -> void:
	if not visible:
		return
	visible = false
	_current_item_id = ""
	_on_use_cb = Callable()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			close_popup()
			var vp: Viewport = get_viewport()
			if vp != null:
				vp.set_input_as_handled()
