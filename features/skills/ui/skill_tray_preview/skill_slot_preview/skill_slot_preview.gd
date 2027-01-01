extends VBoxContainer

# TODO: use icons instead of text
class_name SkillSlotPreview

signal selected()

@onready var button: Button = $MarginContainer/Button
@onready var key_label: Label = $Key

var disabled: bool

func _ready() -> void:
	button.button_up.connect(_button_up)

func init(skill_data: SkillData, key: String, button_group: ButtonGroup) -> void:
	set_skill_data(skill_data)
	set_key(key)
	
	button.button_group = button_group
	
	disabled = false

func set_skill_data(skill_data: SkillData) -> void:
	if skill_data: 
		button.text = skill_data.name.left(3).to_lower()
		disabled = false
	else:
		button.text = '-'
		disabled = true

func set_key(key: String) -> void:
	key_label.text = key

func set_pressed(pressed: bool) -> void:
	button.button_pressed = pressed

func _button_up() -> void:
	if button.is_hovered():
		selected.emit()
