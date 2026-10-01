class_name ScrapBin
extends Area2D

signal scrap_dropped(scrap_item: Node, bin: ScrapBin)

@export var accepted_type: String = "iron"

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var title_label: Label = $Visuals/TitleLabel
@onready var sub_label: Label = $Visuals/SubLabel
@onready var background_rect: ColorRect = $Visuals/BackgroundRect
@onready var border_rect: ReferenceRect = $Visuals/BorderRect

var is_highlighted: bool = false
var base_bg_color: Color = Color(0.16, 0.18, 0.22, 0.95)
var base_border_color: Color = Color(0.4, 0.45, 0.5, 1.0)

func _ready() -> void:
	monitoring = true
	monitorable = true
	setup_visuals()

func setup_visuals() -> void:
	var props = EconomyConfig.MATERIAL_PROPERTIES.get(accepted_type, {})
	var display_name: String = props.get("display_name", accepted_type.capitalize())
	var val: int = props.get("value", 1)
	base_border_color = props.get("border_color", Color.WHITE)
	
	if title_label:
		title_label.text = display_name.to_upper()
	if sub_label:
		sub_label.text = "+$" + str(val) + " / piece"
		sub_label.modulate = Color(0.3, 0.9, 0.4)
	if background_rect:
		background_rect.color = base_bg_color
	if border_rect:
		border_rect.border_color = base_border_color

func set_highlight(active: bool) -> void:
	is_highlighted = active
	if is_highlighted:
		background_rect.color = base_bg_color.lerp(base_border_color, 0.35)
		border_rect.border_width = 4.0
	else:
		background_rect.color = base_bg_color
		border_rect.border_width = 2.0

func flash_accept() -> void:
	if not is_inside_tree() or background_rect == null:
		return
	var tween: Tween = create_tween()
	background_rect.color = Color(0.2, 0.7, 0.3, 0.95)
	tween.tween_property(background_rect, "color", base_bg_color, 0.35).set_trans(Tween.TRANS_QUAD)

func flash_reject() -> void:
	if not is_inside_tree() or background_rect == null:
		return
	var tween: Tween = create_tween()
	background_rect.color = Color(0.8, 0.2, 0.2, 0.95)
	# small shake
	var orig_pos = position
	tween.tween_property(self, "position:x", orig_pos.x + 6.0, 0.05)
	tween.tween_property(self, "position:x", orig_pos.x - 6.0, 0.05)
	tween.tween_property(self, "position:x", orig_pos.x, 0.05)
	tween.parallel().tween_property(background_rect, "color", base_bg_color, 0.35)
