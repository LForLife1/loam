extends Node2D

signal clicked(flower: Node2D)

@onready var click_area: Area2D = $ClickArea
@onready var bloomBorder: ColorRect = $border/budb
@onready var stemBorder: ColorRect = $border/stemb
@onready var bloom: ColorRect = $Node2D/bloom
@onready var core: ColorRect = $Node2D/core
@onready var stem: ColorRect = $Node2D/stem

var is_selected: bool = false

var item_title: String = "Untitled"
var item_notes: String = ""

var stage: int = 1
var stemScale: float = 1.0
var bloomScale: float = 1.0

# Saved randomized "full-grown" (stage 3) baseline
var base_stem_w: float = 14.0
var base_stem_h: float = 90.0
var base_bloom_size: float = 40.0
var base_core_ratio: float = 0.4
var stem_bottom_y: float = 0.0
var stem_center_x: float = 0.0

func _ready() -> void:
	click_area.input_pickable = false
	bloomBorder.visible = false
	stemBorder.visible = false
	_randomize_appearance()
	set_stage(stage)

func _randomize_appearance() -> void:
	# 1. Colors
	bloom.color = Color.from_hsv(randf(), 0.65, 0.9)
	core.color = Color.from_hsv(randf_range(0.08, 0.16), randf_range(0.7, 0.95), 0.95)
	stem.color = Color.from_hsv(randf_range(0.28, 0.38), randf_range(0.5, 0.75), randf_range(0.45, 0.7))

	# 2. Anchor points and randomized stage-3 baseline
	stem_bottom_y = stem.position.y + stem.size.y
	stem_center_x = stem.position.x + stem.size.x * 0.5
	base_stem_w = randf_range(10.0, 18.0)
	base_stem_h = randf_range(70.0, 110.0)
	base_bloom_size = randf_range(35.0, 45.0)
	base_core_ratio = randf_range(0.35, 0.45)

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
		
func set_stage(new_stage: int) -> void:
	stage = clampi(new_stage, 1, 3)

	match stage:
		1:  # Sprout: short stem, tiny bud
			stemScale = 0.35
			bloomScale = 0.35
		2:  # Growing: medium stem, partial bloom
			stemScale = 0.68
			bloomScale = 0.7
		3:  # Full bloom: full randomized size
			stemScale = 1.0
			bloomScale = 1.0

	_apply_stage_geometry()

func _apply_stage_geometry() -> void:
	# 1. Scale stem height (keep thickness mostly readable, or multiply it too)
	var cur_stem_w := base_stem_w * lerpf(0.75, 1.0, stemScale)
	var cur_stem_h := base_stem_h * stemScale
	stem.size = Vector2(cur_stem_w, cur_stem_h)
	stem.position = Vector2(stem_center_x - cur_stem_w * 0.5, stem_bottom_y - cur_stem_h)

	# 2. Scale bloom + core and sit them on top of the current stem
	var stem_top_y := stem.position.y
	var cur_bloom_size := base_bloom_size * bloomScale
	bloom.size = Vector2(cur_bloom_size, cur_bloom_size)
	bloom.position = Vector2(stem_center_x - cur_bloom_size * 0.5, stem_top_y - cur_bloom_size * 0.5)

	# Optional: hide the yellow core at stage 1 so it looks like a closed bud
	core.visible = (stage >= 2)
	var cur_core_size := cur_bloom_size * base_core_ratio
	core.size = Vector2(cur_core_size, cur_core_size)
	core.position = bloom.position + (bloom.size - core.size) * 0.5

	# 3. Keep borders 1px around the current stage size
	var pad := Vector2(1.0, 1.0)
	stemBorder.position = stem.position - pad
	stemBorder.size = stem.size + pad * 2.0
	bloomBorder.position = bloom.position - pad
	bloomBorder.size = bloom.size + pad * 2.0
