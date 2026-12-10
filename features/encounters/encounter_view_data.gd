extends RefCounted

class_name EncounterViewData

var data: EncounterData
var waves: Array[WaveViewData]

func _init(encounter_data: EncounterData, _waves: Array[WaveViewData]):
	data = encounter_data
	waves = _waves
