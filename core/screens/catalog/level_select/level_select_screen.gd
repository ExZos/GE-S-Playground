# TODO: use EncounterData as levels (consider which registry to use: Main or LevelSelect)
# TODO: eventually include ArenaData too
extends Control

@onready var back_button: Button = $VBoxContainer/Header/BackButton
@onready var play_button: Button = $VBoxContainer/Footer/PlayButton

func _ready() -> void:
	back_button.button_up.connect(_go_to_main_menu)
	play_button.button_up.connect(_go_to_gameplay)

func _exit_tree() -> void:
	if back_button.button_up.is_connected(_go_to_main_menu):
		back_button.button_up.disconnect(_go_to_main_menu)
	
	if play_button.button_up.is_connected(_go_to_gameplay):
		play_button.button_up.disconnect(_go_to_gameplay)

func _go_to_main_menu() -> void:
	if back_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.MAIN_MENU_SCREEN)

func _go_to_gameplay() -> void:
	if play_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.GAMEPLAY_SCREEN)
