extends MarginContainer

# TODO: standard size w placeholder icon
class_name SkillCard

signal selected()

@onready var button: Button = $Button
@onready var name_label: Label = $MarginContainer/HBoxContainer/Name

func _ready() -> void:
	button.button_up.connect(_button_up)

func _exit_tree() -> void:
	if button.button_up.is_connected(_button_up):
		button.button_up.disconnect(_button_up)

func init(skill_data: SkillData, button_group: ButtonGroup) -> void:
	name_label.text = skill_data.name
	button.button_group = button_group

func _button_up() -> void:
	if button.is_hovered():
		selected.emit()
