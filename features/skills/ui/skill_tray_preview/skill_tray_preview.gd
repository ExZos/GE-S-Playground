extends MarginContainer

class_name SkillTrayPreview

signal button_up()
signal skill_added(skill_data: SkillData)
signal skill_removed(index: int)

@onready var preview_container: HBoxContainer = $MarginContainer/PreviewContainer
@onready var button: Button = $Button

@export var skill_slot_preview_scene: PackedScene
@export var with_button: bool = false

@export_group("Button Padding", "button_padding_")
@export var button_padding_left: int = 4
@export var button_padding_top: int = 4
@export var button_padding_right: int = 4
@export var button_padding_bottom: int = 4

func _ready() -> void:
	button.visible = with_button
	if button.visible:
		var margin_container: MarginContainer = $MarginContainer
		margin_container.add_theme_constant_override("margin_left", button_padding_left)
		margin_container.add_theme_constant_override("margin_top", button_padding_top)
		margin_container.add_theme_constant_override("margin_right", button_padding_right)
		margin_container.add_theme_constant_override("margin_bottom", button_padding_bottom)
	
	button.button_up.connect(_button_up)

func add_skill_slot_preview(skill_data: SkillData, button_group: ButtonGroup) -> void:
	if preview_container.get_child_count() >= InputConstants.BitList.SKILLS.size():
		return
	elif preview_container.get_child_count() > 0 and with_button:
		button.visible = true
	
	var skill_slot_preview: SkillSlotPreview = skill_slot_preview_scene.instantiate()
	preview_container.add_child(skill_slot_preview)
	
	skill_slot_preview.init(
		skill_data,
		InputDisplayUtils.get_key_text_from_skill_index(name, preview_container.get_child_count() - 1),
		button_group
	)
	
	skill_slot_preview.selected.connect(remove_skill_slot_preview.bind(skill_slot_preview))
	
	skill_added.emit(skill_data)

func remove_skill_slot_preview(skill_slot_preview: SkillSlotPreview) -> void:
	if preview_container.get_child_count() == 0 and with_button:
		button.visible = false
	
	var skill_data_index: int = skill_slot_preview.get_index()
	
	for i in range(skill_data_index, preview_container.get_child_count()):
		var current_skill_slot_preview: SkillSlotPreview = preview_container.get_child(i)
		current_skill_slot_preview.set_key(InputDisplayUtils.get_key_text_from_skill_index(name, i - 1))
	
	skill_slot_preview.queue_free()
	
	skill_removed.emit(skill_data_index)

func set_show_button(show_button: bool) -> void:
	if show_button:
		button.mouse_filter = Control.MOUSE_FILTER_STOP
		button.flat = false
	else:
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.flat = true

func _button_up() -> void:
	if button.is_hovered():
		button_up.emit()
