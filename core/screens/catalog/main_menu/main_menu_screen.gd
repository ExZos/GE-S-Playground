extends Control

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var settings_button: Button = $VBoxContainer/SettingsButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

@onready var confirmation_modal: ConfirmationModal = $ConfirmationModal

func _ready() -> void:
	play_button.button_up.connect(_go_to_level_select)
	settings_button.button_up.connect(_go_to_settings)
	exit_button.button_up.connect(_exit_game)
	
	confirmation_modal.init(EventBus.exit_game_requested.emit)

func _exit_tree() -> void:
	if play_button.button_up.is_connected(_go_to_level_select):
		play_button.button_up.disconnect(_go_to_level_select)
	
	if settings_button.button_up.is_connected(_go_to_settings):
		settings_button.button_up.disconnect(_go_to_settings)
	
	if exit_button.button_up.is_connected(_exit_game):
		exit_button.button_up.disconnect(_exit_game)

func _go_to_level_select() -> void:
	if play_button.is_hovered():
		EventBus.screen_change_requested.emit(RegistryKeys.Screens.LEVEL_SELECT_SCREEN)

func _go_to_settings() -> void:
	if settings_button.is_hovered():
		print("TODO: go to settings")

func _exit_game() -> void:
	if exit_button.is_hovered():
		confirmation_modal.show()
