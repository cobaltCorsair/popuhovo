class_name LazyModalManager
extends Node

## Lazy-instantiation & idle-process manager for all on-demand UI modals/overlays.
## Keeps Main.tscn startup fast and RAM light in single-threaded WebAssembly by
## loading modal scripts & preloaded textures ONLY when a modal is first opened,
## and automatically pausing _process() whenever any managed modal is hidden.

# Modal registry: modal_name -> {"script": String, "parent": "ui"|"main", "routes": Array}
# Each route: [signal_name, arg_count (0 or 1), handler_name, optional fixed_args Array]
const MODAL_SPECS: Dictionary = {
	"JournalModal": {
		"script": "res://src/ui/JournalModal.gd",
		"parent": "ui",
		"routes": [
			["journal_toggle_requested", 0, "_toggle_journal", []],
			["journal_open_tab_requested", 1, "_open_tab", []],
			["crafting_station_requested", 1, "_open_crafting_station", []],
			["cauldron_requested", 0, "_open_cauldron_mode", []],
			["order_board_requested", 0, "_open_order_board", []],
			["nest_decor_requested", 0, "_open_nest_decor", []],
		],
	},
	"PuhflixOverlay": {
		"script": "res://src/ui/PuhflixOverlay.gd",
		"parent": "ui",
		"routes": [["puhflix_requested", 0, "_open_puhflix", []]],
	},
	"SalonWardrobeModal": {
		"script": "res://src/ui/SalonWardrobeModal.gd",
		"parent": "ui",
		"routes": [["salon_wardrobe_requested", 0, "_open_salon", []]],
	},
	"MinigamesModal": {
		"script": "res://src/ui/MinigamesModal.gd",
		"parent": "ui",
		"routes": [["minigame_requested", 1, "_open_game", []]],
	},
	"GreenhouseGardenModal": {
		"script": "res://src/ui/GreenhouseGardenModal.gd",
		"parent": "ui",
		"routes": [["garden_requested", 0, "_open_garden", []]],
	},
	"PostboxModal": {
		"script": "res://src/ui/PostboxModal.gd",
		"parent": "ui",
		"routes": [["mailbox_requested", 0, "_open_mailbox", []]],
	},
	"AlbumModal": {
		"script": "res://src/ui/AlbumModal.gd",
		"parent": "ui",
		"routes": [["album_requested", 0, "open_modal", [0]]],
	},
	"CalendarModal": {
		"script": "res://src/ui/CalendarModal.gd",
		"parent": "ui",
		"routes": [["calendar_requested", 1, "open_modal", []]],
	},
	"EndlessHubModal": {
		"script": "res://src/ui/EndlessHubModal.gd",
		"parent": "ui",
		"routes": [
			["endless_hub_requested", 1, "open_modal", []],
			["year_ended", 1, "_on_year_ended", []],
		],
	},
	"LoreActivitiesModal": {
		"script": "res://src/ui/LoreActivitiesModal.gd",
		"parent": "ui",
		"routes": [["lore_hub_requested", 1, "open_modal", []]],
	},
	"PhotoModeOverlay": {
		"script": "res://src/ui/PhotoModeOverlay.gd",
		"parent": "ui",
		"routes": [["photo_mode_requested", 0, "open_photo_mode", []]],
	},
	"SwampMasterModal": {
		"script": "res://src/ui/SwampMasterModal.gd",
		"parent": "ui",
		"routes": [["swamp_master_requested", 1, "open_modal", []]],
	},
	"DragonCastleModal": {
		"script": "res://src/ui/DragonCastleModal.gd",
		"parent": "ui",
		"routes": [["dragon_castle_requested", 1, "open_modal", []]],
	},
	"WanderingTraderModal": {
		"script": "res://src/ui/WanderingTraderModal.gd",
		"parent": "ui",
		"routes": [["trader_requested", 0, "open_modal", []]],
	},
	"BuildModeOverlay": {
		"script": "res://src/ui/BuildModeOverlay.gd",
		"parent": "ui",
		"routes": [["build_mode_requested", 1, "_on_build_mode_requested", []]],
	},
	"SandboxToybarOverlay": {
		"script": "res://src/ui/SandboxToybarOverlay.gd",
		"parent": "ui",
		"routes": [["flute_requested", 0, "_on_flute_requested", []]],
	},
	"CouncilModal": {
		"script": "res://src/ui/CouncilModal.gd",
		"parent": "ui",
		"routes": [["council_requested", 0, "_on_council_requested", []]],
	},
	"PuhVestnikModal": {
		"script": "res://src/ui/PuhVestnikModal.gd",
		"parent": "ui",
		"routes": [["newspaper_requested", 0, "_on_newspaper_requested", []]],
	},
	"SchoolLessonModal": {
		"script": "res://src/ui/SchoolLessonModal.gd",
		"parent": "ui",
		"routes": [["school_lesson_requested", 1, "_on_school_lesson_requested", []]],
	},
	"BelyashMinigameOverlay": {
		"script": "res://src/ui/BelyashMinigameOverlay.gd",
		"parent": "ui",
		"routes": [["belyash_minigame_requested", 0, "open_modal", []]],
	},
	"OrchestraModal": {
		"script": "res://src/ui/OrchestraModal.gd",
		"parent": "ui",
		"routes": [["orchestra_requested", 0, "open_modal", []]],
	},
	"WashTrepuhOverlay": {
		"script": "res://src/ui/WashTrepuhOverlay.gd",
		"parent": "ui",
		"routes": [["wash_trepuh_requested", 0, "open_modal", []]],
	},
	"DarkSideTrepuhOverlay": {
		"script": "res://src/ui/DarkSideTrepuhOverlay.gd",
		"parent": "ui",
		"routes": [["dark_side_trepuh_requested", 0, "open_modal", []]],
	},
	"DaySummaryOverlay": {
		"script": "res://src/ui/DaySummaryOverlay.gd",
		"parent": "ui",
		"routes": [["day_summary_requested", 1, "open_summary", []]],
	},
	"MorningFairOverlay": {
		"script": "res://src/ui/MorningFairOverlay.gd",
		"parent": "ui",
		"routes": [["morning_fair_requested", 0, "open_fair", []]],
	},
	"VillageUpgradeModal": {
		"script": "res://src/ui/VillageUpgradeModal.gd",
		"parent": "ui",
		"routes": [["village_upgrades_requested", 0, "open_modal", []]],
	},
	"MuseumDonateModal": {
		"script": "res://src/ui/MuseumDonateModal.gd",
		"parent": "ui",
		"routes": [["museum_donate_requested", 0, "open_modal", []]],
	},
	"CompanionFlockModal": {
		"script": "res://src/ui/CompanionFlockModal.gd",
		"parent": "ui",
		"routes": [["companion_flock_requested", 0, "open_modal", []]],
	},
	"DonWorkshopModal": {
		"script": "res://src/ui/DonWorkshopModal.gd",
		"parent": "main",
		"routes": [["don_workshop_requested", 0, "open_modal", []]],
	},
	"SpiritWitchModal": {
		"script": "res://src/ui/SpiritWitchModal.gd",
		"parent": "main",
		"routes": [],
	},
	"LilacDatesModal": {
		"script": "res://src/ui/LilacDatesModal.gd",
		"parent": "main",
		"routes": [["lilac_date_requested", 1, "open_modal", []]],
	},
	"MischiefEventsOverlay": {
		"script": "res://src/ui/MischiefEventsOverlay.gd",
		"parent": "main",
		"routes": [["mischief_event_requested", 1, "open_event", []]],
	},
	"CulinaryWorkshopModal": {
		"script": "res://src/ui/CulinaryWorkshopModal.gd",
		"parent": "main",
		"routes": [["culinary_kitchen_requested", 1, "open_modal", []]],
	},
	"MusicBoxModal": {
		"script": "res://src/ui/MusicBoxModal.gd",
		"parent": "main",
		"routes": [["music_box_modal_requested", 0, "open_modal", []]],
	},
	"CatchTrepuhOverlay": {
		"script": "res://src/ui/CatchTrepuhOverlay.gd",
		"parent": "main",
		"routes": [["catch_trepuh_requested", 1, "open_modal", []]],
	},
}

const EAGER_PAUSE_WHEN_HIDDEN: Array[String] = [
	"DialogueBox",
	"PauseMenu",
	"TitleMenu",
]

var _instances: Dictionary = {} # modal_name -> Node
var _proxy_conns: Dictionary = {} # modal_name -> Array of [signal_name, Callable]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bind_eager_idle_guards()
	_connect_lazy_routes()


func _exit_tree() -> void:
	for modal_name: String in _proxy_conns.keys():
		_disconnect_proxies(modal_name)


func _bind_eager_idle_guards() -> void:
	var ui_layer: Node = _get_ui_layer()
	if ui_layer == null:
		return
	for ename: String in EAGER_PAUSE_WHEN_HIDDEN:
		var node: Node = ui_layer.get_node_or_null(ename)
		if node != null:
			_attach_idle_process_guard(node)


func _connect_lazy_routes() -> void:
	for modal_name: String in MODAL_SPECS.keys():
		var spec: Dictionary = MODAL_SPECS[modal_name]
		var routes: Array = spec.get("routes", [])
		var list: Array = []
		for r_v in routes:
			var r: Array = r_v as Array
			var sig_name: String = str(r[0])
			var argc: int = int(r[1])
			var handler: String = str(r[2])
			var fixed_args: Array = r[3] as Array
			if not EventBus.has_signal(sig_name):
				continue
			var cb: Callable
			if argc == 0:
				cb = Callable(self, "_on_req_0").bind(modal_name, handler, fixed_args)
			else:
				cb = Callable(self, "_on_req_1").bind(modal_name, handler)
			if not EventBus.is_connected(sig_name, cb):
				EventBus.connect(sig_name, cb)
				list.append([sig_name, cb])
		_proxy_conns[modal_name] = list


func _disconnect_proxies(modal_name: String) -> void:
	if not _proxy_conns.has(modal_name):
		return
	var list: Array = _proxy_conns[modal_name] as Array
	for pair_v in list:
		var pair: Array = pair_v as Array
		var sig_name: String = str(pair[0])
		var cb: Callable = pair[1] as Callable
		if EventBus != null and EventBus.has_signal(sig_name) and EventBus.is_connected(sig_name, cb):
			EventBus.disconnect(sig_name, cb)
	_proxy_conns.erase(modal_name)


func _is_any_blocking_ui_open() -> bool:
	var ui_layer: Node = _get_ui_layer()
	if ui_layer != null:
		for ch in ui_layer.get_children():
			if ch.name == "Hud" or ch.name == "SandboxToybarOverlay":
				continue
			if ch.has_method("is_modal_open"):
				if bool(ch.call("is_modal_open")):
					return true
			elif ch is CanvasItem and (ch as CanvasItem).visible:
				return true
	var main_node: Node = get_parent()
	if main_node != null:
		if main_node.get_node_or_null("ParallaxTravelScene") != null:
			return true
		for ch in main_node.get_children():
			if ch == self or ch.name == "PopuhovoVillage" or ch.name == "LightingLayer" or ch.name == "UILayer":
				continue
			if ch.has_method("is_modal_open"):
				if bool(ch.call("is_modal_open")):
					return true
			elif ch is CanvasLayer and (ch as CanvasLayer).visible:
				return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	# Preserve Photo Mode hotkey [P] before PhotoModeOverlay is ever instantiated
	if not _instances.has("PhotoModeOverlay") and event.is_action_pressed("photo_mode"):
		if not _is_any_blocking_ui_open():
			var modal: Node = ensure_modal("PhotoModeOverlay")
			if modal != null and modal.has_method("open_photo_mode"):
				modal.call("open_photo_mode")
				get_viewport().set_input_as_handled()


func _on_req_0(modal_name: String, handler: String, fixed_args: Array) -> void:
	if _is_spawned(modal_name):
		_disconnect_proxies(modal_name)
		return
	var inst: Node = ensure_modal(modal_name)
	if inst != null and not handler.is_empty() and inst.has_method(handler):
		inst.callv(handler, fixed_args)


func _on_req_1(arg0: Variant, modal_name: String, handler: String) -> void:
	if _is_spawned(modal_name):
		_disconnect_proxies(modal_name)
		return
	var inst: Node = ensure_modal(modal_name)
	if inst != null and not handler.is_empty() and inst.has_method(handler):
		inst.callv(handler, [arg0])


func _is_spawned(modal_name: String) -> bool:
	if not _instances.has(modal_name):
		return false
	var inst: Variant = _instances[modal_name]
	return inst != null and is_instance_valid(inst as Node)


func ensure_modal(modal_name: String) -> Node:
	if _is_spawned(modal_name):
		return _instances[modal_name] as Node
	if not MODAL_SPECS.has(modal_name):
		return null
	var spec: Dictionary = MODAL_SPECS[modal_name]
	var parent_kind: String = str(spec.get("parent", "ui"))
	var parent_node: Node = _get_ui_layer() if parent_kind == "ui" else get_parent()
	if parent_node == null:
		return null

	var existing: Node = parent_node.get_node_or_null(modal_name)
	if existing != null:
		_instances[modal_name] = existing
		_disconnect_proxies(modal_name)
		return existing

	var script_path: String = str(spec.get("script", ""))
	if script_path.is_empty() or not ResourceLoader.exists(script_path):
		push_warning("LazyModalManager: missing script %s for %s" % [script_path, modal_name])
		return null
	var scr: Script = ResourceLoader.load(script_path) as Script
	if scr == null:
		return null

	var inst: Node
	if parent_kind == "ui":
		var ctrl := Control.new()
		ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inst = ctrl
	else:
		inst = CanvasLayer.new()

	inst.name = modal_name
	inst.set_script(scr)
	_instances[modal_name] = inst
	_disconnect_proxies(modal_name)
	parent_node.add_child(inst)
	_attach_idle_process_guard(inst)
	return inst


func _attach_idle_process_guard(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if not node.is_processing():
		return
	if not node.has_signal("visibility_changed"):
		return
	var is_vis: bool = bool(node.get("visible"))
	node.set_process(is_vis)
	var guard_cb := func() -> void:
		if is_instance_valid(node):
			node.set_process(bool(node.get("visible")))
	node.connect("visibility_changed", guard_cb)


func _get_ui_layer() -> Node:
	var p: Node = get_parent()
	return p.get_node_or_null("UILayer") if p != null else null
