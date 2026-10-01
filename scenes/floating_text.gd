class_name FloatingText
extends Node2D

@onready var label: Label = $Label

func setup(text: String, color: Color = Color(0.2, 0.9, 0.3)) -> void:
	if not is_node_ready():
		await ready
	label.text = text
	label.modulate = color
	
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 45.0, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK)
	tween.chain().tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.3).set_delay(0.45)
	tween.chain().tween_callback(queue_free)
