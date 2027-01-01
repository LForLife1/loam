extends Node2D

@export var flower_scene: PackedScene = preload("res://flower.tscn")
@export var ground_y: float = 180.0  # adjust to match where your dirt line sits

@onready var sky: ColorRect = $Sky
@onready var ground: ColorRect = $Ground
@onready var camera: Camera2D = $Camera2D
@onready var dirt1: ColorRect = $Dirt1
@onready var dirt2: ColorRect = $Dirt2


const SKY_Y := 240.0
const DIRT1_Y := 400.0
const DIRT2_Y := 670.0
var world_width: float = 640.0

var selected_flower: Node2D = null

var is_placing: bool = false
var preview_flower: Node2D = null

func _ready() -> void:
	_update_world_bounds()

func _update_world_bounds() -> void:
	sky.size.x = world_width
	ground.size.x = world_width
	camera.limit_right = int(world_width)

func _on_plant_button_pressed() -> void:
	if is_placing:
		_cancel_placing()
		return
	
	is_placing = true
	preview_flower = flower_scene.instantiate()
	preview_flower.modulate.a = 0.5  # semi-transparent ghost preview
	add_child(preview_flower)

func _process(_delta: float) -> void:
	if is_placing and preview_flower:
		var mouse_pos := get_global_mouse_position()
		preview_flower.global_position = Vector2(mouse_pos.x - 20, ground_y)

func _unhandled_input(event: InputEvent) -> void:
	if not is_placing:
		return
		
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_place_flower()
			get_viewport().set_input_as_handled()  # stops camera drag from triggering
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_cancel_placing()
			get_viewport().set_input_as_handled()

func _place_flower() -> void:
	preview_flower.modulate = Color(1.0, 1.0, 1.0, 1.0)
	preview_flower.enable_clicking()
	preview_flower.clicked.connect(_on_flower_clicked)
	print("Is clicked connected? ", preview_flower.clicked.is_connected(_on_flower_clicked))
	preview_flower = null
	is_placing = false
	print("Flower placed!")
	
func _on_flower_clicked(flower: Node2D) -> void:
	print("Flower clicked!")
	# Ignore selecting existing flowers if you're currently planting a new one
	if is_placing:
		return

	# Turn off the glow on the previously selected flower
	if selected_flower and selected_flower != flower:
		selected_flower.set_selected(false)

	# Toggle selection on the clicked flower
	if selected_flower == flower:
		selected_flower.set_selected(false)
		selected_flower = null
	else:
		selected_flower = flower
		selected_flower.set_selected(true)

func _cancel_placing() -> void:
	if preview_flower:
		preview_flower.queue_free()
		preview_flower = null
	is_placing = false
	
func _on_sky_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_equal_approx(camera.position.y, SKY_Y):
			return
		sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dirt2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dirt1.mouse_filter = Control.MOUSE_FILTER_STOP
		camera.pan_to_y(SKY_Y)

func _on_dirt_1_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_equal_approx(camera.position.y, DIRT1_Y):
			return
		dirt1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sky.mouse_filter = Control.MOUSE_FILTER_STOP
		dirt2.mouse_filter = Control.MOUSE_FILTER_STOP
		camera.pan_to_y(DIRT1_Y)

func _on_dirt_2_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_equal_approx(camera.position.y, DIRT2_Y):
			return
		dirt1.mouse_filter = Control.MOUSE_FILTER_STOP
		sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dirt2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		camera.pan_to_y(DIRT2_Y)

func _on_button_pressed() -> void:
	_on_plant_button_pressed()
