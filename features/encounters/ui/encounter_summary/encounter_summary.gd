extends MarginContainer

# TODO: display other relevant encounter data (# of waves, enemies in wave?)
# TODO: consider having encounter data with more detailed wave and enemy data directly
class_name EncounterSummary

@onready var button: Button = $Button
@onready var name_label: Label = $Label

var button_up_callback: Callable

func _ready() -> void:
	button.button_up.connect(_button_up)

func _exit_tree() -> void:
	if button.button_up.is_connected(_button_up):
		button.button_up.disconnect(_button_up)

func init(encounter_data: EncounterData, _button_up_callback: Callable) -> void:
	name_label.text = encounter_data.name
	
	
	button_up_callback = _button_up_callback

func _button_up() -> void:
	if button.is_hovered() and button_up_callback.is_valid():
		button_up_callback.call()
