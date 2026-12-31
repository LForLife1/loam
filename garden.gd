extends Node2D

@onready var sky: ColorRect = $Sky
@onready var ground: ColorRect = $Ground
@onready var camera: Camera2D = $Camera2D

@export var flower_spacing: float = 120.0
@export var right_padding: float = 320.0  # extra lawn past the last flower

var next_flower_x: float = 180.0
var world_width: float = 640.0  # starts at 1 screen wide (640x360)

func _ready() -> void:
	_update_world_bounds()

func _on_add_flower_button_pressed() -> void:
	_spawn_flower(next_flower_x)
	next_flower_x += flower_spacing
	
	# Widen the garden if the next flower nears or passes the edge
	if next_flower_x + right_padding > world_width:
		world_width = next_flower_x + right_padding
		_update_world_bounds()

func _spawn_flower(x_pos: float) -> void:
	var flower := Node2D.new()
	flower.position = Vector2(x_pos, 180)
	
	var stem := ColorRect.new()
	stem.position = Vector2(-2, -32)
	stem.size = Vector2(4, 32)
	stem.color = Color("#1E3A36")
	stem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var bloom := ColorRect.new()
	bloom.position = Vector2(-8, -42)
	bloom.size = Vector2(16, 16)
	bloom.color = Color("#D9B64E")
	bloom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	flower.add_child(stem)
	flower.add_child(bloom)
	add_child(flower)

func _update_world_bounds() -> void:
	# Stretch placeholder sky & ground to cover the new width
	sky.size.x = world_width
	ground.size.x = world_width
	
	# Update Camera2D limits and your drag clamp
	camera.limit_right = int(world_width)
	camera.max_x = max(320.0, world_width - 320.0)
