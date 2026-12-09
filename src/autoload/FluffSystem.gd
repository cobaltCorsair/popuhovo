extends Node

## Tracks fluffiness <-> Trepuh state, core Popushok needs (hunger/groom/cleanliness),
## 3-fruits rule, inventory, and balanced Golden Crown progression.

const TREPUH_THRESHOLD := 35
const CRITICAL_TREPUH_THRESHOLD := 10
const NEED_LOW_THRESHOLD := 25
const GOLD_CROWN_THRESHOLD := 85
const FLIGHT_CROWN_THRESHOLD := 40
const STORY_BERRY_GOAL := 3

var fluffiness: int = 85
var fruit_streak: int = 0
var crown_progress: int = 5
var hunger: float = 85.0
var groom: float = 85.0
var cleanliness: float = 90.0
var energy: float = 95.0
var inventory: Dictionary = {}  # item_id -> count
var washed_npcs: Array[String] = []
var awarded_crown_milestones: Array[String] = []
var well_rested_timer: float = 0.0
var flight_unlocked: bool = true
var intro_seen: bool = false
var story_stage: int = 0  # 0=leave_nursery, 1=gather_berries, 2=find_snezhinka, 3=escort_snezhinka, 4=snezhinka_at_gnezdyuh
var story_arc: int = 1  # 1=tutorial, 2=crystal_shore, 3=bramble_thicket, 4=magic_marshes, 5=all_complete
var completed_arcs: Array[int] = []
var arc_flags: Dictionary = {}
var seen_cutscenes: Array[String] = []
var poetry_quest_stage: int = 0  # 0=none, 1=asked_by_blueberry, 2=got_poem_from_strawberry, 3=healer_confessed, 4=strawberry_forgave, 5=complete
var poetry_clues: Array[String] = []
var healer_washed: bool = false
var snowflake_quest_stage: int = 0  # 0=none, 1=stolen_seek_bramble, 2=recovered_return_to_snezhinka, 3=complete
var story_berries_gathered: int = 0
var trepuh_leading_to_bath: bool = false

var _was_trepuh: bool = false
var _ui_modal_open: bool = false
var _dialogue_open: bool = false
var _rested_broadcast_accum: float = 0.0
var _needs_broadcast_accum: float = 0.0
var _fluff_drift_accum: float = 0.0
var _nap_fluff_accum: float = 0.0
var _tarnish_accum: float = 0.0
var _collapse_accum: float = 0.0
var _care_crown_accum: float = 0.0
var _groom_cooldown: float = 0.0
var _warn_hunger_cd: float = 0.0
var _warn_groom_cd: float = 0.0
var _warn_clean_cd: float = 0.0
var _warn_energy_cd: float = 0.0


func _ready() -> void:
	EventBus.ui_modal_changed.connect(func(b: bool) -> void: _ui_modal_open = b)
	EventBus.dialogue_requested.connect(func(_id: String, _npc: Node) -> void: _dialogue_open = true)
	EventBus.dialogue_closed.connect(func() -> void: _dialogue_open = false)
	_broadcast()


func _process(delta: float) -> void:
	_groom_cooldown = maxf(0.0, _groom_cooldown - delta)
	_warn_hunger_cd = maxf(0.0, _warn_hunger_cd - delta)
	_warn_groom_cd = maxf(0.0, _warn_groom_cd - delta)
	_warn_clean_cd = maxf(0.0, _warn_clean_cd - delta)
	_warn_energy_cd = maxf(0.0, _warn_energy_cd - delta)

	if well_rested_timer > 0.0:
		well_rested_timer = maxf(0.0, well_rested_timer - delta)
		_rested_broadcast_accum += delta
		if well_rested_timer <= 0.0 or _rested_broadcast_accum >= 0.5:
			_rested_broadcast_accum = 0.0
			EventBus.well_rested_changed.emit(well_rested_timer > 0.0, well_rested_timer)

	if _ui_modal_open or _dialogue_open:
		return
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return

	var rest_mult := 0.65 if is_well_rested() else 1.0
	var in_bramble := root != null and root.get_node_or_null("Main/BrambleThicketScene") != null
	var in_marsh := root != null and root.get_node_or_null("Main/MagicMarshesScene") != null
	var is_flying := false
	var is_moving := false
	var is_sleeping_now := false
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is Node2D and (p as Node2D).is_visible_in_tree():
			is_flying = bool(p.get("is_flying"))
			is_sleeping_now = bool(p.get("is_napping")) or bool(p.get("is_in_bed"))
			if p is CharacterBody2D and (p as CharacterBody2D).velocity.length() > 5.0:
				is_moving = true
			break

	hunger = maxf(0.0, hunger - 0.42 * rest_mult * (1.22 if is_flying else 1.0) * delta)
	groom = maxf(0.0, groom - 0.35 * rest_mult * (1.35 if in_bramble else 1.0) * delta)
	var clean_mult := 1.45 if in_bramble else (1.25 if in_marsh else 1.0)
	cleanliness = maxf(0.0, cleanliness - 0.28 * rest_mult * clean_mult * delta)
	if not is_sleeping_now:
		var e_rate := 0.85 if is_flying else (0.36 if is_moving else 0.16)
		energy = maxf(0.0, energy - e_rate * rest_mult * delta)

	if hunger < float(NEED_LOW_THRESHOLD) and _warn_hunger_cd <= 0.0:
		_warn_hunger_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_HUNGRY"))
	elif groom < float(NEED_LOW_THRESHOLD) and _warn_groom_cd <= 0.0:
		_warn_groom_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_GROOM"))
	elif cleanliness < float(NEED_LOW_THRESHOLD) and _warn_clean_cd <= 0.0:
		_warn_clean_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_DIRTY"))
	elif energy < float(NEED_LOW_THRESHOLD) and not is_sleeping_now and _warn_energy_cd <= 0.0:
		_warn_energy_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_SLEEP"))

	# Drive overall fluffiness from how well needs are maintained
	var neglected_count := 0
	var zero_count := 0
	for val in [hunger, groom, cleanliness, energy]:
		if val < float(NEED_LOW_THRESHOLD):
			neglected_count += 1
		if val <= 1.0:
			zero_count += 1

	if neglected_count > 0:
		_fluff_drift_accum += delta * float(neglected_count + zero_count)
		if _fluff_drift_accum >= 3.5:
			var steps := int(floor(_fluff_drift_accum / 3.5))
			_fluff_drift_accum -= float(steps) * 3.5
			change_fluffiness(-steps)
	elif hunger >= 55.0 and groom >= 55.0 and cleanliness >= 55.0 and energy >= 55.0 and fluffiness < 100:
		_fluff_drift_accum += delta
		if _fluff_drift_accum >= 7.0:
			_fluff_drift_accum -= 7.0
			change_fluffiness(1)
	else:
		_fluff_drift_accum = 0.0

	# Deep Trepuh crisis: tarnish crown & collapse if fluffiness hits 0%
	if is_critical_trepuh():
		_tarnish_accum += delta
		if _tarnish_accum >= 12.0:
			_tarnish_accum -= 12.0
			if crown_progress > 0:
				add_crown_progress(-1)
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_CROWN_TARNISH"))
		if fluffiness <= 0:
			_collapse_accum += delta
			if _collapse_accum >= 10.0:
				_trigger_trepuh_collapse()
		else:
			_collapse_accum = maxf(0.0, _collapse_accum - delta)
	else:
		_tarnish_accum = 0.0
		_collapse_accum = 0.0

	# Reward diligent daily care slowly over time
	if hunger >= 75.0 and groom >= 75.0 and cleanliness >= 75.0 and energy >= 75.0 and fluffiness >= 75:
		_care_crown_accum += delta
		if _care_crown_accum >= 60.0:
			_care_crown_accum -= 60.0
			add_crown_progress(1)
	else:
		_care_crown_accum = maxf(0.0, _care_crown_accum - delta * 0.5)

	_needs_broadcast_accum += delta
	if _needs_broadcast_accum >= 0.5:
		_needs_broadcast_accum = 0.0
		_emit_needs()


func _trigger_trepuh_collapse() -> void:
	_collapse_accum = 0.0
	_tarnish_accum = 0.0
	_fluff_drift_accum = 0.0
	fruit_streak = 0
	if crown_progress > 0:
		add_crown_progress(-5)
	fluffiness = 45
	hunger = 52.0
	groom = 52.0
	cleanliness = 58.0
	energy = 55.0
	_was_trepuh = is_trepuh_state()
	EventBus.fluffiness_changed.emit(fluffiness, _was_trepuh)
	_emit_needs()
	EventBus.trepuh_collapse_triggered.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_COLLAPSE"))


func _emit_needs() -> void:
	EventBus.needs_changed.emit(int(round(hunger)), int(round(groom)), int(round(cleanliness)), int(round(energy)))


func is_sleepy() -> bool:
	return energy < float(NEED_LOW_THRESHOLD)


func is_exhausted() -> bool:
	return energy <= 10.0


func restore_energy(delta: float) -> void:
	energy = clampf(energy + delta, 0.0, 100.0)
	_emit_needs()


func apply_moss_nap_tick(delta: float, on_soft_moss: bool) -> void:
	var gain := (24.0 if on_soft_moss else 14.0) * delta
	energy = clampf(energy + gain, 0.0, 100.0)
	_nap_fluff_accum += delta * (4.0 if on_soft_moss else 2.0)
	if _nap_fluff_accum >= 1.0:
		var steps := int(floor(_nap_fluff_accum))
		_nap_fluff_accum -= float(steps)
		change_fluffiness(steps)


func finish_moss_nap(on_soft_moss: bool, damp_zone: bool) -> void:
	_nap_fluff_accum = 0.0
	if on_soft_moss:
		if energy >= 80.0:
			well_rested_timer = maxf(well_rested_timer, 75.0)
			EventBus.well_rested_changed.emit(true, well_rested_timer)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NAP_MOSS_DONE"))
	else:
		if damp_zone:
			cleanliness = maxf(0.0, cleanliness - 6.0)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NAP_GROUND_DONE"))
	_emit_needs()


func apply_thorn_nap_fail() -> void:
	cleanliness = maxf(0.0, cleanliness - 12.0)
	change_fluffiness(-10)
	_emit_needs()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLEEP_THORNS"))


func is_well_rested() -> bool:
	return well_rested_timer > 0.0


func apply_sleep_rest() -> void:
	fruit_streak = 0
	groom = 100.0
	cleanliness = clampf(cleanliness + 25.0, 0.0, 100.0)
	hunger = maxf(hunger, 45.0)
	energy = 100.0
	change_fluffiness(100 - fluffiness)
	well_rested_timer = 150.0
	_rested_broadcast_accum = 0.0
	_emit_needs()
	award_crown_milestone("first_sleep", 2)
	EventBus.well_rested_changed.emit(true, well_rested_timer)


func is_trepuh_state() -> bool:
	return fluffiness < TREPUH_THRESHOLD


func is_critical_trepuh() -> bool:
	return fluffiness <= CRITICAL_TREPUH_THRESHOLD


func is_gold_crown() -> bool:
	return crown_progress >= GOLD_CROWN_THRESHOLD


func restore_hunger(delta: float) -> void:
	hunger = clampf(hunger + delta, 0.0, 100.0)
	_emit_needs()


func restore_groom(delta: float) -> void:
	groom = clampf(groom + delta, 0.0, 100.0)
	_emit_needs()


func restore_cleanliness(delta: float) -> void:
	cleanliness = clampf(cleanliness + delta, 0.0, 100.0)
	_emit_needs()


func perform_self_groom() -> bool:
	if _groom_cooldown > 0.0:
		return false
	_groom_cooldown = 3.0
	if is_trepuh_state():
		restore_groom(14.0)
		change_fluffiness(4)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GROOM_NEED_BATH"))
	else:
		restore_groom(34.0)
		change_fluffiness(10)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GROOM_SELF"))
	mark_arc_flag("arc1_groomed")
	return true


func award_crown_milestone(milestone_id: String, delta: int) -> bool:
	if awarded_crown_milestones.has(milestone_id):
		return false
	awarded_crown_milestones.append(milestone_id)
	add_crown_progress(delta)
	return true


func get_total_berries() -> int:
	var total := 0
	for k in inventory.keys():
		total += int(inventory[k])
	return total


func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	var item_def := DataRegistry.get_item(item_id)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
	EventBus.item_collected.emit(item_id, amount)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_PICKED") % item_name)
	if story_stage <= 1 and amount > 0:
		story_berries_gathered = mini(STORY_BERRY_GOAL, story_berries_gathered + amount)
		if story_stage == 1 and story_berries_gathered >= STORY_BERRY_GOAL:
			story_stage = 2
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)


func set_story_stage(new_stage: int) -> void:
	if new_stage > story_stage:
		story_stage = new_stage
		if story_stage == 1 and story_berries_gathered >= STORY_BERRY_GOAL:
			story_stage = 2
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)


func set_trepuh_leading_to_bath(active: bool) -> void:
	if trepuh_leading_to_bath == active:
		return
	trepuh_leading_to_bath = active
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)


func is_snezhinka_rescued() -> bool:
	return story_stage >= 3 or washed_npcs.has("Npc_wild_trepuh") or washed_npcs.has("wild_trepuh")


func is_snezhinka_with_gnezdyuh() -> bool:
	return story_stage >= 4


func complete_snezhinka_escort() -> void:
	if story_stage >= 4:
		return
	story_stage = 4
	award_crown_milestone("snezhinka_escort", 7)
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNEZHINKA_SAFE"))
	_complete_arc(1, "arc1_complete", 5, 2)


func has_arc_flag(flag: String) -> bool:
	return bool(arc_flags.get(flag, false))


func is_arc_completed(arc_num: int) -> bool:
	return completed_arcs.has(arc_num) or story_arc > arc_num


func is_gate_unlocked(required_arc: int) -> bool:
	return story_arc >= required_arc


func mark_arc_flag(flag: String) -> void:
	if bool(arc_flags.get(flag, false)):
		return
	arc_flags[flag] = true
	if story_arc == 2 and has_arc_flag("arc2_mint_talked") and has_arc_flag("arc2_crystal_chimed"):
		_complete_arc(2, "arc2_complete", 8, 3)
	elif story_arc == 3 and has_arc_flag("arc3_trepuh_talked") and has_arc_flag("arc3_shrine_rung"):
		_complete_arc(3, "arc3_complete", 8, 4)
	elif story_arc == 4 and has_arc_flag("arc4_keeper_talked") and has_arc_flag("arc4_willow_lit"):
		_complete_arc(4, "arc4_complete", 12, 5)
	else:
		EventBus.story_arc_changed.emit(story_arc, 0)


func _complete_arc(arc_num: int, milestone_id: String, crown_bonus: int, next_arc: int) -> void:
	if not completed_arcs.has(arc_num):
		completed_arcs.append(arc_num)
	award_crown_milestone(milestone_id, crown_bonus)
	if story_arc < next_arc:
		story_arc = next_arc
	EventBus.story_arc_changed.emit(story_arc, arc_num)


func mark_cutscene_seen(cutscene_id: String) -> void:
	if not seen_cutscenes.has(cutscene_id):
		seen_cutscenes.append(cutscene_id)


func is_snezhinka_missing_snowflake() -> bool:
	return snowflake_quest_stage == 1 or snowflake_quest_stage == 2


func advance_poetry_quest(new_stage: int, clue_id: String = "") -> void:
	var changed := false
	if not clue_id.is_empty() and not poetry_clues.has(clue_id):
		poetry_clues.append(clue_id)
		changed = true
	if new_stage > poetry_quest_stage:
		poetry_quest_stage = new_stage
		changed = true
		if poetry_quest_stage == 5:
			award_crown_milestone("quest_poetry_solved", 6)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_POETRY_SOLVED"))
	if changed:
		EventBus.side_quest_changed.emit("poetry", poetry_quest_stage)


func wash_healer_trepuh() -> void:
	if healer_washed:
		return
	healer_washed = true
	award_crown_milestone("wash_healer_takashi", 4)
	EventBus.side_quest_changed.emit("healer", 1)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_HEALER_WASHED"))


func advance_snowflake_quest(new_stage: int) -> void:
	if new_stage <= snowflake_quest_stage:
		return
	snowflake_quest_stage = new_stage
	if snowflake_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNOWFLAKE_FOUND"))
	elif snowflake_quest_stage == 3:
		award_crown_milestone("quest_snowflake_returned", 6)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNOWFLAKE_RETURNED"))
	EventBus.side_quest_changed.emit("snowflake", snowflake_quest_stage)


func share_one_berry() -> String:
	var ordered := ["strawberry", "cloudberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea"]
	for item_id in ordered:
		if int(inventory.get(item_id, 0)) > 0:
			inventory[item_id] = int(inventory[item_id]) - 1
			EventBus.item_collected.emit(item_id, 0)
			return item_id
	for k in inventory.keys():
		var iid := str(k)
		if int(inventory.get(iid, 0)) > 0:
			inventory[iid] = int(inventory[iid]) - 1
			EventBus.item_collected.emit(iid, 0)
			return iid
	return ""


func eat_first_berry() -> void:
	var ordered := ["cloudberry", "strawberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea"]
	for item_id in ordered:
		if int(inventory.get(item_id, 0)) > 0:
			eat_item(item_id)
			return
	for item_id in DataRegistry.items.keys():
		if int(inventory.get(str(item_id), 0)) > 0:
			eat_item(str(item_id))
			return
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_BERRIES"))


func eat_item(item_id: String) -> void:
	if int(inventory.get(item_id, 0)) <= 0:
		return
	inventory[item_id] = int(inventory[item_id]) - 1
	var item_def := DataRegistry.get_item(item_id)
	var is_fruit := bool(item_def.get("is_fruit", false))

	if is_fruit:
		fruit_streak += 1
	else:
		fruit_streak = 0

	if fruit_streak >= 3:
		if is_well_rested():
			fruit_streak = 0
			restore_hunger(20.0)
			change_fluffiness(10)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_RESTED_TUMMY_SAFE"))
		else:
			# Canon rule: 3 fruits in a row -> tummy ache + fluffiness dip
			restore_hunger(8.0)
			change_fluffiness(-30)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_TUMMY_ACHE"))
	else:
		restore_hunger(26.0 if is_fruit else 14.0)
		restore_energy(6.0 if is_fruit else 3.0)
		var delta := int(item_def.get("fluff_delta", 10))
		if is_well_rested() and delta > 0:
			delta = int(round(float(delta) * 1.5))
		change_fluffiness(delta)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_BERRY" if is_fruit else "TOAST_ATE_PEA"))

	EventBus.item_eaten.emit(item_id)


func wash_self() -> void:
	fruit_streak = 0
	cleanliness = 100.0
	groom = maxf(groom, 85.0)
	_emit_needs()
	change_fluffiness(100 - fluffiness)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_WASHED_SELF"))


func wash_wild_trepuh(npc_id: String) -> void:
	trepuh_leading_to_bath = false
	if not washed_npcs.has(npc_id):
		washed_npcs.append(npc_id)
		award_crown_milestone("wash_trepuh_" + npc_id, 8)
	if story_stage < 3:
		story_stage = 3
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	elif story_stage >= 3:
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.trepuh_washed.emit(npc_id)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_WASHED"))


func add_crown_progress(delta: int) -> void:
	crown_progress = clampi(crown_progress + delta, 0, 100)
	EventBus.crown_changed.emit(crown_progress, is_gold_crown())
	if not flight_unlocked and crown_progress >= FLIGHT_CROWN_THRESHOLD:
		unlock_flight(true)


func unlock_flight(show_celebration: bool = true) -> void:
	if flight_unlocked:
		return
	flight_unlocked = true
	EventBus.flight_unlocked.emit()
	if show_celebration:
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FLIGHT_UNLOCKED"))


func change_fluffiness(delta: int) -> void:
	fluffiness = clampi(fluffiness + delta, 0, 100)
	var now_trepuh := is_trepuh_state()
	if now_trepuh and not _was_trepuh:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_STATE"))
	_was_trepuh = now_trepuh
	EventBus.fluffiness_changed.emit(fluffiness, now_trepuh)


func reset_for_new_game() -> void:
	fluffiness = 85
	fruit_streak = 0
	crown_progress = 5
	hunger = 85.0
	groom = 85.0
	cleanliness = 90.0
	energy = 95.0
	inventory.clear()
	washed_npcs.clear()
	awarded_crown_milestones.clear()
	well_rested_timer = 0.0
	flight_unlocked = true
	intro_seen = false
	story_stage = 0
	story_arc = 1
	completed_arcs.clear()
	arc_flags.clear()
	seen_cutscenes.clear()
	poetry_quest_stage = 0
	poetry_clues.clear()
	healer_washed = false
	snowflake_quest_stage = 0
	story_berries_gathered = 0
	trepuh_leading_to_bath = false
	_was_trepuh = false
	_rested_broadcast_accum = 0.0
	_needs_broadcast_accum = 0.0
	_fluff_drift_accum = 0.0
	_nap_fluff_accum = 0.0
	_tarnish_accum = 0.0
	_collapse_accum = 0.0
	_care_crown_accum = 0.0
	_groom_cooldown = 0.0
	_warn_hunger_cd = 0.0
	_warn_groom_cd = 0.0
	_warn_clean_cd = 0.0
	_warn_energy_cd = 0.0
	TimeSystem.manual_night_override = false
	TimeSystem.hour_48 = 9.0
	TimeSystem._emit_update()
	_broadcast()
	EventBus.flight_mode_changed.emit(false)


func _broadcast() -> void:
	EventBus.fluffiness_changed.emit(fluffiness, is_trepuh_state())
	EventBus.crown_changed.emit(crown_progress, is_gold_crown())
	EventBus.well_rested_changed.emit(is_well_rested(), well_rested_timer)
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.story_arc_changed.emit(story_arc, 0)
	EventBus.side_quest_changed.emit("poetry", poetry_quest_stage)
	EventBus.side_quest_changed.emit("snowflake", snowflake_quest_stage)
	_emit_needs()


func export_state() -> Dictionary:
	return {
		"fluffiness": fluffiness,
		"fruit_streak": fruit_streak,
		"crown_progress": crown_progress,
		"hunger": hunger,
		"groom": groom,
		"cleanliness": cleanliness,
		"energy": energy,
		"inventory": inventory.duplicate(),
		"washed_npcs": washed_npcs.duplicate(),
		"awarded_crown_milestones": awarded_crown_milestones.duplicate(),
		"well_rested_timer": well_rested_timer,
		"flight_unlocked": flight_unlocked,
		"intro_seen": intro_seen,
		"story_stage": story_stage,
		"story_arc": story_arc,
		"completed_arcs": completed_arcs.duplicate(),
		"arc_flags": arc_flags.duplicate(),
		"seen_cutscenes": seen_cutscenes.duplicate(),
		"poetry_quest_stage": poetry_quest_stage,
		"poetry_clues": poetry_clues.duplicate(),
		"healer_washed": healer_washed,
		"snowflake_quest_stage": snowflake_quest_stage,
		"story_berries_gathered": story_berries_gathered,
		"trepuh_leading_to_bath": trepuh_leading_to_bath,
	}


func import_state(data: Dictionary) -> void:
	fluffiness = int(data.get("fluffiness", 85))
	fruit_streak = int(data.get("fruit_streak", 0))
	crown_progress = int(data.get("crown_progress", 5))
	hunger = clampf(float(data.get("hunger", 85.0)), 0.0, 100.0)
	groom = clampf(float(data.get("groom", 85.0)), 0.0, 100.0)
	cleanliness = clampf(float(data.get("cleanliness", 90.0)), 0.0, 100.0)
	energy = clampf(float(data.get("energy", 95.0)), 0.0, 100.0)
	inventory = data.get("inventory", {}).duplicate()
	washed_npcs.clear()
	for id_val in data.get("washed_npcs", []):
		washed_npcs.append(str(id_val))
	awarded_crown_milestones.clear()
	for m_val in data.get("awarded_crown_milestones", []):
		awarded_crown_milestones.append(str(m_val))
	well_rested_timer = maxf(0.0, float(data.get("well_rested_timer", 0.0)))
	flight_unlocked = bool(data.get("flight_unlocked", true))
	intro_seen = bool(data.get("intro_seen", true))
	story_stage = int(data.get("story_stage", 3 if washed_npcs.size() > 0 else 1))
	story_berries_gathered = int(data.get("story_berries_gathered", 0))
	completed_arcs.clear()
	for a_val in data.get("completed_arcs", []):
		completed_arcs.append(int(a_val))
	arc_flags = data.get("arc_flags", {}).duplicate()
	seen_cutscenes.clear()
	for c_val in data.get("seen_cutscenes", []):
		seen_cutscenes.append(str(c_val))
	poetry_quest_stage = int(data.get("poetry_quest_stage", 0))
	poetry_clues.clear()
	for p_val in data.get("poetry_clues", []):
		poetry_clues.append(str(p_val))
	healer_washed = bool(data.get("healer_washed", false))
	snowflake_quest_stage = int(data.get("snowflake_quest_stage", 0))
	if data.has("story_arc"):
		story_arc = int(data.get("story_arc", 1))
	else:
		# Backward-compatible migration for existing saves
		story_arc = 2 if story_stage >= 4 else 1
		if story_stage >= 4 and not completed_arcs.has(1):
			completed_arcs.append(1)
	if awarded_crown_milestones.has("crystal_chime"):
		arc_flags["arc2_crystal_chimed"] = true
	if awarded_crown_milestones.has("bramble_shrine"):
		arc_flags["arc3_shrine_rung"] = true
	if awarded_crown_milestones.has("marsh_heart"):
		arc_flags["arc4_willow_lit"] = true
	trepuh_leading_to_bath = bool(data.get("trepuh_leading_to_bath", false)) and not is_snezhinka_rescued()
	_was_trepuh = is_trepuh_state()
	_fluff_drift_accum = 0.0
	_tarnish_accum = 0.0
	_collapse_accum = 0.0
	_care_crown_accum = 0.0
	_broadcast()
