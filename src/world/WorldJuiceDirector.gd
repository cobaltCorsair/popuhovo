class_name WorldJuiceDirector
extends Node2D

## Live «Пушистый поток» combo tracker, parabolic magnet item pickups,
## sparkle bursts, and crisp pixel-outlined floating world popups.

const BASE_COMBO_WINDOW: float = 8.0
const STRAWBERRY_COMBO_WINDOW: float = 12.0
const MAGNET_PERK_BONUS_SEC: float = 2.5
const COMBO_BROADCAST_INTERVAL: float = 0.10

const MAGNET_DURATION: float = 0.42
const MAGNET_ARC_HEIGHT: float = 26.0
const POPUP_DURATION: float = 1.10
const POPUP_RISE_PX: float = 26.0

const ICON_RAINBOW_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_hud_crown_gold.png"
const ICON_PUFF := "res://assets/original/ui/icon_action_puff.png"
const ICON_STAR_DUST := "res://assets/original/icons/treasure_star_dust.png"
const ICON_DEFAULT_BERRY := "res://assets/original/icons/berry_strawberry.png"

const LEGACY_ICON_MAP: Dictionary = {
	"item_strawberry.png": "res://assets/original/icons/berry_strawberry.png",
	"item_berry_pie.png": "res://assets/original/icons/dish_berry_pie.png",
	"item_belyash_hot.png": "res://assets/original/icons/item_belyash_hot.png",
	"item_star_dust.png": "res://assets/original/icons/treasure_star_dust.png",
	"item_cloudberry.png": "res://assets/original/icons/berry_cloudberry.png",
	"item_ice_crystal.png": "res://assets/original/icons/forage_ice_crystal.png",
	"item_glow_rain_shroom.png": "res://assets/original/icons/treasure_rain_shroom.png",
	"item_river_pearl.png": "res://assets/original/icons/river_pearl.png",
	"item_rainbow_pebble.png": "res://assets/original/icons/rainbow_pebble.png",
	"item_sea_shell_pearl.png": "res://assets/original/icons/icon_sea_shell_pearl.png",
	"item_sea_kelp.png": "res://assets/original/icons/icon_sea_kelp.png",
	"item_amethyst_gem.png": "res://assets/original/icons/icon_amethyst_gem.png",
	"item_rock_crystal.png": "res://assets/original/icons/icon_rock_crystal.png",
	"item_garnet_gem.png": "res://assets/original/icons/icon_garnet_gem.png",
	"item_deep_relic_lantern.png": "res://assets/original/icons/icon_deep_relic_lantern.png",
	"item_puhtestat_diploma.png": "res://assets/original/icons/icon_puhtestat.png",
	"item_theater_playbill.png": "res://assets/original/icons/icon_theater_poster.png",
	"item_golden_honeyberry.png": "res://assets/original/icons/crop_golden_honeyberry.png",
}


class PopupTextLayer extends Node2D:
	var director: WorldJuiceDirector

	func _init() -> void:
		z_index = 1
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		if director != null:
			director._draw_popup_texts(self)


var _combo_streak: int = 0
var _combo_mult: int = 1
var _combo_timer: float = 0.0
var _combo_max_time: float = BASE_COMBO_WINDOW
var _combo_broadcast_accum: float = 0.0
var _rewarded_mult_3: bool = false
var _rewarded_mult_5: bool = false

var _player_ref: Node2D
var _text_layer: PopupTextLayer
var _tex_cache: Dictionary = {}

var _magnets: Array[Dictionary] = []
var _popups: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _rings: Array[Dictionary] = []


func _init() -> void:
	z_index = 95
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	z_index = 95
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_text_layer = PopupTextLayer.new()
	_text_layer.name = "PopupTextLayer"
	_text_layer.director = self
	add_child(_text_layer)

	if not EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.connect(_on_item_collected)
	if not EventBus.popushok_puffed.is_connected(_on_popushok_puffed):
		EventBus.popushok_puffed.connect(_on_popushok_puffed)
	if not EventBus.trepuh_washed.is_connected(_on_trepuh_washed):
		EventBus.trepuh_washed.connect(_on_trepuh_washed)
	if not EventBus.world_adventure_completed.is_connected(_on_world_adventure_completed):
		EventBus.world_adventure_completed.connect(_on_world_adventure_completed)
	if not EventBus.morning_fair_completed.is_connected(_on_morning_fair_completed):
		EventBus.morning_fair_completed.connect(_on_morning_fair_completed)
	if not EventBus.fluff_juice_popup_requested.is_connected(spawn_juice_popup):
		EventBus.fluff_juice_popup_requested.connect(spawn_juice_popup)
	if not EventBus.return_to_title_requested.is_connected(reset_combo):
		EventBus.return_to_title_requested.connect(reset_combo)
	if not EventBus.new_game_started.is_connected(reset_combo):
		EventBus.new_game_started.connect(reset_combo)


func get_combo_multiplier() -> int:
	return _combo_mult


func get_combo_streak() -> int:
	return _combo_streak


func get_combo_time_ratio() -> float:
	if _combo_timer <= 0.0 or _combo_max_time <= 0.0:
		return 0.0
	return clampf(_combo_timer / _combo_max_time, 0.0, 1.0)


func reset_combo() -> void:
	var was_active: bool = _combo_streak > 0 or _combo_timer > 0.0
	_combo_streak = 0
	_combo_mult = 1
	_combo_timer = 0.0
	_combo_max_time = _compute_combo_window()
	_combo_broadcast_accum = 0.0
	_rewarded_mult_3 = false
	_rewarded_mult_5 = false
	_magnets.clear()
	_popups.clear()
	_sparkles.clear()
	_rings.clear()
	if was_active:
		EventBus.fluff_combo_changed.emit(1, 0, 0.0)
	queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()


func _compute_combo_window() -> float:
	var dur: float = STRAWBERRY_COMBO_WINDOW if FluffSystem.has_flock_companion("strawberry_popuh") else BASE_COMBO_WINDOW
	if FluffSystem.has_museum_perk("magnet_berries"):
		dur += MAGNET_PERK_BONUS_SEC
	return dur


func _find_player() -> Node2D:
	if _player_ref != null and is_instance_valid(_player_ref) and _player_ref.is_inside_tree():
		return _player_ref
	_player_ref = null
	var tree: SceneTree = get_tree()
	if tree != null:
		var grouped: Node = tree.get_first_node_in_group("player")
		if grouped is Node2D:
			_player_ref = grouped as Node2D
			return _player_ref
	var p: Node = get_parent()
	if p != null:
		var sib: Node = p.get_node_or_null("PlayerPopushok")
		if sib is Node2D:
			_player_ref = sib as Node2D
			return _player_ref
		var prop_val: Variant = p.get("player")
		if prop_val is Node2D and is_instance_valid(prop_val as Node2D):
			_player_ref = prop_val as Node2D
			return _player_ref
	return null


func _get_player_center() -> Vector2:
	var pl: Node2D = _find_player()
	if pl != null:
		return pl.global_position + Vector2(0.0, -10.0)
	return global_position


func _load_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		var cached: Variant = _tex_cache.get(path, null)
		if cached is Texture2D:
			return cached as Texture2D
	var resolved: String = path
	if not ResourceLoader.exists(resolved):
		var fname: String = path.get_file()
		if LEGACY_ICON_MAP.has(fname):
			resolved = str(LEGACY_ICON_MAP[fname])
		else:
			var alt_icon: String = "res://assets/original/icons/%s" % fname
			var alt_ui: String = "res://assets/original/ui/%s" % fname
			if ResourceLoader.exists(alt_icon):
				resolved = alt_icon
			elif ResourceLoader.exists(alt_ui):
				resolved = alt_ui
	if ResourceLoader.exists(resolved):
		var res: Resource = load(resolved)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(resolved)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			var tex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = tex
			return tex
	return null


func _resolve_item_display_name(item_id: String) -> String:
	var item_def: Dictionary = DataRegistry.get_item(item_id)
	var name_key: String = str(item_def.get("name_key", ""))
	if not name_key.is_empty():
		var localized: String = DataRegistry.loc(name_key)
		if not localized.is_empty() and localized != name_key:
			return localized
	var fallback_name: String = str(item_def.get("name", ""))
	if not fallback_name.is_empty():
		return fallback_name
	return item_id


func _resolve_item_icon_path(item_id: String) -> String:
	var item_def: Dictionary = DataRegistry.get_item(item_id)
	var icon_path: String = str(item_def.get("icon", ""))
	if not icon_path.is_empty():
		return icon_path
	return ICON_DEFAULT_BERRY


func trigger_combo_hit(world_pos: Vector2, label: String = "") -> void:
	if not is_inside_tree():
		return
	var prev_mult: int = _combo_mult
	_combo_streak += 1
	_combo_max_time = _compute_combo_window()
	_combo_timer = _combo_max_time
	@warning_ignore("integer_division")
	var step_bonus: int = int(_combo_streak / 2)
	_combo_mult = clampi(1 + step_bonus, 1, 5)
	_combo_broadcast_accum = 0.0

	FluffSystem.record_day_max("combo_best", _combo_mult)
	EventBus.fluff_combo_changed.emit(_combo_mult, _combo_streak, 1.0)

	var hit_pos: Vector2 = world_pos if world_pos != Vector2.ZERO else _get_player_center()
	var plaza_boost: bool = FluffSystem.get_village_upgrade_level("plaza") >= 2

	if not label.is_empty():
		spawn_juice_popup(hit_pos + Vector2(0.0, -14.0), label, Color(1.0, 0.94, 0.58, 1.0))

	if _combo_mult >= 3 and not _rewarded_mult_3:
		_rewarded_mult_3 = true
		var bonus3: int = int(ceil(2.0 * 1.3)) if plaza_boost else 2
		FluffSystem.add_rainbow_buttons(bonus3)
		_spawn_sparkle_burst(hit_pos, 18, Color(1.0, 0.90, 0.40, 1.0), true)
		_spawn_ring(hit_pos, Color(1.0, 0.88, 0.36, 0.95), 24.0)
		spawn_juice_popup(
			hit_pos + Vector2(0.0, -24.0),
			"★ ×3! +%d пуговок" % bonus3,
			Color(1.0, 0.90, 0.36, 1.0),
			ICON_RAINBOW_BUTTON
		)
		AudioSystem.play_pickup()
	elif _combo_mult >= 5 and not _rewarded_mult_5:
		_rewarded_mult_5 = true
		var bonus5: int = int(ceil(5.0 * 1.3)) if plaza_boost else 5
		FluffSystem.add_rainbow_buttons(bonus5)
		_spawn_sparkle_burst(hit_pos, 26, Color(1.0, 0.84, 0.26, 1.0), true)
		_spawn_ring(hit_pos, Color(1.0, 0.84, 0.26, 0.98), 32.0)
		spawn_juice_popup(
			hit_pos + Vector2(0.0, -28.0),
			"★ ×5! +%d пуговок" % bonus5,
			Color(1.0, 0.84, 0.26, 1.0),
			ICON_CROWN_GOLD
		)
		AudioSystem.play_celebrate_chord()
	elif _combo_mult > prev_mult and _combo_mult >= 2:
		_spawn_sparkle_burst(hit_pos, 10, Color(1.0, 0.94, 0.62, 1.0), false)
		spawn_juice_popup(
			hit_pos + Vector2(0.0, -22.0),
			"★ ×%d!" % _combo_mult,
			Color(1.0, 0.92, 0.46, 1.0),
			ICON_PUFF
		)


func spawn_juice_popup(
	world_pos: Vector2,
	text: String,
	col: Color = Color(1.0, 0.93, 0.56, 1.0),
	icon_path: String = ""
) -> void:
	if text.is_empty() or not is_inside_tree():
		return
	var local_start: Vector2 = to_local(world_pos)
	# Stack cleanly if another fresh popup occupies the same spot
	for existing: Dictionary in _popups:
		var e_age: float = float(existing.get("age", 1.0))
		if e_age < 0.32:
			var e_pos: Vector2 = existing.get("pos", Vector2.ZERO) as Vector2
			if e_pos.distance_to(local_start) < 13.0:
				local_start.y -= 11.0
	var tex: Texture2D = _load_tex(icon_path)
	_popups.append({
		"pos": local_start,
		"start_pos": local_start,
		"text": text,
		"color": col,
		"tex": tex,
		"age": 0.0,
		"dur": POPUP_DURATION,
	})
	while _popups.size() > 24:
		_popups.pop_front()
	queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()


func _spawn_magnet_pickup(origin_world: Vector2, tex: Texture2D, delay: float = 0.0) -> void:
	if tex == null:
		return
	var offset := Vector2(randf_range(-26.0, 26.0), randf_range(-20.0, 8.0))
	var start_local: Vector2 = to_local(origin_world + offset)
	_magnets.append({
		"start": start_local,
		"pos": start_local,
		"tex": tex,
		"age": -delay,
		"dur": MAGNET_DURATION,
		"arc": MAGNET_ARC_HEIGHT + randf_range(-3.0, 4.0),
		"trail_cd": 0.0,
	})
	while _magnets.size() > 28:
		_magnets.pop_front()
	queue_redraw()


func _spawn_sparkle_burst(world_pos: Vector2, count: int, base_col: Color, golden_accent: bool) -> void:
	var origin_local: Vector2 = to_local(world_pos)
	for i: int in range(count):
		var ang: float = (TAU * float(i) / float(maxi(1, count))) + randf_range(-0.28, 0.28)
		var spd: float = randf_range(16.0, 48.0) if golden_accent else randf_range(12.0, 32.0)
		var pcol: Color = base_col
		if golden_accent and (i % 3 == 0):
			pcol = Color(1.0, 0.98, 0.86, 1.0)
		_sparkles.append({
			"pos": origin_local + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0)),
			"vel": Vector2(cos(ang), sin(ang)) * spd + Vector2(0.0, -10.0),
			"color": pcol,
			"size": randf_range(1.6, 3.0) if golden_accent else randf_range(1.2, 2.2),
			"age": 0.0,
			"dur": randf_range(0.34, 0.68),
			"star": (i % 2 == 0),
		})
	while _sparkles.size() > 96:
		_sparkles.pop_front()
	queue_redraw()


func _spawn_ring(world_pos: Vector2, col: Color, max_radius: float = 16.0) -> void:
	_rings.append({
		"pos": to_local(world_pos),
		"color": col,
		"max_r": max_radius,
		"age": 0.0,
		"dur": 0.34,
	})
	while _rings.size() > 16:
		_rings.pop_front()
	queue_redraw()


func _on_item_collected(item_id: String, amount: int) -> void:
	if amount <= 0 or not is_inside_tree():
		return
	var player_center: Vector2 = _get_player_center()
	var icon_path: String = _resolve_item_icon_path(item_id)
	var item_tex: Texture2D = _load_tex(icon_path)
	var item_name: String = _resolve_item_display_name(item_id)

	var visual_count: int = clampi(amount, 1, 3)
	for i: int in range(visual_count):
		_spawn_magnet_pickup(player_center, item_tex, float(i) * 0.055)

	spawn_juice_popup(
		player_center + Vector2(randf_range(-5.0, 5.0), -14.0),
		"+%d %s" % [amount, item_name],
		Color(1.0, 0.96, 0.72, 1.0),
		icon_path
	)
	trigger_combo_hit(player_center, "")


func _on_popushok_puffed(origin: Vector2, _species_id: String) -> void:
	if not is_inside_tree():
		return
	var pos: Vector2 = origin + Vector2(0.0, -8.0)
	_spawn_sparkle_burst(pos, 7, Color(1.0, 0.95, 0.80, 0.92), false)
	_spawn_ring(pos, Color(1.0, 0.94, 0.76, 0.72), 16.0)
	trigger_combo_hit(pos, "")


func _on_trepuh_washed(_npc_id: String) -> void:
	if not is_inside_tree():
		return
	var pos: Vector2 = _get_player_center()
	_spawn_sparkle_burst(pos, 14, Color(0.66, 0.94, 1.0, 0.96), true)
	_spawn_ring(pos, Color(0.72, 0.96, 1.0, 0.85), 22.0)
	spawn_juice_popup(pos + Vector2(0.0, -16.0), "♥ Пух отмыт!", Color(0.78, 0.98, 1.0, 1.0), ICON_PUFF)
	trigger_combo_hit(pos, "")


func _on_world_adventure_completed(_kind: String, reward_buttons: int) -> void:
	if not is_inside_tree():
		return
	var pos: Vector2 = _get_player_center()
	_spawn_sparkle_burst(pos, 18, Color(1.0, 0.90, 0.42, 1.0), true)
	_spawn_ring(pos, Color(1.0, 0.88, 0.36, 0.92), 26.0)
	if reward_buttons > 0:
		spawn_juice_popup(
			pos + Vector2(0.0, -16.0),
			"+%d пуговок ★" % reward_buttons,
			Color(1.0, 0.91, 0.40, 1.0),
			ICON_RAINBOW_BUTTON
		)
	else:
		spawn_juice_popup(pos + Vector2(0.0, -16.0), "★ Приключение!", Color(1.0, 0.92, 0.50, 1.0), ICON_STAR_DUST)
	trigger_combo_hit(pos, "")


func _on_morning_fair_completed(result: Dictionary) -> void:
	if not is_inside_tree():
		return
	var pos: Vector2 = _get_player_center()
	var reward: int = int(result.get("buttons_reward", 0))
	_spawn_sparkle_burst(pos, 20, Color(1.0, 0.88, 0.42, 1.0), true)
	_spawn_ring(pos, Color(1.0, 0.84, 0.34, 0.92), 28.0)
	var txt: String = "+%d пуговок · Ярмарка ★" % reward if reward > 0 else "★ Пух-ярмарка!"
	spawn_juice_popup(pos + Vector2(0.0, -18.0), txt, Color(1.0, 0.90, 0.40, 1.0), ICON_RAINBOW_BUTTON)
	trigger_combo_hit(pos, "")


func _process(delta: float) -> void:
	# 1. Combo rolling timer decay
	if _combo_timer > 0.0:
		_combo_timer = maxf(0.0, _combo_timer - delta)
		if _combo_timer <= 0.0:
			_combo_streak = 0
			_combo_mult = 1
			_rewarded_mult_3 = false
			_rewarded_mult_5 = false
			_combo_broadcast_accum = 0.0
			EventBus.fluff_combo_changed.emit(1, 0, 0.0)
		else:
			_combo_broadcast_accum += delta
			if _combo_broadcast_accum >= COMBO_BROADCAST_INTERVAL:
				_combo_broadcast_accum = 0.0
				EventBus.fluff_combo_changed.emit(_combo_mult, _combo_streak, get_combo_time_ratio())

	var dirty_icons: bool = false
	var dirty_text: bool = false

	# 2. Parabolic magnetic flying pickups
	if not _magnets.is_empty():
		dirty_icons = true
		var target_local: Vector2 = to_local(_get_player_center())
		var i: int = _magnets.size() - 1
		while i >= 0:
			var m: Dictionary = _magnets[i]
			var next_age: float = float(m.get("age", 0.0)) + delta
			m["age"] = next_age
			if next_age < 0.0:
				i -= 1
				continue
			var dur: float = maxf(0.05, float(m.get("dur", MAGNET_DURATION)))
			var t: float = clampf(next_age / dur, 0.0, 1.0)
			var ease_pull: float = pow(t, 1.35)
			var start_p: Vector2 = m.get("start", Vector2.ZERO) as Vector2
			var arc_h: float = float(m.get("arc", MAGNET_ARC_HEIGHT))
			var cur_p: Vector2 = start_p.lerp(target_local, ease_pull)
			cur_p.y -= arc_h * 4.0 * t * (1.0 - t)
			m["pos"] = cur_p

			var tcd: float = float(m.get("trail_cd", 0.0)) - delta
			if tcd <= 0.0 and t < 0.92:
				m["trail_cd"] = 0.075
				_sparkles.append({
					"pos": cur_p + Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0)),
					"vel": Vector2(randf_range(-6.0, 6.0), randf_range(-10.0, -2.0)),
					"color": Color(1.0, 0.95, 0.68, 0.85),
					"size": 1.3,
					"age": 0.0,
					"dur": 0.24,
					"star": false,
				})
			else:
				m["trail_cd"] = tcd

			if t >= 1.0:
				var impact_world: Vector2 = to_global(target_local)
				_spawn_sparkle_burst(impact_world, 8, Color(1.0, 0.94, 0.60, 0.96), false)
				_spawn_ring(impact_world, Color(1.0, 0.94, 0.58, 0.86), 14.0)
				_magnets.remove_at(i)
			i -= 1

	# 3. Floating popups
	if not _popups.is_empty():
		dirty_icons = true
		dirty_text = true
		var pi: int = _popups.size() - 1
		while pi >= 0:
			var p: Dictionary = _popups[pi]
			var next_age: float = float(p.get("age", 0.0)) + delta
			var dur: float = maxf(0.1, float(p.get("dur", POPUP_DURATION)))
			if next_age >= dur:
				_popups.remove_at(pi)
			else:
				p["age"] = next_age
				var t: float = clampf(next_age / dur, 0.0, 1.0)
				var sp: Vector2 = p.get("start_pos", Vector2.ZERO) as Vector2
				var rise: float = POPUP_RISE_PX * (1.0 - pow(1.0 - t, 2.4))
				p["pos"] = sp + Vector2(0.0, -rise)
			pi -= 1

	# 4. Sparkle particles
	if not _sparkles.is_empty():
		dirty_icons = true
		var si: int = _sparkles.size() - 1
		while si >= 0:
			var s: Dictionary = _sparkles[si]
			var next_age: float = float(s.get("age", 0.0)) + delta
			var dur: float = maxf(0.05, float(s.get("dur", 0.45)))
			if next_age >= dur:
				_sparkles.remove_at(si)
			else:
				s["age"] = next_age
				var vel: Vector2 = s.get("vel", Vector2.ZERO) as Vector2
				vel.y += 42.0 * delta
				vel *= (1.0 - minf(0.9, delta * 2.2))
				s["vel"] = vel
				s["pos"] = (s.get("pos", Vector2.ZERO) as Vector2) + vel * delta
			si -= 1

	# 5. Expanding squash-pop rings
	if not _rings.is_empty():
		dirty_icons = true
		var ri: int = _rings.size() - 1
		while ri >= 0:
			var r: Dictionary = _rings[ri]
			var next_age: float = float(r.get("age", 0.0)) + delta
			var dur: float = maxf(0.05, float(r.get("dur", 0.34)))
			if next_age >= dur:
				_rings.remove_at(ri)
			else:
				r["age"] = next_age
			ri -= 1

	if dirty_icons:
		queue_redraw()
	if dirty_text and _text_layer != null:
		_text_layer.queue_redraw()


func _draw() -> void:
	# 1. Expanding golden impact rings
	for r: Dictionary in _rings:
		var t: float = clampf(float(r.get("age", 0.0)) / maxf(0.05, float(r.get("dur", 0.34))), 0.0, 1.0)
		var pos: Vector2 = r.get("pos", Vector2.ZERO) as Vector2
		var max_r: float = float(r.get("max_r", 16.0))
		var col: Color = r.get("color", Color.WHITE) as Color
		var eased: float = 1.0 - pow(1.0 - t, 2.2)
		var rad: float = lerpf(3.0, max_r, eased)
		var alpha: float = (1.0 - t) * col.a
		draw_arc(pos, rad, 0.0, TAU, 20, Color(col.r, col.g, col.b, alpha), 1.4, false)

	# 2. Pixel sparkles & star-cross glints
	for s: Dictionary in _sparkles:
		var t: float = clampf(float(s.get("age", 0.0)) / maxf(0.05, float(s.get("dur", 0.45))), 0.0, 1.0)
		var pos: Vector2 = s.get("pos", Vector2.ZERO) as Vector2
		var col: Color = s.get("color", Color.WHITE) as Color
		var sz: float = float(s.get("size", 2.0)) * (1.0 - 0.55 * t)
		var alpha: float = (1.0 - smoothstep(0.45, 1.0, t)) * col.a
		var draw_col := Color(col.r, col.g, col.b, alpha)
		var px: float = floorf(pos.x)
		var py: float = floorf(pos.y)
		if bool(s.get("star", false)):
			var arm: float = maxf(1.5, sz)
			draw_rect(Rect2(px - arm, py - 0.5, arm * 2.0 + 1.0, 1.0), draw_col)
			draw_rect(Rect2(px - 0.5, py - arm, 1.0, arm * 2.0 + 1.0), draw_col)
			draw_rect(Rect2(px - 0.5, py - 0.5, 1.0, 1.0), Color(1.0, 1.0, 1.0, alpha))
		else:
			draw_rect(Rect2(px - sz * 0.5, py - sz * 0.5, sz, sz), draw_col)

	# 3. Parabolic magnet flying item icons with squash-pop polish
	for m: Dictionary in _magnets:
		var age: float = float(m.get("age", 0.0))
		if age < 0.0:
			continue
		var tex: Texture2D = m.get("tex", null) as Texture2D
		if tex == null:
			continue
		var dur: float = maxf(0.05, float(m.get("dur", MAGNET_DURATION)))
		var t: float = clampf(age / dur, 0.0, 1.0)
		var pos: Vector2 = m.get("pos", Vector2.ZERO) as Vector2
		var sx: float = 1.0
		var sy: float = 1.0
		if t < 0.18:
			var k: float = t / 0.18
			sx = lerpf(0.65, 1.18, k)
			sy = lerpf(1.30, 0.88, k)
		elif t > 0.78:
			var k2: float = (t - 0.78) / 0.22
			sx = lerpf(1.0, 1.24, k2) * (1.0 - 0.45 * k2)
			sy = lerpf(1.0, 0.72, k2) * (1.0 - 0.45 * k2)
		var base_sz: float = 13.0
		var w: float = base_sz * sx
		var h: float = base_sz * sy
		# Soft warm glow halo behind the flying item
		draw_circle(pos, maxf(w, h) * 0.42, Color(1.0, 0.94, 0.62, 0.24 * (1.0 - t * 0.4)))
		var rect := Rect2(floorf(pos.x - w * 0.5), floorf(pos.y - h * 0.5), w, h)
		draw_texture_rect(tex, rect, false, Color(1.0, 1.0, 1.0, 1.0 - smoothstep(0.84, 1.0, t)))

	# 4. Crisp NEAREST icons attached to floating popups (aligned with PopupTextLayer)
	var font: Font = PopuhovoTheme.get_display_font()
	var fsize: int = 7
	for p: Dictionary in _popups:
		var tex: Texture2D = p.get("tex", null) as Texture2D
		if tex == null:
			continue
		var dur: float = maxf(0.1, float(p.get("dur", POPUP_DURATION)))
		var t: float = clampf(float(p.get("age", 0.0)) / dur, 0.0, 1.0)
		var alpha: float = 1.0 - smoothstep(0.62, 1.0, t)
		var pop_scale: float = _popup_scale_for_t(t)
		var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
		var text: String = str(p.get("text", ""))
		var txt_w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize).x if font != null else float(text.length()) * 4.0
		var ico_sz: float = 8.0 * pop_scale
		var total_w: float = ico_sz + 3.0 + txt_w
		var ix: float = floorf(pos.x - total_w * 0.5)
		var iy: float = floorf(pos.y - ico_sz * 0.78)
		draw_texture_rect(tex, Rect2(ix, iy, ico_sz, ico_sz), false, Color(1.0, 1.0, 1.0, alpha))


func _popup_scale_for_t(t: float) -> float:
	if t < 0.14:
		var k: float = t / 0.14
		return lerpf(0.74, 1.12, k)
	if t < 0.26:
		var k2: float = (t - 0.14) / 0.12
		return lerpf(1.12, 1.0, k2)
	return 1.0


func _draw_popup_texts(canvas: CanvasItem) -> void:
	if _popups.is_empty():
		return
	var font: Font = PopuhovoTheme.get_display_font()
	if font == null:
		font = PopuhovoTheme.get_bold_font()
	if font == null:
		return
	var fsize: int = 7
	for p: Dictionary in _popups:
		var text: String = str(p.get("text", ""))
		if text.is_empty():
			continue
		var dur: float = maxf(0.1, float(p.get("dur", POPUP_DURATION)))
		var t: float = clampf(float(p.get("age", 0.0)) / dur, 0.0, 1.0)
		var alpha: float = 1.0 - smoothstep(0.62, 1.0, t)
		var col: Color = p.get("color", Color(1.0, 0.93, 0.56, 1.0)) as Color
		var draw_col := Color(col.r, col.g, col.b, alpha * col.a)
		var outline_col := Color(0.12, 0.05, 0.02, alpha * 0.96)
		var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
		var has_icon: bool = (p.get("tex", null) as Texture2D) != null
		var txt_w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize).x
		var ico_offset: float = 10.5 if has_icon else 0.0
		var total_w: float = ico_offset + txt_w
		var px0: float = pos.x - total_w * 0.5 - 4.0
		var py0: float = pos.y - 7.5
		canvas.draw_rect(Rect2(px0, py0, total_w + 8.0, 10.5), Color(0.14, 0.07, 0.03, alpha * 0.72))
		canvas.draw_rect(Rect2(px0, py0, total_w + 8.0, 10.5), Color(0.86, 0.68, 0.30, alpha * 0.65), false, 0.8)
		var tx: float = pos.x - total_w * 0.5 + ico_offset
		var ty: float = pos.y
		canvas.draw_string_outline(font, Vector2(tx, ty), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, 2, outline_col)
		canvas.draw_string(font, Vector2(tx, ty), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fsize, draw_col)
