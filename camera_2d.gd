extends Camera2D

@export var min_x: float = 320.0   # half viewport width (640 / 2)
@export var max_x: float = 1680.0  # world width - half viewport
@export var min_y: float = 180.0   # half viewport height (360 / 2)
@export var max_y: float = 720.0   # subterranean depth - half viewport

var _dragging: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		position -= event.relative / zoom
		position.x = clamp(position.x, min_x, max_x)
		position.y = clamp(position.y, min_y, max_y)
