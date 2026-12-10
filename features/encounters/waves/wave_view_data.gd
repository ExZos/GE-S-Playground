extends RefCounted

class_name WaveViewData

var data: WaveData
var enemies: Array[EnemyViewData]

func _init(wave_data: WaveData, _enemies: Array[EnemyViewData]) -> void:
	data = wave_data
	enemies = _enemies
