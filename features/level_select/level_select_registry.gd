extends Node

class_name LevelSelectRegistry

@export var encounter_registry: EncounterRegistry

static var current: LevelSelectRegistry

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null

func init() -> void:
	encounter_registry.init()

func get_encounter_data(type: StringName) -> EncounterData:
	return encounter_registry.get_data(type)
