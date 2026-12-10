# TODO: combine player loadout into something like PreparationScreen
# TODO: consider replacing encounter_summary with encounter_summaries
# TODO: consider making Registries store String path params (with a getter) instead of a PackedScene
# TODO: eventually include ArenaData too
# TODO: eventually make this a gameplay environment rather than a menu
extends Control

@onready var back_button: Button = $VBoxContainer/Header/BackButton
@onready var selected_encounter_label: Label = $VBoxContainer/Footer/SelectedEncounter
@onready var encounter_summary_container: VBoxContainer = $VBoxContainer/HBoxContainer/EncounterSummaryScroll/EncounterSummaryContainer
@onready var encounter_details: EncounterDetails = $VBoxContainer/HBoxContainer/EncounterDetails
@onready var play_button: Button = $VBoxContainer/Footer/PlayButton

@export var encounter_summary_scene: PackedScene

var _encounter_summary_group: ButtonGroup
var _selected_encounter: EncounterViewData

func init(data: Dictionary) -> void:
	if data.get("selected_encounter") != null:
		_selected_encounter = data["selected_encounter"]
		selected_encounter_label.text = _selected_encounter.name
	
	LevelSelectRegistry.current.init()
	
	back_button.button_up.connect(_go_to_main_menu)
	play_button.button_up.connect(_go_to_gameplay)
	
	_encounter_summary_group = ButtonGroup.new()
	
	for encounter_type: StringName in RegistryKeys.Encounters.LIST:
		var encounter: EncounterViewData = LevelSelectRegistry.current.get_encounter_view_data(encounter_type)
		
		var encounter_summary_node: EncounterSummary = encounter_summary_scene.instantiate()
		encounter_summary_container.add_child(encounter_summary_node)
		encounter_summary_node.init(
			encounter.data,
			_set_selected_encounter.bind(encounter),
			_encounter_summary_group
		)
		
		if encounter == _selected_encounter:
			encounter_summary_node.set_selected()

func _exit_tree() -> void:
	if back_button.button_up.is_connected(_go_to_main_menu):
		back_button.button_up.disconnect(_go_to_main_menu)
	
	if play_button.button_up.is_connected(_go_to_gameplay):
		play_button.button_up.disconnect(_go_to_gameplay)

func _go_to_main_menu() -> void:
	if back_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _set_selected_encounter(encounter: EncounterViewData) -> void:
	_selected_encounter = encounter
	
	selected_encounter_label.text = _selected_encounter.data.name
	
	encounter_details.init(_selected_encounter)

func _go_to_gameplay() -> void:
	if play_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN, {
			"encounter_data": _selected_encounter
		})
