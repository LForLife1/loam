extends Camera2D

var _dragging: bool = false
var _is_panning_y: bool = false

func _unhandled_input(event: InputEvent) -> void:
	# Optional: prevent horizontal dragging mid-transition
	if _is_panning_y:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		position.x -= event.relative.x / zoom.x
		var half_view := (get_viewport_rect().size / zoom) * 0.5
		position.x = clamp(position.x, limit_left + half_view.x, limit_right - half_view.x)

func pan_to_y(target_y: float, duration: float = 0.8) -> void:
	_dragging = false
	_is_panning_y = true

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", target_y, duration)
	tween.finished.connect(func(): _is_panning_y = false)
	
