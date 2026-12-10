extends MarginContainer

# TODO: total enemy count, disregarding waves
class_name EncounterDetails

@onready var name_label: Label = $Name
@onready var scroll_container: ScrollContainer = $ScrollContainer
@onready var wave_details_container: VBoxContainer = $ScrollContainer/WaveDetailsContainer
@onready var wave_description_label: Label = $ScrollContainer/WaveDetailsContainer/WaveDescription

@export var wave_details_scene: PackedScene

func init(encounter: EncounterViewData) -> void:
	name_label.text = encounter.data.name
	
	for child_node: Node in wave_details_container.get_children():
		child_node.queue_free()
	
	var wave_count: int = 1
	for wave: WaveViewData in encounter.waves:
		var wave_details_node: WaveDetails = wave_details_scene.instantiate()
		
		wave_details_container.add_child(wave_details_node)
		wave_details_node.init(wave, wave_count)
		
		wave_count += 1
	
	scroll_container.scroll_vertical = 0
