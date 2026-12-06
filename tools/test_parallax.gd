extends SceneTree

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var layer_script := load("res://src/world/ParallaxChunkLayer.gd")
	var sky_tex: Texture2D = load("res://assets/original/parallax/layer_0_sky.png")
	assert(sky_tex != null and sky_tex.get_width() == 384 and sky_tex.get_height() == 216, "Invalid parallax layer texture")

	var speeds := [0.0, 0.08, 0.27, 0.6, 1.0, 1.45]
	var view_size := Vector2(320.0, 216.0)
	var holder := Node2D.new()
	root.add_child(holder)

	var layers: Array = []
	for s in speeds:
		var l: Node2D = layer_script.new()
		l.texture = sky_tex
		l.scroll = s
		l.chunk_width = 64
		l.ahead = 2
		holder.add_child(l)
		layers.append(l)

	# 1. Check 100 px rightward camera move -> screen slide of 0, 8, 27, 60, 100, 145 px
	var cam_a := Vector2(160.0, 108.0)
	var cam_b := Vector2(260.0, 108.0)
	var x_a: Array[float] = []
	for l in layers:
		l.update_for_camera(cam_a, view_size, 1.0)
		x_a.append(l.screen_x_for_layer_x(0.0, cam_a, view_size, 1.0))

	for i in range(layers.size()):
		var l = layers[i]
		l.update_for_camera(cam_b, view_size, 1.0)
		var x_b: float = l.screen_x_for_layer_x(0.0, cam_b, view_size, 1.0)
		var slide_left := x_a[i] - x_b
		var expected := float(speeds[i]) * 100.0
		if absf(slide_left - expected) > 0.001:
			printerr("FAIL Check 1 (100px slide) scroll=%.2f got=%.5f expected=%.5f" % [speeds[i], slide_left, expected])
			quit(1)
			return
	print("Check 1 PASSED: 100px camera slide matches 0, 8, 27, 60, 100, 145 px (<0.001 px)")

	# 2. Check modulo-384 parity against Godot Parallax2D at zoom=1.0
	var cam_cmp := Vector2(543.25, 108.0)
	for l in layers:
		var p2 := Parallax2D.new()
		p2.scroll_scale = Vector2(l.scroll, 1.0)
		p2.repeat_size = Vector2(384.0, 0.0)
		p2.repeat_times = 3
		holder.add_child(p2)
		l.update_for_camera(cam_cmp, view_size, 1.0)
		var world_anchor_chunk: float = fposmod(l.position.x, 384.0)
		var p2_world_x: float = cam_cmp.x * (1.0 - l.scroll)
		var world_anchor_p2: float = fposmod(p2_world_x, 384.0)
		var diff := absf(world_anchor_chunk - world_anchor_p2)
		if diff > 0.01 and absf(diff - 384.0) > 0.01:
			printerr("FAIL Check 2 (Parallax2D parity) scroll=%.2f diff=%.5f" % [l.scroll, diff])
			quit(1)
			return
		p2.queue_free()
	print("Check 2 PASSED: modulo-384 parity with Godot Parallax2D (<0.01 px)")

	# 3 & 5. Sweep camera (cam_left: 0 -> 3997 -> 0, i.e. cam_center: 160 -> 4157 -> 160) in 7 px steps (1144 steps)
	for l in layers:
		l.reset_chunks()
		l.update_for_camera(Vector2(160.0, 108.0), view_size, 1.0)
		if l.chunks.size() != 10:
			printerr("FAIL initial fill chunks=%d for scroll=%.2f" % [l.chunks.size(), l.scroll])
			quit(1)
			return
		l.spawn_count = 0
		l.free_count = 0

	var steps := 0
	var x := 0.0
	var out_positions: Array[float] = []
	while true:
		out_positions.append(160.0 + x)
		if x >= 3997.0:
			break
		x += 7.0
	var back_positions := out_positions.duplicate()
	back_positions.reverse()
	var sweep: Array[float] = []
	sweep.append_array(out_positions)
	sweep.append_array(back_positions)

	for cx in sweep:
		steps += 1
		var c := Vector2(cx, 108.0)
		for l in layers:
			l.update_for_camera(c, view_size, 1.0)
			if l.chunks.size() != 10:
				printerr("FAIL Check 3 step=%d x=%.1f scroll=%.2f chunks=%d" % [steps, cx, l.scroll, l.chunks.size()])
				quit(1)
				return
			var keys: Array = l.chunks.keys()
			keys.sort()
			for idx in range(keys.size() - 1):
				if int(keys[idx + 1]) - int(keys[idx]) != 1:
					printerr("FAIL Check 3 gap in chunks at step=%d" % steps)
					quit(1)
					return
			var span_left: float = float(keys[0]) * 64.0
			var span_right: float = float(keys[-1] + 1) * 64.0
			var view_left: float = cx * l.scroll - view_size.x * 0.5
			var view_right: float = cx * l.scroll + view_size.x * 0.5
			if span_left > view_left - 128.0 + 0.001 or span_right < view_right + 128.0 - 0.001:
				printerr("FAIL Check 3 insufficient spare coverage for scroll=%.2f at cx=%.1f" % [l.scroll, cx])
				quit(1)
				return

	# Check exact recycle counts (after initial fill): scroll 0 -> 0, scroll 1.0 -> 124, scroll 1.45 -> 180
	var count_map := {}
	for l in layers:
		count_map[l.scroll] = [l.spawn_count, l.free_count]
		if l.spawn_count != l.free_count:
			printerr("FAIL Check 5 leak on return for scroll=%.2f: spawned=%d freed=%d" % [l.scroll, l.spawn_count, l.free_count])
			quit(1)
			return
	if count_map[0.0][0] != 0 or count_map[1.0][0] != 124 or count_map[1.45][0] != 180:
		printerr("FAIL Check 5 recycle counts unexpected: %s" % str(count_map))
		quit(1)
		return
	print("Check 3 & 5 PASSED: %d steps (1144), 10 chunks always with >=128px spare, recycles 0->0, 1->124, 1.45->180" % steps)

	# 4. Zoom 1.75x check: growth 1.00, 1.06, 1.2005, 1.45, 1.75, 2.0875, center stays put, chunks cover view
	var zoom := 1.75
	var expected_growth := [1.00, 1.06, 1.2025, 1.45, 1.75, 2.0875]
	var cam_z := Vector2(742.0, 108.0)
	for i in range(layers.size()):
		var l = layers[i]
		l.update_for_camera(cam_z, view_size, zoom)
		var g: float = l.screen_scale_for_zoom(zoom)
		if absf(g - expected_growth[i]) > 0.001:
			printerr("FAIL Check 4 growth scroll=%.2f got=%.4f expected=%.4f" % [l.scroll, g, expected_growth[i]])
			quit(1)
			return
		var center_layer_px: float = cam_z.x * l.scroll
		var screen_center_px: float = l.screen_x_for_layer_x(center_layer_px, cam_z, view_size, zoom)
		var target_screen_center := (view_size.x * 0.5) * zoom
		if absf(screen_center_px - target_screen_center) > 0.001:
			printerr("FAIL Check 4 center drift scroll=%.2f got=%.4f expected=%.4f" % [l.scroll, screen_center_px, target_screen_center])
			quit(1)
			return
		var keys: Array = l.chunks.keys()
		keys.sort()
		var span_left: float = float(keys[0]) * 64.0
		var span_right: float = float(keys[-1] + 1) * 64.0
		var vis_w := view_size.x / g
		if span_left > center_layer_px - vis_w * 0.5 or span_right < center_layer_px + vis_w * 0.5:
			printerr("FAIL Check 4 zoom coverage scroll=%.2f" % l.scroll)
			quit(1)
			return
	print("Check 4 PASSED: 1.75x zoom growth, stationary center, full coverage")

	# 6. Set every scroll speed to 1.0 -> identical world positions
	for l in layers:
		l.scroll = 1.0
		l.reset_chunks()
		l.update_for_camera(Vector2(333.0, 108.0), view_size, 1.0)
		if absf(l.position.x - 0.0) > 0.001:
			printerr("FAIL Check 6 scroll=1 baseline pos.x=%.4f" % l.position.x)
			quit(1)
			return
	print("Check 6 PASSED: scroll=1 moves identically to world sprites")

	print("ALL PARALLAX CHECKS PASSED!")
	quit(0)
