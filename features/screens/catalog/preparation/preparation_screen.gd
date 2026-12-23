# TODO: lazy load cards depending on current tab
# TODO: rename encounter_summary to encounter_card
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
@onready var selected_skills_container: HBoxContainer = $VBoxContainer/Footer/SelectedSkillsContainer
@onready var start_button: Button = $VBoxContainer/Footer/StartButton

@onready var encounter_card_container: VBoxContainer = $VBoxContainer/TabContainer/LevelSelect/EncounterCardScroll/EncounterCardContainer
@onready var encounter_details: EncounterDetails = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails
@onready var encounter_select_prompt_label: Label = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails/EncounterSelectPrompt

@onready var skill_card_container: HFlowContainer = $VBoxContainer/TabContainer/SkillSelect/SkillCardScroll/SkillCardContainer

@export var encounter_card_scene: PackedScene
@export var skill_card_scene: PackedScene

var _current_tab: Tab: set = _set_current_tab
var _encounter_card_group: ButtonGroup
var _selected_encounter_data: EncounterData: set = _set_selected_encounter_data
var _selected_skill_data_arr: Array[SkillData]

func init(data: Dictionary) -> void:
	if data.get("encounter_data") != null:
		_selected_encounter_data = data["encounter_data"]
	
	if data.get("skill_data_arr") != null:
		_selected_skill_data_arr = data["skill_data_arr"]
	else:
		_selected_skill_data_arr = []
	
	PreparationRegistry.current.init()
	
	main_menu_button.button_up.connect(_go_to_main_menu)
	start_button.button_up.connect(_go_to_gameplay)
	
	# Load encounter_cards
	_encounter_card_group = ButtonGroup.new()
	for encounter_type: StringName in RegistryKeys.Encounters.LIST:
		var encounter_data: EncounterData = PreparationRegistry.current.get_encounter_data(encounter_type)
		if not encounter_data:
			push_warning("%s: Encounter type '%s' not recognized" % [name, encounter_type])
		
		var encounter_card_node: EncounterCard = encounter_card_scene.instantiate()
		encounter_card_container.add_child(encounter_card_node)
		encounter_card_node.init(
			encounter_data,
			_set_selected_encounter_data.bind(encounter_data),
			_encounter_card_group
		)
		
		if encounter_data == _selected_encounter_data:
			encounter_card_node.set_selected()
	
	# Load skill_cards
	for skill_type: StringName in RegistryKeys.Skills.LIST:
		var skill_data: SkillData = PreparationRegistry.current.get_skill_data(skill_type)
		if not skill_data:
			push_warning("%s: Skill type '%s' not recognized" % [name, skill_type])
		
		var skill_card_node: SkillCard = skill_card_scene.instantiate()
		skill_card_container.add_child(skill_card_node)
		skill_card_node.init(
			skill_data,
			_add_selected_skill_data.bind(skill_data),
			null
		)
		
		# TODO: toggle if in array (coming from another screen)
	
	# Setup TabBar using TabContainer's tabs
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

func _add_selected_skill_data(skill_data: SkillData) -> void:
	if _selected_skill_data_arr.size() >= 3: # TODO: find a way to better determine this number
		return
	
	_selected_skill_data_arr.append(skill_data)
	
	# TODO: use custom component with button_up event for removing
	var label: Label = Label.new()
	selected_skills_container.add_child(label)
	label.text = skill_data.name

func _go_to_gameplay() -> void:
	if start_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN, {
			"encounter_data": _selected_encounter_data
		})
