extends HBoxContainer

class_name SkillTrayPreview

signal skill_added(skill_data: SkillData)
signal skill_removed(index: int)

@export var skill_slot_preview_scene: PackedScene

func add_skill_slot_preview(skill_data: SkillData, button_group: ButtonGroup) -> void:
	if get_child_count() >= InputConstants.BitList.SKILLS.size():
		return
	
	var skill_slot_preview: SkillSlotPreview = skill_slot_preview_scene.instantiate()
	add_child(skill_slot_preview)
	
	skill_slot_preview.init(
		skill_data,
		InputDisplayUtils.get_key_text_from_skill_index(name, get_child_count() - 1),
		button_group
	)
	
	skill_slot_preview.selected.connect(remove_skill_slot_preview.bind(skill_slot_preview))
	
	skill_added.emit(skill_data)

func remove_skill_slot_preview(skill_slot_preview: SkillSlotPreview) -> void:
	var skill_data_index: int = skill_slot_preview.get_index()
	
	for i in range(skill_data_index, get_child_count()):
		var current_skill_slot_preview: SkillSlotPreview = get_child(i)
		current_skill_slot_preview.set_key(InputDisplayUtils.get_key_text_from_skill_index(name, i - 1))
	
	skill_slot_preview.queue_free()
	
	skill_removed.emit(skill_data_index)
