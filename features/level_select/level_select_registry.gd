extends Node

class_name LevelSelectRegistry

@export var encounter_registry: EncounterRegistry
@export var wave_registry: WaveRegistry
@export var enemy_registry: EnemyRegistry

static var current: LevelSelectRegistry

func _enter_tree() -> void:
	current = self

func _exit_tree() -> void:
	if current == self:
		current = null

func init() -> void:
	encounter_registry.init()
	wave_registry.init()
	enemy_registry.init()

func get_encounter_data(encounter_type: StringName) -> EncounterData:
	return encounter_registry.get_data(encounter_type)

func get_encounter_view_data(encounter_type: StringName) -> EncounterViewData:
	var encounter_data: EncounterData = encounter_registry.get_data(encounter_type)
	if not encounter_data:
		push_warning("%s: Encounter type '%s' not recognized" % [name, encounter_type])
	
	var wave_view_data_arr: Array[WaveViewData] = []
	
	for wave_type: StringName in encounter_data.waves:
		var wave_data: WaveData = wave_registry.get_data(wave_type)
		if not wave_data:
			push_warning("%s: Wave type '%s' not recognized" % [name, wave_type])
		
		var enemy_type_count: Dictionary[StringName, int] = {}
		for enemy_type: StringName in wave_data.enemies:
			enemy_type_count[enemy_type] = enemy_type_count.get(enemy_type, 0) + 1
		
		var enemy_count_view_data_arr: Array[EnemyCountViewData] = []
		for enemy_type: StringName in enemy_type_count:
			var enemy_data: EnemyData = enemy_registry.get_data(enemy_type)
			enemy_count_view_data_arr.append(EnemyCountViewData.new(enemy_data, enemy_type_count[enemy_type]))
		
		wave_view_data_arr.append(WaveViewData.new(wave_data, enemy_count_view_data_arr))
	
	return EncounterViewData.new(encounter_data, wave_view_data_arr)
