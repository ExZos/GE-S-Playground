extends RefCounted

class_name EncounterViewData

var data: EncounterData
var waves: Array[WaveViewData]
var enemy_counts: Array[EnemyCountViewData]

func _init(encounter_data: EncounterData, _waves: Array[WaveViewData]):
	data = encounter_data
	waves = _waves
	
	var enemy_type_count: Dictionary[StringName, int] = {}
	var enemy_type_data: Dictionary[StringName, EnemyData] = {}
	for wave: WaveViewData in waves:
		for enemy_count: EnemyCountViewData in wave.enemy_counts:
			enemy_type_count[enemy_count.data.type] = enemy_type_count.get(enemy_count.data.type, 0) + enemy_count.count
			enemy_type_data[enemy_count.data.type] = enemy_count.data
	
	for enemy_type: StringName in enemy_type_count:
		enemy_counts.append(EnemyCountViewData.new(enemy_type_data[enemy_type], enemy_type_count[enemy_type]))
