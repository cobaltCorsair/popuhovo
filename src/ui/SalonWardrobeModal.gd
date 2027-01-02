class_name SalonWardrobeModal
extends Control

## Cozy Salon «Пухмух» Wardrobe & Customization modal with interactive 360-degree 3D mannequin
## mirror stage, 5 accessory slot tabs (including Seasonal Footwear), ledger summary, and grid-aligned cards.

const SLOT_ORDER: Array[String] = ["head", "neck", "face", "paws", "aura"]
const SLOT_KEYS: Dictionary = {
	"head": "SALON_SLOT_HEAD",
	"neck": "SALON_SLOT_NECK",
	"face": "SALON_SLOT_FACE",
	"paws": "SALON_SLOT_PAWS",
	"aura": "SALON_SLOT_AURA",
}


class WardrobeIconControl extends Control:
	var item_id: String = ""
	var clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(54, 54)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		WardrobeArt.draw_item_icon(self, item_id, size, clock)


const SALON_MIRROR_BG_PATH := "res://assets/original/ui/salon_mirror_bg.png"
const SALON_MIRROR_FRAME_PATH := "res://assets/original/ui/salon_mirror_frame.png"

class MirrorStageCanvas extends Control:
	var pulse: float = 0.0
	var _mannequin_rig: Popushok3DAnimator.TurnRig
	var _species_id: String = "player_baby"
	var _front_tex: Texture2D
	var _front_blink_tex: Texture2D
	var _front_talk_tex: Texture2D
	var _react_timer: float = 0.0
	var _is_dragging: bool = false
	var _drag_moved: bool = false
	var _drag_start_x: float = 0.0
	var _drag_last_x: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tooltip_text = "Потяни влево или вправо, чтобы покрутить, или нажми, чтобы погладить"
		_mannequin_rig = Popushok3DAnimator.TurnRig.new("player_baby", 1.0)
		_mannequin_rig.auto_face_velocity = false
		_mannequin_rig.set_yaw_direct(0.0)
		sync_player_species()

	static func _load_tex_safe(path: String) -> Texture2D:
		if path.is_empty():
			return null
		if ResourceLoader.exists(path):
			var loaded: Resource = load(path)
			if loaded is Texture2D:
				return loaded as Texture2D
		return null

	func sync_player_species() -> void:
		var is_trep: bool = FluffSystem.is_trepuh_state()
		var is_gold: bool = FluffSystem.is_gold_crown()
		var next_sp: String = "trepuh_muddy" if is_trep else ("player_gold" if is_gold else "player_baby")
		_species_id = next_sp
		if _mannequin_rig == null:
			_mannequin_rig = Popushok3DAnimator.TurnRig.new(next_sp, 1.0)
			_mannequin_rig.auto_face_velocity = false
			_mannequin_rig.set_yaw_direct(0.0)
		else:
			_mannequin_rig.apply_species_palette(next_sp)

		var front_path: String = "res://assets/original/ui/wash_trepuh_muddy.png" if is_trep else (
			"res://assets/original/ui/portrait_player_gold.png" if is_gold else "res://assets/original/ui/portrait_player_baby.png"
		)
		_front_tex = _load_tex_safe(front_path)
		if is_trep:
			_front_blink_tex = null
			_front_talk_tex = null
		else:
			var base_p: String = front_path.trim_suffix(".png")
			_front_blink_tex = _load_tex_safe("%s_blink.png" % base_p)
			_front_talk_tex = _load_tex_safe("%s_talk.png" % base_p)
		queue_redraw()

	func rotate_step_45(dir: float) -> void:
		if _mannequin_rig == null:
			return
		_mannequin_rig.spin_remaining = 0.0
		var snapped: float = roundf(_mannequin_rig.target_yaw / (PI * 0.25)) * (PI * 0.25)
		_mannequin_rig.target_yaw = wrapf(snapped + dir * (PI * 0.25), -PI, PI)
		_mannequin_rig.trigger_hop_squash(0.95, 1.05)
		queue_redraw()

	func trigger_showroom_twirl(speed_rad: float = 4.8) -> void:
		if _mannequin_rig == null:
			return
		_mannequin_rig.trigger_spin(1.0, 1.0, speed_rad)
		queue_redraw()

	func trigger_react(duration: float = 0.65, with_spin: bool = false, face_front: bool = false) -> void:
		_react_timer = maxf(_react_timer, maxf(0.2, duration))
		if _mannequin_rig != null:
			_mannequin_rig.trigger_hop_squash(0.92, 1.08)
			if face_front:
				_mannequin_rig.spin_remaining = 0.0
				_mannequin_rig.target_yaw = 0.0
			elif with_spin:
				_mannequin_rig.trigger_spin(1.0, 1.0, 6.2)
		queue_redraw()

	func step_mannequin(delta: float) -> void:
		pulse += delta
		if _react_timer > 0.0:
			_react_timer = maxf(0.0, _react_timer - delta)
		if _mannequin_rig != null:
			var m_mode: String = "hop" if _react_timer > 0.0 else "idle"
			_mannequin_rig.step(delta, Vector2.INF, m_mode, -1.0)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_is_dragging = true
					_drag_moved = false
					_drag_start_x = mb.position.x
					_drag_last_x = mb.position.x
					if _mannequin_rig != null:
						_mannequin_rig.spin_remaining = 0.0
					accept_event()
				else:
					if _is_dragging and not _drag_moved:
						trigger_react(0.70, false, false)
						if FluffSystem.is_trepuh_state():
							AudioSystem.play_chirp("trepuh_state")
						else:
							AudioSystem.play_nose_boop()
					_is_dragging = false
					accept_event()
		elif event is InputEventMouseMotion and _is_dragging:
			var mm := event as InputEventMouseMotion
			var dx: float = mm.position.x - _drag_last_x
			_drag_last_x = mm.position.x
			if absf(mm.position.x - _drag_start_x) > 4.0:
				_drag_moved = true
			if _mannequin_rig != null and absf(dx) > 0.01:
				_mannequin_rig.set_yaw_direct(_mannequin_rig.yaw + dx * 0.022)
				queue_redraw()
			accept_event()

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var cx := s.x * 0.5
		var cy := s.y * 0.54
		var aura_cfg := WardrobeArt.get_aura_config(FluffSystem.get_equipped_wardrobe("aura"))
		var spark_col: Color = aura_cfg.get("primary", Color(1.0, 0.88, 0.52)) as Color
		var sec_col: Color = aura_cfg.get("secondary", Color(1.0, 0.72, 0.84)) as Color

		# Warm soft dressing-mirror spotlight glow behind Popushok (high contrast for dark fur & pastel accessories)
		draw_circle(Vector2(cx, cy - 4.0), 74.0 + sin(pulse * 1.6) * 3.0, Color(spark_col.r, spark_col.g, spark_col.b, 0.14))
		draw_circle(Vector2(cx, cy - 4.0), 48.0 + sin(pulse * 2.1) * 2.0, Color(1.0, 0.94, 0.80, 0.18))

		# Diagonal silky mirror-glass sheen streaks
		var sheen_col := Color(1.0, 0.96, 0.90, 0.055)
		draw_colored_polygon(PackedVector2Array([
			Vector2(s.x * 0.14, s.y * 0.15),
			Vector2(s.x * 0.25, s.y * 0.15),
			Vector2(s.x * 0.15, s.y * 0.82),
			Vector2(s.x * 0.09, s.y * 0.82),
		]), sheen_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(s.x * 0.28, s.y * 0.15),
			Vector2(s.x * 0.32, s.y * 0.15),
			Vector2(s.x * 0.22, s.y * 0.82),
			Vector2(s.x * 0.19, s.y * 0.82),
		]), Color(1.0, 0.96, 0.90, 0.035))

		# Subtle oval contact shadow resting directly on the tufted lavender vanity cushion
		var hop_px: float = _mannequin_rig.hop_px if _mannequin_rig != null else 0.0
		var shadow_scale: float = clampf(1.0 - hop_px * 0.015, 0.72, 1.0)
		draw_set_transform(Vector2(cx, s.y * 0.835), 0.0, Vector2(shadow_scale, 0.28 * shadow_scale))
		draw_circle(Vector2.ZERO, 42.0, Color(0.10, 0.04, 0.12, 0.48))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Live 360-degree 3D Popushok Mannequin + Wardrobe Overlays!
		var mannequin_center := Vector2(roundf(cx), roundf(s.y * 0.57))
		var is_trep: bool = (_species_id == "trepuh_muddy")
		var draw_sz := Vector2(122.0, 114.0) if is_trep else Vector2(118.0, 108.0)
		var eq_all: Dictionary = FluffSystem.equipped_wardrobe
		var aura_id: String = str(eq_all.get("aura", ""))
		var px_scale: float = 2.0
		var trep_x_off: float = 3.0 if is_trep else 0.0

		# 1. Bespoke animated aura behind/around the mannequin (no transform override so rose_petals stays aligned!)
		if not aura_id.is_empty():
			var aura_ox: float = mannequin_center.x - (WardrobeArt.PORTRAIT_BASE_W * 0.5) * px_scale
			var aura_oy: float = mannequin_center.y - hop_px - (WardrobeArt.PORTRAIT_BASE_H * 0.5) * px_scale
			WardrobeArt.draw_portrait_overlay(self, {"aura": aura_id}, px_scale, aura_ox / px_scale + trep_x_off, aura_oy, pulse)

		# 2. 3D Turnaround Popushok body (0 / +-45 / +-90 / +-135 / 180 deg + native wing-beat!)
		if _mannequin_rig != null:
			var m_mode: String = "hop" if _react_timer > 0.0 else "idle"
			var m_opts: Dictionary = {
				"draw_wings": true,
				"draw_paws": false,
				"draw_shadow": false,
				"is_talking": _react_timer > 0.0,
				"slices": 12,
			}
			if _front_blink_tex != null:
				m_opts["blink_tex"] = _front_blink_tex
			if _front_talk_tex != null:
				m_opts["talk_tex"] = _front_talk_tex
			Popushok3DAnimator.draw_popushok_3d(self, _front_tex, mannequin_center, draw_sz, _mannequin_rig, m_mode, m_opts)

			# 3. Equipped wardrobe layers (hat, scarf, paws, and front-only face pieces gated when turned away!)
			var y_ang: float = wrapf(_mannequin_rig.yaw, -PI, PI)
			var c_yaw: float = cos(y_ang)
			var s_yaw: float = sin(y_ang)
			var hide_face: bool = (c_yaw < -0.15)
			var eq_render: Dictionary = {
				"head": str(eq_all.get("head", "")),
				"neck": str(eq_all.get("neck", "")),
				"face": "" if hide_face else str(eq_all.get("face", "")),
				"paws": str(eq_all.get("paws", "")),
				"aura": "",
			}
			var has_any_wear: bool = (
				not str(eq_render["head"]).is_empty()
				or not str(eq_render["neck"]).is_empty()
				or not str(eq_render["face"]).is_empty()
				or not str(eq_render["paws"]).is_empty()
			)
			if has_any_wear:
				var breath: float = 1.0 + 0.014 * sin(_mannequin_rig.idle_clock * 2.8)
				var sx_body: float = clampf(_mannequin_rig.squash.x, 0.90, 1.12) * breath
				var sy_body: float = clampf(_mannequin_rig.squash.y, 0.90, 1.10) * (2.0 - breath)
				var flip_sign: float = -1.0 if s_yaw < -0.35 else 1.0
				var foreshorten_x: float = lerpf(0.86, 1.0, absf(c_yaw))
				var pivot := Vector2(roundf(mannequin_center.x + s_yaw * 4.5), roundf(mannequin_center.y - hop_px))
				var half_w: float = (WardrobeArt.PORTRAIT_BASE_W * 0.5) * px_scale
				var half_h: float = (WardrobeArt.PORTRAIT_BASE_H * 0.5) * px_scale
				draw_set_transform(pivot, _mannequin_rig.tilt_rad, Vector2(flip_sign * sx_body * foreshorten_x, sy_body))
				WardrobeArt.draw_portrait_overlay(self, eq_render, px_scale, trep_x_off - half_w / px_scale, -half_h, pulse)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Twinkling pixel-art 4-point star sparkles around the Popushok
		for i in range(10):
			var fi := float(i)
			var ang := pulse * 0.55 + fi * TAU / 10.0
			var rx := floorf(cx + cos(ang) * (76.0 + float(i % 2) * 14.0))
			var ry := floorf(cy - 4.0 + sin(ang) * (48.0 + float(i % 3) * 7.0))
			var tw := 0.28 + 0.68 * (0.5 + 0.5 * sin(pulse * 2.8 + fi * 1.45))
			var col := spark_col if (i % 2 == 0) else sec_col
			var sc := Color(col.r, col.g, col.b, tw)
			if i % 3 == 0:
				draw_rect(Rect2(rx - 1.0, ry - 4.0, 2.0, 8.0), sc)
				draw_rect(Rect2(rx - 4.0, ry - 1.0, 8.0, 2.0), sc)
				draw_rect(Rect2(rx - 1.0, ry - 1.0, 2.0, 2.0), Color(1.0, 0.99, 0.92, tw))
			else:
				draw_rect(Rect2(rx, ry, 2.0, 2.0), sc)


var _active_slot: String = "head"
var _slot_btns: Dictionary = {}
var _slot_value_lbls: Dictionary = {}
var _icon_controls: Array[WardrobeIconControl] = []
var _items_grid: GridContainer
var _why_banner: PanelContainer
var _items_scroll: ScrollContainer
var _mirror_stage: MirrorStageCanvas
var _unlocked_lbl: Label
var _rand_btn: Button
var _clear_btn: Button
var _empty_hint_panel: PanelContainer
var _clock: float = 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.salon_wardrobe_requested.connect(_open_salon)
	EventBus.wardrobe_changed.connect(_on_wardrobe_changed)
	EventBus.rainbow_buttons_changed.connect(func(_amt: int) -> void:
		if visible:
			_refresh_items_grid()
	)
	EventBus.fluffiness_changed.connect(func(_v: int, _t: bool) -> void:
		if visible:
			_refresh_mirror_portrait()
	)
	EventBus.crown_changed.connect(func(_p: int, _g: bool) -> void:
		if visible:
			_refresh_mirror_portrait()
	)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var book := PanelContainer.new()
	book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.custom_minimum_size = Vector2(972, 596)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	book.add_child(root_vbox)

	# Header Row (all vertically centered cleanly)
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("SALON_MODAL_TITLE"), 25, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_unlocked_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_unlocked_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_unlocked_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 16, Vector2(118, 40), 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_salon)
	hdr.add_child(close_btn)

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_salon",
		"Салон «Пухмух»",
		"Здесь хранятся наряды, которые ты открываешь за дружбу, задания и рецепты. Примерь шапочки, шарфики, лапки и ауры — они видны прямо на попушочке!"
	)
	root_vbox.add_child(_why_banner)

	# Main Split: Left Mirror Column (292px) | Right Category Tabs + 2-Col Grid
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	root_vbox.add_child(split)

	# Left Column: Mirror Stage + 360 Turntable Bar + Parchment Outfit Ledger + Uniform Action Buttons
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(318, 0)
	left_col.add_theme_constant_override("separation", 5)
	split.add_child(left_col)

	var mirror_frame := Control.new()
	mirror_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mirror_frame.custom_minimum_size = Vector2(318, 234)
	mirror_frame.clip_contents = true
	left_col.add_child(mirror_frame)

	if ResourceLoader.exists(SALON_MIRROR_BG_PATH):
		var bg_rect := TextureRect.new()
		bg_rect.texture = load(SALON_MIRROR_BG_PATH)
		bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_frame.add_child(bg_rect)

	_mirror_stage = MirrorStageCanvas.new()
	_mirror_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_frame.add_child(_mirror_stage)

	if ResourceLoader.exists(SALON_MIRROR_FRAME_PATH):
		var frame_ov := TextureRect.new()
		frame_ov.texture = load(SALON_MIRROR_FRAME_PATH)
		frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
		frame_ov.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_frame.add_child(frame_ov)

	# 360-Degree Showroom Turntable Controls right beneath the Mirror
	var turn_row := HBoxContainer.new()
	turn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turn_row.add_theme_constant_override("separation", 6)
	left_col.add_child(turn_row)

	var turn_left_btn := _make_turntable_btn("◀ Повернуть", 112)
	turn_left_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turn_left_btn.pressed.connect(func() -> void:
		if _mirror_stage != null:
			_mirror_stage.rotate_step_45(-1.0)
	)
	turn_row.add_child(turn_left_btn)

	var turn_spin_btn := _make_turntable_btn("Кругом", 84)
	turn_spin_btn.pressed.connect(func() -> void:
		if _mirror_stage != null:
			_mirror_stage.trigger_showroom_twirl(4.8)
	)
	turn_row.add_child(turn_spin_btn)

	var turn_right_btn := _make_turntable_btn("Повернуть ▶", 112)
	turn_right_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	turn_right_btn.pressed.connect(func() -> void:
		if _mirror_stage != null:
			_mirror_stage.rotate_step_45(1.0)
	)
	turn_row.add_child(turn_right_btn)

	# Parchment Outfit Summary Ledger Plaque (flush width with mirror)
	var summary_card := PanelContainer.new()
	summary_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.985, 0.955, 0.895, 1.0)
	s_sb.border_color = Color("c8ae7e")
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(8)
	s_sb.content_margin_left = 12
	s_sb.content_margin_right = 12
	s_sb.content_margin_top = 5
	s_sb.content_margin_bottom = 5
	summary_card.add_theme_stylebox_override("panel", s_sb)
	left_col.add_child(summary_card)

	var summary_grid := GridContainer.new()
	summary_grid.columns = 2
	summary_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	summary_grid.add_theme_constant_override("h_separation", 8)
	summary_grid.add_theme_constant_override("v_separation", 1)
	summary_card.add_child(summary_grid)

	_slot_value_lbls.clear()
	for slot_id in SLOT_ORDER:
		var k_lbl := PopuhovoTheme.make_label(_get_slot_label(slot_id), 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		k_lbl.custom_minimum_size = Vector2(72, 0)
		summary_grid.add_child(k_lbl)

		var v_lbl := PopuhovoTheme.make_label("—", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		v_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		summary_grid.add_child(v_lbl)
		_slot_value_lbls[slot_id] = v_lbl

	var act_grid := HBoxContainer.new()
	act_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_grid.add_theme_constant_override("separation", 8)
	left_col.add_child(act_grid)

	_rand_btn = PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_RANDOM"), "", 14, Vector2(150, 38), 28)
	_rand_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rand_btn.pressed.connect(func() -> void:
		FluffSystem.randomize_wardrobe()
		AudioSystem.play_chirp("player_baby")
		if _mirror_stage != null:
			_mirror_stage.trigger_react(0.75, true, false)
	)
	act_grid.add_child(_rand_btn)

	_clear_btn = PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_CLEAR"), "", 14, Vector2(146, 38), 28)
	_clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clear_btn.pressed.connect(func() -> void:
		FluffSystem.clear_wardrobe()
		if _mirror_stage != null:
			_mirror_stage.trigger_react(0.45, false, true)
	)
	act_grid.add_child(_clear_btn)

	var puff_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_PUFF"), "", 15, Vector2(318, 38), 28)
	puff_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	puff_btn.pressed.connect(func() -> void:
		if FluffSystem.is_trepuh_state():
			AudioSystem.play_chirp("trepuh_state")
		else:
			AudioSystem.play_call_reply()
		if _mirror_stage != null:
			_mirror_stage.trigger_react(0.85, false, false)
	)
	left_col.add_child(puff_btn)

	# Right Column: Category Tabs (flush full width) + Scrollable 2-Column Cards
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	split.add_child(right_col)

	var slot_bar := HBoxContainer.new()
	slot_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot_bar.add_theme_constant_override("separation", 6)
	right_col.add_child(slot_bar)

	for slot_id in SLOT_ORDER:
		var sid: String = slot_id
		var sbtn := _make_slot_tab_btn(_get_slot_label(sid))
		sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sbtn.pressed.connect(func() -> void: _switch_slot(sid))
		slot_bar.add_child(sbtn)
		_slot_btns[sid] = sbtn

	_empty_hint_panel = PanelContainer.new()
	_empty_hint_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var eh_sb := StyleBoxFlat.new()
	eh_sb.bg_color = Color(0.985, 0.945, 0.855, 0.96)
	eh_sb.border_color = Color("c99a4a")
	eh_sb.set_border_width_all(2)
	eh_sb.set_corner_radius_all(8)
	eh_sb.content_margin_left = 12
	eh_sb.content_margin_right = 12
	eh_sb.content_margin_top = 8
	eh_sb.content_margin_bottom = 8
	_empty_hint_panel.add_theme_stylebox_override("panel", eh_sb)
	var eh_lbl := PopuhovoTheme.make_label(
		"Пока гардероб пуст — выполняй поручения, знакомься и дружи с жителями, чтобы открывать и получать в подарок новые наряды!",
		13,
		Color("#5a3918"),
		HORIZONTAL_ALIGNMENT_CENTER
	)
	eh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eh_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_hint_panel.add_child(eh_lbl)
	right_col.add_child(_empty_hint_panel)

	_items_scroll = ScrollContainer.new()
	_items_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_items_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_col.add_child(_items_scroll)

	_items_grid = GridContainer.new()
	_items_grid.columns = 2
	_items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_grid.add_theme_constant_override("h_separation", 12)
	_items_grid.add_theme_constant_override("v_separation", 10)
	PopuhovoTheme.add_scroll_child(_items_scroll, _items_grid, 10)

	_refresh_all()


func _get_slot_label(slot_id: String) -> String:
	var key := str(SLOT_KEYS.get(slot_id, slot_id))
	var loc_val := DataRegistry.loc(key)
	if loc_val == "SALON_SLOT_PAWS":
		return "Лапки"
	return loc_val


func _make_turntable_btn(label_text: String, min_w: float = 78.0) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(min_w, 34)
	btn.clip_text = false
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 6, 5, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 6, 5, true))
	var p_style := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 6, 5, true)
	p_style.content_margin_top += 1
	p_style.content_margin_bottom = maxf(5.0, p_style.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_style)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 6, 5, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_slot_tab_btn(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(72, 38)
	btn.clip_text = false
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 8, 8, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 8, 8, true))
	var p_style := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 8, 8, true)
	p_style.content_margin_top += 1
	p_style.content_margin_bottom = maxf(7.0, p_style.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_style)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 8, 8, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_salon()


func _open_salon() -> void:
	visible = true
	AudioSystem.play_page_turn()
	AudioSystem.set_music_override("salon_berry")
	PopuhovoTheme.sync_why_tip_banner(_why_banner, "why_salon")
	_refresh_all()
	if _items_scroll != null:
		_items_scroll.scroll_vertical = 0
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_salon() -> void:
	visible = false
	AudioSystem.set_music_override("")
	if _mirror_stage != null:
		_mirror_stage._is_dragging = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _switch_slot(slot_id: String) -> void:
	_active_slot = slot_id
	_refresh_slot_tabs()
	_refresh_items_grid()
	if _items_scroll != null:
		_items_scroll.scroll_vertical = 0


func _on_wardrobe_changed() -> void:
	_refresh_mirror_portrait()
	if visible:
		_refresh_slot_tabs()
		_refresh_equipped_summary()
		_refresh_items_grid()


func _refresh_all() -> void:
	_refresh_mirror_portrait()
	_refresh_slot_tabs()
	_refresh_equipped_summary()
	_refresh_items_grid()


func _refresh_mirror_portrait() -> void:
	if _mirror_stage == null:
		return
	_mirror_stage.sync_player_species()


func _refresh_slot_tabs() -> void:
	for slot_id in SLOT_ORDER:
		var btn: Button = _slot_btns.get(slot_id, null)
		if btn == null:
			continue
		var slot_items: Array[Dictionary] = DataRegistry.get_wardrobe_for_slot(slot_id)
		var unlocked_cnt: int = 0
		for wd: Dictionary in slot_items:
			if FluffSystem.is_wardrobe_unlocked(str(wd.get("id", ""))):
				unlocked_cnt += 1
		var base_name: String = _get_slot_label(slot_id)
		btn.text = "%s %d/%d" % [base_name, unlocked_cnt, slot_items.size()]
		btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if slot_id == _active_slot else Color(0.88, 0.84, 0.80, 0.90)


func _has_any_equipped() -> bool:
	for slot_id in SLOT_ORDER:
		if not FluffSystem.get_equipped_wardrobe(slot_id).is_empty():
			return true
	return false


func _refresh_equipped_summary() -> void:
	var unlocked_total: int = FluffSystem.get_unlocked_wardrobe_count()
	if _unlocked_lbl != null:
		_unlocked_lbl.text = "Открыто: %d / %d" % [unlocked_total, DataRegistry.wardrobe_items.size()]
	if _empty_hint_panel != null:
		_empty_hint_panel.visible = (unlocked_total == 0)
	if _rand_btn != null:
		_rand_btn.disabled = (unlocked_total == 0)
	if _clear_btn != null:
		_clear_btn.disabled = not _has_any_equipped()
	for slot_id in SLOT_ORDER:
		var v_lbl: Label = _slot_value_lbls.get(slot_id, null)
		if v_lbl == null:
			continue
		var eq_id := FluffSystem.get_equipped_wardrobe(slot_id)
		if eq_id.is_empty():
			v_lbl.text = "—"
			v_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		else:
			var wd := DataRegistry.get_wardrobe_item(eq_id)
			v_lbl.text = DataRegistry.loc(str(wd.get("name_key", eq_id)))
			v_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)


func _refresh_items_grid() -> void:
	if _items_grid == null:
		return
	_icon_controls.clear()
	for ch in _items_grid.get_children():
		ch.queue_free()

	var slot_items: Array[Dictionary] = DataRegistry.get_wardrobe_for_slot(_active_slot)
	var eq_id: String = FluffSystem.get_equipped_wardrobe(_active_slot)

	# Stable sort: equipped first -> unlocked items -> locked items
	var equipped_items: Array[Dictionary] = []
	var unlocked_items: Array[Dictionary] = []
	var locked_items: Array[Dictionary] = []
	for wd: Dictionary in slot_items:
		var item_id: String = str(wd.get("id", ""))
		if item_id == eq_id and not eq_id.is_empty():
			equipped_items.append(wd)
		elif FluffSystem.is_wardrobe_unlocked(item_id):
			unlocked_items.append(wd)
		else:
			locked_items.append(wd)
	var ordered_items: Array[Dictionary] = []
	ordered_items.append_array(equipped_items)
	ordered_items.append_array(unlocked_items)
	ordered_items.append_array(locked_items)

	for wd: Dictionary in ordered_items:
		var wid: String = str(wd.get("id", ""))
		var unlocked: bool = FluffSystem.is_wardrobe_unlocked(wid)
		var equipped: bool = (eq_id == wid and not eq_id.is_empty())

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 206)
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.955, 0.855, 1.0) if equipped else (Color(0.98, 0.955, 0.90, 1.0) if unlocked else Color(0.90, 0.87, 0.83, 0.92))
		card_sb.border_color = Color("d89a2c") if equipped else (Color("b59068") if unlocked else Color("9e9488"))
		card_sb.set_border_width_all(3 if equipped else 2)
		card_sb.set_corner_radius_all(8)
		card_sb.content_margin_left = 12
		card_sb.content_margin_right = 12
		card_sb.content_margin_top = 11
		card_sb.content_margin_bottom = 11
		card.add_theme_stylebox_override("panel", card_sb)
		_items_grid.add_child(card)

		var vcol := VBoxContainer.new()
		vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcol.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vcol.add_theme_constant_override("separation", 7)
		card.add_child(vcol)

		# 1. Top Header: Velvet-Plum Showcase Medallion + Title/Status
		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 10)
		vcol.add_child(top_row)

		var swatch := PanelContainer.new()
		swatch.custom_minimum_size = Vector2(60, 60)
		swatch.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var sw_sb := StyleBoxFlat.new()
		if equipped:
			sw_sb.bg_color = Color(0.20, 0.12, 0.24, 1.0)
			sw_sb.border_color = Color("e5a938")
			sw_sb.shadow_color = Color(0.88, 0.66, 0.24, 0.28)
			sw_sb.shadow_size = 3
		elif unlocked:
			sw_sb.bg_color = Color(0.24, 0.16, 0.27, 1.0)
			sw_sb.border_color = Color("c9a25e")
		else:
			sw_sb.bg_color = Color(0.31, 0.31, 0.36, 0.88)
			sw_sb.border_color = Color("8d8896")
		sw_sb.set_border_width_all(2)
		sw_sb.set_corner_radius_all(10)
		sw_sb.content_margin_left = 2
		sw_sb.content_margin_right = 2
		sw_sb.content_margin_top = 2
		sw_sb.content_margin_bottom = 2
		swatch.add_theme_stylebox_override("panel", sw_sb)
		top_row.add_child(swatch)

		var sw_layer := Control.new()
		sw_layer.custom_minimum_size = Vector2(54, 54)
		sw_layer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sw_layer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sw_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.add_child(sw_layer)

		var sw_center := CenterContainer.new()
		sw_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sw_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sw_layer.add_child(sw_center)

		var ico := WardrobeIconControl.new()
		ico.item_id = wid
		ico.modulate = Color.WHITE if unlocked else Color(0.82, 0.80, 0.88, 0.55)
		sw_center.add_child(ico)
		_icon_controls.append(ico)

		if not unlocked:
			var lock_pill := PanelContainer.new()
			lock_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock_pill.anchor_left = 1.0
			lock_pill.anchor_top = 1.0
			lock_pill.anchor_right = 1.0
			lock_pill.anchor_bottom = 1.0
			lock_pill.offset_left = -19.0
			lock_pill.offset_top = -18.0
			lock_pill.offset_right = 1.0
			lock_pill.offset_bottom = 1.0
			var lp_sb := StyleBoxFlat.new()
			lp_sb.bg_color = Color(0.16, 0.16, 0.21, 0.92)
			lp_sb.border_color = Color("9a95a3")
			lp_sb.set_border_width_all(1)
			lp_sb.set_corner_radius_all(5)
			lp_sb.content_margin_left = 2
			lp_sb.content_margin_right = 2
			lp_sb.content_margin_top = 0
			lp_sb.content_margin_bottom = 0
			lock_pill.add_theme_stylebox_override("panel", lp_sb)
			sw_layer.add_child(lock_pill)

			var lock_lbl := PopuhovoTheme.make_label("◆", 10, Color(0.92, 0.90, 0.96, 0.95), HORIZONTAL_ALIGNMENT_CENTER)
			lock_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock_pill.add_child(lock_lbl)

		var title_col := VBoxContainer.new()
		title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		title_col.add_theme_constant_override("separation", 3)
		top_row.add_child(title_col)

		var n_lbl := PopuhovoTheme.make_label(
			DataRegistry.loc(str(wd.get("name_key", wid))),
			15,
			PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_col.add_child(n_lbl)

		var btn_cost: int = FluffSystem.get_wardrobe_button_cost(wid)
		var can_buy: bool = (not unlocked) and btn_cost > 0 and FluffSystem.rainbow_buttons >= btn_cost
		var status_txt: String = "✓ Надето" if equipped else ("Доступно" if unlocked else (("%d пуг." % btn_cost) if btn_cost > 0 else "◆ Закрыто"))
		var status_col: Color = Color("256b34") if equipped else (Color("8a5a2b") if (unlocked or can_buy) else PopuhovoTheme.INK_MUTED)
		var st_lbl := PopuhovoTheme.make_label(status_txt, 12, status_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		st_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		title_col.add_child(st_lbl)

		# 2. Full-Width Body Description
		var desc_key: String = str(wd.get("desc_key", "")) if (unlocked or btn_cost > 0) else str(wd.get("lock_key", ""))
		var d_lbl := PopuhovoTheme.make_label(DataRegistry.loc(desc_key), 14, PopuhovoTheme.INK_MUTED)
		d_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		d_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vcol.add_child(d_lbl)

		# 3. Centered Footer Action Button
		var btn_wrap := CenterContainer.new()
		btn_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcol.add_child(btn_wrap)

		var btn_label: String = DataRegistry.loc("SALON_UNEQUIP" if equipped else "SALON_EQUIP") if unlocked else (("Купить (%d пуг.)" % btn_cost) if btn_cost > 0 else "Закрыто")
		var btn := PopuhovoTheme.make_button(
			btn_label,
			"",
			14,
			Vector2(168, 40),
			24
		)
		btn.disabled = (not unlocked) and (not can_buy)
		btn.pressed.connect(func() -> void:
			var is_face_slot: bool = (_active_slot == "face")
			if not unlocked:
				if FluffSystem.purchase_wardrobe_item(wid):
					FluffSystem.set_equipped_wardrobe(_active_slot, wid)
					AudioSystem.play_chirp("player_baby")
					if _mirror_stage != null:
						_mirror_stage.trigger_react(0.70, not is_face_slot, is_face_slot)
				return
			var next_id: String = "" if equipped else wid
			FluffSystem.set_equipped_wardrobe(_active_slot, next_id)
			if _mirror_stage != null and not next_id.is_empty():
				_mirror_stage.trigger_react(0.60, not is_face_slot, is_face_slot)
		)
		btn_wrap.add_child(btn)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _mirror_stage != null:
		_mirror_stage.step_mannequin(delta)
	for ico in _icon_controls:
		if is_instance_valid(ico):
			ico.clock = _clock
			ico.queue_redraw()
