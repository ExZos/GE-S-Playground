@tool
extends RegistryData

class_name SkillData

@export_group("Configuration")
@export var features: Array[SkillFeature]

var name: String

func _get_type_hint_string() -> String:
	return ",".join(RegistryKeys.Skills.LIST)

func _set_type(value: StringName) -> void:
	super(value)
	
	name = type.replace("_", " ").capitalize()
