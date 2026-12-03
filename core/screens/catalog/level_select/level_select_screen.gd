# TODO: somehow pass selected encounter to gameplay scene
# TODO: eventually include ArenaData too
extends Control

@onready var back_button: Button = $VBoxContainer/Header/BackButton
@onready var encounter_summary_container: VBoxContainer = $VBoxContainer/ScrollContainer/EncounterSummaryContainer
@onready var play_button: Button = $VBoxContainer/Footer/PlayButton

@export var encounter_summary_scene: PackedScene

var selected_encounter: EncounterData

func _ready() -> void:
	back_button.button_up.connect(_go_to_main_menu)
	play_button.button_up.connect(_go_to_gameplay)
	
	for encounter_type: StringName in RegistryKeys.Encounters.LIST:
		var encounter_data: EncounterData = MainRegistry.get_encounter_data(encounter_type)
		
		var encounter_summary_node: MarginContainer = encounter_summary_scene.instantiate()
		encounter_summary_container.add_child(encounter_summary_node)
		encounter_summary_node.init(encounter_data, _set_selected_encounter.bind(encounter_data))

func _exit_tree() -> void:
	if back_button.button_up.is_connected(_go_to_main_menu):
		back_button.button_up.disconnect(_go_to_main_menu)
	
	if play_button.button_up.is_connected(_go_to_gameplay):
		play_button.button_up.disconnect(_go_to_gameplay)

func _go_to_main_menu() -> void:
	if back_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _set_selected_encounter(encounter_data: EncounterData) -> void:
	selected_encounter = encounter_data
	print(selected_encounter.type, " : ", selected_encounter.waves)

func _go_to_gameplay() -> void:
	if play_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN)
