extends Node

## Tracks fluffiness <-> Trepuh state, 3-fruits rule, inventory, and 70% gold crown.

const TREPUH_THRESHOLD := 35
const GOLD_CROWN_THRESHOLD := 70
const FLIGHT_CROWN_THRESHOLD := 40
const STORY_BERRY_GOAL := 3

var fluffiness: int = 85
var fruit_streak: int = 0
var crown_progress: int = 10
var inventory: Dictionary = {}  # item_id -> count
var washed_npcs: Array[String] = []
var well_rested_timer: float = 0.0
var flight_unlocked: bool = true
var intro_seen: bool = false
var story_stage: int = 0  # 0=leave_nursery, 1=gather_berries, 2=find_snezhinka, 3=escort_snezhinka, 4=snezhinka_at_gnezdyuh
var story_berries_gathered: int = 0
var trepuh_leading_to_bath: bool = false

var _was_trepuh: bool = false
var _sleep_crown_awarded: bool = false
var _rested_broadcast_accum: float = 0.0


func _ready() -> void:
	_broadcast()


func _process(delta: float) -> void:
	if well_rested_timer > 0.0:
		well_rested_timer = maxf(0.0, well_rested_timer - delta)
		_rested_broadcast_accum += delta
		if well_rested_timer <= 0.0 or _rested_broadcast_accum >= 0.5:
			_rested_broadcast_accum = 0.0
			EventBus.well_rested_changed.emit(well_rested_timer > 0.0, well_rested_timer)


func is_well_rested() -> bool:
	return well_rested_timer > 0.0


func apply_sleep_rest() -> void:
	fruit_streak = 0
	change_fluffiness(100 - fluffiness)
	well_rested_timer = 150.0
	_rested_broadcast_accum = 0.0
	if not _sleep_crown_awarded:
		_sleep_crown_awarded = true
		add_crown_progress(5)
	EventBus.well_rested_changed.emit(true, well_rested_timer)


func is_trepuh_state() -> bool:
	return fluffiness < TREPUH_THRESHOLD


func is_gold_crown() -> bool:
	return crown_progress >= GOLD_CROWN_THRESHOLD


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
	add_crown_progress(15)
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNEZHINKA_SAFE"))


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
			change_fluffiness(10)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_RESTED_TUMMY_SAFE"))
		else:
			# Canon rule: 3 fruits in a row -> tummy ache + fluffiness dip
			change_fluffiness(-30)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_TUMMY_ACHE"))
	else:
		var delta := int(item_def.get("fluff_delta", 10))
		if is_well_rested() and delta > 0:
			delta = int(round(float(delta) * 1.5))
		change_fluffiness(delta)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_BERRY" if is_fruit else "TOAST_ATE_PEA"))

	EventBus.item_eaten.emit(item_id)


func wash_self() -> void:
	fruit_streak = 0
	change_fluffiness(100 - fluffiness)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_WASHED_SELF"))


func wash_wild_trepuh(npc_id: String) -> void:
	trepuh_leading_to_bath = false
	if not washed_npcs.has(npc_id):
		washed_npcs.append(npc_id)
		add_crown_progress(20)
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
	crown_progress = 10
	inventory.clear()
	washed_npcs.clear()
	well_rested_timer = 0.0
	flight_unlocked = true
	intro_seen = false
	story_stage = 0
	story_berries_gathered = 0
	trepuh_leading_to_bath = false
	_was_trepuh = false
	_sleep_crown_awarded = false
	_rested_broadcast_accum = 0.0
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


func export_state() -> Dictionary:
	return {
		"fluffiness": fluffiness,
		"fruit_streak": fruit_streak,
		"crown_progress": crown_progress,
		"inventory": inventory.duplicate(),
		"washed_npcs": washed_npcs.duplicate(),
		"well_rested_timer": well_rested_timer,
		"flight_unlocked": flight_unlocked,
		"intro_seen": intro_seen,
		"story_stage": story_stage,
		"story_berries_gathered": story_berries_gathered,
		"trepuh_leading_to_bath": trepuh_leading_to_bath,
	}


func import_state(data: Dictionary) -> void:
	fluffiness = int(data.get("fluffiness", 85))
	fruit_streak = int(data.get("fruit_streak", 0))
	crown_progress = int(data.get("crown_progress", 10))
	inventory = data.get("inventory", {}).duplicate()
	washed_npcs.clear()
	for id_val in data.get("washed_npcs", []):
		washed_npcs.append(str(id_val))
	well_rested_timer = maxf(0.0, float(data.get("well_rested_timer", 0.0)))
	flight_unlocked = bool(data.get("flight_unlocked", true))
	intro_seen = bool(data.get("intro_seen", true))
	story_stage = int(data.get("story_stage", 3 if washed_npcs.size() > 0 else 1))
	story_berries_gathered = int(data.get("story_berries_gathered", 0))
	trepuh_leading_to_bath = bool(data.get("trepuh_leading_to_bath", false)) and not is_snezhinka_rescued()
	_was_trepuh = is_trepuh_state()
	_broadcast()
