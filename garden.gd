extends Node2D

@export var flower_scene: PackedScene = preload("res://flower.tscn")
@export var stone_scene: PackedScene = preload("res://stone.tscn")
@export var ground_y: float = 180.0  # adjust to match where your dirt line sits
@export var min_stone_y: float = 370.0  # stones can't go higher (smaller Y) than this

@onready var sky: ColorRect = $Sky
@onready var ground: ColorRect = $Ground
@onready var camera: Camera2D = $Camera2D
@onready var dirt1: ColorRect = $Dirt1
@onready var dirt2: ColorRect = $Dirt2
@onready var plant_button: Button = $CanvasLayer/PlantButton
@onready var stone_button: Button = $CanvasLayer/StoneButton
@onready var info_panel: PanelContainer = $CanvasLayer/InfoPanel
@onready var title_edit: LineEdit = $CanvasLayer/InfoPanel/VBoxContainer/TitleEdit
@onready var notes_edit: TextEdit = $CanvasLayer/InfoPanel/VBoxContainer/NotesEdit

enum Layer { SURFACE, BELOW }
var current_layer: Layer = Layer.SURFACE

const SKY_Y := 240.0
const DIRT1_Y := 400.0
const DIRT2_Y := 670.0
var world_width: float = 640.0

var selected_item: Node2D = null

var is_placing: bool = false
var lock_to_ground: bool = true
var preview_item: Node2D = null

func _ready() -> void:
	_update_world_bounds()
	_update_layer_ui()
	info_panel.visible = false
	title_edit.text_changed.connect(_on_title_changed)
	notes_edit.text_changed.connect(_on_notes_changed)
	# Keep background ColorRects click-through so placed items remain clickable
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dirt2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dirt1.mouse_filter = Control.MOUSE_FILTER_STOP

func _process(_delta: float) -> void:
	if is_placing and preview_item:
		var mouse_pos := get_global_mouse_position()
		if lock_to_ground:
			preview_item.global_position = Vector2(mouse_pos.x, ground_y)
		else:
			var clamped_y := maxf(mouse_pos.y, min_stone_y)
			preview_item.global_position = Vector2(mouse_pos.x, clamped_y)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if is_placing:
			if event.button_index == MOUSE_BUTTON_LEFT:
				_place_item()
				get_viewport().set_input_as_handled()
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				_cancel_placing()
				get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT and selected_item:
			selected_item.set_selected(false)
			selected_item = null
			info_panel.visible = false
			get_viewport().set_input_as_handled()

	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_G and selected_item and selected_item.has_method("set_stage"):
			if selected_item.stage < 3:
				selected_item.set_stage(selected_item.stage + 1)
				get_viewport().set_input_as_handled()

func _update_world_bounds() -> void:
	sky.size.x = world_width
	ground.size.x = world_width
	camera.limit_right = int(world_width)

func _update_layer_ui() -> void:
	plant_button.visible = (current_layer == Layer.SURFACE)
	stone_button.visible = (current_layer == Layer.BELOW)

func _on_plant_button_pressed() -> void:
	if is_placing:
		_cancel_placing()
		return
	_start_placing(flower_scene, true)

func _on_stone_button_pressed() -> void:
	if is_placing:
		_cancel_placing()
		return
	_start_placing(stone_scene, false)

func _start_placing(scene: PackedScene, snap_to_ground: bool) -> void:
	is_placing = true
	lock_to_ground = snap_to_ground
	preview_item = scene.instantiate()
	preview_item.modulate.a = 0.5
	add_child(preview_item)

func _cancel_placing() -> void:
	if preview_item:
		preview_item.queue_free()
		preview_item = null
	is_placing = false

func _place_item() -> void:
	if not lock_to_ground and preview_item.global_position.y < min_stone_y:
		return  # ignore click while above the allowed depth
	preview_item.modulate = Color(1.0, 1.0, 1.0, 1.0)
	preview_item.enable_clicking()
	preview_item.clicked.connect(_on_item_clicked)
	preview_item = null
	is_placing = false

func _on_item_clicked(item: Node2D) -> void:
	if is_placing:
		return

	if selected_item and selected_item != item:
		selected_item.set_selected(false)

	if selected_item == item:
		selected_item.set_selected(false)
		selected_item = null
		info_panel.visible = false
	else:
		selected_item = item
		selected_item.set_selected(true)
		_show_item_info(selected_item)
		
func _show_item_info(item: Node2D) -> void:
	title_edit.text = item.item_title
	notes_edit.text = item.item_notes
	info_panel.visible = true

func _on_sky_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_layer == Layer.SURFACE:
			return
		_cancel_placing()
		current_layer = Layer.SURFACE
		_update_layer_ui()
		camera.pan_to_y(SKY_Y)
		
		sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dirt1.mouse_filter = Control.MOUSE_FILTER_STOP
		dirt2.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_dirt_1_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_layer == Layer.BELOW and is_equal_approx(camera.position.y, DIRT1_Y):
			return
		_cancel_placing()
		current_layer = Layer.BELOW
		_update_layer_ui()
		camera.pan_to_y(DIRT1_Y)
		
		sky.mouse_filter = Control.MOUSE_FILTER_STOP
		dirt1.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dirt2.mouse_filter = Control.MOUSE_FILTER_STOP

func _on_dirt_2_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if is_equal_approx(camera.position.y, DIRT2_Y):
			return
		_cancel_placing()
		current_layer = Layer.BELOW
		_update_layer_ui()
		camera.pan_to_y(DIRT2_Y)
		
		sky.mouse_filter = Control.MOUSE_FILTER_STOP
		dirt1.mouse_filter = Control.MOUSE_FILTER_STOP
		dirt2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
func _on_title_changed(new_text: String) -> void:
	if selected_item:
		selected_item.item_title = new_text

func _on_notes_changed() -> void:
	if selected_item:
		selected_item.item_notes = notes_edit.text
