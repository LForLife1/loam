extends Node2D

signal clicked(stone: Node2D)

@onready var click_area: Area2D = $ClickArea
@onready var border: Node2D = $Border

var is_selected: bool = false

var item_title: String = "Untitled"
var item_notes: String = ""

func _ready() -> void:
	click_area.input_pickable = false
	border.visible = false

func enable_clicking() -> void:
	click_area.input_pickable = true

func set_selected(selected: bool) -> void:
	is_selected = selected
	border.visible = is_selected

func _on_click_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
		get_viewport().set_input_as_handled()
