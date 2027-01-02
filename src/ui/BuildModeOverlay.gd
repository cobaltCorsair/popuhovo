class_name BuildModeOverlay
extends Control

## Cozy storybook free-placement Build Mode overlay ([B]) for both the outdoor
## Royal Nest Yard (PopuhovoVillageScene) and indoor Royal Nest rooms (NestInteriorScene).

const YardDecorLayerScript := preload("res://src/world/YardDecorLayer.gd")
const INT_DIR := "res://assets/original/interior/"
const INTERIOR_RECT := Rect2(58.0, 56.0, 204.0, 106.0)
const INTERIOR_DOOR_EXCLUSION := Rect2(142.0, 158.0, 36.0, 36.0)
const ROYAL_YARD_REF_POS := Vector2(786.0, 520.0)
const ROYAL_YARD_TELEPORT_POS := Vector2(788.0, 536.0)
const YARD_LIMIT := 48
const NEST_FURNITURE_LIMIT := 18

const YARD_SHORT_NAMES: Dictionary = {
	"yard_bench": "Скамеечка",
	"yard_lantern": "Фонарик",
	"yard_flowerbed": "Клумба",
	"yard_mushroom_bounce": "Гриб-батут",
	"yard_swing": "Качели",
	"yard_feeder": "Кормушка",
	"giant_prize_pumpkin": "Тыква",
	"village_swing": "Качели с цветами",
	"village_bench": "Парковая скамья",
	"village_fountain": "Фонтанчик",
	"village_arch": "Цветочная арка",
	"village_statue": "Статуэтка Попуха",
}

const FURN_SHORT_NAMES: Dictionary = {
	"furn_plush_rug": "Звёздный коврик",
	"furn_tea_table": "Чайный столик",
	"furn_bookshelf": "Стеллаж",
	"furn_armchair": "Креслице",
	"furn_floor_lamp": "Грибной торшер",
	"furn_potted_fern": "Папоротник",
	"furn_cat_cushion": "Подушка",
	"furn_music_box": "Шкатулка",
}

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"JournalModal",
	"DialogueBox",
	"PauseMenu",
	"AlbumModal",
	"CalendarModal",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"PuhflixOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"PhotoModeOverlay",
	"WanderingTraderModal",
	"CauldronModal",
	"EndlessHubModal",
	"LoreActivitiesModal",
	"DaySummaryOverlay",
	"MorningFairOverlay",
	"CouncilModal",
	"PuhVestnikModal",
	"SchoolLessonModal",
	"CulinaryWorkshopModal",
	"CatchTrepuhOverlay",
	"MusicBoxModal",
	"VillageUpgradeModal",
	"MuseumDonateModal",
	"CompanionFlockModal",
	"BelyashMinigameOverlay",
	"OrchestraModal",
	"WashTrepuhOverlay",
	"DarkSideTrepuhOverlay",
	"DonWorkshopModal",
	"SpiritWitchModal",
	"LilacDatesModal",
	"MischiefEventsOverlay",
]

const REMOTE_ZONE_NAMES: Array[String] = [
	"CrystalShoreScene",
	"BrambleThicketScene",
	"MagicMarshesScene",
	"SnowPeaksScene",
	"DragonCastleScene",
	"UndergroundDungeonScene",
	"EndlessBurrowsScene",
	"SeaGrottoScene",
	"ParallaxTravelScene",
]

var is_active: bool = false

var _zone_kind: String = "yard"
var _interior_tab: String = "furniture"  # "furniture" | "trophies"
var _tool_mode: String = "place"  # "place" | "move" | "remove"
var _selected_item_id: String = ""
var _moving_yard_index: int = -1
var _moving_interior_id: String = ""
var _moving_interior_furn_index: int = -1
var _hovered_yard_index: int = -1
var _hovered_interior_id: String = ""
var _hovered_interior_furn_index: int = -1

var _active_world: Node2D = null
var _world_preview: BuildWorldPreview = null
var _yard_layer: Node2D = null
var _last_interior_floor: int = 1
var _did_pan_camera: bool = false
var _invalid_toast_cd: float = 0.0
var _hud_bar_was_visible: bool = true
var _hud_bar_hidden_by_build: bool = false

# UI controls
var _top_banner: PanelContainer = null
var _title_lbl: Label = null
var _hint_lbl: Label = null
var _goto_yard_btn: Button = null
var _done_btn: Button = null

var _bottom_dock: PanelContainer = null
var _interior_top_bar: HBoxContainer = null
var _tab_furniture_btn: Button = null
var _tab_trophies_btn: Button = null
var _theme_pills_row: HBoxContainer = null
var _theme_pill_buttons: Dictionary = {}  # theme_id -> Button
var _move_tool_btn: Button = null
var _remove_tool_btn: Button = null
var _palette_left_btn: Button = null
var _palette_right_btn: Button = null
var _palette_scroll: ScrollContainer = null
var _palette_row: HBoxContainer = null
var _palette_scroll_tween: Tween = null
var _palette_scroll_target: int = 0
var _pending_palette_scroll: int = -1
var _card_buttons: Dictionary = {}  # item_id -> Button


static func is_valid_interior_pos(pos: Vector2) -> bool:
	if not INTERIOR_RECT.has_point(pos):
		return false
	if INTERIOR_DOOR_EXCLUSION.has_point(pos):
		return false
	var nx: float = absf((pos.x - 160.0) / 102.0)
	var ny: float = absf((pos.y - 109.0) / 53.0)
	return pow(nx, 3.6) + pow(ny, 3.6) <= 1.06


class BuildWorldPreview extends Node2D:
	var zone_kind: String = "yard"
	var cursor_world: Vector2 = Vector2.ZERO
	var cursor_valid: bool = true
	var show_ghost: bool = false
	var show_hover_ring: bool = false
	var hover_ring_pos: Vector2 = Vector2.ZERO
	var hover_ring_is_delete: bool = false
	var show_move_origin: bool = false
	var move_origin_pos: Vector2 = Vector2.ZERO

	var _ghost_sprite: Sprite2D = null
	var _ghost_scale: float = 1.0
	var _ghost_centered: bool = false
	var _clock: float = 0.0

	func _init() -> void:
		z_index = 40
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_ghost_sprite = Sprite2D.new()
		_ghost_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_ghost_sprite.visible = false
		_ghost_sprite.z_index = 2
		add_child(_ghost_sprite)

	func set_ghost_visual(tex: Texture2D, prop_scale: float, centered_on_floor: bool = false) -> void:
		_ghost_scale = prop_scale
		_ghost_centered = centered_on_floor
		if _ghost_sprite != null:
			_ghost_sprite.texture = tex
			_ghost_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if prop_scale < 0.99 else CanvasItem.TEXTURE_FILTER_NEAREST
			_ghost_sprite.scale = Vector2(prop_scale, prop_scale)

	func spawn_sparkle_burst(world_pos: Vector2, col: Color) -> void:
		var p := CPUParticles2D.new()
		p.position = world_pos + Vector2(0.0, -10.0)
		p.one_shot = true
		p.explosiveness = 0.90
		p.amount = 14
		p.lifetime = 0.62
		p.direction = Vector2.UP
		p.spread = 160.0
		p.initial_velocity_min = 12.0
		p.initial_velocity_max = 30.0
		p.gravity = Vector2(0.0, 14.0)
		p.scale_amount_min = 1.5
		p.scale_amount_max = 2.6
		p.color = col
		SparkleFx.style(p, "star")
		p.z_index = 12
		add_child(p)
		p.emitting = true
		var timer := get_tree().create_timer(0.85)
		timer.timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)

	func _process(delta: float) -> void:
		_clock += delta
		if _ghost_sprite != null:
			_ghost_sprite.visible = show_ghost and _ghost_sprite.texture != null
			if _ghost_sprite.visible:
				var tex_h: float = float(_ghost_sprite.texture.get_height())
				var snapped := Vector2(roundf(cursor_world.x), roundf(cursor_world.y))
				var lift_factor: float = 0.0 if _ghost_centered else (0.45 if zone_kind == "yard" else 0.48)
				_ghost_sprite.position = snapped + Vector2(0.0, -tex_h * _ghost_scale * lift_factor)
				var pulse: float = 0.72 + 0.08 * sin(_clock * 6.0)
				if cursor_valid:
					_ghost_sprite.modulate = Color(0.60, 1.0, 0.74, pulse)
				else:
					_ghost_sprite.modulate = Color(1.0, 0.46, 0.42, pulse)
		queue_redraw()

	func _draw_dashed_segment(a: Vector2, b: Vector2, dash_len: float, gap_len: float, offset: float, col: Color, width: float) -> void:
		var delta_v: Vector2 = b - a
		var total: float = delta_v.length()
		if total <= 0.5:
			return
		var dir: Vector2 = delta_v / total
		var period: float = dash_len + gap_len
		var pos: float = fmod(offset, period)
		if pos > 0.0:
			pos -= period
		while pos < total:
			var s0: float = maxf(0.0, pos)
			var s1: float = minf(total, pos + dash_len)
			if s1 > s0:
				draw_line(a + dir * s0, a + dir * s1, col, width)
			pos += period

	func _draw_dashed_rect(r: Rect2, dash_len: float, gap_len: float, offset: float, col: Color, width: float) -> void:
		var tl: Vector2 = r.position
		var tr: Vector2 = r.position + Vector2(r.size.x, 0.0)
		var br: Vector2 = r.position + r.size
		var bl: Vector2 = r.position + Vector2(0.0, r.size.y)
		_draw_dashed_segment(tl, tr, dash_len, gap_len, offset, col, width)
		_draw_dashed_segment(tr, br, dash_len, gap_len, offset, col, width)
		_draw_dashed_segment(br, bl, dash_len, gap_len, offset, col, width)
		_draw_dashed_segment(bl, tl, dash_len, gap_len, offset, col, width)

	func _draw_dashed_polyline(pts: PackedVector2Array, dash_len: float, gap_len: float, offset: float, col: Color, width: float) -> void:
		if pts.size() < 2:
			return
		var accum: float = offset
		for i in range(pts.size()):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[(i + 1) % pts.size()]
			_draw_dashed_segment(a, b, dash_len, gap_len, accum, col, width)
			accum += a.distance_to(b)

	func _draw_oval_ring(center: Vector2, rx: float, ry: float, col: Color, width: float = 1.6) -> void:
		var steps: int = 24
		var pts := PackedVector2Array()
		for i in range(steps + 1):
			var ang: float = (float(i) / float(steps)) * TAU
			pts.append(center + Vector2(cos(ang) * rx, sin(ang) * ry))
		draw_polyline(pts, col, width)

	func _draw() -> void:
		var march: float = _clock * 14.0
		var glow_pulse: float = 0.78 + 0.22 * sin(_clock * 3.0)

		if zone_kind == "yard":
			var vr: Rect2 = YardDecorLayerScript.VILLAGE_BUILD_BOUNDS
			# Subtle full-village build border (no heavy fill wash over the meadows)
			_draw_dashed_rect(vr, 12.0, 8.0, march, Color(0.46, 1.0, 0.66, 0.22 * glow_pulse), 3.0)
			_draw_dashed_rect(vr, 12.0, 8.0, march, Color(0.86, 1.0, 0.78, 0.62 * glow_pulse), 1.4)

			# Subtle golden corner brackets at the village build perimeter
			var c_col := Color(1.0, 0.90, 0.44, 0.78)
			var blen: float = 16.0
			draw_line(vr.position, vr.position + Vector2(blen, 0.0), c_col, 2.0)
			draw_line(vr.position, vr.position + Vector2(0.0, blen), c_col, 2.0)
			var tr := vr.position + Vector2(vr.size.x, 0.0)
			draw_line(tr, tr + Vector2(-blen, 0.0), c_col, 2.0)
			draw_line(tr, tr + Vector2(0.0, blen), c_col, 2.0)
			var bl := vr.position + Vector2(0.0, vr.size.y)
			draw_line(bl, bl + Vector2(blen, 0.0), c_col, 2.0)
			draw_line(bl, bl + Vector2(0.0, -blen), c_col, 2.0)
			var br := vr.position + vr.size
			draw_line(br, br + Vector2(-blen, 0.0), c_col, 2.0)
			draw_line(br, br + Vector2(0.0, -blen), c_col, 2.0)

			# Subtle exclusion markers (core buildings, doors, plaza centerpiece & ponds)
			var ex_fill := Color(1.0, 0.52, 0.42, 0.07)
			var ex_line := Color(1.0, 0.56, 0.46, 0.32)
			draw_rect(YardDecorLayerScript.NEST_EXCLUSION, ex_fill)
			_draw_dashed_rect(YardDecorLayerScript.NEST_EXCLUSION, 4.0, 4.0, -march * 0.5, ex_line, 1.0)
			draw_rect(YardDecorLayerScript.DOOR_EXCLUSION, ex_fill)
			_draw_dashed_rect(YardDecorLayerScript.DOOR_EXCLUSION, 4.0, 4.0, -march * 0.5, ex_line, 1.0)
			draw_rect(YardDecorLayerScript.PLAZA_CENTERPIECE_EXCLUSION, ex_fill)
			_draw_dashed_rect(YardDecorLayerScript.PLAZA_CENTERPIECE_EXCLUSION, 4.0, 4.0, -march * 0.5, ex_line, 1.0)
			for door_r: Rect2 in YardDecorLayerScript.EXTRA_DOOR_EXCLUSIONS:
				draw_rect(door_r, ex_fill)
				_draw_dashed_rect(door_r, 4.0, 4.0, -march * 0.5, ex_line, 1.0)
			_draw_oval_ring(YardDecorLayerScript.POND_WEST_CENTER, YardDecorLayerScript.POND_WEST_RADIUS, YardDecorLayerScript.POND_WEST_RADIUS, ex_line, 1.2)
			_draw_oval_ring(YardDecorLayerScript.POND_EAST_CENTER, YardDecorLayerScript.POND_EAST_RADIUS, YardDecorLayerScript.POND_EAST_RADIUS, ex_line, 1.2)
			_draw_oval_ring(YardDecorLayerScript.MAGIC_POND_MAIN_CENTER, YardDecorLayerScript.MAGIC_POND_MAIN_RADII.x, YardDecorLayerScript.MAGIC_POND_MAIN_RADII.y, ex_line, 1.2)
			_draw_oval_ring(YardDecorLayerScript.MAGIC_POND_SOUTH_CENTER, YardDecorLayerScript.MAGIC_POND_SOUTH_RADII.x, YardDecorLayerScript.MAGIC_POND_SOUTH_RADII.y, ex_line, 1.2)
		else:
			# Interior rounded-oval valid zone matching is_valid_interior_pos
			var pts := PackedVector2Array()
			var segs: int = 44
			for i in range(segs):
				var ang: float = (float(i) / float(segs)) * TAU
				var ca: float = cos(ang)
				var sa: float = sin(ang)
				var denom: float = pow(pow(absf(ca), 3.6) + pow(absf(sa), 3.6), 1.0 / 3.6)
				var r_scale: float = pow(1.06, 1.0 / 3.6) / maxf(0.001, denom)
				var px: float = clampf(160.0 + ca * 102.0 * r_scale, INTERIOR_RECT.position.x, INTERIOR_RECT.end.x)
				var py: float = clampf(109.0 + sa * 53.0 * r_scale, INTERIOR_RECT.position.y, INTERIOR_RECT.end.y)
				pts.append(Vector2(px, py))
			draw_colored_polygon(pts, Color(0.54, 0.96, 0.72, 0.06))
			_draw_dashed_polyline(pts, 6.0, 4.0, march, Color(0.56, 1.0, 0.76, 0.34 * glow_pulse), 3.0)
			_draw_dashed_polyline(pts, 6.0, 4.0, march, Color(0.96, 1.0, 0.80, 0.90 * glow_pulse), 1.2)

			# Doorway exclusion highlight
			var door_clip := INTERIOR_DOOR_EXCLUSION.intersection(Rect2(138.0, 154.0, 44.0, 22.0))
			if door_clip.size.x > 0.0 and door_clip.size.y > 0.0:
				draw_rect(door_clip, Color(1.0, 0.52, 0.42, 0.12))
				_draw_dashed_rect(door_clip, 3.0, 3.0, -march * 0.5, Color(1.0, 0.56, 0.46, 0.45), 1.0)

		# Tether line when moving an existing item
		if show_move_origin:
			var snapped_cur := Vector2(roundf(cursor_world.x), roundf(cursor_world.y))
			_draw_dashed_segment(move_origin_pos, snapped_cur, 4.0, 3.0, march, Color(1.0, 0.88, 0.42, 0.72), 1.2)
			_draw_oval_ring(move_origin_pos, 10.0, 4.5, Color(1.0, 0.88, 0.42, 0.65), 1.2)

		# Golden (Move) or Coral (Remove) ring around hovered existing placed item
		if show_hover_ring:
			var ring_pulse: float = 0.85 + 0.15 * sin(_clock * 6.0)
			var rx: float = 15.0 + 1.5 * sin(_clock * 5.0)
			var ry: float = 7.0 + 0.7 * sin(_clock * 5.0)
			if hover_ring_is_delete:
				draw_circle(hover_ring_pos + Vector2(0.0, -8.0), 14.0, Color(1.0, 0.34, 0.30, 0.16 * ring_pulse))
				_draw_oval_ring(hover_ring_pos, rx, ry, Color(1.0, 0.42, 0.36, 0.94 * ring_pulse), 2.0)
				# Small crisp X mark above item
				var xc: Vector2 = hover_ring_pos + Vector2(0.0, -24.0)
				draw_line(xc + Vector2(-4.0, -4.0), xc + Vector2(4.0, 4.0), Color(1.0, 0.42, 0.36, 0.96), 2.0)
				draw_line(xc + Vector2(4.0, -4.0), xc + Vector2(-4.0, 4.0), Color(1.0, 0.42, 0.36, 0.96), 2.0)
			else:
				draw_circle(hover_ring_pos + Vector2(0.0, -8.0), 14.0, Color(1.0, 0.88, 0.38, 0.16 * ring_pulse))
				_draw_oval_ring(hover_ring_pos, rx, ry, Color(1.0, 0.90, 0.38, 0.96 * ring_pulse), 2.0)
				_draw_oval_ring(hover_ring_pos, rx + 2.5, ry + 1.2, Color(1.0, 0.95, 0.66, 0.42 * ring_pulse), 1.2)

		# Placement ground footprint ring under ghost preview
		if show_ghost:
			var snapped := Vector2(roundf(cursor_world.x), roundf(cursor_world.y))
			var foot_col: Color = Color(0.56, 1.0, 0.72, 0.92) if cursor_valid else Color(1.0, 0.44, 0.40, 0.92)
			var fill_col: Color = Color(0.56, 1.0, 0.72, 0.18) if cursor_valid else Color(1.0, 0.44, 0.40, 0.22)
			if _ghost_centered:
				draw_circle(snapped, 8.0, fill_col)
				_draw_oval_ring(snapped, 22.0, 11.0, foot_col, 1.6)
			else:
				draw_circle(snapped, 6.0, fill_col)
				_draw_oval_ring(snapped, 12.0, 5.2, foot_col, 1.6)


func _ready() -> void:
	visible = false
	is_active = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	EventBus.build_mode_requested.connect(_on_build_mode_requested)
	EventBus.yard_decor_changed.connect(_on_decor_changed)
	EventBus.nest_decor_changed.connect(func(_id: String, _placed: bool) -> void: _on_decor_changed())
	EventBus.nest_furniture_changed.connect(_on_decor_changed)
	EventBus.nest_theme_changed.connect(_on_nest_theme_changed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.dialogue_requested.connect(func(_id: String, _npc: Node) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.nest_enter_requested.connect(func(_id: String, _v: String, _r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.hot_springs_enter_requested.connect(func(_r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.school_classroom_enter_requested.connect(func(_r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.museum_enter_requested.connect(func(_r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.wigwam_enter_requested.connect(func(_r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.nest_exit_requested.connect(func() -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.travel_requested.connect(func(_d: String, _r: Vector2) -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.return_to_title_requested.connect(func() -> void:
		if is_active:
			close_build_mode()
	)
	EventBus.game_loaded.connect(func() -> void:
		if is_active:
			close_build_mode()
	)

	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	_detach_world_preview()


func is_build_active() -> bool:
	return is_active


func _on_build_mode_requested(zone_kind: String) -> void:
	if is_active and zone_kind.is_empty():
		close_build_mode()
		return
	open_build_mode(zone_kind)


func _on_ui_modal_changed(is_blocking: bool) -> void:
	if is_blocking and is_active:
		close_build_mode()


func _on_decor_changed() -> void:
	if not is_active:
		return
	if _moving_yard_index >= FluffSystem.yard_decor_placements.size():
		_moving_yard_index = -1
	if _moving_interior_furn_index >= FluffSystem.nest_furniture_placements.size():
		_moving_interior_furn_index = -1
	_refresh_interior_bar()
	_rebuild_palette()
	_refresh_banner()
	_update_ghost_visual()


func _on_nest_theme_changed(_theme_id: String) -> void:
	if not is_active or _zone_kind != "interior":
		return
	_refresh_theme_pills()


func open_build_mode(zone_kind: String = "") -> void:
	if _is_blocked():
		return
	if not FluffSystem.is_feature_unlocked("nest_build"):
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("nest_build"))
		return

	var target := _resolve_target_context(zone_kind)
	if not bool(target.get("ok", false)):
		var err_msg: String = str(target.get("toast", "Режим стройки работает в Королевском гнёздышке и его дворике!"))
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(err_msg)
		return

	# Clean any prior preview cleanly if switching mode while active
	if is_active:
		_detach_world_preview()

	_zone_kind = str(target.get("zone_kind", "yard"))
	_active_world = target.get("world", null) as Node2D
	_yard_layer = _find_yard_decor_layer(_active_world) if _zone_kind == "yard" else null
	if _yard_layer != null and _yard_layer.has_method("set_build_preview"):
		_yard_layer.call("set_build_preview", true, true)

	_moving_yard_index = -1
	_moving_interior_id = ""
	_moving_interior_furn_index = -1
	_hovered_yard_index = -1
	_hovered_interior_id = ""
	_hovered_interior_furn_index = -1
	_did_pan_camera = false
	if _zone_kind == "interior":
		_interior_tab = "furniture"

	is_active = true
	visible = true
	_hide_hud_bottom_bar(true)
	if _interior_top_bar != null:
		_interior_top_bar.visible = (_zone_kind == "interior")

	# Attach world-space preview canvas to the active scene
	_attach_world_preview()

	# Village-wide outdoor build stays right where the player stands (teleport only via "К гнезду")
	if _zone_kind == "interior":
		_last_interior_floor = _get_interior_floor()

	# Pre-select the first unlocked item for immediate placement
	var first_id: String = _find_first_unlocked_item()
	if not first_id.is_empty():
		_tool_mode = "place"
		_selected_item_id = first_id
	else:
		_tool_mode = "move"
		_selected_item_id = ""

	_refresh_interior_bar()
	if _palette_scroll != null:
		_palette_scroll.scroll_horizontal = 0
	_pending_palette_scroll = 0
	_rebuild_palette()
	_refresh_tool_styles()
	_refresh_banner()
	_update_ghost_visual()
	AudioSystem.play_page_turn()
	call_deferred("_sync_layout")


func close_build_mode() -> void:
	if not is_active and not visible:
		return

	if _yard_layer != null and is_instance_valid(_yard_layer) and _yard_layer.has_method("set_build_preview"):
		_yard_layer.call("set_build_preview", false, true)
	_yard_layer = null

	if _did_pan_camera and _active_world != null and is_instance_valid(_active_world) and _active_world is PopuhovoVillageScene:
		var village: PopuhovoVillageScene = _active_world as PopuhovoVillageScene
		village._cam_pan_offset = Vector2.ZERO
	_did_pan_camera = false

	_detach_world_preview()
	_cancel_palette_scroll_tween()
	_pending_palette_scroll = -1
	_active_world = null
	_moving_yard_index = -1
	_moving_interior_id = ""
	_moving_interior_furn_index = -1
	_hovered_yard_index = -1
	_hovered_interior_id = ""
	_hovered_interior_furn_index = -1

	is_active = false
	visible = false
	_hide_hud_bottom_bar(false)
	AudioSystem.play_ui_click()


func select_item(item_id: String) -> void:
	_moving_yard_index = -1
	_moving_interior_id = ""
	_moving_interior_furn_index = -1
	if item_id.is_empty():
		_selected_item_id = ""
	else:
		_tool_mode = "place"
		_selected_item_id = item_id
	_refresh_tool_styles()
	_refresh_card_highlights()
	_refresh_banner()
	_update_ghost_visual()


func _set_tool_mode(mode: String) -> void:
	_moving_yard_index = -1
	_moving_interior_id = ""
	_moving_interior_furn_index = -1
	if _tool_mode == mode and mode != "place":
		# Clicking an active tool pill again returns to placement if an item is available
		var first_id: String = _selected_item_id if not _selected_item_id.is_empty() else _find_first_unlocked_item()
		if not first_id.is_empty():
			_tool_mode = "place"
			_selected_item_id = first_id
	else:
		_tool_mode = mode
		if mode != "place":
			_selected_item_id = ""
	_refresh_tool_styles()
	_refresh_card_highlights()
	_refresh_banner()
	_update_ghost_visual()


func _select_interior_tab(tab_name: String) -> void:
	if _zone_kind != "interior" or _interior_tab == tab_name:
		return
	_interior_tab = tab_name
	_moving_interior_id = ""
	_moving_interior_furn_index = -1
	if _tool_mode == "place":
		_selected_item_id = _find_first_unlocked_item()
	_refresh_interior_bar()
	if _palette_scroll != null:
		_palette_scroll.scroll_horizontal = 0
	_pending_palette_scroll = 0
	_rebuild_palette()
	_refresh_tool_styles()
	_refresh_banner()
	_update_ghost_visual()


func _select_nest_theme(theme_id: String) -> void:
	if _zone_kind != "interior":
		return
	if not FluffSystem.set_nest_theme(theme_id):
		return
	AudioSystem.play_ui_click()
	AudioSystem.play_flute_note(698.46, 0.14, 0.09)
	_refresh_theme_pills()
	var tdef: Dictionary = FluffSystem.get_nest_theme_def(theme_id)
	var tname: String = str(tdef.get("name", theme_id))
	var swatch_v: Variant = tdef.get("swatch", Color(1.0, 0.92, 0.56, 1.0))
	var burst_col: Color = (swatch_v as Color).lightened(0.28) if swatch_v is Color else Color(1.0, 0.92, 0.56, 1.0)
	burst_col.a = 0.94
	if _world_preview != null and is_instance_valid(_world_preview):
		_world_preview.spawn_sparkle_burst(Vector2(160.0, 112.0), burst_col)
	EventBus.toast_message.emit("✦ Стиль комнаты: %s" % tname)


func _resolve_target_context(requested_kind: String) -> Dictionary:
	var main_node: Node = get_tree().root.get_node_or_null("Main")
	if main_node == null:
		return {"ok": false, "toast": "Режим стройки работает в Попухово и в Королевском гнёздышке!"}

	# 1. Check if inside an interior scene
	var int_node: Node = main_node.get_node_or_null("NestInteriorScene")
	if int_node != null and is_instance_valid(int_node) and int_node is NestInteriorScene:
		var interior: NestInteriorScene = int_node as NestInteriorScene
		if interior.visible:
			if interior.nest_id == "royal":
				if requested_kind == "yard":
					return {"ok": false, "toast": "Чтобы обустроить Попухово, выйди из Королевского гнёздышка!"}
				return {"ok": true, "zone_kind": "interior", "world": interior}
			return {"ok": false, "toast": "Режим стройки работает в Попухово и в Королевском гнёздышке!"}

	# 2. Check if in a remote zone or travel scene
	for rz_name: String in REMOTE_ZONE_NAMES:
		var rz: Node = main_node.get_node_or_null(rz_name)
		if rz != null and is_instance_valid(rz):
			return {"ok": false, "toast": "Режим стройки работает в Попухово и в Королевском гнёздышке!"}

	# 3. Check if in Popuhovo Village
	var vil_node: Node = main_node.get_node_or_null("PopuhovoVillage")
	if vil_node == null:
		vil_node = main_node.get_node_or_null("PopuhovoVillageScene")
	if vil_node != null and is_instance_valid(vil_node) and vil_node is PopuhovoVillageScene:
		var village: PopuhovoVillageScene = vil_node as PopuhovoVillageScene
		if village.visible:
			if requested_kind == "interior":
				return {"ok": false, "toast": "Чтобы обустроить комнату, зайди внутрь Королевского гнёздышка!"}
			return {"ok": true, "zone_kind": "yard", "world": village}

	return {"ok": false, "toast": "Режим стройки работает в Попухово и в Королевском гнёздышке!"}


func _is_blocked() -> bool:
	var root: Window = get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return true
	var parent: Node = get_parent()
	if parent == null:
		return false
	var main_node: Node = parent.get_parent()
	for sib_name: String in BLOCKING_SIBLINGS:
		var n: Node = parent.get_node_or_null(sib_name)
		if n == null and main_node != null:
			n = main_node.get_node_or_null(sib_name)
		if n is Control and (n as Control).visible:
			return true
		if n is CanvasLayer and (n as CanvasLayer).visible:
			return true
	var cutscene: Node = parent.get_node_or_null("StoryCutsceneOverlay")
	if cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open()):
		return true
	return false


func _find_yard_decor_layer(village: Node) -> Node2D:
	if village == null or not is_instance_valid(village):
		return null
	var ysort_var: Variant = village.get("_ysort")
	if ysort_var is Node:
		var ysort_node: Node = ysort_var as Node
		for c in ysort_node.get_children():
			if c is Node2D and c.get_script() == YardDecorLayerScript:
				return c as Node2D
	for c in village.get_children():
		if c is Node2D and c.get_script() == YardDecorLayerScript:
			return c as Node2D
	return null


func _get_player_yard_distance(village: PopuhovoVillageScene) -> float:
	if village == null or village.player == null:
		return 0.0
	return village.player.position.distance_to(ROYAL_YARD_REF_POS)


func _pan_village_camera_to_yard(village: PopuhovoVillageScene) -> void:
	if village == null or village.player == null:
		return
	var desired_pan: Vector2 = YardDecorLayerScript.YARD_CENTER - village.player.position
	if village.has_method("_clamp_cam_pan"):
		var clamped_var: Variant = village.call("_clamp_cam_pan", desired_pan)
		if clamped_var is Vector2:
			desired_pan = clamped_var as Vector2
	_did_pan_camera = true
	var tw := create_tween()
	tw.tween_property(village, "_cam_pan_offset", desired_pan, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _teleport_to_yard() -> void:
	if not is_active or _zone_kind != "yard":
		return
	if _active_world != null and is_instance_valid(_active_world) and _active_world is PopuhovoVillageScene:
		var village: PopuhovoVillageScene = _active_world as PopuhovoVillageScene
		if village.player != null:
			village.player.position = ROYAL_YARD_TELEPORT_POS
			village._cam_pan_offset = Vector2.ZERO
			_did_pan_camera = false
			AudioSystem.play_chirp("player_baby")
			if _world_preview != null:
				_world_preview.spawn_sparkle_burst(ROYAL_YARD_TELEPORT_POS, Color(0.76, 1.0, 0.84, 0.96))
			_refresh_banner()


func _get_interior_floor() -> int:
	if _active_world != null and is_instance_valid(_active_world) and _active_world is NestInteriorScene:
		var interior: NestInteriorScene = _active_world as NestInteriorScene
		return interior.get_current_floor()
	return 1


func _attach_world_preview() -> void:
	_detach_world_preview()
	if _active_world == null or not is_instance_valid(_active_world):
		return
	_world_preview = BuildWorldPreview.new()
	_world_preview.name = "BuildModeWorldPreview"
	_world_preview.zone_kind = _zone_kind
	_active_world.add_child(_world_preview)


func _detach_world_preview() -> void:
	if _world_preview != null and is_instance_valid(_world_preview):
		if _world_preview.get_parent() != null:
			_world_preview.get_parent().remove_child(_world_preview)
		_world_preview.queue_free()
	_world_preview = null


func _hide_hud_bottom_bar(hide_it: bool) -> void:
	var parent: Node = get_parent()
	if parent == null:
		return
	var hud: Node = parent.get_node_or_null("Hud")
	if hud == null:
		return
	var bar_var: Variant = hud.get("_bottom_bar")
	if not (bar_var is Control):
		return
	var bar: Control = bar_var as Control
	if hide_it:
		if not _hud_bar_hidden_by_build:
			_hud_bar_was_visible = bar.visible
			_hud_bar_hidden_by_build = true
		bar.visible = false
	else:
		if _hud_bar_hidden_by_build:
			bar.visible = _hud_bar_was_visible
			_hud_bar_hidden_by_build = false


func _play_place_sfx() -> void:
	if AudioSystem.has_method("play_pickup"):
		AudioSystem.call("play_pickup")
	else:
		AudioSystem.play_berry_pick()
		AudioSystem.play_flute_note(880.0, 0.14, 0.11)


func _is_nest_furniture_id(item_id: String) -> bool:
	return not item_id.is_empty() and not FluffSystem.get_nest_furniture_def(item_id).is_empty()


func _find_first_unlocked_item() -> String:
	if _zone_kind == "yard":
		for entry: Dictionary in FluffSystem.YARD_DECOR_CATALOG:
			var yid: String = str(entry.get("id", ""))
			if not yid.is_empty() and FluffSystem.is_yard_decor_unlocked(yid):
				return yid
		return ""
	if _interior_tab == "furniture":
		for entry: Dictionary in FluffSystem.NEST_FURNITURE_CATALOG:
			var fid: String = str(entry.get("id", ""))
			if not fid.is_empty():
				return fid
		return ""
	for d: Dictionary in DataRegistry.nest_decor:
		var did: String = str(d.get("id", ""))
		if not did.is_empty() and _is_interior_item_usable(did):
			return did
	return ""


func _is_interior_item_usable(decor_id: String) -> bool:
	return FluffSystem.is_nest_decor_placed(decor_id) \
		or FluffSystem.is_nest_decor_unlocked(decor_id) \
		or FluffSystem.can_place_nest_decor(decor_id)


func _get_item_texture(item_id: String) -> Texture2D:
	if item_id.is_empty():
		return null
	if _zone_kind == "yard":
		var ydef: Dictionary = FluffSystem.get_yard_decor_def(item_id)
		var spath: String = str(ydef.get("sprite", ""))
		if not spath.is_empty() and ResourceLoader.exists(spath):
			return load(spath) as Texture2D
		return YardDecorLayerScript.get_fallback_texture(item_id)
	var fdef: Dictionary = FluffSystem.get_nest_furniture_def(item_id)
	if not fdef.is_empty():
		var fpath: String = str(fdef.get("sprite", ""))
		if not fpath.is_empty() and ResourceLoader.exists(fpath):
			return load(fpath) as Texture2D
		return null
	var d: Dictionary = DataRegistry.get_nest_decor(item_id)
	var sfile: String = str(d.get("sprite", ""))
	if sfile.is_empty():
		return null
	var full: String = sfile if sfile.begins_with("res://") else ("%s%s" % [INT_DIR, sfile]).simplify_path()
	if ResourceLoader.exists(full):
		return load(full) as Texture2D
	return null


func _update_ghost_visual() -> void:
	if _world_preview == null or not is_instance_valid(_world_preview):
		return
	var active_id: String = ""
	if _tool_mode == "place":
		active_id = _selected_item_id
	elif _tool_mode == "move":
		if _zone_kind == "yard" and _moving_yard_index >= 0 and _moving_yard_index < FluffSystem.yard_decor_placements.size():
			active_id = str(FluffSystem.yard_decor_placements[_moving_yard_index].get("id", ""))
		elif _zone_kind == "interior":
			if _moving_interior_furn_index >= 0 and _moving_interior_furn_index < FluffSystem.nest_furniture_placements.size():
				active_id = str(FluffSystem.nest_furniture_placements[_moving_interior_furn_index].get("id", ""))
			elif not _moving_interior_id.is_empty():
				active_id = _moving_interior_id
	var tex: Texture2D = _get_item_texture(active_id)
	var sc: float = 1.0
	var centered: bool = false
	if _zone_kind == "yard":
		sc = YardDecorLayerScript.get_prop_scale(active_id)
	elif _is_nest_furniture_id(active_id):
		var fdef: Dictionary = FluffSystem.get_nest_furniture_def(active_id)
		sc = NestInteriorScene.get_furniture_scale(active_id)
		centered = bool(fdef.get("is_rug", false))
	elif active_id.begins_with("decor_") and tex != null and tex.get_width() >= 34:
		sc = 0.5
	_world_preview.set_ghost_visual(tex, sc, centered)


func _find_yard_item_at(world_pos: Vector2, radius: float = 24.0) -> int:
	if _yard_layer != null and is_instance_valid(_yard_layer) and _yard_layer.has_method("find_item_at_world_pos"):
		return int(_yard_layer.call("find_item_at_world_pos", world_pos, radius))
	var best_idx: int = -1
	var best_dist: float = radius
	for i in range(FluffSystem.yard_decor_placements.size()):
		var entry: Dictionary = FluffSystem.yard_decor_placements[i]
		var bpos := Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0)))
		var cpos := bpos + Vector2(0.0, -12.0)
		var dist: float = minf(world_pos.distance_to(bpos), world_pos.distance_to(cpos))
		if dist <= best_dist:
			best_dist = dist
			best_idx = i
	return best_idx


func _find_interior_item_at(world_pos: Vector2, radius: float = 24.0) -> Dictionary:
	var cur_floor: int = _get_interior_floor()
	var best_kind: String = ""
	var best_id: String = ""
	var best_furn_idx: int = -1
	var best_pos: Vector2 = Vector2.ZERO
	var best_dist: float = radius

	# Pass 1: Standing furniture & trophy decor (prioritized over rugs laid underneath)
	for i in range(FluffSystem.nest_furniture_placements.size()):
		var entry: Dictionary = FluffSystem.nest_furniture_placements[i]
		if int(entry.get("floor", 1)) != cur_floor:
			continue
		var fid: String = str(entry.get("id", ""))
		var fdef: Dictionary = FluffSystem.get_nest_furniture_def(fid)
		if fdef.is_empty() or bool(fdef.get("is_rug", false)):
			continue
		var bpos := Vector2(float(entry.get("x", 160.0)), float(entry.get("y", 112.0)))
		var sz_v: Variant = fdef.get("size", Vector2(36.0, 36.0))
		var sz: Vector2 = sz_v if sz_v is Vector2 else Vector2(36.0, 36.0)
		var sc: float = NestInteriorScene.get_furniture_scale(fid)
		var cpos := bpos + Vector2(0.0, -sz.y * sc * 0.45)
		var dist: float = minf(world_pos.distance_to(bpos), world_pos.distance_to(cpos))
		if dist <= best_dist:
			best_dist = dist
			best_kind = "furniture"
			best_id = fid
			best_furn_idx = i
			best_pos = bpos

	for did: String in FluffSystem.placed_nest_decor:
		var d: Dictionary = DataRegistry.get_nest_decor(did)
		if d.is_empty():
			continue
		var def_floor: int = int(d.get("floor", 1))
		var def_pos := Vector2(float(d.get("x", 160.0)), float(d.get("y", 110.0)))
		var eff: Dictionary = FluffSystem.get_nest_decor_pos(did, def_floor, def_pos)
		var eff_floor: int = int(eff.get("floor", def_floor))
		if eff_floor != cur_floor:
			continue
		var eff_pos: Vector2 = eff.get("pos", def_pos) as Vector2
		var dist: float = minf(world_pos.distance_to(eff_pos), world_pos.distance_to(eff_pos + Vector2(0.0, -10.0)))
		if dist <= best_dist:
			best_dist = dist
			best_kind = "trophy"
			best_id = did
			best_furn_idx = -1
			best_pos = eff_pos

	if not best_kind.is_empty() and best_dist <= 15.0:
		return {"kind": best_kind, "id": best_id, "furn_index": best_furn_idx, "pos": best_pos}

	# Pass 2: Floor rugs (matched with elliptical bounds matching rendered rug footprint)
	var rug_kind: String = ""
	var rug_id: String = ""
	var rug_idx: int = -1
	var rug_pos: Vector2 = Vector2.ZERO
	var best_rug_edist: float = 1.08
	for i in range(FluffSystem.nest_furniture_placements.size()):
		var entry: Dictionary = FluffSystem.nest_furniture_placements[i]
		if int(entry.get("floor", 1)) != cur_floor:
			continue
		var fid: String = str(entry.get("id", ""))
		var fdef: Dictionary = FluffSystem.get_nest_furniture_def(fid)
		if fdef.is_empty() or not bool(fdef.get("is_rug", false)):
			continue
		var bpos := Vector2(float(entry.get("x", 160.0)), float(entry.get("y", 112.0)))
		var sz_v: Variant = fdef.get("size", Vector2(60.0, 34.0))
		var sz: Vector2 = sz_v if sz_v is Vector2 else Vector2(60.0, 34.0)
		var sc: float = NestInteriorScene.get_furniture_scale(fid)
		var rx: float = maxf(18.0, sz.x * sc * 0.50)
		var ry: float = maxf(12.0, sz.y * sc * 0.54)
		var dx: float = (world_pos.x - bpos.x) / rx
		var dy: float = (world_pos.y - bpos.y) / ry
		var edist: float = sqrt(dx * dx + dy * dy)
		if edist <= best_rug_edist:
			best_rug_edist = edist
			rug_kind = "furniture"
			rug_id = fid
			rug_idx = i
			rug_pos = bpos

	if not rug_kind.is_empty():
		return {"kind": rug_kind, "id": rug_id, "furn_index": rug_idx, "pos": rug_pos}

	return {"kind": best_kind, "id": best_id, "furn_index": best_furn_idx, "pos": best_pos}


func _is_mouse_over_ui() -> bool:
	var mpos: Vector2 = get_viewport().get_mouse_position()
	if _top_banner != null and _top_banner.visible and _top_banner.get_global_rect().has_point(mpos):
		return true
	if _bottom_dock != null and _bottom_dock.visible and _bottom_dock.get_global_rect().has_point(mpos):
		return true
	return false


func _get_cursor_world_pos() -> Vector2:
	if _world_preview != null and is_instance_valid(_world_preview):
		return _world_preview.get_global_mouse_position()
	if _active_world != null and is_instance_valid(_active_world):
		return _active_world.get_global_mouse_position()
	return Vector2.ZERO


func _process(delta: float) -> void:
	if _invalid_toast_cd > 0.0:
		_invalid_toast_cd = maxf(0.0, _invalid_toast_cd - delta)
	if not is_active:
		return

	# Auto-close safely if world scene was freed or hidden
	if _active_world == null or not is_instance_valid(_active_world) or not _active_world.visible:
		close_build_mode()
		return

	if _zone_kind == "interior":
		var cur_f: int = _get_interior_floor()
		if cur_f != _last_interior_floor:
			_last_interior_floor = cur_f
			_moving_interior_id = ""
			_moving_interior_furn_index = -1
			_refresh_banner()
			_rebuild_palette()
			_update_ghost_visual()
	elif _zone_kind == "yard" and _active_world is PopuhovoVillageScene and _goto_yard_btn != null:
		var far: bool = _get_player_yard_distance(_active_world as PopuhovoVillageScene) > 160.0
		if _goto_yard_btn.visible != far:
			_goto_yard_btn.visible = far
			call_deferred("_sync_layout")

	if _world_preview == null or not is_instance_valid(_world_preview):
		return

	var over_ui: bool = _is_mouse_over_ui()
	var wpos: Vector2 = _get_cursor_world_pos()
	var snapped := Vector2(roundf(wpos.x), roundf(wpos.y))
	_world_preview.cursor_world = snapped

	var valid_now: bool = YardDecorLayerScript.is_valid_yard_pos(snapped) if _zone_kind == "yard" else is_valid_interior_pos(snapped)
	_world_preview.cursor_valid = valid_now

	# Determine hover targets & ghost visibility
	_hovered_yard_index = -1
	_hovered_interior_id = ""
	_hovered_interior_furn_index = -1
	var hover_pos := Vector2.ZERO

	if not over_ui:
		if _zone_kind == "yard":
			_hovered_yard_index = _find_yard_item_at(wpos, 24.0)
			if _hovered_yard_index >= 0 and _hovered_yard_index < FluffSystem.yard_decor_placements.size():
				var entry: Dictionary = FluffSystem.yard_decor_placements[_hovered_yard_index]
				hover_pos = Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0)))
		else:
			var found: Dictionary = _find_interior_item_at(wpos, 24.0)
			var fkind: String = str(found.get("kind", ""))
			if fkind == "furniture":
				_hovered_interior_furn_index = int(found.get("furn_index", -1))
				hover_pos = found.get("pos", Vector2.ZERO) as Vector2
			elif fkind == "trophy":
				_hovered_interior_id = str(found.get("id", ""))
				hover_pos = found.get("pos", Vector2.ZERO) as Vector2

	var carrying_move: bool = (_tool_mode == "move") and (
		(_zone_kind == "yard" and _moving_yard_index >= 0)
		or (_zone_kind == "interior" and (_moving_interior_furn_index >= 0 or not _moving_interior_id.is_empty()))
	)

	_world_preview.show_ghost = (not over_ui) and (
		(_tool_mode == "place" and not _selected_item_id.is_empty())
		or carrying_move
	)

	_world_preview.show_move_origin = carrying_move
	if carrying_move:
		if _zone_kind == "yard" and _moving_yard_index >= 0 and _moving_yard_index < FluffSystem.yard_decor_placements.size():
			var me: Dictionary = FluffSystem.yard_decor_placements[_moving_yard_index]
			_world_preview.move_origin_pos = Vector2(float(me.get("x", 0.0)), float(me.get("y", 0.0)))
		elif _zone_kind == "interior":
			if _moving_interior_furn_index >= 0 and _moving_interior_furn_index < FluffSystem.nest_furniture_placements.size():
				var mf: Dictionary = FluffSystem.nest_furniture_placements[_moving_interior_furn_index]
				_world_preview.move_origin_pos = Vector2(float(mf.get("x", 160.0)), float(mf.get("y", 112.0)))
			elif not _moving_interior_id.is_empty():
				var md: Dictionary = DataRegistry.get_nest_decor(_moving_interior_id)
				var def_p := Vector2(float(md.get("x", 160.0)), float(md.get("y", 110.0)))
				var eff: Dictionary = FluffSystem.get_nest_decor_pos(_moving_interior_id, int(md.get("floor", 1)), def_p)
				_world_preview.move_origin_pos = eff.get("pos", def_p) as Vector2

	var has_hover: bool = (_hovered_yard_index >= 0) if _zone_kind == "yard" else (_hovered_interior_furn_index >= 0 or not _hovered_interior_id.is_empty())
	_world_preview.show_hover_ring = (not over_ui) and has_hover and not carrying_move and (_tool_mode == "move" or _tool_mode == "remove")
	_world_preview.hover_ring_pos = hover_pos
	_world_preview.hover_ring_is_delete = (_tool_mode == "remove")


func _is_event_over_palette(event: InputEvent) -> bool:
	if _palette_scroll == null or not _palette_scroll.visible or not _palette_scroll.is_visible_in_tree():
		return false
	var local_rect := Rect2(Vector2.ZERO, _palette_scroll.size)
	if event is InputEventMouse:
		var m_ev: InputEventMouse = event as InputEventMouse
		var local_pos: Vector2 = _palette_scroll.get_global_transform_with_canvas().affine_inverse() * m_ev.position
		return local_rect.has_point(local_pos)
	if event is InputEventPanGesture:
		if local_rect.has_point(_palette_scroll.get_local_mouse_position()):
			return true
		var p_ev: InputEventPanGesture = event as InputEventPanGesture
		var local_p: Vector2 = _palette_scroll.get_global_transform_with_canvas().affine_inverse() * p_ev.position
		return local_rect.has_point(local_p)
	return false


func _cancel_palette_scroll_tween() -> void:
	if _palette_scroll_tween != null and _palette_scroll_tween.is_valid():
		_palette_scroll_tween.kill()
	_palette_scroll_tween = null


func _input(event: InputEvent) -> void:
	if not is_active or not visible:
		return
	if not (event is InputEventMouseButton or event is InputEventPanGesture):
		return
	if not _is_event_over_palette(event):
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if not (mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]):
			return
		_cancel_palette_scroll_tween()
		_pending_palette_scroll = -1
		if mb.pressed:
			PopuhovoTheme.handle_scroll_input(_palette_scroll, event, 140.0, true)
			_update_palette_arrow_states()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventPanGesture:
		_cancel_palette_scroll_tween()
		_pending_palette_scroll = -1
		if PopuhovoTheme.handle_scroll_input(_palette_scroll, event, 140.0, true):
			_update_palette_arrow_states()
		get_viewport().set_input_as_handled()
		return


func _on_palette_scroll_gui_input(event: InputEvent) -> void:
	if not is_active or not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			_cancel_palette_scroll_tween()
			_pending_palette_scroll = -1
			if mb.pressed:
				PopuhovoTheme.handle_scroll_input(_palette_scroll, event, 140.0, true)
				_update_palette_arrow_states()
			_palette_scroll.accept_event()
			get_viewport().set_input_as_handled()
	elif event is InputEventPanGesture:
		_cancel_palette_scroll_tween()
		_pending_palette_scroll = -1
		if PopuhovoTheme.handle_scroll_input(_palette_scroll, event, 140.0, true):
			_update_palette_arrow_states()
		_palette_scroll.accept_event()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		if event.is_action_pressed("toggle_build") and not _is_blocked():
			get_viewport().set_input_as_handled()
			open_build_mode("")
		return

	# Close on ESC or [B]
	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("toggle_build"):
		get_viewport().set_input_as_handled()
		close_build_mode()
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			get_viewport().set_input_as_handled()
			if not _is_mouse_over_ui():
				EventBus.zoom_delta_requested.emit(0.25)
			return
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			get_viewport().set_input_as_handled()
			if not _is_mouse_over_ui():
				EventBus.zoom_delta_requested.emit(-0.25)
			return
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			get_viewport().set_input_as_handled()
			if not mb.pressed or _is_mouse_over_ui():
				return
			var wpos: Vector2 = _get_cursor_world_pos()
			var snapped := Vector2(roundf(wpos.x), roundf(wpos.y))
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_handle_canvas_left_click(snapped)
			else:
				_handle_canvas_right_click(snapped)
			return


func _emit_throttled_toast(msg: String) -> void:
	if _invalid_toast_cd <= 0.0:
		_invalid_toast_cd = 1.4
		EventBus.toast_message.emit(msg)


func _handle_canvas_left_click(world_pos: Vector2) -> void:
	if _tool_mode == "place":
		if _selected_item_id.is_empty():
			return
		if _zone_kind == "yard":
			if not FluffSystem.is_yard_decor_unlocked(_selected_item_id):
				AudioSystem.play_ui_click()
				return
			if not YardDecorLayerScript.is_valid_yard_pos(world_pos):
				AudioSystem.play_ui_click()
				_emit_throttled_toast("Ставь предмет на открытых полянках Попухово (не на воду, площадь или порог)!")
				return
			if FluffSystem.yard_decor_placements.size() >= YARD_LIMIT:
				AudioSystem.play_ui_click()
				_emit_throttled_toast("В Попухово уже максимум украшений (%d/%d)! Убери лишнее правым щелчком." % [YARD_LIMIT, YARD_LIMIT])
				return
			var placed_idx: int = FluffSystem.place_yard_decor(_selected_item_id, world_pos)
			if placed_idx >= 0:
				_play_place_sfx()
				if _world_preview != null:
					_world_preview.spawn_sparkle_burst(world_pos, Color(0.68, 1.0, 0.78, 0.96))
		else:
			if not is_valid_interior_pos(world_pos):
				AudioSystem.play_ui_click()
				_emit_throttled_toast("Выбери место внутри комнаты (не в дверном проёме)!")
				return
			if _is_nest_furniture_id(_selected_item_id):
				if FluffSystem.nest_furniture_placements.size() >= NEST_FURNITURE_LIMIT:
					AudioSystem.play_ui_click()
					_emit_throttled_toast("В гнёздышке уже максимум мебели (%d/%d)! Убери лишнее правым щелчком." % [NEST_FURNITURE_LIMIT, NEST_FURNITURE_LIMIT])
					return
				var placed_fidx: int = FluffSystem.place_nest_furniture(_selected_item_id, _get_interior_floor(), world_pos)
				if placed_fidx >= 0:
					_play_place_sfx()
					if _world_preview != null:
						_world_preview.spawn_sparkle_burst(world_pos, Color(1.0, 0.92, 0.54, 0.96))
				return
			if not _is_interior_item_usable(_selected_item_id):
				AudioSystem.play_ui_click()
				return
			FluffSystem.set_nest_decor_pos(_selected_item_id, _get_interior_floor(), world_pos)
			_play_place_sfx()
			if _world_preview != null:
				_world_preview.spawn_sparkle_burst(world_pos, Color(1.0, 0.92, 0.54, 0.96))
		return

	if _tool_mode == "move":
		if _zone_kind == "yard":
			if _moving_yard_index < 0:
				var idx: int = _find_yard_item_at(world_pos, 24.0)
				if idx >= 0:
					_moving_yard_index = idx
					AudioSystem.play_ui_click()
					_refresh_banner()
					_update_ghost_visual()
			else:
				if not YardDecorLayerScript.is_valid_yard_pos(world_pos):
					AudioSystem.play_ui_click()
					_emit_throttled_toast("Сюда нельзя поставить — выбери открытую полянку в Попухово!")
					return
				var ok: bool = FluffSystem.move_yard_decor(_moving_yard_index, world_pos)
				_moving_yard_index = -1
				if ok:
					_play_place_sfx()
					if _world_preview != null:
						_world_preview.spawn_sparkle_burst(world_pos, Color(1.0, 0.90, 0.46, 0.96))
				_refresh_banner()
				_update_ghost_visual()
		else:
			if _moving_interior_furn_index < 0 and _moving_interior_id.is_empty():
				var found: Dictionary = _find_interior_item_at(world_pos, 24.0)
				var fkind: String = str(found.get("kind", ""))
				if fkind == "furniture":
					var fidx: int = int(found.get("furn_index", -1))
					if fidx >= 0:
						_moving_interior_furn_index = fidx
						AudioSystem.play_ui_click()
						_refresh_banner()
						_update_ghost_visual()
				elif fkind == "trophy":
					var fid: String = str(found.get("id", ""))
					if not fid.is_empty():
						_moving_interior_id = fid
						AudioSystem.play_ui_click()
						_refresh_banner()
						_update_ghost_visual()
			else:
				if not is_valid_interior_pos(world_pos):
					AudioSystem.play_ui_click()
					_emit_throttled_toast("Выбери место внутри комнаты (не в дверном проёме)!")
					return
				if _moving_interior_furn_index >= 0:
					var ok_f: bool = FluffSystem.move_nest_furniture(_moving_interior_furn_index, _get_interior_floor(), world_pos)
					_moving_interior_furn_index = -1
					if ok_f:
						_play_place_sfx()
						if _world_preview != null:
							_world_preview.spawn_sparkle_burst(world_pos, Color(1.0, 0.90, 0.46, 0.96))
				elif not _moving_interior_id.is_empty():
					FluffSystem.set_nest_decor_pos(_moving_interior_id, _get_interior_floor(), world_pos)
					_moving_interior_id = ""
					_play_place_sfx()
					if _world_preview != null:
						_world_preview.spawn_sparkle_burst(world_pos, Color(1.0, 0.90, 0.46, 0.96))
				_refresh_banner()
				_update_ghost_visual()
		return

	if _tool_mode == "remove":
		_try_remove_at(world_pos)


func _handle_canvas_right_click(world_pos: Vector2) -> void:
	# 1. If carrying an item in Move mode -> cancel move cleanly
	if _moving_yard_index >= 0 or _moving_interior_furn_index >= 0 or not _moving_interior_id.is_empty():
		_moving_yard_index = -1
		_moving_interior_furn_index = -1
		_moving_interior_id = ""
		AudioSystem.play_ui_click()
		_refresh_banner()
		_update_ghost_visual()
		return

	# 2. If hovering over an existing placed item -> remove it immediately
	if _try_remove_at(world_pos):
		return

	# 3. Otherwise cancel current palette selection
	if not _selected_item_id.is_empty():
		_selected_item_id = ""
		AudioSystem.play_ui_click()
		_refresh_card_highlights()
		_refresh_banner()
		_update_ghost_visual()


func _try_remove_at(world_pos: Vector2) -> bool:
	if _zone_kind == "yard":
		var idx: int = _find_yard_item_at(world_pos, 24.0)
		if idx < 0 or idx >= FluffSystem.yard_decor_placements.size():
			return false
		var entry: Dictionary = FluffSystem.yard_decor_placements[idx]
		var old_pos := Vector2(float(entry.get("x", world_pos.x)), float(entry.get("y", world_pos.y)))
		if FluffSystem.remove_yard_decor(idx):
			AudioSystem.play_bubble_pop()
			if _world_preview != null:
				_world_preview.spawn_sparkle_burst(old_pos, Color(1.0, 0.92, 0.78, 0.92))
			return true
		return false

	var found: Dictionary = _find_interior_item_at(world_pos, 24.0)
	var fkind: String = str(found.get("kind", ""))
	var fpos: Vector2 = found.get("pos", world_pos) as Vector2
	if fkind == "furniture":
		var fidx: int = int(found.get("furn_index", -1))
		if fidx < 0 or fidx >= FluffSystem.nest_furniture_placements.size():
			return false
		if FluffSystem.remove_nest_furniture(fidx):
			AudioSystem.play_bubble_pop()
			if _world_preview != null:
				_world_preview.spawn_sparkle_burst(fpos, Color(1.0, 0.92, 0.78, 0.92))
			return true
		return false
	if fkind == "trophy":
		var fid: String = str(found.get("id", ""))
		if fid.is_empty():
			return false
		var res: Dictionary = FluffSystem.toggle_nest_decor(fid)
		if bool(res.get("ok", false)):
			AudioSystem.play_bubble_pop()
			if _world_preview != null:
				_world_preview.spawn_sparkle_burst(fpos, Color(1.0, 0.92, 0.78, 0.92))
			return true
	return false


func _build_ui() -> void:
	# ── 1. Compact Top Storybook Banner ──
	_top_banner = PanelContainer.new()
	_top_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_top_banner.mouse_filter = Control.MOUSE_FILTER_STOP
	_top_banner.mouse_force_pass_scroll_events = false
	_top_banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
	add_child(_top_banner)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 14)
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_top_banner.add_child(top_hbox)

	var text_col := VBoxContainer.new()
	text_col.add_theme_constant_override("separation", 2)
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_hbox.add_child(text_col)

	_title_lbl = PopuhovoTheme.make_label("Обустройство Попухово", 16, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.95))
	_title_lbl.add_theme_constant_override("outline_size", 2)
	text_col.add_child(_title_lbl)

	_hint_lbl = PopuhovoTheme.make_label("Ставь украшения по всему Попухово · Нажми — поставить · Правый щелчок — убрать · [B]/[Esc] — готово", 12, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_hint_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	text_col.add_child(_hint_lbl)

	_goto_yard_btn = _make_compact_action_btn("К гнезду", 13, Vector2(106, 36))
	_goto_yard_btn.visible = false
	_goto_yard_btn.pressed.connect(_teleport_to_yard)
	top_hbox.add_child(_goto_yard_btn)

	_done_btn = PopuhovoTheme.make_button("Готово [B]", "", 14, Vector2(118, 38), 18)
	_done_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_done_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_done_btn.pressed.connect(close_build_mode)
	top_hbox.add_child(_done_btn)

	# ── 2. Bottom Oak-and-Parchment Palette Dock ──
	_bottom_dock = PanelContainer.new()
	_bottom_dock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_dock.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_dock.mouse_force_pass_scroll_events = false
	_bottom_dock.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(24, 16))
	add_child(_bottom_dock)

	var dock_vbox := VBoxContainer.new()
	dock_vbox.add_theme_constant_override("separation", 6)
	dock_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottom_dock.add_child(dock_vbox)

	# Interior-only compact top strip: Furniture/Trophies tabs + 4 Room Theme swatch pills
	_interior_top_bar = HBoxContainer.new()
	_interior_top_bar.add_theme_constant_override("separation", 6)
	_interior_top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_interior_top_bar.visible = false
	dock_vbox.add_child(_interior_top_bar)

	_tab_furniture_btn = _make_mini_pill_btn("Мебель (0/%d)" % NEST_FURNITURE_LIMIT)
	_tab_furniture_btn.tooltip_text = "Уютная мебель для всех этажей Королевского гнёздышка"
	_tab_furniture_btn.pressed.connect(func() -> void: _select_interior_tab("furniture"))
	_interior_top_bar.add_child(_tab_furniture_btn)

	_tab_trophies_btn = _make_mini_pill_btn("★ Трофеи")
	_tab_trophies_btn.tooltip_text = "Памятные украшения и награды Попухово"
	_tab_trophies_btn.pressed.connect(func() -> void: _select_interior_tab("trophies"))
	_interior_top_bar.add_child(_tab_trophies_btn)

	var top_div := ColorRect.new()
	top_div.custom_minimum_size = Vector2(2.0, 22.0)
	top_div.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_div.color = Color(0.45, 0.27, 0.13, 0.45)
	top_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interior_top_bar.add_child(top_div)

	var theme_lbl := PopuhovoTheme.make_label("✦ Стиль:", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	theme_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	theme_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_interior_top_bar.add_child(theme_lbl)

	_theme_pills_row = HBoxContainer.new()
	_theme_pills_row.add_theme_constant_override("separation", 5)
	_theme_pills_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_interior_top_bar.add_child(_theme_pills_row)

	_theme_pill_buttons.clear()
	for tdef: Dictionary in FluffSystem.NEST_THEMES:
		var tid: String = str(tdef.get("id", ""))
		var tname: String = str(tdef.get("name", tid))
		var tdesc: String = str(tdef.get("desc", ""))
		var swatch_v: Variant = tdef.get("swatch", Color("#d69a5c"))
		var swatch_col: Color = swatch_v if swatch_v is Color else Color("#d69a5c")
		var tbtn := _make_theme_pill_btn(tname, swatch_col, tdesc)
		tbtn.pressed.connect(func() -> void: _select_nest_theme(tid))
		_theme_pills_row.add_child(tbtn)
		_theme_pill_buttons[tid] = tbtn

	var dock_hbox := HBoxContainer.new()
	dock_hbox.add_theme_constant_override("separation", 10)
	dock_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dock_vbox.add_child(dock_hbox)

	# Left column: Move & Remove tool toggle pills
	var tools_col := VBoxContainer.new()
	tools_col.add_theme_constant_override("separation", 6)
	tools_col.alignment = BoxContainer.ALIGNMENT_CENTER
	tools_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dock_hbox.add_child(tools_col)

	_move_tool_btn = _make_tool_pill("Двигать")
	_move_tool_btn.tooltip_text = "Переставить предмет: нажми взять, нажми поставить"
	_move_tool_btn.pressed.connect(func() -> void: _set_tool_mode("move"))
	tools_col.add_child(_move_tool_btn)

	_remove_tool_btn = _make_tool_pill("Убрать")
	_remove_tool_btn.tooltip_text = "Убрать поставленный предмет (или правый щелчок по предмету)"
	_remove_tool_btn.pressed.connect(func() -> void: _set_tool_mode("remove"))
	tools_col.add_child(_remove_tool_btn)

	# Subtle warm oak divider
	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(2.0, 68.0)
	div.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	div.color = Color(0.45, 0.27, 0.13, 0.45)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_hbox.add_child(div)

	# Horizontal scrollable palette row of 64x74 item cards flanked by ◀ / ▶ arrows
	var palette_wrap := HBoxContainer.new()
	palette_wrap.add_theme_constant_override("separation", 6)
	palette_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	palette_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dock_hbox.add_child(palette_wrap)

	_palette_left_btn = PopuhovoTheme.make_arrow_button("◀", "Листать предметы влево", Vector2(34, 48))
	_palette_left_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_palette_left_btn.pressed.connect(func() -> void: _step_palette_scroll(-180))
	palette_wrap.add_child(_palette_left_btn)

	_palette_scroll = ScrollContainer.new()
	_palette_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_palette_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_palette_scroll.custom_minimum_size = Vector2(490.0, 82.0)
	_palette_scroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	PopuhovoTheme.style_scroll_container(_palette_scroll)
	_palette_scroll.gui_input.connect(_on_palette_scroll_gui_input)
	_palette_scroll.sort_children.connect(_on_palette_scroll_sorted)
	_palette_scroll.resized.connect(_update_palette_arrow_states)
	var pal_hbar: HScrollBar = _palette_scroll.get_h_scroll_bar()
	if pal_hbar != null:
		pal_hbar.value_changed.connect(func(_v: float) -> void: _update_palette_arrow_states())
		pal_hbar.changed.connect(_update_palette_arrow_states)
	palette_wrap.add_child(_palette_scroll)

	_palette_row = HBoxContainer.new()
	_palette_row.add_theme_constant_override("separation", 6)
	_palette_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_palette_scroll.add_child(_palette_row)

	_palette_right_btn = PopuhovoTheme.make_arrow_button("▶", "Листать предметы вправо", Vector2(34, 48))
	_palette_right_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_palette_right_btn.pressed.connect(func() -> void: _step_palette_scroll(180))
	palette_wrap.add_child(_palette_right_btn)


func _make_compact_action_btn(label_text: String, font_size: int, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 14, 7, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 14, 7, true))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 14, 7, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_tool_pill(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(108.0, 34.0)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_pill_box(bg_col: Color, border_col: Color, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _make_mini_pill_box(bg_col: Color, border_col: Color, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_mini_pill_btn(label_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(0.0, 26.0)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_swatch_texture(col: Color) -> ImageTexture:
	var sz: int = 12
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var border_col := Color("#3B2212")
	var hi_col := col.lightened(0.22)
	for y in range(sz):
		for x in range(sz):
			if (x == 0 or x == sz - 1) and (y == 0 or y == sz - 1):
				continue
			var is_border: bool = (
				x == 0 or x == sz - 1 or y == 0 or y == sz - 1
				or ((x == 1 or x == sz - 2) and (y == 1 or y == sz - 2))
			)
			if is_border:
				img.set_pixel(x, y, border_col)
			elif y <= 3 and x >= 2 and x <= sz - 3:
				img.set_pixel(x, y, hi_col)
			else:
				img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _make_theme_pill_btn(label_text: String, swatch_col: Color, desc_text: String) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.icon = _make_swatch_texture(swatch_col)
	btn.custom_minimum_size = Vector2(0.0, 26.0)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.tooltip_text = desc_text
	btn.add_theme_constant_override("h_separation", 6)
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	return btn


func _refresh_interior_bar() -> void:
	if _interior_top_bar == null:
		return
	var show_bar: bool = (_zone_kind == "interior")
	_interior_top_bar.visible = show_bar
	if not show_bar:
		return
	if _tab_furniture_btn != null:
		var fcnt: int = FluffSystem.nest_furniture_placements.size()
		_tab_furniture_btn.text = "Мебель (%d/%d)" % [fcnt, NEST_FURNITURE_LIMIT]
		var f_on: bool = (_interior_tab == "furniture")
		var f_bg := Color("#FFF2B8") if f_on else Color("#F5E6C8")
		var f_br := Color("#E5A924") if f_on else Color("#8A5A2B")
		var f_bw: int = 2 if f_on else 1
		_tab_furniture_btn.add_theme_stylebox_override("normal", _make_mini_pill_box(f_bg, f_br, f_bw))
		_tab_furniture_btn.add_theme_stylebox_override("hover", _make_mini_pill_box(f_bg.lightened(0.05), Color("#F0BE3A"), f_bw))
		_tab_furniture_btn.add_theme_stylebox_override("pressed", _make_mini_pill_box(f_bg.darkened(0.05), f_br, f_bw))
	if _tab_trophies_btn != null:
		var t_on: bool = (_interior_tab == "trophies")
		var t_bg := Color("#FFF2B8") if t_on else Color("#F5E6C8")
		var t_br := Color("#E5A924") if t_on else Color("#8A5A2B")
		var t_bw: int = 2 if t_on else 1
		_tab_trophies_btn.add_theme_stylebox_override("normal", _make_mini_pill_box(t_bg, t_br, t_bw))
		_tab_trophies_btn.add_theme_stylebox_override("hover", _make_mini_pill_box(t_bg.lightened(0.05), Color("#F0BE3A"), t_bw))
		_tab_trophies_btn.add_theme_stylebox_override("pressed", _make_mini_pill_box(t_bg.darkened(0.05), t_br, t_bw))
	_refresh_theme_pills()


func _refresh_theme_pills() -> void:
	var active_theme: String = FluffSystem.nest_theme
	for k in _theme_pill_buttons.keys():
		var tid: String = str(k)
		var btn: Button = _theme_pill_buttons[k] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		var is_on: bool = (tid == active_theme)
		var bg := Color("#FFF5C8") if is_on else Color("#F5E6C8")
		var br := Color("#E5A924") if is_on else Color("#8A5A2B")
		var bw: int = 2 if is_on else 1
		btn.add_theme_stylebox_override("normal", _make_mini_pill_box(bg, br, bw))
		btn.add_theme_stylebox_override("hover", _make_mini_pill_box(bg.lightened(0.05), Color("#F0BE3A"), bw))
		btn.add_theme_stylebox_override("pressed", _make_mini_pill_box(bg.darkened(0.05), br, bw))


func _make_card_box(bg_col: Color, border_col: Color, border_w: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	sb.content_margin_top = 4
	sb.content_margin_bottom = 3
	return sb


func _refresh_tool_styles() -> void:
	if _move_tool_btn != null:
		var m_on: bool = (_tool_mode == "move")
		var m_bg := Color("#FFF2B8") if m_on else Color("#F5E6C8")
		var m_br := Color("#E5A924") if m_on else Color("#8A5A2B")
		var m_bw: int = 3 if m_on else 2
		_move_tool_btn.add_theme_stylebox_override("normal", _make_pill_box(m_bg, m_br, m_bw))
		_move_tool_btn.add_theme_stylebox_override("hover", _make_pill_box(m_bg.lightened(0.06), Color("#F0BE3A"), m_bw))
		_move_tool_btn.add_theme_stylebox_override("pressed", _make_pill_box(m_bg.darkened(0.05), m_br, m_bw))

	if _remove_tool_btn != null:
		var r_on: bool = (_tool_mode == "remove")
		var r_bg := Color("#FFD5CC") if r_on else Color("#F5E6C8")
		var r_br := Color("#D84A3A") if r_on else Color("#8A5A2B")
		var r_bw: int = 3 if r_on else 2
		_remove_tool_btn.add_theme_stylebox_override("normal", _make_pill_box(r_bg, r_br, r_bw))
		_remove_tool_btn.add_theme_stylebox_override("hover", _make_pill_box(r_bg.lightened(0.05), Color("#E05A4A"), r_bw))
		_remove_tool_btn.add_theme_stylebox_override("pressed", _make_pill_box(r_bg.darkened(0.05), r_br, r_bw))


func _refresh_banner() -> void:
	if _title_lbl == null or _hint_lbl == null:
		return
	if _zone_kind == "yard":
		var cnt: int = FluffSystem.yard_decor_placements.size()
		_title_lbl.text = "Обустройство Попухово (%d/%d)" % [cnt, YARD_LIMIT]
		if _goto_yard_btn != null and _active_world is PopuhovoVillageScene:
			_goto_yard_btn.visible = _get_player_yard_distance(_active_world as PopuhovoVillageScene) > 160.0
	else:
		var fl: int = _get_interior_floor()
		var fl_name: String = "Погребок" if fl == 0 else ("Этаж %d" % fl)
		var fcnt: int = FluffSystem.nest_furniture_placements.size()
		_title_lbl.text = "Обустройство гнёздышка · %s (%d/%d)" % [fl_name, fcnt, NEST_FURNITURE_LIMIT]
		if _goto_yard_btn != null:
			_goto_yard_btn.visible = false

	if _tool_mode == "move":
		if _moving_yard_index >= 0 or _moving_interior_furn_index >= 0 or not _moving_interior_id.is_empty():
			_hint_lbl.text = "Нажми — поставить на новое место · Правый щелчок — отменить перенос · [B]/[Esc] — готово"
		else:
			_hint_lbl.text = "Нажми на предмет на полянке или в комнате, чтобы передвинуть · [B]/[Esc] — готово"
	elif _tool_mode == "remove":
		_hint_lbl.text = "Нажми на предмет, чтобы убрать · [B]/[Esc] — готово"
	elif _zone_kind == "yard":
		_hint_lbl.text = "Ставь украшения по всему Попухово · Нажми — поставить · Правый щелчок — убрать · [B]/[Esc] — готово"
	else:
		_hint_lbl.text = "Нажми — поставить · Правый щелчок — убрать · [B]/[Esc] — готово"
	call_deferred("_sync_layout")


func _get_yard_locked_tooltip(decor_id: String) -> String:
	if decor_id in ["village_swing", "village_bench", "village_fountain", "village_arch", "village_statue"]:
		return "У Шустрика-Менялы (Радужные пуговки)"
	if decor_id == "yard_swing" or decor_id == "yard_feeder":
		return "У Шустрика-Менялы"
	if decor_id == "giant_prize_pumpkin":
		return "Вырасти в Оранжерее"
	return "Откроется в приключениях"


func _get_interior_locked_tooltip(d: Dictionary) -> String:
	var st: String = str(d.get("source_type", ""))
	if st == "craft_item":
		var iid: String = str(d.get("item_id", ""))
		var idef: Dictionary = DataRegistry.get_item(iid)
		var iname: String = DataRegistry.loc(str(idef.get("name_key", iid)))
		return "Смастери или найди: %s" % iname
	if st == "friendship":
		var vid: String = str(d.get("villager", ""))
		var pdef: Dictionary = DataRegistry.get_popushok(vid)
		var vname: String = DataRegistry.loc(str(pdef.get("name_key", vid)))
		return "Дружба %d ♥ (%s)" % [int(d.get("hearts", 5)), vname]
	if st == "year_complete":
		return "Проживи полный год в Попухово"
	if st == "milestone":
		var ms: String = str(d.get("milestone", ""))
		if ms == "wild_groom_7":
			return "Причеши всех 7 диких попушков"
		if ms == "aurora_beacon":
			return "Зажги Маяк Северного сияния"
		if ms == "year_complete":
			return "Проживи полный год в Попухово"
	return "Особая награда Попухово"


func _count_yard_placed(decor_id: String) -> int:
	var c: int = 0
	for entry: Dictionary in FluffSystem.yard_decor_placements:
		if str(entry.get("id", "")) == decor_id:
			c += 1
	return c


func _count_furniture_placed(furn_id: String) -> int:
	var c: int = 0
	for entry: Dictionary in FluffSystem.nest_furniture_placements:
		if str(entry.get("id", "")) == furn_id:
			c += 1
	return c


func _count_furniture_placed_on_floor(furn_id: String, floor_idx: int) -> int:
	var c: int = 0
	for entry: Dictionary in FluffSystem.nest_furniture_placements:
		if str(entry.get("id", "")) == furn_id and int(entry.get("floor", 1)) == floor_idx:
			c += 1
	return c


func _rebuild_palette() -> void:
	if _palette_row == null:
		return
	var saved_scroll: int = _pending_palette_scroll if _pending_palette_scroll >= 0 else (_palette_scroll.scroll_horizontal if _palette_scroll != null else 0)
	_cancel_palette_scroll_tween()
	for c in _palette_row.get_children():
		_palette_row.remove_child(c)
		c.queue_free()
	_card_buttons.clear()

	var cards_spec: Array[Dictionary] = []
	if _zone_kind == "yard":
		for entry: Dictionary in FluffSystem.YARD_DECOR_CATALOG:
			var yid: String = str(entry.get("id", ""))
			var full_name: String = str(entry.get("name", yid))
			var short_name: String = str(YARD_SHORT_NAMES.get(yid, full_name))
			var unlocked: bool = FluffSystem.is_yard_decor_unlocked(yid)
			var cnt: int = _count_yard_placed(yid)
			var tip: String = full_name if unlocked else "Закрыто: %s — %s" % [full_name, _get_yard_locked_tooltip(yid)]
			var badge: String = ("×%d" % cnt) if (unlocked and cnt > 0) else ("" if unlocked else "Закр.")
			cards_spec.append({
				"id": yid,
				"label": short_name,
				"sprite": str(entry.get("sprite", "")),
				"unlocked": unlocked,
				"badge": badge,
				"badge_is_check": false,
				"tooltip": tip,
				"lock_hint": _get_yard_locked_tooltip(yid),
			})
	elif _interior_tab == "furniture":
		var cur_fl: int = _get_interior_floor()
		for entry: Dictionary in FluffSystem.NEST_FURNITURE_CATALOG:
			var fid: String = str(entry.get("id", ""))
			var full_name: String = str(entry.get("name", fid))
			var short_name: String = str(FURN_SHORT_NAMES.get(fid, full_name))
			var cnt_total: int = _count_furniture_placed(fid)
			var cnt_floor: int = _count_furniture_placed_on_floor(fid, cur_fl)
			var tip: String = full_name
			if bool(entry.get("light", false)):
				tip += " · тёплый свет"
			elif bool(entry.get("is_rug", false)):
				tip += " · стелется на пол"
			if cnt_total > 0:
				tip += " (в гнёздышке: %d, на этом этаже: %d)" % [cnt_total, cnt_floor]
			var badge: String = ("×%d" % cnt_total) if cnt_total > 0 else ""
			cards_spec.append({
				"id": fid,
				"label": short_name,
				"sprite": str(entry.get("sprite", "")),
				"unlocked": true,
				"badge": badge,
				"badge_is_check": false,
				"tooltip": tip,
				"lock_hint": "",
			})
	else:
		var unlocked_list: Array[Dictionary] = []
		var locked_list: Array[Dictionary] = []
		for d: Dictionary in DataRegistry.nest_decor:
			var did: String = str(d.get("id", ""))
			var full_name: String = DataRegistry.loc(str(d.get("name_key", did)))
			var usable: bool = _is_interior_item_usable(did)
			var placed: bool = FluffSystem.is_nest_decor_placed(did)
			var lock_hint: String = _get_interior_locked_tooltip(d)
			var desc: String = DataRegistry.loc(str(d.get("desc_key", "")))
			var tip: String = ("%s — %s" % [full_name, desc]) if usable else ("Закрыто: %s — %s" % [full_name, lock_hint])
			var raw_spr: String = str(d.get("sprite", ""))
			var spr_path: String = raw_spr if raw_spr.begins_with("res://") else ("%s%s" % [INT_DIR, raw_spr]).simplify_path()
			var item_spec: Dictionary = {
				"id": did,
				"label": full_name,
				"sprite": spr_path,
				"unlocked": usable,
				"badge": "✓" if placed else ("" if usable else "Закр."),
				"badge_is_check": placed,
				"tooltip": tip,
				"lock_hint": lock_hint,
			}
			if usable:
				unlocked_list.append(item_spec)
			else:
				locked_list.append(item_spec)
		for u: Dictionary in unlocked_list:
			cards_spec.append(u)
		for l: Dictionary in locked_list:
			cards_spec.append(l)

	for spec: Dictionary in cards_spec:
		var card_btn: Button = _create_palette_card(spec)
		_palette_row.add_child(card_btn)
		_card_buttons[str(spec.get("id", ""))] = card_btn

	PopuhovoTheme.set_scroll_children_pass(_palette_row)

	# Fit scroll container width cleanly to the items (up to viewport cap)
	var item_count: int = maxi(1, cards_spec.size())
	var ideal_w: float = float(item_count) * 70.0 + 4.0
	var max_w: float = maxf(260.0, get_viewport_rect().size.x - 320.0)
	_palette_scroll.custom_minimum_size = Vector2(minf(ideal_w, max_w), 82.0)

	_pending_palette_scroll = saved_scroll
	_palette_scroll.scroll_horizontal = saved_scroll
	_refresh_card_highlights()
	call_deferred("_sync_layout")
	call_deferred("_apply_pending_palette_scroll")


func _on_palette_scroll_sorted() -> void:
	if _pending_palette_scroll >= 0:
		_apply_pending_palette_scroll()
	else:
		_update_palette_arrow_states()


func _apply_pending_palette_scroll() -> void:
	if _palette_scroll == null or not is_instance_valid(_palette_scroll):
		return
	if _pending_palette_scroll >= 0:
		var target: int = _pending_palette_scroll
		_pending_palette_scroll = -1
		var hbar: HScrollBar = _palette_scroll.get_h_scroll_bar()
		var max_h: int = int(maxf(0.0, hbar.max_value - hbar.page)) if hbar != null else target
		_palette_scroll.scroll_horizontal = clampi(target, 0, max_h)
	_update_palette_arrow_states()


func _step_palette_scroll(delta_px: int) -> void:
	if _palette_scroll == null or not is_instance_valid(_palette_scroll):
		return
	AudioSystem.play_ui_click()
	_pending_palette_scroll = -1
	var hbar: HScrollBar = _palette_scroll.get_h_scroll_bar()
	var max_h: int = int(maxf(0.0, hbar.max_value - hbar.page)) if hbar != null else 0
	var base_pos: int = _palette_scroll.scroll_horizontal
	if _palette_scroll_tween != null and _palette_scroll_tween.is_valid() and _palette_scroll_tween.is_running():
		base_pos = _palette_scroll_target
		_palette_scroll_tween.kill()
	var target: int = clampi(base_pos + delta_px, 0, max_h)
	_palette_scroll_target = target
	_palette_scroll_tween = create_tween()
	_palette_scroll_tween.tween_property(_palette_scroll, "scroll_horizontal", target, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_palette_scroll_tween.finished.connect(_update_palette_arrow_states)
	_update_palette_arrow_states()


func _update_palette_arrow_states() -> void:
	if _palette_scroll == null or _palette_left_btn == null or _palette_right_btn == null:
		return
	var hbar: HScrollBar = _palette_scroll.get_h_scroll_bar()
	var max_h: float = maxf(0.0, hbar.max_value - hbar.page) if hbar != null else 0.0
	var cur_h: float = float(_palette_scroll.scroll_horizontal)
	var can_scroll: bool = max_h > 2.0
	_palette_left_btn.disabled = (not can_scroll) or (cur_h <= 1.0)
	_palette_right_btn.disabled = (not can_scroll) or (cur_h >= max_h - 1.0)


func _create_palette_card(spec: Dictionary) -> Button:
	var item_id: String = str(spec.get("id", ""))
	var unlocked: bool = bool(spec.get("unlocked", false))
	var sprite_path: String = str(spec.get("sprite", ""))
	var label_text: String = str(spec.get("label", item_id))
	var badge_text: String = str(spec.get("badge", ""))
	var badge_is_check: bool = bool(spec.get("badge_is_check", false))
	var lock_hint: String = str(spec.get("lock_hint", ""))

	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(78.0, 76.0)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if unlocked else Control.CURSOR_ARROW
	btn.tooltip_text = str(spec.get("tooltip", label_text))
	btn.set_meta("unlocked", unlocked)

	# Inner content stack (icon NEAREST + name LINEAR)
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 3.0
	vbox.offset_right = -3.0
	vbox.offset_top = 4.0
	vbox.offset_bottom = -3.0
	vbox.add_theme_constant_override("separation", 2)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var icon_rect := TextureRect.new()
	icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_rect.custom_minimum_size = Vector2(36.0, 36.0)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
		icon_rect.texture = load(sprite_path) as Texture2D
	if not unlocked:
		icon_rect.modulate = Color(0.42, 0.38, 0.36, 0.70)
	vbox.add_child(icon_rect)

	var name_lbl := PopuhovoTheme.make_label(
		label_text,
		10,
		PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.max_lines_visible = 2
	name_lbl.custom_minimum_size = Vector2(72.0, 26.0)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	if not badge_text.is_empty():
		var badge_lbl := PopuhovoTheme.make_label(
			badge_text,
			10,
			Color("#1B7A3E") if badge_is_check else (PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED),
			HORIZONTAL_ALIGNMENT_RIGHT,
			false,
			true
		)
		badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		badge_lbl.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		badge_lbl.offset_left = -28.0
		badge_lbl.offset_right = -4.0
		badge_lbl.offset_top = 2.0
		badge_lbl.offset_bottom = 16.0
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(badge_lbl)

	btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		if not unlocked:
			EventBus.toast_message.emit("Закрыто: %s — %s" % [label_text, lock_hint])
			return
		select_item(item_id)
	)
	return btn


func _refresh_card_highlights() -> void:
	for k in _card_buttons.keys():
		var item_id: String = str(k)
		var btn: Button = _card_buttons[k] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		var unlocked: bool = bool(btn.get_meta("unlocked", true))
		var is_sel: bool = (_tool_mode == "place" and _selected_item_id == item_id and unlocked)
		if is_sel:
			btn.add_theme_stylebox_override("normal", _make_card_box(Color("#FFF7D6"), Color("#F5BA2E"), 3))
			btn.add_theme_stylebox_override("hover", _make_card_box(Color("#FFFBE4"), Color("#FFD24C"), 3))
			btn.add_theme_stylebox_override("pressed", _make_card_box(Color("#FCEEB8"), Color("#E5A620"), 3))
		elif unlocked:
			btn.add_theme_stylebox_override("normal", _make_card_box(Color("#FBF1DC"), Color("#8A5A2B"), 2))
			btn.add_theme_stylebox_override("hover", _make_card_box(Color("#FFF8E8"), Color("#C98E3A"), 2))
			btn.add_theme_stylebox_override("pressed", _make_card_box(Color("#F0DFBD"), Color("#7B4B20"), 2))
		else:
			btn.add_theme_stylebox_override("normal", _make_card_box(Color("#DDD2BE"), Color("#8E7B64"), 2))
			btn.add_theme_stylebox_override("hover", _make_card_box(Color("#E2D8C6"), Color("#9E8A72"), 2))
			btn.add_theme_stylebox_override("pressed", _make_card_box(Color("#D4C8B2"), Color("#8E7B64"), 2))


func _sync_layout() -> void:
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return

	if _top_banner != null:
		_top_banner.reset_size()
		var tneed: Vector2 = _top_banner.get_combined_minimum_size()
		var ts: float = clampf((vp.x - 28.0) / maxf(1.0, tneed.x), 0.55, 1.0)
		_top_banner.size = tneed
		_top_banner.pivot_offset = Vector2(tneed.x * 0.5, 0.0)
		_top_banner.scale = Vector2(ts, ts)
		_top_banner.position = Vector2(roundf((vp.x - tneed.x) * 0.5), 14.0)

	if _bottom_dock != null:
		_bottom_dock.reset_size()
		var bneed: Vector2 = _bottom_dock.get_combined_minimum_size()
		var bs: float = clampf(minf((vp.x - 24.0) / maxf(1.0, bneed.x), (vp.y - 24.0) / maxf(1.0, bneed.y)), 0.55, 1.0)
		_bottom_dock.size = bneed
		_bottom_dock.pivot_offset = Vector2(bneed.x * 0.5, bneed.y)
		_bottom_dock.scale = Vector2(bs, bs)
		_bottom_dock.position = Vector2(roundf((vp.x - bneed.x) * 0.5), roundf(vp.y - bneed.y - 14.0))
	_update_palette_arrow_states()
