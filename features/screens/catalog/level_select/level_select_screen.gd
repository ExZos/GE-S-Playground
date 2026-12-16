# TODO: consider looking up registry for encounter view data with encounter data instead of encounter type
# TODO: combine with player loadout into something like PreparationScreen
# TODO: consider replacing encounter_summary with encounter_summaries
# TODO: consider making Registries store String path params (with a getter) instead of a PackedScene
# TODO: eventually include ArenaData too
# TODO: eventually make this a gameplay environment rather than a menu
extends Control

@onready var back_button: Button = $VBoxContainer/Header/BackButton
@onready var selected_encounter_label: Label = $VBoxContainer/Footer/SelectedEncounter
@onready var encounter_summary_container: VBoxContainer = $VBoxContainer/HBoxContainer/EncounterSummaryScroll/EncounterSummaryContainer
@onready var encounter_details: EncounterDetails = $VBoxContainer/HBoxContainer/EncounterDetails
@onready var encounter_select_prompt_label: Label = $VBoxContainer/HBoxContainer/EncounterDetails/EncounterSelectPrompt
@onready var start_button: Button = $VBoxContainer/Footer/StartButton

@export var encounter_summary_scene: PackedScene

var _encounter_summary_group: ButtonGroup
var _selected_encounter_data: EncounterData

func init(data: Dictionary) -> void:
	if data.get("encounter_data") != null:
		_set_selected_encounter(data["encounter_data"])
	
	LevelSelectRegistry.current.init()
	
	back_button.button_up.connect(_go_to_main_menu)
	start_button.button_up.connect(_go_to_gameplay)
	
	_encounter_summary_group = ButtonGroup.new()
	
	for encounter_type: StringName in RegistryKeys.Encounters.LIST:
		var encounter_data: EncounterData = LevelSelectRegistry.current.get_encounter_data(encounter_type)
		
		var encounter_summary_node: EncounterSummary = encounter_summary_scene.instantiate()
		encounter_summary_container.add_child(encounter_summary_node)
		encounter_summary_node.init(
			encounter_data,
			_set_selected_encounter.bind(encounter_data),
			_encounter_summary_group
		)
		
		if encounter_data == _selected_encounter_data:
			encounter_summary_node.set_selected()

func _exit_tree() -> void:
	if back_button.button_up.is_connected(_go_to_main_menu):
		back_button.button_up.disconnect(_go_to_main_menu)
	
	if start_button.button_up.is_connected(_go_to_gameplay):
		start_button.button_up.disconnect(_go_to_gameplay)

func _go_to_main_menu() -> void:
	if back_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _set_selected_encounter(encounter_data: EncounterData) -> void:
	if encounter_data == _selected_encounter_data:
		return
	
	encounter_select_prompt_label.visible = false
	start_button.disabled = false
	
	_selected_encounter_data = encounter_data
	selected_encounter_label.text = "Level: %s" % _selected_encounter_data.name
	
	var encounter: EncounterViewData = LevelSelectRegistry.current.get_encounter_view_data(encounter_data.type)
	if not encounter:
			push_warning("%s: Encounter type '%s' not recognized" % [name, encounter_data.type])
	
	encounter_details.init(encounter)

func _go_to_gameplay() -> void:
	if start_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN, {
			"encounter_data": _selected_encounter_data
		})
