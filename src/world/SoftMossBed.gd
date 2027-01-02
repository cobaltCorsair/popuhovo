class_name SoftMossBed
extends Node2D

## Plush outdoor woodland moss cushion where Popushok can curl up and nap [E].

const MOSS_SPRITE := "res://assets/placeholder/glade_nest/village/prop_soft_moss_bed.png"


func _ready() -> void:
	add_to_group("soft_moss_beds")

	var spr := Sprite2D.new()
	spr.texture = load(MOSS_SPRITE)
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.z_index = -10
	spr.position = Vector2(0.0, -4.0)
	add_child(spr)

	var glints := CPUParticles2D.new()
	glints.position = Vector2(0.0, -6.0)
	glints.z_index = -5
	glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	glints.emission_sphere_radius = 14.0
	glints.amount = 4
	glints.lifetime = 1.8
	glints.gravity = Vector2(0.0, -4.0)
	glints.scale_amount_min = 0.8
	glints.scale_amount_max = 1.3
	glints.color = Color(0.84, 1.0, 0.72, 0.72)
	SparkleFx.style(glints, "glint")
	glints.emitting = true
	add_child(glints)

	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var col := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 20.0
	col.shape = sh
	area.add_child(col)
	add_child(area)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_MOSS_BED")


func interact(p: Node) -> void:
	if p != null and p.has_method("start_outdoor_nap"):
		AudioSystem.play_nest_blanket()
		p.start_outdoor_nap(global_position + Vector2(0.0, -2.0), true)
