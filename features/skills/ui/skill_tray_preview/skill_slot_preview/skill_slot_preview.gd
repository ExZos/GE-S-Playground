extends VBoxContainer

class_name SkillSlotPreview

signal selected

@onready var button: Button = $MarginContainer/Button
@onready var name_label: Label = $MarginContainer/MarginContainer/HBoxContainer/Name
@onready var key_label: Label = $Key

func _ready() -> void:
	button.button_up.connect(_button_up)

func _exit_tree() -> void:
	if button.button_up.is_connected(_button_up):
		button.button_up.disconnect(_button_up)

func init(skill_data: SkillData, key: String, button_group: ButtonGroup) -> void:
	name_label.text = skill_data.name
	key_label.text = key
	button.button_group = button_group

func set_key(key: String) -> void:
	key_label.text = key

func _button_up() -> void:
	if button.is_hovered():
		selected.emit()
