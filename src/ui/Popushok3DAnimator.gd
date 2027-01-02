class_name Popushok3DAnimator
extends RefCounted

## True 3D-Turn & Lively Multi-Part Animation Engine for Popuhovo (Godot 4.7.2 / WebGL2 safe).
## Replaces flat instant flip_x snaps and static sliding sprites in _draw() canvases with:
##   1. Volumetric 10-slice spherical projection + cylindrical directional rim shading.
##   2. Real multi-angle switching (Front <-> 3/4 <-> Side Profile <-> Fluffy Back View)
##      loading assets/original/ui/turn3d/<species>_side.png & <species>_back.png
##      with automatic tinted fallback to generic_side.png / generic_back.png and
##      graceful procedural fallback if textures are not yet present.
##   3. Depth-sorted 3D flapping wings, pattering/skating/kicking pixel paws, elastic
##      squash-and-stretch, velocity banking tilt, natural blinking, and grounded shadows.
##   4. Smooth cylindrical 3D turns for humanoid 4x4 animation sheets (Larn, Otsi, Swamp Master).

const TURN3D_DIR := "res://assets/original/ui/turn3d/"

const FRONT_COS_MIN := 0.24
const BACK_COS_MAX := -0.26
# Gentle curvature for bespoke 8-direction pixel art (preserves exact plump proportions without edge pinching)
const SPHERE_HALF_SPAN := 0.30
const LIGHT_DIR_X := -0.28
const LIGHT_DIR_Z := 0.96

## Species alias map for sharing dedicated turn3d side/back art when variants match silhouette.
const SPECIES_ASSET_ALIASES: Dictionary = {
	"royal_popuh": "player_gold",
	"snezhik_nostar": "snezhik",
	"trepuh_state": "trepuh_muddy",
	"wild_trepuh": "trepuh_muddy",
	"otsi_happy": "otsi",
	"otsi_pie": "otsi",
	"otsi_dramatic": "otsi",
	"otsi_crowned": "otsi",
	"larn_happy": "larn",
	"larn_book": "larn",
	"larn_amused": "larn",
	"swamp_master_happy": "swamp_master",
	"swamp_master_coffee": "swamp_master",
	"swamp_master_mischief": "swamp_master",
}

## Built-in species palette lookup: [fur_mid, fur_hi, fur_sh, outline, wing_tint, paw_tint].
const SPECIES_PALETTES: Dictionary = {
	"player_baby": ["#363446", "#525066", "#22212e", "#12111a", "#787494", "#2c2838"],
	"player_gold": ["#363446", "#525066", "#22212e", "#12111a", "#827c9c", "#2c2838"],
	"royal_popuh": ["#363446", "#525066", "#22212e", "#12111a", "#7c7698", "#2a2636"],
	"snezhik": ["#f1f4fa", "#fffdf8", "#cddcee", "#5b6982", "#d8f2ff", "#667896"],
	"snezhik_nostar": ["#f1f4fa", "#fffdf8", "#cddcee", "#5b6982", "#d8f2ff", "#667896"],
	"frost_elder": ["#d4eafc", "#f6fbff", "#9ec2e8", "#20304c", "#dceeff", "#425c86"],
	"aurora_snezhik": ["#d6c6f8", "#f4eeff", "#a490da", "#302252", "#e2d4ff", "#52407c"],
	"pine_snezhik": ["#f4e0c2", "#fff8ea", "#d4b28e", "#40221c", "#f8e8cc", "#684230"],
	"star_snezhik": ["#84a8d8", "#bcd6f5", "#587ab0", "#354466", "#dbeaff", "#48608a"],
	"super_snezh": ["#edf2fc", "#fffef8", "#c2d4ee", "#384664", "#e4f0ff", "#485c82"],
	"trepuh_state": ["#7e766b", "#9c9488", "#5c554c", "#423c38", "#9c9488", "#48403c"],
	"trepuh_muddy": ["#7e766b", "#9c9488", "#5c554c", "#423c38", "#9c9488", "#48403c"],
	"trepuh_clean": ["#eef2fa", "#ffffff", "#ced8ec", "#4c5c78", "#e8f2ff", "#5c6f92"],
	"wild_trepuh": ["#7e766b", "#9c9488", "#5c554c", "#423c38", "#9c9488", "#48403c"],
	"bramble_trepuh": ["#544c40", "#6b6254", "#3c362e", "#322b26", "#766c5c", "#3a322c"],
	"plum_trepuh": ["#5e5064", "#76667c", "#423748", "#322938", "#82728a", "#3d3244"],
	"bog_trepuh": ["#4f6856", "#68826e", "#364a3d", "#23322a", "#708c76", "#2d4036"],
	"pine_trepuh": ["#443b35", "#5e524a", "#2b2420", "#1e1916", "#6e6056", "#2e2622"],
	"sleepy_trepuh": ["#85786e", "#a89c92", "#5c514a", "#332c28", "#a89c92", "#463c36"],
	"grove_trepuh": ["#695e42", "#8a7e5c", "#48402c", "#2b261a", "#928460", "#3c3524"],
	"bog_berry_trepuh": ["#446664", "#5c8280", "#2c4646", "#1b2c2c", "#668e8c", "#263c3c"],
	"labyrinth_trepuh_king": ["#3c3348", "#584c66", "#241e2e", "#1e1628", "#6c5e7e", "#2b2236"],
	"mint_popuh": ["#cfeeda", "#effcf4", "#a4d4b6", "#4b6b62", "#dbf8e8", "#52786c"],
	"gnezdyuh": ["#a56b3e", "#d6a06e", "#744524", "#3b2113", "#d49c6c", "#54301c"],
	"solar_popuh": ["#fae086", "#fff6ce", "#e0b64c", "#664e36", "#fff0b2", "#82623a"],
	"fire_popuh": ["#ff6c3e", "#ffb874", "#cc3824", "#4a1c18", "#ffa460", "#64261e"],
	"strawberry_popuh": ["#fbd6e2", "#fff2f6", "#e4aec2", "#664c5a", "#ffe6ef", "#7d586c"],
	"lingon_popuh": ["#e66e72", "#ffd2cc", "#ad3c4c", "#4a1c28", "#f8a8a6", "#642636"],
	"blueberry_popuh": ["#4f4496", "#786ec8", "#312866", "#1b1430", "#8274d4", "#2c2254"],
	"healer_trepuh": ["#bab8b6", "#dcdad8", "#8c8b8e", "#42424a", "#dcdad8", "#52505a"],
	"healer_popuh": ["#eef2fa", "#ffffff", "#ced8ec", "#4c5c78", "#f0f6ff", "#5c6f92"],
	"marsh_popuh": ["#98dec6", "#d4f7ea", "#5ea894", "#1e3a38", "#c4f4e4", "#2c5650"],
	"earth_popuh": ["#a8643c", "#d4966a", "#753e22", "#361c12", "#e4c292", "#4e2a18"],
	"midnight_popuh": ["#2e3670", "#5662a6", "#1b2048", "#101228", "#a8c6f0", "#22295c"],
	"gribunchik": ["#e8c48a", "#fff2d6", "#bf8f54", "#4a2a18", "#f4dcb0", "#623a22"],
	"suetun": ["#cfd6e2", "#f4f7fc", "#9da8bc", "#384052", "#e6eef8", "#4a5670"],
	"vnimun": ["#f0d8ae", "#fff7e2", "#c8a472", "#4e3824", "#faedd0", "#644830"],
	"veseluh": ["#f8b48e", "#ffe8c4", "#b88cd4", "#4a2c48", "#e6ccff", "#5e3c66"],
	"sea_popuh": ["#7ce4dc", "#e8fffc", "#3ba8ae", "#184654", "#d6f2ff", "#245c6e"],
	"agent_puhpuher": ["#8e5838", "#c88e64", "#5a3420", "#2a160c", "#c08860", "#3e2214"],
	"shustrik_trader": ["#d49b60", "#f4cc92", "#9e6a3a", "#3e2614", "#ecc48c", "#56361c"],
	"teacher_chistyushok": ["#e6f2fa", "#ffffff", "#b8d6ea", "#425a72", "#e2f4ff", "#546c86"],
	"teacher_nest_teacher": ["#c49266", "#e6be92", "#8e5f3a", "#3e2414", "#dbb082", "#52321e"],
	"teacher_pirozhochek": ["#f2c88c", "#fff0ce", "#c89254", "#4e3018", "#fae0b0", "#684224"],
	"teacher_strict_white_teacher": ["#eef2f8", "#ffffff", "#c2cee0", "#3e4a60", "#e8eef8", "#505c74"],
	"teacher_travnichok": ["#a8d6a0", "#dcf6d4", "#72a66e", "#2b4a2c", "#c6ecc0", "#3a5e3c"],
	"teacher_veterok": ["#c6e8f8", "#eefaff", "#8ec0dc", "#34546e", "#dcf4ff", "#446886"],
	"larn": ["#628cc8", "#d6ecff", "#2e4678", "#161a2e", "#b4dcff", "#24365c"],
	"otsi": ["#c4343c", "#ffe6b8", "#761822", "#2c1414", "#ffd684", "#4c1c20"],
	"swamp_master": ["#348648", "#54ae62", "#225e34", "#1c1412", "#b27842", "#2c2218"],
}

static var _tex_cache: Dictionary = {}
static var _world_grid_cache: Dictionary = {}
static var _run_frame_cache: Dictionary = {}
static var _fly_frame_cache: Dictionary = {}
static var _bespoke_fly_cache: Dictionary = {}
static var _idle_frame_cache: Dictionary = {}
static var _wing_cache_ready: bool = false
static var _wing_cache: Array[Texture2D] = []

const FOLDED_WING_SPECIES: Array[String] = []


# ==============================================================================
# PER-ACTOR PERSISTENT 3D ANIMATION STATE RIG
# ==============================================================================
class TurnRig extends RefCounted:
	var species_id: String = "player_baby"
	var facing_sign: float = 1.0
	var yaw: float = 0.42
	var target_yaw: float = 0.42
	var spin_remaining: float = 0.0
	var spin_speed: float = 10.5
	var spin_dir: float = 1.0
	var gait_phase: float = 0.0
	var wing_phase: float = 0.0
	var idle_clock: float = 0.0
	var squash: Vector2 = Vector2.ONE
	var tilt_rad: float = 0.0
	var hop_px: float = 0.0
	var last_pos: Vector2 = Vector2.INF
	var vel: Vector2 = Vector2.ZERO
	var blink_timer: float = 0.0
	var next_blink: float = 2.6
	var wing_tint: Color = Color.WHITE
	var paw_tint: Color = Color("#4a3a36")
	var body_tint: Color = Color.WHITE
	var auto_face_velocity: bool = true
	var prefer_side_pivot: bool = false

	var _squash_vel: Vector2 = Vector2.ZERO
	var _yaw_override_this_step: bool = false

	func _init(sp_id: String = "player_baby", start_facing: float = 1.0) -> void:
		species_id = sp_id
		facing_sign = 1.0 if start_facing >= 0.0 else -1.0
		yaw = 0.42 * facing_sign
		target_yaw = 0.42 * facing_sign
		idle_clock = randf() * TAU
		gait_phase = randf() * TAU
		wing_phase = randf() * TAU
		next_blink = randf_range(1.8, 4.4)
		apply_species_palette(sp_id)

	func apply_species_palette(sp_id: String) -> void:
		species_id = sp_id
		var cols: Dictionary = TurnRig.resolve_species_colors(sp_id)
		var wing_v: Variant = cols.get("wing", Color.WHITE)
		var paw_v: Variant = cols.get("paw", Color("#4a3a36"))
		wing_tint = wing_v as Color if wing_v is Color else Color.WHITE
		paw_tint = paw_v as Color if paw_v is Color else Color("#4a3a36")
		body_tint = Color.WHITE

	static func resolve_species_colors(sp_id: String) -> Dictionary:
		var key: String = sp_id
		if not SPECIES_PALETTES.has(key) and SPECIES_ASSET_ALIASES.has(key):
			key = str(SPECIES_ASSET_ALIASES[key])
		if SPECIES_PALETTES.has(key):
			var raw_v: Variant = SPECIES_PALETTES[key]
			if raw_v is Array:
				var arr: Array = raw_v as Array
				if arr.size() >= 6:
					return {
						"fur": Color(str(arr[0])),
						"fur_hi": Color(str(arr[1])),
						"fur_sh": Color(str(arr[2])),
						"outline": Color(str(arr[3])),
						"wing": Color(str(arr[4])),
						"paw": Color(str(arr[5])),
					}
		var ml: MainLoop = Engine.get_main_loop()
		if ml is SceneTree:
			var tree: SceneTree = ml as SceneTree
			if tree.root != null and tree.root.has_node("DataRegistry"):
				var reg: Node = tree.root.get_node("DataRegistry")
				if reg != null and reg.has_method("get_popushok"):
					var info_v: Variant = reg.call("get_popushok", sp_id)
					if info_v is Dictionary:
						var info: Dictionary = info_v as Dictionary
						var pal_v: Variant = info.get("palette", {})
						if pal_v is Dictionary and not (pal_v as Dictionary).is_empty():
							var pal: Dictionary = pal_v as Dictionary
							var fur_c := Color(str(pal.get("fur_mid", "#d8d4de")))
							var hi_c := Color(str(pal.get("fur_hi", "#f4f2f8")))
							var sh_c := Color(str(pal.get("fur_sh", "#a8a2b2")))
							var ol_c := Color(str(pal.get("outline", "#3a3444")))
							var wl_c := Color(str(pal.get("wing_lt", "#e2deec")))
							return {
								"fur": fur_c,
								"fur_hi": hi_c,
								"fur_sh": sh_c,
								"outline": ol_c,
								"wing": wl_c.lightened(0.12),
								"paw": sh_c.darkened(0.28),
							}
		return {
			"fur": Color("#c8c2d0"),
			"fur_hi": Color("#ebe7f2"),
			"fur_sh": Color("#948da0"),
			"outline": Color("#383242"),
			"wing": Color("#e0dce8"),
			"paw": Color("#4a3a36"),
		}

	func set_facing(dir_x: float, angle_rad: float = 0.56, turn_via_back: bool = false) -> void:
		var new_sign: float = 1.0 if dir_x >= 0.0 else -1.0
		var reversed: bool = (new_sign * facing_sign) < 0.0
		facing_sign = new_sign
		var mag: float = clampf(absf(angle_rad), 0.0, PI)
		target_yaw = wrapf(mag * new_sign, -PI, PI)
		_yaw_override_this_step = true
		if reversed:
			trigger_hop_squash(0.96, 1.04)
			if turn_via_back and spin_remaining <= 0.01:
				var cur_y: float = wrapf(yaw, -PI, PI)
				var short_d: float = angle_difference(cur_y, target_yaw)
				var long_d: float = (short_d - TAU) if short_d > 0.0 else (short_d + TAU)
				spin_dir = 1.0 if long_d >= 0.0 else -1.0
				spin_remaining = absf(long_d)
				spin_speed = maxf(spin_speed, 11.0)

	func set_yaw_direct(angle_rad: float) -> void:
		var wrapped: float = wrapf(angle_rad, -PI, PI)
		yaw = wrapped
		target_yaw = wrapped
		spin_remaining = 0.0
		if absf(sin(wrapped)) > 0.02:
			facing_sign = 1.0 if sin(wrapped) >= 0.0 else -1.0
		_yaw_override_this_step = true

	func trigger_spin(turns: float = 1.0, dir: float = 1.0, speed_rad: float = 11.5) -> void:
		var clean_turns: float = maxf(0.25, absf(turns))
		spin_dir = 1.0 if dir >= 0.0 else -1.0
		spin_speed = maxf(2.5, absf(speed_rad))
		spin_remaining = clean_turns * TAU
		trigger_hop_squash(0.95, 1.05)

	func trigger_hop_squash(_sx: float = 1.0, _sy: float = 1.0) -> void:
		# Keep pixel-art sprites strictly undistorted (no squash-and-stretch deformation)
		squash = Vector2.ONE
		_squash_vel = Vector2.ZERO

	func is_spinning() -> bool:
		return spin_remaining > 0.001

	func step(delta: float, cur_pos: Vector2 = Vector2.INF, mode: String = "idle", speed_hint: float = -1.0) -> void:
		var dt: float = clampf(delta, 0.0, 0.1)
		if dt <= 0.0:
			return

		idle_clock += dt

		# 1. Derive smooth velocity from world/canvas position when provided
		var has_pos: bool = cur_pos != Vector2.INF and cur_pos.is_finite()
		if has_pos:
			if last_pos != Vector2.INF and last_pos.is_finite() and dt > 0.0001:
				var dp: Vector2 = cur_pos - last_pos
				if dp.length_squared() <= 67600.0:  # Ignore sudden teleports > 260 px
					var inst_vel: Vector2 = dp / dt
					vel = vel.lerp(inst_vel, clampf(dt * 14.0, 0.0, 1.0))
				else:
					vel = Vector2.ZERO
			last_pos = cur_pos
		else:
			if speed_hint >= 0.0:
				vel.x = lerpf(vel.x, facing_sign * speed_hint, clampf(dt * 8.0, 0.0, 1.0))
				vel.y = lerpf(vel.y, 0.0, clampf(dt * 8.0, 0.0, 1.0))
			else:
				vel = vel.lerp(Vector2.ZERO, clampf(dt * 8.0, 0.0, 1.0))

		var move_speed: float = speed_hint if speed_hint >= 0.0 else vel.length()

		# 2. Auto-derive 3D facing yaw from horizontal velocity unless explicitly overridden
		if has_pos and auto_face_velocity and not _yaw_override_this_step and spin_remaining <= 0.001:
			if absf(vel.x) > 8.0:
				var new_sign: float = 1.0 if vel.x >= 0.0 else -1.0
				var base_ang: float = 0.56
				if prefer_side_pivot:
					base_ang = 0.72
				elif mode == "run" or mode == "skate" or mode == "fly" or move_speed > 95.0:
					base_ang = 0.66
				if new_sign * facing_sign < 0.0:
					trigger_hop_squash(0.96, 1.04)
				facing_sign = new_sign
				target_yaw = base_ang * new_sign
		_yaw_override_this_step = false

		# 3. Advance continuous 3D yaw or active 360-degree spin
		if spin_remaining > 0.001:
			var end_ease: float = clampf(spin_remaining / 0.55, 0.35, 1.0)
			var ang_step: float = minf(spin_remaining, spin_speed * end_ease * dt)
			yaw = wrapf(yaw + spin_dir * ang_step, -PI, PI)
			spin_remaining = maxf(0.0, spin_remaining - ang_step)
			if spin_remaining <= 0.001:
				spin_remaining = 0.0
		elif mode == "tumble":
			yaw = wrapf(yaw + facing_sign * 9.2 * dt, -PI, PI)
		else:
			var diff: float = angle_difference(yaw, target_yaw)
			if absf(diff) <= 0.002:
				yaw = wrapf(target_yaw, -PI, PI)
			else:
				yaw = wrapf(yaw + diff * clampf(dt * 10.5, 0.0, 1.0), -PI, PI)

		# 4. Advance gait, wing flap, and crisp rhythmic run/walk vertical stride (zero pixel-deforming tilt)
		var target_hop: float = 0.0
		match mode:
			"walk":
				var wm: float = clampf(move_speed / 55.0, 0.80, 1.55) if move_speed > 1.0 else 1.0
				gait_phase = fmod(gait_phase + dt * 10.2 * wm, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 8.0, TAU * 16.0)
				var w_beat: int = int(floorf(gait_phase / (PI * 0.5))) % 4
				target_hop = 2.0 if (w_beat == 0 or w_beat == 2) else 0.0
			"run":
				var rm: float = clampf(move_speed / 72.0, 0.92, 1.65) if move_speed > 1.0 else 1.15
				gait_phase = fmod(gait_phase + dt * 14.8 * rm, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 13.0, TAU * 16.0)
				var r_beat: int = int(floorf(gait_phase / (PI * 0.5))) % 4
				target_hop = 3.0 if r_beat == 0 else (2.0 if r_beat == 2 else 0.0)
			"skate":
				var sm: float = clampf(move_speed / 95.0, 0.80, 1.85) if move_speed > 1.0 else 1.0
				gait_phase = fmod(gait_phase + dt * 6.2 * sm, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 10.6, TAU * 16.0)
				var spin_lift: float = sin(clampf(spin_remaining / TAU, 0.0, 1.0) * PI) * 7.0 if spin_remaining > 0.001 else 0.0
				target_hop = absf(sin(gait_phase)) * 2.5 + spin_lift
			"fly":
				gait_phase = fmod(gait_phase + dt * 5.0, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 17.8, TAU * 16.0)
				target_hop = sin(idle_clock * 4.2) * 3.5
			"hop":
				gait_phase = fmod(gait_phase + dt * 9.5, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 15.5, TAU * 16.0)
				target_hop = absf(sin(gait_phase)) * 10.0
			"sing":
				gait_phase = fmod(gait_phase + dt * 6.8, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 9.8, TAU * 16.0)
				target_hop = absf(sin(gait_phase)) * 4.5
			"dangle":
				gait_phase = fmod(gait_phase + dt * 11.5, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 13.5, TAU * 16.0)
				target_hop = sin(idle_clock * 3.4) * 2.5
			"tumble":
				gait_phase = fmod(gait_phase + dt * 12.2, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 18.0, TAU * 16.0)
				target_hop = absf(sin(gait_phase)) * 6.0
			_:
				gait_phase = fmod(gait_phase + dt * 2.2, TAU * 16.0)
				wing_phase = fmod(wing_phase + dt * 4.2, TAU * 16.0)
				target_hop = 0.0

		hop_px = lerpf(hop_px, target_hop, clampf(dt * 28.0, 0.0, 1.0))
		tilt_rad = 0.0
		squash = Vector2.ONE
		_squash_vel = Vector2.ZERO

		# 6. Natural periodic blinking
		if blink_timer > 0.0:
			blink_timer = maxf(0.0, blink_timer - dt)
		else:
			next_blink -= dt
			if next_blink <= 0.0:
				blink_timer = 0.15
				next_blink = randf_range(2.3, 4.9)


# ==============================================================================
# CACHED ASSET LOADER & SPECIES COLOR LOOKUP
# ==============================================================================
static func clear_cache() -> void:
	_tex_cache.clear()
	_world_grid_cache.clear()
	_run_frame_cache.clear()
	_fly_frame_cache.clear()
	_bespoke_fly_cache.clear()
	_idle_frame_cache.clear()
	_wing_cache_ready = false
	_wing_cache.clear()


# ==============================================================================
# 1:1 NATIVE WORLD-PIXEL GRID QUANTIZER (ELIMINATES MIXELS & "PASTED STICKER" LOOK!)
# ==============================================================================
const WORLD_PAD_X := 4
const WORLD_PAD_TOP := 2
const WORLD_PAD_BOT := 3


static func get_world_grid_texture(base_tex: Texture2D, target_h: int, species_id: String = "") -> Texture2D:
	if base_tex == null:
		return null
	var th: int = clampi(target_h, 16, 64)
	var key: String = "%d|%d|%s" % [base_tex.get_instance_id(), th, species_id]
	if _world_grid_cache.has(key):
		var c: Variant = _world_grid_cache[key]
		return c as Texture2D if c is Texture2D else base_tex

	var src: Image = base_tex.get_image()
	if src == null or src.is_empty():
		_world_grid_cache[key] = base_tex
		return base_tex
	if src.is_compressed():
		src = src.duplicate() as Image
		src.decompress()
	if src.get_format() != Image.FORMAT_RGBA8:
		src = src.duplicate() as Image
		src.convert(Image.FORMAT_RGBA8)

	var sw: int = src.get_width()
	var sh: int = src.get_height()
	if sw < 8 or sh < 8:
		_world_grid_cache[key] = base_tex
		return base_tex

	var tw: int = maxi(12, int(roundf(float(sw) * float(th) / float(sh))))
	# Collect bright specular eye-shine coordinates in face band before downscale so eyes stay sparkling!
	var used_src: Rect2i = src.get_used_rect()
	var eye_glints: Array[Vector2i] = []
	var face_y0: int = used_src.position.y + int(float(used_src.size.y) * 0.24)
	var face_y1: int = used_src.position.y + int(float(used_src.size.y) * 0.58)
	for sy: int in range(face_y0, mini(sh - 1, face_y1)):
		for sx: int in range(maxi(1, used_src.position.x), mini(sw - 1, used_src.end.x)):
			var sc: Color = src.get_pixel(sx, sy)
			if sc.a > 0.8:
				var sl: float = 0.299 * sc.r + 0.587 * sc.g + 0.114 * sc.b
				var s_sat: float = maxf(sc.r, maxf(sc.g, sc.b)) - minf(sc.r, minf(sc.g, sc.b))
				if sl > 0.84 and s_sat < 0.22:
					# Confirm adjacent dark pupil pixel so we don't pick white fur
					var near_dark: bool = false
					for oy: int in [-1, 0, 1]:
						for ox: int in [-1, 0, 1]:
							var nc: Color = src.get_pixel(sx + ox, sy + oy)
							if nc.a > 0.8 and (0.299 * nc.r + 0.587 * nc.g + 0.114 * nc.b) < 0.34:
								near_dark = true
								break
						if near_dark:
							break
					if near_dark:
						eye_glints.append(Vector2i(
							clampi(int(roundf(float(sx) * float(tw) / float(sw))), 0, tw - 1),
							clampi(int(roundf(float(sy) * float(th) / float(sh))), 0, th - 1)
						))

	# Clean Lanczos downsample onto exact 1:1 world pixel grid (zero mixels!)
	var resized: Image = src.duplicate() as Image
	resized.resize(tw, th, Image.INTERPOLATE_LANCZOS)

	# Hard alpha crisp-edge cutoff (eliminates fuzzy bilinear halos) + species-matched crisp 1px dark outline
	var sp_cols: Dictionary = get_species_colors(species_id)
	var ol_v: Variant = sp_cols.get("outline", Color("#22181c"))
	var ol_col: Color = (ol_v as Color) if (ol_v is Color) else Color("#22181c")
	ol_col = Color(ol_col.r * 0.88, ol_col.g * 0.86, ol_col.b * 0.88, 1.0)
	var ol_lum: float = 0.299 * ol_col.r + 0.587 * ol_col.g + 0.114 * ol_col.b

	var out_w: int = tw + WORLD_PAD_X * 2
	var out_h: int = th + WORLD_PAD_TOP + WORLD_PAD_BOT
	var out: Image = Image.create(out_w, out_h, false, Image.FORMAT_RGBA8)
	for y: int in range(th):
		for x: int in range(tw):
			var c: Color = resized.get_pixel(x, y)
			if c.a >= 0.44:
				out.set_pixel(x + WORLD_PAD_X, y + WORLD_PAD_TOP, Color(c.r, c.g, c.b, 1.0))

	# Reinforce 1-world-pixel crisp silhouette outline so world Popushki match the signpost/campfire/houses 1:1!
	var snap: Image = out.duplicate() as Image
	for y: int in range(1, out_h - 1):
		for x: int in range(1, out_w - 1):
			var cur: Color = snap.get_pixel(x, y)
			if cur.a > 0.5:
				var touches_bg: bool = (
					snap.get_pixel(x - 1, y).a < 0.5
					or snap.get_pixel(x + 1, y).a < 0.5
					or snap.get_pixel(x, y - 1).a < 0.5
					or snap.get_pixel(x, y + 1).a < 0.5
				)
				if touches_bg:
					var clum: float = 0.299 * cur.r + 0.587 * cur.g + 0.114 * cur.b
					if clum > ol_lum + 0.10:
						var blended: Color = cur.lerp(ol_col, 0.72)
						out.set_pixel(x, y, Color(blended.r, blended.g, blended.b, 1.0))

	# Restore crisp eye glints so faces stay lively & expressive at 1:1 world grid
	for gp: Vector2i in eye_glints:
		var gx: int = gp.x + WORLD_PAD_X
		var gy: int = gp.y + WORLD_PAD_TOP
		if gx >= 0 and gx < out_w and gy >= 0 and gy < out_h and out.get_pixel(gx, gy).a > 0.5:
			var cur_g: Color = out.get_pixel(gx, gy)
			out.set_pixel(gx, gy, cur_g.lerp(Color(0.99, 0.99, 1.0, 1.0), 0.75))

	var grid_tex: ImageTexture = ImageTexture.create_from_image(out)
	_world_grid_cache[key] = grid_tex
	return grid_tex


# ==============================================================================
# CRISP 4-BEAT PIXEL-ART RUN FRAME GENERATOR & BESPOKE OVERRIDE CACHE
# ==============================================================================
static func _find_bottom_outline_color(img: Image, x0: int, x1: int, y1: int) -> Color:
	var best_col := Color(0.18, 0.14, 0.16, 1.0)
	var best_lum: float = 9.0
	var start_y: int = maxi(0, y1 - 8)
	for y: int in range(start_y, y1):
		for x: int in range(x0, x1):
			var c: Color = img.get_pixel(x, y)
			if c.a > 0.5:
				var lum: float = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
				if lum < best_lum:
					best_lum = lum
					best_col = Color(c.r, c.g, c.b, 1.0)
	return best_col


static func _seal_run_outline(out: Image, outline_col: Color, x_min: int, x_max: int, y_min: int, y_max: int) -> void:
	var w: int = out.get_width()
	var h: int = out.get_height()
	var ol_lum: float = 0.299 * outline_col.r + 0.587 * outline_col.g + 0.114 * outline_col.b
	var snap: Image = out.duplicate() as Image
	for y: int in range(maxi(1, y_min), mini(h - 1, y_max)):
		for x: int in range(maxi(1, x_min), mini(w - 1, x_max)):
			if snap.get_pixel(x, y).a < 0.5:
				var up: Color = snap.get_pixel(x, y - 1)
				if up.a > 0.5:
					var ul: float = 0.299 * up.r + 0.587 * up.g + 0.114 * up.b
					if ul > ol_lum + 0.08:
						out.set_pixel(x, y, outline_col)


static func _build_side_run_frame(
	src: Image,
	used: Rect2i,
	paw_y: int,
	fx_min: int,
	fx_max: int,
	paw_mid: int,
	outline_col: Color,
	hind_dx: int,
	hind_dy: int,
	front_dx: int,
	front_dy: int,
	body_dx: int,
	tail_dx: int,
	tail_dy: int
) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var y1: int = used.end.y
	var out: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)

	# 1. Copy upper torso/head (with subtle energetic forward lean on leap) and streaming tail behind fx_min
	var tail_split_x: int = maxi(x0, fx_min + 1)
	for y: int in range(y0, paw_y):
		for x: int in range(x0, x1):
			var px: Color = src.get_pixel(x, y)
			if px.a <= 0.5:
				continue
			var is_tail: bool = (x < tail_split_x)
			var nx: int = x + (tail_dx if is_tail else body_dx)
			var ny: int = y + (tail_dy if is_tail else 0)
			if nx >= 0 and nx < w and ny >= 0 and ny < h:
				out.set_pixel(nx, ny, px)
		# Keep clean bridge at tail root when tail kicks back & body leans forward
		if tail_split_x > x0 and tail_split_x < x1:
			var root_c: Color = src.get_pixel(tail_split_x, y)
			if root_c.a > 0.5:
				for bx: int in range(mini(tail_split_x + tail_dx, tail_split_x + body_dx), maxi(tail_split_x + tail_dx, tail_split_x + body_dx) + 1):
					if bx >= 0 and bx < w and out.get_pixel(bx, y).a < 0.5:
						out.set_pixel(bx, y, root_c)

	# 2. Preserve lower tail pixels strictly left of fx_min (shifted with tail motion)
	for y: int in range(paw_y, y1):
		for x: int in range(x0, maxi(x0, fx_min)):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var nx: int = x + tail_dx
				var ny: int = y + tail_dy
				if nx >= 0 and nx < w and ny >= 0 and ny < h:
					out.set_pixel(nx, ny, px)

	# 3. Seamless arched lower belly bridge so wide leaping paws NEVER leave a gap under the tummy
	for x: int in range(fx_min, fx_max + 1):
		var above1: Color = src.get_pixel(x, maxi(0, paw_y - 1))
		if above1.a > 0.5:
			var above2: Color = src.get_pixel(x, maxi(0, paw_y - 2))
			var fill_c: Color = above2 if above2.a > 0.5 else above1
			var nx: int = x + body_dx
			if nx >= 0 and nx < w:
				out.set_pixel(nx, paw_y, fill_c)
				if paw_y + 1 < h and x >= fx_min + 2 and x <= fx_max - 2:
					out.set_pixel(nx, paw_y + 1, outline_col)

	# 4. Shift HIND leg/paw cluster [fx_min..paw_mid-1]
	for y: int in range(paw_y, y1):
		var ny: int = y + hind_dy
		if ny < 0 or ny >= h:
			continue
		for x: int in range(fx_min, paw_mid):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var nx: int = x + hind_dx
				if nx >= 0 and nx < w:
					out.set_pixel(nx, ny, px)
				# Diagonal thigh connection on wide leaps so hind leg stays seamlessly attached to hip!
				if y == paw_y and absi(hind_dx) >= 3:
					var mid_x: int = x + hind_dx / 2
					if mid_x >= 0 and mid_x < w and out.get_pixel(mid_x, y).a < 0.5:
						out.set_pixel(mid_x, y, px)

	# 5. Shift FRONT leg/paw cluster [paw_mid..x1-1]
	for y: int in range(paw_y, y1):
		var ny: int = y + front_dy
		if ny < 0 or ny >= h:
			continue
		for x: int in range(paw_mid, x1):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var nx: int = x + front_dx
				if nx >= 0 and nx < w:
					out.set_pixel(nx, ny, px)
				if y == paw_y and absi(front_dx) >= 3:
					var mid_x: int = x + front_dx / 2
					if mid_x >= 0 and mid_x < w and out.get_pixel(mid_x, y).a < 0.5:
						out.set_pixel(mid_x, y, px)

	# 6. Crisp dark outline closure under shifted paw seam
	_seal_run_outline(out, outline_col, 1, w - 1, maxi(1, paw_y - 2), h - 1)
	return ImageTexture.create_from_image(out)


static func _compute_head_cx(src: Image, used: Rect2i) -> int:
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var top_end: int = mini(used.end.y, y0 + maxi(4, int(float(used.size.y) * 0.24)))
	var sum_cx: float = 0.0
	var cnt_cx: int = 0
	for y: int in range(y0, top_end):
		var rx_min: int = x1
		var rx_max: int = x0 - 1
		for x: int in range(x0, x1):
			if src.get_pixel(x, y).a > 0.5:
				if x < rx_min:
					rx_min = x
				if x > rx_max:
					rx_max = x
		if rx_max >= rx_min:
			sum_cx += float(rx_min + rx_max) * 0.5
			cnt_cx += 1
	return int(roundf(sum_cx / float(cnt_cx))) if cnt_cx > 0 else ((x0 + x1) / 2)


static func _find_row_runs(src: Image, x0: int, x1: int, y: int) -> Array[Vector2i]:
	var runs: Array[Vector2i] = []
	if y < 0 or y >= src.get_height():
		return runs
	var in_run: bool = false
	var r_start: int = x0
	for x: int in range(x0, x1):
		var opaque: bool = src.get_pixel(x, y).a > 0.5
		if opaque and not in_run:
			in_run = true
			r_start = x
		elif not opaque and in_run:
			in_run = false
			runs.append(Vector2i(r_start, x - 1))
	if in_run:
		runs.append(Vector2i(r_start, x1 - 1))
	return runs


static func _has_isolated_bottom_tail(src: Image, used: Rect2i, head_cx: int) -> bool:
	var runs: Array[Vector2i] = _find_row_runs(src, used.position.x, used.end.x, used.end.y - 1)
	if runs.is_empty():
		return false
	var tail_thresh: float = maxf(7.5, float(used.size.x) * 0.23)
	for r: Vector2i in runs:
		var mid: float = float(r.x + r.y) * 0.5
		if absf(mid - float(head_cx)) <= tail_thresh:
			return false
	return true


static func _detect_front_paw_pair(src: Image, used: Rect2i, head_cx: int) -> Dictionary:
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y1: int = used.end.y
	var max_paw_w: int = maxi(4, int(roundf(float(used.size.x) * 0.21)))
	var left_lim: float = float(head_cx) - maxf(9.0, float(used.size.x) * 0.27)
	var right_lim: float = float(head_cx) + maxf(7.5, float(used.size.x) * 0.22)
	var paw_h: int = 3 if used.size.y >= 46 else 2
	var pad_reach: int = 1 if used.size.x >= 46 else 0
	# Scan upward from bottom row for the first row with 2 discrete paw clusters near head_cx (excluding side tails!)
	for dy: int in [1, 2, 3, 4]:
		var y: int = y1 - dy
		var runs: Array[Vector2i] = _find_row_runs(src, x0, x1, y)
		var near: Array[Vector2i] = []
		for r: Vector2i in runs:
			var rw: int = r.y - r.x + 1
			var mid: float = float(r.x + r.y) * 0.5
			if rw <= max_paw_w and mid >= left_lim and mid <= right_lim:
				near.append(r)
		if near.size() >= 2:
			# Pick the 2 clusters closest to head_cx and order left-to-right
			var scored: Array[Dictionary] = []
			for r: Vector2i in near:
				var mid: float = float(r.x + r.y) * 0.5
				scored.append({"r": r, "d": absf(mid - float(head_cx))})
			scored.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
			var p0: Vector2i = scored[0]["r"] as Vector2i
			var p1: Vector2i = scored[1]["r"] as Vector2i
			if p0.x > p1.x:
				var tmp: Vector2i = p0
				p0 = p1
				p1 = tmp
			var gap_mid: int = (p0.y + p1.x) / 2
			var lx0: int = maxi(x0, p0.x - pad_reach)
			var lx1: int = mini(gap_mid + 1, p0.y + 1 + pad_reach)
			var rx0: int = maxi(gap_mid + 1, p1.x - pad_reach)
			var rx1: int = mini(x1, p1.y + 1 + pad_reach)
			return {
				"paw_top": maxi(used.position.y + 8, y - paw_h),
				"paw_bot": mini(y1, y + 2),
				"left": Vector2i(lx0, lx1),
				"right": Vector2i(rx0, rx1),
			}
	# Fallback for front/back views whose paws are merged in a single contour
	var half_span: int = clampi(int(roundf(float(used.size.x) * 0.20)), 5, 11)
	var gap_pad: int = 1 if half_span >= 7 else 0
	return {
		"paw_top": maxi(used.position.y + 8, y1 - (paw_h + 2)),
		"paw_bot": y1,
		"left": Vector2i(maxi(x0, head_cx - half_span), head_cx - gap_pad),
		"right": Vector2i(head_cx + gap_pad, mini(x1, head_cx + half_span)),
	}


static func _build_front_back_run_frame(
	src: Image,
	used: Rect2i,
	head_cx: int,
	paw_top: int,
	paw_bot: int,
	step_paw: Vector2i,
	tuck_paw: Vector2i,
	step_is_left: bool,
	is_back_view: bool,
	outline_col: Color,
	pad_col: Color
) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var y1: int = used.end.y
	var out: Image = src.duplicate() as Image
	var clear_c := Color(0.0, 0.0, 0.0, 0.0)

	var stride_scale: int = 2 if used.size.y >= 46 else 1
	var step_down: int = 2 * stride_scale
	var tuck_up: int = 2 * stride_scale
	var wing_lift: int = 2 * stride_scale

	# 1. Lift ONLY true protruding wings (columns with transparent air underneath!) so hips & big tails NEVER slice!
	var wing_y0: int = y0 + int(float(used.size.y) * 0.36)
	var wing_y1: int = mini(paw_top - 1, y0 + int(float(used.size.y) * 0.72))
	var wing_inner: int = maxi(8, int(float(used.size.x) * 0.27))
	var wing_l_end: int = maxi(x0, head_cx - wing_inner)
	var wing_r_start: int = mini(x1, head_cx + wing_inner)
	for side_range: Array in [[x0, wing_l_end], [wing_r_start, x1]]:
		var rx0: int = int(side_range[0])
		var rx1: int = int(side_range[1])
		if rx1 <= rx0:
			continue
		for x: int in range(rx0, rx1):
			# Only lift if this column is a free overhanging wing (air below wing_y1, NOT a ground-connected tail/hip!)
			if wing_y1 + 1 < h and (src.get_pixel(x, wing_y1).a > 0.5 or src.get_pixel(x, wing_y1 + 1).a > 0.5):
				continue
			for y: int in range(wing_y0, wing_y1):
				if src.get_pixel(x, y).a > 0.5:
					out.set_pixel(x, y, clear_c)
			for y: int in range(wing_y0, wing_y1):
				var px: Color = src.get_pixel(x, y)
				if px.a > 0.5:
					var ny: int = y - wing_lift
					if ny >= 0 and ny < h:
						out.set_pixel(x, ny, px)

	# 2. Gentle tail bounce on front view's disconnected side curled tail (strictly outside both paws, zero gap)
	if not is_back_view:
		var tail_x_start: int = maxi(step_paw.y, tuck_paw.y) + 2
		if tail_x_start < x1 - 2:
			var t_y0: int = maxi(y0 + int(float(used.size.y) * 0.74), paw_top - 1)
			var tail_dx: int = stride_scale if step_is_left else 0
			var tail_dy: int = -stride_scale if step_is_left else 0
			if tail_dx != 0 or tail_dy != 0:
				for x: int in range(tail_x_start, x1):
					for y: int in range(t_y0, y1):
						if src.get_pixel(x, y).a > 0.5:
							out.set_pixel(x, y, clear_c)
				for x: int in range(tail_x_start, x1):
					for y: int in range(t_y0, y1):
						var px: Color = src.get_pixel(x, y)
						if px.a > 0.5:
							var nx: int = clampi(x + tail_dx, 0, w - 1)
							var ny: int = clampi(y + tail_dy, 0, h - 1)
							out.set_pixel(nx, ny, px)

	# 3. TUCKED PAW: lift cleanly UP by tuck_up & seal tummy curve so NO jagged gap ever appears!
	var tx0: int = maxi(0, tuck_paw.x)
	var tx1: int = mini(w, tuck_paw.y)
	for x: int in range(tx0, tx1):
		for y: int in range(paw_top, mini(h, paw_bot + 1)):
			out.set_pixel(x, y, clear_c)
		for y: int in range(paw_top, mini(h, paw_bot)):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var ny: int = y - tuck_up
				if ny >= 0 and ny < h:
					out.set_pixel(x, ny, px)
		# Keep clean continuous tummy-to-paw outline edge right below tucked paw
		var rim_y: int = paw_bot - tuck_up
		if rim_y >= 1 and rim_y < h and out.get_pixel(x, rim_y).a < 0.5 and out.get_pixel(x, rim_y - 1).a > 0.5:
			out.set_pixel(x, rim_y, outline_col)

	# 4. STEPPING PAW: reach decisively DOWN/FORWARD by step_down (extending cleanly toward ground/camera!)
	var sx0: int = maxi(0, step_paw.x)
	var sx1: int = mini(w, step_paw.y)
	for x: int in range(sx0, sx1):
		# Fill seamless leg bridge from paw_top..paw_top+step_down so extended leg stays solidly attached!
		var top_fill: Color = src.get_pixel(x, maxi(0, paw_top - 1))
		if top_fill.a < 0.5:
			top_fill = src.get_pixel(x, paw_top)
		if top_fill.a > 0.5:
			for by: int in range(paw_top, mini(h, paw_top + step_down + 1)):
				out.set_pixel(x, by, top_fill)
		# Copy stepping paw shifted DOWN by step_down
		for y: int in range(paw_top, mini(h, paw_bot)):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var ny: int = y + step_down
				if ny >= 0 and ny < h:
					out.set_pixel(x, ny, px)
		# Crisp side outline along the newly extended leg columns
		if x == sx0 and sx0 > 0:
			for by: int in range(paw_top + 1, mini(h, paw_bot + step_down)):
				if out.get_pixel(sx0, by).a > 0.5 and out.get_pixel(sx0 - 1, by).a < 0.5:
					out.set_pixel(sx0, by, outline_col)
		if x == sx1 - 1 and sx1 < w:
			for by: int in range(paw_top + 1, mini(h, paw_bot + step_down)):
				if out.get_pixel(sx1 - 1, by).a > 0.5 and out.get_pixel(sx1, by).a < 0.5:
					out.set_pixel(sx1 - 1, by, outline_col)

	# On BACK view (running away from camera), paint a cute tiny 2x1 paw-pad sole glint on the kicking hind paw!
	if is_back_view and sx1 - sx0 >= 3:
		var pcx: int = (sx0 + sx1) / 2
		var pcy: int = mini(h - 2, paw_bot - 1 + step_down - stride_scale)
		if pcy >= 0 and pcy < h - 1 and pcx > 0 and pcx < w - 1:
			out.set_pixel(pcx, pcy, pad_col)
			if sx1 - sx0 >= 4:
				out.set_pixel(pcx - 1, pcy, pad_col)

	# 5. Crisp dark outline closure under BOTH lifted and extended paws
	_seal_run_outline(out, outline_col, maxi(1, x0 - 2), mini(w - 1, x1 + 2), maxi(1, paw_top - tuck_up - 1), h - 1)
	return ImageTexture.create_from_image(out)


const FULLRES_PAD_X := 8
const FULLRES_PAD_Y := 6


static func _pad_image_symmetric(src: Image, pad_x: int, pad_y: int) -> Image:
	var out: Image = Image.create(src.get_width() + pad_x * 2, src.get_height() + pad_y * 2, false, Image.FORMAT_RGBA8)
	out.blit_rect(src, Rect2i(0, 0, src.get_width(), src.get_height()), Vector2i(pad_x, pad_y))
	return out


static func get_run_frame_texture(
	base_tex: Texture2D,
	species_id: String,
	angle_name: String,
	is_front_or_back: bool,
	phase_idx: int
) -> Texture2D:
	if base_tex == null:
		return null
	var p_idx: int = 0 if phase_idx == 0 else 1
	var sp: String = species_id.strip_edges()

	# 1. Optional bespoke artist-drawn run-frame override (turn3d/<species>_<angle>_run0/1.png)
	if not sp.is_empty() and not angle_name.is_empty():
		var bespoke_fn: String = "%s_%s_run%d.png" % [sp, angle_name, p_idx]
		var bespoke_path: String = "%s%s" % [TURN3D_DIR, bespoke_fn]
		if ResourceLoader.exists(bespoke_path):
			var bespoke: Texture2D = load_turn3d_texture(bespoke_fn)
			if bespoke != null:
				return bespoke

	# 2. Fast lazily cached full-resolution pixel-art run pair (lossless symmetric canvas pad = zero paw/tail clipping!)
	var is_back_view: bool = (angle_name == "back")
	var cache_key: String = "%d|%s|%s" % [base_tex.get_instance_id(), "bk" if is_back_view else ("fr" if is_front_or_back else "sd"), sp]
	if not _run_frame_cache.has(cache_key):
		var src_img: Image = base_tex.get_image()
		if src_img == null or src_img.is_empty():
			_run_frame_cache[cache_key] = [base_tex, base_tex]
		else:
			if src_img.is_compressed():
				src_img = src_img.duplicate() as Image
				src_img.decompress()
			if src_img.get_format() != Image.FORMAT_RGBA8:
				src_img = src_img.duplicate() as Image
				src_img.convert(Image.FORMAT_RGBA8)
			var orig_used: Rect2i = src_img.get_used_rect()
			if orig_used.size.x < 12 or orig_used.size.y < 14:
				_run_frame_cache[cache_key] = [base_tex, base_tex]
			else:
				src_img = _pad_image_symmetric(src_img, FULLRES_PAD_X, FULLRES_PAD_Y)
				var used: Rect2i = src_img.get_used_rect()
				var head_cx: int = _compute_head_cx(src_img, used)
				var use_front_paws: bool = is_front_or_back or _has_isolated_bottom_tail(src_img, used, head_cx)
				var ol_col: Color = _find_bottom_outline_color(src_img, used.position.x, used.end.x, used.end.y)
				var sp_cols: Dictionary = get_species_colors(sp)
				var paw_v: Variant = sp_cols.get("fur_hi", Color("#e8d4d8"))
				var pad_c: Color = (paw_v as Color).lerp(Color("#f4c2c8"), 0.45) if (paw_v is Color) else Color("#e6b8c0")
				if use_front_paws:
					var paw_info: Dictionary = _detect_front_paw_pair(src_img, used, head_cx)
					var paw_top: int = int(paw_info["paw_top"])
					var paw_bot: int = int(paw_info["paw_bot"])
					var lp: Vector2i = paw_info["left"] as Vector2i
					var rp: Vector2i = paw_info["right"] as Vector2i
					var fl: ImageTexture = _build_front_back_run_frame(src_img, used, head_cx, paw_top, paw_bot, lp, rp, true, is_back_view, ol_col, pad_c)
					var fr: ImageTexture = _build_front_back_run_frame(src_img, used, head_cx, paw_top, paw_bot, rp, lp, false, is_back_view, ol_col, pad_c)
					_run_frame_cache[cache_key] = [fl, fr]
				else:
					var x0: int = used.position.x
					var x1: int = used.end.x
					var y0: int = used.position.y
					var y1: int = used.end.y
					var s_mul: int = 2 if used.size.y >= 46 else 1
					var paw_y: int = maxi(y0 + 10, y1 - (6 if s_mul == 2 else 5))
					var fx_min: int = x1
					var fx_max: int = x0 - 1
					for x: int in range(x0, x1):
						for y: int in range(maxi(0, y1 - 3), y1):
							if src_img.get_pixel(x, y).a > 0.5:
								if x < fx_min:
									fx_min = x
								if x > fx_max:
									fx_max = x
								break
					if fx_max - fx_min < 6:
						_run_frame_cache[cache_key] = [base_tex, base_tex]
					else:
						var paw_mid: int = (fx_min + fx_max) / 2
						var mid_target: float = float(fx_min + fx_max) * 0.52
						var best_gap_dist: float = 9999.0
						for x: int in range(fx_min + 2, fx_max - 2):
							if src_img.get_pixel(x, y1 - 1).a <= 0.5 and src_img.get_pixel(x, maxi(0, y1 - 2)).a <= 0.5:
								var gd: float = absf(float(x) - mid_target)
								if gd < best_gap_dist:
									best_gap_dist = gd
									paw_mid = x
						var f_ext: ImageTexture = _build_side_run_frame(
							src_img, used, paw_y, fx_min, fx_max, paw_mid, ol_col,
							-4 * s_mul, -1 * s_mul, 4 * s_mul, -1 * s_mul,
							0, -1 * s_mul, -1 * s_mul
						)
						var f_gat: ImageTexture = _build_side_run_frame(
							src_img, used, paw_y, fx_min, fx_max, paw_mid, ol_col,
							3 * s_mul, 0, -3 * s_mul, 0,
							0, 0, -1 * s_mul
						)
						_run_frame_cache[cache_key] = [f_ext, f_gat]

	var pair_v: Variant = _run_frame_cache.get(cache_key, null)
	if pair_v is Array:
		var pair: Array = pair_v as Array
		if p_idx < pair.size() and pair[p_idx] is Texture2D:
			return pair[p_idx] as Texture2D
	return base_tex


# ==============================================================================
# CRISP 3-FRAME NATIVE WING-FLAP GENERATOR FOR FLIGHT (ZERO DOUBLE WINGS!)
# ==============================================================================
static func _build_front_back_fly_frame(
	src: Image,
	used: Rect2i,
	head_cx: int,
	upstroke: bool
) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var y1: int = used.end.y
	var out: Image = src.duplicate() as Image
	var clear_c := Color(0.0, 0.0, 0.0, 0.0)

	var s_mul: int = 2 if used.size.y >= 46 else 1
	var dir_y: int = (-1 if upstroke else 1)
	var wing_y0: int = y0 + int(float(used.size.y) * 0.34)
	var wing_y1: int = y0 + int(float(used.size.y) * 0.74)
	var wing_inner: int = maxi(7, int(float(used.size.x) * 0.25))
	var wing_l_end: int = maxi(x0, head_cx - wing_inner)
	var wing_r_start: int = mini(x1, head_cx + wing_inner)

	for side_idx: int in range(2):
		var rx0: int = x0 if side_idx == 0 else wing_r_start
		var rx1: int = wing_l_end if side_idx == 0 else x1
		if rx1 <= rx0:
			continue
		var span: float = maxf(1.0, float(rx1 - rx0))
		for x: int in range(rx0, rx1):
			# Only animate true protruding wings overhanging transparent air (never slice ground-connected hips/tail!)
			if wing_y1 + 1 < h and (src.get_pixel(x, wing_y1).a > 0.5 or src.get_pixel(x, wing_y1 + 1).a > 0.5):
				continue
			var t_tip: float = (float(rx1 - 1 - x) / span) if side_idx == 0 else (float(x - rx0) / span)
			var dy: int = dir_y * int(roundf(lerpf(1.0, 2.6, clampf(t_tip, 0.0, 1.0)))) * s_mul
			for y: int in range(wing_y0, wing_y1):
				if src.get_pixel(x, y).a > 0.5:
					out.set_pixel(x, y, clear_c)
			for y: int in range(wing_y0, wing_y1):
				var px: Color = src.get_pixel(x, y)
				if px.a > 0.5:
					var ny: int = y + dy
					if ny >= 0 and ny < h:
						out.set_pixel(x, ny, px)
	return ImageTexture.create_from_image(out)


static func _build_side_fly_frame(
	src: Image,
	used: Rect2i,
	upstroke: bool
) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var out: Image = src.duplicate() as Image
	var clear_c := Color(0.0, 0.0, 0.0, 0.0)

	var s_mul: int = 2 if used.size.y >= 46 else 1
	var dir_y: int = (-1 if upstroke else 1)
	# Side-facing Popushki (facing right) carry their painted wings cleanly in the upper-back zone behind the head/ears
	var wx0: int = x0 + int(float(used.size.x) * 0.14)
	var wx1: int = x0 + int(float(used.size.x) * 0.48)
	var wy0: int = y0 + int(float(used.size.y) * 0.18)
	var wy1: int = y0 + int(float(used.size.y) * 0.54)
	var span: float = maxf(1.0, float(wx1 - wx0))

	# Clear only upper wing pixels that sit above transparent air gap or above back contour (keep tail & ear intact!)
	for x: int in range(wx0, wx1):
		var t_tip: float = clampf(float(wx1 - 1 - x) / span, 0.0, 1.0)
		var dy: int = dir_y * int(roundf(lerpf(1.0, 2.4, t_tip))) * s_mul
		# Find top & bottom of wing band in this column without touching lower tail
		var col_top: int = -1
		var col_bot: int = -1
		for y: int in range(wy0, wy1):
			if src.get_pixel(x, y).a > 0.5:
				if col_top < 0:
					col_top = y
				col_bot = y
		if col_top < 0:
			continue
		for y: int in range(col_top, col_bot + 1):
			out.set_pixel(x, y, clear_c)
		# Keep seamless back-shoulder anchor fill on upstroke so no 1px gap opens between wing root and back
		if upstroke and col_bot + 1 < h and src.get_pixel(x, col_bot + 1).a > 0.5:
			var root_c: Color = src.get_pixel(x, col_bot + 1)
			for by: int in range(maxi(0, col_bot + dy), col_bot + 1):
				out.set_pixel(x, by, root_c)
		for y: int in range(col_top, col_bot + 1):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var ny: int = y + dy
				if ny >= 0 and ny < h:
					out.set_pixel(x, ny, px)
	return ImageTexture.create_from_image(out)


static func has_bespoke_fly_frames(species_id: String, angle_name: String) -> bool:
	var sp: String = species_id.strip_edges()
	var ang: String = angle_name.strip_edges()
	if sp.is_empty() or ang.is_empty():
		return false
	var key: String = "%s|%s" % [sp, ang]
	if _bespoke_fly_cache.has(key):
		return bool(_bespoke_fly_cache[key])
	var fn0: String = "%s_%s_fly0.png" % [sp, ang]
	var fn1: String = "%s_%s_fly1.png" % [sp, ang]
	var ok: bool = ResourceLoader.exists(TURN3D_DIR + fn0) and ResourceLoader.exists(TURN3D_DIR + fn1)
	_bespoke_fly_cache[key] = ok
	return ok


static func get_fly_frame_texture(
	base_tex: Texture2D,
	species_id: String,
	angle_name: String,
	is_front_or_back: bool,
	flap_idx: int
) -> Texture2D:
	if base_tex == null:
		return null
	var f_idx: int = 0 if flap_idx == 0 else 1
	var sp: String = species_id.strip_edges()

	if not sp.is_empty() and not angle_name.is_empty():
		var bespoke_fn: String = "%s_%s_fly%d.png" % [sp, angle_name, f_idx]
		var bespoke_path: String = "%s%s" % [TURN3D_DIR, bespoke_fn]
		if ResourceLoader.exists(bespoke_path):
			var bespoke: Texture2D = load_turn3d_texture(bespoke_fn)
			if bespoke != null:
				return bespoke

	var cache_key: String = "%d|%s|%s" % [base_tex.get_instance_id(), "fb" if is_front_or_back else "sd", sp]
	if not _fly_frame_cache.has(cache_key):
		var src_img: Image = base_tex.get_image()
		if src_img == null or src_img.is_empty():
			_fly_frame_cache[cache_key] = [base_tex, base_tex]
		else:
			if src_img.is_compressed():
				src_img = src_img.duplicate() as Image
				src_img.decompress()
			if src_img.get_format() != Image.FORMAT_RGBA8:
				src_img = src_img.duplicate() as Image
				src_img.convert(Image.FORMAT_RGBA8)
			var orig_used: Rect2i = src_img.get_used_rect()
			if orig_used.size.x < 12 or orig_used.size.y < 14:
				_fly_frame_cache[cache_key] = [base_tex, base_tex]
			else:
				src_img = _pad_image_symmetric(src_img, FULLRES_PAD_X, FULLRES_PAD_Y)
				var used: Rect2i = src_img.get_used_rect()
				var head_cx: int = _compute_head_cx(src_img, used)
				var use_fb: bool = is_front_or_back or _has_isolated_bottom_tail(src_img, used, head_cx)
				if use_fb:
					var f_up: ImageTexture = _build_front_back_fly_frame(src_img, used, head_cx, true)
					var f_dn: ImageTexture = _build_front_back_fly_frame(src_img, used, head_cx, false)
					_fly_frame_cache[cache_key] = [f_up, f_dn]
				else:
					var f_up: ImageTexture = _build_side_fly_frame(src_img, used, true)
					var f_dn: ImageTexture = _build_side_fly_frame(src_img, used, false)
					_fly_frame_cache[cache_key] = [f_up, f_dn]

	var pair_v: Variant = _fly_frame_cache.get(cache_key, null)
	if pair_v is Array:
		var pair: Array = pair_v as Array
		if f_idx < pair.size() and pair[f_idx] is Texture2D:
			return pair[f_idx] as Texture2D
	return base_tex


# ==============================================================================
# GENTLE DISTORTION-FREE IDLE LIFE (COZY WING PERK & TAIL WAG — ZERO TILT/STRETCH!)
# ==============================================================================
static func _build_front_back_idle_perk_frame(
	src: Image,
	used: Rect2i,
	head_cx: int
) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var y1: int = used.end.y
	var out: Image = src.duplicate() as Image
	var clear_c := Color(0.0, 0.0, 0.0, 0.0)

	var s_mul: int = 2 if used.size.y >= 46 else 1
	var wing_y0: int = y0 + int(float(used.size.y) * 0.34)
	var wing_y1: int = y0 + int(float(used.size.y) * 0.74)
	var wing_inner: int = maxi(7, int(float(used.size.x) * 0.25))
	var wing_l_end: int = maxi(x0, head_cx - wing_inner)
	var wing_r_start: int = mini(x1, head_cx + wing_inner)

	# 1. Soft cozy 1-2px upward perk ONLY on free overhanging wings (zero body/face distortion!)
	var moved_wing: bool = false
	for side_idx: int in range(2):
		var rx0: int = x0 if side_idx == 0 else wing_r_start
		var rx1: int = wing_l_end if side_idx == 0 else x1
		if rx1 <= rx0:
			continue
		var span: float = maxf(1.0, float(rx1 - rx0))
		for x: int in range(rx0, rx1):
			if wing_y1 + 1 < h and (src.get_pixel(x, wing_y1).a > 0.5 or src.get_pixel(x, wing_y1 + 1).a > 0.5):
				continue
			var t_tip: float = (float(rx1 - 1 - x) / span) if side_idx == 0 else (float(x - rx0) / span)
			var dy: int = -int(roundf(lerpf(1.0, 1.8, clampf(t_tip, 0.0, 1.0)))) * s_mul
			for y: int in range(wing_y0, wing_y1):
				if src.get_pixel(x, y).a > 0.5:
					out.set_pixel(x, y, clear_c)
					moved_wing = true
			for y: int in range(wing_y0, wing_y1):
				var px: Color = src.get_pixel(x, y)
				if px.a > 0.5:
					var ny: int = y + dy
					if ny >= 0 and ny < h:
						out.set_pixel(x, ny, px)

	# 2. Gentle happy tail-tip perk ONLY on a true disconnected side curled tail (never nips round hips like Gnezdyuh!)
	var paw_info: Dictionary = _detect_front_paw_pair(src, used, head_cx)
	var lp: Vector2i = paw_info["left"] as Vector2i
	var rp: Vector2i = paw_info["right"] as Vector2i
	var paw_top: int = int(paw_info["paw_top"])
	var tail_r_start: int = maxi(lp.y, rp.y) + 3
	if _has_isolated_bottom_tail(src, used, head_cx) and tail_r_start < x1 - 2:
		var ty0: int = maxi(y0 + int(float(used.size.y) * 0.72), paw_top - 2 * s_mul)
		for x: int in range(tail_r_start, x1):
			for y: int in range(ty0, y1):
				if src.get_pixel(x, y).a > 0.5:
					out.set_pixel(x, y, clear_c)
		for x: int in range(tail_r_start, x1):
			for y: int in range(ty0, y1):
				var px: Color = src.get_pixel(x, y)
				if px.a > 0.5:
					var nx: int = clampi(x + 1, 0, w - 1)
					var ny: int = clampi(y - 1, 0, h - 1)
					out.set_pixel(nx, ny, px)

	return ImageTexture.create_from_image(out)


static func _build_side_idle_perk_frame(src: Image, used: Rect2i) -> ImageTexture:
	var w: int = src.get_width()
	var h: int = src.get_height()
	var x0: int = used.position.x
	var x1: int = used.end.x
	var y0: int = used.position.y
	var y1: int = used.end.y
	var out: Image = src.duplicate() as Image
	var clear_c := Color(0.0, 0.0, 0.0, 0.0)
	var s_mul: int = 2 if used.size.y >= 46 else 1

	# Gently perk ONLY protruding back-wing columns (transparent air above/behind, never slicing a solid squirrel tail!)
	var wx0: int = x0 + int(float(used.size.x) * 0.14)
	var wx1: int = x0 + int(float(used.size.x) * 0.46)
	var wy0: int = y0 + int(float(used.size.y) * 0.18)
	var wy1: int = y0 + int(float(used.size.y) * 0.52)
	# Skip species whose giant upright tail fills the upper-left corner (like Gnezdyuh)
	var upper_left_is_giant_tail: bool = src.get_pixel(x0 + 3, y0 + int(float(used.size.y) * 0.30)).a > 0.5
	if upper_left_is_giant_tail:
		return ImageTexture.create_from_image(out)
	var span: float = maxf(1.0, float(wx1 - wx0))
	for x: int in range(wx0, wx1):
		var t_tip: float = clampf(float(wx1 - 1 - x) / span, 0.0, 1.0)
		var dy: int = -int(roundf(lerpf(1.0, 1.6, t_tip))) * s_mul
		var col_top: int = -1
		var col_bot: int = -1
		for y: int in range(wy0, wy1):
			if src.get_pixel(x, y).a > 0.5:
				if col_top < 0:
					col_top = y
				col_bot = y
		if col_top < 0:
			continue
		for y: int in range(col_top, col_bot + 1):
			out.set_pixel(x, y, clear_c)
		if col_bot + 1 < h and src.get_pixel(x, col_bot + 1).a > 0.5:
			var root_c: Color = src.get_pixel(x, col_bot + 1)
			for by: int in range(maxi(0, col_bot + dy), col_bot + 1):
				out.set_pixel(x, by, root_c)
		for y: int in range(col_top, col_bot + 1):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var ny: int = y + dy
				if ny >= 0 and ny < h:
					out.set_pixel(x, ny, px)

	# Tiny 1px tail-tip lift strictly left of body rump (only for slim curled tails!)
	var tail_end: int = x0 + int(float(used.size.x) * 0.22)
	for x: int in range(x0, tail_end):
		for y: int in range(y0 + int(float(used.size.y) * 0.44), y1):
			if src.get_pixel(x, y).a > 0.5:
				out.set_pixel(x, y, clear_c)
		for y: int in range(y0 + int(float(used.size.y) * 0.44), y1):
			var px: Color = src.get_pixel(x, y)
			if px.a > 0.5:
				var ny: int = clampi(y - 1, 0, h - 1)
				out.set_pixel(x, ny, px)

	return ImageTexture.create_from_image(out)


static func get_idle_frame_texture(
	base_tex: Texture2D,
	species_id: String,
	is_front_or_back: bool
) -> Texture2D:
	if base_tex == null:
		return null
	var sp: String = species_id.strip_edges()
	var cache_key: String = "%d|%s|%s" % [base_tex.get_instance_id(), "fb" if is_front_or_back else "sd", sp]
	if not _idle_frame_cache.has(cache_key):
		var src_img: Image = base_tex.get_image()
		if src_img == null or src_img.is_empty():
			_idle_frame_cache[cache_key] = base_tex
		else:
			if src_img.is_compressed():
				src_img = src_img.duplicate() as Image
				src_img.decompress()
			if src_img.get_format() != Image.FORMAT_RGBA8:
				src_img = src_img.duplicate() as Image
				src_img.convert(Image.FORMAT_RGBA8)
			var orig_used: Rect2i = src_img.get_used_rect()
			if orig_used.size.x < 12 or orig_used.size.y < 14:
				_idle_frame_cache[cache_key] = base_tex
			else:
				src_img = _pad_image_symmetric(src_img, FULLRES_PAD_X, FULLRES_PAD_Y)
				var used: Rect2i = src_img.get_used_rect()
				var head_cx: int = _compute_head_cx(src_img, used)
				var use_fb: bool = is_front_or_back or _has_isolated_bottom_tail(src_img, used, head_cx)
				if use_fb:
					_idle_frame_cache[cache_key] = _build_front_back_idle_perk_frame(src_img, used, head_cx)
				else:
					_idle_frame_cache[cache_key] = _build_side_idle_perk_frame(src_img, used)
	var cached: Variant = _idle_frame_cache.get(cache_key, base_tex)
	return cached as Texture2D if cached is Texture2D else base_tex


static func load_turn3d_texture(filename: String) -> Texture2D:
	if filename.is_empty():
		return null
	var full_path: String = filename if filename.begins_with("res://") else ("%s%s" % [TURN3D_DIR, filename])
	if _tex_cache.has(full_path):
		var cached: Variant = _tex_cache[full_path]
		return cached as Texture2D if cached is Texture2D else null
	var tex: Texture2D = null
	if ResourceLoader.exists(full_path):
		var loaded: Variant = load(full_path)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(full_path)
		if FileAccess.file_exists(abs_path):
			var img: Image = Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	_tex_cache[full_path] = tex
	return tex


static func _resolve_multi_angle_tex(species_id: String, suffix: String) -> Dictionary:
	var sp: String = species_id.strip_edges()
	if not sp.is_empty():
		var direct: Texture2D = load_turn3d_texture("%s_%s.png" % [sp, suffix])
		if direct != null:
			return {"tex": direct, "is_generic": false}
		if SPECIES_ASSET_ALIASES.has(sp):
			var alias_v: Variant = SPECIES_ASSET_ALIASES[sp]
			var alias_id: String = str(alias_v)
			var aliased: Texture2D = load_turn3d_texture("%s_%s.png" % [alias_id, suffix])
			if aliased != null:
				return {"tex": aliased, "is_generic": false}
	var generic_tex: Texture2D = load_turn3d_texture("generic_%s.png" % suffix)
	return {"tex": generic_tex, "is_generic": generic_tex != null}


static func get_front34_texture(species_id: String) -> Dictionary:
	return _resolve_multi_angle_tex(species_id, "front34")


static func get_side_texture(species_id: String) -> Dictionary:
	return _resolve_multi_angle_tex(species_id, "side")


static func get_back34_texture(species_id: String) -> Dictionary:
	return _resolve_multi_angle_tex(species_id, "back34")


static func get_back_texture(species_id: String) -> Dictionary:
	return _resolve_multi_angle_tex(species_id, "back")


static func has_bespoke_turnaround(species_id: String) -> bool:
	var side_info: Dictionary = get_side_texture(species_id)
	var st_v: Variant = side_info.get("tex", null)
	return (st_v is Texture2D) and not bool(side_info.get("is_generic", false))


static func get_wing_textures() -> Array[Texture2D]:
	if not _wing_cache_ready:
		_wing_cache_ready = true
		_wing_cache.clear()
		for idx: int in range(3):
			var wt: Texture2D = load_turn3d_texture("wing_flap_%d.png" % idx)
			if wt != null:
				_wing_cache.append(wt)
	return _wing_cache


static func get_species_colors(species_id: String) -> Dictionary:
	return TurnRig.resolve_species_colors(species_id)


# ==============================================================================
# TYPED OPTIONS EXTRACTORS (STRICT GODOT 4.7.2 TYPING)
# ==============================================================================
static func _opt_bool(opts: Dictionary, key: String, default_val: bool) -> bool:
	if not opts.has(key):
		return default_val
	var v: Variant = opts[key]
	if v is bool:
		return v as bool
	return default_val


static func _opt_float(opts: Dictionary, key: String, default_val: float) -> float:
	if not opts.has(key):
		return default_val
	var v: Variant = opts[key]
	if v is float:
		return v as float
	if v is int:
		return float(v as int)
	return default_val


static func _opt_int(opts: Dictionary, key: String, default_val: int) -> int:
	if not opts.has(key):
		return default_val
	var v: Variant = opts[key]
	if v is int:
		return v as int
	if v is float:
		return int(v as float)
	return default_val


static func _opt_color(opts: Dictionary, key: String, default_val: Color) -> Color:
	if not opts.has(key):
		return default_val
	var v: Variant = opts[key]
	if v is Color:
		return v as Color
	if v is String:
		return Color(v as String)
	return default_val


static func _opt_tex(opts: Dictionary, key: String) -> Texture2D:
	if not opts.has(key):
		return null
	var v: Variant = opts[key]
	return v as Texture2D if v is Texture2D else null


static func _opt_rect(opts: Dictionary, key: String) -> Rect2:
	if not opts.has(key):
		return Rect2()
	var v: Variant = opts[key]
	return v as Rect2 if v is Rect2 else Rect2()


static func _default_wings_for_mode(mode: String) -> bool:
	return (
		mode == "fly"
		or mode == "sing"
		or mode == "hop"
		or mode == "run"
		or mode == "skate"
		or mode == "dangle"
		or mode == "tumble"
	)


static func _default_paws_for_mode(mode: String) -> bool:
	return (
		mode == "walk"
		or mode == "run"
		or mode == "skate"
		or mode == "dangle"
		or mode == "hop"
	)


# ==============================================================================
# GROUNDED DYNAMIC SHADOW
# ==============================================================================
static func _draw_grounded_shadow(
	ci: CanvasItem,
	pos: Vector2,
	half_w: float,
	half_h: float,
	altitude_px: float,
	shadow_col: Color,
	pixel_stepped: bool = false
) -> void:
	var h_above: float = maxf(0.0, altitude_px)
	var scale_f: float = clampf(1.0 - h_above * (0.042 if pixel_stepped else 0.0085), 0.48, 1.0)
	var rx: float = maxf(4.0, half_w * scale_f)
	var ry: float = maxf(1.8, half_h * scale_f)
	var a_mul: float = clampf(scale_f, 0.42, 1.0)

	var outer_col := Color(shadow_col.r, shadow_col.g, shadow_col.b, shadow_col.a * 0.56 * a_mul)
	var inner_col := Color(shadow_col.r, shadow_col.g, shadow_col.b, shadow_col.a * a_mul)

	if pixel_stepped:
		# Crisp 1:1 world-pixel scanline oval shadow (matches campfire, signpost, & houses on the pixel grid!)
		var cx: float = roundf(pos.x)
		var cy: float = roundf(pos.y)
		var ry_i: int = maxi(2, int(roundf(ry)))
		for dy: int in range(-ry_i, ry_i + 1):
			var ny: float = float(dy) / float(ry_i + 0.35)
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ny * ny)))
			if hw >= 1.0:
				ci.draw_rect(Rect2(cx - hw, cy + float(dy), hw * 2.0, 1.0), outer_col)
				var ihw: float = floorf(hw * 0.72)
				if ihw >= 1.0 and absi(dy) < ry_i:
					ci.draw_rect(Rect2(cx - ihw, cy + float(dy), ihw * 2.0, 1.0), inner_col)
		return

	ci.draw_set_transform(Vector2(roundf(pos.x), roundf(pos.y)), 0.0, Vector2(1.0, ry / rx))
	ci.draw_circle(Vector2.ZERO, rx, outer_col)
	ci.draw_circle(Vector2.ZERO, rx * 0.68, inner_col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ==============================================================================
# CRISP SINGLE-QUAD PIXEL-ART RENDERER (ZERO SPHERICAL SLICING OR WARP!)
# ==============================================================================
static func _draw_spherical_slices(
	ci: CanvasItem,
	tex: Texture2D,
	src_base: Rect2,
	pivot: Vector2,
	draw_w: float,
	draw_h: float,
	_rot_rad: float,
	_turn_phi: float,
	flip_x: bool,
	flip_y: bool,
	_slices: int,
	modulate: Color,
	_wing_flap_px: float = 0.0,
	_wing_flap_layout: int = 0
) -> void:
	if tex == null or draw_w <= 0.5 or draw_h <= 0.5 or src_base.size.x <= 0.0 or src_base.size.y <= 0.0:
		return

	var flip_x_sign: float = -1.0 if flip_x else 1.0
	var flip_y_sign: float = -1.0 if flip_y else 1.0
	ci.draw_set_transform(
		Vector2(roundf(pivot.x), roundf(pivot.y)),
		0.0,
		Vector2(flip_x_sign, flip_y_sign)
	)
	var dst := Rect2(-draw_w * 0.5, -draw_h * 0.5, draw_w, draw_h)
	ci.draw_texture_rect_region(tex, dst, src_base, modulate)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ==============================================================================
# PROCEDURAL FALLBACKS (WHEN TURN3D SIDE/BACK/WING TEXTURES ARE NOT YET ON DISK)
# ==============================================================================
static func _draw_procedural_back_dome(
	ci: CanvasItem,
	pivot: Vector2,
	draw_w: float,
	draw_h: float,
	rot_rad: float,
	back_phi: float,
	flip_y: bool,
	sp_cols: Dictionary,
	modulate: Color,
	idle_clock: float
) -> void:
	var fur_v: Variant = sp_cols.get("fur", Color("#c8c2d0"))
	var hi_v: Variant = sp_cols.get("fur_hi", Color("#ebe7f2"))
	var sh_v: Variant = sp_cols.get("fur_sh", Color("#948da0"))
	var ol_v: Variant = sp_cols.get("outline", Color("#383242"))
	var fur_c: Color = (fur_v as Color if fur_v is Color else Color("#c8c2d0")) * modulate
	var hi_c: Color = (hi_v as Color if hi_v is Color else Color("#ebe7f2")) * modulate
	var sh_c: Color = (sh_v as Color if sh_v is Color else Color("#948da0")) * modulate
	var ol_c: Color = (ol_v as Color if ol_v is Color else Color("#383242")) * modulate

	var rx: float = draw_w * 0.43
	var ry: float = draw_h * 0.41
	var shift_x: float = sin(back_phi) * rx * 0.28
	var wag: float = sin(idle_clock * 7.5) * rx * 0.10

	ci.draw_set_transform(
		Vector2(roundf(pivot.x), roundf(pivot.y)),
		rot_rad,
		Vector2(1.0, -1.0 if flip_y else 1.0)
	)

	# Back of twin cat/fox-like fluffy ears peeking above dome
	for side: float in [-1.0, 1.0]:
		var ex: float = side * rx * 0.56 - shift_x * 0.35
		var ey: float = -ry * 0.72
		var ear_ol := PackedVector2Array([
			Vector2(ex - rx * 0.24, ey + ry * 0.26),
			Vector2(ex + side * rx * 0.06, ey - ry * 0.34),
			Vector2(ex + rx * 0.24, ey + ry * 0.24),
		])
		var ear_in := PackedVector2Array([
			Vector2(ex - rx * 0.16, ey + ry * 0.22),
			Vector2(ex + side * rx * 0.05, ey - ry * 0.22),
			Vector2(ex + rx * 0.16, ey + ry * 0.20),
		])
		ci.draw_colored_polygon(ear_ol, ol_c)
		ci.draw_colored_polygon(ear_in, fur_c)

	# Plump spherical back fur dome (outline -> shadow -> mid fur -> soft upper highlight)
	ci.draw_circle(Vector2(0.0, ry * 0.06), maxf(rx, ry) * 0.94, ol_c)
	ci.draw_circle(Vector2(0.0, ry * 0.06), maxf(rx, ry) * 0.86, sh_c)
	ci.draw_circle(Vector2(-shift_x * 0.25, -ry * 0.02), maxf(rx, ry) * 0.78, fur_c)
	ci.draw_circle(Vector2(-rx * 0.18 - shift_x * 0.30, -ry * 0.22), maxf(rx, ry) * 0.44, hi_c)

	# Cute fluffy wagging back tail puff
	var tail_c := Vector2(shift_x * 0.55 + wag, ry * 0.48)
	ci.draw_circle(tail_c, rx * 0.30, ol_c)
	ci.draw_circle(tail_c, rx * 0.23, fur_c)
	ci.draw_circle(tail_c + Vector2(-rx * 0.06, -ry * 0.06), rx * 0.12, hi_c)

	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _draw_procedural_side_tail_accent(
	ci: CanvasItem,
	pivot: Vector2,
	draw_w: float,
	draw_h: float,
	rot_rad: float,
	facing_right: bool,
	flip_y: bool,
	sp_cols: Dictionary,
	modulate: Color,
	idle_clock: float
) -> void:
	var fur_v: Variant = sp_cols.get("fur", Color("#c8c2d0"))
	var hi_v: Variant = sp_cols.get("fur_hi", Color("#ebe7f2"))
	var ol_v: Variant = sp_cols.get("outline", Color("#383242"))
	var fur_c: Color = (fur_v as Color if fur_v is Color else Color("#c8c2d0")) * modulate
	var hi_c: Color = (hi_v as Color if hi_v is Color else Color("#ebe7f2")) * modulate
	var ol_c: Color = (ol_v as Color if ol_v is Color else Color("#383242")) * modulate

	var back_dir: float = -1.0 if facing_right else 1.0
	var bob: float = sin(idle_clock * 6.5) * draw_h * 0.04
	var tail_pos := Vector2(back_dir * draw_w * 0.44, draw_h * 0.16 + bob)
	var r: float = maxf(3.0, draw_w * 0.15)

	ci.draw_set_transform(
		Vector2(roundf(pivot.x), roundf(pivot.y)),
		rot_rad,
		Vector2(1.0, -1.0 if flip_y else 1.0)
	)
	ci.draw_circle(tail_pos, r * 1.18, ol_c)
	ci.draw_circle(tail_pos, r * 0.90, fur_c)
	ci.draw_circle(tail_pos + Vector2(0.0, -r * 0.25), r * 0.45, hi_c)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ==============================================================================
# 3D DEPTH-SORTED ARTICULATED WINGS
# ==============================================================================
static func _draw_single_wing(
	ci: CanvasItem,
	pivot: Vector2,
	body_rot: float,
	anchor_local: Vector2,
	outward_scale_x: float,
	flap_sin: float,
	flap_amp: float,
	wing_size: Vector2,
	wing_textures: Array[Texture2D],
	wing_col: Color,
	outline_col: Color,
	flip_y: bool
) -> void:
	var flip_y_sign: float = -1.0 if flip_y else 1.0
	var ca: float = cos(body_rot)
	var sa: float = sin(body_rot)
	var ly: float = anchor_local.y * flip_y_sign
	var world_anchor: Vector2 = pivot + Vector2(
		anchor_local.x * ca - ly * sa,
		anchor_local.x * sa + ly * ca
	)

	var dir_sign: float = 1.0 if outward_scale_x >= 0.0 else -1.0
	var sx_mag: float = clampf(absf(outward_scale_x), 0.45, 1.08)
	var has_tex: bool = not wing_textures.is_empty()
	# Wing PNG frames already draw upstroke/mid/downstroke angles, so apply a lively
	# complementary pivot rotation without flipping wings vertically over the ears.
	var rot_scale: float = 0.42 if has_tex else 1.0
	var lift_scale: float = 0.11 if has_tex else 0.17
	var flap_rot: float = -dir_sign * flap_sin * flap_amp * rot_scale * flip_y_sign
	var flap_lift: float = -flap_sin * wing_size.y * lift_scale * flip_y_sign

	ci.draw_set_transform(
		Vector2(roundf(world_anchor.x), roundf(world_anchor.y + flap_lift)),
		body_rot + flap_rot,
		Vector2(dir_sign * sx_mag, flip_y_sign)
	)

	if has_tex:
		var frame_idx: int = 0
		if wing_textures.size() >= 3:
			if flap_sin > 0.30:
				frame_idx = 0
			elif flap_sin < -0.30:
				frame_idx = 2
			else:
				frame_idx = 1
		else:
			frame_idx = 0 if flap_sin >= 0.0 else (wing_textures.size() - 1)
		var wt: Texture2D = wing_textures[frame_idx]
		# Anchor wing root pivot (4, 11 of 24x22) squarely onto the shoulder contour
		var dst := Rect2(-wing_size.x * 0.22, -wing_size.y * 0.50, wing_size.x, wing_size.y)
		# Gently brighten neutral-grey wing sprites so white & pastel species stay luminous
		var lum: float = wing_col.r * 0.299 + wing_col.g * 0.587 + wing_col.b * 0.114
		var boost: float = lerpf(1.02, 1.20, clampf((lum - 0.35) / 0.55, 0.0, 1.0))
		var tex_col := Color(
			clampf(wing_col.r * boost, 0.0, 1.24),
			clampf(wing_col.g * boost, 0.0, 1.24),
			clampf(wing_col.b * boost, 0.0, 1.24),
			wing_col.a
		)
		ci.draw_texture_rect(wt, dst, false, tex_col)
	else:
		# Crisp procedural feathered pixel-art wing fallback (3 layered plumes + warm outline)
		var w: float = wing_size.x
		var h: float = wing_size.y
		var tip_y: float = -h * (0.28 + flap_sin * 0.24)
		var ol_pts := PackedVector2Array([
			Vector2(-w * 0.06, -h * 0.18),
			Vector2(w * 0.58, tip_y - h * 0.24),
			Vector2(w * 0.96, tip_y + h * 0.04),
			Vector2(w * 0.80, tip_y + h * 0.34),
			Vector2(w * 0.52, h * 0.28),
			Vector2(-w * 0.06, h * 0.22),
		])
		var fill_pts := PackedVector2Array([
			Vector2(0.0, -h * 0.12),
			Vector2(w * 0.54, tip_y - h * 0.16),
			Vector2(w * 0.86, tip_y + h * 0.05),
			Vector2(w * 0.72, tip_y + h * 0.26),
			Vector2(w * 0.46, h * 0.20),
			Vector2(0.0, h * 0.15),
		])
		var hi_pts := PackedVector2Array([
			Vector2(w * 0.08, -h * 0.08),
			Vector2(w * 0.50, tip_y - h * 0.10),
			Vector2(w * 0.74, tip_y + h * 0.04),
			Vector2(w * 0.40, tip_y + h * 0.12),
		])
		ci.draw_colored_polygon(ol_pts, outline_col)
		ci.draw_colored_polygon(fill_pts, wing_col)
		var hi_col := Color(
			minf(1.0, wing_col.r * 1.14),
			minf(1.0, wing_col.g * 1.14),
			minf(1.0, wing_col.b * 1.14),
			wing_col.a
		)
		ci.draw_colored_polygon(hi_pts, hi_col)

	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _compute_wing_descriptors(
	y_ang: float,
	draw_w: float,
	draw_h: float,
	rig: TurnRig,
	mode: String
) -> Array[Dictionary]:
	var c: float = cos(y_ang)
	var s: float = sin(y_ang)
	var is_fly: bool = (mode == "fly")
	# Match actual fluffy shoulder contour inside 58x54 & 66x56 sprites (zero floating gap!)
	var rx: float = draw_w * (0.23 if is_fly else 0.245)
	var anchor_y: float = draw_h * (0.055 if is_fly else 0.145)
	var sz0: float = -0.34 if is_fly else -0.14
	var trail_fac: float = 0.62 if is_fly else 0.50
	var span_boost: float = (1.0 + 0.36 * absf(s)) if is_fly else 1.0

	var flap_amp: float = 0.24
	if is_fly:
		flap_amp = 0.62
	elif mode == "tumble" or mode == "hop":
		flap_amp = 0.44
	elif mode == "dangle":
		flap_amp = 0.38
	elif mode == "run" or mode == "skate":
		flap_amp = 0.30
	elif mode == "sing":
		flap_amp = 0.26
	elif mode == "walk":
		flap_amp = 0.16
	else:
		flap_amp = 0.10

	var out: Array[Dictionary] = []
	for side_idx: int in range(2):
		var sx0: float = -1.0 if side_idx == 0 else 1.0
		# 3D spherical rotation: x' = x*cos(y) + z*sin(y), z' = -x*sin(y) + z*cos(y)
		var ax: float = (sx0 * c + sz0 * s) * rx
		var depth_z: float = -sx0 * s + sz0 * c
		var ay: float = anchor_y
		if is_fly:
			# Smoothly stagger the far wing slightly higher/trailing in side views so both
			# wings remain clearly readable behind & in front of the body (continuous at 0 & PI).
			var far_depth: float = clampf(-depth_z, 0.0, 1.0)
			ay -= draw_h * 0.13 * far_depth * absf(s)
			ax -= s * draw_w * 0.06 * far_depth
		# Outward + trailing wing direction vector (sx0, -trail_fac)
		var tip_x: float = (sx0 * c - trail_fac * s) * span_boost
		if absf(tip_x) < 0.10:
			tip_x = sx0 * 0.46
		var phase_off: float = 0.0 if side_idx == 0 else (0.32 if is_fly else 0.14)
		var flap_val: float = sin(rig.wing_phase + phase_off)
		out.append({
			"anchor": Vector2(ax, ay),
			"depth": depth_z,
			"outward_x": tip_x,
			"flap_sin": flap_val,
			"flap_amp": flap_amp,
		})
	return out


# ==============================================================================
# ANIMATED STEPPING / SKATING / KICKING PIXEL PAWS
# ==============================================================================
static func _compute_paw_descriptors(
	y_ang: float,
	draw_w: float,
	draw_h: float,
	rig: TurnRig,
	mode: String
) -> Array[Dictionary]:
	var c: float = cos(y_ang)
	var s: float = sin(y_ang)
	# Snug against Popushok lower foot hem (y ~= 48-50 of 54px sprite) so paws never float detached
	var base_y: float = draw_h * 0.425
	var stride_axis_x: float = clampf(s * 1.15, -1.0, 1.0)
	if absf(stride_axis_x) < 0.28:
		stride_axis_x = rig.facing_sign * 0.35

	var paws: Array[Dictionary] = []
	for side_idx: int in range(2):
		var sx0: float = -1.0 if side_idx == 0 else 1.0
		var phase: float = rig.gait_phase + (0.0 if side_idx == 0 else PI)
		var swing: float = sin(phase)
		var lift: float = maxf(0.0, cos(phase))

		var stride_x: float = 0.0
		var offset_y: float = 0.0
		match mode:
			"walk":
				stride_x = swing * draw_w * 0.11 * stride_axis_x
				offset_y = -lift * draw_h * 0.050
			"run":
				stride_x = swing * draw_w * 0.16 * stride_axis_x
				offset_y = -lift * draw_h * 0.075
			"skate":
				stride_x = swing * draw_w * 0.14 * stride_axis_x
				offset_y = -lift * draw_h * 0.036 + draw_h * 0.015
			"dangle":
				stride_x = sx0 * draw_w * 0.03 + swing * draw_w * 0.085
				offset_y = draw_h * 0.032 + sin(phase) * draw_h * 0.055
			"hop":
				var tuck: float = clampf(rig.hop_px / 10.0, 0.0, 1.0)
				stride_x = swing * draw_w * 0.07 * stride_axis_x
				offset_y = -tuck * draw_h * 0.052
			_:
				stride_x = swing * draw_w * 0.035
				offset_y = -lift * draw_h * 0.018

		var px: float = sx0 * c * draw_w * 0.16 + stride_x
		var py: float = base_y + offset_y
		var depth_z: float = -sx0 * s
		paws.append({"pos": Vector2(px, py), "depth": depth_z})
	return paws


static func _draw_pixel_paws_pass(
	ci: CanvasItem,
	pivot: Vector2,
	body_rot: float,
	draw_w: float,
	draw_h: float,
	rig: TurnRig,
	mode: String,
	flip_y: bool,
	modulate: Color,
	paws: Array[Dictionary],
	draw_far_pass: bool
) -> void:
	var flip_y_sign: float = -1.0 if flip_y else 1.0
	# Dainty, proportional rounded pixel paw pads (capped so large closeups never get blocky boots)
	var paw_rx: float = clampf(draw_w * 0.058, 2.2, 5.6)
	var paw_ry: float = clampf(draw_h * 0.040, 1.7, 3.8)
	var paw_fill_base: Color = rig.paw_tint * modulate
	var paw_ol_base: Color = rig.paw_tint.darkened(0.48) * modulate
	var paw_hi_base: Color = rig.paw_tint.lightened(0.28) * modulate

	var drew_any: bool = false
	for pd: Dictionary in paws:
		var depth: float = float(pd["depth"])
		var is_far: bool = depth < -0.10
		if is_far != draw_far_pass:
			continue
		if not drew_any:
			drew_any = true
			ci.draw_set_transform(
				Vector2(roundf(pivot.x), roundf(pivot.y)),
				body_rot,
				Vector2(1.0, flip_y_sign)
			)
		var pos_v: Variant = pd["pos"]
		var pp: Vector2 = pos_v as Vector2
		var dim: float = 0.84 if is_far else 1.0
		var ol_c := Color(paw_ol_base.r * dim, paw_ol_base.g * dim, paw_ol_base.b * dim, paw_ol_base.a)
		var fl_c := Color(paw_fill_base.r * dim, paw_fill_base.g * dim, paw_fill_base.b * dim, paw_fill_base.a)
		var hi_c := Color(paw_hi_base.r * dim, paw_hi_base.g * dim, paw_hi_base.b * dim, paw_hi_base.a)

		var x_l: float = floorf(pp.x - paw_rx)
		var y_t: float = floorf(pp.y - paw_ry)
		var w_px: float = maxf(4.0, roundf(paw_rx * 2.0))
		var h_px: float = maxf(3.0, roundf(paw_ry * 2.0))
		if mode == "skate":
			# In skate mode, draw sleek gleaming silver ice-skate blades snugly beneath painted paws
			if not flip_y:
				var blade_w: float = maxf(6.0, roundf(draw_w * 0.14))
				var bx: float = floorf(pp.x - blade_w * 0.5)
				var by: float = floorf(pp.y + paw_ry * 0.2)
				var blade_col := Color(0.92, 0.98, 1.0, 0.95 * modulate.a)
				var blade_sh := Color(0.42, 0.66, 0.86, 0.88 * modulate.a)
				ci.draw_rect(Rect2(bx, by, blade_w, 1.0), blade_col)
				ci.draw_rect(Rect2(bx + 1.0, by + 1.0, maxf(2.0, blade_w - 2.0), 1.0), blade_sh)
		else:
			# Soft rounded pixel paw pad for dangling / kicking motion
			ci.draw_rect(Rect2(x_l + 1.0, y_t, w_px - 2.0, h_px), ol_c)
			ci.draw_rect(Rect2(x_l, y_t + 1.0, w_px, maxf(1.0, h_px - 2.0)), ol_c)
			ci.draw_rect(Rect2(x_l + 1.0, y_t + 1.0, maxf(2.0, w_px - 2.0), maxf(1.0, h_px - 2.0)), fl_c)
			if w_px >= 5.0:
				ci.draw_rect(Rect2(x_l + 2.0, y_t + 1.0, maxf(1.0, w_px - 4.0), 1.0), hi_c)

	if drew_any:
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ==============================================================================
# PUBLIC API 1: TRUE 3D VOLUMETRIC POPUSHOK RENDERER
# ==============================================================================
static func draw_popushok_3d(
	ci: CanvasItem,
	front_tex: Texture2D,
	center: Vector2,
	draw_size: Vector2,
	rig: TurnRig,
	mode: String = "idle",
	opts: Dictionary = {}
) -> void:
	if ci == null:
		return
	var active_rig: TurnRig = rig if rig != null else TurnRig.new()

	var modulate: Color = _opt_color(opts, "modulate", Color.WHITE) * active_rig.body_tint
	var flip_y: bool = _opt_bool(opts, "flip_y", false)
	var extra_rot: float = _opt_float(opts, "extra_rot", 0.0)
	var slices: int = _opt_int(opts, "slices", 10)
	var is_talking: bool = _opt_bool(opts, "is_talking", false)
	var draw_wings: bool = _opt_bool(opts, "draw_wings", _default_wings_for_mode(mode))
	var draw_paws: bool = _opt_bool(opts, "draw_paws", _default_paws_for_mode(mode))
	var draw_shadow: bool = _opt_bool(opts, "draw_shadow", not flip_y)
	var altitude_px: float = _opt_float(opts, "altitude_px", 0.0)
	var shadow_y_off: float = _opt_float(opts, "shadow_y_offset", draw_size.y * 0.44)
	var shadow_col: Color = _opt_color(opts, "shadow_color", Color(0.08, 0.06, 0.14, 0.28 * modulate.a))
	var world_pixel_grid: bool = _opt_bool(opts, "world_pixel_grid", false)
	var pixel_shadow: bool = _opt_bool(opts, "pixel_shadow", world_pixel_grid)

	# Crisp distortion-free pixel-art positioning (vertical hop & talk bounce only; zero squash/stretch/tilt)
	var talk_bounce_y: float = 0.0
	if is_talking:
		var tp: float = absf(sin(active_rig.idle_clock * 11.5))
		talk_bounce_y = -roundf(tp * 2.0)

	var draw_w: float = maxf(4.0, draw_size.x)
	var draw_h: float = maxf(4.0, draw_size.y)
	var hop_dir: float = 1.0 if flip_y else -1.0
	var hop_int: float = roundf(active_rig.hop_px)
	var body_pivot: Vector2 = Vector2(
		roundf(center.x),
		roundf(center.y + hop_dir * hop_int + (talk_bounce_y if not flip_y else -talk_bounce_y))
	)
	var body_rot: float = 0.0

	# 1. Grounded dynamic contact shadow (never drawn on upside-down ice reflections)
	if draw_shadow and not flip_y:
		var shadow_pos := Vector2(center.x, center.y + shadow_y_off + altitude_px)
		_draw_grounded_shadow(ci, shadow_pos, draw_size.x * 0.36, draw_size.y * 0.12, active_rig.hop_px + altitude_px, shadow_col, pixel_shadow)

	# 2. Angle 8-direction (5-angle) classification: 0 / +-45 / +-90 / +-135 / 180 deg
	var y_ang: float = wrapf(active_rig.yaw, -PI, PI)
	var abs_y: float = absf(y_ang)
	var facing_right: bool = y_ang >= 0.0
	var sp_cols: Dictionary = get_species_colors(active_rig.species_id)

	# Optional source sub-rect on front_tex (supports 4-frame species strips cleanly too)
	var custom_src: Rect2 = _opt_rect(opts, "src_rect")
	var opt_hframes: int = _opt_int(opts, "hframes", 1)
	var opt_frame_idx: int = _opt_int(opts, "frame_idx", 0)
	var force_extra_wings: bool = _opt_bool(opts, "force_extra_wings", false)
	var lock_front_visual: bool = _opt_bool(opts, "lock_front_visual", false)
	var is_flying: bool = (mode == "fly")

	# Resolve front portrait (with natural blink / talk swaps!)
	var active_front: Texture2D = front_tex
	if active_front != null:
		var blink_tex: Texture2D = _opt_tex(opts, "blink_tex")
		var talk_tex: Texture2D = _opt_tex(opts, "talk_tex")
		if is_talking and talk_tex != null and fmod(active_rig.idle_clock * 4.8, 1.0) < 0.52:
			active_front = talk_tex
		elif active_rig.blink_timer > 0.0 and blink_tex != null:
			active_front = blink_tex

	# Native wing-beat wave amplitude directly animating each species' own painted wings!
	var wing_amp_ratio: float = 0.0
	if draw_wings:
		match mode:
			"fly":
				wing_amp_ratio = 0.135
			"hop", "tumble":
				wing_amp_ratio = 0.095
			"dangle", "run", "skate":
				wing_amp_ratio = 0.075
			"sing":
				wing_amp_ratio = 0.055
			_:
				wing_amp_ratio = 0.028
	var native_wing_flap_px: float = sin(active_rig.wing_phase) * draw_h * wing_amp_ratio

	# Resolve active turnaround angle texture (NEVER swap to generic_* when front_tex exists!)
	var chosen_tex: Texture2D = null
	var chosen_src: Rect2 = Rect2()
	var chosen_flip_x: bool = false
	var chosen_turn_phi: float = 0.0
	var chosen_mod: Color = modulate
	var chosen_wing_layout: int = 1
	var chosen_angle_name: String = "front"
	var chosen_is_front_or_back: bool = true
	var used_bespoke_angle: bool = false
	var pirouette_sx: float = 1.0

	var opt_side_tex: Texture2D = _opt_tex(opts, "side_tex")
	var opt_back_tex: Texture2D = _opt_tex(opts, "back_tex")
	var use_front_pirouette: bool = lock_front_visual or (
		active_front != null
		and opt_side_tex == null
		and opt_back_tex == null
		and not has_bespoke_turnaround(active_rig.species_id)
	)

	if not use_front_pirouette:
		if abs_y < 0.3927:
			# 0 DEG: ORIGINAL FRONT PORTRAIT (with natural blink / talk swaps!)
			if active_front != null:
				chosen_tex = active_front
				chosen_src = _resolve_tex_src_rect(active_front, custom_src, opt_hframes, opt_frame_idx)
				chosen_flip_x = false
				chosen_turn_phi = clampf(y_ang * 0.34, -0.15, 0.15)
				chosen_wing_layout = 1
				chosen_angle_name = "front"
				chosen_is_front_or_back = true
				used_bespoke_angle = true

		elif abs_y < 1.1781:
			# +-45 DEG: FRONT-3/4 TURNAROUND VIEW (bespoke only, never generic_*)
			var f34_info: Dictionary = get_front34_texture(active_rig.species_id)
			var f34_v: Variant = f34_info.get("tex", null)
			var f34_tex: Texture2D = f34_v as Texture2D if f34_v is Texture2D else null
			var f34_generic: bool = bool(f34_info.get("is_generic", false))
			var sector_delta: float = y_ang - (0.7854 if facing_right else -0.7854)
			if f34_tex != null and not f34_generic:
				chosen_tex = f34_tex
				chosen_src = Rect2(0.0, 0.0, float(f34_tex.get_width()), float(f34_tex.get_height()))
				chosen_flip_x = not facing_right
				chosen_turn_phi = clampf(sector_delta * 0.32, -0.14, 0.14)
				chosen_mod = modulate
				chosen_wing_layout = 2
				chosen_angle_name = "front34"
				chosen_is_front_or_back = false
				used_bespoke_angle = true
			elif active_front != null:
				use_front_pirouette = true

		elif abs_y < 1.9635:
			# +-90 DEG: TRUE SIDE PROFILE VIEW (bespoke only, never generic_*)
			var side_tex: Texture2D = opt_side_tex
			var side_generic: bool = false
			if side_tex == null:
				var side_info: Dictionary = get_side_texture(active_rig.species_id)
				var st_v: Variant = side_info.get("tex", null)
				side_tex = st_v as Texture2D if st_v is Texture2D else null
				side_generic = bool(side_info.get("is_generic", false))
			var sector_delta: float = y_ang - (1.5708 if facing_right else -1.5708)
			if side_tex != null and not side_generic:
				chosen_tex = side_tex
				chosen_src = Rect2(0.0, 0.0, float(side_tex.get_width()), float(side_tex.get_height()))
				chosen_flip_x = not facing_right
				chosen_turn_phi = clampf(sector_delta * 0.32, -0.14, 0.14)
				chosen_mod = modulate
				chosen_wing_layout = 2
				chosen_angle_name = "side"
				chosen_is_front_or_back = false
				used_bespoke_angle = true
			elif active_front != null:
				use_front_pirouette = true

		elif abs_y < 2.7489:
			# +-135 DEG: BACK-3/4 TURNAROUND VIEW (bespoke only, never generic_*)
			var b34_info: Dictionary = get_back34_texture(active_rig.species_id)
			var b34_v: Variant = b34_info.get("tex", null)
			var b34_tex: Texture2D = b34_v as Texture2D if b34_v is Texture2D else null
			var b34_generic: bool = bool(b34_info.get("is_generic", false))
			var sector_delta: float = y_ang - (2.3562 if facing_right else -2.3562)
			if b34_tex != null and not b34_generic:
				chosen_tex = b34_tex
				chosen_src = Rect2(0.0, 0.0, float(b34_tex.get_width()), float(b34_tex.get_height()))
				chosen_flip_x = not facing_right
				chosen_turn_phi = clampf(sector_delta * 0.32, -0.14, 0.14)
				chosen_mod = modulate
				chosen_wing_layout = 2
				chosen_angle_name = "back34"
				chosen_is_front_or_back = false
				used_bespoke_angle = true
			elif active_front != null:
				use_front_pirouette = true

		else:
			# 180 DEG: FULL SYMMETRICAL BACK VIEW (bespoke only, never generic_*)
			var back_tex: Texture2D = opt_back_tex
			var back_generic: bool = false
			if back_tex == null:
				var back_info: Dictionary = get_back_texture(active_rig.species_id)
				var bt_v: Variant = back_info.get("tex", null)
				back_tex = bt_v as Texture2D if bt_v is Texture2D else null
				back_generic = bool(back_info.get("is_generic", false))
			var back_ang: float = wrapf(y_ang - PI, -PI, PI)
			if back_tex != null and not back_generic:
				chosen_tex = back_tex
				chosen_src = Rect2(0.0, 0.0, float(back_tex.get_width()), float(back_tex.get_height()))
				chosen_flip_x = false
				chosen_turn_phi = clampf(back_ang * 0.34, -0.15, 0.15)
				chosen_mod = modulate
				chosen_wing_layout = 1
				chosen_angle_name = "back"
				chosen_is_front_or_back = true
				used_bespoke_angle = true
			elif active_front != null:
				use_front_pirouette = true

	if use_front_pirouette and active_front != null:
		# Single consistent character visual with clean horizontal flip (zero horizontal squishing!)
		chosen_tex = active_front
		chosen_src = _resolve_tex_src_rect(active_front, custom_src, opt_hframes, opt_frame_idx)
		var s_val: float = sin(y_ang)
		var face_right_2d: bool = active_rig.facing_sign >= 0.0
		if absf(s_val) > 0.015:
			face_right_2d = s_val >= 0.0
		chosen_flip_x = not face_right_2d
		pirouette_sx = 1.0
		chosen_turn_phi = 0.0
		chosen_wing_layout = 0
		chosen_angle_name = "front"
		chosen_is_front_or_back = true
		used_bespoke_angle = true

	# Snap world-map sprites onto exact 1:1 native world pixel grid (zero mixels, zero pasted-sticker mismatch!)
	var use_exact_1to1: bool = false
	if world_pixel_grid and chosen_tex != null and opt_hframes <= 1 and custom_src.size.x <= 0.0:
		var grid_tex: Texture2D = get_world_grid_texture(chosen_tex, int(roundf(draw_h)), active_rig.species_id)
		if grid_tex != null:
			chosen_tex = grid_tex
			chosen_src = Rect2(0.0, 0.0, float(grid_tex.get_width()), float(grid_tex.get_height()))
			use_exact_1to1 = true
			# Compensate asymmetric top/bot padding (+2 top / +3 bot) so resting paws stay anchored on ground shadow
			body_pivot.y += (0.5 if not flip_y else -0.5)

	# Record pre-animation texture height so symmetric padded run/fly frames render at the EXACT same world scale!
	var orig_src_w: float = chosen_src.size.x
	var orig_src_h: float = chosen_src.size.y
	var used_padded_anim: bool = false

	# Gentle distortion-free idle life: cozy periodic wing perk + tail wag + rare 1px happy settle (never while sleeping!)
	if mode == "idle" and draw_wings and not is_talking and not lock_front_visual and chosen_tex != null and opt_hframes <= 1 and custom_src.size.x <= 0.0:
		var idle_wave: float = sin(active_rig.idle_clock * 2.15)
		if idle_wave > 0.42:
			var idle_tex: Texture2D = get_idle_frame_texture(chosen_tex, active_rig.species_id, chosen_is_front_or_back)
			if idle_tex != null:
				if idle_tex.get_height() != int(orig_src_h) or idle_tex.get_width() != int(orig_src_w):
					used_padded_anim = true
				chosen_tex = idle_tex
				chosen_src = Rect2(0.0, 0.0, float(idle_tex.get_width()), float(idle_tex.get_height()))
			# Brief gentle 1px contented settle perk at the peak of every second cycle
			if idle_wave > 0.86 and sin(active_rig.idle_clock * 1.075) > 0.25:
				body_pivot.y += (1.0 if flip_y else -1.0)

	# 4-beat crisp pixel-art running/walking full-body stride cycle (0 = EXTEND/L-STEP, 1 = BASE, 2 = GATHER/R-STEP, 3 = BASE)
	if (mode == "walk" or mode == "run") and chosen_tex != null and opt_hframes <= 1 and custom_src.size.x <= 0.0:
		var run_beat: int = int(floorf(active_rig.gait_phase / (PI * 0.5))) % 4
		if run_beat == 0 or run_beat == 2:
			var run_tex: Texture2D = get_run_frame_texture(
				chosen_tex,
				active_rig.species_id,
				chosen_angle_name,
				chosen_is_front_or_back,
				0 if run_beat == 0 else 1
			)
			if run_tex != null:
				if run_tex.get_height() != int(orig_src_h) or run_tex.get_width() != int(orig_src_w):
					used_padded_anim = true
				chosen_tex = run_tex
				chosen_src = Rect2(0.0, 0.0, float(run_tex.get_width()), float(run_tex.get_height()))
			# Crisp 1-world-pixel alternating horizontal stride sway when running forward/backward!
			if chosen_is_front_or_back:
				body_pivot.x += (-1.0 if run_beat == 0 else 1.0)

	# Dedicated airborne flight poses when bespoke *_fly0/_fly1 sprites exist (never flicker back to sitting mid-flap!),
	# falling back to 3-frame native wing-flap on other species' painted wings (zero double wings!)
	var has_folded_wings_only: bool = active_rig.species_id in FOLDED_WING_SPECIES
	if is_flying and draw_wings and not has_folded_wings_only and chosen_tex != null and opt_hframes <= 1 and custom_src.size.x <= 0.0:
		var flap_sin: float = sin(active_rig.wing_phase)
		var use_bespoke_fly: bool = has_bespoke_fly_frames(active_rig.species_id, chosen_angle_name)
		if use_bespoke_fly or absf(flap_sin) > 0.30:
			var fly_tex: Texture2D = get_fly_frame_texture(
				chosen_tex,
				active_rig.species_id,
				chosen_angle_name,
				chosen_is_front_or_back,
				0 if flap_sin >= 0.0 else 1
			)
			if fly_tex != null:
				if fly_tex.get_height() != int(orig_src_h) or fly_tex.get_width() != int(orig_src_w):
					used_padded_anim = true
				chosen_tex = fly_tex
				chosen_src = Rect2(0.0, 0.0, float(fly_tex.get_width()), float(fly_tex.get_height()))
				if use_bespoke_fly:
					# Subtle 1px aerodynamic lift synced with wing downstroke (fly1) vs upstroke (fly0)
					var lift_y: float = -1.0 if flap_sin < 0.0 else 0.5
					body_pivot.y += (-lift_y if flip_y else lift_y)

	# Compute exact render dimensions (preserve exact 100% scale across base & symmetrically padded run/fly frames!)
	var base_body_w: float = draw_w
	var render_h: float = draw_h
	if use_exact_1to1 and chosen_tex != null:
		base_body_w = float(chosen_tex.get_width())
		render_h = float(chosen_tex.get_height())
	elif used_padded_anim and chosen_tex != null and orig_src_h > 0.0:
		var px_scale: float = draw_size.y / orig_src_h
		base_body_w = float(chosen_tex.get_width()) * px_scale
		render_h = float(chosen_tex.get_height()) * px_scale
	elif chosen_tex != null and chosen_src.size.y > 0.0:
		var native_aspect: float = chosen_src.size.x / chosen_src.size.y
		base_body_w = maxf(draw_w, draw_size.y * native_aspect)
	var render_w: float = maxf(4.0, base_body_w)

	# Only draw separate overlay wings for folded-wing species (Gnezdyuh) or fallback untextured sprites — NEVER double-wing!
	var show_extra_wings: bool = draw_wings and (force_extra_wings or not used_bespoke_angle or (is_flying and has_folded_wings_only))
	var wing_descs: Array[Dictionary] = []
	var wing_textures: Array[Texture2D] = []
	var wing_sz: Vector2 = Vector2(base_body_w * 0.46, draw_h * 0.42) if is_flying else Vector2(base_body_w * 0.36, draw_h * 0.31)
	var wing_base_col: Color = active_rig.wing_tint * modulate
	var ol_v: Variant = sp_cols.get("outline", Color("#322c3a"))
	var wing_ol_col: Color = (ol_v as Color if ol_v is Color else Color("#322c3a")) * modulate
	if show_extra_wings:
		# When locked to a front portrait (or non-bespoke front-only fallback), mount both
		# outstretched flying wings behind the left/right shoulders (yaw=0) so a near wing
		# never crosses over the front-facing character's face during side glides or pirouettes.
		var wing_yaw: float = 0.0 if use_front_pirouette else y_ang
		var wing_anchor_w: float = (render_w * 1.34) if use_front_pirouette else render_w
		wing_descs = _compute_wing_descriptors(wing_yaw, wing_anchor_w, draw_h, active_rig, mode)
		wing_textures = get_wing_textures()
		for wd: Dictionary in wing_descs:
			var wd_depth: float = float(wd["depth"])
			if wd_depth < 0.0:
				var far_dim: float = lerpf(0.95, 0.85, clampf(-wd_depth, 0.0, 1.0))
				var far_col := Color(
					wing_base_col.r * far_dim,
					wing_base_col.g * far_dim,
					wing_base_col.b * minf(1.0, far_dim + 0.02),
					wing_base_col.a
				)
				_draw_single_wing(
					ci,
					body_pivot,
					body_rot,
					wd["anchor"] as Vector2,
					float(wd["outward_x"]),
					float(wd["flap_sin"]),
					float(wd["flap_amp"]),
					wing_sz,
					wing_textures,
					far_col,
					wing_ol_col,
					flip_y
				)

	# Draw sleek skates in "skate" mode or cute kicking paws in "dangle" mode (bespoke painted paws handle ground modes!)
	var show_overlay_paws: bool = draw_paws and (mode == "skate" or mode == "dangle" or not used_bespoke_angle)
	var paw_descs: Array[Dictionary] = []
	if show_overlay_paws:
		paw_descs = _compute_paw_descriptors(y_ang, render_w, draw_h, active_rig, mode)
		_draw_pixel_paws_pass(ci, body_pivot, body_rot, render_w, draw_h, active_rig, mode, flip_y, modulate, paw_descs, true)

	# 5. Volumetric 3D body rendering with exact 1:1 native pixel-art aspect ratio & native wing-beat!
	if chosen_tex != null:
		var use_native_flap: bool = (not show_extra_wings) and (not use_front_pirouette)
		_draw_spherical_slices(
			ci,
			chosen_tex,
			chosen_src,
			body_pivot,
			render_w,
			render_h,
			body_rot,
			chosen_turn_phi,
			chosen_flip_x,
			flip_y,
			slices,
			chosen_mod,
			native_wing_flap_px if use_native_flap else 0.0,
			chosen_wing_layout if use_native_flap else 0
		)
	else:
		_draw_procedural_back_dome(ci, body_pivot, draw_w, draw_h, body_rot, y_ang * 0.36, flip_y, sp_cols, modulate, active_rig.idle_clock)

	# 6. Draw NEAR skates / dangling paws and spread animated wings in front
	if show_overlay_paws and not paw_descs.is_empty():
		_draw_pixel_paws_pass(ci, body_pivot, body_rot, render_w, draw_h, active_rig, mode, flip_y, modulate, paw_descs, false)
	if show_extra_wings:
		for wd: Dictionary in wing_descs:
			if float(wd["depth"]) >= 0.0:
				_draw_single_wing(
					ci,
					body_pivot,
					body_rot,
					wd["anchor"] as Vector2,
					float(wd["outward_x"]),
					float(wd["flap_sin"]),
					float(wd["flap_amp"]),
					wing_sz,
					wing_textures,
					wing_base_col,
					wing_ol_col,
					flip_y
				)


static func _resolve_tex_src_rect(tex: Texture2D, custom_src: Rect2, hframes: int, frame_idx: int) -> Rect2:
	if custom_src.size.x > 0.0 and custom_src.size.y > 0.0:
		return custom_src
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	if hframes > 1:
		var fw: float = tw / float(hframes)
		var fi: int = posmod(frame_idx, hframes)
		return Rect2(float(fi) * fw, 0.0, fw, th)
	return Rect2(0.0, 0.0, tw, th)


# ==============================================================================
# PUBLIC API 2: HUMANOID 3D CYLINDRICAL SHEET ACTOR RENDERER (LARN / OTSI / SWAMP MASTER)
# ==============================================================================
static func draw_sheet_actor_3d(
	ci: CanvasItem,
	sheet: Texture2D,
	col_idx: int,
	row_idx: int,
	cols: int,
	rows: int,
	center: Vector2,
	draw_size: Vector2,
	rig: TurnRig,
	opts: Dictionary = {}
) -> void:
	if ci == null or sheet == null:
		return
	var active_rig: TurnRig = rig if rig != null else TurnRig.new("otsi", 1.0)

	var c_cnt: int = maxi(1, cols)
	var r_cnt: int = maxi(1, rows)
	var fw: float = float(sheet.get_width()) / float(c_cnt)
	var fh: float = float(sheet.get_height()) / float(r_cnt)
	var crop_bottom_ratio: float = clampf(_opt_float(opts, "crop_bottom_ratio", 0.0), 0.0, 0.85)
	var keep_ratio: float = clampf(1.0 - crop_bottom_ratio, 0.15, 1.0)
	var keep_h: float = fh * keep_ratio

	var src := Rect2(
		float(posmod(col_idx, c_cnt)) * fw,
		float(clampi(row_idx, 0, r_cnt - 1)) * fh,
		fw,
		keep_h
	)

	var modulate: Color = _opt_color(opts, "modulate", Color.WHITE) * active_rig.body_tint
	var flip_y: bool = _opt_bool(opts, "flip_y", false)
	var flat_2d: bool = _opt_bool(opts, "flat_2d", false)
	var default_faces_right: bool = _opt_bool(opts, "default_faces_right", true)
	var draw_shadow: bool = _opt_bool(opts, "draw_shadow", (not flip_y) and crop_bottom_ratio <= 0.05)
	var altitude_px: float = _opt_float(opts, "altitude_px", 0.0)
	var shadow_y_off: float = _opt_float(opts, "shadow_y_offset", draw_size.y * 0.44)
	var shadow_col: Color = _opt_color(opts, "shadow_color", Color(0.09, 0.05, 0.04, 0.34 * modulate.a))

	# Crisp distortion-free 2D sprite rendering (zero cylindrical slicing, horizontal squishing, breathing scale, or tilt)
	var y_ang: float = wrapf(active_rig.yaw, -PI, PI)
	var s_val: float = sin(y_ang)
	var face_sign: float = active_rig.facing_sign
	if not flat_2d and absf(s_val) > 0.005:
		face_sign = 1.0 if s_val >= 0.0 else -1.0

	var sprite_flip_x: bool = false
	if opts.has("flip_x"):
		sprite_flip_x = _opt_bool(opts, "flip_x", false)
	elif not flat_2d:
		sprite_flip_x = (face_sign < 0.0) if default_faces_right else (face_sign >= 0.0)

	var draw_w: float = maxf(4.0, draw_size.x)
	var full_h: float = maxf(4.0, draw_size.y)
	var visible_h: float = full_h * keep_ratio

	var hop_dir: float = 1.0 if flip_y else -1.0
	var hop_int: float = roundf(active_rig.hop_px)
	var pivot := Vector2(roundf(center.x), roundf(center.y + hop_dir * hop_int))

	if draw_shadow and not flip_y:
		var shadow_pos := Vector2(center.x, center.y + shadow_y_off + altitude_px)
		_draw_grounded_shadow(ci, shadow_pos, draw_size.x * 0.36, draw_size.y * 0.10, active_rig.hop_px + altitude_px, shadow_col)

	var flip_x_sign: float = -1.0 if sprite_flip_x else 1.0
	var flip_y_sign: float = -1.0 if flip_y else 1.0
	var top_y: float = -full_h * 0.5

	ci.draw_set_transform(
		pivot,
		0.0,
		Vector2(flip_x_sign, flip_y_sign)
	)
	ci.draw_texture_rect_region(sheet, Rect2(-draw_w * 0.5, top_y, draw_w, visible_h), src, modulate)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
