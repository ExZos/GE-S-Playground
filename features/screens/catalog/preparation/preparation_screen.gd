# TODO: drag and drop swapping of skill order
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
@onready var skill_tray_preview: SkillTrayPreview = $VBoxContainer/Footer/SkillTrayPreview
@onready var start_button: Button = $VBoxContainer/Footer/StartButton

@onready var encounter_card_container: VBoxContainer = $VBoxContainer/TabContainer/LevelSelect/EncounterCardScroll/EncounterCardContainer
@onready var encounter_details: EncounterDetails = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails
@onready var encounter_select_prompt_label: Label = $VBoxContainer/TabContainer/LevelSelect/EncounterDetails/EncounterSelectPrompt

@onready var skill_card_container: HFlowContainer = $VBoxContainer/TabContainer/SkillSelect/SkillCardScroll/SkillCardContainer

@export var encounter_card_scene: PackedScene
@export var skill_card_scene: PackedScene
@export var player_data: PlayerData

var _current_tab: Tab: set = _set_current_tab

var _encounter_card_group: ButtonGroup
var _selected_encounter_data: EncounterData: set = _set_selected_encounter_data

var _current_player_data: PlayerData

func init(data: Dictionary) -> void:
	PreparationRegistry.current.init()
	
	if data.get("encounter_data") != null:
		_selected_encounter_data = data["encounter_data"]
	
	if data.get("player_data") != null: _current_player_data = data["player_data"]
	else: _current_player_data = player_data.duplicate(true)
	
	var skill_data_dict: Dictionary[int, SkillData] = {}
	for i: int in _current_player_data.skill_types:
		var skill_type: StringName = _current_player_data.skill_types[i]
		
		var skill_data: SkillData = PreparationRegistry.current.get_skill_data(skill_type)
		if not skill_data:
			push_warning("%s: Skill type '%s' not recognized" % [name, skill_type])
		
		skill_data_dict[i] = skill_data
		
	skill_tray_preview.init(skill_data_dict)
	
	main_menu_button.button_up.connect(_go_to_main_menu)
	start_button.button_up.connect(_go_to_gameplay)
	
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
	
	skill_tray_preview.button_up.connect(func(): tab_bar.current_tab = Tab.SKILL_SELECT)
	skill_tray_preview.skill_set.connect(_set_selected_skill_type)
	skill_tray_preview.skill_unset.connect(_unset_skill_type_at_index)

func _go_to_main_menu() -> void:
	if main_menu_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _set_current_tab(tab: Tab) -> void:
	_current_tab = tab
	tab_container.current_tab = _current_tab
	
	if tab == Tab.LEVEL_SELECT:
		skill_tray_preview.set_show_button(true)
		
		if encounter_card_container.get_child_count() != 0:
			return
		
		# Load encounter_cards
		_encounter_card_group = ButtonGroup.new()
		for encounter_type: StringName in RegistryKeys.Encounters.LIST:
			var encounter_data: EncounterData = PreparationRegistry.current.get_encounter_data(encounter_type)
			if not encounter_data:
				push_warning("%s: Encounter type '%s' not recognized" % [name, encounter_type])
			
			var encounter_card: EncounterCard = encounter_card_scene.instantiate()
			encounter_card_container.add_child(encounter_card)
			encounter_card.init(
				encounter_data,
				_encounter_card_group
			)
			
			encounter_card.selected.connect(_set_selected_encounter_data.bind(encounter_data))
			
			if encounter_data == _selected_encounter_data:
				encounter_card.set_pressed(true)
	elif tab == Tab.SKILL_SELECT:
		skill_tray_preview.set_show_button(false)
		
		if skill_card_container.get_child_count() != 0:
			return
		
		# Load skill_cards
		for skill_type: StringName in RegistryKeys.Skills.LIST:
			var skill_data: SkillData = PreparationRegistry.current.get_skill_data(skill_type)
			if not skill_data:
				push_warning("%s: Skill type '%s' not recognized" % [name, skill_type])
			
			var skill_card: SkillCard = skill_card_scene.instantiate()
			skill_card_container.add_child(skill_card)
			skill_card.init(
				skill_data,
				null
			)
			
			skill_card.selected.connect(_set_selected_skill_slot_preview.bind(skill_data))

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

func _set_selected_skill_slot_preview(skill_data: SkillData) -> void:
	skill_tray_preview.set_selected_skill_slot_preview(skill_data)

func _set_selected_skill_type(index: int, skill_data: SkillData) -> void:
	_current_player_data.skill_types[index] = skill_data.type

func _unset_skill_type_at_index(index: int) -> void:
	_current_player_data.skill_types.erase(index)

func _go_to_gameplay() -> void:
	_current_player_data.skill_types.sort()
	
	if start_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN, {
			"encounter_data": _selected_encounter_data,
			"player_data": _current_player_data
		})
