class_name ScrapItem
extends Area2D

signal drag_started(item: ScrapItem)
signal drag_ended(item: ScrapItem, target_bin: ScrapBin)

enum State {
	IDLE,
	DRAGGED,
	DELIVERING,
	REJECTING,
	COLLECTED
}

@export var material_type: String = "iron"
var base_value: int = 2
var state: State = State.IDLE
var is_collected: bool = false

var drag_offset: Vector2 = Vector2.ZERO
var origin_position: Vector2 = Vector2.ZERO
var is_mouse_hovered: bool = false

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var label: Label = $Label

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	setup_material()

func setup_material() -> void:
	var props = EconomyConfig.MATERIAL_PROPERTIES.get(material_type, {})
	base_value = props.get("value", 1)
	if label:
		label.text = props.get("symbol", material_type.substr(0, 2).to_upper())
		label.modulate = Color.WHITE
	queue_redraw()

func _draw() -> void:
	var props = EconomyConfig.MATERIAL_PROPERTIES.get(material_type, {})
	var fill_color: Color = props.get("color", Color.GRAY)
	var border_color: Color = props.get("border_color", Color.WHITE)
	var shape: String = props.get("shape", "rect")
	
	if is_mouse_hovered and state == State.IDLE:
		border_color = border_color.lerp(Color.WHITE, 0.4)
		fill_color = fill_color.lightened(0.15)
	
	var radius: float = 28.0
	
	match shape:
		"hex":
			var points: PackedVector2Array = []
			for i in range(6):
				var angle = i * PI / 3.0
				points.append(Vector2(cos(angle), sin(angle)) * radius)
			draw_colored_polygon(points, fill_color)
			for i in range(6):
				draw_line(points[i], points[(i + 1) % 6], border_color, 3.0, true)
		"tri":
			var points: PackedVector2Array = [
				Vector2(0, -radius * 1.15),
				Vector2(radius * 1.1, radius * 0.9),
				Vector2(-radius * 1.1, radius * 0.9)
			]
			draw_colored_polygon(points, fill_color)
			for i in range(3):
				draw_line(points[i], points[(i + 1) % 3], border_color, 3.0, true)
		"rect", _:
			var rect = Rect2(-radius, -radius * 0.75, radius * 2.0, radius * 1.5)
			draw_rect(rect, fill_color, true)
			draw_rect(rect, border_color, false, 3.0)

func _on_mouse_entered() -> void:
	if state == State.IDLE:
		is_mouse_hovered = true
		scale = Vector2(1.08, 1.08)
		queue_redraw()

func _on_mouse_exited() -> void:
	if state == State.IDLE:
		is_mouse_hovered = false
		scale = Vector2(1.0, 1.0)
		queue_redraw()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if state != State.IDLE or is_collected:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		start_drag()

func start_drag() -> void:
	state = State.DRAGGED
	origin_position = position
	drag_offset = position - get_global_mouse_position()
	z_index = 100
	scale = Vector2(1.2, 1.2)
	drag_started.emit(self)

func _process(_delta: float) -> void:
	if state == State.DRAGGED:
		var target_pos = get_global_mouse_position() + drag_offset
		# clamp safely inside screen viewport
		target_pos.x = clampf(target_pos.x, 40.0, 1240.0)
		target_pos.y = clampf(target_pos.y, 40.0, 680.0)
		position = target_pos

func _unhandled_input(event: InputEvent) -> void:
	if state == State.DRAGGED and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		finish_drag()

func finish_drag() -> void:
	if state != State.DRAGGED:
		return
	
	z_index = 10
	scale = Vector2(1.0, 1.0)
	
	# Detect if released on a ScrapBin
	var target_bin: ScrapBin = null
	var overlapping_areas = get_overlapping_areas()
	for area in overlapping_areas:
		if area is ScrapBin:
			target_bin = area
			break
	
	drag_ended.emit(self, target_bin)

func mark_collected() -> void:
	is_collected = true
	state = State.DELIVERING
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	
	if is_inside_tree():
		var tween = create_tween().set_parallel(true)
		tween.tween_property(self, "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tween.tween_property(self, "modulate:a", 0.0, 0.25)
		tween.chain().tween_callback(queue_free)
	else:
		queue_free()

func reject() -> void:
	if is_collected:
		return
	state = State.REJECTING
	if is_inside_tree():
		var tween = create_tween()
		# Red flash and snap back to origin
		modulate = Color(1.0, 0.4, 0.4)
		tween.tween_property(self, "position", origin_position, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(self, "modulate", Color.WHITE, 0.3)
		tween.tween_callback(func():
			state = State.IDLE
			queue_redraw()
		)
	else:
		position = origin_position
		state = State.IDLE

func settle_at(safe_position: Vector2) -> void:
	state = State.IDLE
	origin_position = safe_position
	position = safe_position
	queue_redraw()
