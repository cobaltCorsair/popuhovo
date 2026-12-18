extends Node

## Tracks fluffiness <-> Trepuh state, core Popushok needs (hunger/groom/cleanliness),
## 3-fruits rule, inventory, and balanced Golden Crown progression.

const TREPUH_THRESHOLD := 35
const CRITICAL_TREPUH_THRESHOLD := 10
const NEED_LOW_THRESHOLD := 25
const GOLD_CROWN_THRESHOLD := 85
const FLIGHT_CROWN_THRESHOLD := 40
const STORY_BERRY_GOAL := 3
const WILD_TREPUH_SPECIES: Array[String] = [
	"bramble_trepuh", "plum_trepuh", "pine_trepuh", "grove_trepuh", "sleepy_trepuh",
	"bog_trepuh", "bog_berry_trepuh",
]
const CARE_ITEMS: Array[String] = ["silk_shampoo", "mint_balm", "fluff_comb"]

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
var story_arc: int = 1  # 1=tutorial, 2=crystal_shore, 3=bramble_thicket, 4=magic_marshes, 5=snow_peaks, 6=dragon_castle, 7=all_complete
var completed_arcs: Array[int] = []
var arc_flags: Dictionary = {}
var seen_cutscenes: Array[String] = []
var poetry_quest_stage: int = 0  # 0=none, 1=asked_by_blueberry, 2=got_poem_from_strawberry, 3=healer_confessed, 4=strawberry_forgave, 5=complete
var poetry_clues: Array[String] = []
var healer_washed: bool = false
var snowflake_quest_stage: int = 0  # 0=none, 1=stolen_seek_bramble, 2=recovered_return_to_snezhinka, 3=complete
var story_berries_gathered: int = 0
var trepuh_leading_to_bath: bool = false
var crafted_recipes: Array[String] = []
var hotbar_pinned: Array[String] = ["", "", "", "", "", ""]
var total_foraged: int = 0
var villager_hearts: Dictionary = {}
var discovered_favorites: Dictionary = {}
var active_order_ids: Array[String] = []
var completed_orders_count: int = 0
var order_cursor: int = 0
var groomed_wild_popushki: Array[String] = []
var unlocked_nest_decor: Array[String] = []
var placed_nest_decor: Array[String] = []
var equipped_wardrobe: Dictionary = {"head": "", "neck": "", "face": "", "aura": ""}
var unlocked_wardrobe: Array[String] = []
var minigame_best_scores: Dictionary = {}
var caught_moths: Array[String] = []
var festival_active: bool = false
var festival_celebrated: bool = false
var garden_plots: Array[Dictionary] = []
var read_letter_ids: Array[String] = []
var claimed_letter_ids: Array[String] = []
var active_companion_id: String = ""
var fire_spring_quest_stage: int = 0  # 0=none, 1=asked_by_fire, 2=warmed_at_spring, 3=complete
var pie_festival_quest_stage: int = 0  # 0=none, 1=asked_by_gnezdyuh, 2=baked_at_bakery, 3=complete
var school_book_quest_stage: int = 0  # 0=none, 1=asked_by_mint, 2=found_at_pond, 3=complete
var discovered_items: Array[String] = []
var unlocked_achievements: Array[String] = []
var photo_album: Array[Dictionary] = []
var photo_count_total: int = 0
var swamp_council_moles_done: bool = false
var swamp_council_coffee_done: bool = false
var swamp_blessing_done: bool = false
var swamp_lore_unlocked: Array[String] = []
var swamp_pea_wins: int = 0
var swamp_comb_gifted: bool = false
var castle_braid_rides: int = 0
var castle_coffee_race_wins: int = 0
var castle_coffee_race_best: int = 0
var castle_stories_read: Array[String] = []
var castle_trepuhokos_stage: int = 0  # 0=unwashed, 1=soaped, 2=combed_coconut
var castle_mirror_called: bool = false
var castle_pie_trial_done: bool = false
var castle_play_watched: bool = false
var castle_frost_recharged: bool = false

var _was_trepuh: bool = false
var _suppress_ach_check: bool = false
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
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	call_deferred("ensure_active_orders")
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
	var in_snow := root != null and root.get_node_or_null("Main/SnowPeaksScene") != null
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

	hunger = maxf(0.0, hunger - 0.42 * rest_mult * (1.22 if is_flying else 1.0) * (1.15 if in_snow else 1.0) * delta)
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

	_tick_garden(delta)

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
	var cozy := get_nest_cozy_score()
	var bonus_sec := float(get_nest_rest_bonus_sec())
	groom = 100.0
	cleanliness = clampf(cleanliness + 25.0 + float(cozy) * 5.0, 0.0, 100.0)
	hunger = maxf(hunger, clampf(45.0 + float(cozy) * 4.0, 45.0, 85.0))
	energy = 100.0
	change_fluffiness(100 - fluffiness)
	well_rested_timer = 150.0 + bonus_sec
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


func add_item(item_id: String, amount: int = 1, silent_toast: bool = false) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	if amount > 0 and not item_id.is_empty() and not discovered_items.has(item_id):
		discovered_items.append(item_id)
	var item_def := DataRegistry.get_item(item_id)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
	EventBus.item_collected.emit(item_id, amount)
	if not silent_toast:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PICKED") % item_name)
	if story_stage <= 1 and amount > 0:
		story_berries_gathered = mini(STORY_BERRY_GOAL, story_berries_gathered + amount)
		if story_stage == 1 and story_berries_gathered >= STORY_BERRY_GOAL:
			story_stage = 2
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	check_achievements()


func forage_item(item_id: String) -> int:
	var chance := 0.40 if (is_well_rested() or is_gold_crown()) else 0.22
	var amount := 2 if randf() < chance else 1
	total_foraged += amount
	add_item(item_id, amount, amount > 1)
	if amount > 1:
		var item_def := DataRegistry.get_item(item_id)
		var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DOUBLE_HARVEST") % [amount, item_name])
	return amount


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
	if flag == "arc5_beacon_lit" and not unlocked_nest_decor.has("decor_aurora_prism"):
		unlocked_nest_decor.append("decor_aurora_prism")
	if story_arc == 2 and has_arc_flag("arc2_mint_talked") and has_arc_flag("arc2_crystal_chimed"):
		_complete_arc(2, "arc2_complete", 8, 3)
	elif story_arc == 3 and has_arc_flag("arc3_trepuh_talked") and has_arc_flag("arc3_shrine_rung"):
		_complete_arc(3, "arc3_complete", 8, 4)
	elif story_arc == 4 and has_arc_flag("arc4_keeper_talked") and has_arc_flag("arc4_willow_lit"):
		_complete_arc(4, "arc4_complete", 12, 5)
	elif story_arc == 5 and has_arc_flag("arc5_elder_talked") and has_arc_flag("arc5_beacon_lit"):
		_complete_arc(5, "arc5_complete", 12, 6)
	elif story_arc == 6 and has_arc_flag("arc6_trepuhokos_done") and has_arc_flag("arc6_mirror_called") and has_arc_flag("arc6_trial_done"):
		_complete_arc(6, "arc6_complete", 15, 7)
	else:
		EventBus.story_arc_changed.emit(story_arc, 0)


func _complete_arc(arc_num: int, milestone_id: String, crown_bonus: int, next_arc: int) -> void:
	if not completed_arcs.has(arc_num):
		completed_arcs.append(arc_num)
	award_crown_milestone(milestone_id, crown_bonus)
	if story_arc < next_arc:
		story_arc = next_arc
	EventBus.story_arc_changed.emit(story_arc, arc_num)
	check_achievements()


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
		check_achievements()


func wash_healer_trepuh() -> void:
	if healer_washed:
		return
	healer_washed = true
	award_crown_milestone("wash_healer_trepuh", 4)
	EventBus.side_quest_changed.emit("healer", 1)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_HEALER_WASHED"))


func is_wild_trepuh_species(species_id: String) -> bool:
	return WILD_TREPUH_SPECIES.has(species_id)


func is_wild_popushok_groomed(species_id: String) -> bool:
	return groomed_wild_popushki.has(species_id)


func get_groomed_wild_count() -> int:
	return groomed_wild_popushki.size()


func get_owned_care_items() -> Array[String]:
	var owned: Array[String] = []
	for cid in CARE_ITEMS:
		if int(inventory.get(cid, 0)) > 0:
			owned.append(cid)
	return owned


func groom_wild_popushok(species_id: String, care_item_id: String) -> Dictionary:
	if not is_wild_trepuh_species(species_id) or is_wild_popushok_groomed(species_id):
		return {"ok": false}
	if not CARE_ITEMS.has(care_item_id) or int(inventory.get(care_item_id, 0)) <= 0:
		return {"ok": false}

	inventory[care_item_id] = int(inventory.get(care_item_id, 0)) - 1
	groomed_wild_popushki.append(species_id)

	var h_bonus := 3 if care_item_id == "silk_shampoo" else 2
	var new_hearts := add_villager_hearts(species_id, h_bonus)
	award_crown_milestone("groom_wild_" + species_id, 2)
	restore_groom(15.0)
	change_fluffiness(10)

	if species_id in ["bramble_trepuh", "plum_trepuh", "pine_trepuh", "grove_trepuh", "sleepy_trepuh"]:
		mark_arc_flag("arc3_trepuh_talked")

	var all_done := groomed_wild_popushki.size() >= WILD_TREPUH_SPECIES.size()
	if all_done:
		award_crown_milestone("groom_all_wild_7", 5)
		if not unlocked_nest_decor.has("decor_wild_wreath"):
			unlocked_nest_decor.append("decor_wild_wreath")

	var reply_key := "DLG_GROOM_REPLY_" + species_id.to_upper()
	var reply := DataRegistry.loc(reply_key)
	if reply == reply_key:
		reply = DataRegistry.loc("DLG_GROOM_REPLY_DEFAULT")

	var pop_def := DataRegistry.get_popushok(species_id)
	var pop_name := DataRegistry.loc(str(pop_def.get("name_key", species_id)))
	EventBus.item_collected.emit(care_item_id, 0)
	EventBus.wild_popushok_groomed.emit(species_id, care_item_id)
	if all_done:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WILD_GROOM_ALL_7"))
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WILD_GROOM_ONE") % [pop_name, groomed_wild_popushki.size(), WILD_TREPUH_SPECIES.size()])
	check_achievements()

	return {
		"ok": true,
		"species_id": species_id,
		"care_item": care_item_id,
		"hearts": new_hearts,
		"hearts_delta": h_bonus,
		"groomed_count": groomed_wild_popushki.size(),
		"all_done": all_done,
		"reply": reply,
	}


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
	check_achievements()


func advance_fire_spring_quest(new_stage: int) -> void:
	if new_stage <= fire_spring_quest_stage:
		return
	fire_spring_quest_stage = new_stage
	if fire_spring_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FIRE_SPRING_WARMED"))
	elif fire_spring_quest_stage == 3:
		award_crown_milestone("quest_fire_spring", 6)
		add_villager_hearts("fire_popuh", 2)
		if not unlocked_nest_decor.has("decor_ruby_lantern"):
			unlocked_nest_decor.append("decor_ruby_lantern")
		add_item("mint_balm", 2, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FIRE_SPRING_DONE"))
	EventBus.side_quest_changed.emit("fire_spring", fire_spring_quest_stage)
	check_achievements()


func can_bake_festival_pie() -> bool:
	return (int(inventory.get("strawberry", 0)) >= 2 and int(inventory.get("blueberry", 0)) >= 2) \
		or int(inventory.get("berry_pie", 0)) >= 1 \
		or int(inventory.get("strawberry_cake", 0)) >= 1


func advance_pie_festival_quest(new_stage: int) -> void:
	if new_stage <= pie_festival_quest_stage:
		return
	pie_festival_quest_stage = new_stage
	if pie_festival_quest_stage == 2:
		if int(inventory.get("strawberry_cake", 0)) <= 0:
			if int(inventory.get("berry_pie", 0)) >= 1:
				inventory["berry_pie"] = int(inventory.get("berry_pie", 0)) - 1
				EventBus.item_collected.emit("berry_pie", 0)
			elif int(inventory.get("strawberry", 0)) >= 2 and int(inventory.get("blueberry", 0)) >= 2:
				inventory["strawberry"] = int(inventory.get("strawberry", 0)) - 2
				inventory["blueberry"] = int(inventory.get("blueberry", 0)) - 2
				EventBus.item_collected.emit("strawberry", 0)
			add_item("strawberry_cake", 1, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PIE_FESTIVAL_BAKED"))
	elif pie_festival_quest_stage == 3:
		if int(inventory.get("strawberry_cake", 0)) >= 1:
			inventory["strawberry_cake"] = int(inventory.get("strawberry_cake", 0)) - 1
			EventBus.item_collected.emit("strawberry_cake", 0)
		award_crown_milestone("quest_pie_festival", 6)
		add_villager_hearts("royal_popuh", 2)
		add_villager_hearts("strawberry_popuh", 2)
		set_festival_active(true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PIE_FESTIVAL_DONE"))
	EventBus.side_quest_changed.emit("pie_festival", pie_festival_quest_stage)
	check_achievements()


func advance_school_book_quest(new_stage: int) -> void:
	if new_stage <= school_book_quest_stage:
		return
	school_book_quest_stage = new_stage
	if school_book_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SCHOOL_BOOK_FOUND"))
	elif school_book_quest_stage == 3:
		award_crown_milestone("quest_school_book", 5)
		add_villager_hearts("mint_popuh", 2)
		add_item("silk_shampoo", 2, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SCHOOL_BOOK_DONE"))
	EventBus.side_quest_changed.emit("school_book", school_book_quest_stage)
	check_achievements()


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
	for slot_id in get_hotbar_slots():
		if not slot_id.is_empty() and use_item(slot_id):
			return
	var ordered := ["cloudberry", "strawberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea", "hazelnut"]
	for item_id in ordered:
		if int(inventory.get(item_id, 0)) > 0 and use_item(item_id):
			return
	for item_id in DataRegistry.items.keys():
		var iid := str(item_id)
		if int(inventory.get(iid, 0)) > 0 and use_item(iid):
			return
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_BERRIES"))


func eat_item(item_id: String) -> void:
	use_item(item_id)


func use_item(item_id: String) -> bool:
	if int(inventory.get(item_id, 0)) <= 0:
		return false
	var item_def := DataRegistry.get_item(item_id)
	if not bool(item_def.get("usable", true)):
		return false

	inventory[item_id] = int(inventory[item_id]) - 1
	var is_fruit := bool(item_def.get("is_fruit", false))
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))

	if is_fruit:
		fruit_streak += 1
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
			restore_hunger(float(item_def.get("hunger", 26.0)))
			restore_energy(float(item_def.get("energy", 6.0)))
			var delta := int(item_def.get("fluff_delta", 10))
			if is_well_rested() and delta > 0:
				delta = int(round(float(delta) * 1.5))
			change_fluffiness(delta)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_BERRY"))
	else:
		if bool(item_def.get("resets_streak", false)) or bool(item_def.get("is_pea", false)):
			fruit_streak = 0
		var hg := float(item_def.get("hunger", 0.0))
		var eg := float(item_def.get("energy", 0.0))
		var gg := float(item_def.get("groom", 0.0))
		var cg := float(item_def.get("cleanliness", 0.0))
		if hg > 0.0:
			restore_hunger(hg)
		if eg > 0.0:
			restore_energy(eg)
		if gg > 0.0:
			restore_groom(gg)
		if cg > 0.0:
			restore_cleanliness(cg)
		var delta := int(item_def.get("fluff_delta", 0))
		if is_well_rested() and delta > 0:
			delta = int(round(float(delta) * 1.5))
		if delta != 0:
			change_fluffiness(delta)
		var cured := bool(item_def.get("cures_trepuh", false))
		if cured:
			fruit_streak = 0
			cleanliness = maxf(cleanliness, 80.0)
			if fluffiness < 75:
				change_fluffiness(75 - fluffiness)
		var wr := float(item_def.get("well_rested_sec", 0.0))
		if wr > 0.0:
			well_rested_timer = maxf(well_rested_timer, wr)
			EventBus.well_rested_changed.emit(true, well_rested_timer)
		if cured:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CURED_TREPUH") % item_name)
		elif bool(item_def.get("is_pea", false)):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_PEA"))
		else:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_USED_ITEM") % item_name)

	_emit_needs()
	EventBus.item_eaten.emit(item_id)
	return true


func can_craft(recipe_id: String) -> bool:
	var rec := DataRegistry.get_recipe(recipe_id)
	if rec.is_empty():
		return false
	var ings: Dictionary = rec.get("ingredients", {})
	for ing_k in ings.keys():
		var iid := str(ing_k)
		var req := int(ings[ing_k])
		if int(inventory.get(iid, 0)) < req:
			return false
	return true


func is_recipe_crafted(recipe_id: String) -> bool:
	return crafted_recipes.has(recipe_id)


func craft_recipe(recipe_id: String, at_station: bool = false) -> Dictionary:
	var rec := DataRegistry.get_recipe(recipe_id)
	if rec.is_empty() or not can_craft(recipe_id):
		return {"ok": false}
	var ings: Dictionary = rec.get("ingredients", {})
	for ing_k in ings.keys():
		var iid := str(ing_k)
		inventory[iid] = int(inventory.get(iid, 0)) - int(ings[ing_k])
	var result_item := str(rec.get("result_item", recipe_id))
	var station := str(rec.get("station", "camp"))
	var amount := int(rec.get("result_count", 1))
	var got_bonus := false
	if at_station and station != "camp" and randf() < 0.15:
		amount += 1
		got_bonus = true
	inventory[result_item] = int(inventory.get(result_item, 0)) + amount
	if not result_item.is_empty() and not discovered_items.has(result_item):
		discovered_items.append(result_item)

	var is_first := not crafted_recipes.has(recipe_id)
	if is_first:
		crafted_recipes.append(recipe_id)
		var crown_b := int(rec.get("crown_first_bonus", 2))
		if crown_b > 0:
			award_crown_milestone("craft_recipe_" + recipe_id, crown_b)

	var rdef := DataRegistry.get_item(result_item)
	var rname := DataRegistry.loc(str(rdef.get("name_key", result_item)))
	EventBus.item_collected.emit(result_item, amount)
	EventBus.item_crafted.emit(recipe_id, result_item, amount, is_first)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_CRAFTED_BONUS" if got_bonus else "TOAST_CRAFTED") % rname)
	check_achievements()
	return {"ok": true, "result_item": result_item, "amount": amount, "bonus": got_bonus, "first_time": is_first}


func is_hotbar_pinned(item_id: String) -> bool:
	return hotbar_pinned.has(item_id)


func toggle_hotbar_pin(item_id: String) -> bool:
	var item_def := DataRegistry.get_item(item_id)
	if not bool(item_def.get("usable", true)):
		return false
	while hotbar_pinned.size() < 6:
		hotbar_pinned.append("")
	var existing := hotbar_pinned.find(item_id)
	if existing >= 0:
		hotbar_pinned[existing] = ""
		EventBus.hotbar_changed.emit()
		return false
	for i in range(6):
		if hotbar_pinned[i].is_empty():
			hotbar_pinned[i] = item_id
			EventBus.hotbar_changed.emit()
			return true
	# All 6 slots pinned -> replace slot 5
	hotbar_pinned[5] = item_id
	EventBus.hotbar_changed.emit()
	return true


func get_hotbar_slots() -> Array[String]:
	while hotbar_pinned.size() < 6:
		hotbar_pinned.append("")
	var slots: Array[String] = ["", "", "", "", "", ""]
	var used: Dictionary = {}
	for i in range(6):
		var pid := hotbar_pinned[i]
		if not pid.is_empty() and int(inventory.get(pid, 0)) > 0:
			var def := DataRegistry.get_item(pid)
			if bool(def.get("usable", true)):
				slots[i] = pid
				used[pid] = true

	var candidates: Array[String] = []
	var dishes: Array[String] = []
	var crafts: Array[String] = []
	var berries: Array[String] = []
	var others: Array[String] = []
	for k in inventory.keys():
		var iid := str(k)
		if used.has(iid) or int(inventory[k]) <= 0:
			continue
		var def := DataRegistry.get_item(iid)
		if def.is_empty() or not bool(def.get("usable", true)):
			continue
		var cat := str(def.get("category", "berry"))
		if cat == "dish":
			dishes.append(iid)
		elif cat == "craft":
			crafts.append(iid)
		elif cat == "berry":
			berries.append(iid)
		else:
			others.append(iid)
	dishes.sort()
	crafts.sort()
	others.sort()
	var berry_pref := ["cloudberry", "strawberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea"]
	var sorted_berries: Array[String] = []
	for b in berry_pref:
		if berries.has(b):
			sorted_berries.append(b)
	for b in berries:
		if not sorted_berries.has(b):
			sorted_berries.append(b)
	candidates.append_array(dishes)
	candidates.append_array(crafts)
	candidates.append_array(sorted_berries)
	candidates.append_array(others)

	var c_idx := 0
	for i in range(6):
		if slots[i].is_empty() and c_idx < candidates.size():
			slots[i] = candidates[c_idx]
			c_idx += 1
	return slots


func canonical_villager_id(species_id: String) -> String:
	if species_id == "healer_trepuh":
		return "healer_popuh"
	if species_id == "snezhik_nostar":
		return "snezhik"
	if species_id == "wild_trepuh":
		return "snezhik" if is_snezhinka_rescued() else "wild_trepuh"
	return species_id


func get_villager_hearts(species_id: String) -> int:
	var vid := canonical_villager_id(species_id)
	return clampi(int(villager_hearts.get(vid, 0)), 0, 5)


func get_discovered_favorites(species_id: String) -> Array:
	var vid := canonical_villager_id(species_id)
	var arr: Variant = discovered_favorites.get(vid, [])
	return arr as Array if typeof(arr) == TYPE_ARRAY else []


func add_villager_hearts(species_id: String, delta: int) -> int:
	var vid := canonical_villager_id(species_id)
	var cur := get_villager_hearts(vid)
	var next_v := clampi(cur + delta, 0, 5)
	villager_hearts[vid] = next_v
	if cur < 5 and next_v >= 5:
		if award_crown_milestone("best_friend_" + vid, 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BEST_FRIEND"))
		for d: Dictionary in DataRegistry.nest_decor:
			if str(d.get("source_type", "")) == "friendship" and str(d.get("villager", "")) == vid:
				var did := str(d.get("id", ""))
				if not did.is_empty() and not unlocked_nest_decor.has(did):
					unlocked_nest_decor.append(did)
					var dname := DataRegistry.loc(str(d.get("name_key", did)))
					EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_UNLOCKED") % dname)
	EventBus.friendship_changed.emit(vid, next_v, delta)
	check_achievements()
	return next_v


func give_gift_to_villager(species_id: String, item_id: String) -> Dictionary:
	if int(inventory.get(item_id, 0)) <= 0:
		return {"ok": false}
	var vid := canonical_villager_id(species_id)
	inventory[item_id] = int(inventory[item_id]) - 1

	var prefs := DataRegistry.get_villager_prefs(vid)
	var loves: Array = prefs.get("loves", []) as Array if typeof(prefs.get("loves", [])) == TYPE_ARRAY else []
	var likes: Array = prefs.get("likes", []) as Array if typeof(prefs.get("likes", [])) == TYPE_ARRAY else []

	var tier := "normal"
	var heart_delta := 1
	var fluff_b := 5
	var reply := str(prefs.get("normal_reply", "Спасибо за подарок, пушочек!"))

	if loves.has(item_id):
		tier = "love"
		heart_delta = 2
		fluff_b = 12
		reply = str(prefs.get("love_reply", "Ох, это же моё самое любимое лакомство!!"))
		var favs := get_discovered_favorites(vid).duplicate()
		if not favs.has(item_id):
			favs.append(item_id)
		discovered_favorites[vid] = favs
		award_crown_milestone("loved_gift_" + vid, 1)
	elif likes.has(item_id):
		tier = "like"
		heart_delta = 1
		fluff_b = 8
		reply = str(prefs.get("like_reply", "Ой, очень вкусно! Спасибо тебе!"))

	var new_hearts := add_villager_hearts(vid, heart_delta)
	change_fluffiness(fluff_b)
	EventBus.item_collected.emit(item_id, 0)

	var pop_def := DataRegistry.get_popushok(vid)
	var vname := DataRegistry.loc(str(pop_def.get("name_key", vid)))
	if tier == "love":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GIFT_LOVE") % vname)
	elif tier == "like":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GIFT_LIKE") % vname)

	return {"ok": true, "tier": tier, "reply": reply, "hearts": new_hearts, "delta": heart_delta}


func ensure_active_orders() -> void:
	if DataRegistry.orders.is_empty():
		return
	var total := DataRegistry.orders.size()
	var safety := 0
	while active_order_ids.size() < mini(3, total) and safety < total * 2:
		var cand: Dictionary = DataRegistry.orders[posmod(order_cursor, total)]
		order_cursor = (order_cursor + 1) % total
		var cid := str(cand.get("id", ""))
		if not cid.is_empty() and not active_order_ids.has(cid):
			active_order_ids.append(cid)
		safety += 1


func get_active_order_for_villager(species_id: String) -> Dictionary:
	var vid := canonical_villager_id(species_id)
	for oid in active_order_ids:
		var od := DataRegistry.get_order(oid)
		if str(od.get("villager", "")) == vid:
			return od
	return {}


func can_complete_order(order_id: String) -> bool:
	if not active_order_ids.has(order_id):
		return false
	var od := DataRegistry.get_order(order_id)
	if od.is_empty():
		return false
	var req_item := str(od.get("item_id", ""))
	var req_cnt := int(od.get("count", 1))
	return int(inventory.get(req_item, 0)) >= req_cnt


func complete_order(order_id: String) -> Dictionary:
	if not can_complete_order(order_id):
		return {"ok": false}
	var od := DataRegistry.get_order(order_id)
	var req_item := str(od.get("item_id", ""))
	var req_cnt := int(od.get("count", 1))
	var vid := str(od.get("villager", ""))
	var hearts_rew := int(od.get("hearts_reward", 2))
	var crown_rew := int(od.get("crown_reward", 2))
	var bonus_item := str(od.get("reward_item", ""))
	var bonus_cnt := int(od.get("reward_count", 1))

	inventory[req_item] = int(inventory.get(req_item, 0)) - req_cnt
	completed_orders_count += 1
	active_order_ids.erase(order_id)
	ensure_active_orders()

	add_villager_hearts(vid, hearts_rew)
	if crown_rew > 0:
		add_crown_progress(crown_rew)
	if not bonus_item.is_empty() and bonus_cnt > 0:
		add_item(bonus_item, bonus_cnt, true)

	EventBus.item_collected.emit(req_item, 0)
	EventBus.orders_changed.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_ORDER_DONE") % crown_rew)
	check_achievements()
	return {"ok": true, "order": od}


func is_nest_decor_unlocked(decor_id: String) -> bool:
	if unlocked_nest_decor.has(decor_id):
		return true
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty():
		return false
	var st := str(d.get("source_type", ""))
	if st == "friendship":
		return get_villager_hearts(str(d.get("villager", ""))) >= int(d.get("hearts", 5))
	if st == "milestone" and str(d.get("milestone", "")) == "wild_groom_7":
		return get_groomed_wild_count() >= WILD_TREPUH_SPECIES.size()
	if st == "milestone" and str(d.get("milestone", "")) == "aurora_beacon":
		return has_arc_flag("arc5_beacon_lit") or awarded_crown_milestones.has("aurora_beacon")
	return false


func is_nest_decor_placed(decor_id: String) -> bool:
	return placed_nest_decor.has(decor_id)


func can_place_nest_decor(decor_id: String) -> bool:
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty() or is_nest_decor_placed(decor_id):
		return false
	if is_nest_decor_unlocked(decor_id):
		return true
	if str(d.get("source_type", "")) == "craft_item":
		return int(inventory.get(str(d.get("item_id", "")), 0)) > 0
	return false


func get_nest_cozy_score() -> int:
	var total := 0
	for did in placed_nest_decor:
		var d := DataRegistry.get_nest_decor(did)
		total += int(d.get("cozy_points", 1))
	return total


func get_max_nest_cozy_score() -> int:
	var total := 0
	for d: Dictionary in DataRegistry.nest_decor:
		total += int(d.get("cozy_points", 1))
	return total


func get_nest_rest_bonus_sec() -> int:
	var total := 0
	for did in placed_nest_decor:
		var d := DataRegistry.get_nest_decor(did)
		total += int(d.get("rest_bonus_sec", 0))
	return total


func get_placed_decor_count() -> int:
	return placed_nest_decor.size()


func toggle_nest_decor(decor_id: String) -> Dictionary:
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty():
		return {"ok": false}
	if is_nest_decor_placed(decor_id):
		placed_nest_decor.erase(decor_id)
		EventBus.nest_decor_changed.emit(decor_id, false)
		return {
			"ok": true,
			"placed": false,
			"cozy": get_nest_cozy_score(),
			"rest_bonus_sec": get_nest_rest_bonus_sec(),
		}
	if not can_place_nest_decor(decor_id):
		return {"ok": false}
	var st := str(d.get("source_type", ""))
	if not unlocked_nest_decor.has(decor_id):
		if st == "craft_item":
			var iid := str(d.get("item_id", ""))
			inventory[iid] = int(inventory.get(iid, 0)) - 1
			EventBus.item_collected.emit(iid, 0)
		unlocked_nest_decor.append(decor_id)
	placed_nest_decor.append(decor_id)
	if placed_nest_decor.size() >= 1:
		award_crown_milestone("nest_decor_first", 2)
	if placed_nest_decor.size() >= 4:
		award_crown_milestone("nest_decor_cozy_4", 3)
	if not DataRegistry.nest_decor.is_empty() and placed_nest_decor.size() >= DataRegistry.nest_decor.size():
		award_crown_milestone("nest_decor_full_8", 5)
	var dname := DataRegistry.loc(str(d.get("name_key", decor_id)))
	EventBus.nest_decor_changed.emit(decor_id, true)
	if not DataRegistry.nest_decor.is_empty() and placed_nest_decor.size() >= DataRegistry.nest_decor.size():
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_FULL_8"))
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_PLACED") % [dname, get_nest_cozy_score(), get_max_nest_cozy_score()])
	check_achievements()
	return {
		"ok": true,
		"placed": true,
		"cozy": get_nest_cozy_score(),
		"rest_bonus_sec": get_nest_rest_bonus_sec(),
	}


func _default_garden_plots() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for _i in range(4):
		arr.append({"crop": "", "stage": 0, "watered": false, "progress": 0.0})
	return arr


func _tick_garden(delta: float) -> void:
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	for i in range(garden_plots.size()):
		var p: Dictionary = garden_plots[i]
		var crop := str(p.get("crop", ""))
		var st := int(p.get("stage", 0))
		if crop.is_empty() or st >= 3:
			continue
		var rate := (1.0 / 42.0) if bool(p.get("watered", false)) else (1.0 / 88.0)
		var prog := clampf(float(p.get("progress", 0.0)) + delta * rate, 0.0, 1.0)
		p["progress"] = prog
		if prog >= 0.995:
			p["stage"] = 3
		elif prog >= 0.45:
			p["stage"] = 2
		else:
			p["stage"] = 1


func plant_garden_crop(idx: int, crop_id: String) -> bool:
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	if idx < 0 or idx >= garden_plots.size():
		return false
	if not str(garden_plots[idx].get("crop", "")).is_empty():
		return false
	if not crop_id in ["cloudberry", "frost_cranberry", "mint", "pea", "strawberry", "blueberry"]:
		return false
	garden_plots[idx] = {"crop": crop_id, "stage": 1, "watered": false, "progress": 0.0}
	return true


func water_garden_plot(idx: int) -> bool:
	if idx < 0 or idx >= garden_plots.size():
		return false
	var p: Dictionary = garden_plots[idx]
	if str(p.get("crop", "")).is_empty() or int(p.get("stage", 0)) >= 3:
		return false
	p["watered"] = true
	var prog := clampf(float(p.get("progress", 0.0)) + 0.38, 0.0, 1.0)
	p["progress"] = prog
	p["stage"] = 3 if prog >= 0.995 else (2 if prog >= 0.45 else 1)
	return true


func harvest_garden_plot(idx: int) -> Dictionary:
	if idx < 0 or idx >= garden_plots.size():
		return {"ok": false}
	var p: Dictionary = garden_plots[idx]
	var crop := str(p.get("crop", ""))
	if crop.is_empty() or int(p.get("stage", 0)) < 3:
		return {"ok": false}
	var qty := 3 if bool(p.get("watered", false)) else 2
	add_item(crop, qty, true)
	garden_plots[idx] = {"crop": "", "stage": 0, "watered": false, "progress": 0.0}
	if award_crown_milestone("greenhouse_gardener", 3):
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	var item_cfg := DataRegistry.get_item(crop)
	var cname := DataRegistry.loc(str(item_cfg.get("name_key", crop)))
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_GREENHOUSE_HARVEST") % [qty, cname])
	check_achievements()
	return {"ok": true, "crop": crop, "qty": qty}


func record_minigame_score(game_id: String, score: int) -> bool:
	var prev := int(minigame_best_scores.get(game_id, 0))
	var is_new_best := score > prev
	if is_new_best:
		minigame_best_scores[game_id] = score
	if game_id == "puhraoke" and score >= 8:
		if award_crown_milestone("puhraoke_star", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
			EventBus.wardrobe_changed.emit()
	elif game_id == "school_quiz" and score >= 4:
		if award_crown_milestone("school_quiz_ace", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	elif game_id == "moth_catch" and caught_moths.size() >= 3:
		if award_crown_milestone("moth_catcher", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	check_achievements()
	return is_new_best


func record_caught_moth(moth_id: String) -> bool:
	var is_new := not caught_moths.has(moth_id)
	if is_new:
		caught_moths.append(moth_id)
	if caught_moths.size() >= 3:
		if award_crown_milestone("moth_catcher", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	check_achievements()
	return is_new


func set_festival_active(active: bool) -> void:
	festival_active = active
	if active:
		festival_celebrated = true
		if award_crown_milestone("puhsteval_host", 6):
			EventBus.wardrobe_changed.emit()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUHSTEVAL_ON"))
		AudioSystem.play_celebrate_chord()
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUHSTEVAL_OFF"))
	EventBus.festival_changed.emit(festival_active)


func is_letter_unlocked(letter_id: String) -> bool:
	var ld := DataRegistry.get_letter(letter_id)
	if ld.is_empty():
		return false
	var rule := str(ld.get("unlock", "starter"))
	if rule == "starter":
		return true
	if rule == "festival":
		return festival_active or festival_celebrated
	if rule.begins_with("arc:"):
		return story_arc >= int(rule.substr(4))
	if rule.begins_with("milestone:"):
		return awarded_crown_milestones.has(rule.substr(10))
	return false


func get_unlocked_letters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ld: Dictionary in DataRegistry.letters:
		if is_letter_unlocked(str(ld.get("id", ""))):
			out.append(ld)
	return out


func get_unread_letter_count() -> int:
	var c := 0
	for ld: Dictionary in get_unlocked_letters():
		if not read_letter_ids.has(str(ld.get("id", ""))):
			c += 1
	return c


func mark_letter_read(letter_id: String) -> void:
	if not letter_id.is_empty() and not read_letter_ids.has(letter_id):
		read_letter_ids.append(letter_id)
		check_achievements()


func claim_letter_gift(letter_id: String) -> Dictionary:
	if not is_letter_unlocked(letter_id) or claimed_letter_ids.has(letter_id):
		return {"ok": false}
	var ld := DataRegistry.get_letter(letter_id)
	var item_id := str(ld.get("gift_item", ""))
	var qty := maxi(1, int(ld.get("gift_amount", 1)))
	mark_letter_read(letter_id)
	claimed_letter_ids.append(letter_id)
	if not item_id.is_empty():
		add_item(item_id, qty, true)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LETTER_CLAIMED"))
	return {"ok": true, "item": item_id, "amount": qty}


func can_invite_companion(species_id: String) -> bool:
	if species_id.is_empty() or species_id == "player_baby" or species_id == "trepuh_state" or species_id == "wild_trepuh":
		return false
	return get_villager_hearts(species_id) >= 5


func set_companion(species_id: String) -> bool:
	if species_id.is_empty():
		if not active_companion_id.is_empty():
			var old_cfg := DataRegistry.get_popushok(active_companion_id)
			var old_name := DataRegistry.loc(str(old_cfg.get("name_key", active_companion_id)))
			active_companion_id = ""
			EventBus.companion_changed.emit("")
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_COMPANION_LEAVE") % old_name)
		return true
	if not can_invite_companion(species_id):
		return false
	active_companion_id = species_id
	var cfg := DataRegistry.get_popushok(species_id)
	var cname := DataRegistry.loc(str(cfg.get("name_key", species_id)))
	EventBus.companion_changed.emit(species_id)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_COMPANION_JOIN") % cname)
	return true


func is_wardrobe_unlocked(item_id: String) -> bool:
	if item_id.is_empty():
		return true
	var wd := DataRegistry.get_wardrobe_item(item_id)
	if wd.is_empty():
		return false
	if unlocked_wardrobe.has(item_id):
		return true
	var rule := str(wd.get("unlock", "starter"))
	if rule == "starter":
		return true
	if item_id == "snow_scarf" and (int(inventory.get("winter_muff", 0)) > 0 or crafted_recipes.has("winter_muff")):
		return true
	if rule.begins_with("arc:"):
		return story_arc >= int(rule.substr(4))
	if rule.begins_with("milestone:"):
		return awarded_crown_milestones.has(rule.substr(10))
	if rule.begins_with("orders:"):
		return completed_orders_count >= int(rule.substr(7))
	if rule.begins_with("groomed:"):
		return get_groomed_wild_count() >= int(rule.substr(8))
	if rule.begins_with("item:"):
		return int(inventory.get(rule.substr(5), 0)) > 0
	return false


func unlock_wardrobe_item(item_id: String) -> bool:
	if DataRegistry.get_wardrobe_item(item_id).is_empty():
		return false
	if not unlocked_wardrobe.has(item_id):
		unlocked_wardrobe.append(item_id)
		EventBus.wardrobe_changed.emit()
		check_achievements()
		return true
	return false


func get_equipped_wardrobe(slot: String) -> String:
	return str(equipped_wardrobe.get(slot, ""))


func set_equipped_wardrobe(slot: String, item_id: String) -> bool:
	if not slot in ["head", "neck", "face", "aura"]:
		return false
	if not item_id.is_empty():
		var wd := DataRegistry.get_wardrobe_item(item_id)
		if wd.is_empty() or str(wd.get("slot", "")) != slot:
			return false
		if not is_wardrobe_unlocked(item_id):
			return false
	equipped_wardrobe[slot] = item_id
	if not item_id.is_empty():
		if award_crown_milestone("salon_style", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_WARDROBE_STYLE_MILESTONE"))
	EventBus.wardrobe_changed.emit()
	return true


func clear_wardrobe() -> void:
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "aura": ""}
	EventBus.wardrobe_changed.emit()


func randomize_wardrobe() -> void:
	var any_picked := false
	for slot in ["head", "neck", "face", "aura"]:
		var choices: Array[String] = []
		for wd: Dictionary in DataRegistry.get_wardrobe_for_slot(slot):
			var wid := str(wd.get("id", ""))
			if is_wardrobe_unlocked(wid):
				choices.append(wid)
		if choices.is_empty():
			equipped_wardrobe[slot] = ""
			continue
		var cur := str(equipped_wardrobe.get(slot, ""))
		if choices.size() > 1 and choices.has(cur):
			var alt := choices.duplicate()
			alt.erase(cur)
			choices = alt
		equipped_wardrobe[slot] = choices[randi() % choices.size()]
		any_picked = true
	if any_picked and award_crown_milestone("salon_style", 3):
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WARDROBE_STYLE_MILESTONE"))
	EventBus.wardrobe_changed.emit()


func get_unlocked_wardrobe_count() -> int:
	var c := 0
	for wd: Dictionary in DataRegistry.wardrobe_items:
		if is_wardrobe_unlocked(str(wd.get("id", ""))):
			c += 1
	return c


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
	check_achievements()


func get_achievement_progress(ach_id: String) -> Dictionary:
	var ad := DataRegistry.get_achievement(ach_id)
	var target := maxi(1, int(ad.get("target", 1)))
	var current := 0
	match ach_id:
		"first_wings":
			current = 1 if (flight_unlocked or crown_progress >= FLIGHT_CROWN_THRESHOLD) else 0
		"explorer_5_zones":
			var z := 1
			for arc_n in [2, 3, 4, 5]:
				if completed_arcs.has(arc_n) or story_arc > arc_n:
					z += 1
			current = mini(target, z)
		"quest_fire_spring":
			current = 1 if fire_spring_quest_stage >= 3 else 0
		"quest_pie_festival":
			current = 1 if pie_festival_quest_stage >= 3 else 0
		"quest_school_book":
			current = 1 if school_book_quest_stage >= 3 else 0
		"basket_collector":
			var b_cnt := 0
			for iid in DataRegistry.items.keys():
				var id_str := str(iid)
				var cat := str(DataRegistry.get_item(id_str).get("category", "berry"))
				if cat in ["berry", "forage"] and (discovered_items.has(id_str) or int(inventory.get(id_str, 0)) > 0):
					b_cnt += 1
			current = mini(target, b_cnt)
		"master_chef":
			current = mini(target, crafted_recipes.size())
		"green_paws":
			current = 1 if awarded_crown_milestones.has("greenhouse_gardener") else 0
		"wild_groomer_7":
			current = mini(target, get_groomed_wild_count())
		"best_friend_5":
			var bf := 0
			for v in villager_hearts.values():
				if int(v) >= 5:
					bf += 1
			current = mini(target, bf)
		"fashion_star":
			current = mini(target, get_unlocked_wardrobe_count())
		"postcard_reader":
			current = mini(target, read_letter_ids.size())
		"puhraoke_star":
			current = mini(target, int(minigame_best_scores.get("puhraoke", 0)))
		"puhdyuna_architect":
			current = 1 if (awarded_crown_milestones.has("sandbox_pearl") or placed_nest_decor.size() >= 4) else 0
		"moth_catcher":
			current = mini(target, caught_moths.size())
		"village_photographer":
			current = mini(target, maxi(photo_count_total, photo_album.size()))
		"swamp_master_friend":
			var sc := 0
			if swamp_council_moles_done:
				sc += 1
			if swamp_council_coffee_done:
				sc += 1
			if swamp_blessing_done:
				sc += 1
			current = mini(target, sc)
		"swamp_pea_master":
			current = mini(target, swamp_pea_wins)
		"castle_trepuhokos":
			current = 1 if castle_trepuhokos_stage >= 2 else 0
		"castle_pie_trial":
			current = 1 if castle_pie_trial_done else 0
		_:
			current = 1 if unlocked_achievements.has(ach_id) else 0
	var done := unlocked_achievements.has(ach_id) or current >= target
	if done:
		current = target
	return {"current": current, "target": target, "done": done}


func check_achievements() -> Array[String]:
	if _suppress_ach_check or DataRegistry.achievements.is_empty():
		return []
	var newly: Array[String] = []
	for ad: Dictionary in DataRegistry.achievements:
		var aid := str(ad.get("id", ""))
		if aid.is_empty() or unlocked_achievements.has(aid):
			continue
		var prog := get_achievement_progress(aid)
		if bool(prog.get("done", false)):
			unlocked_achievements.append(aid)
			newly.append(aid)
			award_crown_milestone("ach_" + aid, 1)
			EventBus.achievement_unlocked.emit(aid)
			var title := DataRegistry.loc(str(ad.get("title_key", ad.get("title", aid))))
			EventBus.toast_message.emit("🏅 %s: %s!" % [DataRegistry.loc("TOAST_ACHIEVEMENT_UNLOCKED"), title])
	return newly


func record_photo_memory(entry: Dictionary) -> void:
	var item := {
		"path": str(entry.get("path", "")),
		"zone": str(entry.get("zone", "village")),
		"phase": str(entry.get("phase", "day")),
		"pose": str(entry.get("pose", "idle")),
		"frame": str(entry.get("frame", "oak_postcard")),
		"caption": str(entry.get("caption", "Сказочное Попухово")),
		"timestamp": str(entry.get("timestamp", "")),
	}
	photo_album.insert(0, item)
	while photo_album.size() > 12:
		photo_album.pop_back()
	photo_count_total += 1
	EventBus.photo_captured.emit(item)
	check_achievements()


func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


func remove_item(item_id: String, amount: int = 1) -> bool:
	var cur := int(inventory.get(item_id, 0))
	if cur < amount or amount <= 0:
		return false
	var nxt := cur - amount
	if nxt <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = nxt
	EventBus.item_collected.emit(item_id, 0)
	return true


func _unlock_swamp_lore(lore_id: String) -> void:
	if not lore_id.is_empty() and not swamp_lore_unlocked.has(lore_id):
		swamp_lore_unlocked.append(lore_id)


func is_swamp_dome_active() -> bool:
	return is_well_rested() or equipped_wardrobe.get("aura", "") == "swamp_dome_aura"


func get_swamp_council_progress() -> Dictionary:
	var done := 0
	if swamp_council_moles_done:
		done += 1
	if swamp_council_coffee_done:
		done += 1
	if swamp_blessing_done:
		done += 1
	return {
		"done": done,
		"total": 3,
		"moles": swamp_council_moles_done,
		"coffee": swamp_council_coffee_done,
		"blessing": swamp_blessing_done,
	}


func complete_swamp_mole_peace() -> bool:
	if swamp_council_moles_done:
		return false
	if get_item_count("mint") < 1 or get_item_count("bog_cotton") < 1:
		return false
	remove_item("mint", 1)
	remove_item("bog_cotton", 1)
	swamp_council_moles_done = true
	_unlock_swamp_lore("mole_burrows")
	add_villager_hearts("swamp_master", 2)
	add_item("fluff_comb", 1, true)
	award_crown_milestone("swamp_moles_peace", 3)
	check_achievements()
	EventBus.toast_message.emit("Хозяин Болот: кротики успокоены, норы укрыты мятой и пушицей! (+3% Короны)")
	_broadcast()
	return true


func brew_swamp_coffee_cup() -> bool:
	if swamp_council_coffee_done:
		return false
	if get_item_count("hazelnut") < 1 or get_item_count("cloudberry") < 1:
		return false
	remove_item("hazelnut", 1)
	remove_item("cloudberry", 1)
	swamp_council_coffee_done = true
	energy = minf(100.0, energy + 25.0)
	_unlock_swamp_lore("strong_coffee")
	add_villager_hearts("swamp_master", 2)
	award_crown_milestone("swamp_coffee_brew", 3)
	check_achievements()
	EventBus.toast_message.emit("Ароматный крепкий кофе готов! Хозяин Болот в восторге! (+3% Короны)")
	_broadcast()
	return true


func activate_swamp_wash_tub_and_dome() -> void:
	fluffiness = maxi(fluffiness, 95)
	cleanliness = 100.0
	groom = 100.0
	energy = 100.0
	well_rested_timer = maxf(well_rested_timer, 180.0)
	_was_trepuh = false
	_unlock_swamp_lore("warm_dome")
	award_crown_milestone("swamp_wash_tub_first", 2)
	check_achievements()
	EventBus.toast_message.emit("🫧 Купание в волшебном корыте и Тёплый купол восстановили пушистость на 100%!")
	_broadcast()


func gift_swamp_wooden_comb() -> bool:
	if swamp_comb_gifted or get_item_count("fluff_comb") < 1:
		return false
	remove_item("fluff_comb", 1)
	swamp_comb_gifted = true
	_unlock_swamp_lore("wooden_combs")
	add_villager_hearts("swamp_master", 1)
	award_crown_milestone("swamp_comb_gift", 2)
	check_achievements()
	EventBus.toast_message.emit("🪵 Хозяин Болот принял деревянный гребешок для коллекции! (+2% Короны)")
	_broadcast()
	return true


func record_swamp_pea_win(round_num: int) -> void:
	swamp_pea_wins += 1
	_unlock_swamp_lore("pea_game")
	add_item("pea", 2, true)
	add_item("hazelnut", 1, true)
	award_crown_milestone("swamp_pea_round_%d" % clampi(round_num, 1, 3), 1)
	if swamp_pea_wins == 1:
		add_villager_hearts("swamp_master", 1)
	check_achievements()
	EventBus.toast_message.emit("🫛 Горошек найден! Получено +2 Горошка и +1 Орешек (+1% Короны)")
	_broadcast()


func claim_swamp_master_blessing() -> bool:
	if swamp_blessing_done:
		return false
	if not (swamp_council_moles_done and swamp_council_coffee_done and swamp_pea_wins >= 1):
		return false
	swamp_blessing_done = true
	_unlock_swamp_lore("antler_nests")
	_unlock_swamp_lore("ugolek_name")
	_unlock_swamp_lore("popuhovedenie")
	add_villager_hearts("swamp_master", 2)
	unlock_wardrobe_item("swamp_dome_aura")
	award_crown_milestone("swamp_blessing", 5)
	check_achievements()
	EventBus.toast_message.emit("✨ Получено благословение «Тёплый купол»! Аура открыта в гардеробе (+5% Короны)")
	_broadcast()
	return true


func perform_otsi_braid_ride() -> void:
	castle_braid_rides += 1
	change_fluffiness(25)
	restore_groom(25.0)
	restore_energy(20.0)
	add_villager_hearts("otsi", 1)
	award_crown_milestone("otsi_braid_first", 4)
	EventBus.toast_message.emit("Оци покатала тебя на мягкой косе! (+25 пушёности, +1♥)")
	check_achievements()
	_broadcast()


func advance_trepuhokos_wash() -> int:
	if castle_trepuhokos_stage <= 0:
		castle_trepuhokos_stage = 1
		EventBus.toast_message.emit("Ты намылил колючий «трепух» — пора как следует его прочесать!")
		return 1
	if castle_trepuhokos_stage == 1:
		castle_trepuhokos_stage = 2
		add_item("sweet_coconut_water", 2, true)
		add_item("southern_peach", 2, true)
		change_fluffiness(20)
		add_villager_hearts("otsi", 1)
		add_villager_hearts("larn", 1)
		award_crown_milestone("castle_trepuhokos", 5)
		mark_arc_flag("arc6_trepuhokos_done")
		EventBus.toast_message.emit("Это же не трепух, а сладкий Трепухокос! +2 Кокосовая водичка и +2 Южный персик (+5% Короны)")
		check_achievements()
		_broadcast()
		return 2
	return 2


func perform_otsi_mirror_call() -> bool:
	var is_first := not castle_mirror_called
	castle_mirror_called = true
	if is_first:
		add_villager_hearts("otsi", 1)
		add_villager_hearts("larn", 1)
		award_crown_milestone("castle_mirror_call", 4)
		mark_arc_flag("arc6_mirror_called")
		EventBus.toast_message.emit("Зеркальце засияло тёплым приветом от Оци и Ларна! (+4% Короны)")
		check_achievements()
		_broadcast()
	return is_first


func record_coffee_race_result(score: int, won: bool) -> Dictionary:
	var new_best := score > castle_coffee_race_best
	if new_best:
		castle_coffee_race_best = score
	var first_win := false
	if won:
		first_win = castle_coffee_race_wins == 0
		castle_coffee_race_wins += 1
		unlock_wardrobe_item("otsi_gold_ribbon")
		add_item("otsi_berry_pie", 1, true)
		award_crown_milestone("castle_coffee_race", 5)
		change_fluffiness(15)
		add_villager_hearts("larn", 1)
		add_villager_hearts("otsi", 1)
		EventBus.toast_message.emit("Победа в кофейной гонке! Лента Оци открыта и +1 Ягодный пирог!")
		check_achievements()
		_broadcast()
	return {"won": won, "new_best": new_best, "first_win": first_win, "score": score}


func read_larn_story(story_id: String) -> bool:
	if story_id.is_empty() or castle_stories_read.has(story_id):
		return false
	castle_stories_read.append(story_id)
	add_villager_hearts("larn", 1)
	change_fluffiness(10)
	if castle_stories_read.size() <= 4:
		award_crown_milestone("larn_story_" + story_id, 2)
	EventBus.toast_message.emit("Новая история Ларна прочитана! (+10 пушёности, +1♥)")
	check_achievements()
	_broadcast()
	return true


func perform_frost_recharge() -> bool:
	var is_first := not castle_frost_recharged
	castle_frost_recharged = true
	energy = 100.0
	change_fluffiness(20)
	restore_cleanliness(15.0)
	_emit_needs()
	if is_first:
		award_crown_milestone("castle_frost_recharge", 3)
	EventBus.toast_message.emit("Морозный кристалл вернул бодрость и свежесть! (Энергия 100%)")
	check_achievements()
	_broadcast()
	return is_first


func complete_pie_trial() -> bool:
	var is_first := not castle_pie_trial_done
	castle_pie_trial_done = true
	if is_first:
		unlock_wardrobe_item("larn_dragon_sparks")
		add_item("otsi_berry_pie", 3, true)
		add_villager_hearts("larn", 2)
		add_villager_hearts("otsi", 2)
		add_villager_hearts("swamp_master", 2)
		award_crown_milestone("castle_pie_trial", 8)
		mark_arc_flag("arc6_trial_done")
		EventBus.toast_message.emit("Испытание Пирогом пройдено! Открыта аура Искр Ларна и +3 Пирога Оци! (+8% Короны)")
		check_achievements()
		_broadcast()
	return is_first


func mark_castle_play_watched() -> void:
	var is_first := not castle_play_watched
	castle_play_watched = true
	if is_first:
		award_crown_milestone("castle_play_4acts", 5)
		change_fluffiness(15)
		EventBus.toast_message.emit("Спектакль в 4 действиях окончен! Браво! (+15 пушёности, +5% Короны)")
		check_achievements()
		_broadcast()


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
	crafted_recipes.clear()
	hotbar_pinned = ["", "", "", "", "", ""]
	total_foraged = 0
	villager_hearts.clear()
	discovered_favorites.clear()
	active_order_ids.clear()
	completed_orders_count = 0
	order_cursor = 0
	groomed_wild_popushki.clear()
	unlocked_nest_decor.clear()
	placed_nest_decor.clear()
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "aura": ""}
	unlocked_wardrobe.clear()
	minigame_best_scores.clear()
	caught_moths.clear()
	festival_active = false
	festival_celebrated = false
	garden_plots = _default_garden_plots()
	read_letter_ids.clear()
	claimed_letter_ids.clear()
	active_companion_id = ""
	fire_spring_quest_stage = 0
	pie_festival_quest_stage = 0
	school_book_quest_stage = 0
	discovered_items.clear()
	unlocked_achievements.clear()
	photo_album.clear()
	photo_count_total = 0
	swamp_council_moles_done = false
	swamp_council_coffee_done = false
	swamp_blessing_done = false
	swamp_lore_unlocked.clear()
	swamp_pea_wins = 0
	swamp_comb_gifted = false
	castle_braid_rides = 0
	castle_coffee_race_wins = 0
	castle_coffee_race_best = 0
	castle_stories_read.clear()
	castle_trepuhokos_stage = 0
	castle_mirror_called = false
	castle_pie_trial_done = false
	castle_play_watched = false
	castle_frost_recharged = false
	ensure_active_orders()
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
	EventBus.side_quest_changed.emit("fire_spring", fire_spring_quest_stage)
	EventBus.side_quest_changed.emit("pie_festival", pie_festival_quest_stage)
	EventBus.side_quest_changed.emit("school_book", school_book_quest_stage)
	EventBus.wardrobe_changed.emit()
	EventBus.festival_changed.emit(festival_active)
	EventBus.companion_changed.emit(active_companion_id)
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
		"crafted_recipes": crafted_recipes.duplicate(),
		"hotbar_pinned": hotbar_pinned.duplicate(),
		"total_foraged": total_foraged,
		"villager_hearts": villager_hearts.duplicate(),
		"discovered_favorites": discovered_favorites.duplicate(true),
		"active_order_ids": active_order_ids.duplicate(),
		"completed_orders_count": completed_orders_count,
		"order_cursor": order_cursor,
		"groomed_wild_popushki": groomed_wild_popushki.duplicate(),
		"unlocked_nest_decor": unlocked_nest_decor.duplicate(),
		"placed_nest_decor": placed_nest_decor.duplicate(),
		"equipped_wardrobe": equipped_wardrobe.duplicate(),
		"unlocked_wardrobe": unlocked_wardrobe.duplicate(),
		"minigame_best_scores": minigame_best_scores.duplicate(),
		"caught_moths": caught_moths.duplicate(),
		"festival_active": festival_active,
		"festival_celebrated": festival_celebrated,
		"garden_plots": garden_plots.duplicate(true),
		"read_letter_ids": read_letter_ids.duplicate(),
		"claimed_letter_ids": claimed_letter_ids.duplicate(),
		"active_companion_id": active_companion_id,
		"fire_spring_quest_stage": fire_spring_quest_stage,
		"pie_festival_quest_stage": pie_festival_quest_stage,
		"school_book_quest_stage": school_book_quest_stage,
		"discovered_items": discovered_items.duplicate(),
		"unlocked_achievements": unlocked_achievements.duplicate(),
		"photo_album": photo_album.duplicate(true),
		"photo_count_total": photo_count_total,
		"swamp_council_moles_done": swamp_council_moles_done,
		"swamp_council_coffee_done": swamp_council_coffee_done,
		"swamp_blessing_done": swamp_blessing_done,
		"swamp_lore_unlocked": swamp_lore_unlocked.duplicate(),
		"swamp_pea_wins": swamp_pea_wins,
		"swamp_comb_gifted": swamp_comb_gifted,
		"castle_braid_rides": castle_braid_rides,
		"castle_coffee_race_wins": castle_coffee_race_wins,
		"castle_coffee_race_best": castle_coffee_race_best,
		"castle_stories_read": castle_stories_read.duplicate(),
		"castle_trepuhokos_stage": castle_trepuhokos_stage,
		"castle_mirror_called": castle_mirror_called,
		"castle_pie_trial_done": castle_pie_trial_done,
		"castle_play_watched": castle_play_watched,
		"castle_frost_recharged": castle_frost_recharged,
	}


func import_state(data: Dictionary) -> void:
	_suppress_ach_check = true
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
	crafted_recipes.clear()
	for cr_val in data.get("crafted_recipes", []):
		crafted_recipes.append(str(cr_val))
	hotbar_pinned = ["", "", "", "", "", ""]
	var saved_pins: Variant = data.get("hotbar_pinned", [])
	if typeof(saved_pins) == TYPE_ARRAY:
		for i in range(mini(6, (saved_pins as Array).size())):
			hotbar_pinned[i] = str((saved_pins as Array)[i])
	total_foraged = int(data.get("total_foraged", 0))
	villager_hearts = data.get("villager_hearts", {}).duplicate()
	discovered_favorites = data.get("discovered_favorites", {}).duplicate(true)
	active_order_ids.clear()
	for ao_val in data.get("active_order_ids", []):
		var oid := str(ao_val)
		if not DataRegistry.get_order(oid).is_empty():
			active_order_ids.append(oid)
	completed_orders_count = int(data.get("completed_orders_count", 0))
	order_cursor = int(data.get("order_cursor", 0))
	groomed_wild_popushki.clear()
	for gw_val in data.get("groomed_wild_popushki", []):
		var gw := str(gw_val)
		if is_wild_trepuh_species(gw) and not groomed_wild_popushki.has(gw):
			groomed_wild_popushki.append(gw)
	unlocked_nest_decor.clear()
	for ud_val in data.get("unlocked_nest_decor", []):
		var ud := str(ud_val)
		if not DataRegistry.get_nest_decor(ud).is_empty() and not unlocked_nest_decor.has(ud):
			unlocked_nest_decor.append(ud)
	placed_nest_decor.clear()
	for pd_val in data.get("placed_nest_decor", []):
		var pd := str(pd_val)
		if not DataRegistry.get_nest_decor(pd).is_empty() and not placed_nest_decor.has(pd):
			if not unlocked_nest_decor.has(pd):
				unlocked_nest_decor.append(pd)
			placed_nest_decor.append(pd)
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "aura": ""}
	var saved_eq: Variant = data.get("equipped_wardrobe", {})
	if typeof(saved_eq) == TYPE_DICTIONARY:
		for slot_key in ["head", "neck", "face", "aura"]:
			var eq_id := str((saved_eq as Dictionary).get(slot_key, ""))
			if eq_id.is_empty():
				equipped_wardrobe[slot_key] = ""
			else:
				var wd := DataRegistry.get_wardrobe_item(eq_id)
				if not wd.is_empty() and str(wd.get("slot", "")) == slot_key:
					equipped_wardrobe[slot_key] = eq_id
	unlocked_wardrobe.clear()
	for uw_val in data.get("unlocked_wardrobe", []):
		var uw := str(uw_val)
		if not DataRegistry.get_wardrobe_item(uw).is_empty() and not unlocked_wardrobe.has(uw):
			unlocked_wardrobe.append(uw)
	minigame_best_scores = data.get("minigame_best_scores", {}).duplicate()
	caught_moths.clear()
	for cm_val in data.get("caught_moths", []):
		var cm := str(cm_val)
		if not cm.is_empty() and not caught_moths.has(cm):
			caught_moths.append(cm)
	festival_active = bool(data.get("festival_active", false))
	festival_celebrated = bool(data.get("festival_celebrated", festival_active))
	garden_plots = _default_garden_plots()
	var saved_plots: Variant = data.get("garden_plots", [])
	if typeof(saved_plots) == TYPE_ARRAY:
		for i in range(mini(4, (saved_plots as Array).size())):
			var sp: Variant = (saved_plots as Array)[i]
			if typeof(sp) == TYPE_DICTIONARY:
				garden_plots[i] = {
					"crop": str((sp as Dictionary).get("crop", "")),
					"stage": int((sp as Dictionary).get("stage", 0)),
					"watered": bool((sp as Dictionary).get("watered", false)),
					"progress": float((sp as Dictionary).get("progress", 0.0)),
				}
	read_letter_ids.clear()
	for rl_val in data.get("read_letter_ids", []):
		var rl := str(rl_val)
		if not rl.is_empty() and not read_letter_ids.has(rl):
			read_letter_ids.append(rl)
	claimed_letter_ids.clear()
	for cl_val in data.get("claimed_letter_ids", []):
		var cl := str(cl_val)
		if not cl.is_empty() and not claimed_letter_ids.has(cl):
			claimed_letter_ids.append(cl)
	var saved_comp := str(data.get("active_companion_id", ""))
	active_companion_id = saved_comp if can_invite_companion(saved_comp) else ""
	fire_spring_quest_stage = int(data.get("fire_spring_quest_stage", 0))
	pie_festival_quest_stage = int(data.get("pie_festival_quest_stage", 0))
	school_book_quest_stage = int(data.get("school_book_quest_stage", 0))
	discovered_items.clear()
	for di_val in data.get("discovered_items", []):
		var di := str(di_val)
		if not di.is_empty() and not discovered_items.has(di):
			discovered_items.append(di)
	for ik in inventory.keys():
		var iks := str(ik)
		if int(inventory.get(ik, 0)) > 0 and not discovered_items.has(iks):
			discovered_items.append(iks)
	unlocked_achievements.clear()
	for ua_val in data.get("unlocked_achievements", []):
		var ua := str(ua_val)
		if not ua.is_empty() and not unlocked_achievements.has(ua):
			unlocked_achievements.append(ua)
	photo_album.clear()
	var saved_photos: Variant = data.get("photo_album", [])
	if typeof(saved_photos) == TYPE_ARRAY:
		for ph_val in (saved_photos as Array):
			if typeof(ph_val) == TYPE_DICTIONARY:
				photo_album.append((ph_val as Dictionary).duplicate())
	photo_count_total = int(data.get("photo_count_total", photo_album.size()))
	swamp_council_moles_done = bool(data.get("swamp_council_moles_done", false))
	swamp_council_coffee_done = bool(data.get("swamp_council_coffee_done", false))
	swamp_blessing_done = bool(data.get("swamp_blessing_done", false))
	swamp_lore_unlocked.clear()
	for sl_val in data.get("swamp_lore_unlocked", []):
		var sl := str(sl_val)
		if not sl.is_empty() and not swamp_lore_unlocked.has(sl):
			swamp_lore_unlocked.append(sl)
	swamp_pea_wins = int(data.get("swamp_pea_wins", 0))
	swamp_comb_gifted = bool(data.get("swamp_comb_gifted", false))
	castle_braid_rides = int(data.get("castle_braid_rides", 0))
	castle_coffee_race_wins = int(data.get("castle_coffee_race_wins", 0))
	castle_coffee_race_best = int(data.get("castle_coffee_race_best", 0))
	castle_stories_read.clear()
	for csr_val in data.get("castle_stories_read", []):
		var csr := str(csr_val)
		if not csr.is_empty() and not castle_stories_read.has(csr):
			castle_stories_read.append(csr)
	castle_trepuhokos_stage = int(data.get("castle_trepuhokos_stage", 0))
	castle_mirror_called = bool(data.get("castle_mirror_called", false))
	castle_pie_trial_done = bool(data.get("castle_pie_trial_done", false))
	castle_play_watched = bool(data.get("castle_play_watched", false))
	castle_frost_recharged = bool(data.get("castle_frost_recharged", false))
	ensure_active_orders()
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
	_suppress_ach_check = false
	_broadcast()
