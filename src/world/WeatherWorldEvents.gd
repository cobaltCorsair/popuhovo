class_name WeatherWorldEvents
extends Node2D

## Living-world weather pickups (Starfall Shards, Rain Mushrooms, Mist Surprises),
## Mushroom Rain garden auto-watering, and the wandering barterer «Шустрик-Меняла».

const ICON_STAR_DUST := "res://assets/original/icons/treasure_star_dust.png"
const ICON_RAIN_SHROOM := "res://assets/original/icons/treasure_rain_shroom.png"
const ICON_MIST_BUNDLE := "res://assets/original/icons/item_mystery_bundle.png"
const TEX_TRADER_NPC := "res://assets/original/sandbox/npc_shustrik_trader.png"
const TEX_TRADER_STUMP := "res://assets/original/sandbox/prop_trader_stump.png"

const STARFALL_POSITIONS: Array[Vector2] = [
	Vector2(616.0, 608.0),
	Vector2(936.0, 540.0),
	Vector2(822.0, 836.0),
]
const RAIN_SHROOM_POSITIONS: Array[Vector2] = [
	Vector2(572.0, 742.0),
	Vector2(860.0, 746.0),
	Vector2(1012.0, 650.0),
	Vector2(648.0, 868.0),
]
const MIST_WISP_POSITIONS: Array[Vector2] = [
	Vector2(548.0, 520.0),
	Vector2(1042.0, 748.0),
]
const TRADER_PHASE_POSITIONS: Dictionary = {
	"morning": Vector2(752.0, 932.0),
	"day": Vector2(1264.0, 594.0),
	"evening": Vector2(784.0, 594.0),
	"night": Vector2(784.0, 594.0),
}
const TRADER_CHIRPS: Array[String] = [
	"«Меняю диковинки!»",
	"«Свёртки-сюрпризы!»",
	"«Качели для дворика!»",
]
const MIST_REWARDS: Array[Dictionary] = [
	{"id": "moon_clover", "qty": 1},
	{"id": "mystery_bundle", "qty": 1},
	{"id": "cloudberry", "qty": 2},
]


class WeatherPickupNode extends Node2D:
	var pickup_kind: String = "starfall"
	var owner_events: WeatherWorldEvents
	var pickup_index: int = 0

	var _clock: float = 0.0
	var _spawn_t: float = 0.0
	var _collected: bool = false
	var _sprite: Sprite2D
	var _area: Area2D
	var _shoot_start: Vector2 = Vector2(56.0, -76.0)
	var _landed_burst_done: bool = false

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_clock = float(pickup_index) * 1.45

		_area = Area2D.new()
		_area.name = "PickupArea"
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		col.position = Vector2(0.0, -4.0)
		_area.add_child(col)
		add_child(_area)

		_sprite = Sprite2D.new()
		_sprite.name = "PickupSprite"
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var icon_path: String = ICON_STAR_DUST
		var sc: float = 0.60
		match pickup_kind:
			"starfall":
				icon_path = ICON_STAR_DUST
				sc = 0.60
				_sprite.visible = false
			"mushroom_rain":
				icon_path = ICON_RAIN_SHROOM
				sc = 0.60
			"mist":
				icon_path = ICON_MIST_BUNDLE
				sc = 0.58
		if ResourceLoader.exists(icon_path):
			_sprite.texture = load(icon_path) as Texture2D
		_sprite.scale = Vector2(sc, sc)
		_sprite.position = Vector2(0.0, -8.0)
		add_child(_sprite)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		_spawn_t += delta

		if _sprite != null:
			match pickup_kind:
				"starfall":
					var intro_dur: float = 0.62
					if _spawn_t < intro_dur:
						_sprite.visible = false
					else:
						if not _landed_burst_done:
							_landed_burst_done = true
							_sprite.visible = true
							if owner_events != null:
								owner_events._spawn_world_burst(position + Vector2(0.0, -8.0), Color(1.0, 0.92, 0.48, 0.92), 8)
						var bob: float = sin(_clock * 3.4) * 1.8
						_sprite.position = Vector2(0.0, -9.0 + bob)
				"mushroom_rain":
					var pop: float = clampf(_spawn_t / 0.28, 0.0, 1.0)
					var ease_pop: float = 0.5 + 0.5 * sin((pop - 0.5) * PI)
					var bob: float = sin(_clock * 2.4) * 0.8
					_sprite.scale = Vector2(0.60, 0.60) * lerpf(0.55, 1.0, ease_pop)
					_sprite.position = Vector2(0.0, -8.0 + bob)
				"mist":
					var fx: float = sin(_clock * 1.9) * 2.8
					var fy: float = sin(_clock * 3.1) * 2.0
					_sprite.position = Vector2(fx, -11.0 + fy)

		queue_redraw()

	func _draw() -> void:
		match pickup_kind:
			"starfall":
				var intro_dur: float = 0.62
				if _spawn_t < intro_dur:
					var t: float = clampf(_spawn_t / intro_dur, 0.0, 1.0)
					var head: Vector2 = _shoot_start.lerp(Vector2(0.0, -8.0), t * t)
					var tail: Vector2 = _shoot_start.lerp(Vector2(0.0, -8.0), maxf(0.0, t * t - 0.38))
					draw_line(tail, head, Color(0.56, 0.94, 1.0, 0.48), 3.0, false)
					draw_line(tail.lerp(head, 0.35), head, Color(1.0, 0.94, 0.62, 0.92), 1.8, false)
					draw_circle(head, 3.0, Color(1.0, 0.99, 0.88, 0.98))
					return
				# Shimmering starlight halo + orbiting 4-point star sparkles
				var pulse: float = 0.55 + 0.45 * sin(_clock * 4.2)
				draw_circle(Vector2(0.0, -8.0), 14.0 + pulse * 2.5, Color(1.0, 0.90, 0.42, 0.18 + 0.10 * pulse))
				draw_circle(Vector2(0.0, -8.0), 9.0, Color(0.70, 0.96, 1.0, 0.22 + 0.12 * pulse))
				for i in range(4):
					var fi: float = float(i)
					var a: float = _clock * 2.2 + fi * (PI * 0.5)
					var sx: float = floorf(cos(a) * 11.0)
					var sy: float = floorf(-8.0 + sin(a) * 6.5)
					var col: Color = Color(1.0, 0.95, 0.56, 0.90) if i % 2 == 0 else Color(0.66, 0.96, 1.0, 0.90)
					draw_rect(Rect2(sx, sy - 2.0, 1.0, 5.0), col)
					draw_rect(Rect2(sx - 2.0, sy, 5.0, 1.0), col)
			"mushroom_rain":
				# Soft glowing blue-green puddle underneath + gentle raindrop ripple
				var glow_p: float = 0.5 + 0.5 * sin(_clock * 3.0)
				_draw_pixel_oval(Vector2(0.0, 0.0), 14.0, 5.5, Color(0.18, 0.66, 0.70, 0.34 + 0.08 * glow_p))
				_draw_pixel_oval(Vector2(0.0, 0.0), 10.0, 3.8, Color(0.42, 0.94, 0.88, 0.38 + 0.10 * glow_p))
				var rp: float = fmod(_clock * 0.72, 1.0)
				var ring_pts: PackedVector2Array = _make_oval_ring(Vector2(0.0, 0.0), lerpf(4.0, 14.5, rp), lerpf(1.6, 5.8, rp), 16)
				draw_polyline(ring_pts, Color(0.76, 0.98, 1.0, (1.0 - rp) * 0.48), 1.0, false)
				# Bioluminescent spores rising gently
				for i in range(3):
					var fi: float = float(i)
					var lift: float = fmod(_clock * 8.0 + fi * 5.0, 14.0)
					var sx: float = floorf(sin(_clock * 2.0 + fi * 2.2) * 7.5)
					var sy: float = floorf(-5.0 - lift)
					var sa: float = sin((lift / 14.0) * PI) * 0.88
					draw_rect(Rect2(sx, sy, 2.0, 2.0), Color(0.56, 1.0, 0.88, sa))
			"mist":
				# Mystical pearlescent violet/teal wisp aura
				var p: float = 0.5 + 0.5 * sin(_clock * 3.2)
				var center := Vector2(sin(_clock * 1.9) * 2.8, -11.0 + sin(_clock * 3.1) * 2.0)
				draw_circle(center, 15.0 + p * 2.5, Color(0.64, 0.54, 0.98, 0.18 + 0.10 * p))
				draw_circle(center, 10.0, Color(0.56, 0.96, 0.92, 0.24 + 0.10 * p))
				var orbit_pts: PackedVector2Array = _make_oval_ring(center, 12.5, 8.0, 18)
				draw_polyline(orbit_pts, Color(0.84, 0.78, 1.0, 0.38 + 0.18 * p), 1.0, false)
				for i in range(3):
					var fi: float = float(i)
					var a: float = _clock * 2.6 + fi * (TAU / 3.0)
					var wx: float = floorf(center.x + cos(a) * 12.0)
					var wy: float = floorf(center.y + sin(a) * 7.5)
					var wcol: Color = Color(0.84, 0.72, 1.0, 0.92) if i % 2 == 0 else Color(0.62, 0.98, 0.94, 0.92)
					draw_circle(Vector2(wx, wy), 2.0, wcol)

	func _draw_pixel_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
		for dy in range(-int(ry), int(ry) + 1):
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(floorf(center.x - half_w), floorf(center.y + float(dy)), half_w * 2.0, 1.0), col)

	func _make_oval_ring(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		pts.resize(segments + 1)
		for i in range(segments + 1):
			var ang: float = (float(i % segments) / float(segments)) * TAU
			pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
		return pts

	func get_prompt() -> String:
		if _collected:
			return ""
		match pickup_kind:
			"starfall":
				return DataRegistry.loc("PROMPT_STAR_SHARD")
			"mushroom_rain":
				return DataRegistry.loc("PROMPT_RAIN_SHROOM")
			"mist":
				return DataRegistry.loc("PROMPT_MIST_GIFT")
		return ""

	func interact(player: Node) -> void:
		if _collected:
			return
		_collected = true
		if _area != null:
			_area.collision_layer = 0
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("pick", 0.72, global_position)

		match pickup_kind:
			"starfall":
				FluffSystem.add_item("star_dust", 1)
				AudioSystem.play_star_catch()
				if owner_events != null:
					owner_events._spawn_world_burst(position + Vector2(0.0, -8.0), Color(1.0, 0.90, 0.38, 0.98), 16)
					owner_events._notify_pickup_collected(self)
				var sdef: Dictionary = DataRegistry.get_item("star_dust")
				var sname: String = DataRegistry.loc(str(sdef.get("name_key", "star_dust")))
				ForageNode.spawn_floating_pickup(get_parent(), position + Vector2(0.0, -18.0), "★ +1 %s!" % sname, true)
				queue_free()
			"mushroom_rain":
				FluffSystem.add_item("glow_rain_shroom", 1)
				AudioSystem.play_berry_pick()
				AudioSystem.play_water_splash()
				if owner_events != null:
					owner_events._spawn_world_burst(position + Vector2(0.0, -8.0), Color(0.46, 0.98, 0.90, 0.96), 14)
					owner_events._notify_pickup_collected(self)
				var mdef: Dictionary = DataRegistry.get_item("glow_rain_shroom")
				var mname: String = DataRegistry.loc(str(mdef.get("name_key", "glow_rain_shroom")))
				ForageNode.spawn_floating_pickup(get_parent(), position + Vector2(0.0, -18.0), "+1 %s" % mname, false)
				queue_free()
			"mist":
				var reward: Dictionary = MIST_REWARDS[randi() % MIST_REWARDS.size()]
				var rid: String = str(reward.get("id", "moon_clover"))
				var rqty: int = int(reward.get("qty", 1))
				FluffSystem.add_item(rid, rqty)
				AudioSystem.play_star_catch()
				if owner_events != null:
					owner_events._spawn_world_burst(position + Vector2(0.0, -10.0), Color(0.78, 0.72, 1.0, 0.96), 15)
					owner_events._notify_pickup_collected(self)
				var rdef: Dictionary = DataRegistry.get_item(rid)
				var rname: String = DataRegistry.loc(str(rdef.get("name_key", rid)))
				ForageNode.spawn_floating_pickup(get_parent(), position + Vector2(0.0, -20.0), "★ +%d %s!" % [rqty, rname], true)
				var tw := create_tween()
				tw.tween_property(self, "modulate:a", 0.0, 0.34)
				tw.tween_callback(queue_free)


class _ShustrikShadowNode extends Node2D:
	func _init() -> void:
		z_index = -1
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		_draw_shadow_oval(Vector2(-12.0, -1.0), 15.0, 5.0, Color(0.10, 0.21, 0.08, 0.26))
		_draw_shadow_oval(Vector2(10.0, 0.0), 19.0, 6.0, Color(0.10, 0.21, 0.08, 0.28))

	func _draw_shadow_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
		for dy in range(-int(ry), int(ry) + 1):
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(floorf(center.x - half_w), floorf(center.y + float(dy)), half_w * 2.0, 1.0), col)


class _ShustrikLanternGlowNode extends Node2D:
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var phase: String = TimeSystem.get_phase()
		if phase == "evening" or phase == "night":
			var lp := Vector2(2.0, -23.0)
			var flick: float = 0.85 + 0.15 * sin(clock * 5.2)
			var mult: float = 1.0 if phase == "night" else 0.72
			draw_circle(lp, 16.0 * flick, Color(1.0, 0.76, 0.28, 0.18 * mult))
			draw_circle(lp, 9.5 * flick, Color(1.0, 0.88, 0.44, 0.28 * mult))
			draw_circle(lp, 3.2, Color(1.0, 0.98, 0.78, 0.65 * mult))


class ShustrikTraderStall extends StaticBody2D:
	var _clock: float = 0.0
	var _chirp_timer: float = 4.5
	var _chirp_idx: int = 0
	var _stump_spr: Sprite2D
	var _trader_spr: Sprite2D
	var _lantern_glow: _ShustrikLanternGlowNode
	var _bubble: SpeechBubbleOverlay
	var _trader_base_pos: Vector2 = Vector2(-13.0, -18.0)

	func _ready() -> void:
		name = "ShustrikTraderStall"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

		# Solid foot-level collider covering Шустрик + barter stump so player never clips underneath
		var body_col := CollisionShape2D.new()
		body_col.name = "TraderSolidCollider"
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(46.0, 12.0)
		body_col.shape = body_shape
		body_col.position = Vector2(0.0, -4.0)
		add_child(body_col)

		var shadow := _ShustrikShadowNode.new()
		shadow.name = "TraderShadow"
		add_child(shadow)

		# Keep both sprites at z_index = 0 so PopuhovoVillageScene._ysort naturally sorts
		# Шустрик & his stump behind/in front of the player by foot Y coordinate!
		_trader_spr = Sprite2D.new()
		_trader_spr.name = "ShustrikSprite"
		_trader_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(TEX_TRADER_NPC):
			_trader_spr.texture = load(TEX_TRADER_NPC) as Texture2D
		_trader_spr.scale = Vector2(0.78, 0.78)
		_trader_spr.position = _trader_base_pos
		add_child(_trader_spr)

		_stump_spr = Sprite2D.new()
		_stump_spr.name = "TraderStumpSprite"
		_stump_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(TEX_TRADER_STUMP):
			_stump_spr.texture = load(TEX_TRADER_STUMP) as Texture2D
		_stump_spr.scale = Vector2(0.82, 0.82)
		_stump_spr.position = Vector2(10.0, -14.0)
		add_child(_stump_spr)

		_lantern_glow = _ShustrikLanternGlowNode.new()
		_lantern_glow.name = "TraderLanternGlow"
		add_child(_lantern_glow)

		_bubble = SpeechBubbleOverlay.new()
		_bubble.z_index = 40
		_bubble.visible = false
		add_child(_bubble)

		var area := Area2D.new()
		area.name = "TraderArea"
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 30.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta

		if _lantern_glow != null:
			_lantern_glow.clock = _clock
			_lantern_glow.queue_redraw()

		_chirp_timer -= delta
		if _chirp_timer <= 0.0:
			_chirp_timer = randf_range(7.5, 10.5)
			var line: String = TRADER_CHIRPS[_chirp_idx % TRADER_CHIRPS.size()]
			_chirp_idx += 1
			if _bubble != null:
				_bubble.show_bubble(line, 2.6, "royal")

		if _bubble != null:
			_bubble.update_bubble(delta, Vector2(-12.0, -40.0), scale)

	func get_lantern_world_pos() -> Vector2:
		return global_position + Vector2(2.0, -23.0)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_TRADER_STUMP")

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("greet", 0.70, global_position)
		AudioSystem.play_chirp("gnezdyuh")
		if _bubble != null:
			_bubble.show_bubble("«Заходи, меняемся!»", 2.0, "royal")
		EventBus.trader_requested.emit()


var _active_pickups: Array[WeatherPickupNode] = []
var _trader_stall: ShustrikTraderStall
var _current_weather: String = "clear"
var _current_phase: String = ""
var _clock: float = 0.0


func _init() -> void:
	name = "WeatherWorldEvents"
	y_sort_enabled = true


func _ready() -> void:
	y_sort_enabled = true
	_spawn_trader()
	move_trader_to_phase(TimeSystem.get_phase())

	if not EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.connect(_on_weather_changed)
	if not EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.connect(_on_phase_changed)

	if TimeSystem.weather_id != "clear":
		trigger_weather_event(TimeSystem.weather_id)


func _process(delta: float) -> void:
	_clock += delta


func _spawn_trader() -> void:
	if _trader_stall != null and is_instance_valid(_trader_stall):
		return
	_trader_stall = ShustrikTraderStall.new()
	add_child(_trader_stall)


func _on_weather_changed(weather_id: String) -> void:
	trigger_weather_event(weather_id)


func _on_phase_changed(phase: String) -> void:
	move_trader_to_phase(phase)


func trigger_weather_event(weather_id: String) -> void:
	_current_weather = weather_id
	_clear_weather_pickups()

	match weather_id:
		"starfall":
			for i in range(STARFALL_POSITIONS.size()):
				_spawn_pickup("starfall", STARFALL_POSITIONS[i], i)
		"mushroom_rain":
			var watered_count: int = FluffSystem.water_all_garden_plots_from_rain()
			if watered_count > 0:
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_RAIN_WATERED"))
			for i in range(RAIN_SHROOM_POSITIONS.size()):
				_spawn_pickup("mushroom_rain", RAIN_SHROOM_POSITIONS[i], i)
		"mist":
			for i in range(MIST_WISP_POSITIONS.size()):
				_spawn_pickup("mist", MIST_WISP_POSITIONS[i], i)
		_:
			pass


func _spawn_pickup(kind: String, world_pos: Vector2, idx: int) -> void:
	var p := WeatherPickupNode.new()
	p.name = "WeatherPickup_%s_%d" % [kind, idx]
	p.pickup_kind = kind
	p.owner_events = self
	p.pickup_index = idx
	p.position = world_pos
	add_child(p)
	_active_pickups.append(p)


func _clear_weather_pickups() -> void:
	for p: WeatherPickupNode in _active_pickups:
		if is_instance_valid(p):
			p.queue_free()
	_active_pickups.clear()


func _notify_pickup_collected(pickup: WeatherPickupNode) -> void:
	_active_pickups.erase(pickup)


func move_trader_to_phase(phase: String) -> void:
	_spawn_trader()
	var target: Vector2 = TRADER_PHASE_POSITIONS.get(phase, Vector2(784.0, 594.0))
	var old_pos: Vector2 = _trader_stall.position
	var moved: bool = (not _current_phase.is_empty()) and (old_pos.distance_squared_to(target) > 4.0)
	_current_phase = phase
	_trader_stall.position = target
	if moved and is_inside_tree():
		_spawn_world_burst(old_pos + Vector2(0.0, -14.0), Color(1.0, 0.90, 0.56, 0.85), 10)
		_spawn_world_burst(target + Vector2(0.0, -14.0), Color(1.0, 0.90, 0.56, 0.90), 12)


func get_trader_world_pos() -> Vector2:
	if _trader_stall != null and is_instance_valid(_trader_stall):
		return _trader_stall.global_position if _trader_stall.is_inside_tree() else _trader_stall.position
	return TRADER_PHASE_POSITIONS.get(TimeSystem.get_phase(), Vector2(842.0, 574.0))


func get_active_pickup_count() -> int:
	var cnt: int = 0
	for p: WeatherPickupNode in _active_pickups:
		if is_instance_valid(p) and not p._collected:
			cnt += 1
	return cnt


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []

	if _trader_stall != null and is_instance_valid(_trader_stall) and _trader_stall.is_visible_in_tree():
		var flick: float = 0.90 + 0.08 * sin(_clock * 4.8)
		lights.append({
			"world": _trader_stall.get_lantern_world_pos(),
			"rad": 54.0,
			"inten": flick,
			"col": Vector4(1.0, 0.78, 0.34, 1.0),
		})

	for i in range(_active_pickups.size()):
		var p: WeatherPickupNode = _active_pickups[i]
		if not is_instance_valid(p) or p._collected or not p.is_visible_in_tree():
			continue
		var pulse: float = 0.88 + 0.12 * sin(_clock * 4.4 + float(i) * 1.5)
		match p.pickup_kind:
			"starfall":
				lights.append({
					"world": p.global_position + Vector2(0.0, -8.0),
					"rad": 44.0,
					"inten": 0.90 * pulse,
					"col": Vector4(0.96, 0.93, 0.62, 1.0),
				})
			"mushroom_rain":
				lights.append({
					"world": p.global_position + Vector2(0.0, -6.0),
					"rad": 38.0,
					"inten": 0.80 * pulse,
					"col": Vector4(0.42, 0.96, 0.88, 1.0),
				})
			"mist":
				lights.append({
					"world": p.global_position + Vector2(0.0, -10.0),
					"rad": 40.0,
					"inten": 0.76 * pulse,
					"col": Vector4(0.76, 0.74, 1.0, 1.0),
				})

	return lights


func _spawn_world_burst(local_pos: Vector2, col: Color, count: int = 12) -> void:
	if not is_inside_tree():
		return
	var p := CPUParticles2D.new()
	p.position = local_pos
	p.z_index = 25
	p.one_shot = true
	p.explosiveness = 0.90
	p.amount = count
	p.lifetime = 0.68
	p.direction = Vector2.UP
	p.spread = 155.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 32.0
	p.gravity = Vector2(0.0, 20.0)
	p.scale_amount_min = 1.5
	p.scale_amount_max = 2.6
	p.color = col
	SparkleFx.style(p, "star")
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(0.95)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)
