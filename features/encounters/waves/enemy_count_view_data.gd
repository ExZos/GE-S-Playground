extends EnemyViewData

class_name EnemyCountViewData

var count: int

func _init(enemy_data: EnemyData, _count: int) -> void:
	super(enemy_data)
	
	count = _count
