# TODO: consider replacing encounter_summary with encounter_summaries
# TODO: consider making Registries store String path params (with a getter) instead of a PackedScene
# TODO: eventually include ArenaData too
# TODO: eventually make this a gameplay environment rather than a menu
extends Control

class_name PreparationScreen

enum Tab {
	LEVEL_SELECT,
	SKILL_SELECT
}

@onready var main_menu_button: Button = $VBoxContainer/Header/MainMenuButton
@onready var tab_bar: TabBar = $VBoxContainer/Header/TabBar
@onready var tab_container: TabContainer = $VBoxContainer/TabContainer
@onready var selected_encounter_label: Label = $VBoxContainer/Footer/SelectedEncounter
@onready var start_button: Button = $VBoxContainer/Footer/StartButton

@onready var encounter_summary_container: VBoxContainer = $VBoxContainer/TabContainer/LevelSelect/EncounterSummaryScroll/EncounterSummaryContainer
@onready var encounter_details: EncounterDetails = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails
@onready var encounter_select_prompt_label: Label = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails/EncounterSelectPrompt

@export var encounter_summary_scene: PackedScene

var _encounter_summary_group: ButtonGroup
var _current_tab: Tab: set = _set_current_tab
var _selected_encounter_data: EncounterData: set = _set_selected_encounter_data

func init(data: Dictionary) -> void:
	if data.get("encounter_data") != null:
		_selected_encounter_data = data["encounter_data"]
	
	PreparationRegistry.current.init()
	
	main_menu_button.button_up.connect(_go_to_main_menu)
	start_button.button_up.connect(_go_to_gameplay)
	
	_encounter_summary_group = ButtonGroup.new()
	
	for encounter_type: StringName in RegistryKeys.Encounters.LIST:
		var encounter_data: EncounterData = PreparationRegistry.current.get_encounter_data(encounter_type)
		
		var encounter_summary_node: EncounterSummary = encounter_summary_scene.instantiate()
		encounter_summary_container.add_child(encounter_summary_node)
		encounter_summary_node.init(
			encounter_data,
			_set_selected_encounter_data.bind(encounter_data),
			_encounter_summary_group
		)
		
		if encounter_data == _selected_encounter_data:
			encounter_summary_node.set_selected()
	
	tab_bar.clear_tabs()
	for i in tab_container.get_tab_count():
		tab_bar.add_tab(tab_container.get_tab_title(i))
	
	# TODO: consider prefixing if multiple screens use this name
	if data.get("current_tab") != null:
		_current_tab = data["current_tab"]
	else:
		_current_tab = Tab.LEVEL_SELECT
	
	tab_bar.current_tab = _current_tab
	tab_bar.tab_changed.connect(_set_current_tab)

func _exit_tree() -> void:
	if main_menu_button.button_up.is_connected(_go_to_main_menu):
		main_menu_button.button_up.disconnect(_go_to_main_menu)
	
	if tab_bar.tab_changed.is_connected(_set_current_tab):
		tab_bar.tab_changed.disconnect(_set_current_tab)
	
	if start_button.button_up.is_connected(_go_to_gameplay):
		start_button.button_up.disconnect(_go_to_gameplay)

func _go_to_main_menu() -> void:
	if main_menu_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _set_current_tab(tab: Tab) -> void:
	_current_tab = tab
	tab_container.current_tab = _current_tab

func _set_selected_encounter_data(encounter_data: EncounterData) -> void:
	if encounter_data == _selected_encounter_data:
		return
	
	encounter_select_prompt_label.visible = false
	start_button.disabled = false
	
	_selected_encounter_data = encounter_data
	selected_encounter_label.text = "Level: %s" % _selected_encounter_data.name
	
	var encounter: EncounterViewData = PreparationRegistry.current.get_encounter_view_data(encounter_data)
	if not encounter:
			push_warning("%s: Encounter type '%s' not recognized" % [name, encounter_data.type])
	
	encounter_details.init(encounter)

func _go_to_gameplay() -> void:
	if start_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN, {
			"encounter_data": _selected_encounter_data
		})
