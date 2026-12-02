extends Node

@export var screen_registry: ScreenRegistry
@export var encounter_registry: EncounterRegistry

func init() -> void:
	screen_registry.init()
	encounter_registry.init()

func get_screen_scene(type: StringName) -> PackedScene:
	return screen_registry.get_scene(type)

func get_encounter_data(type: StringName) -> EncounterData:
	return encounter_registry.get_data(type)
