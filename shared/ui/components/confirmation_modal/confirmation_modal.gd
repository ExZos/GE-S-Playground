extends Control

class_name ConfirmationModal

@onready var overlay: ColorRect = $Overlay
@onready var title_label: Label = $PanelContainer/VBoxContainer/Title
@onready var cancel_button: Button = $PanelContainer/VBoxContainer/HBoxContainer/CancelButton
@onready var confirm_button: Button = $PanelContainer/VBoxContainer/HBoxContainer/ConfirmButton

@export var title_text: String = "Are you sure?"
@export var cancel_text: String = "Cancel"
@export var confirm_text: String = "Confirm"

@export var cancel_button_type_variation: StringName = &"FlatButton"
@export var confirm_button_type_variation: StringName = &""

var confirm_callback: Callable

func _ready() -> void:
	hide()
	
	title_label.text = title_text
	cancel_button.text = cancel_text
	confirm_button.text = confirm_text
	
	overlay.gui_input.connect(_on_overlay_gui_input)
	cancel_button.button_up.connect(_cancel)
	confirm_button.button_up.connect(_confirm)
	
	cancel_button.theme_type_variation = cancel_button_type_variation
	confirm_button.theme_type_variation = confirm_button_type_variation
	
	var max_button_size: Vector2 = cancel_button.get_minimum_size().max(confirm_button.get_minimum_size())
	cancel_button.custom_minimum_size = max_button_size
	confirm_button.custom_minimum_size = max_button_size

func _exit_tree() -> void:
	if overlay.gui_input.is_connected(_on_overlay_gui_input):
		overlay.gui_input.disconnect(_on_overlay_gui_input)
	
	if cancel_button.button_up.is_connected(_cancel):
		cancel_button.button_up.disconnect(_cancel)
	
	if confirm_button.button_up.is_connected(_confirm):
		confirm_button.button_up.disconnect(_confirm)

func init(_confirm_callback: Callable) -> void:
	confirm_callback = _confirm_callback

func _on_overlay_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		hide()

func _cancel() -> void:
	if cancel_button.is_hovered():
		hide()

func _confirm() -> void:
	if confirm_button.is_hovered():
		hide()
		
		if confirm_callback.is_valid():
			confirm_callback.call()
