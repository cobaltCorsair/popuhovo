class_name PopuhovoVillageScene
extends Node2D

## Playable Popuhovo Village combining all 5 canonical multi-story nests,
## macro-scaled (216..260 px) ancient trees across 5 species, cozy village props,
## organic sandy-mossy lanes, and wild berry foraging edges with 6-nearest night lighting.

const MAX_LIGHTS := 32
const LIGHT_CULL_DIST_SQ := 540.0 * 540.0
const PARTICLE_CULL_DIST_SQ := 440.0 * 440.0

const HEAVY_UI_MODALS: Dictionary = {
	"JournalModal": true,
	"PuhflixOverlay": true,
	"SalonWardrobeModal": true,
	"MinigamesModal": true,
	"GreenhouseGardenModal": true,
	"PostboxModal": true,
	"AlbumModal": true,
	"CalendarModal": true,
	"SwampMasterModal": true,
	"DragonCastleModal": true,
	"WanderingTraderModal": true,
	"EndlessHubModal": true,
	"LoreActivitiesModal": true,
	"CouncilModal": true,
	"PuhVestnikModal": true,
	"SchoolLessonModal": true,
	"BelyashMinigameOverlay": true,
	"OrchestraModal": true,
	"WashTrepuhOverlay": true,
	"DarkSideTrepuhOverlay": true,
	"DaySummaryOverlay": true,
	"MorningFairOverlay": true,
	"VillageUpgradeModal": true,
	"MuseumDonateModal": true,
	"CompanionFlockModal": true,
	"PauseMenu": true,
}

const HEAVY_MAIN_MODALS: Dictionary = {
	"DonWorkshopModal": true,
	"SpiritWitchModal": true,
	"LilacDatesModal": true,
	"MischiefEventsOverlay": true,
	"CulinaryWorkshopModal": true,
	"MusicBoxModal": true,
	"CatchTrepuhOverlay": true,
}
const TEX_MEADOW := "res://assets/placeholder/glade_nest/glade_meadow_tiles.png"
const TEX_PATHS_OVERLAY := "res://assets/placeholder/glade_nest/popuhovo_paths_overlay.png"
const TEX_STONES := "res://assets/placeholder/glade_nest/stepping_stones.png"
const TEX_BOULDER := "res://assets/placeholder/glade_nest/mossy_boulder.png"
const TEX_SMALL_ROCK := "res://assets/placeholder/glade_nest/mossy_rock_small.png"
const TEX_FERN := "res://assets/placeholder/glade_nest/fern.png"
const TEX_WILDFLOWERS := "res://assets/placeholder/glade_nest/wildflowers.png"
const TEX_SHRUB := "res://assets/placeholder/glade_nest/forest_shrub.png"
const TEX_FISHING_SIGNPOST: Texture2D = preload("res://assets/original/ui/fishing_signpost.png")
const TEX_PROP_PUHYOLKA: Texture2D = preload("res://assets/original/festivals/prop_puhyolka.png")
const TEX_PROP_MAYPOLE: Texture2D = preload("res://assets/original/festivals/prop_maypole.png")
const TEX_PROP_PUMPKIN_LANTERN: Texture2D = preload("res://assets/original/festivals/prop_pumpkin_lantern.png")
const TEX_PROP_TREPUH_EFFIGY: Texture2D = preload("res://assets/original/festivals/prop_trepuh_effigy.png")
const TEX_PROP_BIRTHDAY_TABLE: Texture2D = preload("res://assets/original/festivals/prop_birthday_table.png")
const TEX_PROP_GIFT_BOOTH: Texture2D = preload("res://assets/original/festivals/prop_gift_booth.png")
const TEX_FEST_ARCH_SPRING: Texture2D = preload("res://assets/original/festivals/fest_arch_spring.png")
const TEX_FEST_ARCH_AUTUMN: Texture2D = preload("res://assets/original/festivals/fest_arch_autumn.png")
const TEX_FEST_ARCH_WINTER: Texture2D = preload("res://assets/original/festivals/fest_arch_winter.png")
const TEX_FEST_TREAT_STALL: Texture2D = preload("res://assets/original/festivals/fest_treat_stall.png")
const TEX_ICON_BABY_RATTLE: Texture2D = preload("res://assets/original/icons/icon_baby_rattle.png")
const TEX_ICON_HUMAN_BELL: Texture2D = preload("res://assets/original/icons/icon_human_bell.png")
const TEX_ICON_ICE_SKATES: Texture2D = preload("res://assets/original/icons/icon_ice_skates.png")
const TEX_WINTER_ROOT_CELLAR: Texture2D = preload("res://assets/original/props/mw11_village_root_cellar.png")
const TEX_PANTRY_JAM_JARS: Texture2D = preload("res://assets/original/props/mw11_pantry_jam_jars.png")
const TEX_PANTRY_POTATOES_SHROOMS: Texture2D = preload("res://assets/original/props/mw11_pantry_potatoes_shrooms.png")
const TEX_PANTRY_FROST_BERRIES: Texture2D = preload("res://assets/original/props/mw11_pantry_frost_berries.png")
const TEX_ORDER_BOARD: Texture2D = preload("res://assets/original/props/mw12_order_board.png")
const TEX_NURSERY_CRADLE: Texture2D = preload("res://assets/original/interior/prop_nursery_cradle_nest.png")
const VillageSocialDirectorScript := preload("res://src/world/VillageSocialDirector.gd")

const GIFT_BOOTH_POS := Vector2(964.0, 604.0)
const BABY_NURSERY_CRADLE_POS := Vector2(636.0, 464.0)
const FESTIVAL_CENTERPIECE_POS := Vector2(848.0, 584.0)
const BIRTHDAY_TABLE_DUAL_POS := Vector2(708.0, 604.0)
const FESTIVAL_ARCH_POS := Vector2(846.0, 532.0)
const FESTIVAL_FEAST_STALL_POS := Vector2(716.0, 558.0)
const HUMAN_ALTAR_GIFT_POS := Vector2(798.0, 194.0)
const WINTER_ICE_RINK_POS := Vector2(1356.0, 618.0)
const ICE_RINK_INTERACT_POS := Vector2(1332.0, 622.0)
const WINTER_ROOT_CELLAR_POS := Vector2(1312.0, 366.0)

const FESTIVAL_GUEST_DIALOGUES: Dictionary = {
	"strawberry_popuh": "festival_guest_strawberry",
	"solar_popuh": "festival_guest_solar",
	"blueberry_popuh": "festival_guest_blueberry",
	"lingon_popuh": "festival_guest_lingon",
	"pine_snezhik": "festival_guest_pine",
	"marsh_popuh": "marsh_keeper_greet",
	"healer_popuh": "festival_guest_healer",
	"frost_elder": "snow_elder_greet",
	"aurora_snezhik": "snow_aurora_greet",
	"fire_popuh": "fire_popuh_greet",
	"mint_popuh": "mint_school_greet",
	"gnezdyuh": "gnezdyuh_sandbox_greet",
	"snezhik": "trepuh_clean",
}

const DEFAULT_FESTIVAL_GUESTS: Array[String] = [
	"strawberry_popuh",
	"solar_popuh",
	"blueberry_popuh",
	"lingon_popuh",
	"pine_snezhik",
	"marsh_popuh",
	"healer_popuh",
	"frost_elder",
]

const PLAYER_BIRTHDAY_GUESTS: Array[String] = [
	"gnezdyuh",
	"snezhik",
	"strawberry_popuh",
	"solar_popuh",
	"blueberry_popuh",
	"fire_popuh",
]

const NEST_DIR := "res://assets/placeholder/glade_nest/"
const DECO_BUSH_DIR := "res://assets/placeholder/glade_nest/bushes/"
const VILLAGE_DIR := "res://assets/placeholder/glade_nest/village/"

const TREE_PATHS := {
	"oak": "res://assets/placeholder/glade_nest/giant_tree.png",
	"willow": "res://assets/placeholder/glade_nest/tree_willow_mossy.png",
	"birch": "res://assets/placeholder/glade_nest/tree_birch_tall.png",
	"pine": "res://assets/placeholder/glade_nest/tree_pine_ancient.png",
	"blossom": "res://assets/placeholder/glade_nest/tree_blossom_elder.png",
	"maple": "res://assets/placeholder/glade_nest/tree_maple_amber.png",
	"leaning": "res://assets/placeholder/glade_nest/tree_gnarled_leaning.png",
	"rowan": "res://assets/placeholder/glade_nest/tree_rowan_berries.png",
	"scots_pine": "res://assets/placeholder/glade_nest/tree_scots_pine.png",
}

const NEST_PATHS := {
	"royal": "nest_royal_snezhik.png",
	"kindergarten": "nest_gnezdyuh_kindergarten.png",
	"kindergarten_twin": "nest_kindergarten_twin.png",
	"herbalist": "nest_herbalist_healer.png",
	"mushroom_healer": "nest_mushroom_healer.png",
	"post": "nest_post_office.png",
	"pumpkin": "nest_pumpkin_autumn.png",
	"stump_bakery": "nest_stump_bakery.png",
	"burrow_low": "nest_burrow_low.png",
}

const DECO_BUSH_TYPES := {
	"lilac": true,
	"herbs_mint": true,
	"rosehip": true,
	"hazelnut": true,
	"bramble": true,
	"bog_mushrooms": true,
	"giant_fern": true,
	"bog_cotton_reeds": true,
	"white_blossom_shrub": true,
	"burdock_leaves": true,
	"sea_buckthorn": true,
	"clover_bluebells": true,
}

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.5

var _map_w: int = 52
var _map_h: int = 36
var _ysort: Node2D
var _light_overlay: ColorRect
var _light_mat: ShaderMaterial
var _cloud_layer: Node2D
var _cloud_redraw_accum: float = 0.0
var _weather_overlay: WeatherOverlay
var _festival_decor: PuhstevalDecor
var _festival_guest_nodes: Array[Node2D] = []
var _festival_centerpiece_node: FestivalCenterpieceInteractable
var _birthday_table_node: BirthdayTableInteractable
var _festival_arch_node: PlazaFestivalArch
var _festival_feast_stall_node: FestivalFeastStallInteractable
var _plaza_north_fence: StaticBody2D
var _gift_booth_node: GiftBoothInteractable
var _winter_root_cellar_node: WinterRootCellarInteractable
var _fireflies: CPUParticles2D
var _falling_leaves: CPUParticles2D
var _wildlife: AmbientWildlife
var _zones: Array = []
var _zone_entries: Array[Dictionary] = []
var _zone_check_accum: float = 0.0
var _current_zone_id: String = "zone_village"
var _wipe_timer: float = 0.0
var _clock: float = 0.0
var _ui_locked: bool = false
var _world_paused_by_modal: bool = false
var _cullable_particles: Array[CPUParticles2D] = []
var _particles_gathered: bool = false
var _particle_cull_accum: float = 0.0
var _sandbox_dug: bool = false
var _greenhouse_picks: int = 0
var _school_graduated: bool = false
var _tree_entries: Array[Dictionary] = []
var _npc_nodes: Array[Node2D] = []
var _snezhinka_npc: NpcPopushok
var _swamp_master_npc: Node2D
var _cornelius_finale_actor: CorneliusFinaleActor
var _tummy_rumble_triggered: bool = false
var _squeak_triggered: bool = false
var _pending_squeak_dialogue: bool = false
var _canopy_xray_all: bool = false
var _cam_pan_offset: Vector2 = Vector2.ZERO
var _is_dragging_map: bool = false
var _yard_decor: YardDecorLayer
var _world_garden: WorldGardenPlots
var _weather_events: WeatherWorldEvents
var _sandbox_toys: SandboxWorldToys
var _village_decrees: VillageDecreesLayer
var _pea_chaos_event: PeaChaosEvent
var _social_director: VillageSocialDirectorScript
var _dynamic_companion_node: NpcPopushok
var _puhpix_clue_nodes: Array[PuhPixClueInteractable] = []
var _human_altar_gift_node: HumanAltarGiftInteractable
var _pond_bodies: Array[StaticBody2D] = []
var _winter_pond_rink: Node2D
var _winter_ice_rink_node: WinterIceRinkNode
var _ice_rink_interactable: IceRinkInteractable
var _world_juice: Node2D
var _village_upgrades: Node2D
var _world_adventures: Node2D
var _companion_flock: Node2D

## Static night light entries: Vector4(world_x, world_y, radius, base_intensity) + color + flicker flag
var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []


class NestDoorInteractable extends Node2D:
	var nest_id: String = "royal"
	var variant: String = "royal"
	var prompt_key: String = ""
	var return_pos: Vector2 = Vector2.ZERO

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		if nest_id == "kindergarten" and FluffSystem.story_stage == 3:
			return DataRegistry.loc("PROMPT_ENTER_NURSERY_ESCORT")
		if not FluffSystem.is_nest_unlocked(nest_id):
			var base_p: String = DataRegistry.loc(prompt_key) if not prompt_key.is_empty() else DataRegistry.loc("PROMPT_ENTER_NEST")
			return "%s (ещё не время)" % base_p
		if nest_id == "stump_bakery" and FluffSystem.pie_festival_quest_stage == 1 and FluffSystem.can_bake_festival_pie():
			return DataRegistry.loc("PROMPT_BAKE_FESTIVAL_PIE")
		if not prompt_key.is_empty():
			return DataRegistry.loc(prompt_key)
		return DataRegistry.loc("PROMPT_ENTER_NEST")

	func interact(player: Node) -> void:
		if not FluffSystem.is_nest_unlocked(nest_id):
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_nest_lock_hint(nest_id))
			return
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("greet", 0.35, global_position)
		if nest_id == "stump_bakery" and FluffSystem.pie_festival_quest_stage == 1 and FluffSystem.can_bake_festival_pie():
			EventBus.dialogue_requested.emit("pie_festival_bake", self)
			return
		var req_feature := ""
		match nest_id:
			"salon":
				req_feature = "salon"
			"greenhouse":
				req_feature = "greenhouse"
			"school":
				req_feature = "school"
			"wigwam":
				req_feature = "wigwam"
			"stump_bakery":
				req_feature = "bakery"
		if not req_feature.is_empty() and not FluffSystem.is_feature_unlocked(req_feature):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint(req_feature))
			return
		EventBus.nest_enter_requested.emit(nest_id, variant, return_pos)


class TravelGateInteractable extends Node2D:
	var destination_id: String = "crystal_shore"
	var prompt_key: String = "PROMPT_TRAVEL_CRYSTAL"
	var return_pos: Vector2 = Vector2.ZERO
	var required_arc: int = 1
	var locked_toast_key: String = ""

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 26.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

		var visited_flag := "arc%d_visited" % required_arc
		if required_arc >= 2 and required_arc <= 6:
			var beacon := QuestBeacon.new()
			beacon.base_y = -78.0
			beacon.hide_when_flag = visited_flag
			beacon.only_when_arc = required_arc
			beacon.require_arc2_intro = (required_arc == 2)
			beacon.fill_color = Color(0.62, 1.0, 0.84, 0.96)
			beacon.glow_color = Color(1.0, 0.88, 0.40, 0.46)
			add_child(beacon)

	func get_prompt() -> String:
		if destination_id.contains("dungeon") and not FluffSystem.is_feature_unlocked("dungeon"):
			return "%s (ещё не время — откроется по заданиям)" % DataRegistry.loc(prompt_key)
		if not FluffSystem.is_gate_unlocked(required_arc):
			return "%s (ещё не время — откроется по сюжету)" % DataRegistry.loc(prompt_key)
		return DataRegistry.loc(prompt_key)

	func interact(p: Node) -> void:
		if destination_id.contains("dungeon") and not FluffSystem.is_feature_unlocked("dungeon"):
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("dungeon"))
			return
		if not FluffSystem.is_gate_unlocked(required_arc):
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			if destination_id == "crystal_shore" and FluffSystem.story_arc == 2 and not FluffSystem.is_arc2_intro_complete():
				EventBus.toast_message.emit("Ещё не время — сначала познакомься с Хозяином Болот, Клубничной и Черничным, и они откроют дорогу на Хрустальный берег!")
				return
			var key := locked_toast_key if not locked_toast_key.is_empty() else "TOAST_GATE_LOCKED_GENERIC"
			EventBus.toast_message.emit(DataRegistry.loc(key))
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.45, global_position)
		EventBus.travel_requested.emit(destination_id, return_pos)


class SuetunWitnessBeacon extends QuestBeacon:
	func sync_visibility() -> void:
		super.sync_visibility()
		var unlocked: bool = (
			(FluffSystem.story_arc >= 2 and FluffSystem.has_arc_flag("arc2_swamp_talked"))
			or FluffSystem.story_arc >= 3
			or FluffSystem.sandbox_all_unlocked
		)
		visible = unlocked and not FluffSystem.has_arc_flag("witness_suetun_done")
		if visible and _vis != null and _vis.is_on_screen():
			_on_screen = true
			queue_redraw()


class CorneliusFinaleActor extends StaticBody2D:
	const SPRITE_PATH := "res://assets/original/sprites/species/cornelius_48x64.png"

	var species_id: String = "cornelius"
	var _sprite: Sprite2D
	var _mist: CPUParticles2D
	var _dandelion_burst: CPUParticles2D
	var _beacon: QuestBeacon
	var _col: CollisionShape2D
	var _interact_area: Area2D
	var _vis: VisibleOnScreenNotifier2D
	var _anim_clock: float = 0.0
	var _has_tex: bool = false
	var _on_screen: bool = false
	var _fading_out: bool = false
	var _finale_burst_played: bool = false
	var _fade_tween: Tween = null
	var _silhouette_alpha: float = 1.0

	func _ready() -> void:
		if name.is_empty():
			name = "CorneliusFinaleActor"
		collision_layer = 1
		collision_mask = 0
		y_sort_enabled = false

		_col = CollisionShape2D.new()
		var cs := CircleShape2D.new()
		cs.radius = 6.5
		_col.shape = cs
		_col.position = Vector2(0.0, -2.0)
		add_child(_col)

		_interact_area = Area2D.new()
		_interact_area.collision_layer = 4
		_interact_area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var acs := CircleShape2D.new()
		acs.radius = 20.0
		acol.shape = acs
		acol.position = Vector2(0.0, -4.0)
		_interact_area.add_child(acol)
		add_child(_interact_area)

		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(SPRITE_PATH):
			var tex: Texture2D = load(SPRITE_PATH) as Texture2D
			if tex != null:
				_sprite.texture = tex
				_sprite.hframes = 4
				_sprite.frame = 0
				_sprite.scale = Vector2(1.12, 1.12)
				_sprite.offset = Vector2(0.0, -29.0)
				_has_tex = true
		add_child(_sprite)

		_mist = CPUParticles2D.new()
		_mist.position = Vector2(0.0, -22.0)
		_mist.amount = 8
		_mist.lifetime = 2.6
		_mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_mist.emission_sphere_radius = 15.0
		_mist.gravity = Vector2(-2.0, -5.0)
		_mist.initial_velocity_min = 2.0
		_mist.initial_velocity_max = 6.0
		_mist.scale_amount_min = 2.4
		_mist.scale_amount_max = 4.6
		_mist.color = Color(0.62, 0.68, 0.90, 0.40)
		SparkleFx.style(_mist, "steam")
		_mist.emitting = false
		add_child(_mist)

		_dandelion_burst = CPUParticles2D.new()
		_dandelion_burst.position = Vector2(0.0, -28.0)
		_dandelion_burst.one_shot = true
		_dandelion_burst.emitting = false
		_dandelion_burst.explosiveness = 0.86
		_dandelion_burst.amount = 34
		_dandelion_burst.lifetime = 1.55
		_dandelion_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_dandelion_burst.emission_sphere_radius = 14.0
		_dandelion_burst.gravity = Vector2(10.0, -18.0)
		_dandelion_burst.initial_velocity_min = 18.0
		_dandelion_burst.initial_velocity_max = 52.0
		_dandelion_burst.spread = 180.0
		_dandelion_burst.scale_amount_min = 1.6
		_dandelion_burst.scale_amount_max = 3.2
		_dandelion_burst.color = Color(1.0, 0.92, 0.52, 0.96)
		SparkleFx.style(_dandelion_burst, "star")
		add_child(_dandelion_burst)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Барьер · Корнелий [E]"
		_beacon.base_y = -76.0
		_beacon.require_flag = "larn_cornelius_deduced"
		_beacon.hide_when_flag = "barrier_finale_done"
		_beacon.fill_color = Color(1.0, 0.88, 0.42, 0.96)
		_beacon.glow_color = Color(0.72, 0.62, 1.0, 0.52)
		_beacon.label_color = Color(1.0, 0.94, 0.76)
		add_child(_beacon)

		_vis = VisibleOnScreenNotifier2D.new()
		_vis.rect = Rect2(-56.0, -88.0, 112.0, 104.0)
		_vis.screen_entered.connect(_on_screen_entered)
		_vis.screen_exited.connect(_on_screen_exited)
		add_child(_vis)
		_on_screen = _vis.is_on_screen()

		EventBus.onboarding_progression_changed.connect(_on_progression_changed)
		EventBus.story_arc_changed.connect(_on_story_arc_changed)
		_finale_burst_played = FluffSystem.has_arc_flag("barrier_finale_done")
		sync_finale_state(true)

	func _exit_tree() -> void:
		if EventBus.onboarding_progression_changed.is_connected(_on_progression_changed):
			EventBus.onboarding_progression_changed.disconnect(_on_progression_changed)
		if EventBus.story_arc_changed.is_connected(_on_story_arc_changed):
			EventBus.story_arc_changed.disconnect(_on_story_arc_changed)

	func _on_screen_entered() -> void:
		_on_screen = true
		if _mist != null and visible and not _fading_out:
			_mist.emitting = true

	func _on_screen_exited() -> void:
		_on_screen = false
		if _mist != null:
			_mist.emitting = false

	func _on_progression_changed() -> void:
		sync_finale_state(false)

	func _on_story_arc_changed(_cur: int, _done: int) -> void:
		sync_finale_state(false)

	func sync_finale_state(instant: bool = false) -> void:
		var ready: bool = FluffSystem.is_cornelius_barrier_finale_ready()
		if ready:
			if _fade_tween != null and _fade_tween.is_valid():
				_fade_tween.kill()
				_fade_tween = null
			_fading_out = false
			_finale_burst_played = false
			_silhouette_alpha = 1.0
			if _sprite != null:
				_sprite.modulate = Color.WHITE
			visible = true
			process_mode = Node.PROCESS_MODE_INHERIT
			if _col != null:
				_col.set_deferred("disabled", false)
			if _interact_area != null:
				_interact_area.set_deferred("monitoring", true)
				_interact_area.set_deferred("monitorable", true)
			if _mist != null:
				_mist.emitting = _on_screen
			if _beacon != null:
				_beacon.sync_visibility()
			queue_redraw()
			return

		if not instant and visible and FluffSystem.has_arc_flag("barrier_finale_done") and not _finale_burst_played:
			_trigger_finale_vanish()
			return

		if _fading_out:
			return

		_finale_burst_played = FluffSystem.has_arc_flag("barrier_finale_done")
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
		if _col != null:
			_col.set_deferred("disabled", true)
		if _interact_area != null:
			_interact_area.set_deferred("monitoring", false)
			_interact_area.set_deferred("monitorable", false)
		if _mist != null:
			_mist.emitting = false

	func _trigger_finale_vanish() -> void:
		_finale_burst_played = true
		_fading_out = true
		if _col != null:
			_col.set_deferred("disabled", true)
		if _interact_area != null:
			_interact_area.set_deferred("monitoring", false)
			_interact_area.set_deferred("monitorable", false)
		if _mist != null:
			_mist.emitting = false
		if _beacon != null:
			_beacon.visible = false
		if _dandelion_burst != null:
			_dandelion_burst.restart()
			_dandelion_burst.emitting = true
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_fade_tween = create_tween()
		if _sprite != null and _has_tex:
			_fade_tween.tween_property(_sprite, "modulate:a", 0.0, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			_fade_tween.tween_method(func(a: float) -> void:
				_silhouette_alpha = a
				queue_redraw()
			, 1.0, 0.0, 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var finish_timer := get_tree().create_timer(1.65)
		finish_timer.timeout.connect(func() -> void:
			if not is_instance_valid(self) or not _fading_out:
				return
			_fading_out = false
			visible = false
			process_mode = Node.PROCESS_MODE_DISABLED
		)

	func _draw() -> void:
		var a: float = _sprite.modulate.a if (_sprite != null and _has_tex) else _silhouette_alpha
		if a <= 0.01:
			return
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2(0.0, 2.0), 10.5, Color(0.08, 0.08, 0.16, 0.34 * a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not _has_tex:
			# Minimalist fallback cloaked lantern silhouette if sprite is still being generated
			var cloak := PackedVector2Array([
				Vector2(-8.0, 0.0), Vector2(-6.0, -24.0), Vector2(0.0, -32.0),
				Vector2(6.0, -24.0), Vector2(8.0, 0.0),
			])
			draw_colored_polygon(cloak, Color(0.18, 0.20, 0.30, 0.94 * a))
			draw_circle(Vector2(0.0, -31.0), 5.0, Color(0.24, 0.26, 0.36, 0.96 * a))
			draw_circle(Vector2(7.0, -18.0), 4.0, Color(1.0, 0.84, 0.40, 0.45 * a))
			draw_circle(Vector2(7.0, -18.0), 2.0, Color(1.0, 0.92, 0.60, 0.92 * a))

	func _process(delta: float) -> void:
		if not visible or not _on_screen:
			return
		_anim_clock += delta
		if _sprite != null and _has_tex and not _fading_out:
			var cyc: float = fmod(_anim_clock, 3.6)
			if cyc < 1.6:
				_sprite.frame = 0
			elif cyc < 2.2:
				_sprite.frame = 1
			elif cyc < 2.9:
				_sprite.frame = 2
			else:
				_sprite.frame = 3

	func get_prompt() -> String:
		return "[E] Поговорить с Мастером Корнелием у Барьера"

	func get_prompt_text() -> String:
		return get_prompt()

	func interact(p: Node = null) -> void:
		if _fading_out or not FluffSystem.is_cornelius_barrier_finale_ready():
			return
		if _sprite != null and _has_tex and p is Node2D:
			var dx: float = (p as Node2D).global_position.x - global_position.x
			_sprite.flip_h = dx < -4.0
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.85, global_position)
		AudioSystem.play_story_chime()
		EventBus.dialogue_requested.emit("barrier_finale_cornelius", self)


class NestTransitionController extends Node:
	var village: PopuhovoVillageScene
	var _interior: Node2D
	var _travel: ParallaxTravelScene
	var _remote_zone: Node2D
	var _remote_zone_id: String = ""
	var _fade_rect: ColorRect
	var _busy: bool = false
	var _return_pos: Vector2 = Vector2.ZERO
	var _travel_return_pos: Vector2 = Vector2(1542.0, 560.0)
	var _first_exit_hint_pending: bool = false
	var _discover_accum: float = 0.0

	func _ready() -> void:
		var layer := CanvasLayer.new()
		layer.name = "NestTransitionLayer"
		layer.layer = 20
		add_child(layer)

		_fade_rect = ColorRect.new()
		_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_fade_rect.color = Color(0.06, 0.04, 0.03, 0.0)
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_fade_rect)

		EventBus.nest_enter_requested.connect(_on_enter_requested)
		EventBus.school_classroom_enter_requested.connect(_on_school_classroom_enter_requested)
		EventBus.museum_enter_requested.connect(_on_museum_enter_requested)
		EventBus.wigwam_enter_requested.connect(_on_wigwam_enter_requested)
		EventBus.hot_springs_enter_requested.connect(_on_hot_springs_enter_requested)
		EventBus.nest_exit_requested.connect(_on_exit_requested)
		EventBus.museum_exit_requested.connect(_on_exit_requested)
		EventBus.wigwam_exit_requested.connect(_on_exit_requested)
		EventBus.hot_springs_exit_requested.connect(_on_exit_requested)
		EventBus.rose_kingdom_travel_requested.connect(_on_rose_kingdom_travel_requested)
		EventBus.travel_requested.connect(_on_travel_requested)
		EventBus.fast_travel_requested.connect(_on_fast_travel_requested)
		EventBus.map_teleport_requested.connect(_on_map_teleport_requested)
		EventBus.new_game_started.connect(_on_new_game_started)
		EventBus.game_loaded.connect(_exit_immediate)
		EventBus.return_to_title_requested.connect(_exit_immediate)
		EventBus.companion_changed.connect(_on_remote_companion_changed)

	func _exit_tree() -> void:
		if EventBus.nest_enter_requested.is_connected(_on_enter_requested):
			EventBus.nest_enter_requested.disconnect(_on_enter_requested)
		if EventBus.school_classroom_enter_requested.is_connected(_on_school_classroom_enter_requested):
			EventBus.school_classroom_enter_requested.disconnect(_on_school_classroom_enter_requested)
		if EventBus.museum_enter_requested.is_connected(_on_museum_enter_requested):
			EventBus.museum_enter_requested.disconnect(_on_museum_enter_requested)
		if EventBus.wigwam_enter_requested.is_connected(_on_wigwam_enter_requested):
			EventBus.wigwam_enter_requested.disconnect(_on_wigwam_enter_requested)
		if EventBus.hot_springs_enter_requested.is_connected(_on_hot_springs_enter_requested):
			EventBus.hot_springs_enter_requested.disconnect(_on_hot_springs_enter_requested)
		if EventBus.nest_exit_requested.is_connected(_on_exit_requested):
			EventBus.nest_exit_requested.disconnect(_on_exit_requested)
		if EventBus.museum_exit_requested.is_connected(_on_exit_requested):
			EventBus.museum_exit_requested.disconnect(_on_exit_requested)
		if EventBus.wigwam_exit_requested.is_connected(_on_exit_requested):
			EventBus.wigwam_exit_requested.disconnect(_on_exit_requested)
		if EventBus.hot_springs_exit_requested.is_connected(_on_exit_requested):
			EventBus.hot_springs_exit_requested.disconnect(_on_exit_requested)
		if EventBus.rose_kingdom_travel_requested.is_connected(_on_rose_kingdom_travel_requested):
			EventBus.rose_kingdom_travel_requested.disconnect(_on_rose_kingdom_travel_requested)
		if EventBus.travel_requested.is_connected(_on_travel_requested):
			EventBus.travel_requested.disconnect(_on_travel_requested)
		if EventBus.fast_travel_requested.is_connected(_on_fast_travel_requested):
			EventBus.fast_travel_requested.disconnect(_on_fast_travel_requested)
		if EventBus.map_teleport_requested.is_connected(_on_map_teleport_requested):
			EventBus.map_teleport_requested.disconnect(_on_map_teleport_requested)
		if EventBus.new_game_started.is_connected(_on_new_game_started):
			EventBus.new_game_started.disconnect(_on_new_game_started)
		if EventBus.game_loaded.is_connected(_exit_immediate):
			EventBus.game_loaded.disconnect(_exit_immediate)
		if EventBus.return_to_title_requested.is_connected(_exit_immediate):
			EventBus.return_to_title_requested.disconnect(_exit_immediate)
		if EventBus.companion_changed.is_connected(_on_remote_companion_changed):
			EventBus.companion_changed.disconnect(_on_remote_companion_changed)

	func _process(delta: float) -> void:
		if _busy or _travel != null or _interior != null or village == null:
			return
		_discover_accum += delta
		if _discover_accum < 0.25:
			return
		_discover_accum = 0.0
		var zid: String = ""
		var zp: Node2D = null
		if _remote_zone != null and is_instance_valid(_remote_zone) and not _remote_zone_id.is_empty():
			if _remote_zone_id == "endless_burrows":
				return
			zid = _remote_zone_id
			var zp_var: Variant = _remote_zone.get("player")
			if zp_var is Node2D and is_instance_valid(zp_var as Node2D):
				zp = zp_var as Node2D
		elif village.visible and village.player != null and is_instance_valid(village.player):
			zid = "village"
			zp = village.player
		if zp == null or zid.is_empty():
			return
		for pin: Dictionary in WorldMapRegistry.get_zone_pins(zid):
			var pid: String = str(pin.get("id", ""))
			if pid.is_empty() or FluffSystem.is_map_spot_discovered(zid, pid):
				continue
			var wpos: Vector2 = pin.get("world_pos", Vector2.ZERO) as Vector2
			var rad: float = float(pin.get("discover_radius", 92.0))
			if zp.position.distance_to(wpos) <= rad:
				FluffSystem.discover_map_spot(zid, pid, str(pin.get("label", pid)), false)
				break

	func _on_rose_kingdom_travel_requested() -> void:
		_on_fast_travel_requested("rose_kingdom")

	func _on_new_game_started() -> void:
		if _interior != null:
			_exit_immediate()
		if village == null:
			return
		var spawn_out := Vector2(582.0, 506.0)
		if village.player != null:
			village.player.position = spawn_out
			village.player.set_flying(false, false)
		_return_pos = spawn_out
		_first_exit_hint_pending = true
		_busy = true
		_fade_rect.color.a = 0.85

		village.set_village_active(false)
		var ni_start := NestInteriorScene.new()
		ni_start.name = "NestInteriorScene"
		ni_start.nest_id = "kindergarten"
		ni_start.nest_variant = "kindergarten_twin"
		ni_start.initial_spawn_pos = Vector2(174.0, 140.0)
		ni_start.initial_facing_x = -1.0
		_interior = ni_start
		village.get_parent().add_child(_interior)
		if village.get_parent() != null:
			village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.30)
		await tw_in.finished
		_busy = false
		FluffSystem.intro_seen = true

		# Play illustrated storybook opening «Попухово. Начало» before starting nursery dialogue
		EventBus.story_cutscene_requested.emit("popuhovo_origin")
		var finished_cid := ""
		while finished_cid != "popuhovo_origin":
			finished_cid = await EventBus.story_cutscene_finished
			if not is_instance_valid(self) or _interior == null:
				return

		if is_instance_valid(_interior) and _interior is NestInteriorScene:
			var ni_ref := _interior as NestInteriorScene
			if ni_ref.player != null and ni_ref.player.has_method("play_interaction_emote"):
				ni_ref.player.play_interaction_emote("play", 1.1)
			var g_npc := ni_ref.get_node_or_null("Npc_gnezdyuh")
			if g_npc == null and ni_ref._ysort != null:
				g_npc = ni_ref._ysort.get_node_or_null("Npc_gnezdyuh")
			if g_npc != null and "visual" in g_npc and g_npc.visual != null:
				g_npc.visual.play_action("greet", 1.0, 1.0)
		EventBus.dialogue_requested.emit("intro_wings_ready", null)

	func _on_enter_requested(nest_id: String, variant: String, return_pos: Vector2) -> void:
		if nest_id == "wigwam":
			_on_wigwam_enter_requested(return_pos)
			return
		if _busy or _interior != null or village == null:
			return
		var pin_map: Dictionary = {
			"greenhouse": "magic_greenhouse",
			"salon": "salon_puhmuh",
			"wigwam": "spirit_wigwam",
			"school": "school_house",
		}
		var disc_pin_id: String = str(pin_map.get(nest_id, nest_id))
		if not WorldMapRegistry.get_pin("village", disc_pin_id).is_empty():
			FluffSystem.discover_map_spot("village", disc_pin_id, "", false)
		_busy = true
		_return_pos = return_pos
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		village.set_village_active(false)
		var ni_enter := NestInteriorScene.new()
		ni_enter.name = "NestInteriorScene"
		ni_enter.nest_id = nest_id
		ni_enter.nest_variant = variant
		_interior = ni_enter
		village.get_parent().add_child(_interior)
		if village.get_parent() != null:
			village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_school_classroom_enter_requested(return_pos: Vector2) -> void:
		if _busy or _interior != null or village == null:
			return
		FluffSystem.discover_map_spot("village", "school_house", "", false)
		_busy = true
		_return_pos = return_pos if return_pos != Vector2.ZERO else Vector2(370.0, 232.0)
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		village.set_village_active(false)
		var cls_script: Script = load("res://src/world/SchoolClassroomScene.gd") as Script
		if cls_script != null:
			var cls_inst: Variant = cls_script.new()
			if cls_inst is Node2D:
				var cls_node: Node2D = cls_inst as Node2D
				cls_node.name = "SchoolClassroomScene"
				if cls_node.has_method("setup_classroom"):
					cls_node.call("setup_classroom", _return_pos)
				_interior = cls_node
				village.get_parent().add_child(_interior)
				if village.get_parent() != null:
					village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_museum_enter_requested(return_pos: Vector2) -> void:
		if _busy or _interior != null or village == null:
			return
		_busy = true
		_return_pos = return_pos if return_pos != Vector2.ZERO else Vector2(706.0, 458.0)
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		village.set_village_active(false)
		var mus_script: Script = load("res://src/world/MuseumInteriorScene.gd") as Script
		if mus_script != null:
			var mus_inst: Variant = mus_script.new()
			if mus_inst is Node2D:
				var mus_node: Node2D = mus_inst as Node2D
				mus_node.name = "MuseumInteriorScene"
				if mus_node.has_method("setup_museum"):
					mus_node.call("setup_museum", _return_pos)
				_interior = mus_node
				village.get_parent().add_child(_interior)
				if village.get_parent() != null:
					village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_wigwam_enter_requested(return_pos: Vector2) -> void:
		if _busy or _interior != null or village == null:
			return
		FluffSystem.discover_map_spot("village", "spirit_wigwam", "", false)
		_busy = true
		_return_pos = return_pos if return_pos != Vector2.ZERO else Vector2(1012.0, 294.0)
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		village.set_village_active(false)
		var wig_script: Script = load("res://src/world/SpiritWigwamScene.gd") as Script
		if wig_script != null:
			var wig_inst: Variant = wig_script.new()
			if wig_inst is Node2D:
				var wig_node: Node2D = wig_inst as Node2D
				wig_node.name = "SpiritWigwamScene"
				if wig_node.has_method("setup_wigwam"):
					wig_node.call("setup_wigwam", _return_pos)
				_interior = wig_node
				village.get_parent().add_child(_interior)
				if village.get_parent() != null:
					village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_hot_springs_enter_requested(return_pos: Vector2) -> void:
		if _busy or _interior != null or village == null:
			return
		FluffSystem.discover_map_spot("village", "hot_spring", "", false)
		_busy = true
		_return_pos = return_pos if return_pos != Vector2.ZERO else Vector2(1284.0, 274.0)
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		village.set_village_active(false)
		var hs_script: Script = load("res://src/world/HotSpringsScene.gd") as Script
		if hs_script != null:
			var hs_inst: Variant = hs_script.new()
			if hs_inst is Node2D:
				var hs_node: Node2D = hs_inst as Node2D
				hs_node.name = "HotSpringsScene"
				if hs_node.has_method("setup_hot_springs"):
					hs_node.call("setup_hot_springs", _return_pos)
				_interior = hs_node
				village.get_parent().add_child(_interior)
				if village.get_parent() != null:
					village.get_parent().move_child(_interior, 1)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_exit_requested() -> void:
		if _busy or _interior == null or village == null:
			return
		_busy = true
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		_exit_immediate()

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false
		if _first_exit_hint_pending:
			_first_exit_hint_pending = false
			if village.player != null and village.player.has_method("play_interaction_emote"):
				village.player.play_interaction_emote("greet", 0.9)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_FIRST_FLIGHT_READY"))
			FluffSystem.set_story_stage(1)
			village.schedule_tummy_rumble()

	func _on_fast_travel_requested(zone_id: String) -> void:
		if _busy or _travel != null or village == null:
			return
		if _interior != null and zone_id != "underground_dungeon" and zone_id != "endless_burrows":
			_exit_immediate()
		var gate_returns: Dictionary = {
			"crystal_shore": Vector2(1506.0, 560.0),
			"sea_grotto": Vector2(1506.0, 560.0),
			"bramble_thicket": Vector2(1460.0, 932.0),
			"magic_marshes": Vector2(1490.0, 210.0),
			"snow_peaks": Vector2(560.0, 196.0),
			"dragon_castle": Vector2(302.0, 360.0),
			"human_edge": Vector2(180.0, 466.0),
			"underground_dungeon": Vector2(592.0, 332.0),
			"endless_burrows": Vector2(592.0, 332.0),
			"rose_kingdom": Vector2(660.0, 212.0),
		}
		var ret: Vector2 = _travel_return_pos
		if zone_id != "village":
			ret = gate_returns.get(zone_id, Vector2(832.0, 576.0)) as Vector2
		_on_travel_requested(zone_id, ret)


	func _decorate_remote_zone(zone: Node) -> void:
		if zone == null:
			return
		if _remote_zone_id != "underground_dungeon" and _remote_zone_id != "endless_burrows" and _remote_zone_id != "sea_grotto" and _remote_zone_id != "human_edge" and _remote_zone_id != "rose_kingdom":
			var w_ov := WeatherOverlay.new()
			w_ov.setup(Vector2(640.0, 440.0))
			zone.add_child(w_ov)
		var ysort_val: Variant = zone.get("_ysort")
		var host: Node = (ysort_val as Node) if ysort_val is Node else zone
		var toys := SandboxWorldToys.new()
		toys.name = "SandboxWorldToys"
		host.add_child(toys)
		_sync_remote_zone_companion(zone)

	func _on_remote_companion_changed(_cid: String) -> void:
		if _remote_zone != null and is_instance_valid(_remote_zone):
			_sync_remote_zone_companion(_remote_zone)

	func _sync_remote_zone_companion(zone: Node) -> void:
		if zone == null or not is_instance_valid(zone):
			return
		var ysort_val: Variant = zone.get("_ysort")
		var host: Node = (ysort_val as Node) if ysort_val is Node else zone
		for ch in host.get_children():
			if ch is NpcPopushok and ch.name.begins_with("Companion_"):
				ch.queue_free()
		var cid := FluffSystem.active_companion_id
		if cid.is_empty():
			return
		var spawn_pos := Vector2(96.0, 240.0)
		var zp_var: Variant = zone.get("player")
		if zp_var is Node2D and is_instance_valid(zp_var as Node2D):
			spawn_pos = (zp_var as Node2D).position + Vector2(-22.0, 4.0)
		var comp := NpcPopushok.new()
		comp.name = "Companion_%s" % cid
		comp.species_id = cid
		comp.dialogue_id = "gnezdyuh_sandbox_greet"
		comp.is_washed = true
		comp.is_following_player = true
		comp.position = spawn_pos
		host.add_child(comp)


	func _instantiate_underground_dungeon() -> Node2D:
		var dungeon_path: String = "res://src/world/UndergroundDungeonScene.gd"
		if ResourceLoader.exists(dungeon_path):
			var dungeon_script: Script = load(dungeon_path) as Script
			if dungeon_script != null:
				var inst: Variant = dungeon_script.new()
				if inst is Node2D:
					return inst as Node2D
		return null

	func _instantiate_endless_burrows() -> Node2D:
		var burrows_path: String = "res://src/world/EndlessBurrowsScene.gd"
		if ResourceLoader.exists(burrows_path):
			var burrows_script: Script = load(burrows_path) as Script
			if burrows_script != null:
				var inst: Variant = burrows_script.new()
				if inst is Node2D:
					return inst as Node2D
		return null

	func _instantiate_sea_grotto() -> Node2D:
		var grotto_path: String = "res://src/world/SeaGrottoScene.gd"
		if ResourceLoader.exists(grotto_path):
			var grotto_script: Script = load(grotto_path) as Script
			if grotto_script != null:
				var inst: Variant = grotto_script.new()
				if inst is Node2D:
					return inst as Node2D
		return null

	func _instantiate_human_edge() -> Node2D:
		var edge_path: String = "res://src/world/HumanEdgeScene.gd"
		if ResourceLoader.exists(edge_path):
			var edge_script: Script = load(edge_path) as Script
			if edge_script != null:
				var inst: Variant = edge_script.new()
				if inst is Node2D:
					return inst as Node2D
		return null

	func _instantiate_rose_kingdom() -> Node2D:
		var rose_path: String = "res://src/world/RoseKingdomScene.gd"
		if ResourceLoader.exists(rose_path):
			var rose_script: Script = load(rose_path) as Script
			if rose_script != null:
				var inst: Variant = rose_script.new()
				if inst is Node2D:
					return inst as Node2D
		return null

	func _activate_destination(dest_id: String, prev_remote_id: String = "") -> void:
		if dest_id == "crystal_shore":
			_remote_zone = CrystalShoreScene.new()
			_remote_zone.name = "CrystalShoreScene"
			_remote_zone_id = "crystal_shore"
			village.get_parent().add_child(_remote_zone)
			if village.get_parent() != null:
				village.get_parent().move_child(_remote_zone, 1)
			_decorate_remote_zone(_remote_zone)
			EventBus.zone_changed.emit("crystal_shore")
		elif dest_id == "sea_grotto":
			var grotto_node: Node2D = _instantiate_sea_grotto()
			if grotto_node != null:
				_remote_zone = grotto_node
				_remote_zone.name = "SeaGrottoScene"
				_remote_zone_id = "sea_grotto"
				village.get_parent().add_child(_remote_zone)
				if village.get_parent() != null:
					village.get_parent().move_child(_remote_zone, 1)
				_decorate_remote_zone(_remote_zone)
				EventBus.zone_changed.emit("sea_grotto")
			else:
				_remote_zone_id = ""
				village.set_village_active(true, Vector2(1506.0, 560.0))
		elif dest_id == "bramble_thicket":
			_remote_zone = BrambleThicketScene.new()
			_remote_zone.name = "BrambleThicketScene"
			_remote_zone_id = "bramble_thicket"
			village.get_parent().add_child(_remote_zone)
			if village.get_parent() != null:
				village.get_parent().move_child(_remote_zone, 1)
			_decorate_remote_zone(_remote_zone)
			EventBus.zone_changed.emit("bramble_thicket")
		elif dest_id == "magic_marshes":
			_remote_zone = MagicMarshesScene.new()
			_remote_zone.name = "MagicMarshesScene"
			_remote_zone_id = "magic_marshes"
			village.get_parent().add_child(_remote_zone)
			if village.get_parent() != null:
				village.get_parent().move_child(_remote_zone, 1)
			_decorate_remote_zone(_remote_zone)
			EventBus.zone_changed.emit("magic_marshes")
		elif dest_id == "snow_peaks":
			_remote_zone = SnowPeaksScene.new()
			_remote_zone.name = "SnowPeaksScene"
			_remote_zone_id = "snow_peaks"
			village.get_parent().add_child(_remote_zone)
			if village.get_parent() != null:
				village.get_parent().move_child(_remote_zone, 1)
			_decorate_remote_zone(_remote_zone)
			EventBus.zone_changed.emit("snow_peaks")
		elif dest_id == "dragon_castle":
			_remote_zone = DragonCastleScene.new()
			_remote_zone.name = "DragonCastleScene"
			_remote_zone_id = "dragon_castle"
			village.get_parent().add_child(_remote_zone)
			if village.get_parent() != null:
				village.get_parent().move_child(_remote_zone, 1)
			_decorate_remote_zone(_remote_zone)
			EventBus.zone_changed.emit("dragon_castle")
		elif dest_id == "underground_dungeon":
			var dungeon_node: Node2D = _instantiate_underground_dungeon()
			if dungeon_node != null:
				_remote_zone = dungeon_node
				_remote_zone.name = "UndergroundDungeonScene"
				_remote_zone_id = "underground_dungeon"
				village.get_parent().add_child(_remote_zone)
				if village.get_parent() != null:
					village.get_parent().move_child(_remote_zone, 1)
				_decorate_remote_zone(_remote_zone)
				EventBus.zone_changed.emit("underground_dungeon")
			else:
				_remote_zone_id = ""
				village.set_village_active(true, Vector2(592.0, 332.0))
		elif dest_id == "endless_burrows":
			var burrows_node: Node2D = _instantiate_endless_burrows()
			if burrows_node != null:
				_remote_zone = burrows_node
				_remote_zone.name = "EndlessBurrowsScene"
				_remote_zone_id = "endless_burrows"
				village.get_parent().add_child(_remote_zone)
				if village.get_parent() != null:
					village.get_parent().move_child(_remote_zone, 1)
				_decorate_remote_zone(_remote_zone)
				EventBus.zone_changed.emit("endless_burrows")
			else:
				_remote_zone_id = ""
				village.set_village_active(true, Vector2(592.0, 332.0))
		elif dest_id == "human_edge":
			var edge_node: Node2D = _instantiate_human_edge()
			if edge_node != null:
				_remote_zone = edge_node
				_remote_zone.name = "HumanEdgeScene"
				_remote_zone_id = "human_edge"
				village.get_parent().add_child(_remote_zone)
				if village.get_parent() != null:
					village.get_parent().move_child(_remote_zone, 1)
				_decorate_remote_zone(_remote_zone)
				EventBus.zone_changed.emit("human_edge")
			else:
				_remote_zone_id = ""
				village.set_village_active(true, Vector2(180.0, 456.0))
		elif dest_id == "rose_kingdom":
			var rose_node: Node2D = _instantiate_rose_kingdom()
			if rose_node != null:
				_remote_zone = rose_node
				_remote_zone.name = "RoseKingdomScene"
				_remote_zone_id = "rose_kingdom"
				if rose_node.has_method("setup_rose_kingdom"):
					rose_node.call("setup_rose_kingdom", Vector2(660.0, 212.0))
				village.get_parent().add_child(_remote_zone)
				if village.get_parent() != null:
					village.get_parent().move_child(_remote_zone, 1)
				_decorate_remote_zone(_remote_zone)
				EventBus.zone_changed.emit("rose_kingdom")
			else:
				_remote_zone_id = ""
				village.set_village_active(true, Vector2(660.0, 212.0))
		else:
			_remote_zone_id = ""
			var was_subterranean: bool = prev_remote_id == "underground_dungeon" or prev_remote_id == "endless_burrows"
			var fallback_pos: Vector2 = Vector2(592.0, 332.0) if was_subterranean else (Vector2(660.0, 212.0) if prev_remote_id == "rose_kingdom" else (Vector2(180.0, 466.0) if prev_remote_id == "human_edge" else (Vector2(1506.0, 560.0) if prev_remote_id == "sea_grotto" else Vector2(1542.0, 560.0))))
			village.set_village_active(true, _travel_return_pos if _travel_return_pos != Vector2.ZERO else fallback_pos)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_TRAVEL_ARRIVED_VILLAGE"))
		if _remote_zone != null and not _remote_zone_id.is_empty() and _remote_zone_id != "endless_burrows":
			FluffSystem.discover_zone(_remote_zone_id, false)

	func _on_map_teleport_requested(zone_id: String, spot_id: String) -> void:
		if _busy or _travel != null or village == null:
			return
		if not FluffSystem.is_zone_discovered(zone_id):
			return
		if not spot_id.is_empty() and not FluffSystem.is_map_spot_discovered(zone_id, spot_id):
			return
		var pin: Dictionary = WorldMapRegistry.get_pin(zone_id, spot_id)
		var tp_pos: Vector2 = pin.get("tp_pos", Vector2.ZERO) as Vector2
		var label: String = str(pin.get("label", WorldMapRegistry.get_zone_title(zone_id)))
		_busy = true
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.18)
		await tw.finished

		var cur_zone: String = _remote_zone_id if (_remote_zone != null and not _remote_zone_id.is_empty()) else "village"
		if _interior != null:
			_interior.queue_free()
			_interior = null

		if zone_id == "village":
			if _remote_zone != null:
				_remote_zone.queue_free()
				_remote_zone = null
				_remote_zone_id = ""
			var dest_pos: Vector2 = tp_pos if tp_pos != Vector2.ZERO else Vector2(582.0, 506.0)
			if not village.visible:
				village.set_village_active(true, dest_pos)
			elif village.player != null:
				if village.player.is_napping:
					village.player.wake_from_nap()
				village.player.set_flying(false, false)
				village.player.position = dest_pos
				village._cam_pan_offset = Vector2.ZERO
				if village._snezhinka_npc != null and is_instance_valid(village._snezhinka_npc) and village._snezhinka_npc.is_following_player:
					village._snezhinka_npc.position = dest_pos + Vector2(-20.0, 4.0)
				village._snap_active_companion_to_player()
				village._update_lighting_shader()
			AudioSystem.play_chirp("player_baby")
			EventBus.toast_message.emit("✦ Телепортировались: «%s»!" % label)
		else:
			var gate_returns: Dictionary = {
				"crystal_shore": Vector2(1506.0, 560.0),
				"sea_grotto": Vector2(1506.0, 560.0),
				"bramble_thicket": Vector2(1460.0, 932.0),
				"magic_marshes": Vector2(1490.0, 210.0),
				"snow_peaks": Vector2(560.0, 196.0),
				"dragon_castle": Vector2(302.0, 360.0),
				"human_edge": Vector2(180.0, 466.0),
				"underground_dungeon": Vector2(592.0, 332.0),
				"rose_kingdom": Vector2(660.0, 212.0),
			}
			_travel_return_pos = gate_returns.get(zone_id, Vector2(832.0, 576.0)) as Vector2
			if cur_zone != zone_id or _remote_zone == null:
				village.set_village_active(false)
				if _remote_zone != null:
					_remote_zone.queue_free()
					_remote_zone = null
					_remote_zone_id = ""
				_activate_destination(zone_id, cur_zone)
			if _remote_zone != null and is_instance_valid(_remote_zone):
				var zp_var: Variant = _remote_zone.get("player")
				if zp_var is Node2D and is_instance_valid(zp_var as Node2D):
					var zp: Node2D = zp_var as Node2D
					if tp_pos != Vector2.ZERO:
						if zp.has_method("wake_from_nap") and bool(zp.get("is_napping")):
							zp.call("wake_from_nap")
						if zp.has_method("set_flying"):
							zp.call("set_flying", false, false)
						zp.position = tp_pos
						var ysort_val: Variant = _remote_zone.get("_ysort")
						var host: Node = (ysort_val as Node) if ysort_val is Node else _remote_zone
						for ch in host.get_children():
							if ch is Node2D and ch.name.begins_with("Companion_"):
								(ch as Node2D).position = tp_pos + Vector2(-22.0, 4.0)
						var cam_var: Variant = _remote_zone.get("_cam")
						if cam_var is Camera2D and is_instance_valid(cam_var as Camera2D):
							(cam_var as Camera2D).reset_smoothing()
			AudioSystem.play_chirp("player_baby")
			EventBus.toast_message.emit("✦ Телепортировались: «%s»!" % label)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
		await tw_in.finished
		_busy = false

	func _on_travel_requested(dest_id: String, return_pos: Vector2) -> void:
		var is_subterranean: bool = (
			dest_id == "underground_dungeon"
			or dest_id == "endless_burrows"
			or dest_id == "sea_grotto"
			or dest_id == "human_edge"
			or dest_id == "rose_kingdom"
			or (_remote_zone_id == "underground_dungeon" and dest_id == "village")
			or _remote_zone_id == "endless_burrows"
			or (_remote_zone_id == "sea_grotto" and (dest_id == "crystal_shore" or dest_id == "village"))
			or (_remote_zone_id == "human_edge" and dest_id == "village")
			or (_remote_zone_id == "rose_kingdom" and dest_id == "village")
		)
		if _busy or _travel != null or village == null:
			return
		if _interior != null and not is_subterranean:
			return
		if _remote_zone_id == dest_id and dest_id != "village":
			return
		_busy = true
		if return_pos != Vector2.ZERO:
			_travel_return_pos = return_pos
		EventBus.interact_prompt_changed.emit("")
		AudioSystem.play_ui_click()

		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.22)
		await tw.finished

		var prev_remote_id: String = _remote_zone_id
		if _interior != null:
			_interior.queue_free()
			_interior = null

		if is_subterranean:
			village.set_village_active(false)
			if _remote_zone != null:
				_remote_zone.queue_free()
				_remote_zone = null
				_remote_zone_id = ""
			_activate_destination(dest_id, prev_remote_id)
			var tw_sub := create_tween()
			tw_sub.tween_property(_fade_rect, "color:a", 0.0, 0.26)
			await tw_sub.finished
			_busy = false
			return

		village.set_village_active(false)
		var src_id := "village" if _remote_zone == null else _remote_zone_id
		if _remote_zone != null:
			_remote_zone.queue_free()
			_remote_zone = null
			_remote_zone_id = ""

		_travel = ParallaxTravelScene.new()
		_travel.name = "ParallaxTravelScene"
		_travel.source_id = src_id
		_travel.destination_id = dest_id
		_travel.theme_id = dest_id if dest_id != "village" else src_id
		_travel.direction = 1 if dest_id != "village" else -1
		village.get_parent().add_child(_travel)
		if village.get_parent() != null:
			village.get_parent().move_child(_travel, 1)
		_travel.travel_finished.connect(_on_travel_finished, CONNECT_ONE_SHOT)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.24)
		await tw_in.finished
		_busy = false

	func _on_travel_finished(dest_id: String) -> void:
		while _busy:
			await get_tree().process_frame
		if village == null or not is_instance_valid(village):
			return
		_busy = true
		var tw := create_tween()
		tw.tween_property(_fade_rect, "color:a", 1.0, 0.20)
		await tw.finished

		if _travel != null:
			_travel.queue_free()
			_travel = null

		_activate_destination(dest_id)

		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.24)
		await tw_in.finished
		_busy = false

	func _exit_immediate() -> void:
		if _interior != null:
			_interior.queue_free()
			_interior = null
		if _travel != null:
			_travel.queue_free()
			_travel = null
		if _remote_zone != null:
			_remote_zone.queue_free()
			_remote_zone = null
			_remote_zone_id = ""
		if village != null:
			village.set_village_active(true, _return_pos if _return_pos != Vector2.ZERO else Vector2.ZERO)
		_fade_rect.color.a = 0.0


class DialogueInteractable extends Node2D:
	var prompt_key: String = "PROMPT_NEST_DOOR"
	var dialogue_id: String = "nest_royal_door"
	var action_id: String = ""
	var owner_village: PopuhovoVillageScene
	var interact_radius: float = 18.0

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = interact_radius
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _get_following_trepuh() -> NpcPopushok:
		var node := get_tree().get_first_node_in_group("following_trepuh")
		if node is NpcPopushok and is_instance_valid(node) and not (node as NpcPopushok).is_washed:
			return node as NpcPopushok
		return null

	func get_prompt() -> String:
		if action_id == "hot_spring_bath":
			if _get_following_trepuh() != null:
				return DataRegistry.loc("PROMPT_WASH_TREPUH_SPRING")
			if FluffSystem.fire_spring_quest_stage == 1:
				return DataRegistry.loc("PROMPT_WARM_SPRING_STONE")
			if not FluffSystem.is_feature_unlocked("hot_springs"):
				return "[E] Горячие источники (ещё не время — откроется со временем)"
			return "[E] Войти в Горячие источники и Пушистую сушилку"
		elif dialogue_id == "magic_pond_shore" and FluffSystem.school_book_quest_stage == 1:
			return DataRegistry.loc("PROMPT_POND_SEARCH_BOOK")
		elif dialogue_id == "magic_pond_shore" and not FluffSystem.is_feature_unlocked("fishing"):
			return "[E] Волшебный пруд (ещё не время — откроется со временем)"
		elif dialogue_id == "stage_teatralnaya":
			if not FluffSystem.is_feature_unlocked("lore"):
				return "[E] Театральная полянка (ещё не время — откроется по заданиям)"
			return "[E] Живой Театр на Театральной улице"
		elif dialogue_id == "altar_puhaltar":
			if not FluffSystem.is_feature_unlocked("lore"):
				return "[E] Пухалтарь (ещё не время — откроется по заданиям)"
			return "[E] Пухалтарь · Библиотека Ларна, Словарь и Самоцветное имя"
		elif dialogue_id == "landmark_school":
			if not FluffSystem.is_feature_unlocked("school"):
				return "[E] Школа попушков (ещё не время — откроется со временем)"
			return "[E] Войти в Школу попушков (6 учителей и Пухтестат)"
		elif dialogue_id == "landmark_sandbox" or action_id == "sandbox_dig":
			if not FluffSystem.is_feature_unlocked("sandbox"):
				return "[E] Песочница Пухдюна (ещё не время — откроется со временем)"
		elif dialogue_id == "barrier_edge":
			if not FluffSystem.is_feature_unlocked("human_edge"):
				return "[E] Тропа за Барьер (ещё не время — откроется по сюжету)"
			return "[E] За Барьер — Опушка Деревни людей (Сорока и Пух-пух)"
		return DataRegistry.loc(prompt_key)

	func interact(player: Node) -> void:
		var focus_pos: Vector2 = (get_parent() as Node2D).global_position if get_parent() is Node2D else global_position
		if action_id == "hot_spring_bath":
			var trepuh := _get_following_trepuh()
			if trepuh != null:
				if trepuh.global_position.distance_to(focus_pos) > 135.0:
					EventBus.toast_message.emit(DataRegistry.loc("TOAST_WAIT_TREPUH_BATH"))
					if trepuh.visual != null:
						trepuh.visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_RUN_FAST"), 2.0)
					return
				trepuh.wash_at_bath(focus_pos + Vector2(0.0, -28.0), player)
				return
			if FluffSystem.fire_spring_quest_stage == 1:
				if player != null and player.has_method("play_interaction_emote"):
					player.play_interaction_emote("warm", 1.1, focus_pos)
				if owner_village != null:
					owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -24.0), Color(1.0, 0.78, 0.34, 0.96))
				EventBus.dialogue_requested.emit("fire_spring_warm_stone", self)
				return
			var hs_ret: Vector2 = (player as Node2D).global_position if player is Node2D else Vector2(1244.0, 256.0)
			if not FluffSystem.is_feature_unlocked("hot_springs"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("hot_springs"))
				return
			if owner_village != null:
				owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -24.0), Color(0.54, 0.94, 0.92, 0.96))
			EventBus.hot_springs_enter_requested.emit(hs_ret)
			return
		if player != null and player.has_method("play_interaction_emote"):
			var anim := "peek"
			match dialogue_id:
				"altar_puhaltar", "barrier_edge":
					anim = "pray"
				"magic_pond_shore", "bramble_hollow", "landmark_sandbox":
					anim = "peek"
				"barter_stump_interact", "landmark_hot_spring", "landmark_greenhouse":
					anim = "sniff"
				"village_signpost", "landmark_school":
					anim = "study"
				"stage_teatralnaya":
					anim = "sing"
			player.play_interaction_emote(anim, 0.85, focus_pos)
		if dialogue_id == "stage_teatralnaya":
			if not FluffSystem.is_feature_unlocked("lore"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("lore"))
				return
			AudioSystem.play_page_turn()
			if owner_village != null:
				owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -28.0), Color(1.0, 0.84, 0.44, 0.96))
			EventBus.lore_hub_requested.emit(1)
			return
		elif dialogue_id == "magic_pond_shore":
			if FluffSystem.school_book_quest_stage == 1:
				if owner_village != null:
					owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -24.0), Color(0.62, 0.94, 1.0, 0.96))
				EventBus.dialogue_requested.emit("school_book_found_pond", self)
				return
			if not FluffSystem.is_feature_unlocked("fishing"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("fishing"))
				return
			EventBus.minigame_requested.emit("moth_catch")
			return
		elif dialogue_id == "altar_puhaltar":
			if not FluffSystem.is_feature_unlocked("lore"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("lore"))
				return
			AudioSystem.play_altar_shimmer()
			if owner_village != null:
				owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -24.0), Color(1.0, 0.86, 0.42, 0.96))
			EventBus.lore_hub_requested.emit(2)
			return
		elif dialogue_id == "landmark_school":
			if not FluffSystem.is_feature_unlocked("school"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("school"))
				return
			AudioSystem.play_ui_click()
			var ret_p: Vector2 = (player as Node2D).global_position if player is Node2D else Vector2(370.0, 232.0)
			EventBus.school_classroom_enter_requested.emit(ret_p)
			return
		elif dialogue_id == "landmark_sandbox" or action_id == "sandbox_dig":
			if not FluffSystem.is_feature_unlocked("sandbox"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("sandbox"))
				return
		elif dialogue_id == "barrier_edge":
			if not FluffSystem.is_feature_unlocked("human_edge"):
				AudioSystem.play_ui_click()
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("human_edge"))
				return
			AudioSystem.play_fluff_dome()
			if owner_village != null:
				owner_village._spawn_landmark_burst(focus_pos + Vector2(0.0, -20.0), Color(0.56, 0.96, 0.88, 0.96))
			EventBus.travel_requested.emit("human_edge", Vector2(180.0, 466.0))
			return
		EventBus.dialogue_requested.emit(dialogue_id, self)

	func perform_action(act: String) -> void:
		if owner_village != null:
			var landmark_pos: Vector2 = (get_parent() as Node2D).global_position if get_parent() is Node2D else global_position
			owner_village.perform_landmark_action(act, landmark_pos)


class CampfireInteractable extends Node2D:
	var owner_village: PopuhovoVillageScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 20.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CAMPFIRE")

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("warm", 1.25, global_position)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_chirp("player_baby")
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -16.0), Color(1.0, 0.78, 0.34, 0.96))
		if not FluffSystem.has_seen_why_tip("why_campfire"):
			FluffSystem.mark_why_tip_seen("why_campfire")
			EventBus.toast_message.emit(
				"Костерок согревает попушочка (+10 пушёности)! Заварить чай из ягод можно позже у печки Гнездюха."
			)
		else:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CAMPFIRE_WARM"))


class OrderBoardVisual extends Node2D:
	var has_ready: bool = false
	var has_daily_ready: bool = false
	var pulse: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw_star4(center: Vector2, r: float, col: Color) -> void:
		SparkleFx.draw_star_glint(self, center, maxf(6.0, r * 2.6), col, r >= 3.0)

	func _draw() -> void:
		# Soft grounded meadow oval shadow
		var sh_pts := PackedVector2Array()
		for i: int in range(16):
			var a: float = float(i) * TAU / 16.0
			sh_pts.append(Vector2(cos(a) * 19.0, 0.5 + sin(a) * 5.0))
		draw_colored_polygon(sh_pts, Color(0.08, 0.14, 0.06, 0.28))

		# 16-bit mossy woodland notice board with shingled mini roof & sealed parchment orders
		if TEX_ORDER_BOARD != null:
			draw_texture_rect(TEX_ORDER_BOARD, Rect2(-22.0, -42.0, 44.0, 42.0), false)

		# Crisp alert stars hovering above the mossy roof when orders are ready
		if has_ready:
			var by: float = -48.0 + sin(pulse * 4.8) * 1.8
			var glow_a: float = 0.34 + 0.22 * (0.5 + 0.5 * sin(pulse * 5.2))
			draw_circle(Vector2(0.0, by), 6.2, Color(1.0, 0.86, 0.30, glow_a))
			_draw_star4(Vector2(0.0, by), 4.4, Color("#FFD84D"))
			_draw_star4(Vector2(0.0, by), 2.0, Color("#FFFCE0"))
		if has_daily_ready:
			var dx: float = 11.5 if has_ready else 0.0
			var dy: float = -46.0 + sin(pulse * 4.4 + 0.9) * 1.6
			var dglow: float = 0.32 + 0.22 * (0.5 + 0.5 * sin(pulse * 5.6))
			draw_circle(Vector2(dx, dy), 5.2, Color(0.38, 0.96, 0.78, dglow))
			_draw_star4(Vector2(dx, dy), 3.4, Color("#68F5CC"))
			_draw_star4(Vector2(dx, dy), 1.5, Color("#FFF9DC"))


class OrderBoardInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var _vis: OrderBoardVisual
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(28.0, 10.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		_vis = OrderBoardVisual.new()
		add_child(_vis)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 24.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

		EventBus.orders_changed.connect(_on_orders_signal_changed)
		EventBus.item_collected.connect(_on_item_collected_sync)
		EventBus.game_loaded.connect(_on_orders_signal_changed)
		EventBus.day_changed.connect(_on_day_changed_sync)
		EventBus.daily_orders_changed.connect(_on_daily_orders_changed)
		_sync_ready()

	func _exit_tree() -> void:
		if EventBus.orders_changed.is_connected(_on_orders_signal_changed):
			EventBus.orders_changed.disconnect(_on_orders_signal_changed)
		if EventBus.item_collected.is_connected(_on_item_collected_sync):
			EventBus.item_collected.disconnect(_on_item_collected_sync)
		if EventBus.game_loaded.is_connected(_on_orders_signal_changed):
			EventBus.game_loaded.disconnect(_on_orders_signal_changed)
		if EventBus.day_changed.is_connected(_on_day_changed_sync):
			EventBus.day_changed.disconnect(_on_day_changed_sync)
		if EventBus.daily_orders_changed.is_connected(_on_daily_orders_changed):
			EventBus.daily_orders_changed.disconnect(_on_daily_orders_changed)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_village != null and owner_village._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _on_orders_signal_changed() -> void:
		_sync_ready()

	func _on_item_collected_sync(_item_id: String, _amount: int) -> void:
		_sync_ready()

	func _on_day_changed_sync(_day: int, _season: String, _total: int, _year: int) -> void:
		_sync_ready()

	func _on_daily_orders_changed() -> void:
		_sync_ready()

	func _has_uncompleted_daily_orders() -> bool:
		for entry: Dictionary in FluffSystem.daily_orders:
			if not bool(entry.get("completed", false)):
				return true
		return false

	func _sync_ready() -> void:
		if _vis == null:
			return
		var ready_any: bool = false
		for oid: String in FluffSystem.active_order_ids:
			if FluffSystem.can_complete_order(oid):
				ready_any = true
				break
		_vis.has_ready = ready_any
		_vis.has_daily_ready = _has_uncompleted_daily_orders()
		_vis.queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		if _vis != null and (_vis.has_ready or _vis.has_daily_ready):
			_vis.pulse = _clock
			_vis.queue_redraw()

	func get_prompt() -> String:
		if not FluffSystem.is_feature_unlocked("gazette"):
			return "[E] Доска «Вестника» (ещё не время — откроется по заданиям)"
		return "[E] Вестник Попухово и поручения дня [N]"

	func interact(player: Node) -> void:
		if not FluffSystem.is_feature_unlocked("gazette"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("gazette"))
			return
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("study", 0.9, global_position)
		AudioSystem.play_page_turn()
		EventBus.endless_hub_requested.emit(0)


class BabyNurseryCradleVisual extends Node2D:
	var has_active_baby: bool = false
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var sway: float = sin(clock * 2.2) * (1.1 if has_active_baby else 0.5)
		var bx: float = floorf(sway)

		# Soft elliptical meadow ground shadow
		var sh_pts := PackedVector2Array()
		for i: int in range(16):
			var a: float = float(i) * TAU / 16.0
			sh_pts.append(Vector2(cos(a) * 18.0, 0.5 + sin(a) * 4.8))
		draw_colored_polygon(sh_pts, Color(0.10, 0.18, 0.09, 0.28))

		# Real 16-bit woven nursery cradle sprite
		if TEX_NURSERY_CRADLE != null:
			draw_texture_rect(TEX_NURSERY_CRADLE, Rect2(-20.0 + bx, -32.0, 40.0, 32.0), false)

		# Cute animated baby puff peeking snugly out from the cradle blanket!
		var bob: float = sin(clock * 3.4) * (0.9 if has_active_baby else 0.45)
		var p_center := Vector2(bx + 1.0, -13.5 + bob)
		draw_circle(p_center, 5.2, Color("#3B2314"))
		draw_circle(p_center, 4.3, Color("#FFF7E4"))
		draw_circle(p_center + Vector2(-1.2, -1.2), 2.1, Color("#FFFFFF"))
		# Tiny golden head tuft
		draw_rect(Rect2(floorf(p_center.x) - 1.0, floorf(p_center.y) - 6.0, 2.0, 2.0), Color("#FFE484"))
		# Blinking eyes & rosy cheeks
		var blink: bool = fmod(clock * 0.45, 1.0) > 0.93
		if blink:
			draw_rect(Rect2(floorf(p_center.x) - 3.0, floorf(p_center.y), 2.0, 1.0), Color("#2B1810"))
			draw_rect(Rect2(floorf(p_center.x) + 1.0, floorf(p_center.y), 2.0, 1.0), Color("#2B1810"))
		else:
			draw_rect(Rect2(floorf(p_center.x) - 2.5, floorf(p_center.y) - 1.0, 1.5, 1.8), Color("#2B1810"))
			draw_rect(Rect2(floorf(p_center.x) + 1.0, floorf(p_center.y) - 1.0, 1.5, 1.8), Color("#2B1810"))
		draw_rect(Rect2(floorf(p_center.x) - 3.5, floorf(p_center.y) + 1.0, 1.5, 1.0), Color("#F898B0"))
		draw_rect(Rect2(floorf(p_center.x) + 2.0, floorf(p_center.y) + 1.0, 1.5, 1.0), Color("#F898B0"))

		if has_active_baby:
			var by: float = -36.0 + sin(clock * 4.2) * 1.5
			var ga: float = 0.35 + 0.25 * (0.5 + 0.5 * sin(clock * 5.0))
			draw_circle(Vector2(bx, by), 5.0, Color(1.0, 0.88, 0.42, ga))
			draw_rect(Rect2(floorf(bx), floorf(by) - 2.0, 1.0, 5.0), Color("#FFE266"))
			draw_rect(Rect2(floorf(bx) - 2.0, floorf(by), 5.0, 1.0), Color("#FFE266"))
			draw_rect(Rect2(floorf(bx), floorf(by), 1.0, 1.0), Color("#FFFCE4"))


class BabyNurseryCradleInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var _vis: BabyNurseryCradleVisual
	var _rattle_spr: Sprite2D
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(24.0, 10.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		_vis = BabyNurseryCradleVisual.new()
		add_child(_vis)

		_rattle_spr = Sprite2D.new()
		_rattle_spr.texture = TEX_ICON_BABY_RATTLE
		_rattle_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_rattle_spr.scale = Vector2(0.46, 0.46)
		_rattle_spr.position = Vector2(12.0, -27.0)
		add_child(_rattle_spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 22.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

		EventBus.game_loaded.connect(_on_nursery_state_changed)
		EventBus.baby_nursery_changed.connect(_on_nursery_state_changed)
		EventBus.day_changed.connect(_on_nursery_day_changed)
		_sync_state()

	func _exit_tree() -> void:
		if EventBus.game_loaded.is_connected(_on_nursery_state_changed):
			EventBus.game_loaded.disconnect(_on_nursery_state_changed)
		if EventBus.baby_nursery_changed.is_connected(_on_nursery_state_changed):
			EventBus.baby_nursery_changed.disconnect(_on_nursery_state_changed)
		if EventBus.day_changed.is_connected(_on_nursery_day_changed):
			EventBus.day_changed.disconnect(_on_nursery_day_changed)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_village != null and owner_village._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _on_nursery_state_changed() -> void:
		_sync_state()

	func _on_nursery_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
		_sync_state()

	func _has_active_baby() -> bool:
		if not FluffSystem.is_feature_unlocked("nursery"):
			return false
		var baby: Dictionary = FluffSystem.active_baby
		if baby.is_empty():
			return false
		var today: int = TimeSystem.total_days
		var needs_care: bool = (
			int(baby.get("fed_day", -1)) != today
			or int(baby.get("fluffed_day", -1)) != today
			or int(baby.get("played_day", -1)) != today
		)
		return needs_care

	func _sync_state() -> void:
		if _vis != null:
			_vis.has_active_baby = _has_active_baby()
			_vis.queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		if _vis != null:
			_vis.clock = _clock
			_vis.queue_redraw()
		if _rattle_spr != null:
			var sway: float = sin(_clock * 2.2) * (1.1 if (_vis != null and _vis.has_active_baby) else 0.5)
			_rattle_spr.position = Vector2(12.0 + sway, -27.0 + sin(_clock * 3.1) * 0.8)
			_rattle_spr.rotation = sin(_clock * 2.6) * 0.14

	func get_prompt() -> String:
		if not FluffSystem.is_feature_unlocked("nursery"):
			return "[E] Колыбелька Детского сада (ещё не время — откроется со временем)"
		return "[E] Заглянуть к малышу в Детсад Гнездюха [N]"

	func interact(p: Node) -> void:
		if not FluffSystem.is_feature_unlocked("nursery"):
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("nursery"))
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.75, global_position)
		AudioSystem.play_chirp("player_baby")
		EventBus.endless_hub_requested.emit(1)


class FishingRippleVisual extends Node2D:
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -1

	func _draw_ellipse_ring(rx: float, col: Color, width: float) -> void:
		var ry: float = rx * 0.42
		var pts := PackedVector2Array()
		for i in range(21):
			var a: float = TAU * float(i) / 20.0
			pts.append(Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)

	func _draw() -> void:
		for i in range(2):
			var t: float = fmod(clock * 0.55 + float(i) * 0.5, 1.0)
			var rx: float = 4.0 + t * 14.0
			var a: float = (1.0 - t) * 0.68
			_draw_ellipse_ring(rx, Color(0.70, 0.98, 1.0, a), 1.4)
		var gx: float = sin(clock * 2.2) * 5.0
		var ga: float = 0.45 + 0.40 * (0.5 + 0.5 * sin(clock * 4.5))
		draw_rect(Rect2(floorf(gx - 2.0), -1.0, 4.0, 2.0), Color(0.95, 1.0, 0.88, ga))
		draw_rect(Rect2(floorf(-gx * 0.7), 3.0, 2.0, 2.0), Color(0.74, 0.98, 1.0, ga * 0.85))


class FishingSpotInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var game_id: String = "water_fishing_pond"
	var prompt_text: String = "[E] Порыбачить у Волшебного пруда"
	var ripple_offset: Vector2 = Vector2(2.0, -30.0)
	var _ripples: FishingRippleVisual
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(10.0, 6.0)
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_ripples = FishingRippleVisual.new()
		_ripples.position = ripple_offset
		add_child(_ripples)

		var spr := Sprite2D.new()
		spr.texture = TEX_FISHING_SIGNPOST
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -14.0)
		add_child(spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_village != null and owner_village._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		if _ripples != null:
			_ripples.clock = _clock
			_ripples.queue_redraw()

	func get_prompt() -> String:
		if not FluffSystem.is_feature_unlocked("fishing"):
			return "[E] Место для рыбалки (ещё не время — откроется со временем)"
		return prompt_text

	func interact(player: Node) -> void:
		if not FluffSystem.is_feature_unlocked("fishing"):
			if player != null and player.has_method("play_interaction_emote"):
				player.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("fishing"))
			return
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("peek", 0.65, global_position)
		AudioSystem.play_wash_splash()
		EventBus.minigame_requested.emit(game_id)


class GroundShadowOval extends Node2D:
	var rx: float = 36.0
	var ry: float = 11.0
	var alpha: float = 0.22

	func _draw() -> void:
		var col := Color(0.11, 0.24, 0.09, alpha)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)


class FestivalPropFxOverlay extends Node2D:
	var fx_kind: String = "festive"
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 2

	func _draw_sparkle(cx: float, cy: float, r: float, col: Color) -> void:
		var fx: float = floorf(cx)
		var fy: float = floorf(cy)
		draw_rect(Rect2(fx, fy - r, 1.0, r * 2.0 + 1.0), col)
		draw_rect(Rect2(fx - r, fy, r * 2.0 + 1.0, 1.0), col)

	func _draw() -> void:
		match fx_kind:
			"birthday_candles":
				# Warm flickering glow & lively flames over the 3 birthday cake candles
				var candle_xs: Array[float] = [-4.5, 0.0, 4.5]
				var pulse: float = 0.85 + 0.15 * sin(clock * 7.2)
				draw_circle(Vector2(0.0, -37.0), 17.0, Color(1.0, 0.84, 0.40, 0.16 * pulse))
				draw_circle(Vector2(0.0, -37.5), 10.5, Color(1.0, 0.90, 0.52, 0.24 * pulse))
				for i in range(candle_xs.size()):
					var cx: float = candle_xs[i]
					var cy: float = -39.5 if i == 1 else -38.5
					var sway: float = sin(clock * 9.0 + float(i) * 1.9) * 0.65
					var flick: float = 0.80 + 0.20 * sin(clock * 12.5 + float(i) * 2.3)
					draw_circle(Vector2(cx + sway * 0.4, cy), 4.5, Color(1.0, 0.78, 0.30, 0.28 * flick))
					draw_rect(Rect2(floorf(cx + sway) - 1.0, floorf(cy) - 2.0, 2.0, 3.0), Color(1.0, 0.82, 0.30, 0.92))
					draw_rect(Rect2(floorf(cx + sway * 0.5), floorf(cy) - 1.0, 1.0, 2.0), Color(1.0, 0.99, 0.86, 0.98))
				# Tiny celebratory sparkles drifting around the table
				var bcols: Array[Color] = [
					Color(1.0, 0.58, 0.78, 0.90),
					Color(1.0, 0.90, 0.44, 0.92),
					Color(0.56, 0.88, 1.0, 0.90),
				]
				for i in range(3):
					var p: float = fmod(clock * 0.55 + float(i) * 0.33, 1.0)
					var sx: float = (-11.0 + float(i) * 11.0) + sin(clock * 2.4 + float(i) * 1.7) * 2.5
					var sy: float = -24.0 - p * 22.0
					var c: Color = bcols[i]
					c.a *= sin(p * PI)
					_draw_sparkle(sx, sy, 1.0, c)
			"gift_booth":
				# Subtle pastel ribbon glints over the cozy gift-wrapping counter
				for i in range(2):
					var p: float = fmod(clock * 0.48 + float(i) * 0.5, 1.0)
					var a: float = sin(p * PI) * 0.85
					if a > 0.12:
						var gx: float = -9.0 + float(i) * 18.0
						var gy: float = -26.0 - float(i) * 5.0 + sin(clock * 2.2 + float(i)) * 1.5
						var gcol := Color(1.0, 0.88, 0.44, a) if i == 0 else Color(1.0, 0.66, 0.82, a)
						_draw_sparkle(gx, gy, 1.0, gcol)
			"maslenitsa":
				# Rising iridescent soap bubbles & spring petals around the friendly Trepuh-effigy
				for i in range(4):
					var p: float = fmod(clock * 0.52 + float(i) * 0.25, 1.0)
					var a: float = sin(p * PI) * 0.90
					var bx: float = floorf((-13.0 + float(i) * 8.5) + sin(clock * 2.8 + float(i) * 1.6) * 3.0)
					var by: float = floorf(-16.0 - p * 26.0)
					var rim := Color(0.68, 0.96, 1.0, a) if i % 2 == 0 else Color(1.0, 0.78, 0.90, a)
					draw_rect(Rect2(bx, by, 3.0, 1.0), rim)
					draw_rect(Rect2(bx, by + 2.0, 3.0, 1.0), rim)
					draw_rect(Rect2(bx, by, 1.0, 3.0), rim)
					draw_rect(Rect2(bx + 2.0, by, 1.0, 3.0), rim)
					draw_rect(Rect2(bx + 1.0, by + 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, a))
			"puh_halloween":
				# Warm candle-firefly glow from the cozy pumpkin windows + orbiting fireflies
				var pulse: float = 0.86 + 0.14 * sin(clock * 4.8)
				draw_circle(Vector2(0.0, -18.0), 22.0, Color(1.0, 0.68, 0.22, 0.14 * pulse))
				draw_circle(Vector2(-8.0, -17.0), 7.5, Color(1.0, 0.84, 0.36, 0.24 * pulse))
				draw_circle(Vector2(8.0, -17.0), 7.5, Color(1.0, 0.84, 0.36, 0.24 * pulse))
				for i in range(4):
					var ang: float = clock * (1.6 + float(i) * 0.25) + float(i) * 1.57
					var fx: float = cos(ang) * (16.0 + float(i % 2) * 4.0)
					var fy: float = -22.0 + sin(ang * 1.4) * 8.0
					var fa: float = 0.50 + 0.50 * sin(clock * 5.2 + float(i) * 2.1)
					draw_circle(Vector2(fx, fy), 3.0, Color(1.0, 0.84, 0.34, 0.28 * fa))
					draw_rect(Rect2(floorf(fx), floorf(fy), 2.0, 2.0), Color(1.0, 0.97, 0.78, 0.95 * fa))
			"puhyolka":
				# Shimmering starlight atop the New Year Puhyolka + twinkling tree ornaments
				var sp: float = 0.82 + 0.18 * sin(clock * 4.2)
				draw_circle(Vector2(0.0, -47.0), 11.0, Color(1.0, 0.90, 0.44, 0.24 * sp))
				_draw_sparkle(0.0, -47.5, 2.0, Color(1.0, 0.96, 0.70, 0.95 * sp))
				var orn_pts: Array[Vector2] = [
					Vector2(-6.0, -30.0),
					Vector2(6.0, -28.0),
					Vector2(-9.0, -18.0),
					Vector2(8.0, -16.0),
				]
				var orn_cols: Array[Color] = [
					Color(1.0, 0.46, 0.52, 1.0),
					Color(1.0, 0.90, 0.44, 1.0),
					Color(0.62, 0.90, 1.0, 1.0),
					Color(1.0, 0.84, 0.38, 1.0),
				]
				for i in range(orn_pts.size()):
					var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * 4.5 + float(i) * 1.7))
					var c: Color = orn_cols[i]
					c.a = tw
					draw_circle(orn_pts[i], 3.0, Color(c.r, c.g, c.b, 0.25 * tw))
					draw_rect(Rect2(floorf(orn_pts[i].x), floorf(orn_pts[i].y), 1.5, 1.5), c)
			"feast_stall":
				# Warm fairy-light twinkle along the stump rim + rising samovar steam wisps
				var rim_pulse: float = 0.86 + 0.14 * sin(clock * 3.8)
				draw_circle(Vector2(2.0, -15.0), 22.0, Color(1.0, 0.82, 0.40, 0.11 * rim_pulse))
				var bulb_pts: Array[Vector2] = [
					Vector2(-23.6, -21.5),
					Vector2(-22.0, -18.4),
					Vector2(-3.8, -11.6),
					Vector2(0.0, -10.1),
					Vector2(4.6, -10.1),
					Vector2(8.4, -11.6),
					Vector2(12.2, -13.9),
					Vector2(16.0, -14.6),
					Vector2(19.0, -15.4),
					Vector2(22.8, -18.4),
				]
				for i in range(bulb_pts.size()):
					var tw: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 4.4 + float(i) * 1.25))
					var bp: Vector2 = bulb_pts[i]
					draw_circle(bp, 3.8, Color(1.0, 0.84, 0.36, 0.24 * tw))
					draw_rect(Rect2(floorf(bp.x), floorf(bp.y), 1.5, 1.5), Color(1.0, 0.98, 0.82, 0.92 * tw))
				# Gentle cozy steam wisps rising from the brass samovar lid & teapot spout
				for i in range(4):
					var p: float = fmod(clock * 0.46 + float(i) * 0.25, 1.0)
					var a: float = sin(p * PI) * 0.52
					if a > 0.04:
						var origin_x: float = -11.4 if (i % 2 == 0) else -4.6
						var origin_y: float = -43.5 if (i % 2 == 0) else -38.2
						var sx: float = floorf(origin_x + sin(clock * 2.1 + float(i) * 1.9 + p * 4.2) * (1.8 + p * 2.2))
						var sy: float = floorf(origin_y - p * 15.0)
						var w: float = 2.0 if p < 0.55 else 3.0
						draw_rect(Rect2(sx, sy, w, 2.0), Color(1.0, 0.97, 0.90, a))
						draw_rect(Rect2(sx + 1.0, sy - 1.0, 1.0, 1.0), Color(1.0, 0.99, 0.94, a * 0.75))
			_:
				# Warm celebratory aura + drifting sparkles for Maypole, Puhsteval, Contests & Lanterns
				var pulse: float = 0.86 + 0.14 * sin(clock * 3.6)
				draw_circle(Vector2(0.0, -24.0), 22.0, Color(1.0, 0.84, 0.44, 0.13 * pulse))
				var fcols: Array[Color] = [
					Color(1.0, 0.62, 0.78, 0.92),
					Color(1.0, 0.90, 0.42, 0.92),
					Color(0.56, 0.94, 0.86, 0.90),
				]
				for i in range(3):
					var p: float = fmod(clock * 0.50 + float(i) * 0.33, 1.0)
					var sx: float = (-12.0 + float(i) * 12.0) + sin(clock * 2.5 + float(i) * 1.9) * 3.0
					var sy: float = -18.0 - p * 26.0
					var c: Color = fcols[i]
					c.a *= sin(p * PI)
					_draw_sparkle(sx, sy, 1.0, c)


class GiftBoothInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var _fx: FestivalPropFxOverlay
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(30.0, 12.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var shadow := GroundShadowOval.new()
		shadow.position = Vector2(0.0, -2.0)
		shadow.rx = 22.0
		shadow.ry = 7.0
		shadow.alpha = 0.24
		shadow.z_index = -1
		add_child(shadow)

		var spr := Sprite2D.new()
		spr.texture = TEX_PROP_GIFT_BOOTH
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.78, 0.78)
		spr.position = Vector2(0.0, -22.0)
		add_child(spr)

		_fx = FestivalPropFxOverlay.new()
		_fx.fx_kind = "gift_booth"
		add_child(_fx)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 24.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _fx != null:
			_fx.clock = _clock
			_fx.queue_redraw()

	func get_prompt() -> String:
		return "[E] Упаковать подарок в бантик"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_ui_click()
		EventBus.calendar_requested.emit(1)


class FestivalCenterpieceInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var festival_id: String = "puhsteval"
	var festival_def: Dictionary = {}
	var _fx: FestivalPropFxOverlay
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(26.0, 10.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var shadow := GroundShadowOval.new()
		shadow.position = Vector2(0.0, -2.0)
		shadow.rx = 22.0
		shadow.ry = 7.5
		shadow.alpha = 0.24
		shadow.z_index = -1
		add_child(shadow)

		var tex: Texture2D = TEX_PROP_BIRTHDAY_TABLE
		var sc: float = 0.82
		var spr_y: float = -21.0
		var fx_kind: String = "festive"
		match festival_id:
			"maslenitsa":
				tex = TEX_PROP_TREPUH_EFFIGY
				sc = 0.84
				spr_y = -24.0
				fx_kind = "maslenitsa"
			"wreath_festival":
				tex = TEX_PROP_MAYPOLE
				sc = 0.86
				spr_y = -25.0
				fx_kind = "festive"
			"puh_halloween":
				tex = TEX_PROP_PUMPKIN_LANTERN
				sc = 0.84
				spr_y = -22.0
				fx_kind = "puh_halloween"
			"puhyolka":
				tex = TEX_PROP_PUHYOLKA
				sc = 0.88
				spr_y = -26.0
				fx_kind = "puhyolka"
			"fluff_contest", "flying_trepuh_night":
				tex = TEX_PROP_MAYPOLE
				sc = 0.84
				spr_y = -25.0
				fx_kind = "festive"
			"puhsteval", "strawberry_fire_days":
				tex = TEX_PROP_BIRTHDAY_TABLE
				sc = 0.82
				spr_y = -20.0
				fx_kind = "festive"

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, spr_y)
		add_child(spr)

		_fx = FestivalPropFxOverlay.new()
		_fx.fx_kind = fx_kind
		add_child(_fx)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _fx != null:
			_fx.clock = _clock
			_fx.queue_redraw()

	func get_dynamic_light() -> Dictionary:
		var pulse: float = 0.90 + 0.10 * sin(_clock * 4.4)
		var lcol := Color(1.0, 0.84, 0.44, 1.0)
		var rad: float = 72.0
		match festival_id:
			"puh_halloween":
				lcol = Color(1.0, 0.66, 0.24, 1.0)
				rad = 84.0
			"puhyolka":
				lcol = Color(1.0, 0.90, 0.56, 1.0)
				rad = 82.0
			"strawberry_fire_days":
				lcol = Color(1.0, 0.64, 0.54, 1.0)
				rad = 78.0
			"flying_trepuh_night":
				lcol = Color(0.72, 0.96, 0.86, 1.0)
				rad = 80.0
		return {
			"pos": global_position + Vector2(0.0, -24.0),
			"radius": rad,
			"color": lcol,
			"strength": 0.84 * pulse,
		}

	func get_prompt() -> String:
		return str(festival_def.get("activity_prompt", "[E] Участвовать в празднике!"))

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			var emote := "play"
			match festival_id:
				"maslenitsa":
					emote = "bath"
				"fluff_contest":
					emote = "sing"
				"puhsteval":
					emote = "eat"
				"puh_halloween", "strawberry_fire_days", "flying_trepuh_night":
					emote = "warm"
				_:
					emote = "play"
			p.play_interaction_emote(emote, 1.0, global_position)

		var res: Dictionary = FluffSystem.complete_festival_activity(festival_id)
		var reply: String = str(res.get("reply", ""))
		if owner_village != null:
			owner_village._spawn_festival_confetti_burst(global_position + Vector2(0.0, -24.0))
			owner_village._trigger_nearby_guest_cheers(global_position, festival_id, false)
		if not reply.is_empty():
			EventBus.toast_message.emit("★ %s" % reply)


class BirthdayTableInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var celebrant_names: String = ""
	var _fx: FestivalPropFxOverlay
	var _clock: float = 0.0
	var _berry_tasted_day: int = -1

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(28.0, 10.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var shadow := GroundShadowOval.new()
		shadow.position = Vector2(0.0, -2.0)
		shadow.rx = 22.0
		shadow.ry = 7.0
		shadow.alpha = 0.24
		shadow.z_index = -1
		add_child(shadow)

		var spr := Sprite2D.new()
		spr.texture = TEX_PROP_BIRTHDAY_TABLE
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.80, 0.80)
		spr.position = Vector2(0.0, -20.0)
		add_child(spr)

		_fx = FestivalPropFxOverlay.new()
		_fx.fx_kind = "birthday_candles"
		add_child(_fx)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 26.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _fx != null:
			_fx.clock = _clock
			_fx.queue_redraw()

	func get_dynamic_light() -> Dictionary:
		var flick: float = 0.88 + 0.12 * sin(_clock * 6.8)
		return {
			"pos": global_position + Vector2(0.0, -34.0),
			"radius": 68.0,
			"color": Color(1.0, 0.84, 0.44, 1.0),
			"strength": 0.82 * flick,
		}

	func get_prompt() -> String:
		if FluffSystem.is_player_birthday_today():
			return "[E] Загадать желание и взять Именинный торт!"
		var who: String = celebrant_names if not celebrant_names.is_empty() else "Друг Попухово"
		return "[E] Праздничный столик · День рождения: %s" % who

	func interact(p: Node) -> void:
		if FluffSystem.is_player_birthday_today():
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("play", 1.05, global_position)
			FluffSystem.claim_player_birthday_cake()
			if owner_village != null:
				owner_village._spawn_festival_confetti_burst(global_position + Vector2(0.0, -28.0))
				owner_village._trigger_nearby_guest_cheers(global_position, "", true)
			return

		var who: String = celebrant_names if not celebrant_names.is_empty() else "именинника"
		if _berry_tasted_day != TimeSystem.total_days:
			_berry_tasted_day = TimeSystem.total_days
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("eat", 0.95, global_position)
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_berry_pick()
			if owner_village != null:
				owner_village._spawn_festival_confetti_burst(global_position + Vector2(0.0, -24.0))
			EventBus.toast_message.emit("★ День рождения: %s! Праздничная ягодка (+10 пушистости)! Принеси завёрнутый подарок за ×2 ♥!" % who)
		else:
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("greet", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit("★ Подари завёрнутый подарок для %s — получишь ×2 ♥!" % who)
			EventBus.calendar_requested.emit(0)


class PlazaFestivalArchFx extends Node2D:
	var left_lantern: Vector2 = Vector2(-16.3, -37.9)
	var right_lantern: Vector2 = Vector2(15.2, -37.9)
	var glow_color: Color = Color(1.0, 0.86, 0.46, 1.0)
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 9

	func _draw() -> void:
		var pulse_l: float = 0.86 + 0.14 * sin(clock * 3.4)
		var pulse_r: float = 0.86 + 0.14 * sin(clock * 3.6 + 1.3)
		for idx in range(2):
			var pos: Vector2 = left_lantern if idx == 0 else right_lantern
			var pulse: float = pulse_l if idx == 0 else pulse_r
			draw_circle(pos, 14.5, Color(glow_color.r, glow_color.g, glow_color.b, 0.15 * pulse))
			draw_circle(pos, 8.2, Color(glow_color.r, glow_color.g, glow_color.b, 0.26 * pulse))
			draw_circle(pos, 3.2, Color(1.0, 0.98, 0.86, 0.24 * pulse))


class PlazaFestivalArch extends Node2D:
	## Walk-under 16-bit ornate seasonal festival archway with crisp left/right
	## side-pillar colliders (central doorway open!) and a z_index = 8 upper arch
	## header slice so the player walks cleanly UNDER the lintel.
	const ARCH_SCALE := 0.92
	var arch_season: String = "spring"
	var _base_spr: Sprite2D
	var _top_spr: Sprite2D
	var _fx: PlazaFestivalArchFx
	var _clock: float = 0.0
	var _left_lantern: Vector2 = Vector2(-16.3, -37.9)
	var _right_lantern: Vector2 = Vector2(15.2, -37.9)
	var _light_color: Color = Color(1.0, 0.86, 0.48, 1.0)

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Soft grounded shadows under both wooden/birch/spruce pillars
		for sx: float in [-28.0, 27.0]:
			var shadow := GroundShadowOval.new()
			shadow.position = Vector2(sx, -1.0)
			shadow.rx = 11.0
			shadow.ry = 4.0
			shadow.alpha = 0.24
			shadow.z_index = -1
			add_child(shadow)

		# Side-pillar colliders leaving the wide central archway completely open
		var pillar_body := StaticBody2D.new()
		pillar_body.name = "ArchPillarColliders"
		pillar_body.collision_layer = 1
		pillar_body.collision_mask = 0
		for px_off: float in [-28.0, 28.0]:
			var pcol := CollisionShape2D.new()
			var pshape := RectangleShape2D.new()
			pshape.size = Vector2(12.0, 8.0)
			pcol.shape = pshape
			pcol.position = Vector2(px_off, -3.0)
			pillar_body.add_child(pcol)
		add_child(pillar_body)

		_base_spr = Sprite2D.new()
		_base_spr.name = "ArchBaseSprite"
		_base_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_base_spr.scale = Vector2(ARCH_SCALE, ARCH_SCALE)
		_base_spr.position = Vector2(0.0, -37.0)
		add_child(_base_spr)

		_top_spr = Sprite2D.new()
		_top_spr.name = "ArchUpperOverlay"
		_top_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_top_spr.centered = false
		_top_spr.region_enabled = true
		_top_spr.scale = Vector2(ARCH_SCALE, ARCH_SCALE)
		_top_spr.z_index = 8
		add_child(_top_spr)

		_fx = PlazaFestivalArchFx.new()
		add_child(_fx)

		set_arch_season(arch_season)

	func set_arch_season(season: String) -> void:
		arch_season = season
		var tex: Texture2D = TEX_FEST_ARCH_SPRING
		match arch_season:
			"autumn":
				tex = TEX_FEST_ARCH_AUTUMN
				_left_lantern = Vector2(-16.6, -44.2)
				_right_lantern = Vector2(15.5, -44.1)
				_light_color = Color(1.0, 0.74, 0.30, 1.0)
			"winter":
				tex = TEX_FEST_ARCH_WINTER
				_left_lantern = Vector2(-17.4, -39.6)
				_right_lantern = Vector2(17.0, -37.8)
				_light_color = Color(1.0, 0.88, 0.46, 1.0)
			_:
				tex = TEX_FEST_ARCH_SPRING
				_left_lantern = Vector2(-16.3, -37.9)
				_right_lantern = Vector2(15.2, -37.9)
				_light_color = Color(1.0, 0.86, 0.48, 1.0)

		if _base_spr != null:
			_base_spr.texture = tex
		if _top_spr != null and tex != null:
			var tw: float = maxf(1.0, float(tex.get_width()))
			var th: float = maxf(1.0, float(tex.get_height()))
			_top_spr.texture = tex
			_top_spr.region_rect = Rect2(0.0, 0.0, tw, roundf(th * 0.42))
			_top_spr.position = Vector2(-tw * ARCH_SCALE * 0.5, -37.0 - th * ARCH_SCALE * 0.5)
		if _fx != null:
			_fx.left_lantern = _left_lantern
			_fx.right_lantern = _right_lantern
			_fx.glow_color = _light_color
			_fx.queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		if _fx != null:
			_fx.clock = _clock
			_fx.queue_redraw()

	func get_dynamic_lights() -> Array[Dictionary]:
		var pulse_l: float = 0.88 + 0.12 * sin(_clock * 3.4)
		var pulse_r: float = 0.88 + 0.12 * sin(_clock * 3.6 + 1.3)
		return [
			{
				"pos": global_position + _left_lantern,
				"radius": 64.0,
				"color": _light_color,
				"strength": 0.80 * pulse_l,
			},
			{
				"pos": global_position + _right_lantern,
				"radius": 64.0,
				"color": _light_color,
				"strength": 0.80 * pulse_r,
			},
		]


class FestivalFeastStallInteractable extends StaticBody2D:
	## Interactive fairytale feast stump stall with brass samovar teapot, berry pie,
	## teacups, honey jar, rising steam wisps, and twinkling warm fairy lights.
	var owner_village: PopuhovoVillageScene
	var _fx: FestivalPropFxOverlay
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(34.0, 12.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var shadow := GroundShadowOval.new()
		shadow.position = Vector2(0.0, -2.0)
		shadow.rx = 26.0
		shadow.ry = 8.5
		shadow.alpha = 0.25
		shadow.z_index = -1
		add_child(shadow)

		var spr := Sprite2D.new()
		spr.texture = TEX_FEST_TREAT_STALL
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.90, 0.90)
		spr.position = Vector2(0.0, -27.0)
		add_child(spr)

		_fx = FestivalPropFxOverlay.new()
		_fx.fx_kind = "feast_stall"
		add_child(_fx)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _fx != null:
			_fx.clock = _clock
			_fx.queue_redraw()

	func get_dynamic_light() -> Dictionary:
		var pulse: float = 0.88 + 0.12 * sin(_clock * 4.2)
		return {
			"pos": global_position + Vector2(2.0, -18.0),
			"radius": 68.0,
			"color": Color(1.0, 0.82, 0.42, 1.0),
			"strength": 0.78 * pulse,
		}

	func get_prompt() -> String:
		return "[E] Угоститься чаем и пирогом с праздничного стола"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("eat", 1.0, global_position)
		FluffSystem.restore_hunger(18.0)
		FluffSystem.restore_energy(15.0)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_bubble_pop()
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -24.0), Color(1.0, 0.86, 0.44, 0.96))
		EventBus.toast_message.emit("Ах, какой ароматный чай из самовара и румяный ягодный пирог!")


class PuhPixClueInteractable extends Node2D:
	## Interactive «Пух-Пикс» detective clue spot with glowing blueberry pawprints
	## and floating magnifying sparkle; hides automatically once collected.
	var clue_id: String = "clue_footprints"
	var clue_title: String = "Черничные следы"
	var owner_village: PopuhovoVillageScene
	var _area: Area2D
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 20.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		_area.add_child(acol)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

		if not EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
			EventBus.lore_progress_changed.connect(_on_lore_progress_changed)
		if not EventBus.game_loaded.is_connected(_on_state_sync):
			EventBus.game_loaded.connect(_on_state_sync)
		if not EventBus.new_game_started.is_connected(_on_state_sync):
			EventBus.new_game_started.connect(_on_state_sync)
		_sync_visibility()

	func _exit_tree() -> void:
		if EventBus != null:
			if EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
				EventBus.lore_progress_changed.disconnect(_on_lore_progress_changed)
			if EventBus.game_loaded.is_connected(_on_state_sync):
				EventBus.game_loaded.disconnect(_on_state_sync)
			if EventBus.new_game_started.is_connected(_on_state_sync):
				EventBus.new_game_started.disconnect(_on_state_sync)

	func _on_lore_progress_changed() -> void:
		_sync_visibility()

	func _on_state_sync() -> void:
		_sync_visibility()

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if not visible or (owner_village != null and owner_village._ui_locked):
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _is_clue_found() -> bool:
		return FluffSystem.puhpix_clues_found.has(clue_id)

	func _sync_visibility() -> void:
		var found: bool = _is_clue_found()
		visible = not found
		set_process(not found)
		if _area != null:
			_area.collision_layer = 0 if found else 4
			_area.input_pickable = not found
		if not found:
			queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw_pawprint(origin: Vector2, rot: float, pulse: float) -> void:
		var glow_col := Color(0.46, 0.72, 1.0, 0.24 * pulse)
		var print_dark := Color(0.20, 0.16, 0.56, 0.92)
		var print_bright := Color(0.48, 0.54, 0.98, 0.92)
		draw_circle(origin, 5.2, glow_col)
		var c: float = cos(rot)
		var s: float = sin(rot)
		var pad_pts: Array[Vector2] = [
			Vector2(0.0, 1.0),
			Vector2(-2.4, -2.0),
			Vector2(0.0, -3.0),
			Vector2(2.4, -2.0),
		]
		for idx: int in range(pad_pts.size()):
			var lp: Vector2 = pad_pts[idx]
			var rp := Vector2(lp.x * c - lp.y * s, lp.x * s + lp.y * c) + origin
			var rad: float = 2.0 if idx == 0 else 1.15
			draw_circle(rp, rad + 0.5, print_dark)
			draw_circle(rp, rad, print_bright)

	func _draw() -> void:
		if not visible:
			return
		var pulse: float = 0.78 + 0.22 * sin(_clock * 4.2)
		# Soft ground detective aura ring
		draw_circle(Vector2(0.0, -1.0), 12.5, Color(0.42, 0.62, 1.0, 0.14 * pulse))
		# Three glowing blueberry pawprints trailing across the ground
		_draw_pawprint(Vector2(-7.0, 2.0), -0.35, pulse)
		_draw_pawprint(Vector2(1.0, -2.0), 0.18, pulse)
		_draw_pawprint(Vector2(8.0, 1.0), -0.20, pulse)

		# Floating magnifying lens + bright golden-blue detective sparkle above prints
		var bob_y: float = -15.5 + sin(_clock * 3.4) * 2.2
		var mag_c := Vector2(0.0, bob_y)
		draw_circle(mag_c, 7.5, Color(0.54, 0.84, 1.0, 0.22 * pulse))
		draw_line(mag_c + Vector2(2.5, 2.5), mag_c + Vector2(6.0, 6.0), Color(0.32, 0.18, 0.08, 0.96), 2.2)
		draw_line(mag_c + Vector2(2.5, 2.5), mag_c + Vector2(5.4, 5.4), Color(0.84, 0.62, 0.24, 0.96), 1.2)
		draw_circle(mag_c, 4.2, Color(0.24, 0.14, 0.06, 0.95))
		draw_circle(mag_c, 3.2, Color(0.94, 0.78, 0.32, 0.98))
		draw_circle(mag_c, 2.2, Color(0.76, 0.96, 1.0, 0.94))
		# Crisp starlight cross glint on the lens
		var glint_a: float = 0.65 + 0.35 * sin(_clock * 6.0)
		var gcol := Color(1.0, 0.98, 0.76, glint_a)
		draw_rect(Rect2(floorf(mag_c.x - 1.0), floorf(mag_c.y - 4.0), 1.0, 3.0), gcol)
		draw_rect(Rect2(floorf(mag_c.x - 2.0), floorf(mag_c.y - 3.0), 3.0, 1.0), gcol)

	func get_dynamic_light() -> Dictionary:
		if not visible:
			return {}
		var pulse: float = 0.85 + 0.15 * sin(_clock * 4.2)
		return {
			"pos": global_position + Vector2(0.0, -8.0),
			"radius": 44.0,
			"color": Color(0.56, 0.74, 1.0, 1.0),
			"strength": 0.68 * pulse,
		}

	func get_prompt() -> String:
		return "[E] Осмотреть улику «Пух-Пикса»"

	func interact(p: Node) -> void:
		if _is_clue_found():
			_sync_visibility()
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("peek", 0.85, global_position)
		var newly_found: bool = FluffSystem.find_puhpix_clue(clue_id)
		if not newly_found:
			_sync_visibility()
			return
		AudioSystem.play_flute_melody([659.25, 783.99, 987.77, 1318.51], 0.07)
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -8.0), Color(0.56, 0.76, 1.0, 0.96))

		var count_now: int = FluffSystem.puhpix_clues_found.size()
		EventBus.toast_message.emit(
			"Улика «Пух-Пикса» найдена (%d / 4): %s! (+1 Радужная пуговка)" % [count_now, clue_title]
		)
		_sync_visibility()
		if count_now >= 3:
			EventBus.lore_hub_requested.emit(0)


class HumanAltarGiftInteractable extends Node2D:
	## Cozy woven altar cloth holding the human village's daily gift bell beside Puhaltar.
	var owner_village: PopuhovoVillageScene
	var _bell_spr: Sprite2D
	var _clock: float = 0.0
	var _claimable: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_bell_spr = Sprite2D.new()
		_bell_spr.texture = TEX_ICON_HUMAN_BELL
		_bell_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_bell_spr.scale = Vector2(0.56, 0.56)
		_bell_spr.position = Vector2(0.0, -10.0)
		add_child(_bell_spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 22.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

		if not EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
			EventBus.lore_progress_changed.connect(_on_lore_progress_changed)
		if not EventBus.day_changed.is_connected(_on_day_sync):
			EventBus.day_changed.connect(_on_day_sync)
		if not EventBus.game_loaded.is_connected(_on_state_sync):
			EventBus.game_loaded.connect(_on_state_sync)
		if not EventBus.new_game_started.is_connected(_on_state_sync):
			EventBus.new_game_started.connect(_on_state_sync)
		_refresh_claimable()

	func _exit_tree() -> void:
		if EventBus != null:
			if EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
				EventBus.lore_progress_changed.disconnect(_on_lore_progress_changed)
			if EventBus.day_changed.is_connected(_on_day_sync):
				EventBus.day_changed.disconnect(_on_day_sync)
			if EventBus.game_loaded.is_connected(_on_state_sync):
				EventBus.game_loaded.disconnect(_on_state_sync)
			if EventBus.new_game_started.is_connected(_on_state_sync):
				EventBus.new_game_started.disconnect(_on_state_sync)

	func _on_lore_progress_changed() -> void:
		_refresh_claimable()

	func _on_day_sync(_day: int, _season: String, _total: int, _year: int) -> void:
		_refresh_claimable()

	func _on_state_sync() -> void:
		_refresh_claimable()

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_village != null and owner_village._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _can_claim() -> bool:
		return FluffSystem.can_claim_human_altar_gift()

	func _refresh_claimable() -> void:
		_claimable = _can_claim()
		if _bell_spr != null:
			_bell_spr.modulate = Color.WHITE if _claimable else Color(0.84, 0.80, 0.74, 0.85)
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		var cur_claimable: bool = _can_claim()
		if cur_claimable != _claimable:
			_refresh_claimable()
		if _bell_spr != null:
			var bob: float = sin(_clock * 3.0) * 1.4 if _claimable else 0.0
			_bell_spr.position = Vector2(0.0, -10.0 + bob)
			_bell_spr.rotation = sin(_clock * 2.4) * 0.08 if _claimable else 0.0
		if _claimable:
			queue_redraw()

	func _draw() -> void:
		# Ground shadow & cozy tiny woven cloth with crimson-gold embroidery
		draw_rect(Rect2(-12.0, -2.0, 24.0, 7.0), Color(0.10, 0.18, 0.08, 0.26))
		draw_rect(Rect2(-11.0, -5.0, 22.0, 8.0), Color("#382214"))
		draw_rect(Rect2(-10.0, -4.0, 20.0, 6.0), Color("#F2E5C6"))
		draw_rect(Rect2(-9.0, -3.0, 18.0, 4.0), Color("#FAF1DA"))
		# Embroidered crimson & gold trim stitches
		for sx: int in [-8, -4, 0, 4, 8]:
			draw_rect(Rect2(float(sx), -4.0, 2.0, 1.0), Color("#B83E3A"))
			draw_rect(Rect2(float(sx), 1.0, 2.0, 1.0), Color("#D2982E"))
		if _claimable:
			var pulse: float = 0.78 + 0.22 * sin(_clock * 3.8)
			draw_circle(Vector2(0.0, -11.0), 15.0, Color(1.0, 0.88, 0.44, 0.18 * pulse))
			draw_circle(Vector2(0.0, -11.0), 9.0, Color(1.0, 0.94, 0.62, 0.24 * pulse))
			for i: int in range(3):
				var p: float = fmod(_clock * 0.48 + float(i) * 0.33, 1.0)
				var a: float = sin(p * PI) * 0.92
				var gx: float = floorf((-7.0 + float(i) * 7.0) + sin(_clock * 2.4 + float(i) * 1.9) * 2.0)
				var gy: float = floorf(-12.0 - p * 14.0)
				draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), Color(1.0, 0.94, 0.56, a))
				draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), Color(1.0, 0.94, 0.56, a))

	func get_dynamic_light() -> Dictionary:
		if not _claimable:
			return {}
		var pulse: float = 0.86 + 0.14 * sin(_clock * 3.6)
		return {
			"pos": global_position + Vector2(0.0, -12.0),
			"radius": 52.0,
			"color": Color(1.0, 0.88, 0.46, 1.0),
			"strength": 0.76 * pulse,
		}

	func get_prompt() -> String:
		if _can_claim():
			return "[E] Принять дар человеческой деревни у Пухалтаря"
		return "[E] Колокольчик даров (приходите завтра)"

	func interact(p: Node) -> void:
		if not _can_claim():
			AudioSystem.play_flute_note(880.0, 0.16, 0.10)
			EventBus.toast_message.emit("Сегодняшний дар от соседней деревни уже собран — загляни к Пухалтарю завтра!")
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("pray", 0.9, global_position)
		var res: Dictionary = FluffSystem.claim_human_altar_gift()
		AudioSystem.play_celebrate_chord()
		AudioSystem.play_flute_note(1046.50, 0.26, 0.14)
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -14.0), Color(1.0, 0.90, 0.44, 0.98))

		var note_txt: String = str(res.get("note", ""))
		if note_txt.is_empty():
			note_txt = "Дар человеческой деревни принят! Записка: «Нашим добрым пушистым соседям — пусть в Попухово всегда будет тепло!»"
		EventBus.toast_message.emit("Дар людей (+2 Радужные пуговки): %s" % note_txt)
		_refresh_claimable()


class WinterIceRinkNode extends Node2D:
	## Translucent pastel-cyan frozen ice-skating rink overlay across Magic Pond & shore
	## with carved spiral skate marks and festive winter pine cones; winter-only!
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -14

	func _ready() -> void:
		if not EventBus.season_changed.is_connected(_on_season_changed):
			EventBus.season_changed.connect(_on_season_changed)
		if not EventBus.game_loaded.is_connected(_on_state_sync):
			EventBus.game_loaded.connect(_on_state_sync)
		if not EventBus.new_game_started.is_connected(_on_state_sync):
			EventBus.new_game_started.connect(_on_state_sync)
		_sync_season()

	func _exit_tree() -> void:
		if EventBus != null:
			if EventBus.season_changed.is_connected(_on_season_changed):
				EventBus.season_changed.disconnect(_on_season_changed)
			if EventBus.game_loaded.is_connected(_on_state_sync):
				EventBus.game_loaded.disconnect(_on_state_sync)
			if EventBus.new_game_started.is_connected(_on_state_sync):
				EventBus.new_game_started.disconnect(_on_state_sync)

	func _on_season_changed(_season_id: String) -> void:
		_sync_season()

	func _on_state_sync() -> void:
		_sync_season()

	func _sync_season() -> void:
		var is_winter: bool = TimeSystem.season_id == "winter"
		visible = is_winter
		set_process(is_winter)
		if is_winter:
			queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _make_ellipse_pts(center: Vector2, rx: float, ry: float, angle: float, steps: int = 32) -> PackedVector2Array:
		var pts := PackedVector2Array()
		var ca: float = cos(angle)
		var sa: float = sin(angle)
		for i: int in range(steps):
			var t: float = (float(i) / float(steps)) * TAU
			var lx: float = cos(t) * rx
			var ly: float = sin(t) * ry
			pts.append(center + Vector2(lx * ca - ly * sa, lx * sa + ly * ca))
		return pts

	func _draw_pine_cone(pos: Vector2) -> void:
		# Tiny festive snow-dusted winter pine cone + evergreen tuft
		draw_rect(Rect2(pos.x - 5.0, pos.y - 1.0, 10.0, 3.0), Color(0.18, 0.36, 0.24, 0.88))
		draw_rect(Rect2(pos.x - 3.0, pos.y - 5.0, 6.0, 5.0), Color("#362010"))
		draw_rect(Rect2(pos.x - 2.0, pos.y - 4.0, 4.0, 3.0), Color("#7B4D26"))
		draw_rect(Rect2(pos.x - 1.0, pos.y - 5.0, 2.0, 2.0), Color("#9E6836"))
		draw_rect(Rect2(pos.x - 2.0, pos.y - 6.0, 4.0, 2.0), Color(0.94, 0.98, 1.0, 0.94))

	func _draw() -> void:
		if not visible:
			return
		var shimmer: float = 0.86 + 0.14 * sin(_clock * 2.4)
		var ice_fill := Color(0.74, 0.94, 0.99, 0.64)
		var ice_core := Color(0.86, 0.98, 1.0, 0.56)
		var ice_rim := Color(0.94, 0.99, 1.0, 0.78)
		var skate_col := Color(0.96, 1.0, 1.0, 0.68)

		# Main frozen Magic Pond oval + southwest shore skating apron
		var pond_c := Vector2(80.0, -60.0)
		var pond_pts: PackedVector2Array = _make_ellipse_pts(pond_c, 104.0, 60.0, -0.14, 36)
		var pond_inner: PackedVector2Array = _make_ellipse_pts(pond_c, 92.0, 50.0, -0.14, 32)
		draw_colored_polygon(pond_pts, ice_fill)
		draw_colored_polygon(pond_inner, ice_core)
		var pond_outline: PackedVector2Array = pond_pts.duplicate()
		pond_outline.append(pond_pts[0])
		draw_polyline(pond_outline, ice_rim, 2.0)

		var apron_pts: PackedVector2Array = _make_ellipse_pts(Vector2(0.0, 0.0), 46.0, 24.0, -0.08, 28)
		var apron_inner: PackedVector2Array = _make_ellipse_pts(Vector2(0.0, 0.0), 38.0, 18.0, -0.08, 24)
		draw_colored_polygon(apron_pts, ice_fill)
		draw_colored_polygon(apron_inner, ice_core)
		var apron_outline: PackedVector2Array = apron_pts.duplicate()
		apron_outline.append(apron_pts[0])
		draw_polyline(apron_outline, ice_rim, 1.8)

		# Diagonal pastel crystal sheen streaks
		var sheen_col := Color(1.0, 1.0, 1.0, 0.24 * shimmer)
		draw_line(pond_c + Vector2(-58.0, -18.0), pond_c + Vector2(-18.0, -38.0), sheen_col, 3.0)
		draw_line(pond_c + Vector2(10.0, -24.0), pond_c + Vector2(56.0, -44.0), sheen_col, 2.6)
		draw_line(Vector2(-24.0, 4.0), Vector2(6.0, -12.0), sheen_col, 2.4)

		# Carved spiral & figure-8 skate marks etched into the ice
		var spiral_a := PackedVector2Array()
		for i: int in range(26):
			var t: float = float(i) * 0.34
			var r: float = 3.0 + float(i) * 0.92
			spiral_a.append(pond_c + Vector2(-16.0 + cos(t) * r * 1.35, -4.0 + sin(t) * r * 0.65))
		draw_polyline(spiral_a, skate_col, 1.2)

		var spiral_b := PackedVector2Array()
		for i: int in range(22):
			var t: float = float(i) * 0.36
			var r: float = 2.0 + float(i) * 0.72
			spiral_b.append(Vector2(4.0 + cos(t) * r * 1.25, -2.0 + sin(t) * r * 0.58))
		draw_polyline(spiral_b, skate_col, 1.1)

		var fig8 := PackedVector2Array()
		for i: int in range(29):
			var t: float = (float(i) / 28.0) * TAU
			var fx: float = pond_c.x + 36.0 + sin(t) * 24.0
			var fy: float = pond_c.y + 4.0 + sin(t * 2.0) * 11.0
			fig8.append(Vector2(fx, fy))
		draw_polyline(fig8, skate_col, 1.1)

		# Gentle twinkling ice-crystal glints across the frozen surface
		var glints: Array[Vector2] = [
			Vector2(-14.0, -4.0),
			Vector2(18.0, 5.0),
			pond_c + Vector2(-38.0, 10.0),
			pond_c + Vector2(14.0, -16.0),
			pond_c + Vector2(52.0, 14.0),
		]
		for i: int in range(glints.size()):
			var tw: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_clock * 3.6 + float(i) * 1.5))
			var gp: Vector2 = glints[i]
			var gc := Color(1.0, 1.0, 1.0, 0.85 * tw)
			draw_rect(Rect2(floorf(gp.x), floorf(gp.y - 2.0), 1.0, 5.0), gc)
			draw_rect(Rect2(floorf(gp.x - 2.0), floorf(gp.y), 5.0, 1.0), gc)

		# Tiny festive winter pine cones framing the skating rink corners
		for corner: Vector2 in [
			Vector2(-40.0, -12.0),
			Vector2(-36.0, 18.0),
			Vector2(40.0, 14.0),
			Vector2(34.0, -20.0),
		]:
			_draw_pine_cone(corner)


class IceRinkInteractable extends Node2D:
	## Winter-only skates marker beside the frozen Magic Pond shore.
	var owner_village: PopuhovoVillageScene
	var _area: Area2D
	var _skates_spr: Sprite2D
	var _clock: float = 0.0
	var _spinning: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_skates_spr = Sprite2D.new()
		_skates_spr.texture = TEX_ICON_ICE_SKATES
		_skates_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_skates_spr.scale = Vector2(0.62, 0.62)
		_skates_spr.position = Vector2(0.0, -13.0)
		add_child(_skates_spr)

		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 24.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		_area.add_child(acol)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

		if not EventBus.season_changed.is_connected(_on_season_changed):
			EventBus.season_changed.connect(_on_season_changed)
		if not EventBus.game_loaded.is_connected(_on_state_sync):
			EventBus.game_loaded.connect(_on_state_sync)
		if not EventBus.new_game_started.is_connected(_on_state_sync):
			EventBus.new_game_started.connect(_on_state_sync)
		_sync_season()

	func _exit_tree() -> void:
		if EventBus != null:
			if EventBus.season_changed.is_connected(_on_season_changed):
				EventBus.season_changed.disconnect(_on_season_changed)
			if EventBus.game_loaded.is_connected(_on_state_sync):
				EventBus.game_loaded.disconnect(_on_state_sync)
			if EventBus.new_game_started.is_connected(_on_state_sync):
				EventBus.new_game_started.disconnect(_on_state_sync)

	func _on_season_changed(_season_id: String) -> void:
		_sync_season()

	func _on_state_sync() -> void:
		_sync_season()

	func _sync_season() -> void:
		var is_winter: bool = TimeSystem.season_id == "winter"
		visible = is_winter
		set_process(is_winter)
		if _area != null:
			_area.collision_layer = 4 if is_winter else 0
			_area.input_pickable = is_winter
		if is_winter:
			queue_redraw()

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if not visible or (owner_village != null and owner_village._ui_locked):
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_village.player if owner_village != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		if _skates_spr != null:
			_skates_spr.position = Vector2(0.0, -13.0 + sin(_clock * 3.0) * 1.2)
		queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		var pulse: float = 0.80 + 0.20 * sin(_clock * 3.6)
		# Tiny snow-dusted wooden skate bench & frosty aura
		draw_rect(Rect2(-11.0, -1.0, 22.0, 4.0), Color(0.14, 0.22, 0.30, 0.28))
		draw_rect(Rect2(-9.0, -7.0, 18.0, 6.0), Color("#362012"))
		draw_rect(Rect2(-8.0, -6.0, 16.0, 4.0), Color("#8B5A2E"))
		draw_rect(Rect2(-9.0, -8.0, 18.0, 2.0), Color(0.92, 0.98, 1.0, 0.94))
		draw_circle(Vector2(0.0, -13.0), 13.5, Color(0.68, 0.95, 1.0, 0.20 * pulse))

	func get_dynamic_light() -> Dictionary:
		if not visible:
			return {}
		var pulse: float = 0.88 + 0.12 * sin(_clock * 3.2)
		return {
			"pos": global_position + Vector2(0.0, -12.0),
			"radius": 58.0,
			"color": Color(0.68, 0.95, 1.0, 1.0),
			"strength": 0.72 * pulse,
		}

	func get_prompt() -> String:
		return "[E] Покататься на коньках по замёрзшему пруду!"

	func interact(p: Node) -> void:
		if not visible or _spinning:
			return
		_spinning = true
		AudioSystem.play_flute_melody([1046.50, 1318.51, 1567.98, 2093.0], 0.065)
		AudioSystem.play_celebrate_chord()
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(12.0, -14.0), Color(0.74, 0.96, 1.0, 0.98))
			owner_village._spawn_landmark_burst(WINTER_ICE_RINK_POS + Vector2(0.0, -8.0), Color(0.94, 0.99, 1.0, 0.96))

		var res: Dictionary = FluffSystem.record_ice_rink_trick()
		var bonus_btns: int = int(res.get("bonus_buttons", 0))
		var toast_txt: String = (
			"Изящный пируэт на льду Волшебного пруда! (+15 пушистости, +%d Радужные пуговки!)" % bonus_btns
			if bonus_btns > 0
			else "Изящный пируэт на льду Волшебного пруда! (+15 пушистости · трюков: %d)" % FluffSystem.ice_rink_tricks_done
		)
		EventBus.toast_message.emit(toast_txt)

		if p is PlayerPopushok:
			var player_node: PlayerPopushok = p as PlayerPopushok
			if player_node.has_method("play_interaction_emote"):
				player_node.play_interaction_emote("play", 1.15, WINTER_ICE_RINK_POS)
			var vis: PopushokVisual = player_node.visual
			if vis != null:
				var tw: Tween = create_tween()
				tw.set_parallel(true)
				tw.tween_property(vis, "rotation", TAU, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				tw.tween_property(vis, "position:y", -10.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(vis, "position:y", 0.0, 0.33).set_delay(0.32).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
				tw.finished.connect(_on_spin_finished.bind(vis))
				return
		_spinning = false

	func _on_spin_finished(vis: PopushokVisual) -> void:
		if is_instance_valid(vis):
			vis.rotation = 0.0
			vis.position.y = 0.0
		_spinning = false


class VillageDepthLayer extends Node2D:
	var tree_entries: Array[Vector3] = []

	func _draw_soft_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
		for dy in range(-int(ry), int(ry) + 1, 2):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 2.0:
				draw_rect(Rect2(center.x - half_w, center.y + float(dy), half_w * 2.0, 2.0), col)

	func _draw() -> void:
		var shade_outer := Color(0.11, 0.28, 0.12, 0.12)
		var shade_inner := Color(0.11, 0.28, 0.12, 0.10)
		for entry: Vector3 in tree_entries:
			var tp := Vector2(entry.x, entry.y)
			var sc := entry.z
			_draw_soft_ellipse(tp + Vector2(0.0, 4.0 * sc), 86.0 * sc, 30.0 * sc, shade_outer)
			_draw_soft_ellipse(tp + Vector2(0.0, 2.0 * sc), 58.0 * sc, 20.0 * sc, shade_inner)


class CloudShadowLayer extends Node2D:
	var drift_x: float = 0.0
	var alpha_scale: float = 1.0
	var map_w: float = 832.0

	func _draw() -> void:
		if alpha_scale <= 0.02:
			return
		var col := Color(0.14, 0.22, 0.30, 0.05 * alpha_scale)
		var clouds: Array[Vector3] = [
			Vector3(fmod(drift_x, map_w + 140.0) - 70.0, 120.0, 34.0),
			Vector3(fmod(drift_x * 0.78 + 260.0, map_w + 140.0) - 70.0, 280.0, 40.0),
			Vector3(fmod(drift_x * 1.12 + 520.0, map_w + 140.0) - 70.0, 430.0, 30.0),
		]
		for c: Vector3 in clouds:
			var cx: float = c.x
			var cy: float = c.y
			var rx: float = c.z
			var ry: float = c.z * 0.44
			for dy in range(-int(ry), int(ry) + 1, 2):
				var half_w := rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / ry, 2.0)))
				if half_w >= 2.0:
					draw_rect(Rect2(cx - half_w, cy + dy, half_w * 2.0, 2.0), col)


func _ready() -> void:
	var map_data := DataRegistry.load_map("popuhovo_village")
	if map_data.is_empty():
		push_error("Failed to load popuhovo_village map")
		return

	_map_w = int(map_data.get("width", 52))
	_map_h = int(map_data.get("height", 36))
	_zones = map_data.get("zones", [])
	_zone_entries.clear()
	for z_v in _zones:
		if z_v is Dictionary:
			var z: Dictionary = z_v
			_zone_entries.append({
				"id": str(z.get("id", "")),
				"name_key": str(z.get("name_key", "")),
				"rect": Rect2(
					float(z.get("x", 0.0)),
					float(z.get("y", 0.0)),
					float(z.get("w", 0.0)),
					float(z.get("h", 0.0))
				),
			})

	_build_meadow_ground()
	_spawn_paths_and_depth(map_data)
	_spawn_stepping_stones(map_data)
	_spawn_ponds(map_data)
	_spawn_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_nests(map_data)
	_spawn_giant_trees(map_data)
	_spawn_village_props(map_data)
	_spawn_landmarks(map_data)
	_spawn_nature_props(map_data)
	_spawn_bushes(map_data)
	_spawn_npcs(map_data)
	_spawn_canon_lore_npcs()
	_spawn_canon_lore_world_spots()
	_spawn_player(map_data)
	_setup_sandbox_layers()
	_setup_social_director()
	_setup_mega_wave_7_directors()
	_setup_ambiance(map_data)

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_overlay = overlay
		_light_mat = overlay.material as ShaderMaterial

	EventBus.time_updated.connect(_on_time_updated)
	EventBus.trepuh_washed.connect(_on_trepuh_washed)
	EventBus.story_stage_changed.connect(_on_story_stage_changed)
	EventBus.story_arc_changed.connect(_on_onboarding_refresh_world)
	EventBus.onboarding_progression_changed.connect(_on_onboarding_refresh_world_0)
	EventBus.villager_met.connect(_on_villager_met_refresh_world)
	EventBus.new_game_started.connect(_on_new_game_reset_story)
	EventBus.game_loaded.connect(_on_game_loaded)
	EventBus.companion_changed.connect(_on_companion_changed)
	EventBus.festival_changed.connect(_on_festival_changed)
	EventBus.calendar_event_changed.connect(_on_calendar_event_changed)
	EventBus.day_changed.connect(_on_day_changed)
	EventBus.season_changed.connect(_on_season_changed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_sync_companion()
	_sync_calendar_plaza_props()
	_sync_festival_guests(FluffSystem.is_any_festival_active())
	_sync_chapter1_clean_forest()
	call_deferred("_sync_chapter1_clean_forest")
	call_deferred("_install_transition_controller")
	EventBus.zone_changed.emit.call_deferred("village")


func _exit_tree() -> void:
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.trepuh_washed.is_connected(_on_trepuh_washed):
		EventBus.trepuh_washed.disconnect(_on_trepuh_washed)
	if EventBus.story_stage_changed.is_connected(_on_story_stage_changed):
		EventBus.story_stage_changed.disconnect(_on_story_stage_changed)
	if EventBus.story_arc_changed.is_connected(_on_onboarding_refresh_world):
		EventBus.story_arc_changed.disconnect(_on_onboarding_refresh_world)
	if EventBus.onboarding_progression_changed.is_connected(_on_onboarding_refresh_world_0):
		EventBus.onboarding_progression_changed.disconnect(_on_onboarding_refresh_world_0)
	if EventBus.new_game_started.is_connected(_on_new_game_reset_story):
		EventBus.new_game_started.disconnect(_on_new_game_reset_story)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.disconnect(_on_companion_changed)
	if EventBus.festival_changed.is_connected(_on_festival_changed):
		EventBus.festival_changed.disconnect(_on_festival_changed)
	if EventBus.calendar_event_changed.is_connected(_on_calendar_event_changed):
		EventBus.calendar_event_changed.disconnect(_on_calendar_event_changed)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)


func _on_game_loaded() -> void:
	_sync_snezhinka_from_save()
	_sync_companion()
	_sync_calendar_plaza_props()
	_sync_falling_leaves_season()
	_sync_festival_guests(FluffSystem.is_any_festival_active())
	if _cornelius_finale_actor != null and is_instance_valid(_cornelius_finale_actor):
		_cornelius_finale_actor.sync_finale_state(true)
	if _winter_root_cellar_node != null and is_instance_valid(_winter_root_cellar_node):
		_winter_root_cellar_node.refresh_pantry_visual()


func _on_companion_changed(_cid: String) -> void:
	_sync_companion()


func _is_node_modal_open(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	if node.has_method("is_modal_open"):
		return bool(node.call("is_modal_open"))
	if node is CanvasLayer:
		return (node as CanvasLayer).visible
	if node is CanvasItem:
		return (node as CanvasItem).visible
	return false


func _has_heavy_modal_open() -> bool:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return false
	var main_node := tree.root.get_node_or_null("Main")
	if main_node == null:
		return false
	var ui_layer := main_node.get_node_or_null("UILayer")
	if ui_layer != null:
		for ch in ui_layer.get_children():
			if HEAVY_UI_MODALS.has(str(ch.name)) and _is_node_modal_open(ch):
				return true
	for ch in main_node.get_children():
		if HEAVY_MAIN_MODALS.has(str(ch.name)) and _is_node_modal_open(ch):
			return true
	return false


func _set_world_paused_by_modal(paused: bool) -> void:
	if _world_paused_by_modal == paused:
		return
	_world_paused_by_modal = paused
	var mode := Node.PROCESS_MODE_DISABLED if paused else Node.PROCESS_MODE_INHERIT
	if _ysort != null and is_instance_valid(_ysort):
		_ysort.process_mode = mode
	if _wildlife != null and is_instance_valid(_wildlife):
		_wildlife.process_mode = Node.PROCESS_MODE_DISABLED if (paused or not _wildlife.visible) else Node.PROCESS_MODE_INHERIT
	if _weather_overlay != null and is_instance_valid(_weather_overlay):
		_weather_overlay.process_mode = mode
	if not paused and visible:
		_update_lighting_shader()


func _on_ui_modal_changed(b: bool) -> void:
	_ui_locked = b
	if b:
		_is_dragging_map = false
	var should_pause := visible and b and _has_heavy_modal_open()
	_set_world_paused_by_modal(should_pause)


func _on_zoom_delta_requested(d: float) -> void:
	if not visible:
		return
	_apply_zoom(_zoom_level + d)


func _on_viewport_size_changed() -> void:
	if not visible:
		return
	_apply_zoom(_zoom_level)


func _install_transition_controller() -> void:
	var p := get_parent()
	if p == null or p.get_node_or_null("NestTransitionController") != null:
		return
	var ctrl := NestTransitionController.new()
	ctrl.name = "NestTransitionController"
	ctrl.village = self
	p.add_child(ctrl)


func set_village_active(active: bool, return_pos: Vector2 = Vector2.ZERO) -> void:
	visible = active
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	_is_dragging_map = false
	_cam_pan_offset = Vector2.ZERO
	if not active:
		_set_world_paused_by_modal(false)
		if _light_overlay != null and is_instance_valid(_light_overlay):
			_light_overlay.visible = true
	if _cam != null:
		_cam.enabled = active
		_cam.position = Vector2.ZERO
		if active:
			_cam.make_current()
	if active:
		if player != null and return_pos != Vector2.ZERO:
			player.position = return_pos
		if player != null:
			EventBus.flight_mode_changed.emit(player.is_flying)
		_sync_snezhinka_from_save()
		_sync_companion()
		if player != null and (FluffSystem.story_stage == 3 or FluffSystem.trepuh_leading_to_bath) and _snezhinka_npc != null and is_instance_valid(_snezhinka_npc) and _snezhinka_npc.is_following_player:
			_snezhinka_npc.position = player.position + Vector2(-20.0, 4.0)
		if player != null:
			_snap_active_companion_to_player()
		_apply_zoom(_zoom_level)
		_set_world_paused_by_modal(_ui_locked and _has_heavy_modal_open())
		_update_lighting_shader()
		EventBus.zone_changed.emit("village")
		if _pending_squeak_dialogue:
			_pending_squeak_dialogue = false
			call_deferred("_trigger_squeak_dialogue_now")


func _on_new_game_reset_story() -> void:
	_tummy_rumble_triggered = false
	_squeak_triggered = false
	_pending_squeak_dialogue = false
	if _snezhinka_npc != null and is_instance_valid(_snezhinka_npc):
		_snezhinka_npc.reset_to_wild_trepuh()
	_sync_calendar_plaza_props()
	_sync_falling_leaves_season()
	if _winter_root_cellar_node != null and is_instance_valid(_winter_root_cellar_node):
		_winter_root_cellar_node.refresh_pantry_visual()
	_sync_festival_guests(FluffSystem.is_any_festival_active())
	if _cornelius_finale_actor != null and is_instance_valid(_cornelius_finale_actor):
		_cornelius_finale_actor.sync_finale_state(true)


func _sync_snezhinka_from_save() -> void:
	_tummy_rumble_triggered = FluffSystem.story_stage >= 1
	_squeak_triggered = FluffSystem.story_stage >= 2
	_pending_squeak_dialogue = false
	if _snezhinka_npc != null and is_instance_valid(_snezhinka_npc):
		if FluffSystem.is_snezhinka_with_gnezdyuh():
			_snezhinka_npc.set_hidden_away(true)
		elif FluffSystem.is_snezhinka_rescued():
			_snezhinka_npc.set_hidden_away(false)
			_snezhinka_npc.apply_clean_state_silent()
			_snezhinka_npc.start_following_player()
		elif FluffSystem.trepuh_leading_to_bath:
			_snezhinka_npc.restore_leading_to_bath_silent()
		else:
			_snezhinka_npc.reset_to_wild_trepuh()


func schedule_tummy_rumble() -> void:
	if _tummy_rumble_triggered:
		return
	_tummy_rumble_triggered = true
	await get_tree().create_timer(2.0).timeout
	if not is_instance_valid(self) or not visible or _ui_locked or player == null or player.dialogue_open:
		if is_instance_valid(self) and not visible:
			_tummy_rumble_triggered = false
		return
	if player.visual != null:
		player.visual.play_action("tummy_ache", 1.15)
		player.visual.show_speech(DataRegistry.loc("CHIRP_TUMMY"), 2.0)
	AudioSystem.play_chirp("player_baby")
	EventBus.dialogue_requested.emit("story_tummy_rumble", null)


func _on_story_stage_changed(stage: int, _berries: int) -> void:
	if stage == 2 and not _squeak_triggered:
		_squeak_triggered = true
		if visible:
			await get_tree().create_timer(0.55).timeout
			if is_instance_valid(self) and visible:
				_trigger_squeak_dialogue_now()
		else:
			_pending_squeak_dialogue = true


func _trigger_squeak_dialogue_now() -> void:
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("peek", 0.95)
	EventBus.dialogue_requested.emit("story_heard_squeak", null)


func _add_static_light(world_pos: Vector2, radius: float, intensity: float, col: Vector4, flickers: bool = false) -> void:
	_static_lights_pr.append(Vector4(world_pos.x, world_pos.y, radius, intensity))
	_static_lights_col.append(col)
	_static_lights_flicker.append(flickers)


func _build_meadow_ground() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(TEX_MEADOW)
	atlas.texture_region_size = Vector2i(16, 16)
	for ty in range(6):
		for tx in range(6):
			atlas.create_tile(Vector2i(tx, ty))
	ts.add_source(atlas, 0)

	var layer := TileMapLayer.new()
	layer.name = "MeadowLayer"
	layer.tile_set = ts
	layer.z_index = -20

	for y in range(_map_h):
		for x in range(_map_w):
			layer.set_cell(Vector2i(x, y), 0, Vector2i(x % 6, y % 6))

	add_child(layer)


func _spawn_paths_and_depth(map_data: Dictionary) -> void:
	var paths_tex := load(TEX_PATHS_OVERLAY)
	if paths_tex != null:
		var paths := Sprite2D.new()
		paths.name = "VillagePathsOverlay"
		paths.texture = paths_tex
		paths.centered = false
		paths.z_index = -19
		add_child(paths)

	var depth := VillageDepthLayer.new()
	depth.name = "VillageDepthLayer"
	depth.z_index = -18
	var entries: Array[Vector3] = []
	for t in map_data.get("trees", []):
		entries.append(Vector3(float(t["x"]), float(t["y"]), float(t.get("scale", 1.0))))
	depth.tree_entries = entries
	add_child(depth)


func _spawn_stepping_stones(map_data: Dictionary) -> void:
	var tex := load(TEX_STONES)
	for ss in map_data.get("stepping_stones", []):
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = Vector2(float(ss["x"]), float(ss["y"]))
		spr.z_index = -15
		add_child(spr)


func _spawn_bounds() -> void:
	var w := float(_map_w * 16)
	var h := float(_map_h * 16)
	var bounds := StaticBody2D.new()
	bounds.name = "VillageBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0

	var walls: Array[Rect2] = [
		Rect2(-16.0, -16.0, w + 32.0, 56.0),
		Rect2(-16.0, h - 10.0, w + 32.0, 26.0),
		Rect2(-16.0, 0.0, 28.0, h),
		Rect2(w - 12.0, 0.0, 28.0, h),
	]
	for rect: Rect2 in walls:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.position + rect.size * 0.5
		bounds.add_child(col)

	add_child(bounds)


func _spawn_nests(map_data: Dictionary) -> void:
	for nd in map_data.get("nests", []):
		var variant := str(nd.get("variant", "royal"))
		var fname := str(NEST_PATHS.get(variant, "nest_royal_snezhik.png"))
		var tex: Texture2D = load("%s%s" % [NEST_DIR, fname])
		if tex == null:
			continue
		var npos := Vector2(float(nd["x"]), float(nd["y"]))
		var nh := float(tex.get_height())
		var nw := float(tex.get_width())

		var shadow := GroundShadowOval.new()
		shadow.position = npos + Vector2(0.0, -5.0)
		shadow.rx = nw * 0.48
		shadow.ry = 13.0
		shadow.alpha = 0.25
		shadow.z_index = -12
		add_child(shadow)

		var body := StaticBody2D.new()
		body.name = "Nest_%s" % str(nd.get("id", variant))
		body.position = npos
		body.collision_layer = 9
		body.collision_mask = 0

		var col := CollisionShape2D.new()
		var cap := CapsuleShape2D.new()
		cap.radius = 15.0
		cap.height = clampf(nw * 0.80, 46.0, 152.0)
		col.shape = cap
		col.rotation = PI * 0.5
		col.position = Vector2(0.0, -14.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = Vector2(0.0, -nh * 0.5)
		body.add_child(spr)

		# Cozy window and charm night glow per nest variant
		if variant == "royal":
			_add_static_light(npos + Vector2(-18.0, -26.0), 44.0, 0.88, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(18.0, -26.0), 44.0, 0.88, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(-4.0, -74.0), 54.0, 0.95, Vector4(1.0, 0.74, 0.30, 1.0), true)
			_add_static_light(npos + Vector2(26.0, -70.0), 36.0, 0.78, Vector4(0.54, 0.88, 1.0, 1.0))
			var frost := CPUParticles2D.new()
			frost.position = Vector2(30.0, -68.0)
			frost.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			frost.emission_sphere_radius = 6.0
			frost.amount = 6
			frost.lifetime = 1.6
			frost.gravity = Vector2(0, 5.0)
			frost.initial_velocity_min = 1.0
			frost.initial_velocity_max = 3.5
			frost.scale_amount_min = 1.0
			frost.scale_amount_max = 1.6
			frost.color = Color(0.76, 0.94, 1.0, 0.85)
			SparkleFx.style(frost, "snowflake")
			body.add_child(frost)
		elif variant == "kindergarten":
			_add_static_light(npos + Vector2(-16.0, -28.0), 42.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(18.0, -28.0), 42.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(-4.0, -84.0), 46.0, 0.88, Vector4(1.0, 0.80, 0.36, 1.0))
		elif variant == "kindergarten_twin":
			_add_static_light(npos + Vector2(-24.0, -28.0), 44.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(28.0, -24.0), 42.0, 0.84, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(0.0, -56.0), 36.0, 0.72, Vector4(1.0, 0.86, 0.48, 1.0))
			var cradle := BabyNurseryCradleInteractable.new()
			cradle.name = "BabyNurseryCradle"
			cradle.owner_village = self
			cradle.position = BABY_NURSERY_CRADLE_POS
			_ysort.add_child(cradle)
			_add_static_light(BABY_NURSERY_CRADLE_POS + Vector2(0.0, -14.0), 36.0, 0.72, Vector4(1.0, 0.88, 0.54, 1.0), true)
		elif variant == "herbalist":
			_add_static_light(npos + Vector2(-16.0, -26.0), 42.0, 0.84, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(16.0, -26.0), 42.0, 0.82, Vector4(0.76, 0.96, 0.64, 1.0))
			_add_static_light(npos + Vector2(0.0, -76.0), 44.0, 0.84, Vector4(1.0, 0.80, 0.36, 1.0))
		elif variant == "mushroom_healer":
			_add_static_light(npos + Vector2(18.0, -32.0), 46.0, 0.88, Vector4(1.0, 0.82, 0.38, 1.0))
			_add_static_light(npos + Vector2(-16.0, -42.0), 38.0, 0.78, Vector4(0.76, 0.96, 0.64, 1.0))
		elif variant == "stump_bakery":
			_add_static_light(npos + Vector2(0.0, -30.0), 50.0, 0.92, Vector4(1.0, 0.74, 0.30, 1.0), true)
			_add_static_light(npos + Vector2(22.0, -26.0), 38.0, 0.80, Vector4(1.0, 0.80, 0.38, 1.0))
		elif variant == "burrow_low":
			_add_static_light(npos + Vector2(16.0, -24.0), 44.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(-14.0, -22.0), 36.0, 0.76, Vector4(1.0, 0.82, 0.42, 1.0))
		elif variant == "post":
			_add_static_light(npos + Vector2(6.0, -24.0), 40.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(2.0, -68.0), 48.0, 0.90, Vector4(1.0, 0.78, 0.34, 1.0), true)
			var ob := OrderBoardInteractable.new()
			ob.name = "OrderBoardInteractable"
			ob.owner_village = self
			ob.position = npos + Vector2(54.0, 14.0)
			_ysort.add_child(ob)
			_add_static_light(ob.position + Vector2(0.0, -24.0), 34.0, 0.78, Vector4(1.0, 0.86, 0.44, 1.0))
		elif variant == "pumpkin":
			_add_static_light(npos + Vector2(-20.0, -24.0), 46.0, 0.92, Vector4(1.0, 0.74, 0.30, 1.0))
			_add_static_light(npos + Vector2(20.0, -24.0), 46.0, 0.92, Vector4(1.0, 0.74, 0.30, 1.0))
			_add_static_light(npos + Vector2(0.0, -68.0), 42.0, 0.86, Vector4(1.0, 0.78, 0.34, 1.0))
		else:
			_add_static_light(npos + Vector2(-18.0, -26.0), 42.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))
			_add_static_light(npos + Vector2(18.0, -26.0), 42.0, 0.86, Vector4(1.0, 0.80, 0.36, 1.0))

		_ysort.add_child(body)

		var door := NestDoorInteractable.new()
		door.nest_id = str(nd.get("id", variant))
		door.variant = variant
		door.return_pos = npos + Vector2(0.0, 14.0)
		door.position = npos + Vector2(0.0, 2.0)
		add_child(door)


func _spawn_giant_trees(map_data: Dictionary) -> void:
	var loaded := {}
	for k in TREE_PATHS.keys():
		loaded[k] = load(str(TREE_PATHS[k]))

	for t in map_data.get("trees", []):
		var tpos := Vector2(float(t["x"]), float(t["y"]))
		var flip_h := bool(t.get("flip_h", false))
		var variant := str(t.get("variant", "oak"))
		var sc := float(t.get("scale", 1.0))
		var tree_tex: Texture2D = loaded.get(variant, loaded["oak"])

		var shadow := GroundShadowOval.new()
		shadow.position = tpos + Vector2(0.0, -6.0 * sc)
		shadow.rx = 60.0 * sc
		shadow.ry = 16.0 * sc
		shadow.alpha = 0.24
		shadow.z_index = -12
		add_child(shadow)

		var tree := StaticBody2D.new()
		tree.position = tpos
		tree.collision_layer = 9
		tree.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(maxf(24.0, 42.0 * sc), maxf(12.0, 18.0 * sc))
		col.shape = shape
		col.position = Vector2(0.0, -12.0 * sc)
		tree.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tree_tex
		spr.flip_h = flip_h
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, -float(tree_tex.get_height()) * 0.45 * sc)
		tree.add_child(spr)

		_tree_entries.append({"pos": tpos, "scale": sc, "sprite": spr})
		_ysort.add_child(tree)


func _spawn_ponds(map_data: Dictionary) -> void:
	for p in map_data.get("ponds", []):
		var px := float(p["x"])
		var py := float(p["y"])
		var rx := float(p["rx"]) * 0.85
		var ry := float(p["ry"]) * 0.80
		var body := StaticBody2D.new()
		body.name = "Pond_%s" % str(p.get("id", "water"))
		body.position = Vector2(px, py)
		body.rotation = float(p.get("angle", 0.0))
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CapsuleShape2D.new()
		shape.radius = minf(rx, ry)
		shape.height = maxf(shape.radius * 2.0, maxf(rx, ry) * 2.0)
		col.shape = shape
		if rx >= ry:
			col.rotation = PI * 0.5
		body.add_child(col)
		add_child(body)
		_pond_bodies.append(body)
		_add_static_light(Vector2(px, py), maxf(rx, ry) * 1.1, 0.72, Vector4(0.56, 0.90, 1.0, 1.0))


func _spawn_landmarks(map_data: Dictionary) -> void:
	for lm in map_data.get("landmarks", []):
		var sprite_rel := str(lm.get("sprite", ""))
		var full_path := sprite_rel if sprite_rel.begins_with("res://") else "%s%s" % [NEST_DIR, sprite_rel]
		if not ResourceLoader.exists(full_path):
			continue
		var tex: Texture2D = load(full_path)
		if tex == null:
			continue
		var lpos := Vector2(float(lm["x"]), float(lm["y"]))
		var lh := float(tex.get_height())
		var lw := float(tex.get_width())

		var shadow := GroundShadowOval.new()
		shadow.position = lpos + Vector2(0.0, -3.0)
		shadow.rx = lw * 0.44
		shadow.ry = 9.0
		shadow.alpha = 0.22
		shadow.z_index = -12
		add_child(shadow)

		var body := StaticBody2D.new()
		body.name = "Landmark_%s" % str(lm.get("id", "prop"))
		body.position = lpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(float(lm.get("col_w", 32)), float(lm.get("col_h", 14)))
		col.shape = shape
		col.position = Vector2(0.0, -shape.size.y * 0.5)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = Vector2(0.0, -lh * 0.46)
		body.add_child(spr)

		if lm.has("travel_dest"):
			var gate := TravelGateInteractable.new()
			gate.destination_id = str(lm["travel_dest"])
			gate.prompt_key = str(lm.get("prompt_key", "PROMPT_TRAVEL_CRYSTAL"))
			gate.required_arc = int(lm.get("required_arc", 1))
			gate.locked_toast_key = str(lm.get("locked_toast_key", ""))
			gate.return_pos = lpos + Vector2(float(lm.get("return_dx", -36.0)), float(lm.get("return_dy", 0.0)))
			gate.position = Vector2(0.0, 4.0)
			body.add_child(gate)
		elif lm.has("enter_interior"):
			var door := NestDoorInteractable.new()
			door.nest_id = str(lm["enter_interior"])
			door.variant = door.nest_id
			door.prompt_key = str(lm.get("prompt_key", "PROMPT_ENTER_NEST"))
			door.return_pos = lpos + Vector2(float(lm.get("return_dx", 0.0)), float(lm.get("return_dy", 22.0)))
			door.position = Vector2(0.0, 4.0)
			body.add_child(door)
		else:
			var inter := DialogueInteractable.new()
			inter.prompt_key = str(lm.get("prompt_key", "PROMPT_SIGNPOST"))
			inter.dialogue_id = str(lm.get("dialogue", "village_signpost"))
			inter.action_id = str(lm.get("action", ""))
			inter.owner_village = self
			inter.interact_radius = maxf(24.0, lw * 0.42)
			inter.position = Vector2(0.0, 4.0)
			body.add_child(inter)

		var lm_id := str(lm.get("id", ""))
		if lm_id == "bramble_hollow":
			body.add_to_group("bramble_thorns")
		if lm_id == "hot_spring":
			var steam := CPUParticles2D.new()
			steam.position = Vector2(2.0, -34.0)
			steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			steam.emission_rect_extents = Vector2(18.0, 6.0)
			steam.amount = 10
			steam.lifetime = 1.8
			steam.gravity = Vector2(0.0, -9.0)
			steam.initial_velocity_min = 1.5
			steam.initial_velocity_max = 4.0
			steam.scale_amount_min = 1.4
			steam.scale_amount_max = 2.4
			steam.color = Color(0.84, 0.98, 1.0, 0.58)
			SparkleFx.style(steam, "steam")
			body.add_child(steam)
		elif lm_id == "spirit_wigwam":
			var wisps := CPUParticles2D.new()
			wisps.position = Vector2(0.0, -56.0)
			wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			wisps.emission_sphere_radius = 18.0
			wisps.amount = 6
			wisps.lifetime = 1.8
			wisps.gravity = Vector2(0.0, -7.0)
			wisps.scale_amount_min = 1.0
			wisps.scale_amount_max = 1.7
			wisps.color = Color(0.68, 0.96, 0.94, 0.80)
			SparkleFx.style(wisps, "orb")
			body.add_child(wisps)
		elif lm_id == "salon_puhmuh":
			var sheen := CPUParticles2D.new()
			sheen.position = Vector2(14.0, -30.0)
			sheen.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			sheen.emission_sphere_radius = 12.0
			sheen.amount = 5
			sheen.lifetime = 1.6
			sheen.gravity = Vector2(0.0, -5.0)
			sheen.scale_amount_min = 0.9
			sheen.scale_amount_max = 1.5
			sheen.color = Color(1.0, 0.82, 0.90, 0.80)
			SparkleFx.style(sheen, "sparkle")
			body.add_child(sheen)
		elif lm_id == "magic_greenhouse":
			var pollen := CPUParticles2D.new()
			pollen.position = Vector2(0.0, -34.0)
			pollen.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			pollen.emission_sphere_radius = 18.0
			pollen.amount = 6
			pollen.lifetime = 1.9
			pollen.gravity = Vector2(0.0, -4.0)
			pollen.scale_amount_min = 0.9
			pollen.scale_amount_max = 1.5
			pollen.color = Color(0.94, 1.0, 0.68, 0.72)
			SparkleFx.style(pollen, "glint")
			body.add_child(pollen)
		elif lm_id == "magic_marshes_gate":
			var bog_wisps := CPUParticles2D.new()
			bog_wisps.position = Vector2(0.0, -32.0)
			bog_wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			bog_wisps.emission_sphere_radius = 20.0
			bog_wisps.amount = 8
			bog_wisps.lifetime = 2.0
			bog_wisps.gravity = Vector2(0.0, -5.0)
			bog_wisps.scale_amount_min = 1.0
			bog_wisps.scale_amount_max = 1.6
			bog_wisps.color = Color(0.56, 1.0, 0.86, 0.86)
			SparkleFx.style(bog_wisps, "orb")
			body.add_child(bog_wisps)
		elif lm_id == "snow_peaks_gate":
			var snow_glints := CPUParticles2D.new()
			snow_glints.position = Vector2(0.0, -32.0)
			snow_glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			snow_glints.emission_sphere_radius = 20.0
			snow_glints.amount = 10
			snow_glints.lifetime = 2.1
			snow_glints.gravity = Vector2(0.0, -4.0)
			snow_glints.scale_amount_min = 1.0
			snow_glints.scale_amount_max = 1.7
			snow_glints.color = Color(0.62, 0.96, 1.0, 0.90)
			SparkleFx.style(snow_glints, "snowflake")
			body.add_child(snow_glints)
		elif lm_id == "dragon_castle_gate":
			var castle_sparks := CPUParticles2D.new()
			castle_sparks.position = Vector2(0.0, -34.0)
			castle_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			castle_sparks.emission_sphere_radius = 22.0
			castle_sparks.amount = 10
			castle_sparks.lifetime = 2.0
			castle_sparks.gravity = Vector2(0.0, -6.0)
			castle_sparks.scale_amount_min = 1.0
			castle_sparks.scale_amount_max = 1.8
			castle_sparks.color = Color(1.0, 0.80, 0.38, 0.92)
			SparkleFx.style(castle_sparks, "ember")
			body.add_child(castle_sparks)
		elif lm_id == "underground_dungeon_gate":
			var dungeon_spores := CPUParticles2D.new()
			dungeon_spores.position = Vector2(0.0, -24.0)
			dungeon_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			dungeon_spores.emission_rect_extents = Vector2(24.0, 12.0)
			dungeon_spores.amount = 12
			dungeon_spores.lifetime = 2.4
			dungeon_spores.gravity = Vector2(0.0, -7.0)
			dungeon_spores.initial_velocity_min = 2.0
			dungeon_spores.initial_velocity_max = 6.0
			dungeon_spores.spread = 35.0
			dungeon_spores.direction = Vector2.UP
			dungeon_spores.scale_amount_min = 1.1
			dungeon_spores.scale_amount_max = 2.0
			SparkleFx.style(dungeon_spores, "orb")
			var spore_grad := Gradient.new()
			spore_grad.colors = PackedColorArray([
				Color(0.46, 0.96, 0.84, 0.0),
				Color(0.56, 0.98, 0.86, 0.92),
				Color(0.98, 0.90, 0.48, 0.86),
				Color(0.98, 0.90, 0.48, 0.0),
			])
			spore_grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
			dungeon_spores.color_ramp = spore_grad
			body.add_child(dungeon_spores)

		var light_cfg: Dictionary = lm.get("light", {})
		if not light_cfg.is_empty():
			var lpos_off := Vector2(float(light_cfg.get("dx", 0.0)), float(light_cfg.get("dy", -16.0)))
			var lcol := Vector4(float(light_cfg.get("r", 1.0)), float(light_cfg.get("g", 0.8)), float(light_cfg.get("b", 0.4)), 1.0)
			_add_static_light(lpos + lpos_off, float(light_cfg.get("radius", 60.0)), float(light_cfg.get("intensity", 0.85)), lcol, true)

		_ysort.add_child(body)

	# Cozy Magic Pond south-shore fishing spot
	var pond_fish_pos := Vector2(1426.0, 622.0)
	var pond_fish_shadow := GroundShadowOval.new()
	pond_fish_shadow.position = pond_fish_pos + Vector2(0.0, -1.0)
	pond_fish_shadow.rx = 11.0
	pond_fish_shadow.ry = 4.0
	pond_fish_shadow.alpha = 0.22
	pond_fish_shadow.z_index = -12
	add_child(pond_fish_shadow)

	var pond_fish := FishingSpotInteractable.new()
	pond_fish.name = "PondFishingSpot"
	pond_fish.position = pond_fish_pos
	pond_fish.owner_village = self
	pond_fish.game_id = "water_fishing_pond"
	pond_fish.prompt_text = "[E] Порыбачить у Волшебного пруда"
	pond_fish.ripple_offset = Vector2(2.0, -30.0)
	_ysort.add_child(pond_fish)
	_add_static_light(pond_fish_pos + Vector2(2.0, -28.0), 54.0, 0.76, Vector4(0.56, 0.94, 1.0, 1.0), true)


func _spawn_village_props(map_data: Dictionary) -> void:
	# Wash tubs (central village + eastern bog warm spring)
	var tubs: Array = map_data.get("wash_tubs", [])
	if tubs.is_empty():
		var wt: Dictionary = map_data.get("wash_tub", {})
		if not wt.is_empty():
			tubs = [wt]
	for wt_item in tubs:
		var tub := WashTub.new()
		tub.position = Vector2(float(wt_item["x"]), float(wt_item["y"]))
		_ysort.add_child(tub)
		_add_static_light(tub.position + Vector2(0.0, -14.0), 38.0, 0.66, Vector4(0.60, 0.92, 1.0, 1.0))

	# Plaza campfire with kettle & rising warm embers
	for mpos: Vector2 in [Vector2(700.0, 636.0), Vector2(694.0, 224.0), Vector2(1298.0, 266.0)]:
		var moss := SoftMossBed.new()
		moss.position = mpos
		_ysort.add_child(moss)

	var cf: Dictionary = map_data.get("campfire", {})
	if not cf.is_empty():
		var cpos := Vector2(float(cf["x"]), float(cf["y"]))
		var body := StaticBody2D.new()
		body.position = cpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(24, 12)
		col.shape = shape
		col.position = Vector2(0.0, -5.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load("%svillage_campfire.png" % VILLAGE_DIR)
		spr.position = Vector2(0.0, -13.0)
		body.add_child(spr)

		var sparks := CPUParticles2D.new()
		sparks.position = Vector2(0.0, -12.0)
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		sparks.emission_rect_extents = Vector2(5.0, 2.0)
		sparks.amount = 6
		sparks.lifetime = 1.1
		sparks.gravity = Vector2(0.0, -14.0)
		sparks.initial_velocity_min = 1.0
		sparks.initial_velocity_max = 3.0
		sparks.scale_amount_min = 1.0
		sparks.scale_amount_max = 1.6
		sparks.color = Color(1.0, 0.74, 0.30, 0.88)
		SparkleFx.style(sparks, "ember")
		body.add_child(sparks)

		var cf_inter := CampfireInteractable.new()
		cf_inter.owner_village = self
		body.add_child(cf_inter)

		_ysort.add_child(body)
		_add_static_light(cpos + Vector2(0.0, -10.0), 72.0, 1.0, Vector4(1.0, 0.68, 0.26, 1.0), true)

	# Barter tree stump with berry lattice pie & acorn teacup
	var bs: Dictionary = map_data.get("barter_stump", {})
	if not bs.is_empty():
		var bpos := Vector2(float(bs["x"]), float(bs["y"]))
		var body := StaticBody2D.new()
		body.position = bpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28, 12)
		col.shape = shape
		col.position = Vector2(0.0, -5.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load("%sbarter_stump_pie.png" % VILLAGE_DIR)
		spr.position = Vector2(0.0, -12.0)
		body.add_child(spr)

		var inter := DialogueInteractable.new()
		inter.prompt_key = "PROMPT_BARTER"
		inter.dialogue_id = "barter_stump_interact"
		inter.owner_village = self
		inter.interact_radius = 18.0
		body.add_child(inter)
		_ysort.add_child(body)

	# Village signpost
	var sp: Dictionary = map_data.get("signpost", {})
	if not sp.is_empty():
		var spos := Vector2(float(sp["x"]), float(sp["y"]))
		var body := StaticBody2D.new()
		body.position = spos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 8)
		col.shape = shape
		col.position = Vector2(0.0, -3.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load("%sstreet_signpost.png" % VILLAGE_DIR)
		spr.position = Vector2(0.0, -14.0)
		body.add_child(spr)

		var inter := DialogueInteractable.new()
		inter.prompt_key = "PROMPT_SIGNPOST"
		inter.dialogue_id = "village_signpost"
		inter.owner_village = self
		inter.interact_radius = 16.0
		body.add_child(inter)
		_ysort.add_child(body)

	# Street branch lantern posts
	var ltex := load("%slantern_post.png" % VILLAGE_DIR)
	for ln in map_data.get("lanterns", []):
		var lpos := Vector2(float(ln["x"]), float(ln["y"]))
		var flip_h := bool(ln.get("flip_h", false))
		var body := StaticBody2D.new()
		body.position = lpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 8)
		col.shape = shape
		col.position = Vector2(0.0, -3.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = ltex
		spr.flip_h = flip_h
		spr.position = Vector2(0.0, -21.0)
		body.add_child(spr)
		_ysort.add_child(body)

		var bulb_x := 8.0 if flip_h else -8.0
		_add_static_light(lpos + Vector2(bulb_x, -26.0), 58.0, 0.96, Vector4(1.0, 0.78, 0.34, 1.0), true)

	# Woven willow garden fences
	var ftex := load("%swicker_fence.png" % VILLAGE_DIR)
	for fn in map_data.get("fences", []):
		var fpos := Vector2(float(fn["x"]), float(fn["y"]))
		var body := StaticBody2D.new()
		body.position = fpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(34, 8)
		col.shape = shape
		col.position = Vector2(0.0, -4.0)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = ftex
		spr.flip_h = bool(fn.get("flip_h", false))
		spr.position = Vector2(0.0, -9.0)
		body.add_child(spr)
		_ysort.add_child(body)
		if fpos.distance_to(Vector2(840.0, 514.0)) < 12.0:
			_plaza_north_fence = body

	# Permanent Cozy Gift-Wrapping Ribbon Booth at east edge of central plaza
	var booth := GiftBoothInteractable.new()
	booth.name = "GiftWrappingBooth"
	booth.position = GIFT_BOOTH_POS
	booth.owner_village = self
	_ysort.add_child(booth)
	_gift_booth_node = booth
	_add_static_light(GIFT_BOOTH_POS + Vector2(0.0, -24.0), 46.0, 0.68, Vector4(1.0, 0.80, 0.46, 1.0), true)


func _spawn_nature_props(map_data: Dictionary) -> void:
	var boulder_tex := load(TEX_BOULDER)
	var small_rock_tex := load(TEX_SMALL_ROCK)
	var fern_tex := load(TEX_FERN)
	var flower_tex := load(TEX_WILDFLOWERS)
	var shrub_tex := load(TEX_SHRUB)

	for b in map_data.get("boulders", []):
		var bpos := Vector2(float(b["x"]), float(b["y"]))
		var rock := StaticBody2D.new()
		rock.position = bpos
		rock.collision_layer = 1
		rock.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(24, 10)
		col.shape = shape
		col.position = Vector2(0, -5)
		rock.add_child(col)
		var spr := Sprite2D.new()
		spr.texture = boulder_tex
		spr.flip_h = bool(b.get("flip_h", false))
		spr.position = Vector2(0, -10)
		rock.add_child(spr)
		_ysort.add_child(rock)

	for sr in map_data.get("small_rocks", []):
		var spos := Vector2(float(sr["x"]), float(sr["y"]))
		var srock := StaticBody2D.new()
		srock.position = spos
		srock.collision_layer = 1
		srock.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 6)
		col.shape = shape
		col.position = Vector2(0, -3)
		srock.add_child(col)
		var spr := Sprite2D.new()
		spr.texture = small_rock_tex
		spr.flip_h = bool(sr.get("flip_h", false))
		spr.position = Vector2(0, -7)
		srock.add_child(spr)
		_ysort.add_child(srock)

	for f in map_data.get("ferns", []):
		var fpos := Vector2(float(f["x"]), float(f["y"]))
		var fern := Sprite2D.new()
		fern.texture = fern_tex
		fern.flip_h = bool(f.get("flip_h", false))
		fern.position = fpos + Vector2(0, -9)
		_ysort.add_child(fern)

	for w in map_data.get("wildflowers", []):
		var wpos := Vector2(float(w["x"]), float(w["y"]))
		var wf := Sprite2D.new()
		wf.texture = flower_tex
		wf.flip_h = bool(w.get("flip_h", false))
		wf.position = wpos + Vector2(0, -6)
		_ysort.add_child(wf)

	for sh in map_data.get("shrubs", []):
		var shpos := Vector2(float(sh["x"]), float(sh["y"]))
		var shrub := StaticBody2D.new()
		shrub.position = shpos
		shrub.collision_layer = 1
		shrub.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28, 12)
		col.shape = shape
		col.position = Vector2(0, -6)
		shrub.add_child(col)
		var spr := Sprite2D.new()
		spr.texture = shrub_tex
		spr.flip_h = bool(sh.get("flip_h", false))
		spr.position = Vector2(0, -14)
		shrub.add_child(spr)
		_ysort.add_child(shrub)


func _spawn_bushes(map_data: Dictionary) -> void:
	for b in map_data.get("bushes", []):
		var bush := BerryBush.new()
		bush.item_id = str(b.get("item_id", "cloudberry"))
		bush.position = Vector2(float(b["x"]), float(b["y"]))
		_ysort.add_child(bush)

	var forage_map := {
		"herbs_mint": "mint",
		"clover_bluebells": "clover",
		"hazelnut": "hazelnut",
		"rosehip": "rosehip",
		"bog_cotton_reeds": "bog_cotton",
		"bog_mushrooms": "bog_mushroom",
	}
	for db in map_data.get("deco_bushes", []):
		var species := str(db.get("type", "lilac"))
		if forage_map.has(species):
			var fn := ForageNode.new()
			fn.item_id = forage_map[species]
			fn.flip_h = bool(db.get("flip_h", false))
			fn.position = Vector2(float(db["x"]), float(db["y"]))
			_ysort.add_child(fn)
			continue
		if not DECO_BUSH_TYPES.has(species):
			continue
		var tex: Texture2D = load("%sbush_%s.png" % [DECO_BUSH_DIR, species])
		if tex == null:
			continue
		var dpos := Vector2(float(db["x"]), float(db["y"]))
		var body := StaticBody2D.new()
		body.position = dpos
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 7) if species == "clover_bluebells" else Vector2(22, 10)
		col.shape = shape
		col.position = Vector2(0, -4)
		body.add_child(col)
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.flip_h = bool(db.get("flip_h", false))
		spr.position = Vector2(0.0, -float(tex.get_height()) * 0.44)
		body.add_child(spr)
		_ysort.add_child(body)


func _spawn_npcs(map_data: Dictionary) -> void:
	for n in map_data.get("npcs", []):
		var npc := NpcPopushok.new()
		var npc_id := str(n["id"])
		npc.name = "Npc_%s" % npc_id
		npc.species_id = npc_id
		npc.dialogue_id = str(n.get("dialogue", "gnezdyuh_sandbox_greet"))
		npc.enable_schedule = (npc_id != "wild_trepuh")
		npc.position = Vector2(float(n["x"]), float(n["y"]))
		_ysort.add_child(npc)
		_npc_nodes.append(npc)
		if npc_id == "wild_trepuh":
			_snezhinka_npc = npc
		elif npc_id == "strawberry_popuh":
			var sb := QuestBeacon.new()
			sb.label_text = "Клубничная [E]"
			sb.base_y = -40.0
			sb.only_when_arc = 2
			sb.require_flag = "arc2_swamp_talked"
			sb.hide_when_met = "strawberry_popuh"
			sb.fill_color = Color(1.0, 0.72, 0.84, 0.96)
			sb.glow_color = Color(1.0, 0.86, 0.44, 0.48)
			npc.add_child(sb)
		elif npc_id == "blueberry_popuh":
			var bb := QuestBeacon.new()
			bb.label_text = "Черничный [E]"
			bb.base_y = -40.0
			bb.only_when_arc = 2
			bb.require_flag = "arc2_swamp_talked"
			bb.hide_when_met = "blueberry_popuh"
			bb.fill_color = Color(0.74, 0.82, 1.0, 0.96)
			bb.glow_color = Color(1.0, 0.86, 0.44, 0.48)
			npc.add_child(bb)
		elif npc_id == "healer_trepuh" or npc_id == "healer_popuh":
			var hb := QuestBeacon.new()
			hb.label_text = "Семя Хмари [E]"
			hb.base_y = -40.0
			hb.require_flag = "witness_bramble_done"
			hb.hide_when_flag = "healer_seed_checked"
			hb.fill_color = Color(0.68, 1.0, 0.78, 0.96)
			hb.glow_color = Color(1.0, 0.86, 0.44, 0.48)
			hb.label_color = Color(0.88, 1.0, 0.90)
			npc.add_child(hb)
	var swamp_master := SwampMasterNpc.new()
	swamp_master.name = "Npc_swamp_master_barrier"
	swamp_master.position = Vector2(172.0, 440.0)
	_ysort.add_child(swamp_master)
	_swamp_master_npc = swamp_master

	var cornelius := CorneliusFinaleActor.new()
	cornelius.name = "CorneliusFinaleActor"
	cornelius.position = Vector2(142.0, 502.0)
	_ysort.add_child(cornelius)
	_cornelius_finale_actor = cornelius
	if FluffSystem.castle_pie_trial_done:
		var larn_vis := LarnNpc.new()
		larn_vis.name = "Npc_larn_visitor"
		larn_vis.position = Vector2(248.0, 392.0)
		_ysort.add_child(larn_vis)
		var otsi_vis := OtsiNpc.new()
		otsi_vis.name = "Npc_otsi_visitor"
		otsi_vis.position = Vector2(288.0, 392.0)
		_ysort.add_child(otsi_vis)
	_sync_snezhinka_from_save()


func _spawn_canon_lore_npcs() -> void:
	if _ysort == null:
		return
	var canon_specs: Array[Dictionary] = [
		{"id": "suetun", "dialogue": "suetun_greet", "pos": Vector2(674.0, 616.0)},
		{"id": "vnimun", "dialogue": "vnimun_greet", "pos": Vector2(794.0, 594.0)},
		{"id": "veseluh", "dialogue": "veseluh_greet", "pos": Vector2(248.0, 650.0)},
		{"id": "agent_puhpuher", "dialogue": "agent_puhpuher_greet", "pos": Vector2(644.0, 636.0)},
		{"id": "star_snezhik", "dialogue": "star_snezhik_greet", "pos": Vector2(746.0, 226.0)},
		{"id": "super_snezh", "dialogue": "super_snezh_greet", "pos": Vector2(872.0, 558.0)},
		{"id": "honey_popuh", "dialogue": "honey_popuh_greet", "pos": Vector2(822.0, 916.0)},
	]
	for spec: Dictionary in canon_specs:
		var sp_id: String = str(spec["id"])
		var npc := NpcPopushok.new()
		npc.name = "Npc_%s" % sp_id
		npc.species_id = sp_id
		npc.dialogue_id = str(spec["dialogue"])
		npc.is_washed = true
		npc.enable_schedule = true
		npc.position = spec["pos"] as Vector2
		_ysort.add_child(npc)
		_npc_nodes.append(npc)
		if sp_id == "suetun":
			var suetun_beacon := SuetunWitnessBeacon.new()
			suetun_beacon.label_text = "Свидетель [E]"
			suetun_beacon.base_y = -40.0
			suetun_beacon.hide_when_flag = "witness_suetun_done"
			suetun_beacon.fill_color = Color(1.0, 0.88, 0.44, 0.96)
			suetun_beacon.glow_color = Color(1.0, 0.72, 0.34, 0.48)
			suetun_beacon.label_color = Color(1.0, 0.95, 0.76)
			npc.add_child(suetun_beacon)


func _spawn_canon_lore_world_spots() -> void:
	if _ysort == null:
		return
	# 1. Four interactive Puh-Pix detective clue spots across Popuhovo
	var clue_specs: Array[Dictionary] = [
		{"id": "clue_footprints", "title": "Черничные следы у ручья", "pos": Vector2(1276.0, 616.0)},
		{"id": "clue_berry_basket", "title": "Забытая ягодная корзинка у Оранжереи", "pos": Vector2(652.0, 902.0)},
		{"id": "clue_bush_fluff", "title": "Клочок пуха у Терновника", "pos": Vector2(1396.0, 940.0)},
		{"id": "clue_wigwam_note", "title": "Записка у Вигвама духов", "pos": Vector2(1050.0, 294.0)},
	]
	for cspec: Dictionary in clue_specs:
		var clue := PuhPixClueInteractable.new()
		clue.name = "PuhPixClue_%s" % str(cspec["id"])
		clue.clue_id = str(cspec["id"])
		clue.clue_title = str(cspec["title"])
		clue.owner_village = self
		clue.position = cspec["pos"] as Vector2
		_ysort.add_child(clue)
		_puhpix_clue_nodes.append(clue)

	# 2. Human Village Gift Bell resting on tiny woven cloth beside Puhaltar
	var human_gift := HumanAltarGiftInteractable.new()
	human_gift.name = "HumanAltarGift"
	human_gift.owner_village = self
	human_gift.position = HUMAN_ALTAR_GIFT_POS
	_ysort.add_child(human_gift)
	_human_altar_gift_node = human_gift

	# 3. Interactive 16-bit Winter Frozen Pond Ice-Skating Rink, Skating Villagers & Star-Ring Challenge
	var rink_script: GDScript = load("res://src/world/WinterPondRinkController.gd") as GDScript
	if rink_script != null:
		var rink_ctrl: Node2D = rink_script.new() as Node2D
		if rink_ctrl != null:
			rink_ctrl.name = "WinterPondRinkController"
			add_child(rink_ctrl)
			rink_ctrl.call("setup", self, _ysort, _pond_bodies, ICE_RINK_INTERACT_POS, Vector2(1436.0, 558.0))
			_winter_pond_rink = rink_ctrl


func _spawn_player(map_data: Dictionary) -> void:
	var sp: Dictionary = map_data.get("player_spawn", {"x": 582, "y": 506})
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.position = Vector2(float(sp["x"]), float(sp["y"]))
	_ysort.add_child(player)

	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = _map_w * 16
	cam.limit_bottom = _map_h * 16
	cam.position_smoothing_enabled = false
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	player.add_child(cam)
	_cam = cam
	_apply_zoom(_zoom_level)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size := get_viewport_rect().size
	var min_z := 1.25
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = maxf(1.25, maxf(vp_size.x / float(_map_w * 16), vp_size.y / float(_map_h * 16)))
	var max_z: float = maxf(4.5, min_z)
	_zoom_level = clampf(target_zoom, min_z, max_z)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_cam_pan_offset = _clamp_cam_pan(_cam_pan_offset)
	_cam.position = _cam_pan_offset


func _clamp_cam_pan(pan: Vector2) -> Vector2:
	if player == null:
		return Vector2.ZERO
	var map_px := Vector2(float(_map_w * 16), float(_map_h * 16))
	var half_view := (get_viewport_rect().size / maxf(0.5, _zoom_level)) * 0.5
	var min_cx := minf(map_px.x * 0.5, half_view.x)
	var max_cx := maxf(map_px.x * 0.5, map_px.x - half_view.x)
	var min_cy := minf(map_px.y * 0.5, half_view.y)
	var max_cy := maxf(map_px.y * 0.5, map_px.y - half_view.y)
	var target := player.position + pan
	target.x = clampf(target.x, min_cx, max_cx)
	target.y = clampf(target.y, min_cy, max_cy)
	return target - player.position


class MuseumPortalInteractable extends Node2D:
	var owner_village: PopuhovoVillageScene
	var _t: float = 0.0
	var _tex: Texture2D
	var _top_spr: Sprite2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_museum_arch.png")

		# Crisp left/right stone pillar colliders leaving the central doorway open
		var pillar_body := StaticBody2D.new()
		pillar_body.name = "MuseumArchPillars"
		pillar_body.collision_layer = 1
		pillar_body.collision_mask = 0
		for px_off: float in [-21.0, 21.0]:
			var pcol := CollisionShape2D.new()
			var pshape := RectangleShape2D.new()
			pshape.size = Vector2(12.0, 10.0)
			pcol.shape = pshape
			pcol.position = Vector2(px_off, -5.0)
			pillar_body.add_child(pcol)
		add_child(pillar_body)

		# Walk-under upper arch header slice at z_index = 8
		if _tex != null:
			var tw: float = maxf(1.0, float(_tex.get_width()))
			var th: float = maxf(1.0, float(_tex.get_height()))
			_top_spr = Sprite2D.new()
			_top_spr.name = "MuseumArchUpperOverlay"
			_top_spr.texture = _tex
			_top_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_top_spr.centered = false
			_top_spr.region_enabled = true
			_top_spr.region_rect = Rect2(0.0, 0.0, tw, roundf(th * 0.42))
			_top_spr.position = Vector2(-28.0, -58.0)
			_top_spr.scale = Vector2(56.0 / tw, 60.0 / th)
			_top_spr.z_index = 8
			add_child(_top_spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var shape := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 28.0
		shape.shape = circ
		area.add_child(shape)
		add_child(area)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func get_prompt() -> String:
		var don_cnt: int = FluffSystem.get_museum_donatable_entries().size()
		if don_cnt > 0:
			return "[E] Войти в Зал Чудес Попухово (есть +%d новых экспонатов!)" % don_cnt
		return "[E] Войти в Зал Чудес Попухово (музей)"

	func interact(player_node: Node) -> void:
		if not FluffSystem.is_feature_unlocked("museum"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("museum"))
			return
		var ret_p := Vector2(706.0, 458.0)
		if player_node is Node2D:
			ret_p = (player_node as Node2D).global_position
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -24.0), Color(1.0, 0.88, 0.42, 0.98))
		EventBus.museum_enter_requested.emit(ret_p)

	func _draw() -> void:
		draw_circle(Vector2(0.0, 2.0), 22.0, Color(0.08, 0.05, 0.03, 0.25))
		var glow_p: float = 0.78 + 0.22 * sin(_t * 2.6)
		draw_circle(Vector2(0.0, -34.0), 16.0, Color(1.0, 0.86, 0.42, 0.16 * glow_p))
		if _tex != null:
			draw_texture_rect(_tex, Rect2(-28.0, -58.0, 56.0, 60.0), false)
		if FluffSystem.get_museum_donatable_entries().size() > 0:
			var by := -64.0 + sin(_t * 4.2) * 2.2
			draw_circle(Vector2(0.0, by), 5.0, Color(1.0, 0.86, 0.28, 0.90))
			draw_circle(Vector2(0.0, by), 2.4, Color(1.0, 0.98, 0.84, 1.0))


class FlockBellInteractable extends Node2D:
	var owner_village: PopuhovoVillageScene
	var _t: float = 0.0
	var _tex: Texture2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_flock_bell_post.png")
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var shape := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 24.0
		shape.shape = circ
		area.add_child(shape)
		add_child(area)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func get_prompt() -> String:
		return "[E] Колокольчик Пушистой стайки (%d/%d друзей)" % [FluffSystem.companion_flock.size(), FluffSystem.get_companion_flock_max_size()]

	func interact(_player_node: Node) -> void:
		if not FluffSystem.is_feature_unlocked("flock"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("flock"))
			return
		AudioSystem.play_ui_click()
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -18.0), Color(0.96, 0.84, 0.44, 0.96))
		EventBus.companion_flock_requested.emit()

	func _draw() -> void:
		if _tex != null:
			draw_texture_rect(_tex, Rect2(-18.0, -44.0, 36.0, 46.0), false)
		var gp: float = 0.5 + 0.5 * sin(_t * 3.2)
		draw_circle(Vector2(0.0, -28.0), 8.0, Color(1.0, 0.90, 0.48, 0.12 * gp))


func _setup_mega_wave_7_directors() -> void:
	var juice_script: Script = load("res://src/world/WorldJuiceDirector.gd") as Script
	if juice_script != null:
		var jnode: Node2D = juice_script.new() as Node2D
		if jnode != null:
			jnode.name = "WorldJuiceDirector"
			add_child(jnode)
			_world_juice = jnode

	var up_script: Script = load("res://src/world/VillageUpgradesLayer.gd") as Script
	if up_script != null:
		var unode: Node2D = up_script.new() as Node2D
		if unode != null:
			unode.name = "VillageUpgradesLayer"
			unode.y_sort_enabled = true
			unode.z_index = 0
			if _ysort != null:
				_ysort.add_child(unode)
			else:
				add_child(unode)
			_village_upgrades = unode

	var adv_script: Script = load("res://src/world/WorldAdventuresDirector.gd") as Script
	if adv_script != null:
		var anode: Node2D = adv_script.new() as Node2D
		if anode != null:
			anode.name = "WorldAdventuresDirector"
			add_child(anode)
			if anode.has_method("setup"):
				anode.call("setup", player)
			_world_adventures = anode

	var flock_script: Script = load("res://src/world/CompanionFlockDirector.gd") as Script
	if flock_script != null:
		var fnode: Node2D = flock_script.new() as Node2D
		if fnode != null:
			fnode.name = "CompanionFlockDirector"
			add_child(fnode)
			if fnode.has_method("setup"):
				fnode.call("setup", player)
			_companion_flock = fnode

	if _ysort != null:
		var mus_portal := MuseumPortalInteractable.new()
		mus_portal.name = "MuseumPortalArch"
		mus_portal.owner_village = self
		mus_portal.position = Vector2(706.0, 440.0)
		_ysort.add_child(mus_portal)

		var flock_bell := FlockBellInteractable.new()
		flock_bell.name = "FlockBellPost"
		flock_bell.owner_village = self
		flock_bell.position = Vector2(674.0, 524.0)
		_ysort.add_child(flock_bell)

	_setup_mega_wave_8_world()


class SimpleWorldPortalInteractable extends Node2D:
	var owner_village: PopuhovoVillageScene
	var prompt_label: String = ""
	var tex_path: String = ""
	var draw_rect_local: Rect2 = Rect2(-32.0, -64.0, 64.0, 66.0)
	var glow_color: Color = Color(1.0, 0.86, 0.56, 0.22)
	var interact_radius: float = 32.0
	var required_feature: String = ""
	var enable_walk_under_arch: bool = false
	var arch_top_ratio: float = 0.42
	var pillar_offset_x: float = 0.0
	var pillar_size: Vector2 = Vector2.ZERO
	var on_interact: Callable = Callable()
	var _tex: Texture2D
	var _top_spr: Sprite2D
	var _t: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if not tex_path.is_empty():
			if ResourceLoader.exists(tex_path):
				_tex = load(tex_path) as Texture2D
			if _tex == null:
				var abs_p: String = ProjectSettings.globalize_path(tex_path)
				if FileAccess.file_exists(abs_p):
					var img := Image.new()
					if img.load(abs_p) == OK:
						_tex = ImageTexture.create_from_image(img)
		if enable_walk_under_arch:
			if pillar_offset_x > 0.0 and pillar_size != Vector2.ZERO:
				var pillar_body := StaticBody2D.new()
				pillar_body.name = "ArchPillarColliders"
				pillar_body.collision_layer = 1
				pillar_body.collision_mask = 0
				for sgn: float in [-1.0, 1.0]:
					var pcol := CollisionShape2D.new()
					var pshape := RectangleShape2D.new()
					pshape.size = pillar_size
					pcol.shape = pshape
					pcol.position = Vector2(sgn * pillar_offset_x, -pillar_size.y * 0.5)
					pillar_body.add_child(pcol)
				add_child(pillar_body)
			if _tex != null:
				var tw: float = maxf(1.0, float(_tex.get_width()))
				var th: float = maxf(1.0, float(_tex.get_height()))
				_top_spr = Sprite2D.new()
				_top_spr.name = "ArchUpperOverlay"
				_top_spr.texture = _tex
				_top_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				_top_spr.centered = false
				_top_spr.region_enabled = true
				_top_spr.region_rect = Rect2(0.0, 0.0, tw, roundf(th * arch_top_ratio))
				_top_spr.position = draw_rect_local.position
				_top_spr.scale = Vector2(draw_rect_local.size.x / tw, draw_rect_local.size.y / th)
				_top_spr.z_index = 8
				add_child(_top_spr)
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var shape := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = interact_radius
		shape.shape = circ
		area.add_child(shape)
		add_child(area)

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func get_prompt() -> String:
		if not required_feature.is_empty() and not FluffSystem.is_feature_unlocked(required_feature):
			return "%s (ещё не время)" % prompt_label
		return prompt_label

	func interact(player_node: Node) -> void:
		if not required_feature.is_empty() and not FluffSystem.is_feature_unlocked(required_feature):
			if player_node != null and player_node.has_method("play_interaction_emote"):
				player_node.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint(required_feature))
			return
		AudioSystem.play_ui_click()
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -22.0), Color(glow_color.r, glow_color.g, glow_color.b, 0.96))
		if on_interact.is_valid():
			on_interact.call(player_node)

	func _draw() -> void:
		draw_circle(Vector2(0.0, 2.0), 22.0, Color(0.08, 0.05, 0.04, 0.22))
		var pulse: float = 0.72 + 0.28 * sin(_t * 2.4)
		draw_circle(Vector2(0.0, -28.0), 18.0, Color(glow_color.r, glow_color.g, glow_color.b, glow_color.a * pulse))
		if _tex != null:
			draw_texture_rect(_tex, draw_rect_local, false)


class WinterRootCellarInteractable extends StaticBody2D:
	## Cozy hobbit-style woodland root cellar ("Зимняя кладовая · Улица Кладовая")
	## that fills dynamically with winter preserves as village readiness rises.
	var owner_village: PopuhovoVillageScene
	var _clock: float = 0.0
	var _readiness_pct: int = 0
	var _cellar_sprite: Sprite2D

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(54.0, 20.0)
		col.shape = body_shape
		col.position = Vector2(0.0, -10.0)
		add_child(col)

		var shadow := GroundShadowOval.new()
		shadow.position = Vector2(0.0, -2.0)
		shadow.rx = 36.0
		shadow.ry = 11.0
		shadow.alpha = 0.26
		shadow.z_index = -1
		shadow.show_behind_parent = true
		add_child(shadow)

		_cellar_sprite = Sprite2D.new()
		_cellar_sprite.texture = TEX_WINTER_ROOT_CELLAR
		_cellar_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_cellar_sprite.scale = Vector2(0.56, 0.56)
		_cellar_sprite.position = Vector2(0.0, -32.0)
		_cellar_sprite.show_behind_parent = true
		add_child(_cellar_sprite)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 38.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

		refresh_pantry_visual()
		if not EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
			EventBus.winter_pantry_updated.connect(_on_winter_pantry_updated)

	func _exit_tree() -> void:
		if EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
			EventBus.winter_pantry_updated.disconnect(_on_winter_pantry_updated)

	func _on_winter_pantry_updated() -> void:
		refresh_pantry_visual()

	func refresh_pantry_visual() -> void:
		var summary: Dictionary = FluffSystem.get_winter_pantry_summary()
		_readiness_pct = int(summary.get("readiness_pct", 0))
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func get_prompt_text() -> String:
		if not FluffSystem.is_feature_unlocked("cellar"):
			return "[E] Зимняя кладовая (ещё не время — откроется со временем)"
		var summary: Dictionary = FluffSystem.get_winter_pantry_summary()
		var pct: int = int(summary.get("readiness_pct", 0))
		return "[E] Зимняя кладовая Попухово (%d%%)" % pct

	func get_prompt() -> String:
		return get_prompt_text()

	func interact(player_node: Node) -> void:
		if not FluffSystem.is_feature_unlocked("cellar"):
			if player_node != null and player_node.has_method("play_interaction_emote"):
				player_node.play_interaction_emote("peek", 0.55, global_position)
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("cellar"))
			return
		if player_node != null and player_node.has_method("play_interaction_emote"):
			player_node.play_interaction_emote("greet", 0.75, global_position)
		AudioSystem.play_ui_click()
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -26.0), Color(1.0, 0.86, 0.44, 0.96))
		EventBus.culinary_kitchen_requested.emit(3)

	func get_dynamic_light() -> Dictionary:
		var flk: float = 0.90 + 0.10 * sin(_clock * 4.2)
		var is_festive: bool = _readiness_pct >= 100
		return {
			"world": global_position + Vector2(16.0, -25.0),
			"rad": 68.0 if is_festive else 56.0,
			"inten": (0.96 if is_festive else 0.84) * flk,
			"col": Vector4(1.0, 0.80, 0.36, 1.0),
		}

	func _draw_prop_shadow(center: Vector2, rx: float, ry: float) -> void:
		var pts := PackedVector2Array()
		for i in range(12):
			var ang: float = TAU * float(i) / 12.0
			pts.append(Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry))
		draw_colored_polygon(pts, Color(0.08, 0.05, 0.03, 0.26))

	func _draw_star4(center: Vector2, rad: float, star_col: Color) -> void:
		SparkleFx.draw_star_glint(self, center, maxf(5.5, rad * 2.8), star_col, rad >= 2.8)

	func _draw() -> void:
		# Subtle pulsing warm amber halo at the hanging lantern (16, -25) & round jam window (-1, -29)
		var lantern_pulse: float = 0.78 + 0.22 * sin(_clock * 3.6)
		var lantern_pos := Vector2(16.0, -25.0)
		draw_circle(lantern_pos, 15.0 + 1.4 * sin(_clock * 2.4), Color(1.0, 0.72, 0.24, 0.13 * lantern_pulse))
		draw_circle(lantern_pos, 8.0, Color(1.0, 0.84, 0.42, 0.22 * lantern_pulse))
		draw_circle(lantern_pos, 3.2, Color(1.0, 0.96, 0.76, 0.34 * lantern_pulse))
		draw_circle(Vector2(-1.0, -28.8), 7.5, Color(1.0, 0.78, 0.34, 0.10 * lantern_pulse))

		# Dynamic stocked winter-preserve props beside the cellar arch as readiness climbs
		if _readiness_pct >= 25:
			_draw_prop_shadow(Vector2(-34.0, -1.0), 10.5, 3.4)
			draw_texture_rect(TEX_PANTRY_JAM_JARS, Rect2(-44.0, -18.0, 20.0, 18.0), false)

		if _readiness_pct >= 50:
			_draw_prop_shadow(Vector2(35.0, -1.0), 11.5, 3.6)
			draw_texture_rect(TEX_PANTRY_POTATOES_SHROOMS, Rect2(24.0, -19.0, 22.0, 19.0), false)

		if _readiness_pct >= 75:
			_draw_prop_shadow(Vector2(-24.0, 8.0), 10.5, 3.4)
			draw_texture_rect(TEX_PANTRY_FROST_BERRIES, Rect2(-34.0, -8.0, 20.0, 17.0), false)

		if _readiness_pct >= 100:
			# Golden festive garland draped across the stone arch with warm twinkling shimmer
			var garland_pts := PackedVector2Array([
				Vector2(-18.0, -34.0),
				Vector2(-11.0, -44.0),
				Vector2(-2.0, -48.0),
				Vector2(7.0, -44.0),
				Vector2(13.0, -34.0),
			])
			draw_polyline(garland_pts, Color(0.96, 0.78, 0.28, 0.92), 1.4, false)
			var bead_cols: Array[Color] = [
				Color(1.0, 0.88, 0.34, 1.0),
				Color(0.98, 0.44, 0.46, 1.0),
				Color(1.0, 0.94, 0.56, 1.0),
				Color(0.56, 0.94, 0.78, 1.0),
				Color(1.0, 0.86, 0.34, 1.0),
			]
			for i in range(garland_pts.size()):
				var gp: Vector2 = garland_pts[i]
				var tw: float = 0.60 + 0.40 * sin(_clock * 4.4 + float(i) * 1.25)
				var bc: Color = bead_cols[i]
				draw_circle(gp, 3.6, Color(bc.r, bc.g, bc.b, 0.22 * tw))
				draw_circle(gp, 1.6, Color(bc.r, bc.g, bc.b, 0.95))
			# Gentle drifting golden festive star glints
			for s_i in range(4):
				var phase: float = fmod(_clock * 0.65 + float(s_i) * 0.25, 1.0)
				var sx: float = -22.0 + float(s_i) * 15.0 + sin(_clock * 2.2 + float(s_i) * 1.7) * 3.0
				var sy: float = -44.0 - phase * 18.0
				var sa: float = sin(phase * PI) * 0.92
				_draw_star4(Vector2(sx, sy), 2.2 if (s_i % 2 == 0) else 1.6, Color(1.0, 0.92, 0.48, sa))


func _setup_mega_wave_8_world() -> void:
	# 1. Don's Railway, Pumpkin Steam Train, Watermill & Soap Trap in open east-south meadow
	var don_script: Script = load("res://src/world/DonRailwayLayer.gd") as Script
	if don_script != null:
		var don_node: Node2D = don_script.new() as Node2D
		if don_node != null:
			don_node.name = "DonRailwayLayer"
			don_node.set("hub_origin", Vector2(1265.0, 818.0))
			add_child(don_node)
			if _ysort != null:
				var don_inter := SimpleWorldPortalInteractable.new()
				don_inter.name = "DonWorkshopInteractable"
				don_inter.owner_village = self
				don_inter.position = Vector2(1265.0, 750.0)
				don_inter.interact_radius = 64.0
				don_inter.prompt_label = "[E] Мастерская Дона (Паровозик, Мельница и Шкатулка)"
				don_inter.required_feature = "don"
				don_inter.glow_color = Color(1.0, 0.82, 0.42, 0.14)
				don_inter.on_interact = func(_p: Node) -> void:
					EventBus.don_workshop_requested.emit()
				_ysort.add_child(don_inter)

	# 2. Missing Iconic Canon Villagers: Krasotun, Mnemopuh & Mole Villager
	var canon_script: Script = load("res://src/world/CanonVillagersExpansion.gd") as Script
	if canon_script != null:
		var canon_node: Node2D = canon_script.new() as Node2D
		if canon_node != null:
			canon_node.name = "CanonVillagersExpansion"
			if _ysort != null:
				_ysort.add_child(canon_node)
			else:
				add_child(canon_node)
			if canon_node.has_method("set_resident_positions"):
				canon_node.call("set_resident_positions", {
					"krasotun": Vector2(436.0, 774.0),
					"mnemopuh": Vector2(222.0, 470.0),
					"mole": Vector2(522.0, 336.0),
				})

	# 3. Walkable Portals & Lore Trigger Spots
	if _ysort != null:
		var rose_gate := SimpleWorldPortalInteractable.new()
		rose_gate.name = "RoseKingdomGate"
		rose_gate.owner_village = self
		rose_gate.position = Vector2(660.0, 174.0)
		rose_gate.tex_path = "res://assets/original/props/mw8_rose_gate.png"
		rose_gate.draw_rect_local = Rect2(-40.0, -74.0, 80.0, 76.0)
		rose_gate.glow_color = Color(0.96, 0.66, 0.86, 0.24)
		rose_gate.interact_radius = 36.0
		rose_gate.enable_walk_under_arch = true
		rose_gate.arch_top_ratio = 0.42
		rose_gate.pillar_offset_x = 29.0
		rose_gate.pillar_size = Vector2(16.0, 12.0)
		rose_gate.prompt_label = "[E] Замок Розового Камня (Принц Альтаир)"
		rose_gate.required_feature = "rose_kingdom"
		rose_gate.on_interact = func(_p: Node) -> void:
			EventBus.rose_kingdom_travel_requested.emit()
		_ysort.add_child(rose_gate)

		var bath_pavilion := SimpleWorldPortalInteractable.new()
		bath_pavilion.name = "HotSpringsPavilion"
		bath_pavilion.owner_village = self
		bath_pavilion.position = Vector2(1308.0, 248.0)
		bath_pavilion.tex_path = "res://assets/original/props/mw8_bathhouse_arch.png"
		bath_pavilion.draw_rect_local = Rect2(-44.0, -78.0, 88.0, 80.0)
		bath_pavilion.glow_color = Color(0.56, 0.94, 0.92, 0.24)
		bath_pavilion.interact_radius = 36.0
		bath_pavilion.enable_walk_under_arch = true
		bath_pavilion.arch_top_ratio = 0.42
		bath_pavilion.pillar_offset_x = 32.0
		bath_pavilion.pillar_size = Vector2(18.0, 12.0)
		bath_pavilion.prompt_label = "[E] Войти в Горячие источники и Пушистую сушилку"
		bath_pavilion.required_feature = "hot_springs"
		bath_pavilion.on_interact = func(p: Node) -> void:
			var ret_p: Vector2 = (p as Node2D).global_position if p is Node2D else Vector2(1296.0, 282.0)
			EventBus.hot_springs_enter_requested.emit(ret_p)
		_ysort.add_child(bath_pavilion)

		var lilac_bench := SimpleWorldPortalInteractable.new()
		lilac_bench.name = "LilacDateArbor"
		lilac_bench.owner_village = self
		lilac_bench.position = Vector2(782.0, 626.0)
		lilac_bench.tex_path = "res://assets/original/props/prop_lilac_bush_spring.png"
		lilac_bench.draw_rect_local = Rect2(-26.0, -44.0, 52.0, 48.0)
		lilac_bench.glow_color = Color(0.86, 0.64, 1.0, 0.26)
		lilac_bench.interact_radius = 34.0
		lilac_bench.prompt_label = "[E] Сиреневая беседка · Свидания для пар ♥"
		lilac_bench.required_feature = "lilac"
		lilac_bench.on_interact = func(_p: Node) -> void:
			EventBus.lilac_date_requested.emit("")
		_ysort.add_child(lilac_bench)

		var mischief_spot := SimpleWorldPortalInteractable.new()
		mischief_spot.name = "MischiefNoticePost"
		mischief_spot.owner_village = self
		mischief_spot.position = Vector2(1004.0, 488.0)
		mischief_spot.tex_path = "res://assets/original/icons/dish_berry_jam.png"
		mischief_spot.draw_rect_local = Rect2(-14.0, -28.0, 28.0, 28.0)
		mischief_spot.glow_color = Color(1.0, 0.56, 0.66, 0.24)
		mischief_spot.interact_radius = 30.0
		mischief_spot.prompt_label = "[E] Озорные шалости: Варенье и Кофе на люстре!"
		mischief_spot.required_feature = "mischief"
		mischief_spot.on_interact = func(_p: Node) -> void:
			EventBus.mischief_event_requested.emit("")
		_ysort.add_child(mischief_spot)

		var snow_icecream_stand := SimpleWorldPortalInteractable.new()
		snow_icecream_stand.name = "SnowIceCreamStand"
		snow_icecream_stand.owner_village = self
		snow_icecream_stand.position = Vector2(976.0, 542.0)
		snow_icecream_stand.tex_path = "res://assets/original/props/mw10_icecream_stand.png"
		snow_icecream_stand.draw_rect_local = Rect2(-32.0, -56.0, 64.0, 62.0)
		snow_icecream_stand.glow_color = Color(0.60, 0.92, 1.0, 0.24)
		snow_icecream_stand.interact_radius = 34.0
		snow_icecream_stand.prompt_label = "[E] Снежная лавка мороженого Снежинки"
		snow_icecream_stand.required_feature = "ice_cream"
		snow_icecream_stand.on_interact = func(_p: Node) -> void:
			EventBus.culinary_kitchen_requested.emit(1)
		_ysort.add_child(snow_icecream_stand)

		var root_cellar := WinterRootCellarInteractable.new()
		root_cellar.name = "WinterRootCellar"
		root_cellar.owner_village = self
		root_cellar.position = WINTER_ROOT_CELLAR_POS
		_ysort.add_child(root_cellar)
		_winter_root_cellar_node = root_cellar

		var trepuh_patrol := SimpleWorldPortalInteractable.new()
		trepuh_patrol.name = "TrepuhPatrolPost"
		trepuh_patrol.owner_village = self
		trepuh_patrol.position = Vector2(1504.0, 892.0)
		trepuh_patrol.tex_path = "res://assets/original/props/mw11_pantry_dried_basket.png"
		trepuh_patrol.draw_rect_local = Rect2(-22.0, -38.0, 44.0, 42.0)
		trepuh_patrol.glow_color = Color(1.0, 0.80, 0.36, 0.24)
		trepuh_patrol.interact_radius = 34.0
		trepuh_patrol.prompt_label = "[E] Пост трепухоловов · Поймай трепуха!"
		trepuh_patrol.on_interact = func(_p: Node) -> void:
			EventBus.catch_trepuh_requested.emit(2 if TimeSystem.is_night() else 0)
		_ysort.add_child(trepuh_patrol)


func _unhandled_input(event: InputEvent) -> void:
	var root := get_tree().root
	if root != null:
		var build_ov := root.get_node_or_null("Main/UILayer/BuildModeOverlay")
		if build_ov != null and build_ov.has_method("is_build_active") and bool(build_ov.call("is_build_active")):
			_is_dragging_map = false
			return
	if _ui_locked:
		_is_dragging_map = false
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)
			elif mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
				_is_dragging_map = true
				if mb.double_click and _cam_pan_offset != Vector2.ZERO:
					_cam_pan_offset = Vector2.ZERO
					EventBus.toast_message.emit(DataRegistry.loc("TOAST_CAM_CENTERED"))
		else:
			if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
				_is_dragging_map = false
	elif event is InputEventMouseMotion:
		if _is_dragging_map and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or (_is_dragging_map and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE))):
			var mm := event as InputEventMouseMotion
			_cam_pan_offset = _clamp_cam_pan(_cam_pan_offset - mm.relative / maxf(0.5, _zoom_level))
		elif _is_dragging_map:
			_is_dragging_map = false
	elif event is InputEventMagnifyGesture:
		var mg := event as InputEventMagnifyGesture
		_apply_zoom(_zoom_level * mg.factor)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.25)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.25)
			elif ke.keycode == KEY_T:
				_canopy_xray_all = not _canopy_xray_all
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_CANOPY_FADE_ON" if _canopy_xray_all else "TOAST_CANOPY_FADE_OFF"))
			elif ke.keycode == KEY_C:
				_cam_pan_offset = Vector2.ZERO
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_CAM_CENTERED"))


func _setup_ambiance(map_data: Dictionary) -> void:
	var w := float(_map_w * 16)
	var h := float(_map_h * 16)

	var clouds := CloudShadowLayer.new()
	clouds.z_index = 8
	clouds.map_w = w
	add_child(clouds)
	_cloud_layer = clouds

	_wildlife = AmbientWildlife.new()
	_wildlife.name = "AmbientWildlife"
	add_child(_wildlife)
	_wildlife.setup(map_data, player, Vector2(w, h))
	_wildlife.set_night(TimeSystem.is_night())

	_falling_leaves = CPUParticles2D.new()
	_falling_leaves.z_index = 12
	_falling_leaves.position = Vector2(w * 0.5, 42.0)
	_falling_leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_falling_leaves.emission_rect_extents = Vector2(w * 0.45, 32.0)
	_falling_leaves.amount = 18
	_falling_leaves.lifetime = 7.5
	_falling_leaves.gravity = Vector2(3.5, 8.0)
	_falling_leaves.initial_velocity_min = 2.0
	_falling_leaves.initial_velocity_max = 5.0
	_falling_leaves.scale_amount_min = 1.4
	_falling_leaves.scale_amount_max = 2.0
	_falling_leaves.color = Color(0.76, 0.88, 0.48, 0.85)
	SparkleFx.style(_falling_leaves, "petal")
	_falling_leaves.emitting = TimeSystem.season_id != "winter"
	add_child(_falling_leaves)

	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(w * 0.5, h * 0.5)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(w * 0.44, h * 0.42)
	_fireflies.amount = 42
	_fireflies.lifetime = 3.4
	_fireflies.gravity = Vector2(0, -2.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 5.0
	_fireflies.spread = 180.0
	_fireflies.scale_amount_min = 1.5
	_fireflies.scale_amount_max = 2.2
	_fireflies.color = Color(1.0, 0.96, 0.62, 0.95)
	SparkleFx.style(_fireflies, "orb")
	_fireflies.emitting = false
	add_child(_fireflies)

	_festival_decor = PuhstevalDecor.new()
	add_child(_festival_decor)

	_weather_overlay = WeatherOverlay.new()
	_weather_overlay.setup(Vector2(w, h))
	add_child(_weather_overlay)


class GrandCanonStandInteractable extends StaticBody2D:
	var owner_village: PopuhovoVillageScene
	var stand_kind: String = "council"
	var prompt_text: String = ""
	var tex_path: String = ""
	var draw_size: Vector2 = Vector2(44.0, 44.0)
	var _tex: Texture2D
	var _pulse: float = 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		collision_layer = 1
		collision_mask = 0
		var body_col := CollisionShape2D.new()
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(maxf(20.0, draw_size.x * 0.58), 10.0)
		body_col.shape = body_shape
		body_col.position = Vector2(0.0, -4.0)
		add_child(body_col)
		if not tex_path.is_empty():
			if ResourceLoader.exists(tex_path):
				_tex = load(tex_path) as Texture2D
			else:
				var abs_p: String = ProjectSettings.globalize_path(tex_path)
				if FileAccess.file_exists(abs_p):
					var img := Image.new()
					if img.load(abs_p) == OK:
						_tex = ImageTexture.create_from_image(img)
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_pulse += delta * 2.6
		queue_redraw()

	func _draw() -> void:
		# Soft ground shadow
		draw_circle(Vector2(0.0, 2.0), draw_size.x * 0.36, Color(0.08, 0.05, 0.02, 0.30))
		if stand_kind == "council":
			# Carved wooden council lectern beneath gavel crest
			draw_rect(Rect2(-14.0, -18.0, 28.0, 20.0), Color("#5c3518"))
			draw_rect(Rect2(-16.0, -22.0, 32.0, 6.0), Color("#7e4c24"))
			draw_rect(Rect2(-13.0, -20.0, 26.0, 2.0), Color("#e2b44c"))
		if _tex != null:
			var bob: float = sin(_pulse) * (1.5 if stand_kind == "council" else 0.0)
			var y_off: float = -draw_size.y - (10.0 if stand_kind == "council" else 0.0) + bob
			draw_texture_rect(_tex, Rect2(-draw_size.x * 0.5, y_off, draw_size.x, draw_size.y), false)
		var show_glow: bool = (
			(stand_kind == "newspaper" and FluffSystem.newspaper_unread)
			or (stand_kind == "council" and FluffSystem.council_decrees.size() < 6)
		)
		if show_glow:
			var a: float = 0.55 + 0.35 * sin(_pulse * 1.4)
			draw_circle(Vector2(0.0, -draw_size.y - 6.0), 5.0, Color(1.0, 0.88, 0.36, a))
			draw_circle(Vector2(0.0, -draw_size.y - 6.0), 2.5, Color(1.0, 0.98, 0.82, 0.95))

	func get_prompt() -> String:
		if stand_kind == "newspaper" and FluffSystem.newspaper_unread:
			return "[E] Свежий выпуск «Попух-Вестника»! ★"
		return prompt_text

	func interact(p: Node) -> void:
		var stand_feat := ""
		match stand_kind:
			"council":
				stand_feat = "council"
			"newspaper":
				stand_feat = "gazette"
			"orchestra":
				stand_feat = "orchestra"
			"belyash":
				stand_feat = "belyash"
		if not stand_feat.is_empty() and not FluffSystem.is_feature_unlocked(stand_feat):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint(stand_feat))
			return
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.75, global_position)
		if owner_village != null:
			owner_village._spawn_landmark_burst(global_position + Vector2(0.0, -22.0), Color(1.0, 0.88, 0.44, 0.96))
		match stand_kind:
			"council":
				EventBus.council_requested.emit()
			"newspaper":
				EventBus.newspaper_requested.emit()
			"orchestra":
				EventBus.orchestra_requested.emit()
			"belyash":
				EventBus.belyash_minigame_requested.emit()


func _setup_sandbox_layers() -> void:
	if _ysort == null:
		return
	_yard_decor = YardDecorLayer.new()
	_yard_decor.name = "YardDecorLayer"
	_ysort.add_child(_yard_decor)

	_world_garden = WorldGardenPlots.new()
	_world_garden.name = "WorldGardenPlots"
	_ysort.add_child(_world_garden)

	_weather_events = WeatherWorldEvents.new()
	_weather_events.name = "WeatherWorldEvents"
	_ysort.add_child(_weather_events)

	_sandbox_toys = SandboxWorldToys.new()
	_sandbox_toys.name = "SandboxWorldToys"
	_ysort.add_child(_sandbox_toys)

	_village_decrees = VillageDecreesLayer.new()
	_village_decrees.name = "VillageDecreesLayer"
	_ysort.add_child(_village_decrees)

	_pea_chaos_event = PeaChaosEvent.new()
	_pea_chaos_event.name = "PeaChaosEvent"
	_ysort.add_child(_pea_chaos_event)

	var stand_specs: Array[Dictionary] = [
		{
			"name": "CouncilPodiumStand",
			"kind": "council",
			"pos": Vector2(856.0, 184.0),
			"tex": "res://assets/original/icons/icon_council_gavel.png",
			"size": Vector2(28.0, 28.0),
			"prompt": "[E] Совет Попухово · Королевские указы",
		},
		{
			"name": "NewspaperVestnikStand",
			"kind": "newspaper",
			"pos": Vector2(506.0, 650.0),
			"tex": "res://assets/original/ui/prop_newspaper_stand.png",
			"size": Vector2(46.0, 54.0),
			"prompt": "[E] Газета «Попух-Вестник» (Суетун и Внимун)",
		},
		{
			"name": "OrchestraGladeStand",
			"kind": "orchestra",
			"pos": Vector2(324.0, 668.0),
			"tex": "res://assets/original/ui/prop_orchestra_stand.png",
			"size": Vector2(52.0, 44.0),
			"prompt": "[E] Оркестр Попухово · Хор и Гимн",
		},
		{
			"name": "BelyashBakeryStand",
			"kind": "belyash",
			"pos": Vector2(878.0, 452.0),
			"tex": "res://assets/original/ui/prop_belyash_basket.png",
			"size": Vector2(38.0, 38.0),
			"prompt": "[E] Испытание беляшами! (горячая корзинка)",
		},
	]
	for spec: Dictionary in stand_specs:
		var st := GrandCanonStandInteractable.new()
		st.name = str(spec["name"])
		st.owner_village = self
		st.stand_kind = str(spec["kind"])
		st.position = spec["pos"] as Vector2
		st.tex_path = str(spec["tex"])
		st.draw_size = spec["size"] as Vector2
		st.prompt_text = str(spec["prompt"])
		_ysort.add_child(st)


func _setup_social_director() -> void:
	if _ysort == null:
		return
	_social_director = VillageSocialDirectorScript.new()
	_social_director.name = "VillageSocialDirector"
	add_child(_social_director)
	_social_director.setup(_ysort, player, _npc_nodes)
	# Warm cozy evening light glow above the East Plaza Cozy Tea Table
	_add_static_light(VillageSocialDirectorScript.TEA_TABLE_POS + Vector2(0.0, -16.0), 48.0, 0.72, Vector4(1.0, 0.80, 0.42, 1.0), true)


func _on_onboarding_refresh_world(_a: int = 0, _c: int = 0) -> void:
	_on_onboarding_refresh_world_0()


func _on_onboarding_refresh_world_0() -> void:
	_sync_calendar_plaza_props()
	_sync_festival_guests(FluffSystem.is_any_festival_active())
	_sync_chapter1_clean_forest()


func _on_villager_met_refresh_world(_vid: String) -> void:
	_sync_chapter1_clean_forest()


func _set_world_node_active(node: Node, active: bool) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is CanvasItem:
		(node as CanvasItem).visible = active
	node.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	_toggle_world_colliders(node, active)


func _toggle_world_colliders(node: Node, active: bool) -> void:
	if node is Area2D:
		var ar := node as Area2D
		ar.monitoring = active
		ar.monitorable = active
	elif node is CollisionShape2D:
		(node as CollisionShape2D).disabled = not active
	for ch in node.get_children():
		_toggle_world_colliders(ch, active)


func _sync_chapter1_clean_forest() -> void:
	var quiet: bool = FluffSystem.is_chapter1_quiet_forest()
	var arc: int = FluffSystem.story_arc
	var sandbox_open: bool = FluffSystem.sandbox_all_unlocked
	var arc2_intro_done: bool = FluffSystem.is_arc2_intro_complete()
	var fest_open: bool = FluffSystem.is_festivals_unlocked()
	if _festival_decor != null and is_instance_valid(_festival_decor):
		_festival_decor.visible = fest_open

	# Hide distracting flying butterflies/birds/bugs until player completes Chapter I & early Arc II intro
	_set_world_node_active(_wildlife, sandbox_open or arc >= 3 or (arc >= 2 and arc2_intro_done))
	if _world_paused_by_modal and _wildlife != null and is_instance_valid(_wildlife):
		_wildlife.process_mode = Node.PROCESS_MODE_DISABLED

	# Gradual NPC appearance so the forest stays calm and uncluttered:
	# - Arc 1: ONLY Snezhinka in the thorns (zero distracting NPC crowds!)
	# - Arc 2 (early): Swamp Master + Strawberry & Blueberry (our first story introductions!)
	# - Arc 2 (after meeting Strawberry & Blueberry): core village friends appear (Mint, Solar, Healer, Fire)
	# - Arc 3+: extended canon cast (Suetun, Vnimun, Veseluh, Scholar, Super-Snezh, Honey)
	# - Arc 4+: Detective Agent Puhpuher & Puh-Pix clues
	var arc2_swamp_done: bool = FluffSystem.has_arc_flag("arc2_swamp_talked")
	var arc2_first_friends: Array[String] = ["strawberry_popuh", "blueberry_popuh"]
	var arc2_core_friends: Array[String] = ["strawberry_popuh", "blueberry_popuh", "mint_popuh", "solar_popuh", "healer_trepuh", "healer_popuh", "fire_popuh", "suetun"]
	for n in _npc_nodes:
		if not is_instance_valid(n) or not (n is NpcPopushok):
			continue
		var npc := n as NpcPopushok
		if npc.species_id == "wild_trepuh" or npc == _snezhinka_npc:
			continue
		var active_npc: bool = false
		if sandbox_open:
			active_npc = true
		elif quiet:
			active_npc = false
		elif npc.species_id == "agent_puhpuher":
			active_npc = FluffSystem.is_feature_unlocked("lore")
		elif arc == 2 and not arc2_intro_done:
			active_npc = arc2_first_friends.has(npc.species_id) or (arc2_swamp_done and npc.species_id == "suetun")
		elif arc == 2:
			active_npc = arc2_core_friends.has(npc.species_id)
		else:
			active_npc = true
		_set_world_node_active(npc, active_npc)

	if _cornelius_finale_actor != null and is_instance_valid(_cornelius_finale_actor):
		_cornelius_finale_actor.sync_finale_state(false)

	if _ysort != null:
		_set_world_node_active(_ysort.get_node_or_null("Npc_swamp_master_barrier"), not quiet)
		_set_world_node_active(_ysort.get_node_or_null("CanonVillagersExpansion"), sandbox_open or arc >= 3)
		_set_world_node_active(_gift_booth_node, fest_open)

		# Gate every booth, clue & attraction cleanly behind its story unlock
		_set_world_node_active(_ysort.get_node_or_null("OrderBoardInteractable"), FluffSystem.is_feature_unlocked("orders"))
		_set_world_node_active(_ysort.get_node_or_null("BabyNurseryCradle"), FluffSystem.is_feature_unlocked("nursery"))
		_set_world_node_active(_ysort.get_node_or_null("SnowIceCreamStand"), FluffSystem.is_feature_unlocked("ice_cream"))
		_set_world_node_active(_ysort.get_node_or_null("WinterRootCellar"), FluffSystem.is_feature_unlocked("cellar"))
		_set_world_node_active(_ysort.get_node_or_null("HotSpringsPavilion"), FluffSystem.is_feature_unlocked("hot_springs"))
		_set_world_node_active(_ysort.get_node_or_null("HumanAltarGift"), FluffSystem.is_feature_unlocked("human_edge"))
		_set_world_node_active(_ysort.get_node_or_null("RoseKingdomGate"), FluffSystem.is_feature_unlocked("rose_kingdom"))
		_set_world_node_active(_ysort.get_node_or_null("TrepuhPatrolPost"), FluffSystem.is_feature_unlocked("catch_trepuh"))
		for clue_n in _puhpix_clue_nodes:
			_set_world_node_active(clue_n, FluffSystem.is_feature_unlocked("lore"))

		_set_world_node_active(_ysort.get_node_or_null("DonWorkshopInteractable"), FluffSystem.is_feature_unlocked("don"))
		_set_world_node_active(_ysort.get_node_or_null("MuseumPortalArch"), FluffSystem.is_feature_unlocked("museum"))
		_set_world_node_active(_ysort.get_node_or_null("FlockBellPost"), FluffSystem.is_feature_unlocked("flock"))
		_set_world_node_active(_ysort.get_node_or_null("LilacDateArbor"), FluffSystem.is_feature_unlocked("lilac"))
		_set_world_node_active(_ysort.get_node_or_null("MischiefNoticePost"), FluffSystem.is_feature_unlocked("mischief"))
		_set_world_node_active(_ysort.get_node_or_null("CouncilPodiumStand"), FluffSystem.is_feature_unlocked("council"))
		_set_world_node_active(_ysort.get_node_or_null("NewspaperVestnikStand"), FluffSystem.is_feature_unlocked("gazette"))
		_set_world_node_active(_ysort.get_node_or_null("OrchestraGladeStand"), FluffSystem.is_feature_unlocked("orchestra"))
		_set_world_node_active(_ysort.get_node_or_null("BelyashBakeryStand"), FluffSystem.is_feature_unlocked("belyash"))

	_set_world_node_active(get_node_or_null("CanonVillagersExpansion"), sandbox_open or arc >= 3)
	_set_world_node_active(get_node_or_null("DonRailwayLayer"), FluffSystem.is_feature_unlocked("don"))


func _snap_active_companion_to_player() -> void:
	if player == null:
		return
	for n in _npc_nodes:
		if is_instance_valid(n) and n is NpcPopushok:
			var npc := n as NpcPopushok
			if npc.is_following_player and npc != _snezhinka_npc:
				npc.position = player.position + Vector2(-20.0, 4.0)
	if _dynamic_companion_node != null and is_instance_valid(_dynamic_companion_node):
		_dynamic_companion_node.position = player.position + Vector2(-20.0, 4.0)


func _sync_companion() -> void:
	if _companion_flock != null and is_instance_valid(_companion_flock):
		for n in _npc_nodes:
			if is_instance_valid(n) and n is NpcPopushok:
				var npc := n as NpcPopushok
				if npc == _snezhinka_npc and (FluffSystem.story_stage == 3 or FluffSystem.trepuh_leading_to_bath) and not npc.is_washed:
					continue
				if npc.is_following_player:
					npc.is_following_player = false
					npc.position = npc._initial_home_pos
		if _dynamic_companion_node != null and is_instance_valid(_dynamic_companion_node):
			_dynamic_companion_node.queue_free()
			_dynamic_companion_node = null
		return
	var cid := FluffSystem.active_companion_id
	var matched_existing := false
	for n in _npc_nodes:
		if not is_instance_valid(n) or not (n is NpcPopushok):
			continue
		var npc := n as NpcPopushok
		if npc == _snezhinka_npc and (FluffSystem.story_stage == 3 or FluffSystem.trepuh_leading_to_bath) and not npc.is_washed:
			continue
		if not cid.is_empty() and FluffSystem.canonical_villager_id(npc.species_id) == cid and npc.visible:
			npc.is_following_player = true
			npc.is_washed = true
			matched_existing = true
		elif npc.is_following_player:
			npc.is_following_player = false
			npc.position = npc._initial_home_pos

	if cid.is_empty() or matched_existing:
		if _dynamic_companion_node != null and is_instance_valid(_dynamic_companion_node):
			_dynamic_companion_node.queue_free()
		_dynamic_companion_node = null
		return

	if _dynamic_companion_node != null and is_instance_valid(_dynamic_companion_node):
		if FluffSystem.canonical_villager_id(_dynamic_companion_node.species_id) == cid:
			return
		_dynamic_companion_node.queue_free()
		_dynamic_companion_node = null

	if _ysort == null:
		return
	var comp := NpcPopushok.new()
	comp.name = "Companion_%s" % cid
	comp.species_id = cid
	comp.dialogue_id = "gnezdyuh_sandbox_greet"
	comp.is_washed = true
	comp.is_following_player = true
	comp.position = (player.position + Vector2(-22.0, 6.0)) if player != null else Vector2(560.0, 510.0)
	_ysort.add_child(comp)
	_dynamic_companion_node = comp


func _on_festival_changed(active: bool) -> void:
	_sync_calendar_plaza_props()
	_sync_festival_guests(active)


func _on_calendar_event_changed(_event_id: String) -> void:
	_sync_calendar_plaza_props()
	_sync_festival_guests(FluffSystem.is_any_festival_active())


func _on_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	_sync_calendar_plaza_props()
	_sync_falling_leaves_season()
	_sync_festival_guests(FluffSystem.is_any_festival_active())


func _on_season_changed(_season_id: String) -> void:
	_sync_falling_leaves_season()


func _sync_falling_leaves_season() -> void:
	if _falling_leaves != null and is_instance_valid(_falling_leaves):
		_falling_leaves.emitting = TimeSystem.season_id != "winter"


func _format_today_birthday_names(today_bdays: Array[Dictionary]) -> String:
	var names: Array[String] = []
	for bd: Dictionary in today_bdays:
		if bool(bd.get("is_player_birthday", false)):
			continue
		var sid: String = str(bd.get("species_id", ""))
		var pdef: Dictionary = DataRegistry.get_popushok(sid)
		var nkey: String = str(pdef.get("name_key", ""))
		var localized: String = DataRegistry.loc(nkey) if not nkey.is_empty() else ""
		if localized.is_empty() or localized == nkey:
			localized = str(bd.get("title", sid)).replace("День рождения ", "")
		if not localized.is_empty() and not names.has(localized):
			names.append(localized)
	return ", ".join(names)


func _resolve_festival_arch_season(has_fest: bool, fest_def: Dictionary) -> String:
	if has_fest:
		var fid: String = str(fest_def.get("id", ""))
		var theme: String = str(fest_def.get("theme", ""))
		if fid == "puhsteval" or fid == "puh_halloween" or theme.begins_with("autumn"):
			return "autumn"
		if fid == "puhyolka" or fid == "strawberry_fire_days" or theme.begins_with("winter"):
			return "winter"
		if fid == "maslenitsa" or fid == "wreath_festival" or fid == "flying_trepuh_night" or fid == "fluff_contest" or theme.begins_with("spring") or theme.begins_with("summer"):
			return "spring"
		var cur_season: String = str(TimeSystem.season_id)
		if cur_season == "autumn":
			return "autumn"
		if cur_season == "winter":
			return "winter"
	return "spring"


func _sync_calendar_plaza_props() -> void:
	if _festival_centerpiece_node != null and is_instance_valid(_festival_centerpiece_node):
		if _festival_centerpiece_node.get_parent() != null:
			_festival_centerpiece_node.get_parent().remove_child(_festival_centerpiece_node)
		_festival_centerpiece_node.queue_free()
	_festival_centerpiece_node = null

	if _birthday_table_node != null and is_instance_valid(_birthday_table_node):
		if _birthday_table_node.get_parent() != null:
			_birthday_table_node.get_parent().remove_child(_birthday_table_node)
		_birthday_table_node.queue_free()
	_birthday_table_node = null

	if _festival_arch_node != null and is_instance_valid(_festival_arch_node):
		if _festival_arch_node.get_parent() != null:
			_festival_arch_node.get_parent().remove_child(_festival_arch_node)
		_festival_arch_node.queue_free()
	_festival_arch_node = null

	if _festival_feast_stall_node != null and is_instance_valid(_festival_feast_stall_node):
		if _festival_feast_stall_node.get_parent() != null:
			_festival_feast_stall_node.get_parent().remove_child(_festival_feast_stall_node)
		_festival_feast_stall_node.queue_free()
	_festival_feast_stall_node = null

	if _ysort == null:
		return

	var fest_open: bool = FluffSystem.is_festivals_unlocked()
	var fest_def: Dictionary = FluffSystem.get_active_festival_def() if fest_open else {}
	var has_fest: bool = not fest_def.is_empty()
	var today_bdays: Array[Dictionary] = []
	if fest_open:
		today_bdays = FluffSystem.get_today_birthdays()
	var has_bday: bool = not today_bdays.is_empty()

	# Hide the decorative north plaza wicker fence while the Grand Festival Archway stands open!
	if _plaza_north_fence != null and is_instance_valid(_plaza_north_fence):
		var show_fence: bool = not (has_fest or has_bday)
		_plaza_north_fence.visible = show_fence
		for ch in _plaza_north_fence.get_children():
			if ch is CollisionShape2D:
				(ch as CollisionShape2D).disabled = not show_fence

	if has_fest or has_bday:
		var arch := PlazaFestivalArch.new()
		arch.name = "PlazaFestivalArch"
		arch.arch_season = _resolve_festival_arch_season(has_fest, fest_def)
		arch.position = FESTIVAL_ARCH_POS
		_ysort.add_child(arch)
		_festival_arch_node = arch

		var stall := FestivalFeastStallInteractable.new()
		stall.name = "FestivalFeastStall"
		stall.owner_village = self
		stall.position = FESTIVAL_FEAST_STALL_POS
		_ysort.add_child(stall)
		_festival_feast_stall_node = stall

	if has_fest:
		var cp := FestivalCenterpieceInteractable.new()
		cp.name = "FestivalCenterpiece_%s" % str(fest_def.get("id", "puhsteval"))
		cp.festival_id = str(fest_def.get("id", "puhsteval"))
		cp.festival_def = fest_def
		cp.owner_village = self
		cp.position = FESTIVAL_CENTERPIECE_POS
		_ysort.add_child(cp)
		_festival_centerpiece_node = cp

	if has_bday:
		var btable := BirthdayTableInteractable.new()
		btable.name = "BirthdayCakeTable"
		btable.owner_village = self
		btable.celebrant_names = _format_today_birthday_names(today_bdays)
		btable.position = BIRTHDAY_TABLE_DUAL_POS if has_fest else FESTIVAL_CENTERPIECE_POS
		_ysort.add_child(btable)
		_birthday_table_node = btable


func _sync_festival_guests(active: bool) -> void:
	for gn in _festival_guest_nodes:
		if is_instance_valid(gn):
			if gn.get_parent() != null:
				gn.get_parent().remove_child(gn)
			gn.queue_free()
	_festival_guest_nodes.clear()
	if _ysort == null:
		return
	if not FluffSystem.is_festivals_unlocked():
		return

	var fest_def: Dictionary = FluffSystem.get_active_festival_def()
	var has_fest: bool = (not fest_def.is_empty()) or active
	var is_player_bday: bool = FluffSystem.is_player_birthday_today()
	var has_bday: bool = not FluffSystem.get_today_birthdays().is_empty()
	if not has_fest and not is_player_bday:
		return

	var species_list: Array[String] = []
	var slots: Array[Vector2] = []
	var focus_center: Vector2 = FESTIVAL_CENTERPIECE_POS

	if is_player_bday and not has_fest:
		for sp_id: String in PLAYER_BIRTHDAY_GUESTS:
			species_list.append(sp_id)
		# Cheerful 6-friend birthday party circle around the birthday table (848, 584),
		# clear of archway (846, 526), feast stall (710, 560), Shustrik (784, 594), and gift booth (964, 604)
		slots = [
			Vector2(796.0, 556.0),
			Vector2(886.0, 556.0),
			Vector2(806.0, 602.0),
			Vector2(900.0, 616.0),
			Vector2(942.0, 566.0),
			Vector2(768.0, 618.0),
		]
	else:
		var raw_guests: Variant = fest_def.get("guests", [])
		if typeof(raw_guests) == TYPE_ARRAY:
			for g_raw in (raw_guests as Array):
				var gid: String = str(g_raw)
				if not gid.is_empty() and not species_list.has(gid):
					species_list.append(gid)
		if species_list.is_empty():
			for def_id: String in DEFAULT_FESTIVAL_GUESTS:
				species_list.append(def_id)
		if is_player_bday:
			for b_id: String in PLAYER_BIRTHDAY_GUESTS:
				if not species_list.has(b_id) and species_list.size() < 8:
					species_list.append(b_id)
		# Open plaza slots clear of archway (846, 526), feast stall (710, 560),
		# centerpiece (848, 584), gift booth (964, 604), Shustrik (784, 594),
		# wash tub (906, 582), campfire (822, 624), and dual birthday table (710, 596)
		var west_slot: Vector2 = Vector2(674.0, 582.0) if (has_fest and has_bday) else Vector2(712.0, 610.0)
		slots = [
			Vector2(764.0, 552.0),
			Vector2(768.0, 618.0),
			Vector2(954.0, 562.0),
			Vector2(900.0, 616.0),
			west_slot,
			Vector2(932.0, 622.0),
			Vector2(800.0, 554.0),
			Vector2(886.0, 556.0),
		]

	var spawn_count: int = mini(species_list.size(), slots.size())
	for i in range(spawn_count):
		var sp_id: String = species_list[i]
		var dlg_id: String = str(FESTIVAL_GUEST_DIALOGUES.get(sp_id, "gnezdyuh_sandbox_greet"))
		var npc := NpcPopushok.new()
		npc.name = "FestivalGuest_%s" % sp_id
		npc.species_id = sp_id
		npc.dialogue_id = dlg_id
		npc.is_washed = true
		npc.position = slots[i]
		_ysort.add_child(npc)
		if npc.visual != null:
			npc.visual.set_facing(focus_center.x - npc.position.x)
		_festival_guest_nodes.append(npc)


func _spawn_festival_confetti_burst(world_pos: Vector2) -> void:
	var burst_cols: Array[Color] = [
		Color(1.0, 0.56, 0.76, 0.96),
		Color(1.0, 0.88, 0.36, 0.96),
		Color(0.52, 0.94, 0.84, 0.96),
	]
	for i in range(burst_cols.size()):
		var offset := Vector2(float(i - 1) * 10.0, -float(i % 2) * 6.0)
		_spawn_landmark_burst(world_pos + offset, burst_cols[i])


func _trigger_nearby_guest_cheers(origin: Vector2, fest_id: String, is_player_bday: bool) -> void:
	var cheer_lines: Array[String] = [
		"Ура-а-а!! Какой чудесный праздник, пиии!",
		"Мух-мух! Веселье на всю полянку!",
		"Пи-пи-пи, как красиво!! ✦",
	]
	if is_player_bday:
		cheer_lines = [
			"С Днём Рождения, наш Королевский пушистик!! ★",
			"Ура!! Загадывай самое доброе желание!! ★",
			"С праздником, пушистик!! Тортик объедение!",
		]
	elif not fest_id.is_empty():
		var fd: Dictionary = DataRegistry.get_festival(fest_id)
		var raw_lines: Variant = fd.get("ambient_lines", [])
		if typeof(raw_lines) == TYPE_ARRAY and not (raw_lines as Array).is_empty():
			cheer_lines = []
			for l_raw in (raw_lines as Array):
				var ls: String = str(l_raw)
				if not ls.is_empty():
					cheer_lines.append(ls)

	var all_npcs: Array[Node2D] = []
	for gn: Node2D in _festival_guest_nodes:
		if is_instance_valid(gn):
			all_npcs.append(gn)
	for vn: Node2D in _npc_nodes:
		if is_instance_valid(vn):
			all_npcs.append(vn)

	var cheered: int = 0
	for n: Node2D in all_npcs:
		if not (n is NpcPopushok) or not n.visible:
			continue
		var npc := n as NpcPopushok
		if npc.visual == null or npc.global_position.distance_to(origin) > 165.0:
			continue
		npc.visual.play_action("greet", 0.95, origin.x - npc.global_position.x)
		if cheered < 3 and not cheer_lines.is_empty():
			npc.visual.show_speech(cheer_lines[(cheered + randi()) % cheer_lines.size()], 2.6)
			cheered += 1


func _process(delta: float) -> void:
	if _world_paused_by_modal:
		return
	_clock += delta

	if not _particles_gathered:
		_particles_gathered = true
		_gather_cullable_particles(self)
		_cull_far_particles()
	else:
		_particle_cull_accum += delta
		if _particle_cull_accum >= 0.35:
			_particle_cull_accum = 0.0
			_cull_far_particles()

	if _cloud_layer != null:
		var cl := _cloud_layer as CloudShadowLayer
		if TimeSystem.is_night():
			if cl.visible:
				cl.visible = false
		else:
			var was_hidden := not cl.visible
			cl.visible = true
			cl.alpha_scale = 1.0
			cl.drift_x += delta * 3.0
			_cloud_redraw_accum += delta
			if was_hidden or _cloud_redraw_accum >= 0.05:
				_cloud_redraw_accum = 0.0
				cl.queue_redraw()

	if _wipe_timer > 0.0:
		_wipe_timer = maxf(0.0, _wipe_timer - delta * 1.4)

	if not _is_dragging_map and player != null and player.velocity.length_squared() > 4.0 and _cam_pan_offset.length_squared() > 0.25:
		_cam_pan_offset = _cam_pan_offset.lerp(Vector2.ZERO, minf(1.0, delta * 7.0))
		if _cam_pan_offset.length_squared() < 0.25:
			_cam_pan_offset = Vector2.ZERO
	if _cam != null:
		_cam.position = _cam_pan_offset

	_update_tree_canopy_fade(delta)
	_zone_check_accum += delta
	if _zone_check_accum >= 0.15:
		_zone_check_accum = 0.0
		_update_player_zone()
	_update_lighting_shader()


func _gather_cullable_particles(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node == _weather_overlay or node == _fireflies or node == _falling_leaves or node == player or node == _social_director:
		return
	if node is WeatherOverlay or node is NpcPopushok or node is SwampMasterNpc or node is CorneliusFinaleActor or node is LarnNpc or node is OtsiNpc or node is BerryBush or node is ForageNode:
		return
	if node is CPUParticles2D:
		var cp := node as CPUParticles2D
		if not cp.one_shot and cp.emitting:
			_cullable_particles.append(cp)
		return
	for ch in node.get_children():
		_gather_cullable_particles(ch)


func _cull_far_particles() -> void:
	if _cullable_particles.is_empty():
		return
	var focus := player.global_position + _cam_pan_offset if player != null else Vector2(582.0, 506.0)
	var i := _cullable_particles.size() - 1
	while i >= 0:
		var cp := _cullable_particles[i]
		if cp == null or not is_instance_valid(cp):
			_cullable_particles.remove_at(i)
			i -= 1
			continue
		if not cp.is_visible_in_tree():
			i -= 1
			continue
		var should_emit := cp.global_position.distance_squared_to(focus) <= PARTICLE_CULL_DIST_SQ
		if cp.emitting != should_emit:
			cp.emitting = should_emit
		i -= 1


func _is_point_under_tree(pt: Vector2, tpos: Vector2, sc: float, pad_x: float = 56.0) -> bool:
	return pt.y < tpos.y - 4.0 and (tpos.y - pt.y) < 190.0 * sc and absf(pt.x - tpos.x) < pad_x * sc


func _update_tree_canopy_fade(delta: float) -> void:
	if _tree_entries.is_empty():
		return
	var mouse_pos := get_global_mouse_position()
	var has_player := player != null
	var ppos := player.position if has_player else Vector2.ZERO
	var focus := (ppos + _cam_pan_offset) if has_player else mouse_pos
	var step := minf(1.0, delta * 9.0)
	for entry: Dictionary in _tree_entries:
		var spr := entry["sprite"] as Sprite2D
		if spr == null:
			continue
		var tpos := entry["pos"] as Vector2
		var sc := float(entry["scale"])
		var near_viewport := absf(tpos.x - focus.x) <= 460.0 and absf(tpos.y - focus.y) <= 460.0
		var near_player := has_player and absf(tpos.x - ppos.x) <= 320.0 and absf(tpos.y - ppos.y) <= 320.0
		var near_mouse := absf(tpos.x - mouse_pos.x) <= 320.0 and absf(tpos.y - mouse_pos.y) <= 320.0
		if not _canopy_xray_all and not near_viewport and not near_player and not near_mouse:
			if spr.modulate.a >= 0.995:
				if spr.modulate.a < 1.0:
					spr.modulate.a = 1.0
				continue
			spr.modulate.a = lerpf(spr.modulate.a, 1.0, step)
			continue
		var fade := _canopy_xray_all
		if not fade and near_player and _is_point_under_tree(ppos, tpos, sc, 58.0):
			fade = true
		if not fade and near_mouse and _is_point_under_tree(mouse_pos, tpos, sc, 52.0):
			fade = true
		if not fade and near_viewport:
			if _swamp_master_npc != null and is_instance_valid(_swamp_master_npc) and _swamp_master_npc.visible and _is_point_under_tree(_swamp_master_npc.position, tpos, sc, 64.0):
				fade = true
			if not fade:
				for npc: Node2D in _npc_nodes:
					if is_instance_valid(npc) and npc.visible and _is_point_under_tree(npc.position, tpos, sc, 58.0):
						fade = true
						break
		var target_a := 0.34 if fade else 1.0
		if absf(spr.modulate.a - target_a) > 0.002:
			spr.modulate.a = lerpf(spr.modulate.a, target_a, step)
		elif spr.modulate.a != target_a:
			spr.modulate.a = target_a


func _update_player_zone() -> void:
	if player == null or _zone_entries.is_empty():
		return
	var p := player.position
	for z: Dictionary in _zone_entries:
		var rect := z["rect"] as Rect2
		if rect.has_point(p):
			var zid := str(z["id"])
			if zid != _current_zone_id:
				_current_zone_id = zid
				EventBus.toast_message.emit(DataRegistry.loc(str(z["name_key"])))
			return


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp := get_viewport().get_canvas_transform() * world_pos
	return vp / _zoom_level


func _update_lighting_shader() -> void:
	if _light_mat == null:
		return

	var phase := TimeSystem.get_phase()
	var night_mix := 1.0 if phase == "night" else 0.0
	var dusk_mix := 0.85 if phase == "evening" else (0.35 if phase == "morning" else 0.0)

	if night_mix <= 0.001 and dusk_mix <= 0.001 and _wipe_timer <= 0.001:
		if _light_overlay != null and is_instance_valid(_light_overlay):
			_light_overlay.visible = false
		return

	if _light_overlay != null and is_instance_valid(_light_overlay):
		_light_overlay.visible = true

	var virtual_res := get_viewport_rect().size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", _wipe_timer)

	var focus := player.global_position + _cam_pan_offset if player != null else Vector2(582.0, 506.0)

	# Collect all active village lights (rescued Snezhinka + static nest windows/lanterns/campfire/wash tub)
	var candidates: Array[Dictionary] = []
	if _snezhinka_npc != null and is_instance_valid(_snezhinka_npc) and _snezhinka_npc.is_washed and _snezhinka_npc.visible:
		var spos := _snezhinka_npc.global_position + Vector2(0.0, -12.0)
		var sdist_sq := spos.distance_squared_to(focus)
		if sdist_sq <= LIGHT_CULL_DIST_SQ:
			candidates.append({
				"dist": sdist_sq,
				"world": spos,
				"rad": 38.0,
				"inten": 0.78,
				"col": Vector4(0.60, 0.88, 1.0, 1.0),
			})
	for i in range(_static_lights_pr.size()):
		var pr: Vector4 = _static_lights_pr[i]
		var wpos := Vector2(pr.x, pr.y)
		var dist_sq := wpos.distance_squared_to(focus)
		if dist_sq > LIGHT_CULL_DIST_SQ:
			continue
		var flicker_i := 0.94 + 0.06 * sin(_clock * 4.2 + float(i) * 1.9)
		var inten: float = pr.w * (flicker_i if _static_lights_flicker[i] else 1.0)
		candidates.append({
			"dist": dist_sq,
			"world": wpos,
			"rad": pr.z,
			"inten": inten,
			"col": _static_lights_col[i],
		})

	if _yard_decor != null and is_instance_valid(_yard_decor):
		_append_dynamic_lights(candidates, focus, _yard_decor.get_dynamic_lights())
	if _weather_events != null and is_instance_valid(_weather_events):
		_append_dynamic_lights(candidates, focus, _weather_events.get_dynamic_lights())
	if _world_garden != null and is_instance_valid(_world_garden):
		_append_dynamic_lights(candidates, focus, _world_garden.get_dynamic_lights())
	if _festival_decor != null and is_instance_valid(_festival_decor):
		_append_dynamic_lights(candidates, focus, _festival_decor.get_dynamic_lights())
	if _village_decrees != null and is_instance_valid(_village_decrees):
		_append_dynamic_lights(candidates, focus, _village_decrees.get_dynamic_lights())
	if _pea_chaos_event != null and is_instance_valid(_pea_chaos_event):
		_append_dynamic_lights(candidates, focus, _pea_chaos_event.get_dynamic_lights())
	if _festival_centerpiece_node != null and is_instance_valid(_festival_centerpiece_node):
		var clight: Dictionary = _festival_centerpiece_node.get_dynamic_light()
		if not clight.is_empty():
			_append_dynamic_lights(candidates, focus, [clight])
	if _birthday_table_node != null and is_instance_valid(_birthday_table_node):
		var blight: Dictionary = _birthday_table_node.get_dynamic_light()
		if not blight.is_empty():
			_append_dynamic_lights(candidates, focus, [blight])
	if _festival_arch_node != null and is_instance_valid(_festival_arch_node):
		_append_dynamic_lights(candidates, focus, _festival_arch_node.get_dynamic_lights())
	if _festival_feast_stall_node != null and is_instance_valid(_festival_feast_stall_node):
		var slight: Dictionary = _festival_feast_stall_node.get_dynamic_light()
		if not slight.is_empty():
			_append_dynamic_lights(candidates, focus, [slight])
	for clue_node: PuhPixClueInteractable in _puhpix_clue_nodes:
		if clue_node != null and is_instance_valid(clue_node):
			var p_light: Dictionary = clue_node.get_dynamic_light()
			if not p_light.is_empty():
				_append_dynamic_lights(candidates, focus, [p_light])
	if _human_altar_gift_node != null and is_instance_valid(_human_altar_gift_node):
		var hg_light: Dictionary = _human_altar_gift_node.get_dynamic_light()
		if not hg_light.is_empty():
			_append_dynamic_lights(candidates, focus, [hg_light])
	if _winter_root_cellar_node != null and is_instance_valid(_winter_root_cellar_node):
		var cellar_light: Dictionary = _winter_root_cellar_node.get_dynamic_light()
		if not cellar_light.is_empty():
			_append_dynamic_lights(candidates, focus, [cellar_light])
	if _winter_pond_rink != null and is_instance_valid(_winter_pond_rink) and _winter_pond_rink.has_method("get_dynamic_lights"):
		var rink_lights_raw: Variant = _winter_pond_rink.call("get_dynamic_lights")
		if typeof(rink_lights_raw) == TYPE_ARRAY:
			var rink_lights: Array[Dictionary] = []
			for rl: Variant in rink_lights_raw as Array:
				if rl is Dictionary:
					rink_lights.append(rl as Dictionary)
			if not rink_lights.is_empty():
				_append_dynamic_lights(candidates, focus, rink_lights)
	elif _ice_rink_interactable != null and is_instance_valid(_ice_rink_interactable):
		var ice_light: Dictionary = _ice_rink_interactable.get_dynamic_light()
		if not ice_light.is_empty():
			_append_dynamic_lights(candidates, focus, [ice_light])
	if _village_upgrades != null and is_instance_valid(_village_upgrades) and _village_upgrades.has_method("get_dynamic_lights"):
		var vu_raw: Variant = _village_upgrades.call("get_dynamic_lights")
		if typeof(vu_raw) == TYPE_ARRAY:
			var vu_lights: Array[Dictionary] = []
			for vl: Variant in (vu_raw as Array):
				if vl is Dictionary:
					vu_lights.append(vl as Dictionary)
			if not vu_lights.is_empty():
				_append_dynamic_lights(candidates, focus, vu_lights)
	if _world_adventures != null and is_instance_valid(_world_adventures) and _world_adventures.has_method("get_dynamic_lights"):
		var wa_raw: Variant = _world_adventures.call("get_dynamic_lights")
		if typeof(wa_raw) == TYPE_ARRAY:
			var wa_lights: Array[Dictionary] = []
			for wl: Variant in (wa_raw as Array):
				if wl is Dictionary:
					wa_lights.append(wl as Dictionary)
			if not wa_lights.is_empty():
				_append_dynamic_lights(candidates, focus, wa_lights)

	if candidates.size() > MAX_LIGHTS:
		candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))

	var active_count := mini(candidates.size(), MAX_LIGHTS)
	var canvas_xform := get_viewport().get_canvas_transform()
	var inv_zoom := 1.0 / _zoom_level
	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < active_count:
			var item: Dictionary = candidates[i]
			var vp := (canvas_xform * (item["world"] as Vector2)) * inv_zoom
			pos_rad.append(Vector4(vp.x, vp.y, float(item["rad"]), float(item["inten"])))
			cols.append(item["col"] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)


func _append_dynamic_lights(candidates: Array[Dictionary], focus: Vector2, entries: Array[Dictionary]) -> void:
	for entry: Dictionary in entries:
		var wpos := Vector2.ZERO
		if entry.has("world") and entry["world"] is Vector2:
			wpos = entry["world"] as Vector2
		elif entry.has("pos") and entry["pos"] is Vector2:
			wpos = entry["pos"] as Vector2
		var dist_sq := wpos.distance_squared_to(focus)
		if dist_sq > LIGHT_CULL_DIST_SQ:
			continue
		var rad := float(entry.get("rad", entry.get("radius", 56.0)))
		var inten := float(entry.get("inten", entry.get("intensity", entry.get("strength", 0.8))))
		var col_v4 := Vector4(1.0, 0.88, 0.56, 1.0)
		var col_raw: Variant = entry.get("col", entry.get("color", null))
		if col_raw is Vector4:
			col_v4 = col_raw as Vector4
		elif col_raw is Color:
			var c := col_raw as Color
			col_v4 = Vector4(c.r, c.g, c.b, c.a)
		candidates.append({
			"dist": dist_sq,
			"world": wpos,
			"rad": rad,
			"inten": inten,
			"col": col_v4,
		})


func _on_time_updated(_h: float, _phase: String, is_night: bool) -> void:
	if _fireflies != null:
		_fireflies.emitting = is_night
	if _wildlife != null:
		_wildlife.set_night(is_night)


func _on_trepuh_washed(_npc_id: String) -> void:
	_wipe_timer = 1.0


func _spawn_landmark_burst(world_pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = world_pos
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 12
	p.lifetime = 0.7
	p.direction = Vector2.UP
	p.spread = 150.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 28.0
	p.gravity = Vector2(0.0, 14.0)
	p.scale_amount_min = 1.6
	p.scale_amount_max = 2.6
	p.color = col
	SparkleFx.style(p, "star")
	p.z_index = 25
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(0.95)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


func perform_landmark_action(act: String, landmark_pos: Vector2) -> void:
	var burst_pos := landmark_pos + Vector2(0.0, -24.0)
	if act == "hot_spring_bath":
		var trepuh_node := get_tree().get_first_node_in_group("following_trepuh")
		if trepuh_node is NpcPopushok and is_instance_valid(trepuh_node) and not (trepuh_node as NpcPopushok).is_washed:
			var trepuh := trepuh_node as NpcPopushok
			if trepuh.global_position.distance_to(landmark_pos) <= 135.0:
				trepuh.wash_at_bath(landmark_pos + Vector2(0.0, -28.0), player)
				return
			else:
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_WAIT_TREPUH_BATH"))
				if trepuh.visual != null:
					trepuh.visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_RUN_FAST"), 2.0)
				return
		var do_bath := func() -> void:
			FluffSystem.wash_self()
			AudioSystem.play_wash_splash()
			AudioSystem.play_celebrate_chord()
			_spawn_landmark_burst(burst_pos, Color(0.56, 0.96, 1.0, 0.95))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_HOT_SPRING_BATH"))
		if player != null and player.has_method("play_choreographed_spot_action"):
			player.play_choreographed_spot_action(landmark_pos + Vector2(0.0, -28.0), "bath", 1.35, "shake_dry", do_bath)
		else:
			do_bath.call()
	elif act == "sandbox_dig":
		if not FluffSystem.is_feature_unlocked("sandbox"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("sandbox"))
			return
		var do_dig := func() -> void:
			FluffSystem.restore_cleanliness(-8.0)
			FluffSystem.change_fluffiness(10)
			if not _sandbox_dug:
				_sandbox_dug = true
				FluffSystem.award_crown_milestone("sandbox_pearl", 2)
				AudioSystem.play_berry_pick()
				_spawn_landmark_burst(burst_pos, Color(1.0, 0.90, 0.44, 0.96))
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_SANDBOX_PEARL"))
			else:
				AudioSystem.play_ui_click()
				_spawn_landmark_burst(burst_pos, Color(0.98, 0.84, 0.52, 0.92))
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_SANDBOX_EMPTY"))
		if player != null and player.has_method("play_choreographed_spot_action"):
			player.play_choreographed_spot_action(landmark_pos + Vector2(-8.0, -20.0), "dig", 1.25, "", do_dig)
		else:
			do_dig.call()
	elif act == "stage_sing":
		var do_sing := func() -> void:
			FluffSystem.change_fluffiness(15)
			AudioSystem.play_chirp("player_baby")
			AudioSystem.play_celebrate_chord()
			if is_instance_valid(player) and player.visual != null:
				player.visual.show_speech(DataRegistry.loc("CHIRP_MUKH"))
			_spawn_landmark_burst(burst_pos, Color(1.0, 0.82, 0.56, 0.96))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_STAGE_SING"))
		if player != null and player.has_method("play_choreographed_spot_action"):
			player.play_choreographed_spot_action(landmark_pos + Vector2(0.0, -26.0), "sing", 1.45, "", do_sing)
		else:
			do_sing.call()
	elif act == "greenhouse_harvest":
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("pick" if _greenhouse_picks < 2 else "sniff", 1.05, landmark_pos)
		if _greenhouse_picks < 2:
			var rare := ["strawberry", "cloudberry"]
			var item_id: String = rare[_greenhouse_picks % rare.size()]
			_greenhouse_picks += 1
			FluffSystem.add_item(item_id, 1)
			AudioSystem.play_berry_pick()
			_spawn_landmark_burst(burst_pos, Color(1.0, 0.68, 0.82, 0.96))
			var idef := DataRegistry.get_item(item_id)
			var iname := DataRegistry.loc(str(idef.get("name_key", item_id)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_GREENHOUSE_HARVEST") % iname)
		else:
			FluffSystem.change_fluffiness(15)
			AudioSystem.play_ui_click()
			_spawn_landmark_burst(burst_pos, Color(0.64, 0.96, 0.72, 0.94))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_GREENHOUSE_BLOOM"))
	elif act == "school_lesson":
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("study", 1.15, landmark_pos)
		FluffSystem.change_fluffiness(15)
		if not _school_graduated:
			_school_graduated = true
			FluffSystem.award_crown_milestone("school_grade", 2)
		AudioSystem.play_celebrate_chord()
		_spawn_landmark_burst(burst_pos, Color(0.84, 0.98, 0.76, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SCHOOL_GRADE"))
		EventBus.minigame_requested.emit("school_quiz")
	elif act == "barter_snack":
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("eat", 1.1, landmark_pos)
		FluffSystem.restore_hunger(22.0)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_berry_pick()
		_spawn_landmark_burst(burst_pos, Color(1.0, 0.80, 0.44, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BARTER_SNACK"))
