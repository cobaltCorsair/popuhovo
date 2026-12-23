extends Node

## Global typed event bus decoupling world, UI, audio, and save systems.

@warning_ignore("unused_signal")
signal popushok_puffed(origin: Vector2, species_id: String)
@warning_ignore("unused_signal")
signal dialogue_requested(dialogue_id: String, npc_ref: Node)
@warning_ignore("unused_signal")
signal dialogue_closed()
@warning_ignore("unused_signal")
signal item_collected(item_id: String, amount: int)
@warning_ignore("unused_signal")
signal item_eaten(item_id: String)
@warning_ignore("unused_signal")
signal trepuh_washed(npc_id: String)
@warning_ignore("unused_signal")
signal fluffiness_changed(new_value: int, is_trepuh_state: bool)
@warning_ignore("unused_signal")
signal crown_changed(progress_pct: int, is_gold: bool)
@warning_ignore("unused_signal")
signal time_updated(hour_48: float, phase: String, is_night: bool)
@warning_ignore("unused_signal")
signal toast_message(text: String)
@warning_ignore("unused_signal")
signal interact_prompt_changed(text: String)
@warning_ignore("unused_signal")
signal game_saved()
@warning_ignore("unused_signal")
signal game_loaded()
@warning_ignore("unused_signal")
signal ui_modal_changed(is_blocking: bool)
@warning_ignore("unused_signal")
signal zoom_delta_requested(delta: float)
@warning_ignore("unused_signal")
signal journal_toggle_requested()
@warning_ignore("unused_signal")
signal journal_open_tab_requested(tab_index: int)
@warning_ignore("unused_signal")
signal pause_toggle_requested()
@warning_ignore("unused_signal")
signal return_to_title_requested()
@warning_ignore("unused_signal")
signal nest_enter_requested(nest_id: String, variant: String, return_pos: Vector2)
@warning_ignore("unused_signal")
signal nest_exit_requested()
@warning_ignore("unused_signal")
signal travel_requested(destination_id: String, return_pos: Vector2)
@warning_ignore("unused_signal")
signal well_rested_changed(is_active: bool, remaining_sec: float)
@warning_ignore("unused_signal")
signal puhflix_requested()
@warning_ignore("unused_signal")
signal flight_unlocked()
@warning_ignore("unused_signal")
signal flight_mode_changed(is_flying: bool)
@warning_ignore("unused_signal")
signal new_game_started()
@warning_ignore("unused_signal")
signal story_stage_changed(stage: int, berries_gathered: int)
@warning_ignore("unused_signal")
signal story_arc_changed(current_arc: int, completed_arc: int)
@warning_ignore("unused_signal")
signal story_cutscene_requested(cutscene_id: String)
@warning_ignore("unused_signal")
signal story_cutscene_finished(cutscene_id: String)
@warning_ignore("unused_signal")
signal side_quest_changed(quest_id: String, stage: int)
@warning_ignore("unused_signal")
signal needs_changed(hunger: int, groom: int, cleanliness: int, energy: int)
@warning_ignore("unused_signal")
signal trepuh_collapse_triggered()
@warning_ignore("unused_signal")
signal item_crafted(recipe_id: String, result_item: String, amount: int, is_first_time: bool)
@warning_ignore("unused_signal")
signal crafting_station_requested(station_id: String)
@warning_ignore("unused_signal")
signal hotbar_changed()
@warning_ignore("unused_signal")
signal friendship_changed(species_id: String, hearts: int, delta: int)
@warning_ignore("unused_signal")
signal orders_changed()
@warning_ignore("unused_signal")
signal order_board_requested()
@warning_ignore("unused_signal")
signal wild_popushok_groomed(species_id: String, care_item_id: String)
@warning_ignore("unused_signal")
signal nest_decor_changed(decor_id: String, placed: bool)
@warning_ignore("unused_signal")
signal nest_decor_requested()
@warning_ignore("unused_signal")
signal wardrobe_changed()
@warning_ignore("unused_signal")
signal salon_wardrobe_requested()
@warning_ignore("unused_signal")
signal minigame_requested(game_id: String)
@warning_ignore("unused_signal")
signal garden_requested()
@warning_ignore("unused_signal")
signal mailbox_requested()
@warning_ignore("unused_signal")
signal festival_changed(active: bool)
@warning_ignore("unused_signal")
signal weather_changed(weather_id: String)
@warning_ignore("unused_signal")
signal companion_changed(species_id: String)
@warning_ignore("unused_signal")
signal fast_travel_requested(zone_id: String)
@warning_ignore("unused_signal")
signal zone_changed(zone_id: String)
@warning_ignore("unused_signal")
signal album_requested()
@warning_ignore("unused_signal")
signal photo_mode_requested()
@warning_ignore("unused_signal")
signal achievement_unlocked(achievement_id: String)
@warning_ignore("unused_signal")
signal photo_captured(photo_entry: Dictionary)
@warning_ignore("unused_signal")
signal swamp_master_requested(tab_idx: int)
@warning_ignore("unused_signal")
signal swamp_master_perch_requested()
@warning_ignore("unused_signal")
signal dragon_castle_requested(tab_idx: int)
@warning_ignore("unused_signal")
signal otsi_braid_perch_requested()
@warning_ignore("unused_signal")
signal castle_theater_play_requested()
@warning_ignore("unused_signal")
signal yard_decor_changed()
@warning_ignore("unused_signal")
signal build_mode_requested(zone_kind: String)
@warning_ignore("unused_signal")
signal picnic_requested()
@warning_ignore("unused_signal")
signal flute_requested()
@warning_ignore("unused_signal")
signal flute_played(origin: Vector2, note_index: int, freq: float, melody_name: String)
@warning_ignore("unused_signal")
signal toy_spawn_requested(toy_kind: String)
@warning_ignore("unused_signal")
signal cauldron_requested()
@warning_ignore("unused_signal")
signal trader_requested()
@warning_ignore("unused_signal")
signal garden_changed()
@warning_ignore("unused_signal")
signal phase_changed(phase: String)
@warning_ignore("unused_signal")
signal sandbox_buff_changed(buff_id: String, remaining_sec: float)
@warning_ignore("unused_signal")
signal nest_furniture_changed()
@warning_ignore("unused_signal")
signal nest_theme_changed(theme_id: String)
@warning_ignore("unused_signal")
signal tea_party_invite_requested(species_ids: Array)
@warning_ignore("unused_signal")
signal season_changed(season_id: String)
@warning_ignore("unused_signal")
signal water_treasure_caught(treasure_id: String)
@warning_ignore("unused_signal")
signal coronation_state_changed(is_coronated: bool)
@warning_ignore("unused_signal")
signal day_changed(day_of_season: int, season_id: String, total_days: int, year: int)
@warning_ignore("unused_signal")
signal calendar_event_changed(event_id: String)
@warning_ignore("unused_signal")
signal calendar_requested(tab_idx: int)
@warning_ignore("unused_signal")
signal gift_wrapped(wrap_entry: Dictionary)
@warning_ignore("unused_signal")
signal birthday_celebrated(species_id: String, is_player_birthday: bool)
@warning_ignore("unused_signal")
signal dungeon_progress_changed()


func _enter_tree() -> void:
	_register_default_inputs()


func _register_default_inputs() -> void:
	var bindings := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"puff": [KEY_SPACE],
		"groom": [KEY_R],
		"nap": [KEY_Z],
		"interact": [KEY_E, KEY_ENTER],
		"eat_berry": [KEY_1],
		"toggle_night": [KEY_N],
		"toggle_mute": [KEY_M],
		"quick_save": [KEY_F5],
		"quick_load": [KEY_F9],
		"toggle_journal": [KEY_J, KEY_TAB],
		"toggle_pause": [KEY_ESCAPE],
		"toggle_flight": [KEY_F],
		"photo_mode": [KEY_P],
		"toggle_sandbox": [KEY_V],
		"toggle_build": [KEY_B],
		"toggle_flute": [KEY_Q],
		"toggle_calendar": [KEY_K],
		"hotbar_1": [KEY_1],
		"hotbar_2": [KEY_2],
		"hotbar_3": [KEY_3],
		"hotbar_4": [KEY_4],
		"hotbar_5": [KEY_5],
		"hotbar_6": [KEY_6],
	}
	for action_name in bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			for keycode in bindings[action_name]:
				var ev := InputEventKey.new()
				ev.physical_keycode = keycode
				InputMap.action_add_event(action_name, ev)
