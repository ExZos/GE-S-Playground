extends MarginContainer

# TODO: set selected index to next empty, stay otherwise
class_name SkillTrayPreview

signal button_up()
signal skill_set(index: int, skill_data: SkillData)
signal skill_unset(index: int)

@onready var preview_container: HBoxContainer = $MarginContainer/PreviewContainer
@onready var button: Button = $Button

@export var skill_slot_preview_scene: PackedScene
@export var with_button: bool = false

@export_group("Button Padding", "button_padding_")
@export var button_padding_left: int = 4
@export var button_padding_top: int = 4
@export var button_padding_right: int = 4
@export var button_padding_bottom: int = 4

var _skill_slot_preview_group: ButtonGroup
var _selected_index: int

func _ready() -> void:
	button.visible = with_button
	if button.visible:
		var margin_container: MarginContainer = $MarginContainer
		margin_container.add_theme_constant_override("margin_left", button_padding_left)
		margin_container.add_theme_constant_override("margin_top", button_padding_top)
		margin_container.add_theme_constant_override("margin_right", button_padding_right)
		margin_container.add_theme_constant_override("margin_bottom", button_padding_bottom)
	
	button.button_up.connect(_button_up)
	
	_selected_index = 0

func init(skill_data_dict: Dictionary[int, SkillData]) -> void:
	_skill_slot_preview_group = ButtonGroup.new()
	
	for i in range(InputConstants.BitList.SKILLS.size()):
		var skill_slot_preview: SkillSlotPreview = skill_slot_preview_scene.instantiate()
		preview_container.add_child(skill_slot_preview)
		
		var skill_data: SkillData = skill_data_dict.get(i, null)
		skill_slot_preview.init(
			skill_data,
			InputDisplayUtils.get_key_text_from_skill_index(name, i),
			_skill_slot_preview_group
		)
		
		if skill_data:
			skill_set.emit(i, skill_data_dict[i])
		
		skill_slot_preview.selected.connect(_skill_slot_preview_selected.bind(skill_slot_preview))
	
	# TODO: set first empty, then first if no empty
	set_selected_index(0)

func set_selected_index(index: int) -> void:
	var skill_slot_preview: SkillSlotPreview = preview_container.get_child(index)
	skill_slot_preview.set_pressed(true)
	
	_selected_index = index

func set_selected_skill_slot_preview(skill_data: SkillData) -> void:
	var skill_slot_preview: SkillSlotPreview = preview_container.get_child(_selected_index)
	skill_slot_preview.set_skill_data(skill_data)
	
	skill_set.emit(_selected_index, skill_data)

func set_show_button(show_button: bool) -> void:
	if with_button:
		button.visible = show_button

func _skill_slot_preview_selected(skill_slot_preview: SkillSlotPreview) -> void:
	var new_selected_index: int = skill_slot_preview.get_index()
	
	if new_selected_index == _selected_index and not skill_slot_preview.disabled:
		skill_slot_preview.set_skill_data(null)
		
		skill_unset.emit(_selected_index)
	else:
		skill_slot_preview.set_pressed(true)
		
		_selected_index = new_selected_index

func _button_up() -> void:
	if button.is_hovered():
		button_up.emit()
