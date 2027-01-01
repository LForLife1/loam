extends Node2D

signal clicked(flower: Node2D)

@onready var click_area: Area2D = $ClickArea
@onready var bloomBorder: ColorRect = $border/budb
@onready var stemBorder: ColorRect = $border/stemb
@onready var bloom: ColorRect = $Node2D/bloom
@onready var core: ColorRect = $Node2D/core
@onready var stem: ColorRect = $Node2D/stem  # change to $Node2D/stem if it's inside Node2D

var is_selected: bool = false

var item_title: String = "Untitled"
var item_notes: String = ""

func _ready() -> void:
	click_area.input_pickable = false
	bloomBorder.visible = false
	stemBorder.visible = false
	_randomize_appearance()

func _randomize_appearance() -> void:
	# 1. Colors
	bloom.color = Color.from_hsv(randf(), 0.65, 0.9)
	core.color = Color.from_hsv(randf_range(0.08, 0.16), randf_range(0.7, 0.95), 0.95)
	stem.color = Color.from_hsv(randf_range(0.28, 0.38), randf_range(0.5, 0.75), randf_range(0.45, 0.7))

	# 2. Stem thickness and height
	var stem_bottom_y := stem.position.y + stem.size.y
	var new_stem_w := randf_range(10.0, 18.0)
	var new_stem_h := randf_range(70.0, 110.0)
	var stem_center_x := stem.position.x + stem.size.x * 0.5

	stem.size = Vector2(new_stem_w, new_stem_h)
	stem.position = Vector2(stem_center_x - new_stem_w * 0.5, stem_bottom_y - new_stem_h)

	# 3. Shift bloom + core to stay on top of the new stem height
	var stem_top_y := stem.position.y
	var bloom_size := randf_range(35.0, 45.0)
	bloom.size = Vector2(bloom_size, bloom_size)
	bloom.position = Vector2(stem_center_x - bloom_size * 0.5, stem_top_y - bloom_size * 0.5)

	var core_size := bloom_size * randf_range(0.35, 0.45)
	core.size = Vector2(core_size, core_size)
	core.position = bloom.position + (bloom.size - core.size) * 0.5

	# 4. Fit borders 1px around stem and bloom
	var border_px := 1.0
	var pad := Vector2(border_px, border_px)

	stemBorder.position = stem.position - pad
	stemBorder.size = stem.size + pad * 2.0

	bloomBorder.position = bloom.position - pad
	bloomBorder.size = bloom.size + pad * 2.0

func enable_clicking() -> void:
	click_area.input_pickable = true

func set_selected(selected: bool) -> void:
	is_selected = selected
	bloomBorder.visible = is_selected
	stemBorder.visible = is_selected

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)
		get_viewport().set_input_as_handled()
