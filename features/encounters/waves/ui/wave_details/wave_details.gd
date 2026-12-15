extends MarginContainer

# TODO: use FoldableContainer
# TODO: more enemy info -> use an EnemyDetails component instead
class_name WaveDetails

@onready var wave_number_label: Label = $VBoxContainer/WaveNumber
@onready var description_label: Label = $VBoxContainer/Description

func init(wave: WaveViewData, wave_number: int) -> void:
	wave_number_label.text = "Wave %d" % wave_number
	
	var description: String = ""
	for enemy_count: EnemyCountViewData in wave.enemy_counts:
		description += "%dx %s\n" % [enemy_count.count, enemy_count.data.name]
	
	description_label.text = description
