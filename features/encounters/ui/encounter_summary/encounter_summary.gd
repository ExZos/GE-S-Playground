extends Control

# TODO: link to a callback on button up
class_name EncounterSummary

@onready var name_label: Label = $Label

func init(encounter_name: String) -> void:
	name_label.text = encounter_name
