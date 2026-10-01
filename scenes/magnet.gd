class_name ScrapMagnet
extends Node2D

enum MagnetState {
	LOCKED,
	SEARCHING,
	ATTRACTING,
	COOLDOWN
}

@export var is_active: bool = false
@export var pull_speed: float = 350.0

var current_state: MagnetState = MagnetState.LOCKED
var target_item: ScrapItem = null

var scrap_container: Node2D = null
var iron_bin: ScrapBin = null
var game_session: Node2D = null

@onready var visual_root: Node2D = $Visuals
@onready var status_light: ColorRect = $Visuals/Housing/StatusLight
@onready var status_label: Label = $Visuals/StatusLabel
@onready var scan_timer: Timer = $ScanTimer

var magnetic_target_pos: Vector2 = Vector2.ZERO
var beam_active: bool = false

func _ready() -> void:
	scan_timer.timeout.connect(_on_scan_timer_timeout)
	update_visual_state()

func setup(session: Node2D, container: Node2D, bin: ScrapBin) -> void:
	game_session = session
	scrap_container = container
	iron_bin = bin

func activate() -> void:
	is_active = true
	current_state = MagnetState.SEARCHING
	update_visual_state()
	scan_timer.start(0.5)
	
	# Visual activation pulse
	var tween = create_tween()
	scale = Vector2(1.3, 1.3)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)

func update_visual_state() -> void:
	if not is_inside_tree() or status_light == null:
		return
	if not is_active:
		status_light.color = Color(0.3, 0.3, 0.35)
		status_label.text = "OFFLINE"
		status_label.modulate = Color(0.5, 0.5, 0.55)
	else:
		match current_state:
			MagnetState.SEARCHING, MagnetState.COOLDOWN:
				status_light.color = Color(0.2, 0.6, 0.9)
				status_label.text = "SCANNING"
				status_label.modulate = Color(0.3, 0.7, 1.0)
			MagnetState.ATTRACTING:
				status_light.color = Color(1.0, 0.8, 0.2)
				status_label.text = "ATTRACTING"
				status_label.modulate = Color(1.0, 0.85, 0.3)

func _on_scan_timer_timeout() -> void:
	if not is_active or current_state != MagnetState.SEARCHING:
		return
	
	if scrap_container == null or iron_bin == null:
		return
		
	# Find closest idle iron scrap
	var best_item: ScrapItem = null
	var best_dist: float = 99999.0
	
	for child in scrap_container.get_children():
		if not (child is ScrapItem):
			continue
		var item: ScrapItem = child
		if item.is_collected:
			continue
		if item.material_type != "iron":
			continue # Strictly only iron!
		if item.state != ScrapItem.State.IDLE:
			continue # Never take item held by player!
			
		var d = global_position.distance_to(item.global_position)
		if d < best_dist:
			best_dist = d
			best_item = item
			
	if best_item != null:
		start_attracting(best_item)

func start_attracting(item: ScrapItem) -> void:
	target_item = item
	target_item.state = ScrapItem.State.DELIVERING # Lock from player pickup
	current_state = MagnetState.ATTRACTING
	beam_active = true
	update_visual_state()
	queue_redraw()
	
	# Smoothly tween iron towards magnet, then down to iron bin
	var tween = create_tween()
	var way_point = global_position + Vector2(0, 20.0)
	var target_bin_pos = iron_bin.global_position
	
	# Stage 1: Fly towards magnet beam
	var time1 = maxf(0.25, item.global_position.distance_to(way_point) / pull_speed)
	tween.tween_property(item, "global_position", way_point, time1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Stage 2: Funnel down into iron bin
	var time2 = maxf(0.2, way_point.distance_to(target_bin_pos) / (pull_speed * 1.3))
	tween.chain().tween_property(item, "global_position", target_bin_pos, time2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	
	# Complete delivery via authoritative GameSession
	tween.chain().tween_callback(func():
		beam_active = false
		queue_redraw()
		if is_instance_valid(target_item) and is_instance_valid(game_session):
			game_session.call("deliver_scrap", target_item, iron_bin)
		target_item = null
		current_state = MagnetState.COOLDOWN
		update_visual_state()
		# Small machine cooldown before next pull
		get_tree().create_timer(0.6).timeout.connect(func():
			if is_active:
				current_state = MagnetState.SEARCHING
				update_visual_state()
		)
	)

func _process(_delta: float) -> void:
	if beam_active and is_instance_valid(target_item):
		magnetic_target_pos = to_local(target_item.global_position)
		queue_redraw()

func _draw() -> void:
	if beam_active and is_instance_valid(target_item):
		# Draw magnetic flux line with electric pulse
		var beam_color = Color(0.4, 0.8, 1.0, 0.75)
		draw_line(Vector2.ZERO, magnetic_target_pos, beam_color, 3.0)
		draw_circle(magnetic_target_pos, 8.0, Color(0.6, 0.9, 1.0, 0.8))
