extends MarginContainer

# TODO: enemy count rather than listing same enemy multiple times (EnemyViewData with count)
# TODO: more enemy info -> use an EnemyDetails component instead
class_name WaveDetails

@onready var description_label: Label = $Description

func init(wave: WaveViewData, wave_number: int) -> void:
	var description: String = "Wave %d\n" % wave_number
		
	for enemy: EnemyViewData in wave.enemies:
		description += "%s\n" % enemy.data.name
	
	description_label.text = description
