extends Camera2D

@export var min_x: float = 320.0   # half of viewport width (640 / 2)
@export var max_x: float = 1680.0  # world width (2000) - half viewport (320)

var _dragging: bool = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		# Subtract relative.x so dragging right pulls the world right (moves camera left)
		position.x -= event.relative.x / zoom.x
		position.x = clamp(position.x, min_x, max_x)
