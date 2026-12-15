extends RefCounted

class_name WaveViewData

var data: WaveData
var enemy_counts: Array[EnemyCountViewData]

func _init(wave_data: WaveData, _enemy_counts: Array[EnemyCountViewData]) -> void:
	data = wave_data
	enemy_counts = _enemy_counts
