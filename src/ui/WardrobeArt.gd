class_name WardrobeArt
extends RefCounted

## Detailed pixel-art texture renderer for Popushok wardrobe accessories and custom animated auras
## across the 32x32 world sprite, 59x54 UI/HoloPass portraits, map medallion, and Salon/Album cards.

const PORTRAIT_BASE_W: float = 59.0
const PORTRAIT_BASE_H: float = 54.0
const PAPERDOLL_PAD_L: float = 5.0
const PAPERDOLL_PAD_T: float = 16.0
const PAPERDOLL_W: float = 70.0
const PAPERDOLL_H: float = 74.0

const PAPERDOLL_TEXTURES: Dictionary = {
	# Head (10) — exact 1:1 native 70x74 paperdoll layers painted directly over portrait_player_gold.png
	"flower_wreath": preload("res://assets/original/wardrobe/pd_flower_wreath.png"),
	"strawberry_bow": preload("res://assets/original/wardrobe/pd_strawberry_bow.png"),
	"mushroom_beret": preload("res://assets/original/wardrobe/pd_mushroom_beret.png"),
	"starry_sleepcap": preload("res://assets/original/wardrobe/pd_starry_sleepcap.png"),
	"herbalist_hat": preload("res://assets/original/wardrobe/pd_herbalist_hat.png"),
	"maple_leaf": preload("res://assets/original/wardrobe/pd_maple_leaf.png"),
	"butterfly_clips": preload("res://assets/original/wardrobe/pd_butterfly_clips.png"),
	"cloudberry_crown": preload("res://assets/original/wardrobe/pd_cloudberry_crown.png"),
	"festival_garland": preload("res://assets/original/wardrobe/pd_festival_garland.png"),
	"otsi_gold_ribbon": preload("res://assets/original/wardrobe/pd_otsi_gold_ribbon.png"),
	# Neck (8)
	"mint_ribbon": preload("res://assets/original/wardrobe/pd_mint_ribbon.png"),
	"royal_capelet": preload("res://assets/original/wardrobe/pd_royal_capelet.png"),
	"lace_bib": preload("res://assets/original/wardrobe/pd_lace_bib.png"),
	"acorn_pendant": preload("res://assets/original/wardrobe/pd_acorn_pendant.png"),
	"cozy_poncho": preload("res://assets/original/wardrobe/pd_cozy_poncho.png"),
	"berry_collar": preload("res://assets/original/wardrobe/pd_berry_collar.png"),
	"snow_scarf": preload("res://assets/original/wardrobe/pd_snow_scarf.png"),
	"larn_fur_mantle": preload("res://assets/original/wardrobe/pd_larn_fur_mantle.png"),
	# Face (7)
	"star_blush": preload("res://assets/original/wardrobe/pd_star_blush.png"),
	"round_gold_specs": preload("res://assets/original/wardrobe/pd_round_gold_specs.png"),
	"heart_sunglasses": preload("res://assets/original/wardrobe/pd_heart_sunglasses.png"),
	"ice_monocle": preload("res://assets/original/wardrobe/pd_ice_monocle.png"),
	"flower_freckles": preload("res://assets/original/wardrobe/pd_flower_freckles.png"),
	"leaf_glasses": preload("res://assets/original/wardrobe/pd_leaf_glasses.png"),
	"masquerade_mask": preload("res://assets/original/wardrobe/pd_masquerade_mask.png"),
	# Paws / Seasonal Footwear (4) — exact 1:1 native 70x74 paperdoll layers locked to Popushok's front paws
	"paws_rain_boots": preload("res://assets/original/wardrobe/paws_rain_boots.png"),
	"paws_knit_mittens": preload("res://assets/original/wardrobe/paws_knit_mittens.png"),
	"paws_fluff_warmers": preload("res://assets/original/wardrobe/paws_fluff_warmers.png"),
	"paws_birch_lapti": preload("res://assets/original/wardrobe/paws_birch_lapti.png"),
}

const WARDROBE_TEXTURES: Dictionary = {
	# Head (10)
	"flower_wreath": preload("res://assets/original/wardrobe/flower_wreath.png"),
	"strawberry_bow": preload("res://assets/original/wardrobe/strawberry_bow.png"),
	"mushroom_beret": preload("res://assets/original/wardrobe/mushroom_beret.png"),
	"starry_sleepcap": preload("res://assets/original/wardrobe/starry_sleepcap.png"),
	"herbalist_hat": preload("res://assets/original/wardrobe/herbalist_hat.png"),
	"maple_leaf": preload("res://assets/original/wardrobe/maple_leaf.png"),
	"butterfly_clips": preload("res://assets/original/wardrobe/butterfly_clips.png"),
	"cloudberry_crown": preload("res://assets/original/wardrobe/cloudberry_crown.png"),
	"festival_garland": preload("res://assets/original/wardrobe/festival_garland.png"),
	"otsi_gold_ribbon": preload("res://assets/original/wardrobe/otsi_gold_ribbon.png"),
	# Neck (8)
	"mint_ribbon": preload("res://assets/original/wardrobe/mint_ribbon.png"),
	"royal_capelet": preload("res://assets/original/wardrobe/royal_capelet.png"),
	"lace_bib": preload("res://assets/original/wardrobe/lace_bib.png"),
	"acorn_pendant": preload("res://assets/original/wardrobe/acorn_pendant.png"),
	"cozy_poncho": preload("res://assets/original/wardrobe/cozy_poncho.png"),
	"berry_collar": preload("res://assets/original/wardrobe/berry_collar.png"),
	"snow_scarf": preload("res://assets/original/wardrobe/snow_scarf.png"),
	"larn_fur_mantle": preload("res://assets/original/wardrobe/larn_fur_mantle.png"),
	# Face (7)
	"star_blush": preload("res://assets/original/wardrobe/star_blush.png"),
	"round_gold_specs": preload("res://assets/original/wardrobe/round_gold_specs.png"),
	"heart_sunglasses": preload("res://assets/original/wardrobe/heart_sunglasses.png"),
	"ice_monocle": preload("res://assets/original/wardrobe/ice_monocle.png"),
	"flower_freckles": preload("res://assets/original/wardrobe/flower_freckles.png"),
	"leaf_glasses": preload("res://assets/original/wardrobe/leaf_glasses.png"),
	"masquerade_mask": preload("res://assets/original/wardrobe/masquerade_mask.png"),
	# Paws / Seasonal Footwear (4) — crisp 32x32 Salon & UI icons
	"paws_rain_boots": preload("res://assets/original/icons/icon_paws_rain_boots.png"),
	"paws_knit_mittens": preload("res://assets/original/icons/icon_paws_knit_mittens.png"),
	"paws_fluff_warmers": preload("res://assets/original/icons/icon_paws_fluff_warmers.png"),
	"paws_birch_lapti": preload("res://assets/original/icons/icon_paws_birch_lapti.png"),
	# Aura (8)
	"meadow_pollen": preload("res://assets/original/wardrobe/meadow_pollen.png"),
	"rainbow_bubbles_aura": preload("res://assets/original/wardrobe/rainbow_bubbles_aura.png"),
	"rose_petals": preload("res://assets/original/wardrobe/rose_petals.png"),
	"marsh_fireflies": preload("res://assets/original/wardrobe/marsh_fireflies.png"),
	"aurora_shimmer": preload("res://assets/original/wardrobe/aurora_shimmer.png"),
	"puhraoke_star": preload("res://assets/original/wardrobe/puhraoke_star.png"),
	"swamp_dome_aura": preload("res://assets/original/wardrobe/swamp_dome_aura.png"),
	"larn_dragon_sparks": preload("res://assets/original/wardrobe/larn_dragon_sparks.png"),
}

const SPRITE_RECTS: Dictionary = {
	# Head (10)
	"flower_wreath": Rect2(-10.0, -10.0, 19.0, 6.48),
	"strawberry_bow": Rect2(1.95, -11.28, 8.5, 7.56),
	"maple_leaf": Rect2(2.75, -11.25, 7.5, 6.5),
	"cloudberry_crown": Rect2(-10.0, -10.2, 19.0, 6.48),
	"festival_garland": Rect2(-10.5, -10.0, 20.0, 7.27),
	"otsi_gold_ribbon": Rect2(-9.25, -9.5, 19.5, 6.35),
	"mushroom_beret": Rect2(-7.25, -13.0, 13.5, 8.1),
	"starry_sleepcap": Rect2(-6.75, -14.0, 15.5, 10.94),
	"herbalist_hat": Rect2(-12.0, -16.5, 23.0, 14.06),
	"butterfly_clips": Rect2(-11.0, -11.23, 21.0, 6.07),
	# Neck (8)
	"mint_ribbon": Rect2(-10.0, 1.2, 19.0, 8.14),
	"snow_scarf": Rect2(-9.95, 1.0, 19.5, 9.75),
	"berry_collar": Rect2(-10.5, 1.2, 20.0, 6.52),
	"royal_capelet": Rect2(-12.0, 1.0, 23.0, 10.04),
	"lace_bib": Rect2(-10.5, 1.2, 20.0, 8.7),
	"acorn_pendant": Rect2(-10.25, 1.0, 19.5, 9.31),
	"cozy_poncho": Rect2(-11.0, 1.0, 21.0, 9.43),
	"larn_fur_mantle": Rect2(-12.0, 1.0, 23.0, 10.42),
	# Face (7)
	"star_blush": Rect2(-9.0, -1.25, 17.0, 3.31),
	"ice_monocle": Rect2(0.7, -4.91, 7.0, 7.41),
	"leaf_glasses": Rect2(-8.7, -5.85, 18.0, 6.7),
	"round_gold_specs": Rect2(-9.4, -5.65, 18.0, 6.3),
	"heart_sunglasses": Rect2(-9.45, -5.63, 18.5, 6.45),
	"flower_freckles": Rect2(-9.25, -1.45, 17.5, 4.5),
	"masquerade_mask": Rect2(-9.5, -7.73, 19.0, 9.07),
}

static func get_item_texture(item_id: String) -> Texture2D:
	if item_id.is_empty():
		return null
	var tex_var: Variant = WARDROBE_TEXTURES.get(item_id, null)
	if tex_var is Texture2D:
		return tex_var as Texture2D
	return null


static func get_paperdoll_texture(item_id: String) -> Texture2D:
	if item_id.is_empty():
		return null
	var tex_var: Variant = PAPERDOLL_TEXTURES.get(item_id, null)
	if tex_var is Texture2D:
		return tex_var as Texture2D
	return null


static func _spark(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	SparkleFx.draw_star_glint(ci, c, maxf(5.0, r * 3.8), col, r >= 2.0)


static func get_aura_config(aura_id: String) -> Dictionary:
	match aura_id:
		"meadow_pollen":
			return {
				"primary": Color("#ffe86b"),
				"secondary": Color("#fff8b8"),
				"ring": Color(1.0, 0.90, 0.40, 0.42),
				"gravity": Vector2(0.0, -7.0),
				"amount": 6,
			}
		"rose_petals":
			return {
				"primary": Color("#ff8cb8"),
				"secondary": Color("#ffd6e7"),
				"ring": Color(1.0, 0.56, 0.74, 0.44),
				"gravity": Vector2(4.0, 7.0),
				"amount": 7,
			}
		"marsh_fireflies":
			return {
				"primary": Color("#5cf7bc"),
				"secondary": Color("#d6ff82"),
				"ring": Color(0.36, 0.96, 0.74, 0.44),
				"gravity": Vector2(-2.0, -9.0),
				"amount": 7,
			}
		"aurora_shimmer":
			return {
				"primary": Color("#64ecff"),
				"secondary": Color("#b2ffda"),
				"ring": Color(0.42, 0.92, 1.0, 0.46),
				"gravity": Vector2(2.0, -10.0),
				"amount": 8,
			}
		"puhraoke_star":
			return {
				"primary": Color("#ff5ea8"),
				"secondary": Color("#ffd85c"),
				"ring": Color(1.0, 0.44, 0.72, 0.48),
				"gravity": Vector2(0.0, -10.0),
				"amount": 8,
			}
		"swamp_dome_aura":
			return {
				"primary": Color("#7cf4a6"),
				"secondary": Color("#ffe28c"),
				"ring": Color(0.56, 0.94, 0.72, 0.48),
				"gravity": Vector2(0.0, -8.0),
				"amount": 8,
			}
		"larn_dragon_sparks":
			return {
				"primary": Color("#70d4ff"),
				"secondary": Color("#dceeff"),
				"ring": Color(0.46, 0.80, 1.0, 0.46),
				"gravity": Vector2(1.0, -9.0),
				"amount": 9,
			}
		"rainbow_bubbles_aura":
			return {
				"primary": Color("#8eeeff"),
				"secondary": Color("#ffd4ee"),
				"ring": Color(0.62, 0.92, 1.0, 0.44),
				"gravity": Vector2(0.0, -11.0),
				"amount": 8,
			}
		_:
			return {}


static func _frame_dy(frame_idx: int) -> float:
	match frame_idx:
		1:
			return 1.0
		2, 3:
			return -2.0
		_:
			return 0.0


static func _draw_sprite_piece(
	ci: CanvasItem,
	item_id: String,
	dy: float,
	modulate: Color = Color.WHITE
) -> void:
	if item_id.is_empty() or not SPRITE_RECTS.has(item_id):
		return
	var tex: Texture2D = get_item_texture(item_id)
	if tex == null:
		return
	var r: Rect2 = SPRITE_RECTS[item_id]
	var dst: Rect2 = Rect2(r.position.x, r.position.y + dy, r.size.x, r.size.y)
	ci.draw_texture_rect(tex, dst, false, modulate)


static func _paw_frame_dy(frame_idx: int) -> float:
	match frame_idx:
		2:
			return -2.0
		3:
			return -1.0
		_:
			return 0.0


static func _draw_sprite_paws(ci: CanvasItem, paws_id: String, frame_idx: int) -> void:
	if paws_id.is_empty():
		return
	var ol: Color
	var hi: Color
	var mid: Color
	var sole: Color
	var acc: Color
	match paws_id:
		"paws_rain_boots":
			ol = Color("#3c200e")
			hi = Color("#ffe66e")
			mid = Color("#eea824")
			sole = Color("#6e3e1e")
			acc = Color("#fff4a8")
		"paws_knit_mittens":
			ol = Color("#471624")
			hi = Color("#fff9ee")
			mid = Color("#e23e54")
			sole = Color("#eddac2")
			acc = Color("#ff8294")
		"paws_fluff_warmers":
			ol = Color("#4c5d80")
			hi = Color("#ffffff")
			mid = Color("#e8f3ff")
			sole = Color("#e4c49a")
			acc = Color("#f0be38")
		"paws_birch_lapti":
			ol = Color("#4a2c14")
			hi = Color("#fff5dc")
			mid = Color("#dca962")
			sole = Color("#a86e34")
			acc = Color("#f8e2ac")
		_:
			return

	# Exact integer 1:1 world-pixel boots locked onto popushok_base_32x32 front paws (rel_x -5..-2 & 0..+3, rel_y +7..+10)
	var dy: float = _paw_frame_dy(frame_idx)
	var y0: float = 7.0 + dy
	for lx in [-5.0, 0.0]:
		# Left & right 1px outlines + bottom sole outline
		ci.draw_rect(Rect2(lx - 1.0, y0, 1.0, 4.0), ol)
		ci.draw_rect(Rect2(lx + 4.0, y0, 1.0, 4.0), ol)
		ci.draw_rect(Rect2(lx, y0 + 3.0, 4.0, 1.0), ol)
		# Cuff, vamp, and sole rows
		ci.draw_rect(Rect2(lx, y0, 4.0, 1.0), hi)
		ci.draw_rect(Rect2(lx, y0 + 1.0, 4.0, 1.0), mid)
		ci.draw_rect(Rect2(lx, y0 + 2.0, 4.0, 1.0), sole)
		# Outer-side micro-accent (buckle / pom-pom / gold trim / birch weave glint)
		var acc_x: float = lx if lx < 0.0 else (lx + 3.0)
		ci.draw_rect(Rect2(acc_x, y0 + 1.0, 1.0, 1.0), acc)


static func draw_sprite_overlay(
	ci: CanvasItem,
	head_id: String,
	neck_id: String,
	face_id: String,
	frame_idx: int,
	is_sleeping: bool,
	clock: float,
	flip_h: bool = false,
	paws_id: String = ""
) -> void:
	var dy: float = (4.0 if frame_idx == 1 else 5.0) if is_sleeping else _frame_dy(frame_idx)

	if flip_h:
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0, 1.0))

	# 0. Seasonal Footwear on front paws (hidden while curled up sleeping)
	if not is_sleeping and not paws_id.is_empty():
		_draw_sprite_paws(ci, paws_id, frame_idx)

	# 1. Neckwear (sits snugly below nose/smile)
	_draw_sprite_piece(ci, neck_id, dy)

	# 2. Facewear (hidden while sleeping curled up)
	if not is_sleeping and not face_id.is_empty():
		var face_mod: Color = Color.WHITE
		if face_id == "star_blush":
			face_mod = Color(1.0, 1.0, 1.0, 0.88 + 0.12 * sin(clock * 4.5))
		_draw_sprite_piece(ci, face_id, dy, face_mod)

	# 3. Headwear (leaves clean room for crown & ears)
	_draw_sprite_piece(ci, head_id, dy)

	if flip_h:
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _draw_pd_mapped(
	ci: CanvasItem,
	item_id: String,
	ox: float,
	oy: float,
	sx: float,
	sy: float,
	anchor_port_x: float,
	target_port_x: float,
	dy_port: float,
	scale_x: float,
	modulate: Color = Color.WHITE
) -> void:
	if item_id.is_empty():
		return
	var tex: Texture2D = get_paperdoll_texture(item_id)
	if tex == null:
		return
	var pd_left: float = -PAPERDOLL_PAD_L
	var pd_top: float = -PAPERDOLL_PAD_T + dy_port
	var dst_x_port: float = target_port_x + (pd_left - anchor_port_x) * scale_x
	var dst_w_port: float = PAPERDOLL_W * scale_x
	var dst := Rect2(
		ox + dst_x_port * sx,
		oy + pd_top * sy,
		dst_w_port * sx,
		PAPERDOLL_H * sy
	)
	ci.draw_texture_rect(tex, dst, false, modulate)


static func _draw_pd_side_face(
	ci: CanvasItem,
	face_id: String,
	ox: float,
	oy: float,
	sx: float,
	sy: float,
	modulate: Color = Color.WHITE
) -> void:
	if face_id.is_empty():
		return
	var tex: Texture2D = get_paperdoll_texture(face_id)
	if tex == null:
		return
	if face_id == "ice_monocle":
		_draw_pd_mapped(ci, face_id, ox, oy, sx, sy, 48.4, 48.5, 0.0, 0.90, modulate)
		return
	# Crop the left half (pd_x 16..43: outer temple on left, single lens centered at pd_x 31.5, bridge on right)
	# and map that single near-side lens squarely onto the side-profile eye (port_x = 48.5).
	var src := Rect2(16.0, 0.0, 27.0, PAPERDOLL_H)
	var scale_x: float = 0.84
	var src_left_rel: float = (16.0 - 31.5) * scale_x
	var dst_x_port: float = 48.5 + src_left_rel
	var dst_w_port: float = 27.0 * scale_x
	var dst := Rect2(
		ox + dst_x_port * sx,
		oy - PAPERDOLL_PAD_T * sy,
		dst_w_port * sx,
		PAPERDOLL_H * sy
	)
	ci.draw_texture_rect_region(tex, dst, src, modulate)


static func draw_turn3d_overlay(
	ci: CanvasItem,
	head_id: String,
	neck_id: String,
	face_id: String,
	paws_id: String,
	draw_size: Vector2,
	yaw_rad: float,
	clock: float
) -> void:
	var sx: float = draw_size.x / PORTRAIT_BASE_W
	var sy: float = draw_size.y / PORTRAIT_BASE_H
	var ox: float = -draw_size.x * 0.5
	var oy: float = -draw_size.y * 0.5

	var y_ang: float = wrapf(yaw_rad, -PI, PI)
	var abs_y: float = absf(y_ang)
	var facing_right: bool = y_ang >= 0.0
	var flip_x: bool = false
	var front_only_neck: bool = neck_id == "lace_bib" or neck_id == "acorn_pendant"
	var face_mod: Color = Color(1.0, 1.0, 1.0, 0.88 + 0.12 * sin(clock * 4.5)) if face_id == "star_blush" else Color.WHITE

	if abs_y < 0.3927:
		# 0 deg Front — never flipped (matches Popushok3DAnimator)
		var turn_dx: float = clampf(y_ang * 2.2, -1.0, 1.0)
		_draw_pd_mapped(ci, paws_id, ox, oy, sx, sy, 36.8, 36.8 + turn_dx, 0.0, 1.0)
		_draw_pd_mapped(ci, neck_id, ox, oy, sx, sy, 36.8, 36.8 + turn_dx, 0.0, 1.0)
		_draw_pd_mapped(ci, face_id, ox, oy, sx, sy, 36.8, 36.8 + turn_dx, 0.0, 1.0, face_mod)
		_draw_pd_mapped(ci, head_id, ox, oy, sx, sy, 36.8, 36.8 + turn_dx, 0.0, 1.0)
	elif abs_y < 1.1781:
		# +-45 deg Front-3/4
		flip_x = not facing_right
		if flip_x:
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0, 1.0))
		_draw_pd_mapped(ci, paws_id, ox, oy, sx, sy, 36.8, 37.6, 0.0, 0.98)
		_draw_pd_mapped(ci, neck_id, ox, oy, sx, sy, 36.8, 37.6, 0.0, 0.98)
		_draw_pd_mapped(ci, face_id, ox, oy, sx, sy, 36.8, 37.6, 0.0, 0.98, face_mod)
		_draw_pd_mapped(ci, head_id, ox, oy, sx, sy, 36.8, 37.6, 0.0, 0.98)
	elif abs_y < 1.9635:
		# +-90 deg Side Profile
		flip_x = not facing_right
		if flip_x:
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0, 1.0))
		_draw_pd_mapped(ci, paws_id, ox, oy, sx, sy, 38.5, 44.5, 0.0, 0.82)
		_draw_pd_mapped(ci, neck_id, ox, oy, sx, sy, 35.0, 45.5, 1.0, 0.58)
		_draw_pd_side_face(ci, face_id, ox, oy, sx, sy, face_mod)
		_draw_pd_mapped(ci, head_id, ox, oy, sx, sy, 36.8, 47.4, 0.5, 0.58)
	elif abs_y < 2.7489:
		# +-135 deg Back-3/4
		flip_x = not facing_right
		if flip_x:
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0, 1.0))
		if not front_only_neck:
			_draw_pd_mapped(ci, neck_id, ox, oy, sx, sy, 35.0, 33.8, 0.5, 0.86, Color(0.92, 0.90, 0.95, 1.0))
		_draw_pd_mapped(ci, head_id, ox, oy, sx, sy, 36.8, 33.8, 0.0, 0.86)
	else:
		# 180 deg Back — never flipped (matches Popushok3DAnimator)
		if not front_only_neck:
			_draw_pd_mapped(ci, neck_id, ox, oy, sx, sy, 35.0, 29.6, 0.5, 0.92, Color(0.92, 0.90, 0.95, 1.0))
		_draw_pd_mapped(ci, head_id, ox, oy, sx, sy, 36.8, 29.6, 0.0, 0.94)

	if flip_x:
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _draw_portrait_piece(
	ci: CanvasItem,
	item_id: String,
	ox: float,
	oy: float,
	s: float,
	modulate: Color = Color.WHITE
) -> void:
	if item_id.is_empty():
		return
	var tex: Texture2D = get_paperdoll_texture(item_id)
	if tex == null:
		return
	var dst: Rect2 = Rect2(
		roundf(ox - PAPERDOLL_PAD_L * s),
		roundf(oy - PAPERDOLL_PAD_T * s),
		roundf(PAPERDOLL_W * s),
		roundf(PAPERDOLL_H * s)
	)
	ci.draw_texture_rect(tex, dst, false, modulate)


static func _draw_portrait_aura(
	ci: CanvasItem,
	aura_id: String,
	ox: float,
	oy: float,
	s: float,
	clock: float
) -> void:
	if aura_id.is_empty():
		return

	match aura_id:
		"rainbow_bubbles_aura":
			var lanes: Array[float] = [6.0, 13.0, 52.0, 55.5, 9.5, 48.0, 20.0]
			var fills: Array[Color] = [
				Color("#8eeeff"), Color("#ffd4ee"), Color("#fff3a8"),
				Color("#b8ffcf"), Color("#cfb8ff"), Color("#9ce8ff"), Color("#ffbfe3"),
			]
			var rims: Array[Color] = [
				Color("#64e2ff"), Color("#ffa2da"), Color("#ffe26c"),
				Color("#74f2a6"), Color("#b28eff"), Color("#6cd8ff"), Color("#ff94d2"),
			]
			for i: int in range(7):
				var fi: float = float(i)
				var p: float = fmod(clock * 0.28 + fi * 0.143, 1.0)
				var fade: float = sin(p * PI)
				var bx: float = lanes[i] + sin(clock * 1.9 + fi * 1.45) * 2.4
				var by: float = 51.0 - p * 50.0
				var pos: Vector2 = Vector2(ox + bx * s, oy + by * s)
				var rad: float = (1.8 + float(i % 3) * 0.65) * s
				var fc: Color = fills[i]
				var rc: Color = rims[i]
				var hc: Color = fills[(i + 2) % 7]
				ci.draw_circle(pos, rad, Color(fc.r, fc.g, fc.b, 0.24 * fade))
				ci.draw_arc(pos, rad, 0.0, TAU, 16, Color(rc.r, rc.g, rc.b, 0.86 * fade), maxf(1.0, 0.65 * s))
				ci.draw_arc(pos, rad * 0.86, -2.5, -0.9, 8, Color(hc.r, hc.g, hc.b, 0.72 * fade), maxf(1.0, 0.45 * s))
				var gs: float = maxf(1.0, floorf(0.85 * s))
				ci.draw_rect(Rect2(floorf(pos.x - rad * 0.48), floorf(pos.y - rad * 0.48), gs, gs), Color(1.0, 1.0, 1.0, 0.94 * fade))

		"rose_petals":
			var petal_cols: Array[Color] = [
				Color("#ff8cb8"), Color("#ffd6e7"), Color("#ff9ec4"),
				Color("#fff2f6"), Color("#ff7aa8"), Color("#ffe0ec"), Color("#ff96be"),
			]
			var x_starts: Array[float] = [2.0, 12.0, 24.0, 38.0, 46.0, 7.0, 31.0]
			for i: int in range(7):
				var fi: float = float(i)
				var p: float = fmod(clock * 0.22 + fi * 0.143, 1.0)
				var fade: float = sin(p * PI)
				var px: float = fmod(x_starts[i] + p * 17.0 + sin(clock * 2.1 + fi * 1.5) * 2.8, 56.0) + 1.5
				var py: float = -1.0 + p * 54.0
				var pos: Vector2 = Vector2(ox + px * s, oy + py * s)
				var ang: float = clock * (1.7 if i % 2 == 0 else -1.5) + fi * 1.1
				var pr: float = (1.65 + float(i % 2) * 0.45) * s
				var col: Color = petal_cols[i]
				ci.draw_set_transform(pos, ang, Vector2(1.0, 0.56))
				ci.draw_circle(Vector2.ZERO, pr, Color(col.r, col.g, col.b, 0.88 * fade))
				ci.draw_circle(Vector2(-pr * 0.24, -pr * 0.14), pr * 0.42, Color(1.0, 0.96, 0.98, 0.72 * fade))
				ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var dew_x: Array[float] = [8.0, 52.0, 14.0, 49.0]
			var dew_y: Array[float] = [14.0, 11.0, 41.0, 39.0]
			for d: int in range(4):
				var fd: float = float(d)
				var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * 3.6 + fd * 1.8))
				var dp: Vector2 = Vector2(
					ox + (dew_x[d] + sin(clock * 1.2 + fd) * 1.8) * s,
					oy + (dew_y[d] + cos(clock * 1.4 + fd) * 1.8) * s
				)
				SparkleFx.draw_star_glint(ci, dp, (3.8 + 1.6 * tw) * s, Color(1.0, 0.94, 0.62, 0.94 * tw), false)

		"puhraoke_star":
			var n_lanes: Array[float] = [5.0, 12.0, 52.0, 55.0, 8.0, 49.0]
			var n_cols: Array[Color] = [
				Color("#ff5ea8"), Color("#ffd85c"), Color("#ff88c2"),
				Color("#ffe47a"), Color("#ff5ea8"), Color("#ffd85c"),
			]
			for i: int in range(6):
				var fi: float = float(i)
				var p: float = fmod(clock * 0.28 + fi * 0.167, 1.0)
				var fade: float = sin(p * PI)
				var nx: float = n_lanes[i] + sin(clock * 2.6 + fi * 1.4) * 2.0
				var ny: float = 49.0 - p * 46.0
				var c: Color = n_cols[i]
				var nc: Color = Color(c.r, c.g, c.b, 0.94 * fade)
				ci.draw_rect(Rect2(floorf(ox + (nx - 1.6) * s), floorf(oy + ny * s), maxf(1.0, ceilf(2.0 * s)), maxf(1.0, ceilf(1.5 * s))), nc)
				ci.draw_rect(Rect2(floorf(ox + nx * s), floorf(oy + (ny - 3.6) * s), maxf(1.0, ceilf(0.9 * s)), maxf(1.0, ceilf(4.4 * s))), nc)
				ci.draw_rect(Rect2(floorf(ox + (nx + 0.8) * s), floorf(oy + (ny - 3.6) * s), maxf(1.0, ceilf(1.8 * s)), maxf(1.0, ceilf(0.9 * s))), nc)
				ci.draw_rect(Rect2(floorf(ox + (nx + 1.8) * s), floorf(oy + (ny - 2.7) * s), maxf(1.0, ceilf(0.9 * s)), maxf(1.0, ceilf(0.9 * s))), nc)
			var sx_arr: Array[float] = [9.0, 51.0, 21.0, 44.0, 5.0]
			var sy_arr: Array[float] = [9.0, 8.0, 4.0, 5.0, 32.0]
			for k: int in range(5):
				var fk: float = float(k)
				var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * 4.2 + fk * 1.9))
				var sc: Vector2 = Vector2(ox + sx_arr[k] * s, oy + sy_arr[k] * s)
				var star_sz: float = (4.8 + float(k % 2) * 2.2) * s
				SparkleFx.draw_star_glint(ci, sc, star_sz, Color(1.0, 0.88, 0.42, 0.95 * tw), k % 2 == 1)

		"larn_dragon_sparks":
			var fx_arr: Array[float] = [7.0, 52.0, 13.0, 49.0, 6.0, 54.0, 22.0]
			var fy_arr: Array[float] = [11.0, 10.0, 39.0, 42.0, 25.0, 26.0, 5.0]
			for i: int in range(7):
				var fi: float = float(i)
				var tw: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 3.0 + fi * 1.7))
				var px: float = fx_arr[i] + sin(clock * 1.2 + fi * 1.6) * 2.2
				var py: float = fy_arr[i] + cos(clock * 1.4 + fi * 1.3) * 2.4
				var pos: Vector2 = Vector2(ox + px * s, oy + py * s)
				if i % 2 == 0:
					SparkleFx.draw_snowflake(ci, pos, (5.5 + float(i % 3) * 1.1) * s, 0.92 * tw)
				else:
					SparkleFx.draw_star_glint(ci, pos, (5.2 + 1.4 * tw) * s, Color(0.68, 0.92, 1.0, 0.92 * tw), true)

		"swamp_dome_aura":
			var dome_c: Vector2 = Vector2(ox + 33.0 * s, oy + 31.0 * s)
			var pulse_d: float = 0.5 + 0.5 * sin(clock * 2.2)
			ci.draw_arc(dome_c, 26.5 * s, PI * 1.04, PI * 1.96, 28, Color(0.42, 0.95, 0.62, 0.22 + 0.10 * pulse_d), maxf(2.0, 1.6 * s))
			ci.draw_arc(dome_c, 25.0 * s, PI * 1.10, PI * 1.90, 24, Color(1.0, 0.89, 0.55, 0.34 + 0.14 * (1.0 - pulse_d)), maxf(1.0, 0.75 * s))
			ci.draw_arc(dome_c, 26.0 * s, PI * 0.78, PI * 1.04, 8, Color(0.48, 0.96, 0.65, 0.18 + 0.08 * pulse_d), maxf(1.0, 1.0 * s))
			ci.draw_arc(dome_c, 26.0 * s, -PI * 0.04, PI * 0.22, 8, Color(0.48, 0.96, 0.65, 0.18 + 0.08 * pulse_d), maxf(1.0, 1.0 * s))
			for i: int in range(6):
				var fi: float = float(i)
				var ang: float = clock * 0.85 + fi * TAU / 6.0
				var fx: float = 33.0 + cos(ang) * 24.0 + sin(clock * 2.2 + fi) * 1.5
				var fy: float = 29.0 + sin(ang) * 21.5 + cos(clock * 1.9 + fi) * 1.4
				var fp: Vector2 = Vector2(ox + fx * s, oy + fy * s)
				var tw: float = 0.42 + 0.58 * (0.5 + 0.5 * sin(clock * 3.5 + fi * 1.7))
				var c_glow: Color = Color("#7cf4a6") if i % 2 == 0 else Color("#ffe28c")
				SparkleFx.draw_star_glint(ci, fp, (4.2 + 1.8 * tw) * s, Color(c_glow.r, c_glow.g, c_glow.b, 0.92 * tw), false)

		"aurora_shimmer":
			var segs: int = 8
			for r_idx: int in range(2):
				var r_col: Color = Color("#64ecff") if r_idx == 0 else Color("#b2ffda")
				var base_y: float = 5.5 if r_idx == 0 else 9.5
				var thick: float = 4.2 if r_idx == 0 else 3.4
				var ph: float = 0.0 if r_idx == 0 else 1.7
				var base_a: float = 0.22 if r_idx == 0 else 0.17
				for k: int in range(segs):
					var t0: float = float(k) / float(segs)
					var t1: float = float(k + 1) / float(segs)
					var x0: float = ox + (2.0 + t0 * 55.0) * s
					var x1: float = ox + (2.0 + t1 * 55.0) * s
					var y0: float = oy + (base_y + sin(t0 * PI * 1.8 + clock * 1.6 + ph) * 2.5 - sin(t0 * PI) * 2.4) * s
					var y1: float = oy + (base_y + sin(t1 * PI * 1.8 + clock * 1.6 + ph) * 2.5 - sin(t1 * PI) * 2.4) * s
					var edge_a: float = sin((t0 + t1) * 0.5 * PI)
					var quad: PackedVector2Array = PackedVector2Array([
						Vector2(x0, y0),
						Vector2(x1, y1),
						Vector2(x1, y1 + thick * s),
						Vector2(x0, y0 + thick * s),
					])
					ci.draw_colored_polygon(quad, Color(r_col.r, r_col.g, r_col.b, base_a * edge_a))
					ci.draw_line(Vector2(x0, y0), Vector2(x1, y1), Color(r_col.r, r_col.g, r_col.b, 0.44 * edge_a), maxf(1.0, 0.55 * s))
			var st_x: Array[float] = [8.0, 52.0, 17.0, 44.0, 55.0]
			var st_y: Array[float] = [8.0, 7.0, 4.0, 12.0, 22.0]
			for i: int in range(5):
				var fi: float = float(i)
				var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * 3.4 + fi * 1.6))
				var sp: Vector2 = Vector2(ox + st_x[i] * s, oy + st_y[i] * s)
				var sc: Color = Color("#64ecff") if i % 2 == 0 else Color("#b2ffda")
				SparkleFx.draw_star_glint(ci, sp, (4.6 + float(i % 2) * 2.0) * s, Color(sc.r, sc.g, sc.b, 0.94 * tw), i % 2 == 1)

		"meadow_pollen":
			var mx_arr: Array[float] = [7.0, 14.0, 50.0, 54.0, 19.0]
			for i: int in range(5):
				var fi: float = float(i)
				var p: float = fmod(clock * 0.22 + fi * 0.2, 1.0)
				var fade: float = sin(p * PI)
				var mx: float = mx_arr[i] + sin(clock * 1.6 + fi * 1.9) * 2.8
				var my: float = 50.0 - p * 46.0
				var mp: Vector2 = Vector2(ox + mx * s, oy + my * s)
				var c: Color = Color("#ffe86b") if i % 2 == 0 else Color("#fff8b8")
				SparkleFx.draw_star_glint(ci, mp, (4.2 + 1.4 * fade) * s, Color(c.r, c.g, c.b, 0.92 * fade), false)
			var dy_base: Array[float] = [10.0, 22.0, 35.0, 15.0]
			for d: int in range(4):
				var fd: float = float(d)
				var p: float = fmod(clock * 0.17 + fd * 0.26, 1.0)
				var fade: float = sin(p * PI)
				var dx: float = 2.0 + p * 55.0
				var dy: float = dy_base[d] + sin(clock * 2.0 + fd * 1.7) * 3.5
				var tip: Vector2 = Vector2(ox + dx * s, oy + dy * s)
				var lw: float = maxf(1.0, 0.45 * s)
				var seed_end: Vector2 = tip + Vector2(-0.8 * s, 2.2 * s)
				ci.draw_line(tip, seed_end, Color(0.86, 0.74, 0.42, 0.78 * fade), lw)
				ci.draw_circle(seed_end, maxf(1.0, 0.45 * s), Color(0.78, 0.62, 0.28, 0.85 * fade))
				var puff_c: Color = Color(1.0, 0.99, 0.92, 0.88 * fade)
				ci.draw_line(tip, tip + Vector2(-1.6 * s, -1.2 * s), puff_c, lw)
				ci.draw_line(tip, tip + Vector2(0.2 * s, -1.8 * s), puff_c, lw)
				ci.draw_line(tip, tip + Vector2(1.8 * s, -1.0 * s), puff_c, lw)

		"marsh_fireflies":
			var hubs_x: Array[float] = [9.0, 50.0, 12.0, 51.0, 7.0, 47.0]
			var hubs_y: Array[float] = [13.0, 15.0, 39.0, 37.0, 26.0, 25.0]
			for i: int in range(6):
				var fi: float = float(i)
				var t: float = clock * (1.15 + float(i % 3) * 0.18) + fi * 1.25
				var fx: float = hubs_x[i] + sin(t) * 4.2
				var fy: float = hubs_y[i] + sin(2.0 * t) * 2.6
				var fp: Vector2 = Vector2(ox + fx * s, oy + fy * s)
				var pulse_f: float = 0.28 + 0.72 * (0.5 + 0.5 * sin(clock * 3.4 + fi * 1.85))
				var osz: float = (6.2 + 2.2 * pulse_f) * s
				ci.draw_texture_rect(SparkleFx.TEX_ORB, Rect2(fp - Vector2(osz * 0.5, osz * 0.5), Vector2(osz, osz)), false, Color(0.56, 0.98, 0.74, 0.82 * pulse_f))
				SparkleFx.draw_star_glint(ci, fp, (3.4 + 1.4 * pulse_f) * s, Color(0.88, 1.0, 0.62, 0.95 * pulse_f), false)

		_:
			var aura: Dictionary = get_aura_config(aura_id)
			if not aura.is_empty():
				var col1: Color = aura.get("primary", Color.WHITE)
				var col2: Color = aura.get("secondary", Color.WHITE)
				for i: int in range(6):
					var fi: float = float(i)
					var ax: float = 8.0 + fmod(fi * 9.5 + sin(clock * 1.4 + fi * 1.7) * 5.0, 44.0)
					var ay: float = 6.0 + fmod(fi * 7.8 + cos(clock * 1.6 + fi * 1.2) * 5.0, 40.0)
					var a: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 3.4 + fi * 2.1))
					var sc: Color = Color(col1.r, col1.g, col1.b, a) if i % 2 == 0 else Color(col2.r, col2.g, col2.b, a)
					_spark(ci, Vector2(ox + ax * s, oy + ay * s), maxf(1.0, s), sc)


static func draw_portrait_overlay(
	ci: CanvasItem,
	equipped: Dictionary,
	pixel_scale: float,
	x_offset_px: float,
	y_offset_px: float,
	clock: float
) -> void:
	var head_id: String = str(equipped.get("head", ""))
	var neck_id: String = str(equipped.get("neck", ""))
	var face_id: String = str(equipped.get("face", ""))
	var paws_id: String = str(equipped.get("paws", ""))
	var aura_id: String = str(equipped.get("aura", ""))

	var s: float = maxf(1.0, pixel_scale)
	var ox: float = x_offset_px * s
	var oy: float = y_offset_px

	# 1. Bespoke animated fairytale aura
	_draw_portrait_aura(ci, aura_id, ox, oy, s, clock)

	# 2. Seasonal Footwear (underneath long scarves/mantles so cloaks drape naturally)
	_draw_portrait_piece(ci, paws_id, ox, oy, s)

	# 3. Neckwear
	_draw_portrait_piece(ci, neck_id, ox, oy, s)

	# 4. Facewear
	if not face_id.is_empty():
		var face_mod: Color = Color.WHITE
		if face_id == "star_blush":
			face_mod = Color(1.0, 1.0, 1.0, 0.88 + 0.12 * sin(clock * 4.5))
		_draw_portrait_piece(ci, face_id, ox, oy, s, face_mod)

	# 5. Headwear
	_draw_portrait_piece(ci, head_id, ox, oy, s)


static func _draw_medallion_piece(
	ci: CanvasItem,
	item_id: String,
	origin: Vector2,
	sx: float,
	sy: float,
	modulate: Color = Color.WHITE
) -> void:
	if item_id.is_empty():
		return
	var tex: Texture2D = get_paperdoll_texture(item_id)
	if tex == null:
		return
	var dst: Rect2 = Rect2(
		origin.x - PAPERDOLL_PAD_L * sx,
		origin.y - PAPERDOLL_PAD_T * sy,
		PAPERDOLL_W * sx,
		PAPERDOLL_H * sy
	)
	ci.draw_texture_rect(tex, dst, false, modulate)


static func draw_medallion_overlay(
	ci: CanvasItem,
	center: Vector2,
	equipped: Dictionary,
	pulse: float
) -> void:
	var head_id: String = str(equipped.get("head", ""))
	var neck_id: String = str(equipped.get("neck", ""))
	var face_id: String = str(equipped.get("face", ""))
	var paws_id: String = str(equipped.get("paws", ""))
	var aura_id: String = str(equipped.get("aura", ""))

	var aura: Dictionary = get_aura_config(aura_id)
	if not aura.is_empty():
		var col1: Color = aura.get("primary", Color.WHITE)
		var col2: Color = aura.get("secondary", Color.WHITE)
		ci.draw_arc(center, 15.8 + 1.5 * sin(pulse * 4.5), 0.0, TAU, 24, Color(col1.r, col1.g, col1.b, 0.85), 1.8)
		for i: int in range(4):
			var ang: float = pulse * 2.2 + float(i) * PI * 0.5
			var sp: Vector2 = center + Vector2(cos(ang) * 18.0, sin(ang) * 18.0)
			_spark(ci, sp, 2.0 if i % 2 == 0 else 1.0, col2 if i % 2 == 0 else col1)

	# JournalModal draws the 59x54 portrait texture into Rect2(center - 11, 22x22) inside the ~28px medallion
	var origin: Vector2 = Vector2(center.x - 11.0, center.y - 11.0)
	var sx: float = 22.0 / PORTRAIT_BASE_W
	var sy: float = 22.0 / PORTRAIT_BASE_H

	_draw_medallion_piece(ci, paws_id, origin, sx, sy)
	_draw_medallion_piece(ci, neck_id, origin, sx, sy)
	if not face_id.is_empty():
		var face_mod: Color = Color.WHITE
		if face_id == "star_blush":
			face_mod = Color(1.0, 1.0, 1.0, 0.88 + 0.12 * sin(pulse * 4.5))
		_draw_medallion_piece(ci, face_id, origin, sx, sy, face_mod)
	_draw_medallion_piece(ci, head_id, origin, sx, sy)


static func draw_item_icon(ci: CanvasItem, item_id: String, box_size: Vector2, clock: float) -> void:
	if box_size.x <= 2.0 or box_size.y <= 2.0:
		return
	var c: Vector2 = box_size * 0.5
	var aura_cfg: Dictionary = get_aura_config(item_id)
	var is_aura: bool = not aura_cfg.is_empty()

	if is_aura:
		var ring_col: Color = aura_cfg.get("ring", Color(1.0, 1.0, 1.0, 0.35))
		var c1: Color = aura_cfg.get("primary", Color.WHITE)
		var c2: Color = aura_cfg.get("secondary", Color.WHITE)
		var halo_r: float = minf(box_size.x, box_size.y) * 0.42 + sin(clock * 2.4) * 1.0
		ci.draw_circle(c, halo_r, Color(ring_col.r, ring_col.g, ring_col.b, ring_col.a * 0.52))
		ci.draw_circle(c, halo_r * 0.72, Color(c1.r, c1.g, c1.b, 0.20))
		ci.draw_arc(c, halo_r, 0.0, TAU, 20, Color(c2.r, c2.g, c2.b, 0.36 + 0.14 * sin(clock * 3.0)), 1.2)

	var tex: Texture2D = get_item_texture(item_id)
	if tex != null:
		var tex_size: Vector2 = tex.get_size()
		if tex_size.x > 0.0 and tex_size.y > 0.0:
			var margin: float = 2.0
			var avail_w: float = maxf(4.0, box_size.x - margin * 2.0)
			var avail_h: float = maxf(4.0, box_size.y - margin * 2.0)
			var fit_scale: float = minf(avail_w / tex_size.x, avail_h / tex_size.y)
			if not is_aura:
				if fit_scale >= 2.0:
					fit_scale = minf(3.0, floorf(fit_scale))
				elif fit_scale >= 1.0 and fit_scale < 1.18:
					fit_scale = 1.0
			var draw_w: float = roundf(tex_size.x * fit_scale)
			var draw_h: float = roundf(tex_size.y * fit_scale)
			var float_y: float = (sin(clock * 2.4) * 1.2) if is_aura else 0.0
			var dst: Rect2 = Rect2(roundf(c.x - draw_w * 0.5), roundf(c.y - draw_h * 0.5 + float_y), draw_w, draw_h)
			ci.draw_texture_rect(tex, dst, false)
			return

	_spark(ci, c, 4.0, Color(0.75, 0.68, 0.54, 0.8))
