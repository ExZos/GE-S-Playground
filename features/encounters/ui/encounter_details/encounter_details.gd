extends PanelContainer

class_name EncounterDetails

@onready var name_label: Label = $VBoxContainer/Name
@onready var scroll_container: ScrollContainer = $VBoxContainer/ScrollContainer
@onready var wave_details_container: VBoxContainer = $VBoxContainer/ScrollContainer/VBoxContainer/WaveDetailsContainer
@onready var total_title_label: Label = $VBoxContainer/ScrollContainer/VBoxContainer/TotalContainer/TotalTitle
@onready var total_description_label: Label = $VBoxContainer/ScrollContainer/VBoxContainer/TotalContainer/TotalDescription

@export var wave_details_scene: PackedScene

func _ready() -> void:
	total_title_label.visible = false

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
	
	var totals: String = ""
	for enemy_count: EnemyCountViewData in encounter.enemy_counts:
		totals += "%dx %s\n" % [enemy_count.count, enemy_count.data.name]
	
	total_title_label.visible = true
	total_description_label.text = totals.rstrip("\n")
	
	scroll_container.scroll_vertical = 0
