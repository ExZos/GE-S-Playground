extends MarginContainer

class_name EncounterCard

signal selected()

@onready var button: Button = $Button
@onready var name_label: Label = $MarginContainer/HBoxContainer/Name
@onready var wave_count_label: Label = $MarginContainer/HBoxContainer/WaveCount

func _ready() -> void:
	button.button_up.connect(_button_up)

func _exit_tree() -> void:
	if button.button_up.is_connected(_button_up):
		button.button_up.disconnect(_button_up)

func init(encounter_data: EncounterData, button_group: ButtonGroup) -> void:
	name_label.text = encounter_data.name
	wave_count_label.text = "(x%d)" % encounter_data.waves.size()
	button.button_group = button_group

func set_pressed(pressed: bool) -> void:
	button.button_pressed = pressed

func _button_up() -> void:
	if button.is_hovered():
		selected.emit()
