extends Node2D

@onready var sky: ColorRect = $Sky
@onready var ground: ColorRect = $Ground
@onready var camera: Camera2D = $Camera2D
@onready var dirt1: ColorRect = $Dirt1  # match your exact node name/path

const DIRT1_Y := 420.0

var world_width: float = 640.0  # starts at 1 screen wide (640x360)

func _on_dirt_1_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Ignore if we're already at y = 240
		if is_equal_approx(camera.position.y, DIRT1_Y):
			return
			
		# Stop dirt1 from blocking future drags once we move down to it
		dirt1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camera.pan_to_y(DIRT1_Y)
