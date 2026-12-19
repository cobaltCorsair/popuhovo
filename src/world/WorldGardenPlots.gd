class_name WorldGardenPlots
extends Node2D

## Live 2x2 wooden planter beds on the sunny terrace below the Magic Greenhouse.
## Syncs in real time with FluffSystem.garden_plots and EventBus.garden_changed.

const PLOT_POSITIONS: Array[Vector2] = [
	Vector2(668.0, 1020.0),
	Vector2(712.0, 1020.0),
	Vector2(668.0, 1050.0),
	Vector2(712.0, 1050.0),
]
const GIANT_PUMPKIN_ICON := "res://assets/original/icons/crop_giant_pumpkin.png"
const FALLBACK_ICON := "res://assets/original/ui/icon_berry_pip_full.png"


class GardenPlotBed extends Node2D:
	var plot_index: int = 0
	var owner_plots: WorldGardenPlots
	var crop_id: String = ""
	var stage: int = 0
	var watered: bool = false
	var fertilized: bool = false
	var hybrid_id: String = ""
	var is_giant: bool = false
	var progress: float = 0.0

	var _clock: float = 0.0
	var _player_near: bool = false
	var _ripe_sprite: Sprite2D
	var _giant_sprite: Sprite2D
	var _ripe_base_y: float = -13.0
	var _giant_base_pos: Vector2 = Vector2(11.0, -11.0)
	var _last_icon_path: String = ""

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_clock = float(plot_index) * 1.37

		var area := Area2D.new()
		area.name = "InteractArea"
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 16.0
		col.shape = shape
		col.position = Vector2(0.0, -2.0)
		area.add_child(col)
		add_child(area)

		_ripe_sprite = Sprite2D.new()
		_ripe_sprite.name = "RipeCropSprite"
		_ripe_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_ripe_sprite.position = Vector2(0.0, _ripe_base_y)
		_ripe_sprite.z_index = 2
		_ripe_sprite.visible = false
		add_child(_ripe_sprite)

		_giant_sprite = Sprite2D.new()
		_giant_sprite.name = "GiantTrophySprite"
		_giant_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_giant_sprite.position = _giant_base_pos
		_giant_sprite.scale = Vector2(0.36, 0.36)
		_giant_sprite.z_index = 3
		_giant_sprite.visible = false
		if ResourceLoader.exists(GIANT_PUMPKIN_ICON):
			_giant_sprite.texture = load(GIANT_PUMPKIN_ICON) as Texture2D
		add_child(_giant_sprite)

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta

		if stage <= 0 or crop_id.is_empty():
			var near_now: bool = false
			var pnode: Node = get_tree().get_first_node_in_group("player")
			if pnode is Node2D and is_instance_valid(pnode) and (pnode as Node2D).is_visible_in_tree():
				near_now = global_position.distance_squared_to((pnode as Node2D).global_position) <= 2704.0  # 52px
			_player_near = near_now
		else:
			_player_near = false

		if _ripe_sprite != null and _ripe_sprite.visible:
			var bob: float = sin(_clock * 3.0 + float(plot_index) * 1.1) * 1.4
			_ripe_sprite.position = Vector2(0.0, _ripe_base_y + bob)
		if _giant_sprite != null and _giant_sprite.visible:
			var gbob: float = sin(_clock * 3.4 + float(plot_index) * 0.9 + 0.7) * 1.0
			_giant_sprite.position = Vector2(_giant_base_pos.x, _giant_base_pos.y + gbob)

		queue_redraw()

	func sync_from_plot(p: Dictionary) -> void:
		crop_id = str(p.get("crop", ""))
		stage = 0 if crop_id.is_empty() else int(p.get("stage", 1))
		watered = bool(p.get("watered", false))
		fertilized = bool(p.get("fertilized", false))
		hybrid_id = str(p.get("hybrid_id", ""))
		is_giant = bool(p.get("is_giant", false))
		progress = clampf(float(p.get("progress", 0.0)), 0.0, 1.0)

		if _ripe_sprite != null:
			if stage >= 3 and not crop_id.is_empty():
				var display_id: String = hybrid_id if not hybrid_id.is_empty() else crop_id
				var item_cfg: Dictionary = DataRegistry.get_item(display_id)
				var icon_path: String = str(item_cfg.get("icon", ""))
				if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
					var fallback_cfg: Dictionary = DataRegistry.get_item(crop_id)
					icon_path = str(fallback_cfg.get("icon", FALLBACK_ICON))
				if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
					icon_path = FALLBACK_ICON
				if icon_path != _last_icon_path:
					_last_icon_path = icon_path
					var tex: Texture2D = load(icon_path) as Texture2D
					_ripe_sprite.texture = tex
					if tex != null and tex.get_width() > 24:
						# 32px hybrid icons scale cleanly to ~19px on the 34px planter bed
						_ripe_sprite.scale = Vector2(0.60, 0.60)
						_ripe_base_y = -14.5
					else:
						# 16px regular crop icons scale to ~13.6px (~0.85)
						_ripe_sprite.scale = Vector2(0.85, 0.85)
						_ripe_base_y = -13.0
				_ripe_sprite.visible = true
			else:
				_ripe_sprite.visible = false

		if _giant_sprite != null:
			_giant_sprite.visible = (stage >= 3 and not crop_id.is_empty() and is_giant)

		queue_redraw()

	func get_prompt() -> String:
		if crop_id.is_empty() or stage <= 0:
			return DataRegistry.loc("PROMPT_WORLD_GARDEN_EMPTY")
		if stage < 3:
			return DataRegistry.loc("PROMPT_WORLD_GARDEN_WATER")
		return DataRegistry.loc("PROMPT_WORLD_GARDEN_HARVEST")

	func interact(player: Node) -> void:
		if crop_id.is_empty() or stage <= 0:
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("peek", 0.65, global_position)
			AudioSystem.play_ui_click()
			EventBus.garden_requested.emit()
			return

		if stage < 3:
			if not watered:
				if FluffSystem.water_garden_plot(plot_index):
					if player != null and player.has_method("play_interaction_emote"):
						player.play_interaction_emote("pick", 0.72, global_position)
					if AudioSystem.has_method("play_pickup"):
						AudioSystem.call("play_pickup")
					else:
						AudioSystem.play_wash_splash()
					if owner_plots != null:
						owner_plots._spawn_water_splash(position + Vector2(0.0, -6.0))
					ForageNode.spawn_floating_pickup(get_parent(), position + Vector2(0.0, -18.0), "💧 Полито!", false)
					EventBus.toast_message.emit("💧 Грядка полита! Ростки потянулись к солнцу.")
			else:
				if player != null and player.has_method("play_interaction_emote"):
					player.play_interaction_emote("peek", 0.65, global_position)
				AudioSystem.play_ui_click()
				EventBus.garden_requested.emit()
			return

		# Stage 3: direct world harvest!
		var res: Dictionary = FluffSystem.harvest_garden_plot(plot_index)
		if bool(res.get("ok", false)):
			var harvested_id: String = str(res.get("crop", crop_id))
			var qty: int = int(res.get("qty", 2))
			var got_hybrid: bool = not str(res.get("hybrid_id", "")).is_empty()
			var got_giant: bool = bool(res.get("is_giant", false))
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("pick", 0.85, global_position)
			AudioSystem.play_celebrate_chord()
			if owner_plots != null:
				owner_plots._spawn_harvest_celebration(position + Vector2(0.0, -10.0), got_hybrid, got_giant)
			var idef: Dictionary = DataRegistry.get_item(harvested_id)
			var iname: String = DataRegistry.loc(str(idef.get("name_key", harvested_id)))
			var pop_txt: String = ("★ +%d %s!" if (got_hybrid or got_giant) else "+%d %s") % [qty, iname]
			ForageNode.spawn_floating_pickup(get_parent(), position + Vector2(0.0, -20.0), pop_txt, got_hybrid or got_giant)

	func _draw() -> void:
		var bx: float = -17.0
		var by: float = -12.0
		var bw: float = 34.0
		var bh: float = 22.0

		# Soft pixel ground shadow beneath planter box
		draw_rect(Rect2(bx + 1.0, by + bh - 1.0, bw, 3.0), Color(0.09, 0.19, 0.08, 0.28))
		draw_rect(Rect2(bx + 3.0, by + bh + 1.0, bw - 4.0, 2.0), Color(0.09, 0.19, 0.08, 0.18))

		# Golden starlight aura ring when fertilized == true
		if fertilized:
			var pulse: float = 0.55 + 0.45 * sin(_clock * 3.6 + float(plot_index))
			var aura_pts: PackedVector2Array = _make_oval_ring(Vector2(0.0, -1.0), 21.5, 13.5, 22)
			draw_polyline(aura_pts, Color(1.0, 0.90, 0.36, 0.36 + 0.26 * pulse), 2.0, false)
			var inner_pts: PackedVector2Array = _make_oval_ring(Vector2(0.0, -1.0), 19.5, 11.8, 20)
			draw_polyline(inner_pts, Color(1.0, 0.98, 0.72, 0.24 + 0.20 * pulse), 1.0, false)

		# Handcrafted 34x22px pixel-art oak planter box
		var ol := Color("#3b2210")
		var oak_dark := Color("#6b3e1c")
		var oak_mid := Color("#a86b3a")
		var oak_hi := Color("#c98a52")
		var oak_seam := Color("#7d4a23")
		var peg_col := Color("#4b2911")

		# Outer border
		draw_rect(Rect2(bx, by, bw, bh), ol)
		# Inner wooden body (front planks)
		draw_rect(Rect2(bx + 1.0, by + 1.0, bw - 2.0, bh - 2.0), oak_dark)
		draw_rect(Rect2(bx + 2.0, by + 12.0, bw - 4.0, bh - 14.0), oak_mid)
		# Front plank top highlight & center plank seam
		draw_rect(Rect2(bx + 2.0, by + 12.0, bw - 4.0, 1.0), oak_hi)
		draw_rect(Rect2(bx + 2.0, by + 16.0, bw - 4.0, 1.0), oak_seam)
		# Vertical plank joints & corner wood pegs
		draw_rect(Rect2(bx + 11.0, by + 12.0, 1.0, bh - 14.0), oak_seam)
		draw_rect(Rect2(bx + 22.0, by + 12.0, 1.0, bh - 14.0), oak_seam)
		draw_rect(Rect2(bx + 3.0, by + 13.0, 2.0, 2.0), peg_col)
		draw_rect(Rect2(bx + bw - 5.0, by + 13.0, 2.0, 2.0), peg_col)
		draw_rect(Rect2(bx + 3.0, by + bh - 4.0, 2.0, 2.0), peg_col)
		draw_rect(Rect2(bx + bw - 5.0, by + bh - 4.0, 2.0, 2.0), peg_col)

		# Upper rim highlight around the soil bed
		draw_rect(Rect2(bx + 1.0, by + 1.0, bw - 2.0, 11.0), oak_hi)
		draw_rect(Rect2(bx + 2.0, by + 2.0, bw - 4.0, 9.0), oak_dark)

		# Recessed soil bed (28x9px)
		var soil_rect := Rect2(bx + 3.0, by + 2.0, bw - 6.0, 9.0)
		var soil_base: Color = Color("#4a2e1b") if watered else Color("#8d6544")
		var soil_speck: Color = Color("#634129") if watered else Color("#a77d59")
		var soil_furrow: Color = Color("#341f12") if watered else Color("#6e4b30")
		draw_rect(soil_rect, soil_base)

		# Soil speckles for handcrafted pixel texture
		for i in range(6):
			var sx: float = floorf(soil_rect.position.x + 2.0 + float(i) * 4.4)
			var sy: float = floorf(soil_rect.position.y + (2.0 if i % 2 == 0 else 6.0))
			draw_rect(Rect2(sx, sy, 2.0, 1.0), soil_speck)

		# Subtle dew sparkles when watered
		if watered:
			for i in range(4):
				var fi: float = float(i)
				var tw: float = 0.5 + 0.5 * sin(_clock * 4.4 + fi * 1.9 + float(plot_index))
				if tw > 0.35:
					var dx: float = floorf(soil_rect.position.x + 3.0 + fi * 6.8)
					var dy: float = floorf(soil_rect.position.y + (2.0 if i % 2 == 0 else 6.0))
					var dew_a: float = (tw - 0.35) * 1.35
					draw_rect(Rect2(dx, dy, 1.0, 1.0), Color(0.62, 0.94, 1.0, dew_a))
					if tw > 0.72:
						draw_rect(Rect2(dx + 1.0, dy - 1.0, 1.0, 1.0), Color(0.92, 0.99, 1.0, dew_a * 0.85))
			# Mini pixel dewdrop indicator on the rim corner
			var drop_y: float = floorf(by + 1.0 + sin(_clock * 3.0 + float(plot_index)) * 0.8)
			draw_rect(Rect2(bx + bw - 5.0, drop_y - 3.0, 2.0, 1.0), Color("#2a7ab8"))
			draw_rect(Rect2(bx + bw - 6.0, drop_y - 2.0, 4.0, 3.0), Color("#4cc0ff"))
			draw_rect(Rect2(bx + bw - 5.0, drop_y - 1.0, 1.0, 1.0), Color("#e6f9ff"))

		var phase: float = _clock * 2.5 + float(plot_index) * 1.4
		var soil_mid_y: float = by + 7.0

		# Crop growth stages
		if crop_id.is_empty() or stage <= 0:
			# Stage 0: tilled soil furrow rows
			for row in range(3):
				var fy: float = soil_rect.position.y + 1.5 + float(row) * 2.8
				draw_rect(Rect2(soil_rect.position.x + 2.0, floorf(fy), soil_rect.size.x - 4.0, 1.0), soil_furrow)
			# Subtle floating seed signifier when player approaches
			if _player_near:
				var sy: float = floorf(-19.0 + sin(_clock * 3.6 + float(plot_index)) * 1.6)
				var pulse_a: float = 0.72 + 0.25 * sin(_clock * 4.0)
				draw_circle(Vector2(0.0, sy + 1.0), 6.0, Color(1.0, 0.96, 0.78, 0.22 * pulse_a))
				# Little parchment seed packet + tiny green sprout mark
				draw_rect(Rect2(-4.0, sy - 4.0, 8.0, 9.0), Color(0.24, 0.14, 0.06, 0.92 * pulse_a))
				draw_rect(Rect2(-3.0, sy - 3.0, 6.0, 7.0), Color(0.99, 0.95, 0.80, 0.96 * pulse_a))
				draw_rect(Rect2(-2.0, sy - 2.0, 4.0, 1.0), Color(0.76, 0.56, 0.28, pulse_a))
				draw_rect(Rect2(-1.0, sy, 2.0, 3.0), Color(0.32, 0.72, 0.26, pulse_a))
				draw_rect(Rect2(-2.0, sy - 1.0, 2.0, 2.0), Color(0.50, 0.88, 0.36, pulse_a))
				draw_rect(Rect2(1.0, sy - 1.0, 1.0, 2.0), Color(0.64, 0.94, 0.44, pulse_a))
		elif stage == 1:
			# Stage 1: cute bright pixel green sprout shoots
			var sway: float = roundf(sin(phase) * 0.9)
			for ox: float in [-8.0, 0.0, 8.0]:
				var my: float = soil_mid_y + (0.0 if ox == 0.0 else 1.0)
				draw_rect(Rect2(ox - 2.0, my - 1.0, 4.0, 2.0), soil_furrow)
				draw_rect(Rect2(ox, my - 5.0, 1.0, 5.0), Color("#38882c"))
				draw_rect(Rect2(ox + sway - 3.0, my - 7.0, 3.0, 2.0), Color("#59c444"))
				draw_rect(Rect2(ox + sway + 1.0, my - 7.0, 3.0, 2.0), Color("#7ee85f"))
				draw_rect(Rect2(ox + sway - 2.0, my - 8.0, 1.0, 1.0), Color("#aaf582"))
		elif stage == 2:
			# Stage 2: lush leafy bush + bud dots tinted by crop color
			var sway: float = sin(phase * 0.85) * 0.8
			var bud_col: Color = _get_bud_color(crop_id)
			var leaf_dk := Color("#235e28")
			var leaf_md := Color("#3d943e")
			var leaf_hi := Color("#6ec95a")
			var clusters: Array[Vector2] = [
				Vector2(-8.0 + sway * 0.5, soil_mid_y - 6.0),
				Vector2(8.0 + sway * 0.5, soil_mid_y - 5.5),
				Vector2(sway, soil_mid_y - 9.0),
			]
			for c: Vector2 in clusters:
				draw_circle(c + Vector2(0.0, 1.5), 5.8, leaf_dk)
				draw_circle(c, 4.8, leaf_md)
				draw_circle(c + Vector2(-1.0, -1.8), 3.0, leaf_hi)
			var buds: Array[Vector2] = [
				Vector2(-9.0 + sway, soil_mid_y - 9.0),
				Vector2(-2.0 + sway, soil_mid_y - 13.0),
				Vector2(4.0 + sway, soil_mid_y - 11.5),
				Vector2(9.0 + sway, soil_mid_y - 8.5),
			]
			for bp: Vector2 in buds:
				draw_rect(Rect2(floorf(bp.x - 1.0), floorf(bp.y - 1.0), 3.0, 3.0), bud_col)
				draw_rect(Rect2(floorf(bp.x), floorf(bp.y), 1.0, 1.0), Color(1.0, 0.98, 0.78))
		else:
			# Stage 3: ripe foliage base + warm harvest glow + hybrid/giant magic sparkles
			var aura_a: float = 0.22 + 0.12 * sin(_clock * 3.2 + float(plot_index))
			var aura_col: Color = Color(1.0, 0.88, 0.36, aura_a)
			if not hybrid_id.is_empty():
				var hue: float = fmod(_clock * 0.32 + float(plot_index) * 0.2, 1.0)
				var rainbow: Color = Color.from_hsv(hue, 0.58, 1.0, aura_a + 0.12)
				aura_col = rainbow.lerp(Color(0.42, 0.96, 1.0, aura_a + 0.14), 0.42)
			draw_circle(Vector2(0.0, -11.0), 15.0, aura_col)
			draw_circle(Vector2(0.0, -11.0), 10.0, Color(1.0, 0.97, 0.80, aura_a + 0.06))

			# Rich leafy cushion underneath the bobbing ripe crop sprite
			var sway: float = sin(phase * 0.75) * 0.7
			var leaf_dk := Color("#205c26")
			var leaf_md := Color("#398f3c")
			var leaf_hi := Color("#6ac458")
			if crop_id == "frost_cranberry" or hybrid_id == "ice_strawberry":
				leaf_dk = Color("#245a59")
				leaf_md = Color("#3c8c84")
				leaf_hi = Color("#7ae0d0")
			elif crop_id == "mint" or hybrid_id == "moon_clover":
				leaf_dk = Color("#1c6e50")
				leaf_md = Color("#32ad7c")
				leaf_hi = Color("#7ef0bc")
			for bp: Vector2 in [
				Vector2(-9.0 + sway, soil_mid_y - 5.0),
				Vector2(9.0 + sway, soil_mid_y - 5.0),
				Vector2(sway, soil_mid_y - 7.5),
			]:
				draw_circle(bp + Vector2(0.0, 1.5), 5.5, leaf_dk)
				draw_circle(bp, 4.5, leaf_md)
				draw_circle(bp + Vector2(-1.0, -1.5), 2.8, leaf_hi)

			# Magical pulsing rainbow/cyan sparkles when hybrid_id is non-empty
			if not hybrid_id.is_empty():
				for i in range(6):
					var fi: float = float(i)
					var ang: float = _clock * 2.1 + fi * (TAU / 6.0)
					var sx: float = floorf(cos(ang) * (13.0 + 2.0 * sin(_clock * 3.0 + fi)))
					var sy: float = floorf(-12.0 + sin(ang) * 7.5 - fmod(_clock * 7.0 + fi * 4.0, 8.0))
					var h: float = fmod(_clock * 0.45 + fi * 0.18, 1.0)
					var sc: Color = Color(0.45, 0.96, 1.0, 0.92) if i % 2 == 0 else Color.from_hsv(h, 0.72, 1.0, 0.92)
					draw_rect(Rect2(sx, sy - 2.0, 1.0, 5.0), sc)
					draw_rect(Rect2(sx - 2.0, sy, 5.0, 1.0), sc)
					draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.96))

			# Golden trophy sparkle + mini pixel crown when is_giant == true
			if is_giant:
				var crown_y: float = floorf(_giant_base_pos.y - 8.5 + sin(_clock * 3.4 + float(plot_index)) * 1.0)
				var cx: float = floorf(_giant_base_pos.x)
				# Tiny golden pixel crown floating over the giant trophy pumpkin
				draw_rect(Rect2(cx - 3.0, crown_y, 7.0, 2.0), Color("#d48a14"))
				draw_rect(Rect2(cx - 3.0, crown_y - 2.0, 1.0, 2.0), Color("#ffe259"))
				draw_rect(Rect2(cx, crown_y - 3.0, 1.0, 3.0), Color("#fff299"))
				draw_rect(Rect2(cx + 3.0, crown_y - 2.0, 1.0, 2.0), Color("#ffe259"))
				draw_rect(Rect2(cx - 2.0, crown_y, 5.0, 1.0), Color("#ffe259"))
				for i in range(4):
					var fi: float = float(i)
					var ga: float = _clock * 2.8 + fi * (TAU / 4.0)
					var gx: float = floorf(cx + cos(ga) * 8.0)
					var gy: float = floorf(_giant_base_pos.y + sin(ga) * 6.5)
					var g_alpha: float = 0.50 + 0.48 * sin(_clock * 5.0 + fi * 1.7)
					var gcol := Color(1.0, 0.90, 0.34, g_alpha)
					draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), gcol)
					draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), gcol)

		# Floating golden starlight motes for fertilized beds (any stage)
		if fertilized:
			for i in range(4):
				var fi: float = float(i)
				var lift: float = fmod(_clock * 9.5 + fi * 4.5 + float(plot_index) * 2.0, 18.0)
				var mx: float = floorf(sin(_clock * 1.8 + fi * 2.1) * 14.0)
				var my: float = floorf(-4.0 - lift)
				var ma: float = sin((lift / 18.0) * PI) * 0.92
				var mcol := Color(1.0, 0.94, 0.48, ma)
				draw_rect(Rect2(mx, my - 1.0, 1.0, 3.0), mcol)
				draw_rect(Rect2(mx - 1.0, my, 3.0, 1.0), mcol)

	func _get_bud_color(cid: String) -> Color:
		match cid:
			"strawberry":
				return Color("#ff6b86")
			"cloudberry":
				return Color("#ffbe42")
			"blueberry":
				return Color("#5c8cff")
			"frost_cranberry":
				return Color("#e86698")
			"mint":
				return Color("#62f0b5")
			"pea":
				return Color("#9af05e")
		return Color("#fff0a8")

	func _make_oval_ring(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		pts.resize(segments + 1)
		for i in range(segments + 1):
			var ang: float = (float(i % segments) / float(segments)) * TAU
			pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
		return pts


var _plots: Array[GardenPlotBed] = []


func _init() -> void:
	name = "WorldGardenPlots"
	y_sort_enabled = true


func _ready() -> void:
	y_sort_enabled = true
	_spawn_beds()
	if not EventBus.garden_changed.is_connected(refresh_plots):
		EventBus.garden_changed.connect(refresh_plots)
	if not EventBus.game_loaded.is_connected(refresh_plots):
		EventBus.game_loaded.connect(refresh_plots)
	refresh_plots()


func _spawn_beds() -> void:
	for i in range(PLOT_POSITIONS.size()):
		var bed := GardenPlotBed.new()
		bed.name = "GardenPlot_%d" % i
		bed.plot_index = i
		bed.owner_plots = self
		bed.position = PLOT_POSITIONS[i]
		add_child(bed)
		_plots.append(bed)


func refresh_plots() -> void:
	var raw_plots: Array[Dictionary] = FluffSystem.garden_plots
	for i in range(_plots.size()):
		var bed: GardenPlotBed = _plots[i]
		if not is_instance_valid(bed):
			continue
		var p: Dictionary = raw_plots[i] if i < raw_plots.size() else {}
		bed.sync_from_plot(p)


func get_plot_node(idx: int) -> Node2D:
	if idx < 0 or idx >= _plots.size():
		return null
	return _plots[idx]


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	for bed: GardenPlotBed in _plots:
		if not is_instance_valid(bed) or not bed.is_visible_in_tree():
			continue
		if bed.stage >= 3 and not bed.hybrid_id.is_empty():
			lights.append({
				"world": bed.global_position + Vector2(0.0, -10.0),
				"rad": 36.0,
				"inten": 0.72,
				"col": Vector4(0.54, 0.95, 1.0, 1.0),
			})
		elif bed.fertilized or (bed.stage >= 3 and bed.is_giant):
			lights.append({
				"world": bed.global_position + Vector2(0.0, -8.0),
				"rad": 32.0,
				"inten": 0.65,
				"col": Vector4(1.0, 0.88, 0.42, 1.0),
			})
	return lights


func _spawn_water_splash(local_pos: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = local_pos
	p.z_index = 20
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = 12
	p.lifetime = 0.55
	p.direction = Vector2.UP
	p.spread = 115.0
	p.initial_velocity_min = 16.0
	p.initial_velocity_max = 34.0
	p.gravity = Vector2(0.0, 68.0)
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.4
	p.color = Color(0.45, 0.86, 1.0, 0.95)
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(0.8)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


func _spawn_harvest_celebration(local_pos: Vector2, is_hybrid: bool, is_giant: bool) -> void:
	var burst_col: Color = Color(1.0, 0.88, 0.36, 0.96)
	if is_hybrid:
		burst_col = Color(0.56, 0.96, 1.0, 0.98)
	elif is_giant:
		burst_col = Color(1.0, 0.76, 0.24, 0.98)

	var p := CPUParticles2D.new()
	p.position = local_pos
	p.z_index = 25
	p.one_shot = true
	p.explosiveness = 0.92
	p.amount = 18 if (is_hybrid or is_giant) else 12
	p.lifetime = 0.75
	p.direction = Vector2.UP
	p.spread = 155.0
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 40.0
	p.gravity = Vector2(0.0, 26.0)
	p.scale_amount_min = 1.6
	p.scale_amount_max = 2.8
	p.color = burst_col
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(1.05)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)
