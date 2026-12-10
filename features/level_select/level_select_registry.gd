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

#func get_encounter_data(type: StringName) -> EncounterData:
	#return encounter_registry.get_data(type)
#
#func get_wave_data(type: StringName) -> WaveData:
	#return wave_registry.get_data(type)
#
#func get_enemy_data(type: StringName) -> EnemyData:
	#return enemy_registry.get_data(type)

func get_encounter_view_data(encounter_type: StringName) -> EncounterViewData:
	var encounter_data: EncounterData = encounter_registry.get_data(encounter_type)
	# TODO: handle not found
	
	var wave_view_data_arr: Array[WaveViewData] = []

	for wave_type: StringName in encounter_data.waves:
		var wave_data: WaveData = wave_registry.get_data(wave_type)
		# TODO: handle not found
		
		var enemy_view_data_arr: Array[EnemyViewData] = []
		
		for enemy_type: StringName in wave_data.enemies:
			var enemy_data: EnemyData = enemy_registry.get_data(enemy_type)
			enemy_view_data_arr.append(EnemyViewData.new(enemy_data))
		
		wave_view_data_arr.append(WaveViewData.new(wave_data, enemy_view_data_arr))
	
	return EncounterViewData.new(encounter_data, wave_view_data_arr)
