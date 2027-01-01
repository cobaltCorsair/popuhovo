class_name QuestBeacon
extends Node2D

## Subtle pulsing quest marker (and optional floating caption) anchored above story shrines and gates.

var label_text: String = ""
var base_y: float = -70.0
var hide_when_flag: String = ""
var require_flag: String = ""
var hide_when_met: String = ""
var hide_when_item: String = ""
var require_arc2_intro: bool = false
var only_when_arc: int = -1
var fill_color: Color = Color(0.58, 1.0, 0.82, 0.96)
var glow_color: Color = Color(1.0, 0.90, 0.44, 0.42)
var label_color: Color = Color(0.84, 1.0, 0.88)

var _pulse: float = 0.0


func _ready() -> void:
	position = Vector2(0.0, base_y)
	z_index = 18
	if not label_text.is_empty():
		var lbl := PopuhovoTheme.make_label(label_text, 9, label_color, HORIZONTAL_ALIGNMENT_CENTER, false)
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.add_theme_color_override("font_outline_color", Color(0.06, 0.12, 0.08, 0.96))
		lbl.position = Vector2(-72.0, -20.0)
		lbl.custom_minimum_size = Vector2(144.0, 14.0)
		lbl.size = Vector2(144.0, 14.0)
		lbl.grow_horizontal = Control.GROW_DIRECTION_BOTH
		add_child(lbl)
	sync_visibility()


func sync_visibility() -> void:
	var flag_ok := hide_when_flag.is_empty() or not FluffSystem.has_arc_flag(hide_when_flag)
	var req_ok := require_flag.is_empty() or FluffSystem.has_arc_flag(require_flag)
	var met_ok := hide_when_met.is_empty() or not FluffSystem.is_villager_met(hide_when_met)
	var item_ok := hide_when_item.is_empty() or FluffSystem.get_item_count(hide_when_item) < 1
	var intro_ok := (not require_arc2_intro) or FluffSystem.is_arc2_intro_complete()
	var arc_ok := only_when_arc < 0 or FluffSystem.story_arc == only_when_arc
	visible = flag_ok and req_ok and met_ok and item_ok and intro_ok and arc_ok


func _process(delta: float) -> void:
	sync_visibility()
	if not visible:
		return
	_pulse += delta
	position.y = base_y + sin(_pulse * 3.4) * 2.5
	queue_redraw()


func _draw() -> void:
	var pulse_t: float = 0.5 + 0.5 * sin(_pulse * 4.0)
	var glow_sz := 14.0 + pulse_t * 5.0
	SparkleFx.draw_star_glint(self, Vector2.ZERO, glow_sz, Color(glow_color.r, glow_color.g, glow_color.b, 0.72 + 0.24 * pulse_t), true)
	var outer := PackedVector2Array([
		Vector2(0.0, -4.5), Vector2(4.0, 0.0), Vector2(0.0, 4.5), Vector2(-4.0, 0.0)
	])
	draw_colored_polygon(outer, Color("#173626"))
	var inner := PackedVector2Array([
		Vector2(0.0, -3.0), Vector2(2.6, 0.0), Vector2(0.0, 3.0), Vector2(-2.6, 0.0)
	])
	draw_colored_polygon(inner, fill_color)
