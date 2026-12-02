@tool
extends ResourceRegistry

class_name EncounterRegistry

const SCAN_PATH = RegistryConfig.Paths.ENCOUNTERS_CATALOG

func _validate_property(property: Dictionary) -> void:
	if property.name == "preload_types":
		property.hint = PROPERTY_HINT_ARRAY_TYPE
		property.hint_string = "%d/%d:%s" % [TYPE_STRING_NAME, PROPERTY_HINT_ENUM, ",".join(RegistryKeys.Encounters.LIST)]

func _get_scan_path() -> String:
	return SCAN_PATH

func get_data(type: StringName) -> EncounterData:
	return _get_generic_data(type)
